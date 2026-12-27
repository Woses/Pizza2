export const MAX_BYTES = 5_000_000;
export const MAX_OFFERS = 5000;
const euro = new Intl.NumberFormat('de-DE', { style: 'currency', currency: 'EUR' });
const decimal = new Intl.NumberFormat('de-DE', { maximumFractionDigits: 2 });
export const money = cents => euro.format(cents / 100);
export const number = value => decimal.format(value);
export const unit = value => `${euro.format(value)}/dm²`;
export const escapeHTML = value => String(value).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
export function cents(text, allowZero = false) {
  const value = String(text).trim().replace(',', '.');
  if (!/^\d{1,6}(\.\d{1,2})?$/.test(value)) throw Error('Bitte gib einen Betrag mit höchstens zwei Nachkommastellen ein, z. B. 9,90.');
  const [whole, fraction = ''] = value.split('.');
  const amount = Number(whole) * 100 + Number(fraction.padEnd(2, '0'));
  if (amount > 10_000_000 || (!allowZero && amount === 0)) throw Error('Der Preis muss zwischen 0,01 € und 100.000 € liegen.');
  return amount;
}
export function dimension(text) {
  const value = String(text).trim().replace(',', '.');
  if (!/^\d+(\.\d+)?$/.test(value)) throw Error('Bitte gib ein gültiges Maß in Zentimetern ein.');
  const result = Number(value);
  if (!Number.isFinite(result) || result < .1 || result > 1000) throw Error('Maße müssen zwischen 0,1 und 1.000 cm liegen.');
  return result;
}
export function validateRecipe(input) {
  if(input == null) return null;
  if(!input || typeof input!=='object' || !Number.isSafeInteger(input.basePriceCents) || input.basePriceCents<1 || input.basePriceCents>10_000_000 || !Array.isArray(input.toppings) || input.toppings.length>50) throw Error('Die Beleger-Basis ist ungültig.');
  const toppings=input.toppings.map(t=>{
    if(!t || typeof t.name!=='string' || !t.name.trim() || !Number.isSafeInteger(t.priceCents) || t.priceCents<0 || t.priceCents>10_000_000) throw Error('Jede gewählte Zutat braucht einen Namen und einen gültigen Aufpreis.');
    return {name:t.name.trim(),priceCents:t.priceCents};
  });
  if(new Set(toppings.map(t=>t.name.toLowerCase())).size!==toppings.length) throw Error('Jede Zutat darf nur einmal in der Liste stehen.');
  const result={basePriceCents:input.basePriceCents,toppings};
  if(recipeTotal(result)>10_000_000)throw Error('Der Gesamtpreis ist zu hoch.');
  return result;
}
export const recipeTotal = recipe => recipe.basePriceCents + recipe.toppings.reduce((sum,t)=>sum+t.priceCents,0);
export const recipeSummary = recipe => recipe.toppings.length ? 'Margherita + '+recipe.toppings.map(t=>t.name).join(', ') : 'Margherita-Basis, ohne weitere Beläge';
export function validateOffer(input) {
  if (!input || typeof input !== 'object' || Array.isArray(input)) throw Error('Ein Angebot ist ungültig.');
  const {id, variety, shop, size, priceCents, isExample} = input;
  if (typeof id !== 'string' || !/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(id)) throw Error('Ungültige Angebotskennung.');
  if (typeof variety !== 'string' || !variety.trim() || typeof shop !== 'string' || !shop.trim()) throw Error('Sorte und Geschäft sind Pflichtfelder.');
  if (!size || !['round','rectangle'].includes(size.shape) || typeof size.widthCM !== 'number' || typeof size.heightCM !== 'number') throw Error('Die Form oder die Maße fehlen.');
  const widthCM = dimension(size.widthCM);
  const heightCM = size.shape === 'round' ? 0 : dimension(size.heightCM);
  if (!Number.isSafeInteger(priceCents) || priceCents < 1 || priceCents > 10_000_000) throw Error('Der Preis ist ungültig.');
  const rating = input.rating ?? null;
  if (rating !== null && (!Number.isInteger(rating) || rating < 1 || rating > 5)) throw Error('Bitte vergib 1 bis 5 Sterne oder keine Bewertung.');
  if (typeof isExample !== 'boolean' || (input.isFavorite !== undefined && typeof input.isFavorite !== 'boolean')) throw Error('Die Angebotsmarkierung ist ungültig.');
  if (input.exampleSnapshot != null && typeof input.exampleSnapshot !== 'string') throw Error('Das Abrufdatum ist ungültig.');
  const recipe=validateRecipe(input.recipe);
  if(recipe && recipeTotal(recipe)!==priceCents)throw Error('Basis und Beläge ergeben nicht den gespeicherten Gesamtpreis.');
  return {id:id.toUpperCase(), variety:variety.trim(), shop:shop.trim(), size:{shape:size.shape,widthCM,heightCM}, priceCents,
    isExample, isFavorite:input.isFavorite ?? false, rating, exampleSnapshot:isExample ? (input.exampleSnapshot ?? null) : null, recipe};
}
export function validateOffers(input) {
  if (!Array.isArray(input)) throw Error('Die Angebotsliste fehlt.');
  if (input.length > MAX_OFFERS) throw Error('Es sind höchstens 5.000 Angebote erlaubt.');
  const offers = input.map(validateOffer);
  if (new Set(offers.map(o=>o.id)).size !== offers.length) throw Error('Die Datei enthält doppelte Angebotskennungen.');
  return offers;
}
export function area(size) { return size.shape === 'round' ? Math.PI * (size.widthCM / 2) ** 2 / 100 : size.widthCM * size.heightCM / 100; }
export const unitPrice = offer => offer.priceCents / 100 / area(offer.size);
export const sizeLabel = size => size.shape === 'round' ? `Ø ${number(size.widthCM)} cm` : `${number(size.widthCM)} × ${number(size.heightCM)} cm`;
const folded = text => text.normalize('NFD').replace(/\p{Diacritic}/gu,'').toLocaleLowerCase('de-DE');
export function rank(offers, filters = {}) {
  const {query='', variety='', shop='', favorites=false, scope='all', maximum=null, minimumRating=null, sort='unitPrice'} = filters;
  return offers.filter(o => (!query.trim() || folded(`${o.variety} ${o.shop} ${o.recipe?recipeSummary(o.recipe):''}`).includes(folded(query.trim()))) && (!variety || o.variety === variety) && (!shop || o.shop === shop)
    && (!favorites || o.isFavorite) && (scope === 'all' || (scope === 'own' ? !o.isExample : o.isExample)) && (maximum === null || o.priceCents <= maximum)
    && (minimumRating == null || (o.rating != null && o.rating >= minimumRating)))
    .sort((a,b) => (sort === 'totalPrice' ? a.priceCents-b.priceCents : sort === 'area' ? area(b.size)-area(a.size) : 0)
      || unitPrice(a)-unitPrice(b) || a.priceCents-b.priceCents || a.id.localeCompare(b.id));
}
export function ratingSummary(offers, shop = null) {
  const wanted = shop == null || String(shop).trim() === '' ? null : folded(String(shop).trim());
  const ratings = offers.filter(o => o.rating != null && (wanted === null || folded(o.shop) === wanted)).map(o => o.rating);
  return {average: ratings.length ? ratings.reduce((sum, rating) => sum + rating, 0) / ratings.length : null, count: ratings.length};
}
const ratingFormat = new Intl.NumberFormat('de-DE', {minimumFractionDigits: 1, maximumFractionDigits: 1});
// German one-decimal display ("4,3"); null for missing/non-finite average (UI shows "Noch keine Bewertung").
export const formatRating = average => average == null || !Number.isFinite(average) ? null : ratingFormat.format(average);
export function order(offer, quantity = 1, deliveryCents = 0) {
  if (!Number.isInteger(quantity) || quantity < 1 || quantity > 100 || !Number.isInteger(deliveryCents) || deliveryCents < 0 || deliveryCents > 100_000) throw Error('Bitte wähle 1 bis 100 Pizzen und Lieferkosten von 0 bis 1.000 €.');
  const totalCents = offer.priceCents * quantity + deliveryCents, areaDM2 = area(offer.size) * quantity;
  return {totalCents, areaDM2, eurosPerDM2:totalCents / 100 / areaDM2};
}
export function decodeBackup(text) {
  if (new TextEncoder().encode(text).length > MAX_BYTES) throw Error('Die Sicherung darf höchstens 5 MB groß sein.');
  let data; try { data = JSON.parse(text); } catch { throw Error('Die Datei enthält keine gültige JSON-Sicherung.'); }
  if (Array.isArray(data)) return validateOffers(data);
  if (data?.format !== 'Pizza2' || data?.version !== 1 || typeof data?.createdAt !== 'string') throw Error('Das ist keine unterstützte Pizza²-Sicherung.');
  return validateOffers(data.offers);
}
export function encodeBackup(offers) {
  const text = JSON.stringify({format:'Pizza2',version:1,createdAt:new Date().toISOString(),offers:validateOffers(offers)}, null, 2);
  if (new TextEncoder().encode(text).length > MAX_BYTES) throw Error('Die Sicherung ist größer als 5 MB.');
  return text;
}
const contentKey = o => JSON.stringify([o.variety,o.shop,o.size.shape,o.size.widthCM,o.size.heightCM,o.priceCents,o.isExample,o.rating,o.recipe]);
export function importPlan(current, incoming) {
  const existing = validateOffers(current), offered = validateOffers(incoming);
  const byID = new Map(existing.map(o=>[o.id,o])), keys = new Set(existing.map(contentKey));
  let unchanged = 0, conflicts = 0; const additions = [];
  for (const offer of offered) {
    const old = byID.get(offer.id);
    if (old) { if (JSON.stringify(old) === JSON.stringify(offer)) unchanged++; else conflicts++; }
    else if (keys.has(contentKey(offer))) unchanged++;
    else { additions.push(offer); keys.add(contentKey(offer)); }
  }
  validateOffers([...existing,...additions]);
  return {additions,unchanged,conflicts};
}
export function replaceExamples(current, samples) {
  const existing = new Map(current.filter(o=>o.isExample).map(o=>[JSON.stringify([o.shop,o.variety,o.size]),o]));
  return validateOffers([...current.filter(o=>!o.isExample), ...samples.map(o => {
    const previous = existing.get(JSON.stringify([o.shop,o.variety,o.size]));
    return {...o, isFavorite:previous?.isFavorite ?? o.isFavorite, rating:previous?.rating ?? o.rating ?? null};
  })]);
}
export class Library {
  constructor(storage, key='pizza2.web.offers.v1') {
    this.storage = storage; this.key = key; this.offers = []; this.undo = null; this.failed = false; this.error = null;
    try { const saved = storage.getItem(key); this.currentText = saved; if (saved !== null) this.offers = decodeBackup(saved); }
    catch (error) { this.failed = true; this.error = 'Die gespeicherte Liste ist nicht lesbar oder der Browserspeicher ist gesperrt. Deine Daten bleiben erhalten. ' + error.message; }
  }
  save(offers, rememberUndo=false) {
    if (this.failed) throw Error('Die gespeicherte Liste ist nicht lesbar. Bitte stelle zuerst eine Sicherung wieder her.');
    const validated = validateOffers(offers), text = encodeBackup(validated), before = this.storage.getItem(this.key);
    if (before !== this.currentText) throw Error('Die Liste wurde in einem anderen Fenster geändert. Bitte lade die Seite neu, bevor du speicherst.');
    if (before !== null) { decodeBackup(before); this.storage.setItem(this.key+'.previous',before); }
    this.storage.setItem(this.key,text); // Assign memory only after the actual write succeeds.
    this.undo = rememberUndo ? this.offers : null; this.offers = validated; this.currentText = text;
  }
  restore(offers) {
    const validated = validateOffers(offers), text = encodeBackup(validated), original = this.storage.getItem(this.key);
    if (original !== null) this.storage.setItem(this.key+'.recovery.'+Date.now(),original);
    this.storage.setItem(this.key,text); this.offers = validated; this.currentText = text; this.failed = false; this.error = null; this.undo = null;
  }
  restorePrevious() {
    const previous = this.storage.getItem(this.key+'.previous');
    if (previous === null) throw Error('Es gibt noch keinen vorherigen Speicherstand.');
    this.restore(decodeBackup(previous));
  }
  undoChange() { if (this.undo !== null) this.save(this.undo); }
}

export const ingredientFold = text => String(text).normalize('NFD').replace(/\p{Diacritic}/gu,'').toLowerCase().replace(/[^\p{L}\p{N}]+/gu,' ').trim().replaceAll('hollandiase','hollandaise').replaceAll('brookoli','brokkoli');
export function ingredientKey(name) {
  const n=ingredientFold(name);
  if(n.includes('spiegelei'))return 'friedEgg';if(n==='ei'||n==='eier')return 'egg';if(n.includes('basilikum'))return 'basil';
  if(n.includes('tomatensauce'))return 'tomatoSauce';if(n.includes('chilisauce'))return 'chiliSauce';if(n.includes('joghurtsauce'))return 'yogurtSauce';if(n.includes('pesto'))return 'pesto';
  if(n.includes('bbq')||n.includes('barbecue'))return 'bbq';if(n.includes('knoblauchsauce')||n.includes('knoblauch sauce')||n.includes('aioli'))return 'garlic';
  if(n.includes('speck')||n.includes('bacon'))return 'bacon';
  if(n.includes('sucuk'))return 'sucuk';
  if(n.includes('rinderhack')||n.includes('rindfleisch'))return 'beef';
  if(n.includes('doner'))return 'doner';
  if(n.includes('parmaschinken'))return 'parma';
  if(n.includes('lachs'))return 'salmon';
  if(n.includes('sardell'))return 'anchovy';
  if(n.includes('muschel'))return 'mussel';
  if(n.includes('calamari')||n.includes('tintenfisch'))return 'calamari';
  if(n.includes('cherrytomate')||n.includes('kirschtomate'))return 'cherryTomato';
  if(n.includes('tomate'))return 'tomato';
  if(n.includes('olive'))return 'olive';
  if(n.includes('artischock'))return 'artichoke';
  if(n.includes('rucola'))return 'rocket';
  if(n.includes('jalapeno'))return 'jalapeno';
  if(n.includes('peperoni'))return 'chili';
  if(n.includes('zucchini'))return 'zucchini';
  if(n.includes('aubergine'))return 'aubergine';
  if(n.includes('knoblauch'))return 'garlicClove';
  if(n.includes('feta'))return 'feta';
  if(n.includes('parmesan'))return 'parmesan';
  if(n.includes('cheddar'))return 'cheddar';
  if(n.includes('gorgonzola'))return 'gorgonzola';if(n.includes('mozzarella'))return 'mozzarella';
  for(const [key,words] of [['chicken',['hahnchen','chicken']],['ham',['schinken','prosciutto']],['salami',['salami','sucuk']],['mushroom',['champignon','pilz','funghi']],['broccoli',['brokkoli']],['pineapple',['ananas']],['hollandaise',['hollandaise']],['pepper',['paprika']],['onion',['zwiebel']],['spinach',['spinat','spinaci']],['tuna',['thunfisch','tonno']],['shrimp',['krabbe','scampi','garnele']],['cheese',['kase','mozzarella','gorgonzola']],['corn',['mais']]])if(words.some(w=>n.includes(w)))return key;
  return n;
}
export function nameSuggestions(defaults, offers) {
  const result=new Map(defaults.map(s=>[ingredientFold(s.name),s]));
  for(const o of offers)if(o.recipe&&ingredientFold(o.variety)!=='beleger')result.set(ingredientFold(o.variety),{name:o.variety,ingredients:o.recipe.toppings.map(t=>t.name)});
  for(const o of offers)if(ingredientFold(o.variety)!=='beleger'&&!result.has(ingredientFold(o.variety)))result.set(ingredientFold(o.variety),{name:o.variety,ingredients:[],hasRecipe:false});
  return [...result.values()];
}
export const matchPizzaName = (name,suggestions) => suggestions.find(s=>ingredientFold(s.name)===ingredientFold(name));
export function selectRecipeIngredients(drafts,names) {
  const keys=new Set(names.map(ingredientKey)),result=drafts.map(t=>({...t,included:false}));
  for(const name of names){
    const key=ingredientKey(name);if(!keys.has(key))continue;keys.delete(key);
    const matches=drafts.map((t,i)=>({t,i})).filter(({t})=>ingredientKey(t.name)===key);
    const chosen=matches.find(({t})=>t.included)??matches.find(({t})=>t.price!=='')??matches[0];
    if(chosen)result[chosen.i].included=true;else result.push({name,price:'',included:true,custom:true});
  }
  return result;
}
export function applyRecipePreset(drafts,preset) {
  const selected=drafts.filter(t=>t.included).map(t=>t.name);
  return selectRecipeIngredients(preset.toppings.map(t=>({name:t.name,price:(t.priceCents/100).toFixed(2).replace('.',','),included:false})),selected);
}

export function ingredientGroup(name,groups) {
  const key=ingredientKey(name),n=ingredientFold(name);
  const matches=g=>g.keys.includes(key)||g.words.some(w=>['ei','eier'].includes(w)?n.split(' ').includes(w):n.includes(w));
  const sauces=groups.find(g=>g.id==='sauces');if(sauces&&matches(sauces))return 'sauces';
  return groups.find(matches)?.id??'other';
}

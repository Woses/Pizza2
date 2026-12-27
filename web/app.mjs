import {ingredientGlyphSVG} from './ingredient-art.mjs';
import {startLayout} from './layout.mjs';
import {Library, area, unitPrice, sizeLabel, rank, cents, dimension, money, number, unit, escapeHTML as esc, validateOffer, validateOffers, decodeBackup, encodeBackup, importPlan, replaceExamples, order, validateRecipe, recipeTotal, recipeSummary, MAX_BYTES, ingredientFold, ingredientKey, nameSuggestions, matchPizzaName, selectRecipeIngredients, applyRecipePreset, ingredientGroup, ratingSummary, formatRating} from './core.mjs';
const $ = id => document.getElementById(id);
const layout = startLayout(window);
const storage = {getItem:key=>localStorage.getItem(key),setItem:(key,value)=>localStorage.setItem(key,value)};
let library = new Library(storage);
let catalog = {diameters:[24,26,28,30,32,34,40,48],varieties:['Margherita','Salami'],artwork:{},examples:[],snapshotDate:'',builderPresets:[],builderSnapshot:''};
let catalogError = '';
try { const response = await fetch('./data/catalog.json'); if (!response.ok) throw Error(); catalog = await response.json(); catalog.examples = validateOffers(catalog.examples); }
catch { catalogError = 'Die Beispieldaten konnten nicht geladen werden. Eigene Angebote kannst du trotzdem anlegen.'; }
const state = {query:'',variety:'',shop:'',favorites:false,scope:'all',maximum:null,sort:'unitPrice',selected:[]};
let modalState = null, toastTimer;
try { const theme = storage.getItem('pizza2.web.theme'); if (['light','dark'].includes(theme)) document.documentElement.dataset.theme = theme; } catch {}
const artworkBounds = {
  PizzaChicken:[27,27,264,267], PizzaDiavola:[23,23,271,273], PizzaFruttiDiMare:[27,25,265,269],
  PizzaFunghi:[21,22,276,278], PizzaHawaii:[30,31,258,258], PizzaMargherita:[28,27,260,264],
  PizzaNapoli:[26,26,267,269], PizzaProsciutto:[31,29,255,259], PizzaQuattroFormaggi:[30,30,258,261],
  PizzaQuattroStagioni:[26,24,267,272], PizzaSalami:[21,20,276,277], PizzaSpinaci:[28,28,261,265],
  PizzaSucuk:[21,21,277,279], PizzaTonno:[31,31,256,260], PizzaVegetariana:[26,24,266,271],
  PizzaCipolla:[26,27,265,265], PizzaTonnoECipolla:[26,27,265,265]
};
const artworkAsset = variety => Object.hasOwn(catalog.artwork,variety) ? catalog.artwork[variety] : 'PizzaLogo';
const artworkThumbnail = content => `<span class="pizza-thumbnail" aria-hidden="true">${content}</span>`;
function artworkImage(variety) {
  const asset=artworkAsset(variety),bounds=artworkBounds[asset];
  const style=bounds?`left:${-bounds[0]/bounds[2]*100}%;top:${-bounds[1]/bounds[3]*100}%;width:${320/bounds[2]*100}%;height:${320/bounds[3]*100}%`:'left:0;top:0;width:100%;height:100%';
  return `<img class="pizza-art" src="./assets/${asset}.png" loading="lazy" alt="" style="${style}">`;
}
const sauceColor=rgb=>`rgb(${rgb.map(c=>Math.round(c*255)).join(',')})`;
function sauceSVG(key){
  const style=catalog.sauceStyles[key],points=catalog.sauceDrizzle;
  const path='M'+points[0].join(' ')+' '+points.slice(1).map((p,i)=>(i%3===0?'C':'')+p.join(' ')).join(' ');
  return `<svg viewBox="0 0 100 100" aria-hidden="true"><path d="${path}" fill="none" stroke="${sauceColor(style.outlineRGB)}" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/><path d="${path}" fill="none" stroke="${sauceColor(style.rgb)}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
}
function ingredientSymbol(name) {
  const key=ingredientKey(name),glyph=catalog.ingredientGlyphs?.[key],art=catalog.ingredientArtwork?.[key];
  if(glyph)return `<span class="ingredient-icon" aria-hidden="true">${ingredientGlyphSVG(key,glyph)}</span>`;
  if(catalog.sauceStyles?.[key])return `<span class="ingredient-drizzle" aria-hidden="true">${sauceSVG(key)}</span>`;
  if(!art)return '<span class="ingredient-fallback" aria-hidden="true">✦</span>';
  const [x,y,w,h]=art.crop,points=art.outline.map(p=>p.join('% ')+'%').join(',');
  return `<span class="ingredient-icon" aria-hidden="true"><span class="ingredient-crop" style="aspect-ratio:${w}/${h};clip-path:polygon(${points})"><img src="./assets/${art.asset}.png" alt="" style="width:${320/w*100}%;height:${320/h*100}%;left:${-x/w*100}%;top:${-y/h*100}%"></span></span>`;
}
function recipeArtwork(selected) {
  const sauces=selected.filter(n=>catalog.sauceStyles?.[ingredientKey(n)]),names=selected.filter(n=>!catalog.sauceStyles?.[ingredientKey(n)]);
  const count=names.length?Math.max(8,Math.min(50,names.length)):0;
  return `<span class="pizza-composition" aria-hidden="true"><span class="pizza-cheese"></span>${[0,45,90,135].map(d=>`<span class="pizza-cut" style="transform:rotate(${d}deg)"></span>`).join('')}${Array.from({length:count},(_,i)=>{const a=i*2.3999632297,r=i%3===0?17:32;return `<span class="pizza-topping" style="left:${50+Math.cos(a)*r}%;top:${50+Math.sin(a)*r}%;transform:translate(-50%,-50%) rotate(${i%5*16-24}deg)">${ingredientSymbol(names[i%names.length])}</span>`;}).join('')}${sauces.map((s,i)=>`<span class="pizza-sauce" style="transform:rotate(${i*13-5}deg)">${sauceSVG(ingredientKey(s))}</span>`).join('')}</span>`;
}
const offerArtwork = o => artworkThumbnail(o.recipe?recipeArtwork(o.recipe.toppings.map(t=>t.name)):artworkImage(o.variety));
const badge = o => (o.recipe?'<p class="badge builder-badge">BELEGER · SELBST ZUSAMMENGESTELLT</p>':'') + (o.isExample ? `<p class="badge">BEISPIEL · ${o.exampleSnapshot ? 'ABRUF '+esc(o.exampleSnapshot) : 'EIGENE WERTE'}</p>` : '<p class="badge">EIGENES ANGEBOT</p>');
const options = (values, placeholder) => `<option value="">${placeholder}</option>` + values.map(v=>`<option value="${esc(v)}">${esc(v)}</option>`).join('');
function notify(message, error=false) {
  $('status').textContent = message; $('status').hidden = false;
  clearTimeout(toastTimer); toastTimer = setTimeout(()=>{$('status').hidden=true;},error?12000:6000);
  if (error && $('modal').open) {
    let target = $('modal-error');
    if (!target) { target = document.createElement('p'); target.id='modal-error'; target.className='notice warning'; target.setAttribute('role','alert'); $('modal-body').prepend(target); }
    target.textContent = message;
  }
}
function change(offers, undo=false, message='Gespeichert.') {
  try { library.save(offers,undo); render(); notify(message); return true; }
  catch(error) { notify('Speichern fehlgeschlagen. Die bisherige Liste bleibt erhalten. '+error.message,true); return false; }
}
function ratingText(summary) {
  if (!summary.count) return 'Noch keine Bewertung';
  return `${formatRating(summary.average)} ★ · ${summary.count} ${summary.count===1?'Pizza bewertet':'Pizzen bewertet'}`;
}
function ratingStars(offer) {
  const current = offer.rating ?? 0;
  const groupLabel = `${offer.variety}, ${offer.shop}: ${offer.rating ? `${offer.rating} von 5 Sternen` : 'noch keine Bewertung'}`;
  const stars = [1,2,3,4,5].map(stars=>{
    const active = offer.rating === stars;
    const label = active ? `${stars} von 5 Sternen, erneut antippen entfernt die Bewertung` : `Mit ${stars} ${stars===1?'Stern':'Sternen'} bewerten`;
    return `<button type="button" class="rating-star${stars<=current?' filled':''}" data-action="rating" data-id="${offer.id}" data-stars="${stars}" aria-pressed="${active}" aria-label="${esc(label)}" title="${esc(label)}">${stars<=current?'★':'☆'}</button>`;
  }).join('');
  return `<div class="rating-stars" role="group" aria-label="${esc(groupLabel)}">${stars}</div>`;
}
function render() {
  const warning = library.error || catalogError;
  $('storage-warning').hidden = !warning;
  if (warning) { $('storage-warning').textContent = warning+' Öffne Daten & Hilfe für die Wiederherstellung.'; }
  $('welcome').hidden = library.offers.length > 0 || library.failed;
  $('filters').hidden = library.offers.length === 0 || library.failed;
  $('results-section').hidden = library.offers.length === 0 || library.failed;
  const varieties = [...new Set(library.offers.map(o=>o.variety))].sort((a,b)=>a.localeCompare(b,'de'));
  const shops = [...new Set(library.offers.map(o=>o.shop))].sort((a,b)=>a.localeCompare(b,'de'));
  if (!varieties.includes(state.variety)) state.variety=''; if (!shops.includes(state.shop)) state.shop='';
  $('variety-filter').innerHTML=options(varieties,'Alle Sorten'); $('variety-filter').value=state.variety;
  $('shop-filter').innerHTML=options(shops,'Alle Geschäfte'); $('shop-filter').value=state.shop;
  state.selected=state.selected.filter(id=>library.offers.some(o=>o.id===id));
  renderResults();
}
function renderResults() {
  const active = document.activeElement?.closest('#offers button');
  const restoreFocus = active ? {action:active.dataset.action,id:active.dataset.id,stars:active.dataset.stars} : null;
  const offers = rank(library.offers,state), best = [...offers].sort((a,b)=>unitPrice(a)-unitPrice(b))[0];
  $('best').hidden = !best || library.failed;
  if (best) $('best').innerHTML=`<p class="best-label">✦ Günstigster Flächenpreis in deiner Auswahl</p><p class="best-price">${esc(unit(unitPrice(best)))}</p><p>${esc(best.variety)} · ${esc(best.shop)} · ${esc(sizeLabel(best.size))}</p>${best.recipe?`<p>Beleger · selbst zusammengestellt</p><p>${esc(recipeSummary(best.recipe))}</p>`:''}<p>Gesamtpreis ${esc(money(best.priceCents))} für ${number(area(best.size))} dm²</p>${new Set(offers.map(o=>o.variety)).size>1?'<p class="best-note">Du vergleichst verschiedene Sorten. Wähle eine Sorte, um ähnliche Pizzen zu vergleichen.</p>':''}`;
  $('result-count').textContent=offers.length===1?'1 Angebot':`${offers.length} Angebote`;
  $('rating-overview').textContent=`${state.shop?'Ladenbewertung':'Alle Geschäfte'}: ${ratingText(ratingSummary(library.offers,state.shop||null))}`;
  $('offers').innerHTML=offers.length ? offers.map((offer,index)=>card(offer,index,best)).join('') : '<div class="empty-results"><h3>Keine passenden Angebote</h3><p>Ändere deine Filter oder füge ein passendes Angebot hinzu.</p><button data-action="reset">Filter zurücksetzen</button></div>';
  const count=[state.variety,state.shop,state.favorites,state.scope!=='all',$('budget-filter').value].filter(Boolean).length;
  $('filter-summary').textContent=count?`Filter · ${count} aktiv`:'Filter und Sortierung';
  renderBar();
  if(restoreFocus) document.querySelector(`#offers button[data-action="${restoreFocus.action}"][data-id="${restoreFocus.id}"]${restoreFocus.stars?`[data-stars="${restoreFocus.stars}"]`:''}`)?.focus({preventScroll:true});
}
function card(o,index,best) {
  const selected=state.selected.includes(o.id), disabled=state.selected.length===2&&!selected;
  return `<article class="offer-card${selected?' selected':''}"><div class="offer-head">${offerArtwork(o)}<div><p class="badge">${String(index+1).padStart(2,'0')}</p><h3>${esc(o.variety)}</h3><p>${esc(o.shop)}</p><p class="shop-rating">Ladenbewertung: ${esc(ratingText(ratingSummary(library.offers,o.shop)))}</p></div></div><div class="rating-row">${ratingStars(o)}<button class="icon-button quiet favorite-star" data-action="favorite" data-id="${o.id}" aria-pressed="${o.isFavorite}" aria-label="${esc(o.variety)}, ${esc(o.shop)}: ${o.isFavorite?'aus Favoriten entfernen':'als Favorit merken'}">${o.isFavorite?'★':'☆'}</button></div><div class="offer-toolbar"><button data-action="select" data-id="${o.id}" aria-pressed="${selected}" ${disabled?'disabled':''}>${selected?'✓ Ausgewählt':'⊕ Vergleichen'}</button><div class="offer-tools"><details class="offer-menu"><summary aria-label="Aktionen für ${esc(o.variety)}, ${esc(o.shop)}">⋯</summary><div class="menu-items"><button data-action="template" data-id="${o.id}">Als Vorlage verwenden</button><button data-action="edit" data-id="${o.id}">Bearbeiten</button><button class="danger" data-action="delete" data-id="${o.id}">Entfernen</button></div></details></div></div><div class="offer-metrics"><p>${esc(sizeLabel(o.size))} · ${number(area(o.size))} dm²</p><p class="total muted">Gesamt ${esc(money(o.priceCents))}</p><p class="price">${esc(unit(unitPrice(o)))}</p>${unitPrice(o)>unitPrice(best)?`<p class="fine">${number((unitPrice(o)/unitPrice(best)-1)*100)} % teurer pro dm² als das beste Angebot</p>`:''}${o.recipe?`<p class="fine">${esc(recipeSummary(o.recipe))}</p>`:''}${badge(o)}</div></article>`;
}
function renderBar() {
  const selected=state.selected.length;
  $('selection-bar').hidden=!selected&&!library.undo;
  $('selection-bar').innerHTML=`<div class="bar-inner">${library.undo?'<button data-action="undo" class="quiet">↶ Letzte Listenänderung rückgängig</button>':''}${selected?`<span>${selected} von 2 gewählt</span><button class="primary" data-action="compare" ${selected!==2?'disabled':''}>Direktvergleich öffnen</button><button class="quiet" data-action="clear-selection">Auswahl leeren</button>`:''}</div>`;
  if (typeof layout?.update === 'function') layout.update();
}
function resetFilters() {
  Object.assign(state,{query:'',variety:'',shop:'',favorites:false,scope:'all',maximum:null,sort:'unitPrice'});
  $('search').value=''; $('budget-filter').value=''; $('scope-filter').value='all'; $('sort-filter').value='unitPrice'; $('favorite-filter').checked=false; $('budget-error').hidden=true;
  render();
}
function openModal(title,html,view) {
  modalState=view; $('modal-title').textContent=title; $('modal-body').innerHTML=html;
  const comparison=view?.type==='comparison', close=$('close-dialog');
  close.textContent=comparison?'‹ Zurück':'✕';
  close.classList.toggle('icon-button',!comparison);
  close.setAttribute('aria-label',comparison?'Zur Angebotsübersicht':'Fenster schließen');
  if (!$('modal').open) $('modal').showModal();
  $('modal').scrollTop=0;
  syncActionState();
}
function closeModal() { $('modal').close(); modalState=null; syncActionState(); }
function syncActionState(){
  $('open-data').setAttribute('aria-expanded',String(modalState?.type==='data'));
  $('new-offer').setAttribute('aria-expanded',String(modalState?.type==='editor'));
}
$('close-dialog').addEventListener('click',closeModal);
$('modal').addEventListener('close',()=>{modalState=null;syncActionState();});
const infoButton = topic => `<button type="button" class="editor-info-button" data-action="editor-info" data-value="${topic}" aria-label="Information zu ${esc(catalog.editorHelp?.[topic]?.title??'diesem Feld')}"><span aria-hidden="true">ⓘ</span></button>`;
const infoHeading = (title,topic) => `<span class="info-heading"><span>${title}</span>${infoButton(topic)}</span>`;
function openEditorInfo(topic){
  const help=catalog.editorHelp?.[topic];if(!help)return;
  document.activeElement?.blur();
  let dialog=$('editor-help');if(!dialog){dialog=document.createElement('dialog');dialog.id='editor-help';dialog.className='editor-help-dialog';dialog.setAttribute('aria-labelledby','editor-help-title');document.body.append(dialog);dialog.addEventListener('click',e=>{if(e.target===dialog)dialog.close();});}
  const extra=topic==='preset'?modalState?.preset?.note??'':'';
  dialog.innerHTML=`<h3 id="editor-help-title">${esc(help.title)}</h3><p>${esc(help.text)}</p>${extra?`<p>${esc(extra)}</p>`:''}<button type="button" class="primary">Verstanden</button>`;
  dialog.querySelector('button').addEventListener('click',()=>dialog.close());dialog.showModal();
}
function openEditor(offer=null,asTemplate=false,startBuilder=false) {
  const original=asTemplate?null:offer;
  const drafts=offer?.recipe?.toppings.map(t=>({name:t.name,price:(t.priceCents/100).toFixed(2).replace('.',','),included:true,custom:true}))??[];
  const common=catalog.suggestedToppings??[];
  for(const name of common)if(!drafts.some(t=>t.name===name))drafts.push({name,price:'',included:false});
  const base=offer?.recipe?.basePriceCents??offer?.priceCents;
  openModal(original?'Angebot bearbeiten':'Neues Angebot',`<form id="offer-form" novalidate><fieldset><legend>${infoHeading('1 · Sorte und Geschäft','overview')}</legend><div id="editor-art" class="form-pizza"></div><label class="toggle"><input id="edit-builder" type="checkbox" ${startBuilder||offer?.recipe||offer?.variety==='Beleger'?'checked':''}>Als Beleger zusammenstellen</label><div class="form-grid"><div class="full-width field-with-info"><span class="info-heading"><label for="edit-variety" id="variety-title">Pizzasorte</label>${infoButton('name')}</span><input id="edit-variety" name="variety" list="pizza-varieties" value="${esc(startBuilder||offer?.variety==='Beleger'?'':offer?.variety??'Margherita')}" required autocomplete="off"><datalist id="pizza-varieties">${catalog.varieties.map(v=>`<option value="${esc(v)}"></option>`).join('')}</datalist></div><div id="name-suggestions" class="full-width" hidden></div><label id="idea-picker" class="full-width" hidden>Beleger-Vorlage<select id="builder-idea"><option value="">Vorlage auswählen</option>${(catalog.nameSuggestions??[]).map(item=>`<option value="${esc(item.name)}">${esc(item.name)}</option>`).join('')}</select><span class="fine">Übernimmt nur Zutaten, keine Preise.</span></label><div class="full-width field-with-info"><span class="info-heading"><label for="edit-shop">Geschäft</label>${infoButton('shop')}</span><input id="edit-shop" name="shop" value="${esc(asTemplate?'':offer?.shop??'')}" required autocomplete="organization" placeholder="Name des Geschäfts"></div></div><div id="builder-presets" hidden><span class="info-heading"><label for="builder-source">Preisvorlage</label>${infoButton('preset')}</span><select id="builder-source"><option value="">Eigene Preise</option>${(catalog.builderPresets??[]).map(p=>`<option value="${esc(p.id)}">${esc(p.shop)} · ${esc(sizeLabel(p.size))}</option>`).join('')}</select></div></fieldset><fieldset><legend>${infoHeading('2 · Größe in Zentimetern','size')}</legend><label>Form<select id="edit-shape"><option value="round">Rund</option><option value="rectangle">Blech</option></select></label><div id="presets" class="presets"></div><div class="form-grid"><label><span id="width-title">Durchmesser (cm)</span><input id="edit-width" type="text" inputmode="decimal" value="${offer?.size.widthCM??30}" required></label><label id="height-label" hidden>Länge (cm)<input id="edit-height" type="text" inputmode="decimal" value="${offer?.size.heightCM||60}"></label></div><p id="builder-size-note" class="field-error" hidden>Die Größe weicht von der Vorlage ab. Die Zuschläge werden nicht hochgerechnet. Bitte prüfe sie anhand deiner Karte.</p></fieldset><fieldset><legend>${infoHeading('<span id="price-heading">3 · Gesamtpreis und Ergebnis</span>','price')}</legend><label><span id="price-title">Gesamtpreis (€)</span><input id="edit-price" type="text" inputmode="decimal" value="${base!==undefined?(base/100).toFixed(2).replace('.',','):''}" placeholder="Zum Beispiel 9,90" required></label><div id="live-preview" class="live-preview" aria-live="polite"></div></fieldset><fieldset id="topping-section" hidden><legend>${infoHeading('4 · Beläge und Aufpreise','toppings')}</legend><div id="topping-list"></div><button type="button" data-action="add-topping">Eigene Zutat hinzufügen</button></fieldset>${original?.isExample?infoHeading('Beispielangebot','example'):''}<p id="editor-error" class="field-error" role="status"></p><div class="dialog-actions"><button type="button" data-action="close">Abbrechen</button><button id="save-offer" class="primary" type="submit">Speichern</button></div></form>`,{type:'editor',original,drafts,preset:null});
  $('edit-shape').value=offer?.size.shape??'round';
  $('edit-variety').addEventListener('input',()=>{if(builderMode())applyNameMatch();updateEditor();});
  $('builder-idea').addEventListener('change',()=>{
    const idea=(catalog.nameSuggestions??[]).find(item=>item.name===$('builder-idea').value);
    if(!idea)return;
    $('edit-variety').value=idea.name;
    modalState.drafts=selectRecipeIngredients(modalState.drafts,idea.ingredients);
    $('builder-idea').value='';
    renderToppings();
    updateEditor();
  });
  $('edit-builder').addEventListener('change',()=>{
    if(builderMode())applyNameMatch();
    else{try{$('edit-price').value=(recipeTotal(validateRecipe({basePriceCents:cents($('edit-price').value),toppings:modalState.drafts.filter(t=>t.included).map(t=>({name:t.name,priceCents:cents(t.price,true)}))}))/100).toFixed(2).replace('.',',');}catch{}modalState.preset=null;$('builder-source').value='';}
    updateEditor();
  });
  for(const id of ['edit-shop','edit-width','edit-height','edit-price']) $(id).addEventListener('input',updateEditor);
  $('edit-shape').addEventListener('change',()=>{$('edit-width').value=$('edit-shape').value==='round'?'30':'40';$('edit-height').value='60';updateEditor();});
  $('builder-source').addEventListener('change',()=>{
    const preset=(catalog.builderPresets??[]).find(p=>p.id===$('builder-source').value);modalState.preset=preset??null;
    if(preset){modalState.drafts=applyRecipePreset(modalState.drafts,preset);for(const name of common)if(!modalState.drafts.some(t=>ingredientKey(t.name)===ingredientKey(name)))modalState.drafts.push({name,price:'',included:false});$('edit-shape').value=preset.size.shape;$('edit-width').value=preset.size.widthCM;$('edit-height').value=preset.size.heightCM;$('edit-shop').value=preset.shop;$('edit-price').value=(preset.basePriceCents/100).toFixed(2).replace('.',',');renderToppings();}
    updateEditor();
  });
  $('offer-form').addEventListener('submit',saveEditor);renderToppings();updateEditor();
}
function builderMode(){return $('edit-builder').checked;}
function editorSuggestions(){return nameSuggestions(catalog.nameSuggestions??[],library.offers);}
function applyNameMatch(){const match=matchPizzaName($('edit-variety').value,editorSuggestions());if(match&&match.hasRecipe!==false&&!modalState.drafts.some(t=>t.included)){modalState.drafts=selectRecipeIngredients(modalState.drafts,match.ingredients);renderToppings();}}
function renderNameSuggestions(){
  const builder=builderMode(),q=ingredientFold($('edit-variety').value),items=editorSuggestions();$('name-suggestions').hidden=!builder;
  $('variety-title').textContent=builder?'Name deiner Pizza':'Pizzasorte';
  if(!builder)return;
  const match=matchPizzaName(q,items),count=library.offers.filter(o=>ingredientFold(o.variety)===ingredientFold(match?.name??q)).length;
  $('name-suggestions').innerHTML=`<div class="recipe-suggestions">${items.filter(s=>q&&ingredientFold(s.name).includes(q)).slice(0,3).map(s=>`<button type="button" data-action="recipe-name" data-value="${esc(s.name)}"><strong>${esc(s.name)}</strong><span>${esc(s.hasRecipe===false?'Beläge selbst auswählen':s.ingredients.join(', ')||'Margherita-Basis')}</span></button>`).join('')}</div>${match?`<p class="fine">${match.hasRecipe===false?'Name erkannt · Beläge selbst auswählen':`Rezeptvorschlag · ${count} passende Angebote`}</p>`:''}`;
}
function renderToppings(){
  $('topping-list').innerHTML=(catalog.ingredientGroups??[]).map(group=>{
    const items=modalState.drafts.map((t,i)=>({t,i})).filter(({t})=>ingredientGroup(t.name,catalog.ingredientGroups)===group.id).sort((a,b)=>a.t.name.localeCompare(b.t.name,'de'));
    if(!items.length)return '';
    return `<section class="ingredient-group"><h4>${esc(group.title)}</h4><div class="ingredient-group-grid">${items.map(({t,i})=>`<div class="topping-row"><label class="toggle"><input type="checkbox" data-topping="${i}" data-field="included" ${t.included?'checked':''}><span class="ingredient-slot">${ingredientSymbol(t.name)}</span><span>${esc(t.name||'Eigene Zutat')}</span></label>${t.included?`<div class="form-grid">${t.custom?`<label>Name der Zutat<input data-topping="${i}" data-field="name" value="${esc(t.name)}" autocomplete="off"></label>`:''}<label>Aufpreis (€)<input data-topping="${i}" data-field="price" value="${esc(t.price)}" inputmode="decimal" placeholder="Preis eintragen"></label></div>`:''}</div>`).join('')}</div></section>`;
  }).join('');
  $('topping-list').querySelectorAll('input').forEach(input=>input.addEventListener('input',()=>{
    const index=Number(input.dataset.topping),t=modalState.drafts[index];t[input.dataset.field]=input.dataset.field==='included'?input.checked:input.value;
    if(input.dataset.field==='name'){input.closest('.topping-row').querySelector('.toggle>span:last-child').textContent=input.value||'Eigene Zutat';input.closest('.topping-row').querySelector('.ingredient-slot').innerHTML=ingredientSymbol(input.value);}
    if(input.dataset.field==='included'){renderToppings();$('topping-list').querySelector(`[data-topping="${index}"][data-field="included"]`).focus({preventScroll:true});}
    updateEditor();
  }));
}
function readEditor() {
  const shape=$('edit-shape').value,size={shape,widthCM:dimension($('edit-width').value),heightCM:shape==='round'?0:dimension($('edit-height').value)};
  const recipe=builderMode()?validateRecipe({basePriceCents:cents($('edit-price').value),toppings:modalState.drafts.filter(t=>t.included).map(t=>({name:t.name,priceCents:cents(t.price,true)}))}):null;
  return {size,priceCents:recipe?recipeTotal(recipe):cents($('edit-price').value),recipe};
}
function updateEditor() {
  const round=$('edit-shape').value==='round',builder=builderMode();$('height-label').hidden=round;$('width-title').textContent=round?'Durchmesser (cm)':'Breite (cm)';
  $('builder-presets').hidden=!builder;$('topping-section').hidden=!builder;$('idea-picker').hidden=!builder;
  $('price-heading').textContent=builder?'3 · Margherita-Basis und Gesamtpreis':'3 · Gesamtpreis und Ergebnis';$('price-title').textContent=builder?'Preis der Margherita-Basis (€)':'Gesamtpreis (€)';
  const preset=modalState.preset;$('builder-size-note').hidden=!builder||!preset||(round&&Number($('edit-width').value.replace(',','.'))===preset.size.widthCM);
  $('editor-art').innerHTML=artworkThumbnail(builder?recipeArtwork(modalState.drafts.filter(t=>t.included).map(t=>t.name)):artworkImage($('edit-variety').value.trim()));
  renderNameSuggestions();
  $('presets').innerHTML=round?catalog.diameters.map(d=>`<button type="button" data-action="diameter" data-value="${d}" aria-pressed="${Number($('edit-width').value.replace(',','.'))===d}">${Number($('edit-width').value.replace(',','.'))===d?'✓ ':''}${d} cm</button>`).join(''):'<button type="button" data-action="tray" data-value="33,46">33 × 46 cm</button><button type="button" data-action="tray" data-value="40,60">40 × 60 cm</button>';
  try {const draft=readEditor();$('live-preview').innerHTML=`${draft.recipe?`<p>Basis + gewählte Beläge: ${esc(money(draft.priceCents))}</p><p class="fine">${esc(recipeSummary(draft.recipe))}</p>`:''}<p>Fläche: ${number(area(draft.size))} dm²</p><strong>${esc(unit(draft.priceCents/100/area(draft.size)))}</strong>`;$('save-offer').disabled=!$('edit-shop').value.trim()||!$('edit-variety').value.trim();$('editor-error').textContent=$('save-offer').disabled?'Zum Speichern fehlen noch Sorte oder Geschäft.':'';}
  catch(error){$('save-offer').disabled=true;$('live-preview').textContent=$('edit-price').value?error.message:'Flächenpreis erscheint nach der Preiseingabe.';}
}
function saveEditor(event) {
  event.preventDefault();
  try {
    const original=modalState.original,draft=readEditor(),current=original?library.offers.find(o=>o.id===original.id):null;
    if(original&&JSON.stringify(current)!==JSON.stringify(original))throw Error('Dieses Angebot wurde in einem anderen Fenster geändert. Bitte öffne es erneut oder verwende eine neue Vorlage.');
    let offer=validateOffer({...draft,id:original?.id??crypto.randomUUID(),variety:(builderMode()?matchPizzaName($('edit-variety').value,editorSuggestions())?.name:null)??$('edit-variety').value,shop:$('edit-shop').value,isExample:original?.isExample===true&&!draft.recipe,isFavorite:original?.isFavorite??false,rating:original?.rating??null,exampleSnapshot:null});
    if(original&&offer.variety===original.variety&&offer.shop===original.shop&&JSON.stringify(offer.size)===JSON.stringify(original.size)&&offer.priceCents===original.priceCents&&JSON.stringify(offer.recipe)===JSON.stringify(original.recipe)&&offer.rating===original.rating)offer=original;
    const updated=library.offers.some(o=>o.id===offer.id)?library.offers.map(o=>o.id===offer.id?offer:o):[...library.offers,offer];
    if(change(updated))closeModal();
  }catch(error){$('editor-error').textContent=error.message;}
}

function confirmAction(title,text,label,callback) {
  openModal(title,`<p>${esc(text)}</p><div class="dialog-actions"><button data-action="close">Abbrechen</button><button id="confirm-action" class="primary">${esc(label)}</button></div>`,{type:'confirm'});
  $('confirm-action').addEventListener('click',()=>{if(callback()!==false)closeModal();});
}
function openData() {
  let previous=false; try{previous=storage.getItem(library.key+'.previous')!==null;}catch{}
  openModal('Daten & Hilfe',`<section class="data-section"><h3>Deine Angebote</h3><dl class="metrics"><dt>Eigene Angebote</dt><dd>${library.offers.filter(o=>!o.isExample).length}</dd><dt>Beispiele</dt><dd>${library.offers.filter(o=>o.isExample).length}</dd></dl><div class="button-row"><button data-action="export" ${library.failed?'disabled':''}>Sicherung exportieren</button><button data-action="import">Sicherung importieren</button></div><input id="backup-file" type="file" accept=".json,application/json" hidden><p>Die JSON-Datei enthält Angebote und Favoriten. Du kannst sie auch in die Apple-App importieren. Beim Zusammenführen bleiben vorhandene Angebote unverändert.</p></section><section class="data-section"><h3>Rückgängig und Wiederherstellung</h3><div class="button-row"><button data-action="undo-data" ${!library.undo?'disabled':''}>Letzte Listenänderung rückgängig</button><button data-action="restore" ${!previous?'disabled':''}>Vorherigen Stand wiederherstellen</button></div><p>Vor jedem Speichern bleibt ein vorheriger gültiger Stand erhalten. Beim Wiederherstellen wird die bisherige Datei separat im Browser gesichert. Gegen Geräteverlust hilft zusätzlich ein exportiertes Backup. Private Browserfenster oder das Löschen von Browserdaten können die gespeicherten Listen entfernen.</p></section><section class="data-section"><h3>Beispielangebote</h3><div class="button-row"><button data-action="refresh-examples" ${library.failed||!catalog.examples.length?'disabled':''}>Beispiele hinzufügen oder aktualisieren</button><button data-action="remove-examples" ${library.failed||!library.offers.some(o=>o.isExample)?'disabled':''}>Beispiele entfernen</button></div><p>${catalog.examples.length} gespeicherte Menüpreise mit neutralen Geschäftsnamen, Abruf ${esc(catalog.snapshotDate)}. Keine Live-Preise. Eigene Angebote bleiben beim Aktualisieren erhalten.</p><a href="./sources.html">Alle Beispielquellen ansehen</a></section><section class="data-section"><h3>Darstellung und Hilfe</h3><label>Darstellung<select id="theme-choice"><option value="system">Wie das System</option><option value="light">Hell</option><option value="dark">Dunkel</option></select></label><p>Deine Angebote werden lokal in diesem Browser gespeichert. Es gibt keine automatische Synchronisierung. Die Seite läuft ohne Anmeldung, Werbe- oder Analysedienste und ohne externe Schriftarten. GitHub Pages stellt die Dateien bereit und verarbeitet dabei technische Zugriffsdaten.</p><div class="button-row"><button data-action="math">So funktioniert die Rechnung</button><a class="button" href="https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement">GitHubs Datenschutzerklärung</a></div><p>Du kannst die Seite auf dem Home-Bildschirm installieren. Nach dem ersten vollständigen Laden funktioniert der Rechner auch offline. Import und Export bleiben manuell.</p></section><div class="dialog-actions"><button data-action="close">Fertig</button></div>`,{type:'data'});
  $('theme-choice').value=document.documentElement.dataset.theme??'system';
  $('theme-choice').addEventListener('change',()=>{ const theme=$('theme-choice').value; try{storage.setItem('pizza2.web.theme',theme);}catch{notify('Die Darstellung konnte nicht gespeichert werden.',true);} if(theme==='system')delete document.documentElement.dataset.theme;else document.documentElement.dataset.theme=theme; });
  $('backup-file').addEventListener('change',async event=>{
    const file=event.target.files?.[0]; if(!file)return;
    try{if(file.size>MAX_BYTES)throw Error('Die Datei darf höchstens 5 MB groß sein.');const incoming=decodeBackup(await file.text());reviewImport(incoming);}catch(error){notify(error.message,true);}
  });
}
function reviewImport(incoming) {
  const plan=importPlan(library.failed?[]:library.offers,incoming), recovering=library.failed;
  openModal('Import prüfen',`<dl class="metrics"><dt>Neue Angebote</dt><dd>${plan.additions.length}</dd><dt>Bereits vorhanden</dt><dd>${plan.unchanged}</dd><dt>Abweichende vorhandene Einträge</dt><dd>${plan.conflicts}</dd></dl><p class="notice">${recovering?'Die gespeicherte Liste ist nicht lesbar. Diese Sicherung wird als neue Liste wiederhergestellt. Der bisherige Inhalt bleibt separat im Browser erhalten.':'Vorhandene Angebote und Favoriten werden nicht überschrieben. Einträge mit derselben Kennung und anderen Werten bleiben unverändert. Nur neue Angebote kommen hinzu.'}</p>${!plan.additions.length?'<p>Es gibt nichts Neues zu importieren.</p>':''}<div class="dialog-actions"><button data-action="data">Abbrechen</button><button id="confirm-import" class="primary" ${!plan.additions.length&&!recovering?'disabled':''}>${recovering?'Wiederherstellen':'Importieren'}</button></div>`,{type:'import'});
  $('confirm-import').addEventListener('click',()=>{
    try{if(library.failed){library.restore(incoming);render();}else{const fresh=importPlan(library.offers,incoming);if(!change([...library.offers,...fresh.additions],true,`${fresh.additions.length} neue Angebote importiert.`))return;}closeModal();notify('Die Sicherung wurde übernommen.');}catch(error){notify(error.message,true);}
  });
}
function exportBackup() {
  try{const blob=new Blob([encodeBackup(library.offers)],{type:'application/json'}),url=URL.createObjectURL(blob),link=document.createElement('a');link.href=url;link.download=`Pizza2-Sicherung-${new Date().toISOString().slice(0,10)}.json`;link.click();setTimeout(()=>URL.revokeObjectURL(url),30000);notify('Der Download deiner Sicherung wurde gestartet.');}catch(error){notify(error.message,true);}
}
function openMath() {
  openModal('So wird gerechnet',`<div class="math-content"><h3>Eine gemeinsame Größe: dm²</h3><p>Ein Quadratdezimeter ist eine Fläche von 10 × 10 cm, also 100 cm².</p><p>Der Durchmesser allein vergleicht keine Flächen. Pro cm² wären die Beträge oft nur etwa 0,01 oder 0,02 €. Mit zum Beispiel 1 bis 2 €/dm² lassen sich Unterschiede leichter einordnen. Außerdem steigen die Preise größerer Pizzen nicht immer im selben Verhältnis wie ihre Fläche. Dafür gibt es diesen gemeinsamen Maßstab.</p><h3>Runde Pizza</h3><p class="formula">Fläche in dm² = π × (Durchmesser in cm ÷ 2)² ÷ 100</p><h3>Rechteckiges Blech</h3><p class="formula">Fläche in dm² = Breite in cm × Länge in cm ÷ 100</p><h3>Dein Vergleichspreis</h3><p class="formula">€/dm² = Gesamtpreis in € ÷ Fläche in dm²</p><p>Eine Pizza mit 30 cm Durchmesser hat etwa 7,07 dm². Bei 9 € ergibt das etwa 1,27 €/dm². Ein Blech mit 40 × 60 cm hat 24 dm².</p><p>Für die Rangfolge verwenden wir ungerundete Werte. Nur die Anzeige rundet auf zwei Nachkommastellen. Belag, Dicke, Rand, Geschmack und Qualität werden nicht bewertet.</p><h3>Direktvergleich mit Lieferung</h3><p class="formula">Gesamtfläche = Stückzahl × Fläche einer Pizza<br>Gesamtpreis = Stückzahl × Einzelpreis + einmalige Lieferkosten<br>Flächenpreis = Gesamtpreis ÷ Gesamtfläche</p><p>Prozentwerte vergleichen den Flächenpreis, nicht denselben Einkaufsbetrag. Mindestbestellwerte, Rabatte und gemischte Warenkörbe sind nicht enthalten.</p></div><div class="dialog-actions"><button data-action="close">Fertig</button></div>`,{type:'math'});
}
function openComparison() {
  const chosen=state.selected.map(id=>library.offers.find(o=>o.id===id)).filter(Boolean);if(chosen.length!==2)return;
  const reference=Math.max(...chosen.flatMap(o=>[o.size.widthCM,o.size.heightCM]));
  openModal('Direktvergleich',`<p class="muted">Pro Bestellung kannst du mehrere Pizzen derselben Größe und einmalige Lieferkosten einrechnen. Die gespeicherten Angebote bleiben unverändert.</p><div class="comparison-grid" style="margin-top:20px">${chosen.map((o,i)=>`<section class="order-card"><div class="offer-head">${offerArtwork(o)}<h3>Bestellung ${i?'B':'A'}</h3></div><h3>${esc(o.variety)}</h3><p class="muted">${esc(o.shop)}</p>${o.recipe?`<p class="fine">${esc(recipeSummary(o.recipe))}</p>`:''}${badge(o)}<p>${esc(sizeLabel(o.size))} · ${esc(money(o.priceCents))} pro Stück</p><label>Stückzahl<input id="quantity-${i}" type="number" min="1" max="100" inputmode="numeric" value="1"></label><label>Lieferkosten einmalig (€)<input id="delivery-${i}" type="text" inputmode="decimal" value="0"></label><div id="order-result-${i}"></div></section>`).join('')}</div><p id="compare-result" class="compare-result" aria-live="polite"></p><section class="size-visual"><h3>Größen im selben Maßstab</h3><div class="outlines">${chosen.map((o,i)=>`<div><div class="outline-holder"><div class="outline ${o.size.shape}" style="width:${o.size.widthCM/reference*100}px;height:${(o.size.shape==='round'?o.size.widthCM:o.size.heightCM)/reference*100}px" aria-hidden="true"></div></div><p class="fine">${i?'B':'A'}: ${esc(sizeLabel(o.size))}</p></div>`).join('')}</div><p class="fine">Die Umrisse zeigen jeweils eine Pizza, unabhängig von der bestellten Stückzahl. Eine doppelt so breite runde Pizza hat die vierfache Fläche.</p></section><p class="formula">Gesamtfläche = Stückzahl × Fläche einer Pizza<br>Gesamtpreis = Stückzahl × Einzelpreis + Lieferkosten<br>Flächenpreis = Gesamtpreis ÷ Gesamtfläche</p><p class="fine">Belag, Dicke, Rand, Geschmack, Rabatte und Mindestbestellwert sind nicht berücksichtigt.${chosen[0].variety!==chosen[1].variety?' Du vergleichst verschiedene Sorten.':''}</p><div class="dialog-actions"><button id="share-comparison">Vergleich teilen</button><button data-action="close">Zur Übersicht</button></div><textarea id="share-fallback" aria-label="Vergleichstext zum Kopieren" hidden readonly rows="8"></textarea>`,{type:'comparison',chosen,summary:''});
  for(const i of [0,1]) for(const prefix of ['quantity','delivery']) $(prefix+'-'+i).addEventListener('input',updateComparison);
  $('share-comparison').addEventListener('click',async()=>{
    const text=modalState.summary;
    try{if(navigator.share){await navigator.share({title:'Pizza², mein Vergleich',text});}else if(navigator.clipboard&&window.isSecureContext){await navigator.clipboard.writeText(text);notify('Der Vergleich wurde kopiert.');}else{throw Error();}}
    catch(error){if(error.name==='AbortError')return;$('share-fallback').value=text;$('share-fallback').hidden=false;$('share-fallback').focus();$('share-fallback').select();notify('Du kannst den Vergleichstext hier kopieren.');}
  }); updateComparison();
}
function updateComparison() {
  try{
    const values=modalState.chosen.map((o,i)=>{const text=$('quantity-'+i).value;if(!/^\d+$/.test(text))throw Error('Bitte gib eine ganze Stückzahl von 1 bis 100 ein.');return order(o,Number(text),cents($('delivery-'+i).value||'0',true));});
    values.forEach((value,i)=>{$('order-result-'+i).innerHTML=`<dl class="metrics"><dt>Gesamt</dt><dd>${esc(money(value.totalCents))}</dd><dt>Fläche</dt><dd>${number(value.areaDM2)} dm²</dd></dl><p class="unit">${esc(unit(value.eurosPerDM2))}</p>`;});
    const best=values[0].eurosPerDM2<values[1].eurosPerDM2?0:1,other=1-best;
    const result=Math.abs(values[0].eurosPerDM2-values[1].eurosPerDM2)<1e-10?'Beide Bestellungen haben denselben Flächenpreis.':`Bestellung ${best?'B':'A'} kostet pro dm² ${number((1-values[best].eurosPerDM2/values[other].eurosPerDM2)*100)} % weniger. Lieferkosten sind bereits eingerechnet.`;
    $('compare-result').textContent=result; $('share-comparison').disabled=false;
    modalState.summary='Pizza², mein Vergleich\n'+modalState.chosen.map((o,i)=>`${i?'B':'A'}: ${o.variety}${o.recipe?' (Beleger, selbst zusammengestellt; '+recipeSummary(o.recipe)+')':''}, ${o.shop}, ${$('quantity-'+i).value} × ${sizeLabel(o.size)}, insgesamt ${money(values[i].totalCents)}, ${unit(values[i].eurosPerDM2)}`).join('\n')+'\n'+result+(modalState.chosen.some(o=>o.isExample)?'\nMit Beispielangeboten, keine Live-Preise.':'')+'\nFlächenvergleich ohne Bewertung von Belag, Dicke und Qualität.';
  }catch(error){$('compare-result').textContent=error.message;$('share-comparison').disabled=true;for(const i of [0,1])$('order-result-'+i).textContent='Eingaben bitte prüfen.';}
}
async function action(name,id,value) {
  const offer=library.offers.find(o=>o.id===id);
  switch(name){
    case 'new':openEditor();break;
    case 'builder':openEditor(null,false,true);break;
    case 'edit':if(offer)openEditor(offer);break;
    case 'template':if(offer)openEditor(offer,true);break;
    case 'editor-info':openEditorInfo(value);break;
    case 'recipe-name':$('edit-variety').value=value;applyNameMatch();updateEditor();break;
    case 'favorite':if(offer)change(library.offers.map(o=>o.id===id?{...o,isFavorite:!o.isFavorite}:o),false,offer.isFavorite?'Aus Favoriten entfernt.':'Als Favorit gespeichert.');break;
    case 'rating':{if(!offer)break;const stars=Number(value);if(!Number.isInteger(stars)||stars<1||stars>5)break;const next=offer.rating===stars?null:stars;const message=next===null?`Bewertung für ${offer.variety} entfernt.`:`${offer.variety} mit ${next} ${next===1?'Stern':'Sternen'} bewertet.`;change(library.offers.map(o=>o.id===id?{...o,rating:next}:o),false,message);break;}
    case 'select':if(state.selected.includes(id))state.selected=state.selected.filter(v=>v!==id);else if(state.selected.length<2)state.selected.push(id);renderResults();break;
    case 'clear-selection':state.selected=[];renderResults();break;
    case 'compare':openComparison();break;
    case 'data':openData();break;
    case 'math':openMath();break;
    case 'reset':resetFilters();break;
    case 'close':closeModal();break;
    case 'add-topping':if(modalState.drafts.length<50){modalState.drafts.push({name:'',price:'',included:true,custom:true});renderToppings();updateEditor();}break;
    case 'diameter':$('edit-width').value=value;updateEditor();break;
    case 'tray':[$('edit-width').value,$('edit-height').value]=value.split(',');updateEditor();break;
    case 'examples':if(!catalog.examples.length){notify('Die Beispiele sind gerade nicht verfügbar.',true);break;}change(replaceExamples(library.offers,catalog.examples),true,'Beispielangebote hinzugefügt.');break;
    case 'refresh-examples':confirmAction('Beispiele aktualisieren?','Vorhandene Beispielpreise werden ersetzt. Eigene Angebote und Favoriten bleiben erhalten. Die Änderung lässt sich rückgängig machen.','Aktualisieren',()=>change(replaceExamples(library.offers,catalog.examples),true,'Beispielangebote aktualisiert.'));break;
    case 'delete':if(offer)confirmAction('Angebot entfernen?',`${offer.variety}, ${offer.shop}. Du kannst das Entfernen rückgängig machen.`,'Entfernen',()=>change(library.offers.filter(o=>o.id!==id),true,'Angebot entfernt.'));break;
    case 'remove-examples':confirmAction('Beispiele entfernen?','Eigene Angebote bleiben erhalten. Du kannst das Entfernen rückgängig machen.','Beispiele entfernen',()=>change(library.offers.filter(o=>!o.isExample),true,'Beispiele entfernt.'));break;
    case 'undo':case 'undo-data':try{library.undoChange();render();notify('Die Listenänderung wurde rückgängig gemacht.');if(name==='undo-data')openData();}catch(error){notify(error.message,true);}break;
    case 'restore':confirmAction('Vorherigen Stand wiederherstellen?','Die aktuelle Liste wird ersetzt. Der bisherige Inhalt bleibt zusätzlich als Wiederherstellungskopie im Browser gespeichert.','Wiederherstellen',()=>{try{library.restorePrevious();render();notify('Vorheriger Stand wiederhergestellt.');return true;}catch(error){notify(error.message,true);return false;}});break;
    case 'export':exportBackup();break;
    case 'import':$('backup-file').click();break;
  }
}
document.addEventListener('click',event=>{const target=event.target.closest('button[data-action]');if(target&&!target.disabled)action(target.dataset.action,target.dataset.id,target.dataset.action==='rating'?target.dataset.stars:target.dataset.value).catch(error=>notify(error.message,true));});
$('new-offer').addEventListener('click',()=>openEditor());$('open-data').addEventListener('click',openData);$('reset-filters').addEventListener('click',resetFilters);
$('search').addEventListener('input',()=>{state.query=$('search').value;renderResults();});
for(const [id,key] of [['variety-filter','variety'],['shop-filter','shop'],['scope-filter','scope'],['sort-filter','sort']]) $(id).addEventListener('change',()=>{state[key]=$(id).value;renderResults();});
$('favorite-filter').addEventListener('change',()=>{state.favorites=$('favorite-filter').checked;renderResults();});
$('budget-filter').addEventListener('input',()=>{try{state.maximum=$('budget-filter').value.trim()?cents($('budget-filter').value):null;$('budget-error').hidden=true;}catch(error){state.maximum=null;$('budget-error').textContent=error.message+' Der Filter greift erst bei einem gültigen Betrag.';$('budget-error').hidden=false;}renderResults();});
window.addEventListener('storage',event=>{if(event.key===library.key){library=new Library(storage);render();if(modalState?.type==='data')openData();notify('Die Liste wurde in einem anderen Browserfenster geändert. Offene Eingaben bleiben erhalten.');}});
render();
if('serviceWorker' in navigator && location.protocol==='https:') window.addEventListener('load',()=>navigator.serviceWorker.register('./sw.js').catch(()=>{}));

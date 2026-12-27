import {ingredientGroup,matchPizzaName,nameSuggestions,selectRecipeIngredients,applyRecipePreset,ingredientKey} from '../core.mjs';
import {ingredientGlyphSVG} from '../ingredient-art.mjs';
import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {area,unitPrice,cents,dimension,order,rank,validateOffers,encodeBackup,decodeBackup,importPlan,Library,replaceExamples,escapeHTML,validateOffer,validateRecipe,recipeTotal,recipeSummary,MAX_BYTES} from '../core.mjs';
const catalog=JSON.parse(readFileSync(new URL('../data/catalog.json',import.meta.url)));
const samples=validateOffers(catalog.examples);
function storage(){const map=new Map();return {getItem:k=>map.get(k)??null,setItem:(k,v)=>map.set(k,v),map};}
test('all Swift calculation vectors match JavaScript, including custom dimensions and trays',()=>{
 for(const v of catalog.vectors){const offer={size:v,priceCents:v.priceCents};assert.ok(Math.abs(area(v)-v.areaDM2)<1e-10);assert.ok(Math.abs(unitPrice(offer)-v.eurosPerDM2)<1e-10);}
});
test('menu data are complete, neutral and finite',()=>{const legacy=samples.filter(o=>o.exampleSnapshot==='14.12.2026');const newSamples=samples.filter(o=>o.exampleSnapshot==='27.12.2026');assert.equal(legacy.length,51);assert.ok(newSamples.length>0);assert.ok(catalog.varieties.length>=16);assert.equal(new Set(legacy.map(o=>o.shop)).size,6);assert.ok(samples.every(o=>o.shop.startsWith('Beispiel Pizzeria ')&&Number.isFinite(unitPrice(o))));assert.equal(samples.filter(o=>o.isFavorite).length,3);});
test('decimal parsing preserves exact cents and rejects ambiguous or invalid inputs',()=>{assert.equal(cents('9,90'),990);assert.equal(cents('12.5'),1250);assert.equal(cents('0',true),0);assert.equal(cents('100000'),10000000);for(const v of ['0','-1','1,234','1.000,00','NaN','Infinity','3e2','100001'])assert.throws(()=>cents(v));assert.equal(dimension('28,5'),28.5);for(const v of ['0','0.01','1001','Infinity','NaN','1e2'])assert.throws(()=>dimension(v));});
test('delivery is charged once per complete order and can change the best value',()=>{const p=samples[0];const a=order(p,3,250);assert.equal(a.totalCents,p.priceCents*3+250);assert.equal(a.areaDM2,area(p.size)*3);assert.equal(a.eurosPerDM2,a.totalCents/100/a.areaDM2);const cheaper={...p,priceCents:800},other={...p,priceCents:900};assert.ok(unitPrice(cheaper)<unitPrice(other));assert.ok(order(cheaper,1,300).eurosPerDM2>order(other).eurosPerDM2);for(const q of [0,-1,1.5,101,Infinity])assert.throws(()=>order(p,q));for(const fee of [-1,100001,NaN])assert.throws(()=>order(p,1,fee));});
test('combined filters and sort orders preserve a correct ranking',()=>{const chicken=rank(samples,{query:'HAHNCHEN',favorites:true,maximum:1000,scope:'examples'});assert.equal(chicken.length,2);assert.ok(chicken.every(o=>o.variety.includes('Hähnchen')&&o.priceCents<=1000));assert.equal(rank(samples,{scope:'own'}).length,0);const total=rank(samples,{sort:'totalPrice'}),big=rank(samples,{sort:'area'});assert.equal(total[0].priceCents,Math.min(...samples.map(o=>o.priceCents)));assert.equal(area(big[0].size),Math.max(...samples.map(o=>area(o.size))));});
test('native-compatible JSON and old raw lists round-trip and normalize UUID case',()=>{assert.deepEqual(decodeBackup(encodeBackup(samples)),samples);assert.deepEqual(decodeBackup(JSON.stringify(samples)),samples);const older={...samples[0],id:samples[0].id.toLowerCase()};delete older.isFavorite;delete older.exampleSnapshot;const restored=decodeBackup(JSON.stringify([older]));assert.equal(restored[0].id,samples[0].id);assert.equal(restored[0].isFavorite,false);});
test('malformed, future, oversized, duplicate and invalid-price backups are rejected',()=>{for(const text of ['no json','{}',JSON.stringify({format:'Pizza2',version:2,offers:samples}),JSON.stringify([samples[0],samples[0]]),JSON.stringify([{...samples[0],priceCents:-1}]),' '.repeat(MAX_BYTES+1)])assert.throws(()=>decodeBackup(text));});
test('merge is idempotent and protects existing favorites and edited offers',()=>{const base=samples[0],changed={...base,isFavorite:!base.isFavorite},clone={...base,id:crypto.randomUUID().toUpperCase()};const plan=importPlan([base],[changed,clone,samples[1]]);assert.equal(plan.conflicts,1);assert.equal(plan.unchanged,1);assert.deepEqual(plan.additions,[samples[1]]);assert.equal(importPlan(samples,samples).additions.length,0);});
test('backup metadata matches native import while legacy arrays remain valid',()=>{const backup=JSON.parse(encodeBackup([samples[0]]));for(const bad of [{...backup,createdAt:undefined},{...backup,createdAt:27}])assert.throws(()=>decodeBackup(JSON.stringify(bad)));assert.equal(decodeBackup(JSON.stringify([samples[0]])).length,1);assert.equal(decodeBackup(JSON.stringify(backup)).length,1);});
test('exported Beleger selection has 50 to 80 distinct ideas with no prices',()=>{const ideas=catalog.nameSuggestions;assert.ok(ideas.length>=50&&ideas.length<=80);assert.equal(new Set(ideas.map(i=>i.name)).size,ideas.length);assert.ok(ideas.every(i=>i.hasRecipe&&Array.isArray(i.ingredients)&&!Object.hasOwn(i,'priceCents')));});
test('storage, undo and restart preserve data',()=>{const disk=storage(),lib=new Library(disk);lib.save(samples);lib.save([],true);assert.equal(lib.offers.length,0);assert.equal(decodeBackup(disk.getItem(lib.key+'.previous')).length,samples.length);lib.undoChange();assert.deepEqual(lib.offers,samples);assert.deepEqual(new Library(disk).offers,samples);});
test('failed writes do not change memory or the main saved list',()=>{const disk=storage(),lib=new Library(disk);lib.save(samples);const before=disk.getItem(lib.key);const write=disk.setItem;disk.setItem=(k,v)=>{if(k===lib.key)throw Error('quota exceeded');write(k,v);};assert.throws(()=>lib.save([]));assert.deepEqual(lib.offers,samples);assert.equal(disk.getItem(lib.key),before);});
test('a stale browser tab cannot overwrite another tab',()=>{const disk=storage(),a=new Library(disk),b=new Library(disk);a.save(samples);assert.throws(()=>b.save([]));assert.equal(decodeBackup(disk.getItem(a.key)).length,samples.length);});
test('unreadable original is preserved when restoring a valid backup',()=>{const disk=storage();disk.setItem('pizza2.web.offers.v1','damaged original');const lib=new Library(disk);assert.equal(lib.failed,true);assert.throws(()=>lib.save(samples));lib.restore(samples);assert.equal(lib.failed,false);assert.equal(lib.offers.length,samples.length);assert.ok([...disk.map.entries()].some(([k,v])=>k.includes('.recovery.')&&v==='damaged original'));});
test('refresh preserves own offers and favorite preferences',()=>{const current=[{...samples[0],isFavorite:true},{...samples[1],isExample:false,id:crypto.randomUUID().toUpperCase()}];const refreshed=replaceExamples(current,samples);assert.equal(refreshed.length,samples.length+1);assert.equal(refreshed[0].isExample,false);assert.equal(refreshed[1].isFavorite,true);});
test('HTML escaping treats imported names as text',()=>{const input='<img src=x onerror="alert(1)">';assert.equal(escapeHTML(input),'&lt;img src=x onerror=&quot;alert(1)&quot;&gt;');});

test('Beleger includes basis and each ingredient once, and survives native-compatible backups',()=>{
 const recipe=validateRecipe({basePriceCents:690,toppings:[{name:'Brokkoli',priceCents:100},{name:'Hähnchenbrustfilet',priceCents:200}]});
 const offer=validateOffer({...samples[0],id:crypto.randomUUID(),variety:'Beleger',priceCents:990,recipe});
 assert.equal(recipeTotal(recipe),990);assert.equal(order(offer,2,300).totalCents,2280);
 assert.deepEqual(decodeBackup(encodeBackup([offer])),[offer]);assert.equal(rank([offer],{query:'Brokkoli'}).length,1);
 assert.match(recipeSummary(recipe),/Margherita/);
 assert.throws(()=>validateOffer({...offer,priceCents:690}));
});
test('Beleger rejects duplicate ingredients, negative fees and overflowing totals',()=>{
 for(const toppings of [[{name:'Salami',priceCents:-1}],[{name:'',priceCents:0}],[{name:'Salami',priceCents:100},{name:'salami',priceCents:200}]])assert.throws(()=>validateRecipe({basePriceCents:850,toppings}));
 assert.throws(()=>validateRecipe({basePriceCents:10000000,toppings:[{name:'Extra',priceCents:1}]}));
 assert.equal(recipeTotal(validateRecipe({basePriceCents:850,toppings:[{name:'Knoblauch',priceCents:0}]})),850);
});
test('same total with different toppings remains two separate offers',()=>{
 const a=validateOffer({...samples[0],id:crypto.randomUUID(),variety:'Beleger',priceCents:1000,recipe:{basePriceCents:850,toppings:[{name:'Salami',priceCents:150}]}});
 const b=validateOffer({...a,id:crypto.randomUUID(),recipe:{basePriceCents:850,toppings:[{name:'Brokkoli',priceCents:150}]}});
 assert.equal(importPlan([a],[b]).additions.length,1);
});
test('Beleger presets preserve actual size-specific menu charges without invented Hollandaise',()=>{
 const g24=catalog.builderPresets.find(p=>p.id==='g-24'),g40=catalog.builderPresets.find(p=>p.id==='g-40');
 assert.equal(g24.basePriceCents,450);assert.equal(g40.basePriceCents,1390);
 assert.equal(g24.toppings.find(t=>t.name==='Brokkoli').priceCents,75);assert.equal(g40.toppings.find(t=>t.name==='Brokkoli').priceCents,200);
 assert.equal(g24.toppings.some(t=>t.name==='Sauce Hollandaise'),false);
});


test('names match known recipes and common spelling mistakes, own recipe names take precedence', () => {
  const defaults=catalog.nameSuggestions;
  assert.deepEqual(matchPizzaName(' hawaii ',defaults).ingredients,['Ananas','Schinken']);
  assert.equal(matchPizzaName('Hähnchen Brookoli Hollandiase',defaults).name,'Hähnchen Brokkoli Hollandaise');
  assert.equal(matchPizzaName('Meine Überraschung',defaults),undefined);
  const offer={...catalog.examples[0],variety:'Hawaii',recipe:{basePriceCents:500,toppings:[{name:'Ananas',priceCents:90}]},priceCents:590};
  assert.deepEqual(matchPizzaName('Hawaii',nameSuggestions(defaults,[offer])).ingredients,['Ananas']);
});
test('ingredient suggestions select one alias and keep missing toppings unpriced across business changes', () => {
  const drafts=[{name:'Hähnchenbrust',price:'2,00',included:true},{name:'Hähnchenbrustfilet',price:'',included:false},{name:'Salami',price:'1',included:true}];
  const selected=selectRecipeIngredients(drafts,['Hähnchenbrustfilet','Brokkoli','Sauce Hollandaise']);
  assert.equal(selected.filter(t=>t.included&&ingredientKey(t.name)==='chicken').length,1);
  assert.equal(selected.find(t=>t.name==='Salami').included,false);
  const next=applyRecipePreset(selected,catalog.builderPresets.find(p=>p.id==='g-28'));
  assert.equal(next.find(t=>t.name==='Hähnchenbrustfilet').price,'2,00');
  assert.equal(next.find(t=>t.name==='Sauce Hollandaise').price,'');
  assert.equal(next.find(t=>t.name==='Sauce Hollandaise').included,true);
  const hawaii=applyRecipePreset(selectRecipeIngredients([],['Ananas','Schinken']),catalog.builderPresets[0]);
  assert.equal(hawaii.find(t=>t.name==='Putenschinken').included,true);
  assert.equal(hawaii.find(t=>t.name==='Ananas').price,'');
  assert.notEqual(ingredientKey('Gorgonzola'),ingredientKey('Extra Käse'));
  assert.equal(ingredientKey('BBQ-Sauce'),'bbq');assert.equal(ingredientKey('Knoblauch-Sauce'),'garlic');assert.equal(ingredientKey('Sauce Hollandaise'),'hollandaise');
  assert.equal(Object.keys(catalog.sauceStyles).length,7);
});

test('ingredient groups classify aliases, keep sauces out of vegetables and retain unknown ingredients',()=>{
  const expected={'Hähnchenbrustfilet':'meat','Putenschinken':'meat','Scampi':'seafood','Thunfisch':'seafood','Ananas':'plants','Champignons':'plants','Extra Käse':'dairy','Ei':'dairy','Knoblauchsauce':'sauces','Sahnesauce':'sauces','Eigene Spezialität':'other','':'other'};
  for(const [name,group] of Object.entries(expected))assert.equal(ingredientGroup(name,catalog.ingredientGroups),group,name);
  assert.deepEqual(catalog.ingredientGroups.map(g=>g.id),['meat','seafood','plants','dairy','sauces','other']);
});

test('expanded catalog is shared, unique and all ingredients have a category',()=>{
  assert.equal(catalog.suggestedToppings.length,47);
  assert.equal(new Set(catalog.suggestedToppings).size,47);
  for(const name of ['Dönerfleisch','Spiegelei','Basilikum'])assert.ok(catalog.suggestedToppings.includes(name));
  assert.notEqual(ingredientKey('Ei'),ingredientKey('Spiegelei'));
  for(const name of catalog.suggestedToppings)assert.notEqual(ingredientGroup(name,catalog.ingredientGroups),'other',name);
  for(const name of ['Tomatensauce','Chilisauce','Joghurtsauce','Pesto'])assert.ok(catalog.sauceStyles[ingredientKey(name)]);
});

test('all suggested toppings have artwork and cheese varieties use distinct illustrations',()=>{
  for(const name of catalog.suggestedToppings){
    const key=ingredientKey(name);
    assert.ok(catalog.ingredientGlyphs[key]||catalog.ingredientArtwork[key]||catalog.sauceStyles[key],name);
  }
  const keys=['Extra Käse','Mozzarella','Gorgonzola','Feta','Parmesan','Cheddar'].map(ingredientKey);
  assert.equal(new Set(keys).size,6);
  assert.equal(new Set(keys.slice(1).map(k=>catalog.ingredientGlyphs[k].layers[0].path)).size,5);
});

test('shared glyph SVG preserves transparent cutouts and isolates gradient definitions',()=>{
  const a=ingredientGlyphSVG('pepper',catalog.ingredientGlyphs.pepper);
  const b=ingredientGlyphSVG('pepper',catalog.ingredientGlyphs.pepper);
  assert.match(a,/fill-rule="evenodd"/);
  assert.equal(catalog.ingredientGlyphs.pepper.layers[0].path.split('M ').length,3);
  assert.notEqual(a.match(/id="([^"]+)"/)[1],b.match(/id="([^"]+)"/)[1]);
  assert.ok(!a.includes('undefined'));
});

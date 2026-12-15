// Reuse the app's ingredient paths as a self-contained SVG suitable for GitHub Markdown.
import {readFile, mkdir, writeFile} from 'node:fs/promises';
import {ingredientGlyphSVG} from '../web/ingredient-art.mjs';
const root = new URL('../', import.meta.url);
const catalog = JSON.parse(await readFile(new URL('web/data/catalog.json', root)));
const keys = ['basil','cherryTomato','cheddar','salmon','pepper','artichoke','mozzarella','doner','jalapeno','mussel','parmesan','corn'];
const icons = keys.map((key,i) => {
  if (!catalog.ingredientGlyphs[key]) throw Error(`Missing ingredient: ${key}`);
  return `<g transform="translate(${i*76+12} 12)">${ingredientGlyphSVG(key,catalog.ingredientGlyphs[key]).replace('width="100%" height="100%"','width="60" height="60"')}</g>`;
}).join('\n');
const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="936" height="84" viewBox="0 0 936 84" role="img" aria-labelledby="title"><title id="title">Pizza² Zutaten: Basilikum, Tomaten, Cheddar, Lachs, Paprika, Artischocken, Mozzarella, Dönerfleisch, Jalapeños, Muscheln, Parmesan und Mais</title>\n${icons}\n</svg>\n`;
await mkdir(new URL('Branding/Readme/', root), {recursive:true});
await writeFile(new URL('Branding/Readme/ingredients.svg', root),svg);
console.log('Exported README ingredient artwork from the shared catalog.');

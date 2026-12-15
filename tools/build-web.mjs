import {cp,mkdir,readFile,readdir,rm,writeFile,stat} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import {createHash} from 'node:crypto';
const root=fileURLToPath(new URL('../',import.meta.url)),source=path.join(root,'web'),target=path.join(root,'build/web');
await rm(target,{recursive:true,force:true});await mkdir(target,{recursive:true});
await cp(source,target,{recursive:true,filter:file=>!file.startsWith(path.join(source,'tests'))});
const catalog=JSON.parse(await readFile(path.join(target,'data/catalog.json'),'utf8'));
for(const name of new Set(['PizzaLogo',...Object.values(catalog.artwork)]))await stat(path.join(target,'assets',name+'.png'));
const files=(await readdir(target,{recursive:true})).sort(),hash=createHash('sha256');
for(const file of files){if(file==='sw.js')continue;const full=path.join(target,file);if((await stat(full)).isFile())hash.update(file).update(await readFile(full));}
const id=hash.digest('hex').slice(0,16),sw=await readFile(path.join(target,'sw.js'),'utf8');
await writeFile(path.join(target,'sw.js'),sw.replace('__BUILD_ID__',id));
await writeFile(path.join(target,'.nojekyll'),'');
console.log(`Built Pizza² web app at build/web, offline cache ${id}.`);

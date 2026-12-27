import {mkdir,writeFile,readFile} from 'node:fs/promises';
import {spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {validateOffer,encodeBackup} from '../web/core.mjs';
const root=fileURLToPath(new URL('../',import.meta.url));
const catalog=JSON.parse(await readFile(new URL('../web/data/catalog.json',import.meta.url)));
const recipe={basePriceCents:690,toppings:[{name:'Brokkoli',priceCents:100},{name:'Hähnchenbrustfilet',priceCents:200}]};
const offer=validateOffer({...catalog.examples[0],id:crypto.randomUUID(),variety:'Hähnchen Brokkoli Hollandaise',priceCents:990,recipe});
await mkdir(new URL('../build/',import.meta.url),{recursive:true});
const output=new URL('../build/web-native-backup.json',import.meta.url);
await writeFile(output,encodeBackup([offer]));
const checked=spawnSync('swift',['run','PizzaWebExport','--verify-backup',fileURLToPath(output)],{cwd:root,encoding:'utf8'});
if(checked.error){
  const reason=checked.error.code==='ENOENT'?'swift command not found':checked.error.message;
  throw Error(`Native backup verification unavailable: ${reason}. Install Swift/Xcode and retry.`);
}
const outputText=(checked.stdout??'')+(checked.stderr??'');
if(checked.status!==0||!checked.stdout?.includes('Validated 1 offers, total 990 cents'))throw Error(`Native backup verification failed (exit ${checked.status ?? 'unknown'}):\n${outputText}`);
console.log('Web Beleger backup accepted by the native Swift decoder, ingredients and total validated.');

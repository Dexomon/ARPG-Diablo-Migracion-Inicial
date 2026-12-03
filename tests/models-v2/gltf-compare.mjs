// Semantic glTF comparison for model tests (helper, not a test file).
// Every value must match exactly, except the RGB channels of
// materials[i].pbrMetallicRoughness.baseColorFactor, where the sRGB->linear
// conversion (Math.pow) may differ by a few ULPs between V8/Node versions.
import {readFileSync} from 'node:fs';

export const COLOR_TOLERANCE=1e-14;
const COLOR_PATH=/^materials\[\d+\]\.pbrMetallicRoughness\.baseColorFactor\[[0-2]\]$/;

// Text read from the working tree with CRLF normalized (Windows autocrlf checkouts).
export const readText=url=>readFileSync(url,'utf8').replace(/\r\n/g,'\n');

// Returns a list of differences: [{path, actual, expected, delta?}]. Empty means equivalent.
export function gltfDiff(actual,expected,{tolerance=COLOR_TOLERANCE}={}){
  const out=[];
  const kind=v=>v===null?'null':Array.isArray(v)?'array':typeof v;
  function walk(a,e,path){
    const ka=kind(a),ke=kind(e);
    if(ka!==ke){out.push({path,actual:a,expected:e});return;}
    if(ka==='array'){
      if(a.length!==e.length){out.push({path:path+'.length',actual:a.length,expected:e.length});return;}
      a.forEach((v,i)=>walk(v,e[i],`${path}[${i}]`));return;
    }
    if(ka==='object'){
      const keys=new Set([...Object.keys(a),...Object.keys(e)]);
      for(const k of keys){
        const p=path?`${path}.${k}`:k;
        if(!Object.hasOwn(a,k)||!Object.hasOwn(e,k)){out.push({path:p,actual:a[k],expected:e[k]});continue;}
        walk(a[k],e[k],p);
      }
      return;
    }
    if(ka==='number'&&COLOR_PATH.test(path)){
      const delta=Math.abs(a-e);
      if(!(Number.isFinite(a)&&Number.isFinite(e)&&delta<=tolerance))out.push({path,actual:a,expected:e,delta});
      return;
    }
    if(!Object.is(a,e))out.push({path,actual:a,expected:e});
  }
  walk(actual,expected,'');
  return out;
}

// Parses the stored asset (single JSON line + LF, CRLF tolerated) and compares it semantically.
export function compareGltfAsset(doc,assetText,options){
  const text=assetText.replace(/\r\n/g,'\n');
  const issues=[];
  if(!text.endsWith('}\n')||text.indexOf('\n')!==text.length-1)issues.push({path:'<format>',actual:'non single-line JSON',expected:'JSON + "\\n"'});
  // Compare the serialized form (JSON writes -0 as 0), which is what the asset stores.
  return issues.concat(gltfDiff(JSON.parse(JSON.stringify(doc)),JSON.parse(text),options));
}

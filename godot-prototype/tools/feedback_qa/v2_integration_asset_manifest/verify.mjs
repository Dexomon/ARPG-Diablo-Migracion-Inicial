import fs from "node:fs";import path from "node:path";import crypto from "node:crypto";import{fileURLToPath}from"node:url";
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),"../../..");
const m=JSON.parse(fs.readFileSync(path.join(root,"assets/edran_v2_integration_asset_manifest/manifest.json"),"utf8"));
const sha=b=>crypto.createHash("sha1").update("blob "+b.length+"\0").update(b).digest("hex");
let count=0,bytes=0,previous=m.start;const missing=[],bad=[],external=new Set(),seen=new Set();
for(const block of m.blocks){if(block.base!==previous)throw Error("chain "+block.id);previous=block.head;for(const f of block.files){if(f.path.includes("..")||path.isAbsolute(f.path)||seen.has(f.path))throw Error("unsafe/duplicate "+f.path);seen.add(f.path);const p=path.join(root,f.path);if(!fs.existsSync(p)){missing.push(f.path);continue}const b=fs.readFileSync(p);if(b.length!==f.size||sha(b)!==f.sha)bad.push(f.path);count++;bytes+=b.length;}for(const r of block.references)if(!fs.existsSync(path.join(root,r.path)))external.add(r.path);}
if(previous!==m.head||seen.size!==m.verifiedFiles)throw Error("manifest chain/size");console.log(JSON.stringify({checked:count,bytes,missing,bad,missingLiteralReferences:[...external],engineTestsCertified:false},null,2));process.exitCode=missing.length||bad.length?1:0;

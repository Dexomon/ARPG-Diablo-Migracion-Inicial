import fs from "node:fs";import path from "node:path";import crypto from "node:crypto";import{fileURLToPath}from"node:url";
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),"../../..");
const m=JSON.parse(fs.readFileSync(path.join(root,"assets/edran_v2_runtime_import_readiness/manifest.json"),"utf8"));
const hash=b=>crypto.createHash("sha1").update("blob "+b.length).update(Buffer.from([0])).update(b).digest("hex");
const seen=new Set(),missing=[],bad=[],deps=new Set();let previous=m.start,checked=0,bytes=0;
for(const c of m.chain){if(c.base!==previous)throw Error("chain");previous=c.head}if(previous!==m.head)throw Error("HEAD");
for(const block of m.blocks){for(const f of block.files){if(path.isAbsolute(f.path)||f.path.includes("..")||seen.has(f.path))throw Error("unsafe path");seen.add(f.path);const filename=path.join(root,f.path);if(!fs.existsSync(filename)){missing.push(f.path);continue}const b=fs.readFileSync(filename);if(b.length!==f.size||hash(b)!==f.sha)bad.push(f.path);checked++;bytes+=b.length}for(const r of block.refs)if(!fs.existsSync(path.join(root,r.path)))deps.add(r.path)}
if(seen.size!==m.files)throw Error("count");console.log(JSON.stringify({checked,bytes,missing,bad,missingLiteralDependencies:[...deps],engineCertified:false},null,2));process.exitCode=missing.length||bad.length?1:0;

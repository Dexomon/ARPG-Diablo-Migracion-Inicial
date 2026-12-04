// One-shot assembly. Requires Node and Git (GitHub Desktop's Git is supported).
// Never checks out, merges, or overwrites the source or an existing output folder.
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, renameSync,
  rmSync, writeFileSync } from 'node:fs';
import { dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { tmpdir } from 'node:os';
import { createHash } from 'node:crypto';

const ROOT = fileURLToPath(new URL('../../', import.meta.url));
const LOOT_CORE = 'cd0330d55d4757230e53c990bb5510072c55538e'; // #35
const CORE = 'fe413008f29d69f64fd4de74dca5d09ed27146ec'; // #002E includes #31, #35 and #37
const DUNGEON_CORE = 'fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a'; // #44 embedded verbatim in gameplay
const B_CORE = 'e3a9fb5e1852c255f7ef8c78ef12fff745602c52'; // #49 includes #46 and #48; pure modules only
const args = process.argv.slice(2);
const withAssets = !args.includes('--without-assets');
const outIdx = args.indexOf('--output');
if (args.includes('--help') || outIdx < 0 || !args[outIdx+1] || args[outIdx+1].startsWith('--')) {
  console.log('Uso: node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot" [--without-assets]');
  process.exit(args.includes('--help') ? 0 : 2);
}
if (args.some((v,i) => i!==outIdx && i!==outIdx+1 && v!=='--without-assets')) throw Error('Argumento desconocido.');
const output = resolve(args[outIdx+1]);
if (existsSync(output)) throw Error('La carpeta de salida ya existe. Elegí una carpeta NUEVA; no se sobrescribe nada.');
const inside = relative(ROOT, output);
if (!inside.startsWith('..'+sep) && inside!=='..' && !isAbsolute(inside)) throw Error('Elegí una carpeta fuera del repositorio.');
const maxBuffer = 64*1024*1024;

function findGit() {
  const candidates = ['git'];
  if (process.platform==='win32' && process.env.LOCALAPPDATA) {
    const desktop = join(process.env.LOCALAPPDATA,'GitHubDesktop');
    if (existsSync(desktop)) for (const app of readdirSync(desktop).filter(s=>s.startsWith('app-')).sort((a,b)=>b.localeCompare(a,undefined,{numeric:true}))) {
      candidates.push(join(desktop,app,'resources','app','git','cmd','git.exe'));
    }
  }
  for (const candidate of candidates) {
    const r = spawnSync(candidate,['--version'],{encoding:'utf8'});
    if (r.status===0) return candidate;
  }
  throw Error('Git no está disponible. Instalá Git o usá GitHub Desktop.');
}
const gitExe = findGit();
function run(program, args, cwd=ROOT) {
  const r = spawnSync(program,args,{cwd,maxBuffer,windowsHide:true});
  if (r.error || r.status!==0) throw Error(`${program} ${args.join(' ')}: ${r.error ?? r.stderr?.toString() ?? r.status}`);
  return r.stdout;
}
const git = (...a) => run(gitExe,a);
const head = git('rev-parse','HEAD').toString().trim();
git('cat-file','-e',head+':godot-prototype/scripts/integration/loot_bridge.gd');
try { git('cat-file','-e',CORE+'^{commit}'); }
catch { git('fetch','origin','feat/godot-002e-powers-sets-cube'); git('cat-file','-e',CORE+'^{commit}'); }
const parent = dirname(output);
mkdirSync(parent,{recursive:true});
const stage = mkdtempSync(join(parent,'.edran-build-'));
const source = mkdtempSync(join(tmpdir(),'edran-source-'));
const written = new Set();
let success = false;

function safePath(dest, rel) {
  const target = resolve(dest,rel);
  const r = relative(dest,target);
  if (r==='..' || r.startsWith('..'+sep) || isAbsolute(r) || !r) throw Error('Ruta no permitida: '+rel);
  return target;
}
function exportTree(commit,prefix,dest,strip='',record=false) {
  const rows = git('ls-tree','-r','-z','--full-tree',commit,'--',prefix).toString('utf8').split('\0').filter(Boolean);
  if (!rows.length) throw Error('Ruta faltante: '+prefix);
  for (const row of rows) {
    const i = row.indexOf('\t');
    const [mode,type,sha] = row.slice(0,i).split(' ');
    const path = row.slice(i+1);
    if (type!=='blob' || !['100644','100755'].includes(mode) || (strip && !path.startsWith(strip))) throw Error('Entrada inesperada: '+path);
    const rel = path.slice(strip.length);
    if (record && written.has(rel)) throw Error('Colisión entre ramas: '+rel);
    const target = safePath(dest,rel);
    mkdirSync(dirname(target),{recursive:true});
    writeFileSync(target,git('cat-file','blob',sha));
    if (record) written.add(rel);
  }
}

try {
  exportTree(head,'godot-prototype',stage,'godot-prototype/',true);
  for (const path of ['balance','loot','tests/balance','tests/loot','docs/codex'])
    exportTree(CORE,'godot-prototype/'+path,stage,'godot-prototype/',true);
  // Exact source snapshot for generating the original model assets and JS oracle.
  exportTree(CORE,'js/balance-v2',source);
  exportTree(CORE,'tools/balance-v2',source);
  for (const [generator, fixture] of [['oracle.mjs','oracle.jsonl'],['gems_oracle.mjs','gems_oracle.jsonl'],['economy_oracle.mjs','economy_oracle.jsonl'],['resonance_oracle.mjs','resonance_oracle.jsonl']]) {
    exportTree(CORE,'godot-prototype/tests/loot/'+generator,source);
    const oracle = run(process.execPath,[join(source,'godot-prototype/tests/loot/'+generator)],source);
    writeFileSync(join(stage,'tests/loot/'+fixture),oracle);
  }
  if (withAssets) {
    exportTree(head,'tools/models-v2',source);
    exportTree(head,'js/models-v2',source);
    const assets = join(stage,'assets','models');
    mkdirSync(assets,{recursive:true});
    writeFileSync(join(assets,'warrior_reference.glb'),git('show',head+':assets/models-v3/warrior_reference.glb'));
    for (const [id,file] of [['skeleton-crypt','esqueleto.gltf'],['rey-esqueleto','rey_esqueleto.gltf']])
      run(process.execPath,[join(source,'tools/models-v2/export.mjs'),'creature:'+id,join(assets,file)],source);
  }
  const project = join(stage,'project.godot');
  const config = readFileSync(project,'utf8');
  if (/^\[edran\]/m.test(config)) throw Error('Sección [edran] inesperada; revisar montaje.');
  writeFileSync(project,config.trimEnd()+'\n\n[edran]\nloot2_enabled=true\ncalibrated_combat=true\n');
  const manifest = {schema:'edran-assembly-1', gameplayCommit:head, coreCommit:CORE, lootCoreCommit:LOOT_CORE, dungeonCoreCommit:DUNGEON_CORE, parallelCoreCommit:B_CORE, parallelCorePlayable:false, resonanceVersion:'2.0-007G3.1', economyVersion:'2.0-007F.1', gemsVersion:'2.0-007E.1', lootVersion:'2.0-007D.1', loot2Enabled:true, calibratedCombat:true, assets:withAssets,
    files:{}};
  function record(dir,base='') {
    for (const entry of readdirSync(dir,{withFileTypes:true}).sort((a,b)=>a.name.localeCompare(b.name))) {
      const rel = base+entry.name, full=join(dir,entry.name);
      if (entry.isDirectory()) record(full,rel+'/');
      else manifest.files[rel]=createHash('sha256').update(readFileSync(full)).digest('hex');
    }
  }
  record(stage);
  writeFileSync(join(stage,'INSTALL_MANIFEST.json'),JSON.stringify(manifest,null,2)+'\n');
  if (existsSync(output)) throw Error('La carpeta de salida apareció durante el montaje.');
  renameSync(stage,output);
  success = true;
  console.log('Proyecto preparado: '+join(output,'project.godot'));
  console.log('Gameplay '+head+' + núcleo '+CORE+'; Loot 2.0 activo; taller (T), Cubo (C), combate calibrado, expediciones (M) y guardado de personaje activos; --training para el modo anterior.');
  console.log('Importá project.godot en Godot y presioná F5.');
} finally {
  rmSync(source,{recursive:true,force:true});
  if (!success) rmSync(stage,{recursive:true,force:true});
}

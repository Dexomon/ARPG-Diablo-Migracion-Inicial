import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync,existsSync} from 'node:fs';
import {parseGlbBinary,inspectGlb} from '../../js/models-v2/glb-loader.mjs';

const fileUrl=rel=>new URL(rel,import.meta.url);
const readBuf=rel=>readFileSync(fileUrl(rel));

test('warrior_reference.glb cumple glTF 2.0, presupuestos LOD0, 6 mallas modulares y 8 sockets',()=>{
  const buf=readBuf('../../assets/models-v3/warrior_reference.glb');
  const {json,bin}=parseGlbBinary(buf);
  const info=inspectGlb(buf);

  assert.equal(json.asset.version,'2.0');
  assert.ok(bin.byteLength>100000);
  assert.ok(info.triangles>=5000&&info.triangles<=24000,`Triángulos fuera de presupuesto: ${info.triangles}`);
  assert.ok(info.byteLength<=8*1024*1024,`GLB excede 8 MB: ${info.byteLength}`);
  assert.equal(info.meshes,6);
  assert.equal(info.materials,7);
  assert.equal(info.textures,21);
  assert.equal(info.images,21);

  const meshNames=json.meshes.map(m=>m.name).sort();
  assert.deepEqual(meshNames,[
    'eq_helmet',
    'eq_shield',
    'eq_weapon_mandoble',
    'mesh_armor_plate',
    'mesh_body_organic',
    'mesh_cloak_fabric'
  ]);
  assert.deepEqual(info.sockets,[
    'socket_back',
    'socket_chest',
    'socket_hand_L',
    'socket_hand_R',
    'socket_head',
    'socket_shoulder_L',
    'socket_shoulder_R',
    'socket_waist'
  ]);
});

test('warrior_reference.glb posee esqueleto real de 37 huesos, inverseBindMatrices y pesos normalizados',()=>{
  const buf=readBuf('../../assets/models-v3/warrior_reference.glb');
  const {json}=parseGlbBinary(buf);
  const info=inspectGlb(buf);

  assert.equal(info.skins.length,1);
  assert.equal(info.skins[0].joints,37);
  assert.equal(info.skins[0].ibmCount,37);
  for(const req of ['pelvis','spine_01','spine_02','chest','neck','head','jaw','clavicle_L','upperarm_L','lowerarm_L','hand_L','thigh_L','shin_L','foot_L','cloak_01','cloak_02']){
    assert.ok(info.skins[0].jointNames.includes(req),`Falta hueso de deformación ${req}`);
  }
  for(const m of json.meshes){
    for(const p of m.primitives){
      for(const attr of ['POSITION','NORMAL','TEXCOORD_0','JOINTS_0','WEIGHTS_0']){
        assert.ok(p.attributes[attr]!==undefined,`Falta atributo ${attr} en ${m.name}`);
      }
    }
  }
  assert.equal(info.weights.unweighted,0);
  assert.ok(info.weights.maxWeightErr<1e-3,`Error de normalización de pesos: ${info.weights.maxWeightErr}`);
});

test('materiales PBR completos (BaseColor, Normal, MetallicRoughness, Occlusion) e imágenes PNG válidas',()=>{
  const buf=readBuf('../../assets/models-v3/warrior_reference.glb');
  const {json,bin}=parseGlbBinary(buf);

  const expectedMats=['mat_warrior_bronze','mat_warrior_cloth','mat_warrior_eye','mat_warrior_hair','mat_warrior_leather','mat_warrior_skin','mat_warrior_steel'];
  assert.deepEqual(json.materials.map(m=>m.name).sort(),expectedMats);
  for(const mat of json.materials){
    assert.ok(mat.pbrMetallicRoughness?.baseColorTexture,`Falta baseColorTexture en ${mat.name}`);
    assert.ok(mat.pbrMetallicRoughness?.metallicRoughnessTexture,`Falta metallicRoughnessTexture en ${mat.name}`);
    assert.ok(mat.normalTexture,`Falta normalTexture en ${mat.name}`);
    assert.ok(mat.occlusionTexture,`Falta occlusionTexture en ${mat.name}`);
  }
  for(const img of json.images){
    const bv=json.bufferViews[img.bufferView];
    const sig=bin.subarray(bv.byteOffset||0,(bv.byteOffset||0)+4);
    assert.deepEqual([...sig],[0x89,0x50,0x4e,0x47],'Imagen embebida no es PNG');
  }
});

test('6 animaciones esqueléticas requeridas presentes con canales y duraciones positivas',()=>{
  const buf=readBuf('../../assets/models-v3/warrior_reference.glb');
  const info=inspectGlb(buf);
  const names=info.animations.map(a=>a.name).sort();
  assert.deepEqual(names,['attack','defeat','hit','idle','run','walk']);
  for(const a of info.animations){
    assert.ok(a.channels>=37,`Pocas pistas en ${a.name}: ${a.channels}`);
    assert.ok(a.duration>0.4,`Duración inválida en ${a.name}: ${a.duration}`);
  }
});

test('fuente editable .blend, metadatos JSON, renders de inspección y texturas PNG existen',()=>{
  const blend=readBuf('../../assets/models-v3/source/warrior_reference.blend');
  assert.ok(blend.byteLength>100000);
  const meta=JSON.parse(readFileSync(fileUrl('../../assets/models-v3/warrior_reference.meta.json'),'utf8'));
  assert.equal(meta.id,'warrior_reference');
  assert.equal(meta.stats.deform_bone_count,37);
  assert.equal(meta.clips.length,6);
  for(const r of ['blender_front.png','blender_iso.png','blender_closeup_face.png','blender_back.png']){
    const png=readBuf('../../assets/models-v3/renders/'+r);
    assert.equal(png.subarray(1,4).toString(),'PNG');
    assert.ok(png.readUInt32BE(16)>=512);
  }
  for(const m of ['steel','bronze','leather','cloth','skin','hair','eye']){
    for(const ch of ['basecolor','normal','orm']){
      assert.ok(existsSync(fileUrl(`../../assets/models-v3/textures/tex_warrior_${m}_${ch}.png`)),`Falta textura ${m}_${ch}`);
    }
  }
});

// Dependency-free glTF 2.0 / GLB parser, inspector, and Three.js r128 SkinnedMesh + PBR loader.
// Works offline with Three.js r128 (no external GLTFLoader CDN script required) and in Node.js for tests.

const COMP_TYPE={
  5120:{arr:Int8Array,bytes:1},
  5121:{arr:Uint8Array,bytes:1},
  5122:{arr:Int16Array,bytes:2},
  5123:{arr:Uint16Array,bytes:2},
  5125:{arr:Uint32Array,bytes:4},
  5126:{arr:Float32Array,bytes:4}
};
const TYPE_SIZE={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT2:4,MAT3:9,MAT4:16};

export function parseGlbBinary(buffer){
  const ab=buffer instanceof ArrayBuffer?buffer:buffer.buffer.slice(buffer.byteOffset,buffer.byteOffset+buffer.byteLength);
  const dv=new DataView(ab);
  if(dv.byteLength<20)throw new RangeError('GLB demasiado corto');
  const magic=dv.getUint32(0,true),version=dv.getUint32(4,true),length=dv.getUint32(8,true);
  if(magic!==0x46546c67)throw new RangeError('Firma GLB inválida');
  if(version!==2)throw new RangeError('Versión glTF no soportada: '+version);
  if(length>dv.byteLength)throw new RangeError('Longitud GLB truncada');

  let off=12,json=null,bin=null;
  while(off+8<=length){
    const chunkLen=dv.getUint32(off,true),chunkType=dv.getUint32(off+4,true);
    off+=8;
    const slice=new Uint8Array(ab,off,chunkLen);
    if(chunkType===0x4e4f534a)json=JSON.parse(new TextDecoder('utf-8').decode(slice));
    else if(chunkType===0x004e4942)bin=slice;
    off+=chunkLen;
  }
  if(!json||!bin)throw new RangeError('GLB incompleto (falta JSON o BIN)');
  return {json,bin,byteLength:length};
}

export function readAccessor(json,bin,accIdx){
  const acc=json.accessors[accIdx];
  const bv=json.bufferViews[acc.bufferView];
  const spec=COMP_TYPE[acc.componentType];
  const comps=TYPE_SIZE[acc.type];
  const count=acc.count*comps;
  const byteOff=(bv.byteOffset||0)+(acc.byteOffset||0);
  const stride=bv.byteStride||0;
  const elemBytes=spec.bytes*comps;
  if(!stride||stride===elemBytes){
    const raw=bin.buffer.slice(bin.byteOffset+byteOff,bin.byteOffset+byteOff+count*spec.bytes);
    return {array:new spec.arr(raw),itemSize:comps,normalized:!!acc.normalized,count:acc.count};
  }
  const out=new spec.arr(count);
  const view=new DataView(bin.buffer,bin.byteOffset,bin.byteLength);
  for(let i=0;i<acc.count;i++){
    const base=byteOff+i*stride;
    for(let c=0;c<comps;c++){
      const p=base+c*spec.bytes;
      out[i*comps+c]=acc.componentType===5126?view.getFloat32(p,true)
        :acc.componentType===5123?view.getUint16(p,true)
        :acc.componentType===5125?view.getUint32(p,true)
        :acc.componentType===5121?view.getUint8(p)
        :acc.componentType===5122?view.getInt16(p,true)
        :view.getInt8(p);
    }
  }
  return {array:out,itemSize:comps,normalized:!!acc.normalized,count:acc.count};
}

export function inspectGlb(buffer){
  const {json,bin,byteLength}=parseGlbBinary(buffer);
  let triangles=0,vertices=0,primitives=0,maxWeightErr=0,unweighted=0;
  const seenPos=new Set();
  for(const m of json.meshes||[]){
    for(const p of m.primitives||[]){
      primitives++;
      const posIdx=p.attributes.POSITION;
      const posAcc=json.accessors[posIdx];
      if(!seenPos.has(posIdx)){vertices+=posAcc.count;seenPos.add(posIdx);}
      if(p.indices!==undefined)triangles+=json.accessors[p.indices].count/3;
      else triangles+=posAcc.count/3;
      if(p.attributes.WEIGHTS_0!==undefined){
        const w=readAccessor(json,bin,p.attributes.WEIGHTS_0).array;
        for(let i=0;i<w.length;i+=4){
          const sum=w[i]+w[i+1]+w[i+2]+w[i+3];
          if(sum<1e-4)unweighted++;
          else maxWeightErr=Math.max(maxWeightErr,Math.abs(sum-1));
        }
      }
    }
  }
  const sockets=(json.nodes||[]).filter(n=>n.name&&n.name.startsWith('socket_')).map(n=>n.name).sort();
  const skins=(json.skins||[]).map(s=>({
    name:s.name||'skin',
    joints:s.joints.length,
    jointNames:s.joints.map(i=>json.nodes[i]?.name||('node_'+i)),
    ibmCount:s.inverseBindMatrices!==undefined?json.accessors[s.inverseBindMatrices].count:0
  }));
  const animations=(json.animations||[]).map(a=>{
    let dur=0;
    for(const s of a.samplers||[]){
      const tAcc=json.accessors[s.input];
      if(tAcc?.max)dur=Math.max(dur,tAcc.max[0]);
    }
    return {name:a.name,channels:(a.channels||[]).length,duration:+dur.toFixed(3)};
  });
  return {
    byteLength,
    triangles:Math.round(triangles),
    vertices,
    primitives,
    meshes:(json.meshes||[]).length,
    materials:(json.materials||[]).length,
    materialNames:(json.materials||[]).map(m=>m.name),
    textures:(json.textures||[]).length,
    images:(json.images||[]).length,
    skins,
    sockets,
    animations,
    weights:{unweighted,maxWeightErr:+maxWeightErr.toFixed(6)}
  };
}

function decodeImageBlob(bytes,mime){
  return new Promise((resolve,reject)=>{
    const blob=new Blob([bytes],{type:mime||'image/png'});
    const url=URL.createObjectURL(blob);
    const img=new Image();
    img.onload=()=>{URL.revokeObjectURL(url);resolve(img);};
    img.onerror=e=>{URL.revokeObjectURL(url);reject(new Error('No se pudo decodificar imagen embebida'));};
    img.src=url;
  });
}

export async function loadGlbModel(T,buffer){
  const {json,bin}=parseGlbBinary(buffer);
  const stats=inspectGlb(buffer);
  const disposables=[];

  // 1. Decode embedded PNG/JPEG textures
  const imgElements=await Promise.all((json.images||[]).map(im=>{
    const bv=json.bufferViews[im.bufferView];
    const slice=bin.subarray(bv.byteOffset||0,(bv.byteOffset||0)+bv.byteLength);
    return decodeImageBlob(slice,im.mimeType);
  }));

  const texCache=new Map();
  function getTexture(texIdx,isSRGB){
    const key=texIdx+':'+(isSRGB?1:0);
    if(texCache.has(key))return texCache.get(key);
    const tDef=json.textures[texIdx];
    const tex=new T.Texture(imgElements[tDef.source]);
    tex.flipY=false;
    tex.wrapS=tex.wrapT=T.RepeatWrapping;
    tex.encoding=isSRGB?T.sRGBEncoding:T.LinearEncoding;
    tex.needsUpdate=true;
    texCache.set(key,tex);
    disposables.push(tex);
    return tex;
  }

  // 2. Build Three.js r128 PBR materials (with skinning:true for SkinnedMesh compatibility)
  const matCache=new Map();
  function getMaterial(matIdx,skinned){
    const key=matIdx+':'+(skinned?1:0);
    if(matCache.has(key))return matCache.get(key);
    const mDef=(json.materials||[])[matIdx]||{};
    const pbr=mDef.pbrMetallicRoughness||{};
    const params={
      name:mDef.name||('mat_'+matIdx),
      color:new T.Color(1,1,1),
      metalness:pbr.metallicFactor!==undefined?pbr.metallicFactor:1.0,
      roughness:pbr.roughnessFactor!==undefined?pbr.roughnessFactor:1.0,
      side:mDef.doubleSided?T.DoubleSide:T.FrontSide,
      skinning:skinned
    };
    if(pbr.baseColorFactor){
      params.color.setRGB(pbr.baseColorFactor[0],pbr.baseColorFactor[1],pbr.baseColorFactor[2]);
      if(pbr.baseColorFactor[3]<1){params.transparent=true;params.opacity=pbr.baseColorFactor[3];}
    }
    if(pbr.baseColorTexture)params.map=getTexture(pbr.baseColorTexture.index,true);
    if(pbr.metallicRoughnessTexture){
      const orm=getTexture(pbr.metallicRoughnessTexture.index,false);
      params.roughnessMap=orm;
      params.metalnessMap=orm;
    }
    if(mDef.occlusionTexture){
      params.aoMap=getTexture(mDef.occlusionTexture.index,false);
      params.aoMapIntensity=mDef.occlusionTexture.strength!==undefined?mDef.occlusionTexture.strength:1.0;
    }
    if(mDef.normalTexture){
      params.normalMap=getTexture(mDef.normalTexture.index,false);
      const sc=mDef.normalTexture.scale!==undefined?mDef.normalTexture.scale:1.0;
      params.normalScale=new T.Vector2(sc,sc);
    }
    if(mDef.emissiveFactor)params.emissive=new T.Color(...mDef.emissiveFactor);
    if(mDef.emissiveTexture)params.emissiveMap=getTexture(mDef.emissiveTexture.index,true);
    const mat=new T.MeshStandardMaterial(params);
    matCache.set(key,mat);
    disposables.push(mat);
    return mat;
  }

  // 3. Identify joint nodes across all skins
  const jointNodeSet=new Set();
  for(const s of json.skins||[])for(const j of s.joints)jointNodeSet.add(j);

  // 4. Instantiate Three.js nodes (Bones for joints, Group/SkinnedMesh/Mesh for geometry)
  const skinnedMeshes=[];
  const equipment={};
  const sockets=[];
  const threeNodes=(json.nodes||[]).map((nDef,idx)=>{
    let obj;
    if(jointNodeSet.has(idx)){
      obj=new T.Bone();
    }else if(nDef.mesh!==undefined){
      const mDef=json.meshes[nDef.mesh];
      const isSkinned=nDef.skin!==undefined;
      const primObjs=mDef.primitives.map((p,pi)=>{
        const geo=new T.BufferGeometry();
        const attrMap={POSITION:'position',NORMAL:'normal',TEXCOORD_0:'uv',JOINTS_0:'skinIndex',WEIGHTS_0:'skinWeight'};
        for(const [gltfAttr,threeAttr] of Object.entries(attrMap)){
          if(p.attributes[gltfAttr]===undefined)continue;
          const acc=readAccessor(json,bin,p.attributes[gltfAttr]);
          const arr=gltfAttr==='JOINTS_0'?new Uint16Array(acc.array):acc.array;
          geo.setAttribute(threeAttr,new T.BufferAttribute(arr,acc.itemSize,acc.normalized));
        }
        if(geo.attributes.uv)geo.setAttribute('uv2',geo.attributes.uv);
        if(p.indices!==undefined){
          const idxAcc=readAccessor(json,bin,p.indices);
          geo.setIndex(new T.BufferAttribute(idxAcc.array,1));
        }
        if(!geo.attributes.normal)geo.computeVertexNormals();
        disposables.push(geo);
        const mat=getMaterial(p.material!==undefined?p.material:0,isSkinned);
        const mesh=isSkinned?new T.SkinnedMesh(geo,mat):new T.Mesh(geo,mat);
        mesh.name=(nDef.name||mDef.name||'mesh')+(mDef.primitives.length>1?'_'+pi:'');
        mesh.frustumCulled=false;
        if(isSkinned){mesh.userData.skinIndex=nDef.skin;skinnedMeshes.push(mesh);}
        return mesh;
      });
      if(primObjs.length===1){
        obj=primObjs[0];
      }else{
        obj=new T.Group();
        for(const pm of primObjs)obj.add(pm);
      }
      if(nDef.name)equipment[nDef.name]=obj;
    }else{
      obj=new T.Group();
    }
    obj.name=nDef.name||('node_'+idx);
    if(nDef.matrix){
      const m=new T.Matrix4().fromArray(nDef.matrix);
      m.decompose(obj.position,obj.quaternion,obj.scale);
    }else{
      if(nDef.translation)obj.position.fromArray(nDef.translation);
      if(nDef.rotation)obj.quaternion.fromArray(nDef.rotation);
      if(nDef.scale)obj.scale.fromArray(nDef.scale);
    }
    if(obj.name.startsWith('socket_'))sockets.push(obj);
    return obj;
  });

  // 5. Link parent-child hierarchy
  (json.nodes||[]).forEach((nDef,idx)=>{
    for(const childIdx of nDef.children||[])threeNodes[idx].add(threeNodes[childIdx]);
  });

  const root=new T.Group();
  root.name='glb_root';
  const sceneDef=json.scenes[json.scene||0];
  for(const rootIdx of sceneDef.nodes||[])root.add(threeNodes[rootIdx]);
  root.updateMatrixWorld(true);

  // 6. Bind Skeletons with exact inverseBindMatrices
  const skeletons=(json.skins||[]).map(sDef=>{
    const bones=sDef.joints.map(i=>threeNodes[i]);
    const inverses=[];
    if(sDef.inverseBindMatrices!==undefined){
      const arr=readAccessor(json,bin,sDef.inverseBindMatrices).array;
      for(let i=0;i<bones.length;i++)inverses.push(new T.Matrix4().fromArray(arr,i*16));
    }
    return new T.Skeleton(bones,inverses);
  });
  for(const sm of skinnedMeshes){
    sm.bind(skeletons[sm.userData.skinIndex],sm.matrixWorld);
  }

  // 7. Build Three.js AnimationClips from glTF animations
  const clips={};
  const mixer=new T.AnimationMixer(root);
  for(const aDef of json.animations||[]){
    const tracks=[];
    for(const ch of aDef.channels||[]){
      if(ch.target.node===undefined)continue;
      const targetObj=threeNodes[ch.target.node];
      const sampler=aDef.samplers[ch.sampler];
      const times=readAccessor(json,bin,sampler.input).array;
      const values=readAccessor(json,bin,sampler.output).array;
      const path=ch.target.path;
      if(path==='rotation'){
        tracks.push(new T.QuaternionKeyframeTrack(targetObj.uuid+'.quaternion',times,values));
      }else if(path==='translation'){
        tracks.push(new T.VectorKeyframeTrack(targetObj.uuid+'.position',times,values));
      }else if(path==='scale'){
        tracks.push(new T.VectorKeyframeTrack(targetObj.uuid+'.scale',times,values));
      }
    }
    const clip=new T.AnimationClip(aDef.name,-1,tracks);
    clips[aDef.name]=clip;
  }

  return {
    root,
    mixer,
    clips,
    skeletons,
    skinnedMeshes,
    materials:[...matCache.values()],
    sockets,
    equipment,
    stats,
    dispose(){for(const d of disposables)if(d?.dispose)d.dispose();}
  };
}

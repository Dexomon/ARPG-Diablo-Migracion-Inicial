"""Verify bytes from the deterministic visual generator, geometry and reference metadata."""
import hashlib, json, struct, tempfile
from pathlib import Path
import generate_models as gen
def check_group(group):
    root=gen.OUT/group
    manifest=json.loads((root/"manifest.json").read_text())
    checks=0
    for key,row in manifest["models"].items():
        if row["slot"]=="arma":
            model=gen.weapon(key)
        else:
            model=gen.armor(key)
        p=root/(key+".glb")
        raw=p.read_bytes()
        assert gen.glb(model,key)==raw; checks+=1
        assert hashlib.sha256(raw).hexdigest()==row["sha256"]; checks+=1
        assert len(model.faces)==row["triangles"]; checks+=1
        assert model.bounds()==row["bounds"]; checks+=1
        assert all(gen.dot(n,n)>.99 for *_,n in model.faces); checks+=1
        _,version,length=struct.unpack_from("<4sII",raw); assert version==2 and length==len(raw); checks+=1
        length,type_=struct.unpack_from("<I4s",raw,12); assert type_==b"JSON"; checks+=1
        doc=json.loads(raw[20:20+length])
        assert len(doc["nodes"])==1 and "skins" not in doc and "animations" not in doc; checks+=1
        assert sum(doc["accessors"][p["indices"]]["count"]//3 for p in doc["meshes"][0]["primitives"])==row["triangles"]; checks+=1
        with tempfile.TemporaryDirectory() as d:
            img=Path(d)/"preview.png"; gen.preview(model,img)
            actual=(root/"previews"/(key+".png")).read_bytes()
            assert img.read_bytes()==actual; checks+=1
            assert hashlib.sha256(actual).hexdigest()==row["previewSha256"]; checks+=1
    print("VERIFY",group,checks,"/",checks)
if __name__=="__main__":
    import sys
    for group in sys.argv[1:] or ["weapons"]: check_group(group)

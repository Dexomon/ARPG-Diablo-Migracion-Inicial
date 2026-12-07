"""Checks source bytes, palette, SVG size, local-only elements and deterministic regeneration."""
import hashlib,json,xml.etree.ElementTree as ET
from generate import ROOT,CLASSES,svg
def check():
    manifest=json.loads((ROOT/"manifest.json").read_text(encoding="utf-8"))
    assert set(manifest["classes"])=={row[0] for row in CLASSES}|{"fallback"}
    hashes=set()
    rows=CLASSES+[("fallback","fallback","Clase desconocida","#b4b3ad","#383d43","#84909a","")]
    for cid,slug,name,accent,cloth,armor,role in rows:
        info=manifest["classes"][cid]
        assert (info["id"],info["name"],info["slug"],info["accent"],info["roleLabel"])==(cid,name,slug,accent,role)
        for kind in ("portrait","emblem"):
            meta=info["assets"][kind]
            data=(ROOT/meta["file"]).read_bytes()
            digest=hashlib.sha256(data).hexdigest()
            assert digest==meta["sha256"] and digest not in hashes
            hashes.add(digest)
            assert data==svg(slug,accent,cloth,armor,kind).encode("utf-8")
            root=ET.fromstring(data)
            assert root.attrib["width"]==root.attrib["height"]=="256"
            assert root.attrib["viewBox"]=="0 0 256 256"
            assert all(str(x.tag).split("}")[-1] in {"svg","defs","radialGradient","linearGradient","stop","rect","path","circle"} for x in root.iter())
            assert not any("href" in key for x in root.iter() for key in x.attrib)
    print("ART",len(hashes),"/",16,"unique and deterministic local SVGs")
if __name__=="__main__": check()

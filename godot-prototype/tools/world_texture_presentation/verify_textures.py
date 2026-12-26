#!/usr/bin/env python3
"""Read published PNG bytes, verify structural CRC, exact seams and reproduction."""
import hashlib
import json
import struct
import zlib
from generate_textures import ROOT, N, ROWS, generate

def decode(blob, size=N):
    assert blob[:8]==b"\x89PNG\r\n\x1a\n"
    pos, data = 8, bytearray()
    while pos<len(blob):
        n,tag=struct.unpack(">I4s",blob[pos:pos+8])
        content=blob[pos+8:pos+8+n]
        assert zlib.crc32(tag+content)==struct.unpack(">I",blob[pos+8+n:pos+12+n])[0]
        if tag==b"IHDR": assert struct.unpack(">IIBBBBB",content)==(size,size,8,2,0,0,0)
        if tag==b"IDAT": data.extend(content)
        pos+=12+n
    raw=zlib.decompress(data)
    assert len(raw)==size*(size*3+1)
    assert all(raw[i*(size*3+1)]==0 for i in range(size))
    return [raw[i*(size*3+1)+1:(i+1)*(size*3+1)] for i in range(size)]

def main():
    manifest=json.loads((ROOT/"manifest.json").read_text())
    checks=0
    def check(ok,label):
        nonlocal checks
        assert ok,label
        checks+=1
    check(manifest["schema"]==1,"schema")
    check(set(manifest["textures"])=={row[0] for row in ROWS},"exact ids")
    check({x.name for x in ROOT.glob("*.png")}=={row[0]+".png" for row in ROWS},"exact files")
    hashes=set()
    for row in ROWS:
        ident=row[0]
        record=manifest["textures"][ident]
        blob=(ROOT/record["file"]).read_bytes()
        check(hashlib.sha256(blob).hexdigest()==record["sha256"],ident+" hash")
        check(len(blob)==record["bytes"] and len(blob)<100_000,ident+" size")
        pixels=decode(blob)
        check(len(pixels)==N and all(len(r)==N*3 for r in pixels),ident+" decode")
        check(pixels[0]==pixels[-1],ident+" seam y")
        check(all(r[:3]==r[-3:] for r in pixels),ident+" seam x")
        check(len({r[i:i+3] for r in pixels for i in range(0,len(r),3)})>=12,ident+" contrast")
        expected, meta=generate(row)
        check(expected==blob,ident+" deterministic")
        check(all(record[k]==v for k,v in meta.items()),ident+" metadata")
        check(record["sha256"] not in hashes,ident+" distinct")
        hashes.add(record["sha256"])
    print("WORLD_TEXTURE_BYTES",checks,"/",checks)
if __name__=="__main__":
    main()

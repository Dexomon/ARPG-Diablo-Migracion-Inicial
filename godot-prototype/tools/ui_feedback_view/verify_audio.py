"""Verify manifest, source format, peaks, hashes, regeneration without overwriting."""
from pathlib import Path
import hashlib,json,struct,wave,tempfile
import generate
def main():
    root=generate.ROOT
    manifest=json.loads((root/"manifest.json").read_text(encoding="utf-8"))
    assert set(manifest["cues"])==set(generate.CUES)
    hashes=set()
    with tempfile.TemporaryDirectory() as tmp:
        generate.ROOT=Path(tmp)
        generate.main()
        for cue,row in manifest["cues"].items():
            p=root/row["file"]
            data=p.read_bytes()
            digest=hashlib.sha256(data).hexdigest()
            assert digest==row["sha256"] and digest not in hashes
            assert data==(Path(tmp)/row["file"]).read_bytes()
            hashes.add(digest)
            with wave.open(str(p),"rb") as w:
                assert (w.getnchannels(),w.getsampwidth(),w.getframerate())==(1,2,22050)
                assert round(w.getnframes()/w.getframerate()*1000)==row["durationMs"]
                samples=struct.unpack("<"+"h"*w.getnframes(),w.readframes(w.getnframes()))
                assert .33<max(map(abs,samples))/32767<.35 and abs(samples[0])<=1 and abs(samples[-1])<=8
    generate.ROOT=root
    print("UI_SFX",len(hashes),"/",8,"unique deterministic PCM WAVs; format and headroom OK")
if __name__=="__main__":main()

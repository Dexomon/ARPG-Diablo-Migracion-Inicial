"""Original Edran UI cues, Python stdlib, deterministic PCM mono."""
from pathlib import Path
import hashlib, json, math, random, struct, wave
ROOT=Path(__file__).resolve().parents[2]/"assets/edran_presentation/ui"
RATE=22050
# duration, partial notes (start, duration, Hz, end Hz, gain), filtered transient
CUES={
"open":(.20,[(0,.13,390,500,.75),(.065,.135,640,740,.5)],.10),
"close":(.17,[(0,.105,630,490,.65),(.045,.125,330,240,.7)],.11),
"section":(.085,[(0,.085,880,630,.7)],.20),
"equip":(.23,[(0,.13,230,105,.8),(.045,.18,950,780,.45)],.30),
"confirm":(.21,[(0,.13,523,523,.7),(.075,.135,784,784,.7)],.045),
"deny":(.21,[(0,.10,210,160,.8),(.095,.115,175,130,.55)],.14),
"proximity":(.18,[(0,.18,460,580,.65)],.065),
"objective":(.38,[(0,.17,392,392,.6),(.09,.18,587,587,.55),(.19,.19,784,784,.55)],.045),
}
def render(name,config,index):
    seconds,notes,noise_mix=config
    rng=random.Random(241207+index)
    n=round(seconds*RATE)
    out=[]; smooth=0.
    for i in range(n):
        t=i/RATE
        raw=rng.uniform(-1,1); smooth=.8*smooth+.2*raw
        val=0.
        for at,dur,f0,f1,gain in notes:
            x=t-at
            if 0<=x<dur:
                frac=x/dur
                phase=math.tau*(f0*x+.5*(f1-f0)*x*x/dur)
                attack=min(1,x/.006)
                env=attack*(1-frac)**1.8
                partial=math.sin(phase)+.23*math.sin(phase*2.01)+.09*math.sin(phase*3.007)
                val+=gain*env*partial
        val+=noise_mix*(.55*raw+.45*smooth)*min(1,t/.004)*math.exp(-t*35)
        val*=min(1,max(0,(seconds-t)/.012))
        out.append(val)
    gain=.34/max(map(abs,out))
    data=struct.pack("<"+"h"*n,*(round(x*gain*32767) for x in out))
    path=ROOT/(name+".wav")
    with wave.open(str(path),"wb") as w:
        w.setparams((1,2,RATE,n,"NONE","not compressed"));w.writeframes(data)
    return {"file":path.name,"durationMs":round(n/RATE*1000),"channels":1,"rateHz":RATE,"bits":16,"peakDbFS":round(20*math.log10(.34),2),"sha256":hashlib.sha256(path.read_bytes()).hexdigest()}
def main():
    ROOT.mkdir(parents=True,exist_ok=True)
    manifest={"schema":"edran-ui-sfx-1","origin":"Original Edran D synthesized UI audio, no external samples or music","generator":"tools/ui_feedback_view/generate.py","seed":241207,"cues":{name:render(name,cfg,i) for i,(name,cfg) in enumerate(CUES.items())}}
    (ROOT/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8",newline="\n")
if __name__=="__main__":main()

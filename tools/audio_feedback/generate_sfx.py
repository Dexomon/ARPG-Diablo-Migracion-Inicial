"""Edran original procedural SFX, stdlib only. Run from any directory."""
import hashlib, json, math, random, struct, wave
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]/"assets/edran_audio/sfx"
RATE=22050
# frequency start/end, seconds, noise mix, harmonic character
CUES={
"melee":(340,86,.18,.65,1),"melee_alt":(480,120,.15,.55,2),
"projectile":(830,310,.24,.34,2),"impact":(160,45,.18,.55,1),
"impact_alt":(225,63,.15,.44,2),"block":(1050,320,.22,.28,3),
"critical":(880,1550,.32,.16,3),"dodge":(720,220,.23,.80,1),
"fire":(210,75,.37,.66,1),"ice":(1600,680,.38,.22,3),
"shock":(960,180,.28,.42,3),"poison":(285,130,.39,.35,2),
"void":(95,59,.45,.21,2),"blood":(170,104,.3,.27,2),
"arcane":(440,660,.36,.15,3),"elite_warning":(440,330,.48,.08,3),
"boss_warning":(147,95,.65,.12,3),"death":(150,43,.35,.48,1),
"loot_common":(440,550,.19,.05,2),"loot_magic":(523,785,.24,.04,3),
"loot_rare":(659,988,.32,.03,3),"loot_legendary":(523,1047,.52,.02,3),
"loot_set":(392,784,.48,.03,3),"ui_confirm":(640,960,.12,.02,2),
"ui_error":(310,155,.19,.09,2),"heal":(330,660,.35,.07,3)
}
def generate():
    ROOT.mkdir(parents=True,exist_ok=True); manifest={}
    for index,(name,(f0,f1,dur,mix,harm)) in enumerate(CUES.items()):
        rng=random.Random(20261205+index); n=round(RATE*dur); output=[]; phase=0.; smooth=0.
        for i in range(n):
            t=i/RATE; u=i/(n-1)
            # decaying chord / transients, double warning pulse distinguished by rhythm
            freq=f0*(f1/f0)**u; phase+=2*math.pi*freq/RATE
            noise=rng.uniform(-1,1); smooth=.78*smooth+.22*noise
            tonal=math.sin(phase)+.27*math.sin(phase*harm+.2)+.16*math.sin(phase*1.503)
            envelope=min(1,t/.009)*max(0,1-u)**1.65
            if name.endswith("warning"): envelope*=.22+.78*math.sin(math.pi*u*(3 if name.startswith("boss") else 2))**2
            if name.startswith("loot_"): tonal=.7*math.sin(phase)+.38*math.sin(phase*1.25)+.22*math.sin(phase*1.5)
            output.append(envelope*((1-mix)*tonal+mix*(.55*noise+.45*smooth)))
        peak=max(map(abs,output)); gain=.68/peak
        raw=struct.pack("<"+"h"*n,*(round(x*gain*32767) for x in output))
        path=ROOT/(name+".wav")
        with wave.open(str(path),"wb") as w: w.setparams((1,2,RATE,n,"NONE","not compressed")); w.writeframes(raw)
        manifest[name]={"path":path.name,"durationMs":round(n/RATE*1000),"rateHz":RATE,"channels":1,"bits":16,"peakDbFS":round(20*math.log10(.68),2),"sha256":hashlib.sha256(path.read_bytes()).hexdigest()}
    (ROOT/"manifest.json").write_text(json.dumps({"origin":"Edran D original synthesized PCM; no samples or external assets","seed":20261205,"generator":"tools/audio_feedback/generate_sfx.py","cues":manifest},indent=2)+"\n")
if __name__=="__main__": generate()

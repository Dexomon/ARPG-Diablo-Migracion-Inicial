"""Original Edran soundscapes and score; Python stdlib + existing ffmpeg/libvorbis."""
import array, hashlib, json, math, random, subprocess, tempfile, wave
from pathlib import Path
BASE=Path(__file__).resolve().parents[2]/"assets/edran_audio"
RATE=22050
TAU=2*math.pi
AMBIENCE=["refuge","forest","ash","frost","citadel","abyss","interior"]
MUSIC={"exploration":(24, [45,48,43,41], [7,12,10,14,12,7,5,3]),
       "combat":(20,[38,41,36,40],[0,7,12,10,3,7,14,12]),
       "boss":(24,[33,36,31,34],[0,6,7,12,10,6,3,1])}
def hz(m): return 440*2**((m-69)/12)
def ambient(name,idx):
    dur=12; n=RATE*dur; rng=random.Random(8102+idx)
    base=[100,64,73,130,55,42,86][idx]
    # Periodic harmonic beds and filtered air/grain; exact silent seam for looping.
    lo=0; mid=0
    for i in range(n):
        t=i/RATE; u=t/dur
        raw=rng.uniform(-1,1); lo=.996*lo+.004*raw; mid=.90*mid+.10*raw
        wind=.45+.35*math.sin(TAU*(u*2+idx*.13))+.2*math.sin(TAU*u*5)
        drone=sum(math.sin(TAU*round(base*m*dur)*u+.4*j)/(j+2) for j,m in enumerate([1,1.5,2.01]))
        grain=0
        if name in ("forest","refuge"):
            for j in range(4):
                x=(t-j*2.7-.3)%dur
                if x<.34: grain+=math.sin(TAU*(930+idx*180)*x+180*x*x)*math.sin(math.pi*x/.34)**3*.19
        if name in ("interior","citadel"):
            x=t%3.2
            grain+=.22*math.exp(-5*x)*math.sin(TAU*180*x)
        if name=="abyss": drone+=.32*math.sin(TAU*31*t)*math.sin(TAU*u*3)
        edge=min(1,t/.08,(dur-t)/.08)
        yield edge*(.17*drone+wind*(.9*lo+.22*mid+.035*raw)+grain)
def music(name):
    dur,roots,motif=MUSIC[name]; beat=dur/32; n=RATE*dur
    for i in range(n):
        t=i/RATE; b=t/beat; bar=int(b)//8; root=roots[bar]; sub=b%1
        # harmonic pad, ostinato, mallet-like original phrase, rhythmic drum pulse.
        pad_env=min(1,(b%8)/.25,(8-b%8)/.4)
        pad=pad_env*sum(math.sin(TAU*hz(root+n)*t+.30*k)*.13 for k,n in enumerate((0,7,12,15)))
        pulse=math.exp(-sub*7)*math.sin(TAU*hz(root+([0,12,7,12][int(b)%4]))*sub*beat)*(.29 if name!="exploration" else .12)
        x=b%2; note=hz(root+12+motif[int(b//2)%len(motif)])
        melody=.18*math.sin(TAU*note*x*beat)*min(1,x/.08)*math.exp(-x*1.8)
        drum=0 if name=="exploration" else .26*math.sin(TAU*(55*sub*beat-18*(sub*beat)**2))*math.exp(-sub*12)*(1 if int(b)%2==0 else .35)
        edge=min(1,t/.10,(dur-t)/.10)
        yield edge*(pad+pulse+melody+drum)
def write(name,folder,samples):
    a=list(samples); peak=max(map(abs,a)); gain=.48/peak if folder=="ambience" else .58/peak
    path=BASE/folder/(name+".ogg"); path.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav=Path(tmp)/"src.wav"
        pcm=array.array("h",(round(x*gain*32767) for x in a))
        import sys
        if sys.byteorder!="little": pcm.byteswap()
        with wave.open(str(wav),"wb") as w: w.setparams((1,2,RATE,len(a),"NONE","not compressed")); w.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-fflags","+bitexact","-i",str(wav),"-map_metadata","-1","-c:a","libvorbis","-flags:a","+bitexact","-q:a","2",str(path)],check=True)
    return {"id":name,"file":path.name,"seconds":len(a)/RATE,"rateHz":RATE,"channels":1,"peakPCMDbFS":round(20*math.log10(.48 if folder=="ambience" else .58),2),"sha256":hashlib.sha256(path.read_bytes()).hexdigest()}
def main():
    for folder, rows in [("ambience",[write(n,"ambience",ambient(n,i)) for i,n in enumerate(AMBIENCE)]),("music",[write(n,"music",music(n)) for n in MUSIC])]:
        (BASE/folder/"manifest.json").write_text(json.dumps({"origin":"Edran D original synthesis/composition; no samples or external melody","generator":"tools/ambient_audio/generate_loops.py","encoder":subprocess.check_output(["ffmpeg","-version"],text=True).splitlines()[0],"loops":rows},indent=2)+"\n")
if __name__=="__main__": main()

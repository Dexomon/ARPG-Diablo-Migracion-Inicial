"""Original Edran class heraldry and stylized busts. Standard Python only.
Run from anywhere; stable local SVG + JSON bytes, no downloaded graphics/fonts."""
from pathlib import Path
import hashlib,json,random,math
ROOT=Path(__file__).resolve().parents[2]/"assets/edran_presentation/classes"
# Class catalog IDs (paladín canonical, paladin filename slug)
CLASSES=[
("guerrero","guerrero","Guerrero","#C29961","#5d4032","#8c9ca2","Vanguardia"),
("cazador","cazador","Cazador","#81B586","#283f36","#6e8f78","Rastreador"),
("arcanista","arcanista","Arcanista","#A39BE1","#37364f","#737eaa","Artes arcanas"),
("paladín","paladin","Paladín","#DFCD9D","#514433","#d1c5a9","Custodia"),
("asesino","asesino","Asesino","#A7A2B4","#26353c","#718a91","Sigilo"),
("nigromante","nigromante","Nigromante","#8599B9","#373344","#8a899e","Artes umbrías"),
("monje","monje","Monje","#CB9578","#573c30","#aa805c","Disciplina"),
]
def p(d,fill="none",stroke="none",w=1.5,extra=""):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round" {extra}/>'
def circ(x,y,r,fill,stroke="none",w=1,extra=""):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" {extra}/>'
def glyph(slug):
    # Distinct, high-contrast silhouettes, not skill glyphs.
    s={"guerrero":[p("M128 35 144 65 137 153 160 158 160 170 137 174 137 209 119 209 119 174 96 170 96 158 119 153 112 65Z","accent","pale",3),p("M69 92 89 103 89 147 75 170 60 147 60 108Z","muted","accent",4),p("M187 92 196 108 196 147 181 170 167 147 167 103Z","muted","accent",4)],
       "cazador":[p("M76 39Q195 76 182 157Q164 190 76 217L114 128Z","none","accent",11),p("M76 39 114 128 76 217","none","pale",3),p("M52 128H204","none","pale",8),p("M203 128 171 108 177 128 171 148Z","accent"),p("M56 128 42 113 82 118 88 128 82 138 42 143Z","accent")],
       "arcanista":[p("M128 35 159 89 215 128 159 167 128 221 97 167 41 128 97 89Z","none","accent",8),circ(128,128,40,"none","pale",5),p("M128 96 144 128 128 160 112 128Z","accent"),circ(128,56,7,"pale"),circ(200,128,7,"pale"),circ(128,200,7,"pale"),circ(56,128,7,"pale")],
       "paladin":[p("M128 45 183 67 177 154Q163 190 128 214Q93 190 79 154L73 67Z","muted","accent",7),p("M128 69 151 115 180 128 151 141 128 187 105 141 76 128 105 115Z","accent","pale",3),p("M128 98V158M98 128H158","none","pale",5)],
       "asesino":[p("M72 43 108 56 151 140 174 143 183 158 169 170 204 208 188 221 153 183 140 196 127 182 137 156 53 66Z","accent","pale",2),p("M184 43 148 56 105 140 82 143 73 158 87 170 52 208 68 221 103 183 116 196 129 182 119 156 203 66Z","muted","pale",4)],
       "nigromante":[p("M82 49H174L165 72 149 108 128 128 149 148 165 184 174 207H82L91 184 107 148 128 128 107 108 91 72Z","muted","accent",8),p("M102 71H154L128 112Z","pale"),p("M100 186 128 145 156 186Z","accent"),p("M62 94 48 128 62 162M194 94 208 128 194 162","none","pale",5)],
       "monje":[circ(128,128,80,"none","accent",8),p("M128 56 144 103 191 128 144 153 128 200 112 153 65 128 112 103Z","muted","pale",4),circ(128,128,14,"accent"),*[circ(128+65*math.sin(i*math.tau/8),128+65*math.cos(i*math.tau/8),6,"pale") for i in range(8)]],
       "fallback":[p("M128 48 200 128 128 208 56 128Z","muted","accent",7),circ(128,128,25,"none","pale",7)]}
    return "".join(s[slug])
# Shared portrait components. Each design has distinct silhouette, costume, and implement.
SKIN='url(#skin)'
SHADE='#774f49'
INK='#10151b'
def face(hair,eyes="#eee0c7",beard=False,offset=0):
    s=p("M96 70Q103 54 128 56Q155 55 162 76L157 121Q150 144 128 155Q108 145 99 126L92 99Z",SKIN,INK,2.6)
    s+=p("M128 59Q157 59 162 78L156 121 143 142 128 155 135 121 136 103Z",SHADE,"none",1, 'opacity=".54"')
    s+=p("M100 95Q111 87 122 94M135 94Q146 88 155 96","none",hair,4)
    s+=p("M102 100 119 100 110 104ZM137 100 153 100 146 104Z",eyes,INK,1.5)
    s+=p("M125 97 121 119 132 121M118 134Q128 137 138 132","none","#513331",2.1)
    s+=p("M101 106 106 119M150 108 146 121","none","#d7a78b",1.8)
    if beard:s+=p("M99 121 112 130 128 127 144 130 157 119 153 142 128 166 104 146Z",hair,INK,2)+p("M114 138 128 153 142 138M128 139V159","none","#b18c69",1.5)
    return s
def torso():
    return p("M28 244Q31 189 75 165L103 150 128 165 153 150 181 166Q224 186 229 244Z","url(#cloth)",INK,3)
def plates():
    return p("M29 224 41 186 78 161 100 178 84 208 105 244H25Z","url(#armor)",INK,3)+p("M227 224 215 186 178 161 156 178 172 208 151 244H231Z","url(#armor)",INK,3)+p("M36 207 73 179 89 184M220 207 183 179 167 184M48 228 82 211M208 228 174 211","none","accent",3)
def robe():
    return p("M30 244Q39 193 74 169L103 153 128 177 153 153 182 169Q217 192 227 244Z","url(#cloth)",INK,3)+p("M78 169 128 177 111 244H87ZM178 169 128 177 145 244H170Z","url(#armor)",INK,2)+p("M80 174 116 218M177 174 140 218","none","accent",3)
def hood():
    return p("M65 131 72 83Q87 53 128 31Q170 56 184 88L194 133 173 162 156 142 97 142 83 162Z","url(#cloth)",INK,3)+p("M87 131 88 93Q104 61 128 54Q153 60 168 92L169 132 151 154H105Z","#20212b",INK,2)+p("M71 128 82 89Q96 63 128 43Q158 63 176 90L187 129","none","accent",3)
def details(slug):
    # Behind-character weapons are symbolic design accents, not gameplay/equipment.
    if slug=="guerrero":
        return p("M208 40 218 50 184 176 167 174 195 48Z","url(#armor)","accent",2)+p("M167 171 207 181M181 174 170 208","none","accent",7)+torso()+plates()+p("M100 169 128 183 156 169 151 228 128 239 105 228Z","url(#armor)",INK,2)+face("#3b2d29",beard=True)+p("M87 98 84 77 96 55 128 42 160 55 173 77 169 98 151 84 128 80 105 84Z","url(#armor)",INK,3)+p("M94 77 128 53 162 77M128 50V80","none","accent",4)+p("M90 87 97 115 106 121 103 94M166 87 159 115 150 121 153 94","url(#armor)",INK,2)
    if slug=="cazador":
        return p("M35 40Q80 81 62 145Q52 178 30 204","none","accent",6)+p("M35 40 42 120 30 204","none","#d6cda9",1.5)+p("M198 38 211 128M189 45 211 38 219 55M202 38 209 51","none","accent",4)+robe()+hood()+face("#43342a",eyes="#a1ca9a")+p("M65 129Q93 152 128 151Q162 150 194 129L183 172 128 196 72 173Z","url(#cloth)",INK,3)+p("M76 157 128 183 181 157","none","accent",3)+p("M89 177 104 219 97 243M163 177 150 216","none","#c6a875",4)
    if slug=="arcanista":
        return p("M206 234 207 76","none","accent",6)+circ(207,65,21,"none","accent",3)+circ(207,65,12,"#bde8ed","pale",2)+p("M207 36 218 65 207 94 196 65Z","none","#9bc9d9",3)+robe()+p("M88 74Q80 120 89 157L72 185 111 178 128 155 145 178 185 185 168 157Q178 117 168 76Q160 38 128 40Q95 37 88 74Z","#d6d0cf",INK,3)+face("#726875",eyes="#c4d8f7")+p("M91 84Q97 50 128 43Q158 50 166 84L143 73 128 79 113 73Z","url(#armor)",INK,2)+p("M97 70 116 63 128 42 140 63 159 70 128 84Z","accent",INK,2)+circ(128,64,7,"#c4eaf2","pale",2)+p("M105 171 128 184 151 171 156 198 128 218 100 198Z","url(#armor)",INK,2)+circ(128,193,9,"#cee5f4","accent",3)
    if slug=="paladin":
        return circ(128,95,59,"none","accent",5)+p("M128 23V10M69 43 53 28M187 43 203 28M63 95H41M193 95H215","none","accent",3)+torso()+plates()+p("M96 168 128 177 160 168 153 236 128 245 103 236Z","url(#armor)",INK,2)+p("M128 179 142 200 161 209 142 218 128 238 114 218 95 209 114 200Z","accent",INK,2)+p("M87 83 99 58 128 45 157 58 169 83 160 132 144 155 128 161 112 155 96 132Z","url(#armor)",INK,3)+p("M91 97 113 90 128 101 143 90 165 97 160 108 139 107 128 117 117 107 96 108Z","#18242b","accent",2)+p("M128 51V92M128 117V155M109 128V140M119 131V147M137 131V147M147 128V140","none","accent",3)
    if slug=="asesino":
        return p("M47 61 62 60 105 188 90 195Z","url(#armor)","accent",2)+p("M209 61 194 60 151 188 166 195Z","url(#armor)","accent",2)+robe()+hood()+face("#282c32",eyes="#e4dfc7")+p("M91 112 112 117 128 114 145 117 164 112 157 144 128 163 99 144Z","#242e36",INK,3)+p("M96 125 128 136 161 125M103 141 128 151 153 141","none","accent",2)+p("M81 175 107 184 105 245 76 245M175 175 149 184 151 245 180 245","none","accent",3)+p("M111 187 141 194 145 203 115 196Z","url(#armor)",INK,2)
    if slug=="nigromante":
        return p("M205 244V75","none","accent",6)+p("M190 72 205 42 220 72 205 91Z","#8497ad","pale",2)+circ(205,67,8,"#d7e5e9")+robe()+hood()+p("M97 77 128 57 159 77 157 121 143 147 128 154 113 147 99 121Z","#c7c4b9",INK,3)+p("M101 95 118 92 123 104 106 108ZM133 104 138 92 155 95 150 108Z","#344754",INK,2)+p("M128 99 121 118 135 118M113 131 128 136 143 131","none","#715f68",3)+p("M98 82 128 76 158 82","none","accent",3)+p("M70 174Q104 193 128 180Q152 193 186 174L176 199 128 220 80 199Z","url(#armor)",INK,3)+p("M119 191H137L128 201 137 211H119L128 201Z","pale","accent",2)
    if slug=="monje":
        return circ(128,89,58,"none","accent",3)+torso()+p("M64 175 104 152 128 177 156 154 195 184 177 244H61Z","url(#cloth)",INK,2)+p("M74 172 96 158 185 244H147L67 190Z","url(#armor)",INK,3)+face("#342922",eyes="#ebdfc2")+p("M96 79Q98 50 128 48Q155 48 161 80Q144 64 128 64Q112 64 96 79Z",SKIN,INK,2)+p("M110 72 128 70 146 72","none","#9f6d59",2)+p("M123 80 128 76 133 80","none","accent",2)+p("M100 155Q101 191 128 201Q156 191 156 155","none","#342922",7)+''.join(circ(128+36*math.sin(i*math.pi/10),159+40*math.cos(i*math.pi/10),5,"#ddac79",INK,1) for i in range(-5,6))
    return p("M31 244Q42 180 97 158L128 179 159 158Q213 181 225 244Z","url(#cloth)",INK,3)+hood()+p("M98 88 128 69 158 88 151 134 128 153 105 134Z","#18242b","accent",2)+p("M128 94 143 114 128 134 113 114Z","accent")
def svg(slug,accent,cloth,armor,kind):
    pale="#f0e4ca"; muted=cloth
    defs=f'''<defs><radialGradient id="bg" cx=".48" cy=".42" r=".72"><stop stop-color="{cloth}"/><stop offset="1" stop-color="#11161d"/></radialGradient><linearGradient id="cloth" x1="0" x2="1" y1="0" y2=".9"><stop stop-color="{cloth}"/><stop offset=".55" stop-color="#1b232d"/><stop offset="1" stop-color="{cloth}"/></linearGradient><linearGradient id="armor" x1="0" x2="1" y1="0" y2="1"><stop stop-color="{armor}"/><stop offset=".45" stop-color="#303944"/><stop offset=".58" stop-color="{armor}"/><stop offset="1" stop-color="#29313a"/></linearGradient><linearGradient id="skin" x1="0" x2="1" y1="0" y2="1"><stop stop-color="#e4b99b"/><stop offset=".62" stop-color="#bf8c76"/><stop offset="1" stop-color="#80574e"/></linearGradient></defs>'''
    base='<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'+defs
    base+='<rect x="2" y="2" width="252" height="252" rx="18" fill="#10151c" stroke="#665b4d" stroke-width="2"/><rect x="9" y="9" width="238" height="238" rx="12" fill="url(#bg)" stroke="accent" stroke-width="1.6"/>'
    base+=p("M19 66V37L37 19H66M190 19H219L237 37V66M19 190V219L37 237H66M190 237H219L237 219V190","none","accent",3)
    if kind=="portrait":
        # Ornament is deliberately behind the subject, not a fake animation.
        base+=p("M40 218V116Q40 41 128 19Q216 41 216 116V218","none","accent",1.5,'opacity=".35"')
        base+=circ(128,104,75,"none","accent",1.7,'opacity=".25"')
        rng=random.Random(slug)
        for i in range(34):
            x=rng.randint(26,230); y=rng.randint(23,226)
            base+=circ(x,y,rng.choice([.5,1,1.5]),"pale","none",1,'opacity=".27"')
        base+=details(slug)
        base+=p("M22 244H234","none","accent",3)
    else:
        base+=circ(128,128,106,"none","accent",2,'opacity=".5"')+circ(128,128,94,"none","accent",1,'opacity=".45"')
        base+="".join(circ(128+106*math.sin(i*math.tau/12),128+106*math.cos(i*math.tau/12),2.5,"accent") for i in range(12))
        base+=glyph(slug)
    return (base+'</svg>\n').replace('"accent"',f'"{accent}"').replace('"pale"',f'"{pale}"').replace('"muted"',f'"{muted}"')
def main():
    ROOT.mkdir(parents=True,exist_ok=True)
    metadata={"schema":"edran-class-presentation-1","origin":"Original Edran D vector artwork; no third-party artwork, fonts, portraits or copied UI. Intended for Edran; same repository terms, no new external license dependencies.","generator":"tools/class_presentation/generate.py","classes":{}}
    for cid,slug,name,accent,cloth,armor,role in CLASSES+[("fallback","fallback","Clase desconocida","#b4b3ad","#383d43","#84909a","")]:
        row={"id":cid,"name":name,"slug":slug,"accent":accent,"roleLabel":role,"assets":{}}
        for kind in ["portrait","emblem"]:
            path=ROOT/(slug+"_"+kind+".svg")
            path.write_text(svg(slug,accent,cloth,armor,kind),encoding="utf-8",newline="\n")
            row["assets"][kind]={"file":path.name,"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"width":256,"height":256}
        metadata["classes"][cid]=row
    (ROOT/"manifest.json").write_text(json.dumps(metadata,ensure_ascii=False,indent=2)+"\n",encoding="utf-8",newline="\n")
if __name__=="__main__":main()

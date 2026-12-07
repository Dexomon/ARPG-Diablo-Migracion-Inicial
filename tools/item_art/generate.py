#!/usr/bin/env python3
"""Original Edran inventory artwork. Only Python stdlib; no external assets.
Run from any directory; canonical IDs come from the assembled Loot catalog.
All art is authored in a 128x128 viewBox, with material shading and edge highlights.
"""
import hashlib
import json
from pathlib import Path
import re
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/edran_items"

# Material palette: highlight, mid, shadow, trim, luminous accent.
STEEL = ("#e2e9ed", "#8195a0", "#34434e", "#bf9460", "#a9d0d6")
PALETTES = {
    "fragua": ("#f3c18b","#ad7360","#483237","#f2b365","#ff9d66"),
    "horizonte": ("#c2e0ae","#71876b","#273e34","#ccbb82","#90dbad"),
    "prisma": ("#dfc9ff","#8d80c2","#41385b","#d7b0f1","#b9e3fc"),
    "lucentia": ("#fff0b8","#c5a063","#65502f","#ffdd8e","#fff6cb"),
    "penumbra": ("#c9a8d9","#695779","#2c293a","#9f83bd","#e6a4ef"),
    "osario": ("#e8e0c5","#859a92","#344651","#c5cab0","#8cf2e4"),
    "equilibrio": ("#f1c2a8","#a87366","#4d343e","#e5b17a","#ffd8aa"),
    "viajero": ("#e0caa0","#9c8865","#514638","#ddd3ad","#98bee4"),
    "astros": ("#d9efff","#7384bd","#343b69","#c0c2ec","#b7caff"),
    "juramento-gris": ("#e1e3e6","#8f999f","#3e444d","#b6c0c7","#d2dfeb"),
}
UNIQUE = {
 "umbral":("penumbra","moon"), "vigilia":("lucentia","eye"), "bastion":("juramento-gris","tower"),
 "reloj":("astros","hourglass"), "sendero":("viajero","wing"), "resonancia":("prisma","rings"),
 "eclipse":("penumbra","eclipse"), "juramento":("fragua","shield"), "muralla":("fragua","tower"),
 "lucero":("horizonte","star"), "rastro":("horizonte","moon"), "constelacion":("astros","star"),
 "oraculo":("prisma","eye"), "aurora":("lucentia","sun"), "alba":("lucentia","wing"),
 "velo":("penumbra","wing"), "silencio":("penumbra","eye"), "cenotafio":("osario","crystal"),
 "eco":("osario","hourglass"), "loto":("equilibrio","lotus"), "serenidad":("equilibrio","sun"),
}
SET_SYMBOL = {"fragua":"flame","horizonte":"wing","prisma":"crystal","lucentia":"sun","penumbra":"moon","osario":"rings","equilibrio":"lotus","viajero":"star","astros":"star","juramento-gris":"shield"}

def p(d, fill="none", stroke="#15212b", width=1.7, extra=""):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linejoin="round" stroke-linecap="round" {extra}/>'
def e(cx,cy,rx,ry,fill,stroke="#18202a",width=1.5):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>'
def rect(x,y,w,h,rx,fill,stroke="#17212b"):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="1.5"/>'
def group(body,t):
    return f'<g transform="{t}">{body}</g>'
def rivets(points):
    return "".join(e(x,y,2.3,2.3,"url(#gold)","#4b3431",.8) for x,y in points)
def edge(d):
    return p(d,"none","url(#shine)",2)
def jewel(cx,cy,size=9):
    s=size
    return p(f"M{cx} {cy-s}l{s*.8} {s*.8} {-s*.25} {s*.9} {-s*.55} {s*.35} {-s*.55} {-s*.35} {-s*.25} {-s*.9}Z","url(#gem)","#241c2a",1.2)+p(f"M{cx} {cy-s}l{-s*.3} {s*.9} {-s*.5} {-s*.1}z","#ffffff","none",0, 'opacity=".65"')
def rune(name):
    lines = {
        "moon":"M36 7C5 4 -3 36 16 48Q30 56 46 40 17 42 23 15Z",
        "star":"M25 1L32 18 50 25 32 32 25 49 18 32 0 25 18 18Z",
        "sun":"M25 2v9m0 28v9M2 25h9m28 0h9M9 9l6 6m20 20 6 6M9 41l6-6m20-20 6-6M25 12a13 13 0 1 0 .1 0Z",
        "eye":"M2 25Q25 0 48 25 25 50 2 25Z M25 17a8 8 0 1 0 .1 0Z",
        "tower":"M9 46h32V21l-5-3V4h-7v8h-8V4h-7v14l-5 3Z M22 46V31h6v15",
        "hourglass":"M7 4H43M7 46H43M12 5Q9 19 25 25 41 31 38 45M38 5Q41 19 25 25 9 31 12 45M15 11h20",
        "wing":"M4 46L17 17 47 4l-6 13-10 5 5 3-9 7-8 1-7 13Z M15 35l23-22",
        "rings":"M30 23a15 15 0 1 1-30 0 15 15 0 0 1 30 0ZM50 28a15 15 0 1 1-30 0 15 15 0 0 1 30 0Z",
        "eclipse":"M25 3a22 22 0 1 0 .1 0ZM30 9Q9 17 18 35 31 46 43 28",
        "shield":"M25 3L46 12V29Q39 43 25 48 11 43 4 29V12Z M25 11v29M10 20h30",
        "crystal":"M25 2L42 16 38 37 25 48 12 37 8 16Z M25 2v46M8 16l17 6 17-6",
        "lotus":"M25 47Q1 46 4 17 17 19 20 27L25 2l5 25q3-8 16-10Q49 46 25 47Z",
        "flame":"M26 2Q17 16 33 22L39 13Q54 42 29 49 7 51 4 31 5 21 16 14 12 29 24 30Z",
    }
    return p(lines[name],"none","url(#glow)",3.1)

def weapon(kind):
    # Intentionally stylized fantasy silhouettes, not real-world construction diagrams.
    if kind=="mandoble":
        return p("M18 99L84 17 112 9 105 38 39 112Z","url(#steel)")+p("M28 102L98 23 112 9 105 38 39 112Z","url(#shade)") + edge("M23 99L91 19 108 11")+p("M33 79l17 15-6 7-18-15z","url(#gold)")+group(rect(0,0,9,24,3,"url(#leather)") + rect(-3,-1,15,6,2,"url(#gold)") + rect(-2,22,13,5,2,"url(#gold)"),"translate(25 91) rotate(42)")+jewel(40,86,5)
    if kind=="daga":
        return p("M23 92L78 25 114 13 99 50 44 107Z","url(#steel)")+p("M34 99L94 34 114 13 99 50 44 107Z","url(#shade)")+edge("M27 91L80 28 111 15")+p("M28 77L54 97 48 105 20 85Z","url(#gold)")+group(rect(0,0,11,20,4,"url(#leather)") + rect(-2,18,15,6,3,"url(#gold)"),"translate(29 95) rotate(40)")+jewel(37,88,5)
    if kind=="martillo":
        return p("M14 107L70 43 83 54 31 122Z","url(#leather)")+p("M44 68L55 78 50 84 38 74ZM25 91l12 10-5 7-12-10Z","url(#gold)")+p("M54 18L76 8 118 35 109 64 84 72 44 46Z","url(#steel)")+p("M76 8L118 35 97 43 54 18Z","url(#shine)")+p("M97 43L118 35 109 64 84 72Z","url(#shade)")+p("M54 28L96 53 91 64 50 39Z","url(#gold)")+jewel(74,40,9)
    if kind=="hacha":
        return p("M17 109L81 27 92 38 30 121Z","url(#leather)")+edge("M22 108L84 34")+p("M63 25Q86 4 117 13L123 34Q102 60 76 59L57 43Z","url(#steel)")+p("M117 13L123 34Q102 60 76 59L69 52Q96 47 111 23Z","url(#shine)")+p("M65 25L83 23 102 40 87 51 60 44Z","url(#gold)")+jewel(78,37,8)+p("M51 66l10 8-8 10-11-8Z","url(#gold)")
    if kind=="maza":
        return p("M19 111L78 39 88 48 31 122Z","url(#leather)")+p("M49 73l10 8-5 7-11-8Z","url(#gold)")+p("M60 16L83 7 110 18 121 42 105 68 79 69 58 52 49 34Z","url(#gold)")+p("M83 7l4 21 23-10 11 24-22 5 6 21-26 1-2-24-19 7-9-18 22-4Z","url(#steel)")+jewel(86,37,13)
    if kind=="arco":
        return p("M22 111Q76 113 98 59 111 33 105 13L116 5Q125 43 106 75 74 125 13 119Z","url(#leather)")+p("M23 111Q73 114 98 59 111 33 105 13L116 5Q118 40 102 72 74 117 13 119Z","url(#gold)")+p("M22 111L111 11","none","#d7e2de",2)+p("M31 96Q39 95 49 101L44 110 31 110ZM94 37l10 4-5 13-11-4Z","url(#steel)")+jewel(80,83,7)+edge("M26 116Q83 107 104 56")
    if kind in ("baculo","varita"):
        staff=kind=="baculo"
        stem=p("M14 110L74 42 82 48 24 122Z" if staff else "M24 102L79 36 91 46 34 114Z","url(#leather)") + p("M44 81l9 7-5 7-9-8Z","url(#gold)")
        crown = p("M70 53L58 28 72 9 93 5 111 19 116 40 96 61 82 65Z","url(#gold)") + p("M74 48L66 29 81 15 99 18 107 37 91 52Z","url(#shade)") + jewel(86,33,19) + edge("M69 25L81 13 99 16")
        if not staff: crown=p("M73 38L75 17 95 10 112 25 110 42 91 58Z","url(#gold)")+jewel(94,34,17)+p("M110 9V18M121 21l-8 4M117 42l8 3","none","#e9dfff",2.5)
        return stem+crown
    if kind=="guadana":
        return p("M16 113L78 23 88 29 29 123Z","url(#leather)")+p("M78 23Q52 9 14 44 6 49 5 65 41 35 68 45L88 29Z","url(#steel)")+p("M78 23Q52 9 14 44L5 65Q39 33 65 39Z","url(#shine)")+p("M71 23l18-1 10 13-13 14-17-6Z","url(#gold)")+jewel(84,35,8)+p("M37 83L46 89 40 100 31 94Z","url(#gold)")
    if kind=="garras":
        body=p("M28 93L38 57 71 46 94 60 91 95 64 117 34 111Z","url(#leather)")+p("M38 57l33-11 23 14-8 30-31 4-17-13Z","url(#gold)")+jewel(66,70,11)
        for i in range(3):
            body+=group(p("M0 47Q-4 18 20 2 13 24 14 44L8 52Z","url(#steel)")+edge("M3 43Q1 20 18 5"),f"translate({37+i*19} {28-i*7}) rotate(17)")
        return body
    if kind=="nudillos":
        body=p("M20 50L34 28 80 22 108 37 112 76 98 103 47 114 19 93Z","url(#leather)")+p("M25 46l16-21 44-4 22 17 2 27-27 13-56-5Z","url(#steel)")
        for i in range(4):
            body+=e(37+i*18,46-i*2,9,12,"#20232a")+e(37+i*18,43-i*2,5,6,"url(#gold)")
        return body+p("M29 78l57 2 19-13-8 26-49 12-23-18Z","url(#gold)")+jewel(64,91,10)+rivets([(32,84),(92,85)])
    raise ValueError(kind)

def armor(kind):
    if kind=="casco":
        return p("M18 53Q20 13 64 8 107 13 110 53L104 86 86 114 72 102 64 81 55 102 41 114 24 86Z","url(#steel)")+p("M64 8L80 26 88 51 64 61 40 51 48 26Z","url(#shine)")+p("M23 52Q64 44 107 52L101 70 73 69 64 82 55 69 28 70Z","url(#shade)")+p("M33 57h22l-2 8H35ZM73 57h22l-2 8H75Z","#101720","#111720")+p("M60 18h8v65l-4 10-4-10Z","url(#gold)")+p("M27 78L47 82 52 103 42 112 26 85ZM101 78L81 82 76 103 86 112 102 85Z","url(#shade)")+jewel(64,34,8)+rivets([(29,77),(99,77),(44,97),(84,97)])
    if kind=="pecho":
        return p("M39 12L64 23 89 12 117 31 107 60 94 53 97 104 64 122 31 104 34 53 21 60 11 31Z","url(#steel)")+p("M39 15l25 17 25-17-6 34-19 12-19-12Z","url(#leather)")+p("M10 31L39 12 48 39 31 61 15 50Z","url(#shade)")+p("M118 31L89 12 80 39 97 61 113 50Z","url(#shade)")+p("M43 42L64 53 85 42 91 80 64 95 37 80Z","url(#steel)")+edge("M44 49L64 58 84 49M42 72l22 11 22-11")+p("M32 94l32 13 32-13 1 10-33 18-33-18Z","url(#gold)")+jewel(64,66,14)+rivets([(27,38),(101,38),(42,97),(86,97)])
    if kind=="guantes":
        hand=p("M9 54L6 36 6 15q4-9 11-3l6 23V6q5-8 11-2l3 31 3-31q7-6 11 2l-1 31 6-20q8-6 12 2l-6 42-4 20-25 9-23-15Z","url(#steel)")+p("M9 53L24 39 49 42 62 57 57 78 31 85 13 72Z","url(#leather)")+p("M10 64L31 74 58 63 56 81 31 92 10 80Z","url(#gold)")+jewel(34,58,9)+rivets([(16,72),(51,72)])
        return group(hand,"translate(5 14) rotate(-9 32 46) scale(.85)")+group(hand,"translate(119 28) scale(-.78 .78) rotate(-11 32 46)")
    if kind=="botas":
        boot=p("M13 3L46 4 49 54 66 66 68 79 60 85H4L0 73 11 63 16 48Z","url(#leather)")+p("M13 3L46 4 48 17 13 18Z","url(#gold)")+p("M13 24l34-1v9l-33 1ZM14 43h34v9H14Z","url(#steel)")+p("M12 59L49 54 65 67 68 78H4L2 70Z","url(#steel)")+p("M0 73h68v12H4Z","url(#shade)")+jewel(31,38,6)+edge("M5 69L28 63 49 62")
        return group(boot,"translate(50 11) scale(.92)")+group(boot,"translate(8 33) scale(.97)")
    if kind=="anillo":
        return e(64,78,42,37,"url(#gold)") + e(64,79,27,24,"#0d151d","#cbb07a",2)+p("M24 69Q26 96 61 110 95 106 104 75Q99 110 64 116 29 111 24 69Z","url(#shade)")+p("M37 38L50 16 78 16 91 38 78 62H50Z","url(#gold)")+jewel(64,37,24)+rivets([(35,58),(93,58)])
    if kind=="amuleto":
        body=""
        for i in range(12):
            x=18+i*8.2
            y=10+37*(1-((x-64)/46)**2)
            body+=group(e(x,y,5.2,8,"url(#gold)","#3a2d2c",1.3),f"rotate({(x-64)*.6} {x} {y})")
        return body+p("M64 42L88 61 82 97 64 120 46 97 40 61Z","url(#gold)")+p("M64 50L80 64 76 92 64 108 52 92 48 64Z","url(#shade)")+jewel(64,78,25)+rivets([(64,49),(47,90),(81,90),(64,109)])
    raise ValueError(kind)

def gem_shape(index):
    shapes=[
     ("M64 13L96 37 96 84 64 115 32 84 32 37Z","M64 13L48 43 64 115 80 43Z"),
     ("M64 9L101 33 113 66 64 119 15 66 27 33Z","M64 9L40 46 64 119 88 46Z"),
     ("M38 17H90L107 34V94L90 111H38L21 94V34Z","M38 17L43 38H85L90 17M21 34l22 4v52L21 94M43 90h42l22 4M85 38l22-4v60l-22-4Z"),
     ("M64 10L110 54 88 105H40L18 54Z","M64 10L48 53 40 105M64 10L80 53 88 105M18 54h92"),
     ("M64 10L102 27 112 70 83 111H45L16 70 26 27Z","M64 10L43 44 64 110 85 44Z"),
     ("M64 7L112 51 64 121 16 51Z","M64 7L44 51 64 121 84 51Z")]
    outline,facets=shapes[index%6]
    return p(outline,"url(#gem)","#27333f",2.8)+p(facets,"#ffffff","#ffffff",1.8,'opacity=".28"')+edge(outline)+p("M41 33l18-10-8 19Z","#ffffff","none",0,'opacity=".8"')
def resource(kind):
    if kind=="gold":
        return e(68,87,43,22,"url(#gold)")+e(68,79,43,22,"url(#gold)")+e(49,62,35,18,"url(#gold)")+e(49,55,35,18,"url(#gold)")+e(82,43,30,28,"url(#gold)")+e(82,43,23,22,"none","#60462b",2)+group(rune("sun"),"translate(68 29) scale(.56)")
    if kind=="metal":
        return p("M18 69L47 39 111 42 121 76 88 99H12Z","url(#steel)")+p("M18 69H85L111 42 121 76 88 99H12Z","url(#shade)")+p("M18 69L47 39 111 42 85 69Z","url(#shine)")+p("M27 50L52 22 107 25 115 49 86 70H22Z","url(#steel)")+edge("M28 50L52 23 105 26")+p("M37 49h57","none","#52626a",2)
    if kind=="dust":
        return p("M29 44L44 28 84 28 99 44 114 89 95 114H33L14 89Z","url(#leather)")+p("M29 44l15-16h40l15 16-16 14H45Z","url(#gold)")+p("M36 31L28 15 100 15 92 31Z","url(#leather)")+p("M41 18h46","none","#edc2a2",3)+p("M43 70Q64 58 85 70L95 92H33Z","url(#gem)")+rivets([(23,88),(105,88),(64,68)])
    if kind in ("potion","essence"):
        return p("M48 14H80V39Q113 60 107 88T64 116Q21 116 21 86 16 60 48 39Z","url(#steel)") + p("M28 72Q47 58 64 69T100 70L99 92Q89 109 64 109T29 91Z","url(#gem)") + rect(44,11,40,16,5,"url(#gold)") + p("M38 51Q26 64 31 80","none","#fff",4,'opacity=".55"') + p("M60 76h8v24h-8Z M52 84h24v8H52Z" if kind=="potion" else "M64 74l11 12-11 14-11-14Z","url(#glow)","none")
    if kind=="shards":
        return group(gem_shape(0),"translate(4 41) scale(.55) rotate(-18 64 64)")+group(gem_shape(5),"translate(45 9) scale(.61) rotate(15 64 64)")+group(gem_shape(2),"translate(55 64) scale(.40)")
    # Engraved catalysts: different real wallet keys, no invented gameplay items.
    sym={"weapon":"star","armor":"shield","jewelry":"rings","universal":"crystal"}[kind]
    return p("M64 8L109 33 115 84 64 120 13 84 19 33Z","url(#gold)")+p("M64 19L99 40 101 78 64 106 27 78 29 40Z","url(#shade)")+group(rune(sym),"translate(33 33) scale(1.24)")+rivets([(64,15),(108,37),(108,80),(64,111),(20,80),(20,37)])

def svg(body,palette,identity=""):
    hi,mid,shadow,trim,light=palette
    defs=f'''<defs><linearGradient id="steel" x1="0" y1="0" x2=".85" y2="1"><stop stop-color="{hi}"/><stop offset=".32" stop-color="{mid}"/><stop offset=".51" stop-color="{hi}"/><stop offset="1" stop-color="{shadow}"/></linearGradient>
<linearGradient id="shade" x1="0" y1="0" x2="1" y2="1"><stop stop-color="{mid}"/><stop offset="1" stop-color="{shadow}"/></linearGradient>
<linearGradient id="shine" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#fff7de"/><stop offset=".7" stop-color="{hi}"/><stop offset="1" stop-color="{mid}"/></linearGradient>
<linearGradient id="gold" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#f2e4b5"/><stop offset=".46" stop-color="{trim}"/><stop offset="1" stop-color="#5c4135"/></linearGradient>
<linearGradient id="leather" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#9d765b"/><stop offset=".45" stop-color="{shadow}"/><stop offset="1" stop-color="#211d24"/></linearGradient>
<radialGradient id="gem" cx=".34" cy=".24" r=".9"><stop stop-color="#fff5de"/><stop offset=".24" stop-color="{light}"/><stop offset=".7" stop-color="{mid}"/><stop offset="1" stop-color="{shadow}"/></radialGradient>
<linearGradient id="glow"><stop stop-color="{light}"/><stop offset="1" stop-color="#fff3cd"/></linearGradient></defs>'''
    shadow_art=e(64,111,48,9,"#080e15","none",0)
    badge=""
    if identity:
        badge=e(104,104,19,19,"#141923",trim,1.8)+group(rune(identity),"translate(92 92) scale(.48)")
    return '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">'+defs+shadow_art+body+badge+"</svg>\n"

def parse_rows(source):
    # These catalog literals are JSON row objects on separate lines.
    return [json.loads(line.strip().rstrip(",")) for line in source.read_text().splitlines() if line.strip().startswith('{"id":')]
def main():
    bases=parse_rows(ROOT/"loot/catalog.gd")
    resonance=parse_rows(ROOT/"loot/resonance_catalog.gd")
    uniques=[r for r in resonance if "stat" in r]
    sets=[r for r in resonance if "slots" in r]
    assert len(bases)==17 and len(uniques)==21 and len(sets)==10
    output={}
    def add(key,body,palette=STEEL,identity=""):
        output[key]=svg(body,palette,identity)
    by_id={r["id"]:r for r in bases}
    def body(row): return weapon(row["id"]) if row["slot"]=="arma" else armor(row["id"])
    for row in bases: add("base_"+row["id"],body(row))
    for row in uniques:
        pal,sym=UNIQUE[row["id"]]
        add("power_"+row["id"],p("M64 8L111 34V86L64 120 17 86V34Z","url(#gold)")+p("M64 17L102 40V81L64 108 26 81V40Z","url(#shade)")+group(rune(sym),"translate(34 34) scale(1.2)"),PALETTES[pal])
        for base in bases:
            if base["slot"]==row["slot"] and (row["cls"] is None or row["cls"] in base["classes"]):
                add("unique_"+row["id"]+"_"+base["id"],body(base),PALETTES[pal],sym)
    for row in sets:
        for slot in row["slots"]: add("set_"+row["id"]+"_"+slot,armor(slot),PALETTES[row["id"]],SET_SYMBOL[row["id"]])
    gem_colors=[("#ffbeb0","#b4484e","#4f2339","#c99e6a","#ff7769"),("#c3e5ff","#427cbe","#233a70","#c5b9af","#65c9ff"),("#c3ffd1","#4d966c","#214637","#bec788","#72ffaa"),("#fff1a8","#c79c3e","#765326","#e6b96d","#ffdc68"),("#edccff","#905cb7","#432866","#cfa1d2","#d597ff"),("#f8f8fa","#99bbc7","#40576b","#c8dfe7","#e4fbff")]
    for i,k in enumerate(["rubi","zafiro","esmeralda","topacio","amatista","diamante"]): add("gem_"+k,gem_shape(i),gem_colors[i])
    for i,k in enumerate(["coloso","depredador","abismo","invocador","corona","pulso"]):
        symbols=["tower","eye","moon","rings","sun","star"]
        add("gem_"+k,p("M64 7L112 35V93L64 121 16 93V35Z","url(#gold)")+group(gem_shape(i),"translate(18 18) scale(.72)"),gem_colors[(i+2)%6],symbols[i])
    for k in ["gold","dust","metal","essence","shards","weapon","armor","jewelry","universal","potion"]:
        pal=gem_colors[0] if k=="potion" else gem_colors[4] if k=="dust" else gem_colors[2] if k=="essence" else gem_colors[1] if k=="shards" else STEEL
        add("resource_"+k,resource(k),pal)
    OUT.mkdir(parents=True,exist_ok=True)
    for key,art in output.items(): (OUT/(key+".svg")).write_text(art,encoding="utf-8")
    manifest={"schema":"edran-item-art-1","provenance":"Original vector artwork authored for Edran. No external imagery.","files":{key:hashlib.sha256(art.encode()).hexdigest() for key,art in sorted(output.items())}}
    (OUT/"manifest.json").write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n")
    print("Generated",len(output),"illustrations", {prefix:sum(k.startswith(prefix+"_") for k in output) for prefix in ["base","unique","set","gem","resource","power"]})
if __name__=="__main__": main()

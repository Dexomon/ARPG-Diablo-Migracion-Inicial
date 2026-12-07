"""Generate original planning diagrams + index from canonical QA fixtures.
No coordinates in these SVGs are playable; no secret positions or rewards.
"""
from pathlib import Path
from html import escape
from xml.etree import ElementTree
import json

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/world/expansion_next"
ACTS = ["Bosque Maldito", "Desierto de Ceniza", "Cumbres Heladas", "Ciudadela Caída", "Abismo Infernal"]
LABEL = {"f":"Campos","c":"Cueva","h":"Casa abandonada","l":"Guarida","r":"Ruinas","m":"Mina","s":"Sótano"}
BGC, PANEL, GOLD, FG, MUTE, TEAL = "#18232a","#24343b","#e1c490","#e6e8db","#a9bcb9","#95c7c3"
def text(x, y, txt, size=16, color=FG, anchor="start", weight="normal"):
    return f'<text x="{x}" y="{y}" font-family="sans-serif" font-size="{size}" fill="{color}" text-anchor="{anchor}" font-weight="{weight}">{escape(str(txt))}</text>'
def rect(x,y,w,h,fill=PANEL,stroke=None,rx=9):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke or fill}"/>'
def line(a,b,color=MUTE,dash=False):
    return f'<path d="M {a[0]} {a[1]} L {b[0]} {b[1]}" stroke="{color}" stroke-width="3" fill="none"'+(' stroke-dasharray="7 5"' if dash else '')+'/>'
def svg(width,height,body):
    return '\n'.join([f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}">', rect(0,0,width,height,BGC,rx=0),*body,'</svg>'])+'\n'
def write_svg(name,body):
    ElementTree.fromstring(body)
    (OUT/name).write_text(body,encoding="utf-8")
data=[json.loads((OUT/f"act-{i}.json").read_text(encoding="utf-8")) for i in range(5)]
rows={r["zoneId"]:r for d in data for r in d["regions"]}
edges={tuple(sorted([r["zoneId"],g["toZone"]])) for r in rows.values() for g in r["gates"]}
# The two pilot links are already fixed by WORLD_API and #117; the rest
# of the Act I links appear as reverse edges in nonpilot fixture rows.
edges.update([tuple(sorted(["town","f0"])),tuple(sorted(["f0","c0"]))])
for act,name in enumerate(ACTS):
    n=str(act)
    positions={"town":(480,104),f"f{n}":(480,245),f"c{n}":(205,245),
               f"m{n}":(205,390),f"h{n}":(755,245),f"s{n}":(755,390),
               f"r{n}":(370,390),f"l{n}":(590,390)}
    if act>0: positions[f"f{act-1}"]=(205,104)
    if act<4: positions[f"f{act+1}"]=(755,104)
    body=[text(32,36,f"EDRAN · Acto técnico {act+1} — {name}",24,GOLD,weight="bold"),
          text(32,59,"Grafo de expansión propuesto · enlaces canónicos v1 · sin posiciones físicas",13,MUTE)]
    for a,b in sorted(edges):
        # Only display edges touching a zone of this act (avoid external links).
        locals_={f"{p}{n}" for p in LABEL}
        if a in positions and b in positions and (a in locals_ or b in locals_):
            body.append(line(positions[a],positions[b],TEAL,a=="town" or b=="town"))
    for id,(x,y) in positions.items():
        is_local=id in {f"{p}{n}" for p in LABEL}
        in_plan=id in rows and is_local
        pilot=id in ("f0","c0") and is_local
        color=GOLD if in_plan else TEAL if pilot else MUTE
        body.extend([rect(x-76,y-35,152,70,PANEL,color),
                     text(x,y-13,"Refugio" if id=="town" else LABEL[id[0]],14,color,"middle","bold"),
                     text(x,y+7,id+" · "+("P"+str(rows[id]["priority"]).zfill(2) if in_plan else "piloto congelado" if pilot else "referencia"),13,FG,"middle")])
        if in_plan:
            c=rows[id]["criteria"]
            body.append(text(x,y+25,f"{c['areaRatioPermilleMin']/1000:.1f}–{c['areaRatioPermilleMax']/1000:.1f}× suelo",12,MUTE,"middle"))
    body.extend([text(32,465,"P01…P33: prioridad de diseño, no desbloqueo de viaje. Refugio sigue selector autorizado.",14,FG),
                 text(32,492,"Líneas: puertas de WorldCatalog y retorno recíproco; no representan nuevas entradas.",13,MUTE),
                 text(32,516,"Las rutas alternativas se diseñan dentro de cada zona, no como conexiones nuevas entre ellas.",13,MUTE)])
    write_svg(f"act-{act}.svg",svg(960,548,body))

# Different route archetypes are conceptual only. Topological loops, entry
# and rejoin, no generated tiles or coordinates. Lairs keep boss after loop.
shapes=[
 ("field","Campos","Posta / borde de claros", "Mirador", "Patios de oficio", "Cruce hacia puertas"),
 ("cave","Cueva","Galería / estratos", "Bóveda", "Nicho", "Cámara de reunión"),
 ("house","Casa","Vestíbulo / servicio", "Patio", "Ala lateral", "Zaguán"),
 ("ruins","Ruinas","Pilares / claustro", "Arcadas", "Atrio", "Plaza común"),
 ("mine","Mina","Extracción / inspección", "Terrazas", "Veta", "Cruce de ramales"),
 ("basement","Sótano","Inventario / servicio", "Almacén", "Nave", "Corredor de retorno"),
 ("lair","Guarida","Atrio / reconocimiento", "Estela", "Espolones", "Acceso al único jefe")
]
# Distinct path styles reflect environment, not fixed positions or dimensions.
paths = {
 "field": ([(90,100),(145,68),(300,68),(378,100)],[(90,100),(160,132),(315,132),(378,100)]),
 "cave": ([(90,100),(145,78),(196,91),(245,63),(320,79),(378,100)],[(90,100),(143,127),(220,115),(286,135),(378,100)]),
 "house": ([(90,100),(90,70),(378,70),(378,100)],[(90,100),(90,130),(215,130),(215,113),(378,113),(378,100)]),
 "ruins": ([(90,100),(130,67),(338,67),(378,100)],[(90,100),(128,132),(338,132),(378,100)]),
 "mine": ([(90,100),(147,70),(235,70),(261,90),(324,90),(378,100)],[(90,100),(145,128),(290,128),(340,115),(378,100)]),
 "basement": ([(90,100),(126,80),(188,80),(188,65),(320,65),(378,100)],[(90,100),(126,125),(316,125),(378,100)]),
 "lair": ([(90,100),(139,66),(247,66),(322,100)],[(90,100),(139,132),(247,132),(322,100)])
}
def poly(points,x,y,color):
    d=" ".join(("M" if i==0 else "L")+f" {x+px} {y+py}" for i,(px,py) in enumerate(points))
    return f'<path d="{d}" stroke="{color}" stroke-width="4" fill="none" stroke-linejoin="round"/>'
body=[text(30,36,"EDRAN · Siete patrones de exploración",24,GOLD,weight="bold"),
      text(30,60,"Esquemas de diseño: dos itinerarios distintos entre bifurcación y reunión. No son tiles ni nuevas puertas.",13,MUTE)]
for i,(kind,label,subtitle,top,bottom,end) in enumerate(shapes):
    x=20+(i%2)*490; y=80+(i//2)*170
    body.extend([rect(x,y,480,158),text(x+14,y+22,label,17,GOLD,weight="bold"),text(x+14,y+43,subtitle,12,MUTE)])
    primary,alternate=paths[kind]
    a=(x+primary[0][0],y+primary[0][1]); d=(x+primary[-1][0],y+primary[-1][1])
    body.extend([line((x+20,y+100),a),poly(primary,x,y,GOLD),poly(alternate,x,y,TEAL),line(d,(x+458,y+100)),
                 text(x+18,y+92,"Ida/retorno",10,MUTE),text(x+230,y+57,top,12,GOLD,"middle"),
                 text(x+230,y+150,bottom,12,TEAL,"middle"),text(x+385,y+52,end,11,FG,"middle")])
    for px,py in [a,d]:
        body.append(f'<circle cx="{px}" cy="{py}" r="5" fill="{FG}"/>')
    if kind=="lair":
        body.append(rect(x+429,y+87,24,26,PANEL,GOLD,4))
    if kind in {"field","ruins","house"}:
        body.append(rect(x+206,y+90,48,21,"#34454a",MUTE,3))
    if kind in {"cave","mine","basement"}:
        body.append(rect(x+174,y+96,50,10,"#34454a",MUTE,3))
body.extend([text(512,630,"Guarida: ambos caminos se reúnen ANTES del jefe.",14,GOLD),
             text(512,653,"No habilitar atajo, premio ni salida adicional.",13,MUTE),
             text(512,682,"Criterio futuro: BFS total, rutas cardinales disjuntas,",13,MUTE),
             text(512,702,"puertas y registros originales, no obstáculos en ejes.",13,MUTE)])
write_svg("route-patterns.svg",svg(1000,775,body))
index=["# Atlas de expansión — planificación, no mapas ejecutables","", "Cada fila se genera desde los catálogos v1 y una intención de diseño original. Los 5 diagramas muestran conexiones existentes; los patrones muestran bifurcaciones internas propuestas.","", "[Siete patrones de ruta](route-patterns.svg)","", "| Prioridad | Región | Llegada / retorno | Ratio de suelo | Hito de orientación |","|---:|---|---|---:|---|"]
for r in sorted(rows.values(),key=lambda r:r["priority"]):
    c=r["criteria"]
    index.append(f"| {r['priority']:02d} | {r['zoneId']} · {r['name']} | {r['arrivalFrom']} | {c['areaRatioPermilleMin']/1000:.1f}–{c['areaRatioPermilleMax']/1000:.1f}× | {r['landmarks'][0]['name']} |")
index+=["","## Fichas por acto",""]
for i,name in enumerate(ACTS):
    index.append(f"- {name}: [plano](act-{i}.svg) · [fixture de diseño](act-{i}.json).")
index+=["","Los JSON tienen IDs internos de sitios (incluido secreto), sin ubicación física. No entregarlos a UI antes de descubrimiento. Todo es propuesta planificada; no cambia EXPANDED_MAP_API.",""]
(OUT/"INDEX.md").write_text("\n".join(index),encoding="utf-8")
print(f"PLAN_DIAGRAMS: {len(rows)} regiones, 6 SVG XML válidos, tabla 33 filas")

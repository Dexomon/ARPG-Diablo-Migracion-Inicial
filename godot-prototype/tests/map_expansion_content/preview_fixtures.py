"""Create developer diagrams from the three exact JSON fixtures, stdlib only."""
from pathlib import Path
import json
from html import escape
from itertools import groupby

ROOT = Path(__file__).resolve().parents[2]
FIXTURES = ROOT / "docs" / "world" / "fixtures"
COLORS = {
    "wall": "#20282c", "core": "#53685e", "annex": "#496a63",
    "primary": "#e9ce87", "alternate": "#8bd1d2", "link": "#bcb9aa",
    "access": "#bcb9aa", "gate": "#80c8f0", "spawn": "#cc8072",
    "site": "#f3eee1", "landmark": "#dcae61", "feature": "#b0d29a",
    "hub": "#a8d8e4", "entrance": "#f3be65",
}
TITLES = {"town": "Refugio", "f0": "Campos del Bosque Maldito", "c0": "Cueva del Bosque Maldito"}

def diagram(fixture: dict) -> str:
    m, stats = fixture["layout"], fixture["metrics"]
    w, h, zone, bw = m["width"], m["height"], m["zoneId"], m["source"]["width"]
    scale = 11 if zone == "town" else 8
    pad, top = 28, 70
    panel_w = max(w * scale + 2 * pad, 720)
    panel_h = h * scale + top + 178
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{panel_w}" height="{panel_h}" viewBox="0 0 {panel_w} {panel_h}">',
        '<rect width="100%" height="100%" fill="#162125"/>',
        f'<text x="{pad}" y="30" font-family="sans-serif" font-size="19" font-weight="bold" fill="#eee4c9">EDRAN · {escape(TITLES[zone])}</text>',
        f'<text x="{pad}" y="52" font-family="sans-serif" font-size="12" fill="#b9c9c5">Semilla {m["seed"]} · {w} × {h} celdas · {m["tileSize"]} m/celda · suelo {stats["walkableAreaM2"]:,} m² · esquema QA, no captura</text>',
        f'<g transform="translate({pad},{top}) scale({scale})">',
        f'<rect width="{w}" height="{h}" fill="{COLORS["wall"]}"/>',
    ]
    for y, row in enumerate(m["tiles"]):
        x = 0
        for (val, side), group in groupby((val, bw > 0 and x0 >= bw) for x0, val in enumerate(row)):
            run = sum(1 for _ in group)
            if val == 0:
                out.append(f'<rect x="{x}" y="{y}" width="{run}" height="1" fill="{COLORS["annex" if side else "core"]}"/>')
            x += run
    if bw:
        out.append(f'<path d="M{bw},0 V{h}" stroke="#c7d3cb" stroke-width=".15" stroke-dasharray=".5 .5"/>')
    for district in m["districts"]:
        if bw and district["x"] < bw-1:
            continue
        x, y = district["x"], district["y"]
        dx, dy = district["width"], district["height"]
        out.append(f'<rect x="{x+.12}" y="{y+.12}" width="{dx-.24}" height="{dy-.24}" fill="none" stroke="#cad4bf" opacity=".32" stroke-width=".1"><title>{escape(district["name"])}</title></rect>')
        # Números en una esquina; el nombre en la matriz de distrito debajo.
        number = m["districts"].index(district) + 1 - (9 if bw else 0)
        out.append(f'<text x="{x+.45}" y="{y+1.35}" font-family="sans-serif" font-size="1.15" fill="#ede3c5" font-weight="bold">{number}</text>')
    for route in sorted(m["routes"], key=lambda r: r["kind"] in ["primary", "alternate"]):
        pts = " ".join(f'{p["x"]+.5},{p["y"]+.5}' for p in route["points"])
        out.append(f'<polyline points="{pts}" fill="none" stroke="{COLORS[route["kind"]]}" stroke-width=".28" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="{".7 .28" if route["kind"]=="alternate" else "none"}"><title>{escape(route["id"])}</title></polyline>')
    def circle(row, color, label, radius):
        return f'<circle cx="{row["x"]+.5}" cy="{row["y"]+.5}" r="{radius}" fill="{color}" stroke="#162125" stroke-width=".1"><title>{escape(label)}</title></circle>'
    for row in m["spawns"]:
        out.append(circle(row, COLORS["spawn"], row["id"], .31))
    for row in m["sites"]:
        if row["siteId"].endswith("/secret"):
            continue  # Never disclose a secret position in this explanatory map.
        out.append(circle(row, COLORS["site"], row["siteId"], .28))
    for row in m["landmarks"]:
        out.append(circle(row, COLORS["landmark"], row["landmarkId"], .4))
    for row in m["features"]:
        out.append(circle(row, COLORS["feature"], row["name"], .33))
    for row in m["hubPlaces"]:
        out.append(circle(row, COLORS["hub"], row["id"], .4))
    for row in m["gates"]:
        out.append(f'<rect x="{row["x"]+.15}" y="{row["y"]+.15}" width=".7" height=".7" rx=".08" fill="{COLORS["gate"]}" stroke="#162125" stroke-width=".1"><title>{escape(row["gateId"])}</title></rect>')
    out.append(circle(m["entrance"], COLORS["entrance"], "Llegada", .43))
    out.append('</g>')
    y = h*scale + top + 24
    labels = [("primary","Principal"), ("alternate","Alternativa"), ("link","Conexión"), ("gate","Puerta"), ("spawn","Base hostil"), ("site","Sitio"), ("landmark","Hito"), ("feature","Motivo"),("hub","Servicio"),("entrance","Llegada")]
    for i, (key, label) in enumerate(labels):
        x = pad + (i % 5) * 132
        cy = y + 20 * (i // 5)
        out.extend([f'<rect x="{x}" y="{cy-9}" width="10" height="10" rx="2" fill="{COLORS[key]}"/>',
                    f'<text x="{x+15}" y="{cy}" font-family="sans-serif" font-size="11" fill="#d4ded8">{label}</text>'])
    shown = m["districts"][9:] if bw else m["districts"]
    for i, d in enumerate(shown):
        x = pad + (i % 2) * 326
        cy = y + 56 + (i // 2) * 20
        out.append(f'<text x="{x}" y="{cy}" font-family="sans-serif" font-size="12" fill="#e7e4d5">{i+1}. {escape(d["name"])}</text>')
    out.append(f'<text x="{pad}" y="{panel_h-10}" font-family="sans-serif" font-size="10" fill="#9cb2ad">Plano lógico; no muestra el secreto ni simula arte, actores adicionales, colisión física o gameplay.</text>')
    out.append('</svg>')
    return "\n".join(out) + "\n"

if __name__ == "__main__":
    for zone in ("town", "f0", "c0"):
        data = json.loads((FIXTURES / f"expanded-{zone}-42.json").read_text(encoding="utf-8"))
        (FIXTURES / f"expanded-{zone}-42.svg").write_text(diagram(data), encoding="utf-8")
        print(f"Diagram: {zone}")

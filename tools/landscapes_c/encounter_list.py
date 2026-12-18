"""Render the same conversation records read by the two region views."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'docs/landscapes_c/encuentros.md'


def literal(path, key):
    src = (ROOT / 'scripts' / path).read_text(encoding='utf-8')
    return json.JSONDecoder().raw_decode(src.split('const ' + key + ' := ', 1)[1])[0]


def render():
    names = literal('world_core/world_catalog.gd', 'DISPLAY_NAMES')
    stories = literal('roadside_c/events.gd', 'STORIES')
    verbs = literal('roadside_c/encounters.gd', 'VERBS')
    lines = ['# Edran · 105 encuentros del camino', '',
             'Hay tres historias posibles en cada una de las 35 regiones. Aparecen hasta dos viajeros por región en una expedición. '
             'El itinerario y la disponibilidad de campamentos determinan qué pedidos se pueden ofrecer.', '',
             'Usá **E** para conversar. Tras aceptar, seguí la guía hasta el objetivo. '
             'Usá **E** junto al objeto o derrotá al grupo marcado. Volvé con quien te dio el pedido para terminarlo.', '',
             'La lista incluye los desenlaces. Se genera desde los diálogos del juego con `python3 -B tools/landscapes_c/encounter_list.py`.', '']
    count = 0
    for act in range(5):
        lines.extend([f'## Acto {act+1}', ''])
        for zone, rows in stories.items():
            if int(zone[-1]) != act:
                continue
            lines.extend([f'### {names[zone][0]} · `{zone}`', ''])
            for title, role, kind, request, target, outcome in rows:
                count += 1
                lines.extend([f'**{count}. {title}** · {role}', '', f'> {request}', '',
                              f'{verbs[kind]} · {target}', '', f'*Al volver* — {outcome}', ''])
    return '\n'.join(lines)


if __name__ == '__main__':
    OUT.write_text(render(), encoding='utf-8')

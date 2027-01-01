"""Check static menu dependencies, art and opaque colour pairs without starting Godot."""
from pathlib import Path
import re
import struct
import zlib

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'assets/edran_obsidian_c'
SCRIPTS = ROOT / 'scripts'
SKIN = SCRIPTS / 'ui/obsidian/skin.gd'
PAGES = '''
activity_board_view/board_panel
campaign_view/journal collection_view/collection expeditions_c/expedition_menu
items/inventory_panel loot_progression_v2/gem_panel loot_progression_v2/inspector
merchant_view_v2/merchant_view progression/paragon_panel progression_view/progression_view
stash_view/authority_panel ui/arsenal_panel ui/artisan_panel ui/character_sheet
ui/jeweler_service_page ui/merchant_panel ui/passive_panel ui/pause_menu ui/skill_panel
ui/socket_panel ui/stash_panel ui/transit_panel ui/world_v2_contract_panel
ui/world_v2_explorer_map waypoint_view/waypoint_view workshop/cube_panel
workshop/workshop_panel world/dungeon_panel world/local_region_panel world/region_panel
'''.split()
FRONT = '''
front_menu/cover front_menu/options ui/start_menu ui/title_router
character_lobby/character_lobby character_lobby/creation_panel
'''.split()
PROTECTED = 'character/class_panel ui/secondary_menu_style ui/hud_theme'.split()


def has_skin(path, seen):
    if path == SKIN:
        return True
    if path in seen:
        return False
    seen.add(path)
    # Only script imports. The title router may eventually launch the game.
    for link in re.findall(r'(?:preload\(|^extends )"([^"]+\.gd)"', path.read_text(encoding='utf8'), re.M):
        src = ROOT / link[6:] if link.startswith('res://') else (path.parent / link).resolve()
        if src.is_file() and has_skin(src, seen):
            return True
    return False


def png(filename):
    raw = (ART / filename).read_bytes()
    assert raw[:8] == b'\x89PNG\r\n\x1a\n'
    offset = 8
    while offset < len(raw):
        length, tag = struct.unpack_from('>I4s', raw, offset)
        end = offset + length + 8
        assert zlib.crc32(raw[offset+4:end]) == struct.unpack_from('>I', raw, end)[0], (filename, tag)
        offset = end + 4
    assert tag == b'IEND' and raw[12:16] == b'IHDR'
    return struct.unpack_from('>IIBB', raw, 16)


def luminance(rgb):
    def linear(x):
        return x / 12.92 if x <= .04045 else ((x+.055)/1.055)**2.4
    return sum(k*linear(n/255) for k, n in zip((.2126,.7152,.0722), bytes.fromhex(rgb)))


def contrast(a, b):
    light, dark = sorted((luminance(a),luminance(b)), reverse=True)
    return (light+.05)/(dark+.05)


for page in PAGES + FRONT + PROTECTED:
    assert has_skin(SCRIPTS / (page+'.gd'), set()) == (page in PAGES or page in FRONT), page
cover = (SCRIPTS / 'front_menu/cover.gd').read_text(encoding='utf8')
assert '"continue"' in cover and '"characters"' in cover and 'campaign_net' not in cover
expedition = (SCRIPTS / 'expeditions_c/expedition_menu.gd').read_text(encoding='utf8')
assert '_set_in_game(cancel != "title")' in expedition and 'Jade.restore(_card,' in expedition
assert 'Interior.' not in expedition.split('func choose(')[1].split('func _objectives(')[0]
explorer = (SCRIPTS / 'ui/world_v2_explorer_map.gd').read_text(encoding='utf8')
assert explorer.count('if _seen.has(c) and bounds.has_point(Vector2(c))') == 3
print(f'{len(PAGES)+len(FRONT)} rutas de presentación con tema, {len(PROTECTED)} módulos independientes.')

w, h, bits, kind = png('gear.png')
assert (bits, kind) == (8, 6) and w % 3 == h % 2 == 0 and w//3 == h//2
assert png('citadel.png')[:2] == (1672, 941)
for family in ('Sans','Serif'):
    assert (ART / f'Liberation{family}-Bold.ttf').read_bytes()[:4] == b'\0\1\0\0'
print(f'CRC de dos PNG correcto, seis celdas RGBA de {w//3} px, dos cabeceras TrueType.')

skin = SKIN.read_text(encoding='utf8')
palette = dict(re.findall(r'^const (\w+) := Color\("#([a-f0-9]{6})"\)', skin, re.M))
pairs = [(palette[ink],palette['SELECTED']) for ink in ('WHITE','SOFT','GOLD')]
faces = skin.split('t.set_type_variation("ObsidianAction"')[1].split('t.set_type_variation("ObsidianTab"')[0]
pairs += [(palette['INK'],face) for face in re.findall(r'Color\("#([a-f0-9]{6})"\)', faces)]
ratios = [contrast(a,b) for a,b in pairs]
assert len(ratios) == 10 and min(ratios) >= 4.5, ratios
print(f'{len(ratios)} pares opacos de selección y acción. Contraste mínimo {min(ratios):.2f} a 1.')

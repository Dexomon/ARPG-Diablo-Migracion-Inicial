"""Static integration contracts. Runtime UI and ConfigFile cases are in graphics_options.gd."""
from pathlib import Path
from json import JSONDecoder

base = Path(__file__).resolve().parents[2]/"scripts"
def src(name):
    return (base/name).read_text(encoding='utf8')

def data(text, name):
    return JSONDecoder().raw_decode(text.split("const "+name+" := ")[1])[0]

graphics = src("landscapes_c/graphics.gd")
settings = src("ui/menu_settings.gd")
editor = src("ui/graphics_panel.gd")
choices = data(graphics,"VALUES")
choices.update(fps=data(settings,"CAPS"), vsync=[False,True], density=data(settings,"DENSITIES"))
defaults = data(graphics,"DEFAULTS") | data(settings,"DISPLAY_DEFAULTS")
profiles = data(graphics,"PRESETS")
fields = [k for group in data(editor,"FIELDS").values() for k in group]
assert len(set(fields)) == len(fields) == 13 and set(fields) == choices.keys() == defaults.keys()
assert len(profiles)==5
assert defaults | profiles["Original"] == defaults
for name, patch in profiles.items():
    assert patch.keys()==profiles["Original"].keys()
    assert not {'fps','vsync','flashes','contrast','saturation','brightness'} & patch.keys()
    for k,v in (defaults | patch).items():
        assert any(type(v)==type(option) and v==option for option in choices[k]), (name,k)
assert 'if not valid_visual(values): return false' in settings
assert 'cfg.set_value("graphics",key,visual[key])' in settings
assert 'typeof(value)==typeof(DEFAULTS[key])' in graphics
for path in ("ui/obsidian/adventure_options.gd", "ui/title_router.gd", "ui/start_menu.gd"):
    text = src(path)
    assert "Settings.write_visual(" in text and "Settings.apply_visual(" in text
assert 'graphics.build(draft.graphics' in src("front_menu/options.gd")
assert "Settings.read_visual(" in src("ui/title_router.gd")
assert "tree.call_group(GROUP" in graphics
arena = src("arena.gd")
assert "Graphics.environment(env,_visual)" in arena and "Graphics.environment(_base_environment,_visual)" in arena
assert "shadow_enabled = _visual.shadows" in arena
for path in ("world_detail/prop_surface","world_detail/architecture","world_detail/terrain","landscapes_c/terrain"):
    shader = src(path+".gdshader")
    assert "uniform bool flat_detail;" in shader and 'flat_detail' in shader.split('void fragment()')[1]
for path in ("world_detail/detail","world_detail/architecture","world_texture_presentation/world_materials","landscapes_c/pbr"):
    assert "Graphics.watch(mat)" in src(path+".gd")
assert 'flash_gain * energy' in src("expeditions_c/skills/radiant_stroke.gdshader")
print("OK graphics schema, 5 presets, 13 controls, visual hooks and 3 save paths")

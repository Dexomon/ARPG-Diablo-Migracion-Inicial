"""Inventory static resource edges and execute Godot scripts in a disposable project."""
import argparse
import concurrent.futures
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

RESOURCE = re.compile(r"""["'](res://[^"']+|(?:\.\.?/)?[\w./-]+\.(?:gd|tscn|tres|glb|json))["']""")
ERROR = re.compile(r'(?:SCRIPT ERROR|^ERROR:|Parse Error|Assertion failed)', re.M)


def inventory(root):
    edges, missing = {}, []
    for path in sorted(root.rglob('*')):
        if '.godot' in path.parts or (path.suffix not in ('.gd', '.tscn', '.tres') and path.name != 'project.godot'):
            continue
        key = path.relative_to(root).as_posix()
        edges[key] = set()
        source = path.read_text()
        # resonance_bridge.enable constructs four paths from its local module table.
        if key == 'scripts/integration/resonance_bridge.gd' and '"res://loot/" + str(name) + ".gd"' in source:
            table = source.partition('var modules := {')[2].partition('}')[0]
            for name in re.findall(r'"(\w+)":\[',table):
                candidate = f'loot/{name}.gd'
                if (root/candidate).is_file():
                    edges[key].add(candidate)
        for number, line in enumerate(source.splitlines(), 1):
            for match in RESOURCE.finditer(line):
                target = match[1]
                file = root / target[6:] if target.startswith('res://') else path.parent / target
                file = file.resolve()
                if not file.is_relative_to(root):
                    continue
                if file.is_dir():
                    continue
                if file.is_file():
                    edges[key].add(file.relative_to(root).as_posix())
                else:
                    missing.append([key, number, target])
    def walk(seeds):
        seen, queue = set(), list(seeds)
        while queue:
            key = queue.pop()
            if key not in seen:
                seen.add(key)
                queue.extend(edges.get(key, ()))
        return seen
    game = walk(['project.godot'])
    scenes = walk(k for k in edges if k.startswith('scenes/'))
    tests = walk(k for k in edges if k.startswith('tests/'))
    scripts = {k for k in edges if k.endswith('.gd') and not k.startswith('tests/')}
    manifest = {}
    if (root/'INSTALL_MANIFEST.json').is_file():
        files = json.loads((root/'INSTALL_MANIFEST.json').read_text())['files']
        mismatch = []
        for key, digest in files.items():
            path = (root/key).resolve()
            if not path.is_relative_to(root) or not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != digest:
                mismatch.append(key)
        manifest = {'entries':len(files),'mismatch':mismatch}
    return dict(manifest=manifest,from_project=sorted(game & scripts), other_scene=sorted((scenes-game) & scripts),
                test_only=sorted((tests-scenes-game) & scripts), no_literal_caller=sorted(scripts-scenes-game-tests),
                missing_literals=missing, edges={k:sorted(v) for k,v in edges.items()})


def invoke(args, project, user, timeout):
    env = dict(os.environ, XDG_DATA_HOME=str(user/'edran-menu-save-test-data'), XDG_CONFIG_HOME=str(user/'config'),
               XDG_CACHE_HOME=str(user/'cache'), GODOT_SILENCE_ROOT_WARNING='1')
    try:
        result = subprocess.run(['godot','--headless','--path',str(project),*args], env=env,
                                capture_output=True, text=True, timeout=timeout)
        log = result.stdout + result.stderr
        return dict(status='pass' if result.returncode == 0 and not ERROR.search(log) else 'fail',
                    code=result.returncode, evidence=([line for line in log.splitlines() if ERROR.search(line)][:4] or log.splitlines()[-3:]))
    except subprocess.TimeoutExpired:
        return dict(status='timeout', seconds=timeout)


def suite(root, selection, source):
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        project = tmp/'project'
        shutil.copytree(root,project,ignore=shutil.ignore_patterns('.git','.godot'))
        if source:
            for directory in ['js','tools']:
                (tmp/directory).symlink_to(source/directory,target_is_directory=True)
        fixtures = {}
        generators = {
            'loot/parity': ('loot/oracle',[]), 'loot/gems_parity': ('loot/gems_oracle',[]),
            'loot/economy_parity': ('loot/economy_oracle',[]), 'loot/resonance_parity': ('loot/resonance_oracle',[]),
            'passives/parity': ('passives/oracle',[]), 'passive_qa/sequences': ('passive_qa/oracle',['sequences']),
            'passive_qa/boundaries': ('passive_qa/boundaries',[]), 'passive_qa/scale': ('passive_qa/oracle',['graphs'])}
        for test,(generator,params) in generators.items():
            if not source or selection or not (project/'tests'/f'{generator}.mjs').exists():
                continue
            output = tmp/(test.replace('/','-')+'.jsonl')
            with output.open('w') as stream:
                subprocess.run(['node',str(project/'tests'/f'{generator}.mjs'),*params],stdout=stream,check=True,timeout=180)
            fixtures['tests/'+test+'.gd'] = str(output)
            if test == 'loot/resonance_parity':
                shutil.copy(output,project/'tests/loot/resonance_oracle.jsonl')
        imported = invoke(['--import'],project,tmp/'import',120)
        scripts = sorted(p.relative_to(project).as_posix() for p in (project/'tests').rglob('*.gd')
                         if p.read_text().startswith('extends SceneTree') and (not selection or p.parent.name in selection))
        def test(entry):
            index, script = entry
            flags = []
            if Path(script).name in ['class_switch_smoke.gd','dungeon_disposable_smoke.gd','start_menu_smoke.gd','secondary_menus_smoke.gd','region_world_tour_smoke.gd','refuge_equipment_smoke.gd']:
                flags.append('--no-save')
            text = (project/script).read_text()
            flags.extend(sorted(set(re.findall(r'"(--require-[a-z-]+)"',text))))
            if script in fixtures:
                flags = [fixtures[script]]
            elif script.endswith('start_menu_save_smoke.gd'):
                flags = ['--isolated-menu-test']
            elif Path(script).name in ['smoke.gd','inventory_smoke.gd','abilities_smoke.gd','quest_smoke.gd','progression_smoke.gd','loot_odds_smoke.gd']:
                flags.extend(['--demo','--no-save'])
            elif Path(script).name in ['workshop_smoke.gd','loot_integration_smoke.gd']:
                flags.append('--training')
            result = invoke(['-s',script,'--',*flags],project,tmp/str(index),120)
            result['flags'] = flags if script not in fixtures else ['<oracle>']
            return script,result
        with concurrent.futures.ThreadPoolExecutor(2) as executor:
            return dict(import_result=imported,tests=dict(executor.map(test,enumerate(scripts))))


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('root',type=Path)
    parser.add_argument('--source',type=Path,help='Exact source checkout for JS oracles')
    parser.add_argument('--run',action='store_true')
    parser.add_argument('--only',nargs='+')
    args = parser.parse_args()
    root = args.root.resolve()
    result = suite(root,args.only,args.source.resolve() if args.source else None) if args.run else inventory(root)
    print(json.dumps(result,indent=2,ensure_ascii=False))
    if args.run:
        raise SystemExit(int(any(r['status']!='pass' for r in [result['import_result'],*result['tests'].values()])))

"""Compare the dependency closure of each entry against an immutable A tree."""
import hashlib
import json
import runpy
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SCAN = runpy.run_path(str(ROOT / 'tests/world_v2/minimal_import_bundle/manifest.py'))
BASE = '09a6ec6f9b755464ba14a3e9149f19b6b78e37ee'
BOARD = ['scripts/activities/contract_board.gd', 'scripts/world_v2/adventure_contract_pool/pool.gd']
RIFT = ['scripts/world_v2/rift_guardian_pool/guardians.gd']
COMMON = ['scripts/world_v2/endgame_route_modifiers/modifiers.gd']
GROUPS = {'contract': BOARD + COMMON, 'rift': RIFT + COMMON, 'extreme_rift': RIFT + COMMON}


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT)


def build(base, groups):
    tree = {line.split('\t')[1]: line.split('\t')[0].split()[2]
            for line in git('ls-tree', '-r', base, 'scripts').decode().splitlines()}
    files = {}
    closures = {}
    for group, entries in groups.items():
        paths = set()
        todo = list(entries)
        while todo:
            path = todo.pop()
            if path in paths:
                continue
            paths.add(path)
            if path not in files:
                src = ROOT / path
                blob = src.read_bytes()
                digest = hashlib.sha256(blob).hexdigest()
                deps = set()
                if src.suffix in SCAN['SOURCES']:
                    for ref in SCAN['IMPORTS'].findall(blob.decode()):
                        dest = ROOT / ref[6:] if ref.startswith('res://') else src.parent / ref
                        deps.add(dest.resolve().relative_to(ROOT).as_posix())
                prior = hashlib.sha256(git('cat-file', 'blob', tree[path])).hexdigest() if path in tree else None
                files[path] = {'sha256': digest, 'reference': prior, 'deps': sorted(deps),
                               'status': 'match' if digest == prior else 'review' if prior else 'absent'}
            todo.extend(files[path]['deps'])
        closures[group] = {'entries': entries, 'paths': sorted(paths)}
    return {'base': base, 'groups': closures, 'files': files}


def check(folder, value):
    path = ROOT / 'scripts/world_v2' / folder / 'inventory.json'
    if sys.argv[1:] == ['--write']:
        path.write_text(json.dumps(value, sort_keys=True, indent=2)+'\n')
    elif value != json.loads(path.read_text()):
        sys.exit('Dependency drift in '+folder)
    print(folder, {k:len(v['paths']) for k,v in value['groups'].items()})
    for status in ('match','review','absent'):
        rows = [k for k,v in value['files'].items() if v['status']==status]
        print(status, len(rows), rows if status=='review' else '')


if __name__ == '__main__':
    check('endgame_activity_dependencies', build(BASE, GROUPS))

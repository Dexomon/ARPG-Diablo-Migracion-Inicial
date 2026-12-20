"""Read-only preflight. Optional projection into a new, separate directory."""
import argparse
from pathlib import Path
import re
import sys

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'dungeon_runtime_manifest'))
from oracle import ROOT,MODULE,preflight,export


def project(target):
    files=preflight(target)
    extras={}
    for module in ('dungeon_objective_pool','secret_discovery_evidence','sealed_crypt_acceptance','sealed_crypts'):
        for prefix in ['scripts','tests']:
            if prefix=='tests' and module=='sealed_crypts':continue
            for src in (ROOT/prefix/'world_v2'/module).glob('*.gd'):
                extras[src.relative_to(ROOT).as_posix()]=src.read_text()
    renames={'treasure_secret_routes/treasures':'treasure_secret_routes',
             'dungeon_layout_variants/layout_variants':'dungeon_layout_variants',
             'dungeon_secret_routes/dungeon_secret_routes':'dungeon_secret_routes',
             'regional_treasure_sites/treasure_sites':'regional_treasure_sites'}

    def adapt(text):
        for before,after in renames.items():
            text=text.replace(f'"res://{MODULE}{before}.gd"',f'"res://{MODULE}{after}.gd"')
        return text

    for before,after in renames.items():
        original=(ROOT/MODULE/(before+'.gd')).read_text()
        assembled=(target/MODULE/(after+'.gd')).read_text()
        if before.startswith('dungeon_layout_variants/'):
            continue  # checked including its data dependency by 152B
        assert adapt(original)==assembled,before
    refs=0
    for path,src in extras.items():
        text=adapt(src)
        dest=target/path
        assert not dest.exists() or dest.read_text()==text,path
        for value in re.findall(r'preload\("([^"]+)"\)',text):
            dep=value[6:] if value.startswith('res://') else (Path(path).parent/value).as_posix()
            assert dep in files or dep in extras or (target/dep).is_file(),dep
            refs+=1
        files[path]=text
    print('objectives and crypts:',len(extras),'files,',refs,'direct preloads')
    return files


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--assembled',required=True,type=Path)
    parser.add_argument('--export',type=Path)
    args=parser.parse_args()
    if not __debug__ or args.assembled.resolve()==ROOT:
        parser.error('requires enabled assertions and separate assembly')
    target=args.assembled.resolve()
    files=project(target)
    if args.export:
        export(files,args.export.resolve(),target)

"""Pin the public interfaces and their contracts to the reviewed B commits."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / 'scripts/world_v2/world_v2_contract_consolidation/matrix.json'
CONSUMERS = {
    'regional_population': [99,109,111,125,126,174,176,179,180],
    'activity_board': [100,101,117,120,121,122,124,177],
    'journey': [102,107,108,114,171,173,175],
    'journal': [110,115,116], 'exploration': [112,113,172],
    'rift_pilot': [118,119], 'character_profile': [123],
    'acceptance': [103,104,105,106,127,128,178]
}


def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT, text=True).strip()


def digest(p):
    return hashlib.sha256((ROOT / p).read_bytes()).hexdigest()


def build():
    result = {}
    for number in [*range(99,129),*range(171,181)]:
        tag = f'GODOT-{number:03}B'
        contract = 'contracts/'+tag+'.md'
        doc = 'docs/'+tag+'.md'
        sha = git('log','-1','--format=%H','--',contract,doc)
        paths = git('diff','--name-only','--relative',sha+'~2' if number==179 else sha+'^',sha,
                    '--','scripts/world_v2').splitlines()
        scripts = [p for p in paths if p.endswith('.gd')]
        if len(scripts)!=1:
            raise ValueError((tag,scripts))
        entry = scripts[0]
        text = re.sub(r',\n\s+',', ',(ROOT/entry).read_text())
        methods = re.findall(r'^static func ([a-zA-Z][^\n]*):\s*$', text, flags=re.M)
        consumer, = [name for name, ids in CONSUMERS.items() if number in ids]
        result[tag] = {'commit':sha,'contract':contract,'module':entry,'consumer':consumer,
                       'provider':'B','authority':'A','methods':methods,
                       'versions':sorted(set(re.findall(r'"(edran-[a-z0-9_-]+)"',text))),
                       'sha256':{p:digest(p) for p in [contract,doc,*paths]}}
        result[tag]['failure'] = ('reject_or_empty_list' if number==117 else
                                  'inspect_status_and_conflicts' if number in [104,105,121,127,178] else
                                  'discard_empty_or_invalid_projection')
        if not methods:
            raise ValueError('Missing API '+tag)
    return {'schema':'edran-world-contracts-1','entries':result}


if __name__ == '__main__':
    data = build()
    if sys.argv[1:] == ['--write']:
        OUT.write_text(json.dumps(data,indent=2,ensure_ascii=False,sort_keys=True)+'\n')
    elif data != json.loads(OUT.read_text()):
        sys.exit('Contract drift. Inspect module, version and contract before updating.')
    print('129B',len(data['entries']),'contracts')

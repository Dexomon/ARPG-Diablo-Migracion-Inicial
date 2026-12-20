"""Independent receipt contract model; no Godot or ledger execution."""
from pathlib import Path
import json
import re

ROOT=Path(__file__).resolve().parents[3]/'scripts/world_v2'
SRC=(ROOT/'secret_discovery_evidence/discovery.gd').read_text()
def constant(name):
    return json.loads(SRC.split(f'const {name} := ')[1].splitlines()[0])

BIND=set(constant('BIND'))
VISIT=BIND|set(constant('VISIT'))
INSPECTION=BIND|set(constant('INSPECTION'))
def data(folder):
    return json.loads((ROOT/folder).read_text().split("const DATA := ")[1])

SECRETS={r['zoneId']:r['siteId'] for r in data('secret_candidates/secret_data.gd')}
MAPS={r['id']:r for r in data('dungeon_layout_variants/layout_data.gd')}
assert len(SECRETS)==35 and len(MAPS)==15


def valid_id(value,maximum=80):
    return type(value) is str and len(value)<=maximum and re.fullmatch(r'[a-zA-Z0-9:_/\-]+',value)


def valid(ctx,v,i):
    if set(ctx)!=BIND or set(v)!=VISIT or set(i)!=INSPECTION:return False
    for key,lo,hi in [('seed',0,4294967295),('level',1,70),('difficultyIndex',0,3)]:
        if type(ctx[key]) is not int or not lo<=ctx[key]<=hi:return False
    for key in ('characterId','locationId','visitId','mapId'):
        if not valid_id(ctx[key]):return False
    for record in [v,i]:
        if record['confirmed'] is not True or not valid_id(record['receiptId'],96):return False
        if any(type(record[k])!=type(ctx[k]) or record[k]!=ctx[k] for k in BIND):return False
    if i['receiptId']==v['receiptId'] or i['visitReceiptId']!=v['receiptId']:return False
    location=ctx['locationId']
    if ctx['scope']=='region':
        return (location in SECRETS and SECRETS[location]==i['targetId']
                and (ctx['level']-1)//14==int(location[-1]))
    return (ctx['scope']=='dungeon' and location in MAPS and MAPS[location]['minLevel']<=ctx['level']
            and i['targetId']=='clue/'+location)


def pair(scope,location,n):
    ctx=dict(characterId=f'hero/{n}',visitId=f'visit/{n}',mapId=f'map/{n}',scope=scope,
             locationId=location,seed=(n*2654435761)&0xffffffff,level=70,difficultyIndex=n%4)
    if scope=='region':ctx['level']=14*int(location[-1])+1+n%14
    v=dict(ctx,receiptId=f'visit-proof/{n}',confirmed=True)
    i=dict(ctx,receiptId=f'inspect/{n}',visitReceiptId=v['receiptId'],confirmed=True,
           targetId=SECRETS[location] if scope=='region' else 'clue/'+location)
    return ctx,v,i


if __name__=='__main__':
    passed=failed=0
    for kind,table in [('region',SECRETS),('dungeon',MAPS)]:
        for location in table:
            for n in range(8):
                ctx,v,i=pair(kind,location,n)
                assert valid(ctx,v,i)
                passed+=1
                for field,value in [('visitId','old'),('mapId','other'),('characterId','other'),
                                    ('locationId','unknown'),('confirmed',1),('seed',float(ctx['seed'])),
                                    ('difficultyIndex',-1),('level',71),('scope','x'),('targetId','elsewhere'),
                                    ('visitReceiptId','unknown'),('receiptId',v['receiptId']),('x',2),('reward',1)]:
                    assert not valid(ctx,v,{**i,field:value}),field
                    failed+=1
                for key in VISIT:
                    assert not valid(ctx,{k:x for k,x in v.items() if k!=key},i)
                    failed+=1
    output=SRC.split('static func _result')[1].split('static func regional')[0]
    assert set(re.findall(r'"(\w+)":',output))=={'version','scope','locationId','targetId',
                                                  'clue','requiresAuthority','travelAllowed','runtimeEnabled'}
    print('receipt model',passed,'accepted',failed,'rejected')

"""Cross-reference actual catalogs and check the independent eligibility model."""
from pathlib import Path
from itertools import product
import json
import sys

tests=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(tests/'secret_discovery_evidence'))
from receipts import data,ROOT,MAPS,SECRETS,pair,valid
rows=data('sealed_crypts/crypt_data.gd')
previous={r['id']:r for r in data('dungeon_variants/variant_data.gd')}
world=data('world_data.gd')
bosses=data('../encounter_ecology_v2/ecology_data.gd')['bosses']
src=(ROOT/'sealed_crypt_acceptance/threshold.gd').read_text()
lines=json.loads(src.split('const INSCRIPTIONS := ')[1].split('\n\n')[0])
assert len(rows)==len(lines)==5 and len({v for r in lines.values() for v in r})==10


def path(row,allowed):
    start,goal=row['guardianZone'],row['zoneId']
    if start not in allowed:return []
    queue=[[start]]
    seen={start}
    for trail in queue:
        node=trail[-1]
        if node==goal:return trail
        for a,b in world['edges']:
            if node not in (a,b):continue
            nxt=a if b==node else b
            if nxt in allowed-seen:
                seen.add(nxt)
                queue.append(trail+[nxt])
    return []


def assess(row,ctx,v,i,g,access,known,entry,reserved):
    if not valid(ctx,v,i) or i['targetId']!=row['siteId']:return 'unknown'
    if not (entry and known and g['defeated'] and g['characterId']==ctx['characterId']
            and g['zoneId']==row['guardianZone'] and g['creatureId']==row['guardianId']
            and g['receiptId'] not in (v['receiptId'],i['receiptId'])
            and {row['guardianZone'],row['zoneId']}<=access):return 'sealed'
    if reserved or not path(row,access):return 'blocked'
    return 'review'


counts={state:0 for state in ('unknown','sealed','blocked','review')}
for act,row in enumerate(rows):
    zone=row['zoneId']
    assert row['act']==act and row['id'] in lines and SECRETS[zone]==row['siteId']
    assert any(b['zoneId']==row['guardianZone'] and b['creatureId']==row['guardianId'] for b in bosses)
    for table in [previous,MAPS]:
        variant=table[row['variantId']]
        assert variant['returnZone']==zone and variant['activityId']=='crypt'
        assert row['minLevel']==variant['minLevel'] and variant['act']==act
    zones={key for key,z in world['regions'].items() if z['actIndex']==act}
    route=path(row,zones)
    assert len(route)>1
    assert all([b,a] in world['edges'] or [a,b] in world['edges'] for a,b in zip(route,route[1:]))
    for flags in product([False,True],repeat=9):
        visit,inspect,hero,boss,source,site,eligible,free,unique=flags
        ctx,v,i=pair('region',zone,act)
        v['confirmed']=visit
        i['confirmed']=inspect
        g=dict(characterId=ctx['characterId'] if hero else 'foreign',zoneId=row['guardianZone'],
               creatureId=row['guardianId'],defeated=boss,receiptId='guardian' if unique else i['receiptId'])
        access=zones if source else zones-{row['guardianZone']}
        result=assess(row,ctx,v,i,g,access,site,eligible,not free)
        assert (result=='review')==all(flags)
        counts[result]+=1
    print(row['id'],route,previous[row['variantId']]['theme'])
print('model',counts)

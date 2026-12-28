"""Cruce estático del reparto. Sólo lee objetos Git de una revisión fija."""
import argparse
import csv
import io
import json
import subprocess
from pathlib import Path
import generar

REV = 'e9dca640674d7f1660525c71c3d7cf6d1b1a02f3'
PREFIX = 'scripts/integration_c/encargo_'
URL = 'https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/' + REV + '/'


def tables(repo):
    result = {}
    for module, name in [('settlements','PLACES'),('lineages','CAST'),('lineages','LOOKS')]:
        path = PREFIX + module + '.gd'
        src = subprocess.check_output(['git','-C',str(repo),'show',REV+':'+path]).decode()
        raw = src.split('const '+name+' := ', 1)[1].split('\n}', 1)[0]
        result[name] = json.loads(raw.rstrip().rstrip(',')+'}')
        result[name+'_links'] = {key: URL + path + '#L' + str(i)
                                 for i,line in enumerate(src.splitlines(), 1)
                                 for key in result[name] if line.startswith('\t"'+key+'":')}
    return result


def compare(repo):
    generar.read()
    src = tables(repo)
    villages, casts, looks = src['PLACES'], src['CAST'], src['LOOKS']
    races = {v[0].split(' (')[0]:k for k,v in generar.data.items() if k.startswith('RAZ-')}
    assert {o['name'] for o in looks.values()} == set(races)
    assert set(villages) == set(casts) == {f'{p}{a}' for a in range(5) for p in 'fhcrm'}
    out = io.StringIO(newline='')
    writer = csv.writer(out, delimiter=';', lineterminator='\n')
    writer.writerow(['parada','nombre','plaza','personajes_y_linajes','transeuntes_posibles',
                     'influencias','memoria_local','fuente_pueblo','fuente_elenco'])
    used = set()
    refs = set()
    total = 0
    for key, doc in villages.items():
        *fixed, pool = casts[key]
        assert len(fixed) == len(doc['locals']) == 3 and pool
        assert all(dialogue for _,dialogue in doc['locals'])
        total += len(fixed)
        used.update(fixed + pool)
        refs.update(doc['threads'])
        def display(k):
            name = looks[k]['name']
            return name + ' (' + races[name] + ')'
        people = [who[0]+' — '+display(k) for who,k in zip(doc['locals'], fixed)]
        writer.writerow(['village/'+key,doc['name'],doc['square'],' / '.join(people),
                         ', '.join(map(display,dict.fromkeys(pool))),
                         ' / '.join(k+' '+generar.data[k][0] for k in doc['threads']),
                         doc['memory'],src['PLACES_links'][key],src['CAST_links'][key]])
    print(len(villages),'aldeas',total,'interlocutores',len(used),'linajes presentes',
          len(refs),'influencias',sum(t.startswith('AS-') for t in refs),'AS')
    return out.getvalue().encode('utf-8-sig')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('repo', type=Path, help='Clon con el commit de prueba de PC')
    parser.add_argument('--escribir', action='store_true')
    args = parser.parse_args()
    output = Path(__file__).with_name('reparto.csv')
    payload = compare(args.repo)
    if args.escribir:
        output.write_bytes(payload)
    if not output.exists() or payload != output.read_bytes():
        raise SystemExit('Revisar reparto.csv')

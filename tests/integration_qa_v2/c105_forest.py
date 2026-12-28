"""Exercise the independent B geometry oracle on an assembled project. No engine."""
import json
import pathlib
import shutil
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
WORLD = ROOT/'scripts/world_v2'
SPECS = WORLD/'dungeon_layout_variants_layout_data.gd'
ID = 'dungeon-variant/0/crypt'


def load_reference(tmp):
    # B's oracle expects its own pre-assembly data path. Stage only the
    # existing oracle and its input, without editing the project or the oracle.
    tests = tmp/'tests/world_v2'
    data = tmp/'scripts/world_v2/dungeon_layout_variants'
    data.mkdir(parents=True)
    shutil.copyfile(SPECS, data/'layout_data.gd')
    for f in ['dungeon_layout_act2/reference.py','dungeon_runtime_manifest/sweep.py',
              'dungeon_runtime_manifest/oracle.py']:
        dest = tests/f
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(ROOT/'tests/world_v2'/f,dest)
    sys.path.insert(0,str(tests/'dungeon_runtime_manifest'))
    import sweep
    return sweep


def positions(spec,seed,difficulty,ref,shape):
    data = ref.baseline(spec,seed,difficulty)
    rooms,centers,cells,w,h,spawns,_ = data
    old = ref.distances(cells,centers[0])
    for i in range(1,len(rooms)-1):
        cells.update(ref.forest(data,i,seed,shape))
    distances = ref.distances(cells,centers[0])
    assert cells-set(old) and distances.keys()==cells
    assert all(0<x<w-1 and 0<y<h-1 for x,y in cells)
    assert all(distances[point]==n for point,n in old.items())
    assert len(set(spawns+[centers[0],centers[-1]]))==len(spawns)+2
    assert set(spawns)<=cells and ref.distances(cells,centers[-1]).keys()==cells
    # Generator v1 zigzags across three columns. Room-local placement and
    # guardian positions must be identical after the variant's translation.
    source = ref.baseline(dict(spec,slots=[0,1,2,5,4]),seed,difficulty)
    def relative(doc):
        return [(i,u-x,v-y) for u,v in doc[5] for i,(x,y,a,b) in enumerate(doc[0])
                if x<=u<x+a and y<=v<y+b]
    assert len(relative(data))==len(spawns)==3*(2+difficulty)+1
    assert relative(data)==relative(source)
    return len(spawns),len(cells)-len(old)


if __name__=='__main__':
    with tempfile.TemporaryDirectory() as folder:
        ref = load_reference(pathlib.Path(folder))
        spec = next(s for s in ref.specs if s['id']==ID)
        assert spec['act']==0 and spec['minLevel']==1 and spec['activityId']=='crypt'
        shape = json.JSONDecoder().raw_decode((WORLD/'dungeon_layout_act1/forest.gd').read_text().split('const SHAPES := ')[1])[0]['crypt']
        seeds = [*range(29),4294967295]
        results = [positions(spec,seed,d,ref,shape) for seed in seeds for d in range(4)]
        print('105C geometry oracle:',len(results),'maps,',sum(n for n,_ in results),
              'spawn offsets,',sum(n for _,n in results),'extra floor cells')

"""Overlay only the C test dependencies on a disposable, pinned distribution."""
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile

project = Path(__file__).resolve().parents[2]
release = '9c1bd6ffb812380b5de9d945535da3d0c7176af5'
with tempfile.TemporaryDirectory() as scratch:
    tmp = Path(scratch)
    mount = tmp/'project'
    mount.mkdir()
    with subprocess.Popen(['git','archive',release], cwd=project.parent, stdout=subprocess.PIPE) as git:
        with tarfile.open(fileobj=git.stdout, mode='r|') as archive:
            archive.extractall(mount, filter='data')
        if git.wait(): raise SystemExit(1)
    for directory in ['scripts/stash_view','scripts/build_view','scripts/activity_view','tests/activity_view','tests/build_view','tests/migration_qa','tests/stash_view','tests/transaction_integration_qa']:
        shutil.copytree(project/directory,mount/directory,dirs_exist_ok=True)
    cases = ['transaction_integration_qa/transactions','stash_view/test','build_view/test','activity_view/test','activity_view/confirmation','migration_qa/adversarial','migration_qa/clock_probe','stash_core/test','build_core/test','passive_qa/boundaries']
    oracle = tmp/'oracle.jsonl'
    with oracle.open('w') as out:
        subprocess.run(['node',project/'tests/passive_qa/boundaries.mjs'],check=True,stdout=out)
    for i,case in enumerate(cases):
        args = ['godot','--headless','--path',str(mount),'-s','tests/'+case+'.gd']
        if case.endswith('/boundaries'): args += ['--',str(oracle)]
        run = subprocess.run(args,env=dict(os.environ,XDG_DATA_HOME=str(tmp/str(i))),capture_output=True,text=True,timeout=60)
        print(case,run.stdout.strip(),run.stderr.strip())
        if run.returncode or 'ERROR:' in run.stdout+run.stderr: raise SystemExit(1)

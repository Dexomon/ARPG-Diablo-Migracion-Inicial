"""Run SceneTree suites in a disposable, already imported Linux project."""
import argparse
import concurrent.futures
import os
from pathlib import Path
import re
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("project", type=Path)
parser.add_argument("logs", type=Path)
parser.add_argument("--only", nargs="+", help="Relative paths to selected SceneTree scripts")
parser.add_argument("--timeout", type=int, default=80)
parser.add_argument("--jobs", type=int, default=3)
args = parser.parse_args()
project = args.project.resolve()
logs = args.logs.resolve()
logs.mkdir(parents=True, exist_ok=True)
def run(path):
    src = path.read_text()
    rel = path.relative_to(project).as_posix()
    flags = sorted(set(re.findall(r'"(--(?:no-save|require-[\w-]+|isolated-[\w-]+))"', src)))
    prefixes = re.findall(r'begins_with\("(edran-[\w-]+)"\)', src)
    with tempfile.TemporaryDirectory(prefix=prefixes[0] if prefixes else "edran-suite-") as data:
        env = dict(os.environ, XDG_DATA_HOME=data, XDG_CONFIG_HOME=data, XDG_CACHE_HOME=data)
        command = ["godot", "--headless", "--single-threaded-scene", "--max-fps", "240", "--script", rel, "--", *flags]
        try:
            proc = subprocess.run(command, cwd=project, env=env, stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT, timeout=args.timeout)
            output, code = proc.stdout, proc.returncode
        except subprocess.TimeoutExpired as exc:
            output, code = exc.stdout or b'', 124
    (logs / (rel.replace("/", "_")+".log")).write_bytes(output)
    errors = len(re.findall(rb'(?m)^(?:SCRIPT ERROR|ERROR):', output))
    return (rel, str(code), str(errors), " ".join(flags))

scripts = sorted(p for p in (project/"tests").rglob("*.gd") if re.search(r"(?m)^extends SceneTree\b",p.read_text()))
if args.only:
    scripts = [project / path for path in args.only]
failed = False
with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
    for result in pool.map(run, scripts):
        print("\t".join(result), flush=True)
        failed |= result[1:3] != ("0", "0")
raise SystemExit(int(failed))

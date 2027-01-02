"""Four local Godot processes with disposable characters and a forced outage."""
import argparse
import os
from pathlib import Path
import socket
import subprocess
import tempfile
import time


def scenario(engine, project, offset):
    script = Path(__file__).resolve().with_name("four.gd")
    with tempfile.TemporaryDirectory(prefix="edran-159a-") as tmp:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
            probe.bind(("127.0.0.1", 0))
            port = probe.getsockname()[1]
        children = []
        logs = []
        try:
            for index in range(4):
                home = Path(tmp) / str(index)
                home.mkdir()
                env = dict(os.environ, HOME=str(home), APPDATA=str(home),
                           LOCALAPPDATA=str(home), XDG_DATA_HOME=str(home/"data"),
                           XDG_CACHE_HOME=str(home/"cache"), XDG_CONFIG_HOME=str(home/"config"),
                           AC_PLAYER=str(index), AC_PORT=str(port), AC_DIR=tmp, AC_OFFSET=str(offset))
                log = home / "godot.log"
                logs.append(log)
                with log.open("wb") as handle:
                    children.append(subprocess.Popen(
                        [engine, "--headless", "--path", str(project), "--max-fps", "45",
                         "--script", str(script)], stdout=handle, stderr=subprocess.STDOUT, env=env))
            until = time.monotonic() + 110
            while any(p.poll() is None for p in children):
                if any(p.poll() not in (0, None) for p in children) or time.monotonic() > until:
                    break
                time.sleep(0.1)
        finally:
            for p in children:
                if p.poll() is None:
                    p.kill()
                p.wait()
        passed = True
        for index, log in enumerate(logs):
            output = log.read_text(encoding="utf-8", errors="replace")
            print(output.strip())
            if children[index].returncode or "ERROR:" in output or f"PASS P{index} restored" not in output:
                passed = False
        if not passed:
            raise SystemExit("Incomplete group or failed check")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path, help="Imported play/godot directory")
    parser.add_argument("--godot", default="godot")
    args = parser.parse_args()
    if not (args.project/"project.godot").is_file():
        parser.error("Point to the project directory")
    for start in [0, 4]:
        scenario(args.godot, args.project.resolve(), start)

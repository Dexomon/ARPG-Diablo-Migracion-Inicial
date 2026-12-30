"""Dos procesos locales con directorios temporales. No usa perfiles ni requiere Internet."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

WORKER = Path(__file__).resolve().with_name("pareja.gd")


def trial(project, godot, case, port):
    with tempfile.TemporaryDirectory(prefix="edran-pareja-") as tmp:
        work = Path(tmp)
        ticket = work / "codigo"
        processes = []
        try:
            for role in ("host", "guest"):
                data = work / role
                data.mkdir()
                env = dict(os.environ, APPDATA=str(data), XDG_DATA_HOME=str(data),
                           XDG_CONFIG_HOME=str(data), XDG_CACHE_HOME=str(data))
                log = data / "prueba.log"
                with log.open("w", encoding="utf-8") as out:
                    proc = subprocess.Popen(
                        [godot, "--headless", "--max-fps", "60", "--path", str(project),
                         "--script", str(WORKER), "--", role, case, str(ticket), str(port)],
                        env=env, stdout=out, stderr=subprocess.STDOUT)
                processes.append((proc, log))
                if role == "host":
                    for _ in range(300):
                        if ticket.exists() and ticket.stat().st_size == 10:
                            break
                        if proc.poll() is not None:
                            break
                        time.sleep(.05)
                    if not ticket.exists() or ticket.stat().st_size != 10:
                        raise RuntimeError(log.read_text(errors="replace")[-1500:])
            errors = []
            for proc, log in processes:
                code = proc.wait(timeout=42)
                report = log.read_text(encoding="utf-8", errors="replace")
                if code or "ERROR:" in report or "match=true" not in report:
                    errors.append(report[-1600:])
                else:
                    print(next(line for line in report.splitlines() if line.startswith("QA152 ")))
            if errors:
                raise RuntimeError("\n".join(errors))
        finally:
            for proc, _ in processes:
                if proc.poll() is None:
                    proc.kill()
                    proc.wait()


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3):
        sys.exit("Uso: python comprobar.py RUTA_AL_PROYECTO [RUTA_A_GODOT]")
    project_path = Path(sys.argv[1]).resolve()
    if not (project_path / "scripts/coop/room.gd").is_file():
        sys.exit("Falta el proyecto de Edran con cooperativo.")
    for i, name in enumerate(("guest", "host", "socket")):
        trial(project_path, sys.argv[2] if len(sys.argv) == 3 else "godot", name, 43252 + i)

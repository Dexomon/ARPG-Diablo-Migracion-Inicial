"""Consulta local de tareas de Edran. Solo lectura. Python 3.8 o posterior."""
import argparse
import json
import re
import subprocess
from pathlib import Path

def git(repo, *args):
    result = subprocess.run(["git", "-C", str(repo), *args], capture_output=True)
    if result.returncode:
        raise ValueError("No se pudo leer " + " ".join(args[:2]) + ". Revisá el repositorio y las ramas descargadas.")
    return result.stdout.decode("utf-8").strip()

def ready(data, state, branches):
    table = {row["id"]: row for row in data["tareas"]}
    if len(table) != len(data["tareas"]) or not isinstance(state, dict) or set(state) - set(table):
        raise ValueError("IDs duplicados o estado de otra tanda.")
    checked = set()
    def validate(key, chain):
        if key in checked:
            return
        if key in chain or key not in table:
            raise ValueError("Ciclo o dependencia desconocida en " + key)
        for prev in table[key]["depende"]:
            validate(prev, chain + (key,))
        checked.add(key)
    for key in table:
        validate(key, ())
    done = set()
    for key, info in state.items():
        if not isinstance(info, dict) or info.get("estado") not in ("en_curso", "validado", "bloqueado"):
            raise ValueError("Estado no válido en " + key)
        if info["estado"] == "validado":
            if not re.fullmatch("[a-f0-9]{40}", str(info.get("sha", ""))) or not info.get("evidencia"):
                raise ValueError("Faltan SHA o pruebas de " + key)
            done.add(key)
    results = []
    for key, row in table.items():
        prior = [ref for ref in branches if re.search(r"(?i)(?:^|[-/])"+key+r"(?:$|[-/])", ref)]
        deps = [k for k in row["depende"] if k not in done]
        if key in state:
            status = state[key]["estado"].upper()
        elif prior:
            status = "REVISAR " + ", ".join(prior)
        elif deps:
            status = "ESPERA " + ", ".join(deps)
        else:
            status = "DISPONIBLE"
        results.append((key, status, row))
    return results

def equipo(rows, plazas):
    """Elegir trabajo independiente sin reservar ramas ni editar el registro."""
    comienzo = ("E012", "E013", "E017", "E015", "E014", "E016", "E018", "E019")
    orden = {key: i for i, key in enumerate(comienzo)}
    libres = [r for r in rows if r[1] == "DISPONIBLE"]
    libres.sort(key=lambda r: (r[2]["prioridad"], orden.get(r[0], len(orden)), r[0]))
    elegidas = []
    for key, _, row in libres[:plazas]:
        # Admitir solo las rutas privadas del bloque en esta tanda.
        folder = key.lower()
        allowed = {f"scripts/presentation_e/{folder}/", f"tests/presentation_e/{folder}/",
                   f"tools/antigravity_e/{folder}/", f"docs/GODOT-{key}.md", f"contracts/GODOT-{key}.md"}
        if key in ("E014", "E016", "E019", "E024", "E025", "E026"):
            allowed.update({f"assets/edran_antigravity_e/{folder}/", f"scenes/antigravity_e/{folder}/"})
        if not re.fullmatch(r"E[0-9]{3}", key) or set(row["escribir"]) != allowed:
            raise ValueError("Revisá el alcance de escritura de " + key)
        elegidas.append(row)
    return elegidas

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path.cwd())
    parser.add_argument("--estado", type=Path, help="Registro local fuera de los worktrees")
    modo = parser.add_mutually_exclusive_group()
    modo.add_argument("--equipo", type=int, choices=range(1, 5), help="Proponer de uno a cuatro bloques libres en JSON")
    modo.add_argument("--ver", help="Código de tarea, por ejemplo E012")
    cfg = parser.parse_args()
    data = json.loads(Path(__file__).with_name("COLA.json").read_text(encoding="utf-8-sig"))
    state = json.loads(cfg.estado.read_text(encoding="utf-8-sig")) if cfg.estado else {}
    base = data["base"]
    dist = git(cfg.repo, "rev-parse", "--verify", "refs/remotes/origin/play/godot")
    if dist != base["distribucion"]:
        raise ValueError("La distribución local no coincide. Compará la cabecera de A y el manifiesto antes de reutilizar esta tanda. No restablezcas tu rama.")
    manifest = json.loads(git(cfg.repo, "show", dist+":INSTALL_MANIFEST.json"))
    if manifest["gameplayCommit"] != base["fuente"] or manifest["gameplayRelease"] != base["version"]:
        raise ValueError("La fuente o la versión del manifiesto cambió.")
    missing = {p for row in data["tareas"] for p in row["leer"] if p not in manifest["files"]}
    if missing:
        raise ValueError("Rutas pendientes de revisar " + ", ".join(sorted(missing)))
    refs = git(cfg.repo, "for-each-ref", "--format=%(refname:short)", "refs/heads", "refs/remotes/origin").splitlines()
    rows = ready(data, state, refs)
    if cfg.equipo:
        print(json.dumps({"base": base, "propuestas": equipo(rows, cfg.equipo),
                          "revisar": {k: s for k, s, _ in rows if s.startswith("REVISAR") or s == "EN_CURSO"},
                          "aviso": "Solo lectura. Revisar PR y reservas de CHAT.md antes de asignar."},
                         ensure_ascii=True, indent=2))
        return
    print(base["version"], dist, "·", len(rows), "tareas")
    print("Comprobá también los PR y la bitácora. Esta lista no reserva tareas.")
    if cfg.ver:
        rows = [row for row in rows if row[0] == cfg.ver.upper()]
        if not rows:
            raise ValueError("Código desconocido")
    for key, status, row in rows:
        print(key, row["prioridad"], status, "·", row["titulo"], "·", row["perfil"])
        if cfg.ver:
            print("Rama sugerida", row["rama"])
            print("Leer", ", ".join(row["leer"]))
            print("Escribir", ", ".join(row["escribir"]))
            print(row["trabajo"])
            print(row["aceptacion"])

if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError) as exc:
        raise SystemExit(str(exc))

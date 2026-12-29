"""Comprueba los cuatro CSV de desarrollo sin depender de Godot ni de paquetes externos."""
from collections import Counter, defaultdict
from csv import DictReader
from graphlib import TopologicalSorter
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MILESTONES = {"GODOT-145A"}


def read_csv(path, separator):
    with path.open("r", encoding="utf-8-sig", newline="") as stream:
        for number, row in enumerate(DictReader(stream, delimiter=separator), 2):
            if None in row or None in row.values():
                raise ValueError(f"{path.name} línea {number} con número de campos incorrecto")
            yield row


def audit():
    tasks = {}
    table = defaultdict(Counter)
    for role in "ABCD":
        for row in read_csv(ROOT / "2026-12-09" / f"BACKLOG_{role}.csv", ";"):
            key = row["id"]
            if not key or key in tasks or row["owner"] != role:
                raise ValueError(f"Tarea repetida, sin ID o con rol incorrecto {key!r}")
            if row["priority"] not in {"P0", "P1", "P2", "P3"}:
                raise ValueError(f"Prioridad inválida en {key}")
            tasks[key] = row
            table[role][row["priority"]] += 1

    graph = {}
    external = Counter()
    for key, row in tasks.items():
        graph[key] = set()
        for dep in filter(None, map(str.strip, row["depends"].split(";"))):
            if dep in MILESTONES:
                external[dep] += 1
            elif dep not in tasks:
                raise ValueError(f"{key} depende de {dep}, que no existe")
            else:
                graph[key].add(dep)
    list(TopologicalSorter(graph).static_order())
    print("Rol  P0  P1  P2  P3  Total")
    for role, counts in table.items():
        print(role, *(counts[f"P{i}"] for i in range(4)), sum(counts.values()))
    print("Tareas", len(graph), "dependencias internas", sum(map(len, graph.values())))
    print("Hitos externos", dict(external))
    print("Familias", dict(Counter(key.split("-")[0] for key in tasks)))
    print("Estados del registro", dict(Counter(row["status"] for row in tasks.values())))
    events = list(read_csv(ROOT / "2026-12-21" / "EVENTOS_145A.csv", ","))
    keys = {(e["grupo"], e["region"], e["id"]) for e in events}
    if len(keys) != len(events):
        raise ValueError("Referencia duplicada en el inventario de eventos")
    print("Inventario de eventos", len(events), dict(Counter(e["estado"] for e in events)))


if __name__ == "__main__":
    audit()

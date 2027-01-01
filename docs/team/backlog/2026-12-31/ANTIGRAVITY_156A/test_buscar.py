"""Pruebas locales de asignación. No necesitan el juego ni acceso de red."""
import json
import unittest
from pathlib import Path
from buscar import equipo, ready


class Pruebas(unittest.TestCase):
    def setUp(self):
        self.cola = json.loads(Path(__file__).with_name("COLA.json").read_text(encoding="utf-8-sig"))

    def ids(self, n, estado=None, ramas=()):
        return [row["id"] for row in equipo(ready(self.cola, estado or {}, ramas), n)]

    def test_orden(self):
        for n in range(1, 5):
            self.assertEqual(self.ids(n), ["E012", "E013", "E017", "E015"][:n])

    def test_retomar(self):
        estado = {"E013": {"estado": "en_curso"}, "E015": {"estado": "bloqueado"}}
        self.assertEqual(self.ids(2, estado, ["origin/feat/godot-e012-red"]), ["E017", "E014"])

    def test_dependencias(self):
        estado = {r["id"]: {"estado": "bloqueado"} for r in self.cola["tareas"] if r["id"] != "E020"}
        ok = {"estado": "validado", "sha": "b"*40, "evidencia": "prueba local"}
        estado["E012"] = ok
        self.assertEqual(self.ids(4, estado), [])
        estado["E013"] = ok
        self.assertEqual(self.ids(4, estado), ["E020"])

    def test_sin_evidencia(self):
        with self.assertRaises(ValueError):
            self.ids(1, {"E012": {"estado": "validado", "sha": "a"*40}})

    def test_rutas(self):
        for row in self.cola["tareas"]:
            self.assertEqual(equipo([(row["id"], "DISPONIBLE", row)], 1), [row])
        self.cola["tareas"][0]["escribir"].append("scripts/enemy.gd")
        with self.assertRaises(ValueError):
            self.ids(4)


if __name__ == "__main__":
    unittest.main()

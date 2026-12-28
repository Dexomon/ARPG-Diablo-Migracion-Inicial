# 123C · Identidad de runas

C mantiene `scripts/integration_c/c123_rune_contract.gd`.

- `valid_pair(skill: Dictionary, rune: Dictionary = {}) -> bool` verifica el
  documento completo de catálogo antes de consultar la caché de soporte de
  ExecutionSpec. Un diccionario de runa vacío conserva el significado de
  habilidad base. Una variante requiere el ID correcto e índice entero 0–4,
  incluidos los números enteros recibidos como float desde JSON. Se rechazan
  campos cambiados, faltantes o extra. La caché solo guarda copias recuperadas
  del catálogo, nunca las fichas que aporta el llamador.
- `change(base: Dictionary, plan: Dictionary, pixels_per_metre: float) -> String`
  consume dos planes válidos de ExecutionSpec del mismo ID. Devuelve diferencias
  para la familia numérica sin comportamiento ni elemento. Una cadena vacía
  indica que no hay diferencia complementaria que presentar. Coste y recarga ya
  los muestra el lector mediante SkillRules. Los textos no producen efectos.
- SkillLoadout conserva nivel, clase, asignación y revisión. SkillRules y
  SkillRuntime conservan el presupuesto de recursos y la aplicación del efecto.
  La matriz de pruebas nunca se carga en una escena ni se usa como catálogo.

Estado efímero por proceso, sin cambios en perfiles. La matriz de referencia
tiene formato CSV UTF-8 con extensión .csv.txt para evitar que el importador de
traducciones de Godot intente convertirla.

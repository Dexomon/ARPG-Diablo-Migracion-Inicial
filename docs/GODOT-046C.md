# GODOT-046C · Detalle del Atlas de disciplinas

La ficha permite consultar el coste, requisitos, asignación y ruta de cada nodo. Empuñadura firme cuesta un punto; su propuesta de +3 puntos de Fuerza aparece inactiva antes y después de asignarla. Las opciones de maestría muestran sus propios valores. API de integración en contracts/ATLAS_TOOLTIP_API.md.

Godot 4.7.2 headless, desde godot-prototype:

- `godot --headless --script tests/atlas_tooltips/tooltip.gd` recorrió los 127 nodos (120 piloto y siete raíces), contrastó etiquetas, requisitos de maestría, conservación del estado, asignación mediante autoridad y rechazo de ID desconocido. Cero fallos.
- `godot --headless --script tests/passive_design_core/test.gd`: 387/387.
- `godot --headless --script tests/inventory_smoke.gd`: 30/30.
- `godot --headless --script tests/workshop_smoke.gd -- --require-workshop`: 40/40 en copia con los módulos Balance y Loot del core fe413008.

Pendientes de integración de A: eventos de foco/puntero del panel jugable, presentación en pantalla física y cualquier futura activación de efectos. Las pruebas recorren la escena independiente.

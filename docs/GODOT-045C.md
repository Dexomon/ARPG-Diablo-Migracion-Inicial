# GODOT-045C · Engarzar desde la gema

Nueva vista aislada. La lista de gemas conserva sus IDs. Sólo aparecen destinos compatibles. El encabezado, el resumen de la cotización y la confirmación quedan fuera del área desplazable. Contrato en contracts/WORKSHOP_REDESIGN_API.md.

Godot 4.7.2, desde godot-prototype:

- `godot --headless --script tests/workshop_redesign/layout.gd` verificó desplazamiento hasta el botón 80, foco contenido, cabecera/pie, destino incompatible, revisión y confirmación única. A 960×540, 1280×720, 1738×978 y 1920×1080 el desplazamiento final fue 4098, 3918, 3660 y 3558 px respectivamente.
- `godot --headless --script tests/workshop_redesign/authority.gd` pasó en copia temporal con balance/ y loot/ del core fe413008. Generó una pieza real, la equipó, comprobó que previsualizar preserva el taller, rechazó una gema ausente y cotejó el coste y el hueco contra una inserción real descartable.

La geometría se midió con controles Godot. Quedan pendientes la comparación visual con la captura original, la prueba en pantalla física y el coste de enumeración para mochilas grandes en hardware objetivo.

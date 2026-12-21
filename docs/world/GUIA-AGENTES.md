# Guía de continuidad del universo y trabajo entre agentes

**Revisión 0.8 · Entrega documental.** Leer [README de la biblia](README.md) antes de diseñar contenido narrativo o visual. El propietario conserva aprobación de canon y asignación de tareas.

## Coordinación

- Codex: diagnóstico y desarrollo técnico autorizado (motor, sistemas, pruebas, rendimiento).
- Antigravity: producción de activos 3D, escenarios, animaciones, presentación y QA local según encargos acotados.
- Gemini Plus u otra IA narrativa: expansión de cosmología, culturas, facciones, personajes y bestiario; revisión cruzada de incoherencias.
- ChatGPT: continuidad de biblia, consolidación de decisiones, planificación y coordinación.
- Un editor por carpeta de trabajo. Ramas independientes sobre main; si se necesita leer la biblia antes de integrar PR #26, consultar su rama docs/arpg-world-001 mediante GitHub o git show sin mezclarla con la rama de código. No instalar dependencias, hacer merges ni modificar fuera del alcance sin autorización. Leer [AGENTS](../../AGENTS.md), [HANDOFF](../HANDOFF.md), [TASKS](../TASKS.md) y [TESTING](../TESTING.md). Los registros de raíz quedan para las entregas de código autorizadas, no se sobrescriben desde lore.

## Encargo visual en paralelo (propuesto al propietario): ARPG-008C2

Revisar [008C1](../ARPG-008C1.md), catálogo de modelos, exportador, visor, pruebas. Cinco jefes de [enemigos](catalogos/08-enemigos-y-bestiario.md), cuatro arquetipos de enemigo y dos variantes Tharun (civil y militar hostil). Modelos originales de fantasía oscura medieval; escala, lectura isométrica, poses/animaciones y glTF. Previsualización aislada en taller existente. No integrar en runtime ni cambiar balance, drops, stats, guardados, clases, motor, pasivas, legacy/ o docs/world/. Informe y PR independiente sólo con autorización del propietario. Medir y documentar pruebas reales; distinguir bloqueos. Si hay un conflicto de alcance, detener edición y consultar.

## Qué desarrollar después (WORLD-002–008)

1. Titanes: nombres, identidades, relaciones, contribuciones, límites, letargo, lugares.
2. Dioses menores: panteones, templos, dioses benignos/hostiles, alcance y cultos; no recrean orden perdido.
3. Hondura: dominios, jerarquías, gobernantes, criaturas y relaciones con mortales.
4. Reinos, clanes, dinastías, autoridad, demografía, economía; personajes centrales.
5. Origen y escuelas de las siete clases, tradiciones de magia, objetos legendarios, armas y oficios.
6. Bestiario: fauna, flora, enemigos históricos, jefes nuevos y seres míticos; distinguir tipos técnicos de especies.
7. Historia completa de actos, misiones secundarias y arco de endgame. Definir final con el propietario.
8. Dirección audiovisual y adaptación 3D posterior, auditoría; **libros y testimonios después** de consolidar eventos.

## Plantilla de continuación narrativa

Cada entidad nueva tendrá ID único, nombre de trabajo, estado (aprobado, propuesta, pendiente o histórica), naturaleza/tipo, función, ubicación, época, relaciones, verdad de diseño separada de creencias, consecuencia en historia, alcance jugable futuro, fuentes y límites. Desarrollar por temas, no fijar datos de sistemas ni asignar ventajas raciales. Revisar contradicciones con la historia del libro y viajes, 700 años, cuatro restituciones, letargo, enemigos previos, reconocimiento tardío y jugabilidad aprobada de los 18 linajes sin alterar la talla Tharun. Mantener catálogos actualizados y priorizar historia base, sin generar libros nuevos.

## Cierre

Registrar archivos, rama, base, decisiones, pruebas de enlaces e IDs, asuntos abiertos y siguiente tarea. No declarar gameplay probado si sólo hubo revisión textual. Mantener cambios en docs/world/ para lore. Para código, definir tareas y pruebas aparte.

Consultar [continuidad Godot](07-continuidad-godot.md) antes de incorporar un pueblo, criatura o texto. No sobreescribir IDs editoriales; no confundir una presencia visual, un módulo candidato y una escena funcional. Las nuevas propuestas están marcadas como tales.

# Registro de decisiones arquitectónicas

## ADR-001 — Conservar el arranque clásico durante la migración

- **Fecha y estado.** 2026-12-01, aceptada.
- **Contexto.** La base `78b5772` separa los archivos y conserva manejadores `onclick` y funciones compartidas.
- **Decisión.** Mantener `boot.js` antes de `main.js` y preservar la evaluación como scripts clásicos mientras existan esos contratos.
- **Justificación.** El ámbito de módulos ES y su forma de evaluación afectan las referencias desde HTML y la inicialización.
- **Alternativa considerada.** Convertir directamente `main.js` a `type="module"`, posibilidad desaconsejada por [README](../README.md).
- **Consecuencias.** Una migración a módulos requiere primero definir los puntos de entrada, manejadores y dependencias de inicialización.

## ADR-002 — Mantener el renderizado híbrido y el respaldo 2D

- **Fecha y estado.** 2026-12-01, aceptada.
- **Contexto.** El código usa Canvas 2D y un renderer WebGL opcional de Three.js. El propietario fija estas tecnologías como base vigente.
- **Decisión.** Preservar la composición y el modo seguro durante las refactorizaciones estructurales.
- **Justificación.** La proyección, las interacciones y el HUD dependen de la alineación entre ambas capas.
- **Consecuencias.** Las extracciones que toquen dibujo, cámara o interacción se verifican en ambas configuraciones.

## ADR-003 — Verificar la base y extraer una unidad a la vez

- **Fecha y estado.** 2026-12-01, aceptada.
- **Contexto.** El [plan previo](MIGRATION_PLAN.md) plantea validar la extracción antes de separar datos y sistemas. Las reasignaciones acumulativas hacen significativo el orden.
- **Decisión.** Registrar una línea base reproducible antes de la primera extracción. Empezar por datos o fórmulas de dependencias acotadas.
- **Justificación.** Permite distinguir fallos preexistentes de cambios introducidos y acota la revisión.
- **Consecuencias.** ARPG-001 precede a ARPG-002. Los cambios de balance y de diseño visual tienen un alcance propio.

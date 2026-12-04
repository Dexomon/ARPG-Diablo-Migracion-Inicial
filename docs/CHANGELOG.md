# Historial de cambios

## 2026-12-02 — ARPG-008C1

Primer taller de modelos 3D originales: 7 personajes articulados, 11 armas, 4 accesorios, 35 clips y exportación glTF. Previsualización del juego mediante `?models=1`, sin cambios de motor. [Informe](ARPG-008C1.md).

## 2026-12-02 — ARPG-007C

El laboratorio incorpora un evaluador con desglose por fuente, presupuestos por ranura y rareza, tres perfiles de equipo y comparación de mejoras aisladas. [Especificación y resultados](BALANCE_V2_SPEC.md#arpg-007c--poder-de-un-personaje-equipado)

## 2026-12-02 — ARPG-007B, simulador de encuentros

Se incorporaron daño, defensas, arquetipos, XP fraccional y los parámetros básicos de oro e iLvl en el laboratorio aislado. El comando de Node produce una matriz de encuentros y una comparación de factores v1/v2. [Resultados y reproducción](BALANCE_V2_SPEC.md#laboratorio-de-encuentros)

## 2026-12-02 — ARPG-007A, matemáticas candidatas

Se añadió el primer núcleo aislado con pruebas nativas de Node. Se documentaron la duración de campaña con redondeo, los límites de precisión y las decisiones de engarces para Loot 2.0. [Especificación y reproducción](BALANCE_V2_SPEC.md)

## 2026-12-01 — ARPG-ROADMAP, estrategia de transición

Se documentaron doce áreas auditadas, la comparación matemática de Tormento, el laboratorio propuesto, el contexto de encuentro y la correspondencia de paneles para UI 2.0. El plan conserva las tareas existentes y organiza las nuevas por dependencia y criterio de aceptación. [Hoja de ruta](MASTER_ROADMAP.md)

## 2026-12-01 — ARPG-001, Fase A2

Se incorporaron los resultados de contrato, botín, persistencia, fisura y temporadas de la base `81c13d9`. Se identificaron las condiciones de los controles asistidos y se actualizaron los pendientes de Fase B. [Informe A2](TEST_RESULTS.md#fase-a2--contratos-fisuras-y-temporadas-2026-12-01-utc)

## 2026-12-01 — ARPG-002-PREP, planificación de la primera extracción

Se documentaron tres candidatos de balance, la recomendación de extraer `SPT` y `seaTier` y los criterios de equivalencia numérica e integración. Se registraron tres defectos independientes de la Fase A. ARPG-001 sigue en progreso y ARPG-002 queda bloqueada por las pruebas críticas locales. [Plan de extracción](ARPG-002_PLAN.md)

## 2026-12-01 — ARPG-001, validación técnica remota

Se incorporaron los [resultados de Fase A](TEST_RESULTS.md) sobre `f534e8b`, con evidencia previa de CLOUD-001, partidas descartables en Chromium y resultados por caso de la suite interna. Se actualizó el seguimiento de ARPG-001 y se documentó la continuación local.

## 2026-12-01 — ARPG-000, documentación colaborativa

Fecha de la sesión local en America/Buenos_Aires. Se incorporaron las guías de agentes, diseño, arquitectura, backlog, protocolo de pruebas, decisiones y entrega. Se actualizó el estado del proyecto y se conservó su contexto histórico. Trabajo local basado en `78b5772`.

## 2026-12-01 — Base de migración inicial

Fecha de autor registrada en el commit `78b5772` (`Initial commit - ARPG base funcional`). La base documenta la separación de HTML, CSS y scripts en archivos y la conservación del prototipo original en `legacy/`. Se mantuvieron los scripts clásicos para preservar los manejadores existentes. Los resultados registrados de la extracción están en [EXTRACTION_CHECKS.json](EXTRACTION_CHECKS.json).

## 2026-12-01 — ARPG-007C2 (candidato)

Calibración aislada sobre PR #7: nuevos presupuestos de arma y armadura, asignaciones Paragon corregidas, rotaciones sintéticas, compatibilidad de afijos, informe y ocho pruebas nuevas. Regresión total 32/32. [Detalles](ARPG-007C2.md). Sin cambios en motor ni guardados.

## 2026-12-01 — ARPG-007D (candidato)

Generador determinista de Loot 2.0 con catálogo de 17 bases, rarezas, calidades, afijos, Smart Loot, procedencia, engarces naturales y adaptador al evaluador calibrado. Laboratorio y diez pruebas nuevas; regresión 42/42. [Resultados](LOOT_V2_SPEC.md). Sin cambios en juego, arranque ni guardados.

## 2026-12-01 — ARPG-007E (candidato)

Taller aislado de engarces y gemas: catalizadores y vía de materiales, costes progresivos, inserción/retirada, combinación, XP legendaria, fuentes de poder, validación de estado e informe pareado. Regresión 53/53. [Detalles](ARPG-007E.md). Sin cambios en motor, arranque ni guardados.

## 2026-12-01 — ARPG-007LAB (laboratorio visual)

Página independiente de pruebas en `loot-lab/`: escenario, generación de piezas, filtros, equipamiento, comparación, gemas y taller usando Balance/Loot 2.0. Seis pruebas nuevas (59/59), tres smoke offline de Chromium. [Detalles](ARPG-007LAB.md). Sin cambios en motor, arranque, estilos originales ni guardados.

## 2026-12-02 — ARPG-007F (candidato)

Economía aislada de Balance/Loot 2.0: oro, materiales, desmantelamiento, fabricación dirigida, estrellas, encantamiento y reforja reproducible. Taller visual y comparador de afijos efectivos. 66/66 pruebas y tres smoke offline. [Detalles](ARPG-007F.md). Motor original intacto.

## 2026-12-02 — ARPG-007G1 (candidato)

Catálogo original de 21 únicos, dos por clase y siete universales; asignación reproducible a legendarios/míticos, tirada por calidad, condiciones y presupuesto de poderes. Laboratorio visual con catálogo, búsqueda de muestra, filtro, inspector y comparador. 73/73 pruebas y tres smoke offline. [Detalles](ARPG-007G1.md). Sin cambios en motor ni módulos históricos.

## 2026-12-02 — ARPG-007G2 (candidato)

Sets de Loot 2.0: diez identidades, seis ranuras por set, umbrales 2/4/6, condiciones, compatibilidad y reserva compartida con los únicos. Laboratorio con filtro, muestras, progreso, inspector y comparador. 81/81 pruebas; 126 builds dirigidas y 40.000 objetos de informe; smoke ampliado, bloqueado por navegador local ausente. [Detalles](ARPG-007G2.md). Motor original intacto; Cubo pendiente.

## 2026-12-02 — ARPG-007G3 (candidato)

Cubo de resonancias: extracción canónica de 21 poderes, tres familias de asignación, recetas de ascensión, transmutación y destilación, presupuesto común de 100 puntos y bloqueo por identidad duplicada. Panel de laboratorio, comparador, 92/92 pruebas, 70 builds dirigidas, 102 ciclos de receta/desmantelado y contrato DOM. Smoke visual real bloqueado por Chromium ausente. [Detalles](ARPG-007G3.md). Motor original intacto.

## 2026-12-02 — ARPG-007H (candidato)

Auditoría integral reproducible de las siete clases, 294 builds optimizadas localmente, 56 sinergias dirigidas, 70 controles de campaña y 49 escenarios económicos. Ancla de arma experimental 0,55 a nivel 70, no aplicada a G3 ni motor; 255 → 270/294 en bandas. Regresión 98/98. [Resultados y límites](ARPG-007H.md). Sin cambios UI, motor ni guardados.

## 2026-12-02 — ARPG-007I1 (integración opt-in)

Inicio de integración de Loot 2.0 al juego: modo separado, clave de guardado independiente, bajas y fisuras con premios canónicos, taller y vista previa del equipo integrado. Control clásico permanece por defecto; no cambia daño ni curvas del motor. [Contrato](ARPG-007I1.md).

### ARPG-008A — Presentación 3D (en revisión)

- 3D como presentación normal; diagnóstico 2D explícito y recuperación de errores sin fallback automático.
- Navegación del aventurero, menús secundarios agrupados, transiciones por destino, primera paleta 3D y mejoras de portales.
- 114 pruebas Node aprobadas; smoke WebGL pendiente (Chromium ausente). [Contrato y revisión](ARPG-008A.md).

### ARPG-008B1 — Controles y lectura de combate (en revisión)

- Recarga de esquiva visible y acción directa independiente del remapeo, pose visual corta, guardas de acción y limpieza de entradas.
- Objetivo válido y avisos de áreas dañinas derivados del estado real del motor.
- 125 pruebas Node aprobadas; smoke WebGL pendiente (Chromium ausente). [Detalles](ARPG-008B1.md).

ARPG-008B1 revisada sobre `99dd2ec`. Pasaron 125 pruebas y tres smoke tests con ambos perfiles. La aceptación con dispositivos físicos sigue pendiente. [Resultados y reproducción](ARPG-008B1.md#revisión-del-pr-20-sobre-99dd2ec)

PAS-01 en revisión. Núcleo aislado con siete raíces, 120 posiciones asignables y ensayo sintético de 1.680. El piloto está desactivado en ambos perfiles. Cotejado con el plan del propietario: nueve grupos piloto, presupuestos por recibos, rutas, planes, maestrías y referencias únicas de joya. [Contrato y reproducción](PAS-01.md)

Revisión correctiva PAS-01 en el PR #23. Esquema 3 ligado al personaje y clase autorizados, requisitos estrictos de maestría, topología inmutable y Dijkstra con cola de prioridad. [Pruebas y medición comparativa](PAS-01.md#revisión-correctiva-del-pr-23)

PAS-02 en revisión externa. Laboratorio aislado en `/atlas-lab/` sobre main `7e6ab43`. Pasaron 152 pruebas Node y los recorridos de Chromium de escritorio y móvil emulado con 1.687 nodos visibles. [Uso, métricas y pendientes físicos](PAS-02.md)

PAS-03A — Catálogo candidato de 420 pasivas, 7 raíces y 532 conexiones. Siete disciplinas de clase, 42 ramas, ventanas y claves con intercambios declarativos. Tercer modo del Atlas con fichas de intención/compatibilidad. [PAS-03A](PAS-03A.md). Sin efectos reales.

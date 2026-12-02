# ARPG-007I1 — Primer corte de integración jugable

**Estado:** prueba integrada opt-in, no sustitución del balance clásico. 2026-12-02 (Argentina). Base `main` `2e1122705064cfdd6dad06dd6d52ddda025afcd8` (PR #16 integrado). Rama `feat/arpg-007i1-live-loot`.

## Uso

Servir el repositorio con Live Server o el servidor local descrito en el README. Abrir `index.html` y desde el menú principal pulsar **Probar Loot 2.0 (partida separada)**; también se puede abrir directamente `index.html?loot2=1`. Se inicia un perfil independiente, con la misma jugabilidad clásica para control.

1. Continuar o crear una clase en la partida experimental. En el Refugio, Pausa → **Loot 2.0 · Taller experimental**.
2. Cada una de las siete clases recibe una pieza inicial de arma compatible generada por Loot 2.0. El oro, materiales y gemas empiezan en cero.
3. Combatir en las zonas regulares o completar una fisura. Las recompensas de Loot 2.0 entran directamente en la mochila 2.0 (no son los objetos clásicos del suelo).
4. Volver al Refugio para equipar, desmantelar, fabricar, encantar, reforjar, mejorar estrellas, añadir engarces, insertar/retirar/combinar gemas. El Cubo usa las recetas y restricciones G3 (nivel 70 y Maestro o superior, excepto liberar asignaciones). La vista previa de personaje muestra DPS/HP/EHP/TTK, poderes, sets y presupuesto común.
5. Una fisura extrema ganada y a tiempo permite reclamar XP para **una** gema legendaria elegida en el taller. No hay botón para simular experiencia, premios, semillas o generar oro arbitrariamente.
6. Recargar la misma URL en el mismo origen para continuar. Desde menú o taller, **Volver al juego clásico** quita `loot2=1`. El guardado clásico se conserva.

## Contratos de integración

| Archivo nuevo | Responsabilidad |
|---|---|
| `js/game-v2/progression.mjs` | Estado versionado, inicio, contexto de generación, recompensas, operaciones y preview mediante 007D–H reales. |
| `js/game-v2/controller.mjs` | Puerto de motor/almacenamiento, sesión, validación y publicación tras guardado, identidades de enemigos y fisuras por objeto. Traducción `paladin` → `paladín`. |
| `js/game-v2/hooks.mjs` | Encadena funciones finales `mk`, `mkT`, `loadZone`, `kill`, `riftQ`, `end`. Se ejecuta el motor original antes de registrar el resultado. |
| `js/game-v2/bridge.mjs` | Acceso explícito al script clásico tras el arranque, enlace a menú, protección de guardado, bloqueo del menú admin y pruebas internas en modo experimental. |
| `js/game-v2/panel.mjs` | Taller/inspector dentro del juego; usa cotizaciones y transacciones del controlador sin generador de muestras. |

Cambios de motor mínimos: clave de guardado seleccionada por boot; claves transitorias de apariencia y Hardcore independientes; inclusión posterior del script módulo en HTML. El modo clásico conserva `arpg-fase5` y sus claves previas; el experimental usa `arpg-fase5-loot2-exp-v1` (y sufijos existentes). Preferencias gráficas/controles generales siguen compartidas. El campo `S.loot2` se incluye en la misma escritura que el estado clásico de **esa partida experimental**; no se mezclan saldos, objetos ni IDs entre ambos inventarios. No se altera `legacy/`, CSS, laboratorio, catálogo ni evaluadores 2.0 previos.

### Autoridad local y progreso

- Contexto congelado al crear el enemigo o cargar su zona, sin recalcular dificultad al matarlo. El adaptador identifica nuevas entidades mediante WeakMap; reentrada a zonas cacheadas conserva identidad. Se valida que la baja parte de un enemigo vivo, con HP agotado, presente en la lista activa y fuera de pausa; se excluyen esbirros invocados. No se premian eventos de islas, Reino de los Duendes, cofres, contratos y alijos en este corte. Los enemigos de la primera carga de Refugio no producen premios.
- Identidad de sesión persistida (se incrementa al cargar) + ordinal del encuentro. Una baja válida o fisura completa tiene un recibo económico y reclamo únicos. Las fisuras se registran al inicio y se liquidan sólo al finalizar con victoria tras muerte del Guardián; las extremas vencidas por tiempo o abandonadas no pagan. No pagan las bajas individuales dentro de fisuras. El oro y materiales se calculan con `incomeQuote`/transacción real, y cada objeto conserva procedencia canónica.
- Política experimental inicial: 10% de drop normal, un objeto de élite/minijefe, tres de jefe, cuatro de fisura normal y seis + floor(tier/5) (máx. diez) de extrema. Probabilidad de gema ordinaria 5% normal, 20% élite, 50% minijefe y 100% jefe/fisura; rango 1 + floor(0,30 × índice) + 1 para jefe/fisura, cap R8. Al completar una extrema en tiempo a nivel 70 y Maestro+, se añade una legendaria única no poseída hasta completar el catálogo (si hay espacio). Como consecuencia del hallazgo de 007H, se ensayan rangos superiores de gema, pero **no** se han calibrado las tasas jugando.
- Nivel y clase proceden del motor; no se acepta cambio de clase ni descenso de nivel en el mismo perfil. Al nivel 70 se habilita Tormento I; derrotar jefe o completar fisura en el máximo habilitado abre el siguiente, hasta XX. El tier máximo de extrema 2.0 se deriva de finalizaciones reales de este perfil, no del campo de administración legado. Una dificultad no elegible no genera recompensa; taller/acotación de preview no supera la desbloqueada. Contextos ya capturados no se elevan retroactivamente.
- Capacidad de prueba: 120 objetos incluyendo equipados, 200 gemas sueltas, 100 XP de fisura pendientes y 5.000 reclamos. Si la mochila está llena, las monedas se abonan y los objetos que no caben se contabilizan como desbordamiento; no se otorgan dos veces. Al alcanzar el límite de reclamos, no se generan más, sin borrar recibos ni historial. Es un piloto, no todavía un diseño de retención indefinida.
- Operaciones atómicas puras validan procedencia, clase, nivel, ranura, recursos, historial, gemas, reserva de poderes y recibos; el controlador confirma escritura antes de exponer estado nuevo y se bloquea al fallar. Se detecta una revisión/sesión distinta en almacenamiento antes de guardar y se evita sobrescritura; usar **una pestaña** por perfil: localStorage no ofrece compare-and-swap entre procesos y el arranque clásico conserva sus limitaciones. No es autoridad de servidor ni protección contra edición manual del almacenamiento. La recuperación de un perfil inválido requiere revisión; no se convierte ni borra automáticamente.
- Admin deshabilitado en el modo experimental, parámetros de administración no neutros bloquean recompensas y acciones. Las pruebas internas del motor son destructivas y se deben ejecutar en partida clásica descartable; se bloquean en el modo experimental.

### Qué conserva el control

No se sustituyen todavía `calc`, `hurt`, `ouch`, `step`, curvas de enemigos, habilidades, árbol, Paragon, EXP ni economía clásica. El motor clásico **sigue** procesando su propio botín/progreso dentro de la partida experimental; las recompensas 2.0 son independientes. El equipo 2.0 equipado y sus gemas, estrellas, únicos, sets, Cubo afectan únicamente la vista previa (control 0,50 y candidato 0,55 sólo nivel 70, condiciones falsas; sin Paragon de la partida). No se suma el DPS 2.0 al legado. Este corte prueba la ruta de adquisición y persistencia, no demuestra equilibrio jugable 2.0.

## Verificación

```sh
node --check js/boot.js
node --check js/main.js
node --check js/game-v2/bridge.mjs
node --test tests/balance-v2/*.test.mjs tests/game-v2/*.test.mjs
```

Entorno Node v24.22.3. 98 pruebas previas + 10 nuevas: perfiles de todas las clases, roundtrip del estado, congelado de contexto y Tormentos, duplicados/capacidad, operaciones del herrero/joyero y Cubo, fisuras y XP real, fallo de persistencia, enganchar cadena de funciones simulada, claves boot, recorrido del módulo real con globales clásicos y DOM mínimo (no navegador), cambio de modo, revisión de almacenamiento. Smoke Chromium **bloqueado** (`/usr/bin/chromium` presente como lanzador, binario `/usr/lib/chromium/chromium` ausente, exit 127); no instalar dependencias sin autorización. Verificación en navegador real y rendimiento en móvil físico pendientes.

## Siguiente corte propuesto: ARPG-007I2

1. Codex como revisión independiente: comparar ambos modos en un navegador real con guardados descartables y comprobar todas las rutas de muerte/recarga/creación, especialmente Hardcore, nuevo personaje, modo 2D/3D, zonas cacheadas, fisuras, memoria y almacenamiento. Validar que la salida del modo no modifica el guardado original.
2. Con mediciones jugables, conectar `evaluateCubeCharacter` y curvas de enemigos mediante un contrato de daño por impacto y cadencia (la rotación sintética no es el daño real). Sustituir, no sumar, las fuentes de equipo clásico; elegir un piloto de combate con HUD coherente y medir TTK, supervivencia y habilidades de las siete clases.
3. Completar fuentes de recompensas y vincular condiciones a eventos, economía y XP/Paragon; definir migración de guardados/autoridad antes de activar por defecto. ARPG-007 continúa abierta.

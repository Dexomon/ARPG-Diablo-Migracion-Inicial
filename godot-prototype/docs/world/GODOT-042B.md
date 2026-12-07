# GODOT-042B — QA lógica, fixtures y handoff
Padre exacto #115 `2203d6207ee62fef76fe058a8a47a5ea3f84efe3` (sobre
#114 y base #112 `5d7ceffa0d651c327aae3e378e54d07dc209dec5`). No cambia
`EXPANDED_MAP_API.md`, ni módulos, escenas, guardado, UI o runtime v1.
Los nuevos tests y los datos no son un segundo generador de mapas.

## Ejecución comprobada
Godot 4.7.2.stable.official.ed1daf0bf, Linux headless; copia temporal aislada
del proyecto fuente, no perfil real. Desde la raíz de este repositorio:
```sh
godot --headless --editor --path godot-prototype --import --quit
godot --headless --path godot-prototype --script tests/map_expansion_content/expanded_map_smoke.gd
godot --headless --path godot-prototype --script tests/map_expansion_content/scale_probe.gd
godot --headless --path godot-prototype --script tests/campaign_core/campaign_smoke.gd
godot --headless --path godot-prototype --script tests/campaign_encounter_core/overlay_smoke.gd
godot --headless --path godot-prototype --script tests/encounter_core/encounter_smoke.gd
godot --headless --path godot-prototype --script tests/region_core/region_smoke.gd
```
Importación fuente y las suites puras: exit 0. La sonda de escala se ejecutó
en 041B; aquí se conserva su código para reproducir los 912 casos y usa
helpers internos únicamente para QA. La suite 042B nueva: **331061/331061,
524 layouts, cero fallos**. Parámetros: 64 semillas por región (0..9, 42,
713, 999, uint32 max y 50 RNG local seed 456710), 4 dificultades, niveles
1/14; Refugio 3 semillas ×4 dificultades (niveles 1/70).

- Todos los pisos pertenecen al mismo componente BFS; matriz binaria
  cerrada, dimensiones acotadas, entradas/salidas accesibles y retornos
  exactos de WorldCatalog. Ningún marcador comparte celda, distancia a
  spawns/puertas y POI respetada. Dos recorridos cardinales internamente
  disjuntos, entradas de anexo por ambas mitades, no pisan marcadores.
- Cada piso en un distrito; distritos no solapados, encuentros distribuidos
  y miembros exactamente una vez, mínimo tres distritos del anexo poblados.
  IDs, perfiles, cantidad y orden de bases conservados; sitios/landmarks
  canónicos completos, máximo 16 features, sin añadir economía/autoridad.
- Muestra profunda de 16 layouts por región, más los 12 de Refugio: igualdad
  de regeneración, métricas independientes, origen v1, copias defensivas.
  Content y RegionPopulation usan v1, incluidos miembros y offsets; overlay
  real de élites devuelve tres reservas vinculables por baseId y rechaza v2
  como autoridad. Sin colisiones físicas simuladas en esta suite.
- Inputs fuera de rango, alteración de tipos/tiles/IDs/coords/bounds, origen,
  duplicados, campos extra y colecciones excesivas rechazados sin mutación.
  Sin afectar RNG global. Fixtures JSON comparados íntegros con regeneración.

| Zona | Mapas | Área útil m² | Ratio útil/base | Distancia BFS máxima | Bases/POI canónicos anexo (mín.) |
|---|---:|---:|---:|---:|---:|
| town | 12 | 5085 | 2.034 | 11 | n/a, zona segura |
| f0 | 256 | 288684–405567 | 2.036–2.088 | 24 | 12 / 9 |
| c0 | 256 | 36936–54324 | 1.899–2.245 | 24 | 9 / 4 |

Ratio truncado a milésimas. Distancia de piso a marcador por BFS en celdas
(24 = hasta 216 m en f0 / 144 m en c0); no distancia física de cámara ni
intervalo de combate. Town base nominal 2500 m²; regiones comparadas contra
suelo transitable v1 en la misma semilla. Sonda 041B: 912/912 casos, ratios
f0 2.036–2.088 y c0 1.904–2.273; distancia máxima 24; distinto conjunto de
semillas, no se suman como comprobaciones de la suite. Generación de 524
layouts en esta ejecución: mediana 20.445 ms y p95 81.960 ms (CPU headless,
no tiempo de montaje/render ni promesa de FPS).

### Regresiones existentes
| Suite | Comprobaciones | Resultado |
|---|---:|---|
| campaign_core | 663 | 0 fallos |
| campaign_encounter_core | 3936 | 0 fallos |
| encounter_core | 71245 | 0 fallos |
| region_core | 130147 | 0 fallos |
| campaign_gameplay/elite_smoke.gd | 79/79 | 0 fallos tras ensamblar |

Primer intento de la última regresión en fuente sin montar: exit 1 en
«refugio real y diario» (no contiene balance/loot ni flags de ensamblado).
Recuperación sin cambios de runtime: exportación local de la distribución
ya existente de #112, commit
`0bb26d0d239a4619410a8140d72bb2f83e903f07`, árbol
`048b37218d6b3e2477c2ad58f54013e8fca45fa0`, a carpeta temporal. Se compararon
byte por byte arena.gd y elite_smoke.gd con fuente; se añadió módulo/test B
sólo a copia temporal. Importación exit 0 y
`godot --headless --path /copia/integrada --script tests/campaign_gameplay/elite_smoke.gd`
exit 0, 79/79. Comprueba el flujo **v1**, no integración v2. Total
537131 comprobaciones de la suite nueva y cinco regresiones, no incluye
la sonda de 912 mapas.
## Fixtures y vista de inspección
- [Refugio JSON](fixtures/expanded-town-42.json) · [esquema](fixtures/expanded-town-42.svg).
- [Campos JSON](fixtures/expanded-f0-42.json) · [esquema](fixtures/expanded-f0-42.svg).
- [Cueva JSON](fixtures/expanded-c0-42.json) · [esquema](fixtures/expanded-c0-42.svg).

Los JSON contienen layout completo y métricas, semilla 42 nivel 1 diff 0.
Son datos internos de QA, no contenido para mostrar al jugador: incluyen
identidades y posiciones que deben ocultarse según descubrimiento. Los
SVG muestran el plano lógico, rutas, marcadores visibles y encuentros;
excluyen secretos, no son capturas del juego ni minimapas para producción.
Generación reproducible (escribe sólo en directorio de fixtures indicado):
```sh
godot --headless --path godot-prototype --script tests/map_expansion_content/export_fixtures.gd -- "$(pwd)/godot-prototype/docs/world/fixtures"
python3 godot-prototype/tests/map_expansion_content/preview_fixtures.py
```
JSON.parse_string de Godot produce números float, aun si enteros
matemáticos. No enviar directamente el fixture a validate() ni a las
autoridades: generar el layout tipado desde la misma tupla y comparar
contenido; la prueba hace comparación numérica exacta para JSON y luego
validación estricta del generado.

## D — integración y pendientes (005D–007D)
1. Leer contrato #114 e implementar consumidor de #115; #116 es referencia
   runtime/UX de A, no merge ni cambio de base por B. Mantener fallback v1
   para zonas no soportadas y para casos de generación fallida.
2. Construir piso, paredes y paso a partir de tiles; posición física
   centro = origin + ((x+0.5)*tileSize, 0, (y+0.5)*tileSize).
   Mantener ancho de paso y comprobar colliders de puertas/retorno,
   escala/cámara/mapa, interior services y WorldCatalog; town sin training
   jugable normal (admin A). Marcadores no habilitan viajes ni premios.
3. Componer Content, RegionPopulation y overlay usando exclusivamente
   authority_layout(v2); conservar bindings/core v1 congelados y colocación
   v2 por baseSpawnId/baseId preservando offsets/miembros. No sustituir
   RegionValidator ni enviar v2 a persistencia de v1. Rechazo atómico si
   el destino no puede construirse, no reponer enemigos ya derrotados.
4. Probar llegada/retorno real, cámara, navegación y colisiones, no solapar
   puertas/NPCs/actores, descubrimiento y ocultación de secretos, recorrido
   alternativo con control real y reentrada. Inspeccionar ritmo/distancias
   en Windows/GPU antes de afirmar que se siente el doble de grande.
   Medir coste físico de sectores/carga si el volumen lo necesita; la
   prueba geométrica no certifica FPS ni streaming.

Entrega lista para revisión del contrato e integración por D/A. Sin
ejecutable v2 ni merge/publicación de distribución.

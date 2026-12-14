# GODOT-056C · XP de gema desde una fisura extrema acreditada

Candidato independiente sobre #383 `a37853a`. Implementa el enlace de autoridad pendiente en ARPG-007E y #220. El único punto de entrada nuevo para integración es `WorldV2Rewards.claim_rift_gem_xp(receipt_id: String, gem_id: String) -> bool` en `scripts/integration/world_v2_rewards.gd`.

## Flujo para A

1. Al retornar de la fisura, conservar el `receiptId` de `RiftRun.result()`. Esperar el éxito de `record_rift` y la recogida de la pieza. La comprobación de disponibilidad es `activity_receipt(id).complete` y `pendingItem == false`. Si la mochila está llena, liberar espacio y ejecutar el reintento normal.
2. Ofrecer una elección explícita de gema legendaria propia suelta o insertada fuera del alijo, de rango menor que 100. Invocar el método con ambos identificadores durante la expedición actual. Con éxito se actualizan taller, caché de evaluación y señal `changed`. Con rechazo se conserva el estado, incluida la oportunidad de escoger otra gema si el premio sigue pendiente.
3. El resultado retenido aporta el tier y la victoria a tiempo. El taller verifica el ingreso previo y usa `Gems.transact` con la clave de la expedición como `riftId` y `rift-xp/<clave>` como recibo independiente del destino. Se conserva la fórmula 007E, el sobrante de XP y el límite de rango. Una misma fisura permite una sola asignación. `execute("riftXp")` sigue rechazado.
4. Al restaurar un personaje se cotejan las fisuras consumidas, los recibos de XP y los reclamos económicos del taller. El checkpoint conserva la XP concedida. Como 112A inicia una expedición nueva al cargar, las oportunidades sin asignar sólo viven en la expedición actual. A debe resolver la elección antes del cambio de expedición si quiere garantizar el cobro.

El piloto 112A ofrece T1 en Maestro a nivel 70. Las fisuras normales tienen tier 0 y quedan fuera del dominio de 007E. Quedan para integración de A el selector visible y la obtención natural de gemas legendarias. El código trabaja con las gemas que ya posee el personaje. Las pruebas usan inventario controlado y aceleran las bajas. El caso T100 se ejecutó contra RiftRun mediante eventos de prueba.

## Evidencia

En un ensamblado 112A `635baa0` superponer las dos autoridades y el smoke de este PR. Desde la carpeta del proyecto, Godot 4.7.2 con datos temporales.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path . --script tests/integration_qa_v2/rift_gem_xp.gd
godot --headless --path . --script tests/world_v2_rift_reward_smoke.gd
godot --headless --path . --script tests/world_v2_rifts_smoke.gd
```

- **44/44** en el nuevo smoke. En la escena real, nivel 70 de prueba del acto V, se usó la piedra del piloto, se derrotó al Guardián y se volvió al hub. La primera gema equipada tenía 12 XP y recibió 13. Terminó en rango 1 con 5 XP y se actualizó la vida máxima. En el escenario de núcleo T100 la segunda gema suelta recibió 137 XP y llegó a rango 5 con 17 XP.
- Se comprobaron tiempo agotado, fisura normal, recibo ajeno, mochila llena, gema al máximo, alijo, doble cobro cambiando de gema, reentrada por señal, persistencia, registros incompletos y conservación de cartera, economía, Cubo y XP del personaje. Una primera versión del smoke indexaba la primera pieza. Se corrigió para localizar el casco equipado por ID y exigir el final de todas las etapas.
- Oráculo JS de 007E generado desde `tests/loot/gems_oracle.mjs` en la estructura de la fuente con sus módulos JS, seguido de `godot --headless --path . --script tests/loot/gems_parity.gd -- /ruta/gems.jsonl`. Pasaron los 605 casos, incluidos 101 rechazos esperados.
- Regresiones de fisuras 15/15, premio de fisura 10/10, contratos 30/30, FIFO 14/14, recompensas 10/10, checkpoint 14/14, mercader 34/34, alijo 17/17, gemas 14/14 y servicios 23/23. El smoke de taller con el arreglo de #384 pasó 48/48.

## Validación conjunta para integración

En copia aislada de la distribución 112A se superpusieron #384 (`a02cc0c`), #385 (`d7217a5`) y los cambios de este PR. Se verificaron los 33 códigos de salida, resúmenes y registros de Godot. **1039/1039 comprobaciones**, sin errores ni advertencias en esos 33 procesos. El editor inicialmente encontró bloqueado su socket local en el sandbox. La importación en copia con acceso a red y directorios XDG temporales terminó limpia. El taller alternativo pasó además 48/48 con `--legacy-ui`. Desde la raíz de la fuente, `node --test --test-isolation=none tests/*/*.test.mjs` pasó 163/163 con Node 24.22.3.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
for test in tests/integration_qa_v2/{rift_gem_xp,checkpoint_integrity}.gd \
  tests/world_v2*_smoke.gd \
  tests/{character_profile,workshop,gem_bridge,merchant_authority,stash_authority,service_menus}_smoke.gd
do
  godot --headless --path . --script "$test" -- --require-workshop
done
```

La ejecución conjunta cubre funcionamiento lógico en Godot headless. Siguen pendientes presentación física, respuesta de controles y recorrido con obtención natural del objeto.

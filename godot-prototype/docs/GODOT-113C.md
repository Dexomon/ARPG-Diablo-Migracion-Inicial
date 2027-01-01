# GODOT-113C · Registro regional de invocaciones

Base 156A.2, 5c2d2ed4. Entrega parcial de campaña para revisión con A.

## Correcciones

1. En el registro previo, pedir un turno en f0 y consultar next_id en h0 con el mismo dueño podía devolver summon/h0/001. El mapa de turnos se indexaba solo por dueño. Es un caso de API, sin evidencia de duplicación de botín en partida. Los IDs normales ya llevan zona y RegionSceneBridge comprueba el dueño. Ahora cada región conserva su propio registro al viajar. El registro rechaza los IDs nativos de otra región, invocaciones recursivas, regiones seguras y dueños ya derrotados al consultar turnos. El puente mantiene la comprobación final antes del alta.
2. Al descontar 0,20 s diez veces de 2 s quedaban 2,78 × 10⁻¹⁶ s en la referencia de doble precisión. Tras 75 ciclos de 15 s quedaban 1,98 × 10⁻¹⁴ s. Ambos residuos retrasaban el turno una consulta. Se considera vencido un residuo de hasta 10⁻⁹ s. El reloj sigue siendo el de población, que se detiene en pausa y fuera de alcance.
3. Para cultista, mago y fantasma se verifica el identificador completo del catálogo. Se mantienen la selección por hash, los intervalos 0/2/4 s, la reposición de 15 s, tres vidas por ranura y tres ranuras por dueño.

## Límites

Arena consulta hasta dos altas por ciclo. RegionSceneBridge valida dueño, perfil, terreno y facción, confirma el ID antes de agregar el miembro y conserva el registro de bajas. Se respetan los 48 registros de invocaciones comunes por región. No se sustituyen por los topes de 64/512 de RiftRun. La tanda separada del guardián sigue bajo la autoridad existente. No se cambia el perfil, el guardado ni la distribución de premios. Falta B162 en esta fuente para contrastar posiciones. La proyección de B086 depende de route_pacing, ausente en 156A.2. No se copiaron módulos ni se modificaron las rutas de E.

## Evidencia y reproducción

Desde godot-prototype pasaron las siguientes verificaciones sin motor.

    for t in c113_summon_guard c111_crowd enemy_grounding pack_scatter; do python3 -B tests/integration_qa_v2/$t.py || exit 1; done
    node tests/encounter_ecology_v2/ecology_oracle.mjs

Referencia Python de 18 casos de reloj, 35 zonas y 1.680 IDs potenciales distintos. Son identificadores calculados, no apariciones ejecutadas. Node comprobó 7.101 condiciones y 500 grupos.

Pendiente con A en Godot.

    godot --headless --path . --script res://tests/region_summon_ledger_smoke.gd
    godot --headless --path . --script res://tests/integration_qa_v2/c113_summon_guard.gd

Probar con dos invocadores cercanos. Derrotar una criatura, viajar al Refugio y regresar durante la espera. Comprobar el mismo registro, pausa sin avance, una sola baja por ID, cese tras muerte del dueño y límite por región. Verificar colocación junto a puertas y obstáculos con B.

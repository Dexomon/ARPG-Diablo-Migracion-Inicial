# Diagnóstico A para B181 · 095B en 145A.1

Distribución 89582d82a5e5ace02ab30b625b05a6f7b6cadd32, fuente 85de20c334948c26eeccb8ca53fd979a9ffc676b. El [job de auditoría](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/51434522392/job/158941652096) falla en 095B parity f0 expanded. Solo geometría interna World V2. Expedición permanece suspendida.

## Reproducción y aislamiento

- En Godot 4.8 Linux headless, copia reducida del cierre de dependencias de tests/world_v2/waypoint_route_acceptance/smoke.gd de 145A (sin cambios en esas dependencias en #560). La prueba original devuelve 1 en f0. En copias temporales independientes se separó la validación de 40 firmas del barrido de 1050 casos para recoger todos los resultados.
- Para cada región y refugio usar Acceptance.project(z.id,7,z.actIndex*14+1,context,[z.id],[],[]) con difficultyIndex 2, igual al smoke. Comparar el JSON canónico contra expanded.json en las 40 filas. Sustituir únicamente scripts/integration/world_v2_density.gd por su versión de 8512dded9e5cdca8d91ac5e1cebd4faf398e6182 en el control. El control reproduce 40/40. Con patrullas adicionales se mantienen 27/40. El cambio añade ceil(0.20 × grupos originales) al objetivo de grupos adicionales, con patrullas de 6–9.
- Sólo cambia gatePaths en c0, f0, f2, f3, h2, h3, l2, m0, s0, s1. Cambian gatePaths y pathFromEntrance en c3, m4, s4. En h0, c1 y c2 ambas versiones devuelven entry_path. No atribuir a las nuevas patrullas estas tres negativas. Los cinco hubs mantienen sus referencias.
- Python independiente, exportando tiles, entrance, gates y posiciones de miembros de Fixture.layout. Para las 32 regiones aceptadas, BFS de cuatro vecinos desde piedra, suelo 0 y miembros como obstáculos. Verificados 120 caminos (entrada o puerta), extremos, continuidad, longitud mínima, retorno inverso y travelAllowed/runtimeEnabled falsos. Los 24 caminos modificados en 13 regiones tenían al menos una celda del recorrido previo ocupada por un miembro actual.
- Barrido separado ejecutando _case original en semillas 0–29 × 35 regiones. 1050 layouts, 1050 búsquedas, 976 aceptados, 74 rechazos admitidos por contrato, 1050 pruebas negativas de ocupación, 165260 ms. No implica aprobación de la suite original.

## Próximo paso de B181

Conservar la referencia histórica, identificar explícitamente la variante de patrullas, contrastar 40/40 con una expectativa versionada y repetir las 1050 combinaciones con el motor de CI. Investigar por separado los rechazos de entrada. A no cambia archivos de B, densidad, permisos ni baseline en esta revisión.

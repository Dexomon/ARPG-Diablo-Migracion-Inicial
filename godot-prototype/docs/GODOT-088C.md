# GODOT-088C · Patrullas y campamentos neutrales

Rama independiente de 138A `81fbfd6c` para Campaña y Expediciones. Se conserva la primera expansión de 132A y se buscan huecos para grupos adicionales de 6–9 enemigos ordinarios. El objetivo adicional es el 20 % del número de grupos regulares de referencia, redondeado hacia arriba. El resultado depende del espacio y el cupo. Siguen vigentes los límites de 2700/950 miembros regulares de Campaña y 4095 en Expediciones antes del guardián. Sin aumentos del límite de actores activos ni cambios de recompensas. Las nuevas identidades pueden aparecer al volver a mapas conocidos.

En las 35 regiones con viajeros se busca un claro accesible fuera de los caminos y reservas, después de los encargos. Se omite si no hay sitio. Máximo dos en campo abierto separados por al menos 12 celdas y uno en las demás zonas. No se coloca junto a una aparición hostil inicial. El fogón no concede inmunidad frente a enemigos que se acerquen después.

Cada campamento reutiliza la tienda y la hoguera de 085C, con dos personas neutrales de ropa variable. El minimapa señala la tienda tras descubrirla. Acercarse y usar E permite charlar con la persona más cercana, preguntar por su historia, novedades del acto y distancia aproximada a la entrada por celdas transitables. Las conversaciones no consumen ni otorgan recursos y dejan intacto el diario.

## Verificación

Parche sobre copia de `a2c94a2b`, 24/24 scripts Python de `tests/integration_qa_v2` aprobados, incluidos catálogo de ocho interlocutores, cinco actos, 105 pedidos anteriores y dimensiones del GLB para celdas de 6 y 9 m. Pasaron `git diff --check` y la aplicación en seco del parche de #515.

Pendiente con A en Godot sobre distribución ensamblada, por indicación del propietario.

```sh
godot --headless --path . --script res://tests/region_population_density_smoke.gd
godot --headless --path . --script res://tests/world_v2_density_smoke.gd
godot --headless --path . --script res://tests/integration_qa_v2/roadside.gd
```

Comparar los totales de grupos de las mismas 210 combinaciones con 132A (14711 y 18023). Probar ambos modos, interacción con los dos viajeros, marcador bajo niebla, salida y regreso con pedido activo, restauración de bajas, rendimiento y paso por portales. Aún no hay medición de aumento real ni FPS.

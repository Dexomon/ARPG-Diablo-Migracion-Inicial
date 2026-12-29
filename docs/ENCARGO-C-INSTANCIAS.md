# Cobertura procedural de las regiones

Entrega C para revisión de A sobre 145A.1 (`85de20c3`). La campaña ya usaba MultiMesh en orillas y monumentos. Esta capa añade nueve mallas propias en manchas de plantas y formaciones minerales. Las 35 regiones de los cinco actos tienen dos especies posibles por zona. Los patios, refugios y Expedición quedan fuera.

La vista selecciona celdas abiertas después de reservar vías, accesos, destinos, decoración previa y encuentros. Cada celda usa un generador local derivado de zona, semilla y coordenadas. No consume azar del mundo ni agrega físicas o datos de guardado. La selección de celdas libres puede cambiar si cambia la ocupación.

- Sectores de 6 × 6 celdas y hasta dos MultiMesh por sector. Tope por celda de cuatro copias en móvil y ocho en escritorio. La altura máxima verificada es inferior a 57 cm. Se reserva un margen de 68 cm para escala, giro y viento.
- Color, escala y giro varían por instancia. La vegetación se mueve mediante un shader de vértices. Las rocas quedan inmóviles. Sin sombras proyectadas ni procesos por ejemplar.
- El ajuste de densidad ambiental cambia la cantidad visible sin volver a generar las posiciones. El descarte por distancia usa 56 m en móvil y 82 m en escritorio.

## Comprobaciones

Desde el proyecto montado, `python3 -B tests/integration_qa_v2/regional_cover.py` reconstruye la biblioteca en memoria, compara los bytes y verifica geometría, límites y selección de especies. Resultado local de 9 mallas, 502 triángulos en total y 35 perfiles. Pasaron 39 de 39 scripts Python de integración sobre la distribución 89582d82 con el cambio.

Pendiente para A tras importar los recursos en Godot, por instrucción del propietario.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/regional_cover.gd
```

Comprobar en el campo f0, el humedal r0, la cantera m2 y el Abismo f4. Comparar densidades al 0, 25 y 100 %, verificar que no se tapen señales ni botín y que las plantas no floten. Medir tiempo de cuadro y llamadas de dibujo en el mismo recorrido en Android y PC. No se midieron FPS ni se validó el render en esta entrega. Para integrar usar el diferencial de la rama fuente. La rama test/edran-android es un paquete de prueba.

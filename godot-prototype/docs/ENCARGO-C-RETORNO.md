# Cuando cae el personaje

En campaña se pausa la actividad. El foco inicial favorece el retorno gratuito. Revivir aquí resta 10 de 100 por pieza equipada y muestra la pieza más gastada antes de confirmar. El personaje recupera vida en la posición de caída y recibe dos segundos de protección cuando existe el controlador de habilidades. Los enemigos y el botín permanecen en el mapa. Sin equipo o con alguna pieza agotada queda disponible el Refugio. No se destruye el equipo ni cambian sus atributos.

Volver al Refugio abandona el mapa, incluido el botín pendiente, y conserva lo recogido. Si falla el checkpoint se avisa y el progreso continúa en memoria. En entrenamiento se vuelve a la arena. La durabilidad figura en los detalles del objeto. Interactuar con la herrería física del Refugio repara gratis el equipo, la bolsa y el alijo. Coste, protección y reparación son decisiones provisionales para probar con Dexo.

## Verificación

Desde la raíz del proyecto Godot, ejecutar `python3 -B tests/integration_qa_v2/encargo_defeat.py`. El modelo independiente recorre 630 pasos de desgaste en 63 combinaciones de equipo y comprueba enlaces de integración por lectura de código. La distribución 2ea54619 con el diferencial de los tres bloques desde 7a4168bd acepta el parche sin conflicto. En la rama fuente aislada falta warrior_reference.glb para arsenal_rigs.py y hero_motion.py. La distribución contiene el recurso.

Pendiente con A en la distribución ensamblada, sin usar perfiles reales.

1. Ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/encargo_defeat.gd`. Incluye pagos, repetición, corrupción, restauración, retorno local y gratuito.
2. Morir en campo y mazmorra. Comprobar la pausa, el foco de teclado y mando, la navegación con ratón y que R no salta la elección. Pulsar dos veces la opción local. Verificar un solo cobro y la misma actividad.
3. Cambiar de casco, vender y recomprar. Reiniciar y confirmar la condición individual. Agotar una pieza, volver al Refugio y revisar la reparación en la herrería.
4. Probar una partida anterior y otra temporal. Comprobar que un registro ilegible se conserva, que el retorno gratuito sigue disponible y que el modo temporal no crea archivos.

Resultado sobre la copia temporal de 2ea54619 con los tres bloques aplicados, 33 de 33 scripts Python correctos. Para repetir desde la raíz ensamblada ejecutar `for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done`. Estos controles no ejecutan GDScript ni verifican el resultado visual.

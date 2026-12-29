# Opciones de gráficos

Entrega de C en `feat/edran-c-graficos`, sobre #565 (`7d30933e`). El panel está disponible en Opciones → Gráficos, desde la portada y durante la pausa. La pausa de expedición reutiliza la página de aventura. La portada alternativa también ofrece el editor dentro de Opciones.

## Uso

Elegí un perfil o cambiá cada control. En portada elegí **Aplicar** y **Confirmar**. En pausa usá **Aplicar cambios**. Volver sin aplicar descarta el borrador. Restablecer recupera los valores iniciales del formulario, incluido el sonido. El perfil Original por sí solo conserva los ajustes personales de color, destellos, FPS y sincronización.

| Perfil | Escala 3D | MSAA | Sombras, relieve y niebla | Bloom | Partículas de paisaje |
|---|---:|---:|---|---:|---:|
| Ligero | 67 % | Apagado | No | 0 % | 0 % |
| Equilibrado | 85 % | Apagado | Sí | 50 % | 50 % |
| Original | 100 % | Apagado | Sí | 100 % | 100 % |
| Alto | 100 % | 4× | Sí | 100 % | 100 % |
| Ultra | 125 % | 4× | Sí | 100 % | 100 % |

Las combinaciones de calidad fuera de estas recetas muestran Personalizado. La escala 3D no cambia el tamaño del HUD. El soporte efectivo de MSAA, sincronización, escala y posprocesado depende del controlador y del dispositivo. Ultra puede exigir mucha memoria. El límite de FPS es un techo, sin garantía de alcanzarlo.

## Integración

- `scripts/ui/graphics_panel.gd` gestiona 13 ajustes y emite borradores. Cada anfitrión aporta su estilo. El modelo de portada anterior sigue aceptando volumen y pantalla completa sin exigir la capacidad gráfica.
- `scripts/ui/menu_settings.gd` valida tipos y valores antes de guardar en `user://edran-settings.cfg`. Conserva FPS, sincronización y densidad en la sección display. Los diez campos nuevos usan graphics. Las preferencias de combate y las partidas se mantienen separadas. Los campos ausentes o inválidos vuelven individualmente a los valores base.
- `scripts/landscapes_c/graphics.gd` ajusta el viewport principal y las superficies ya cargadas y futuras mediante referencias débiles. El control de relieve modifica la respuesta de las normales del mundo. No cambia geometría ni descarga texturas.
- La arena recibe cambios por grupo. Se mantiene la receta de iluminación de cada zona para evitar acumular brillo al viajar. La niebla de distancia respeta los espacios sin niebla. La densidad regula las capas de paisaje existentes. El argumento `--no-bloom` prevalece sobre el menú. Brillo, contraste y saturación se aplican al entorno 3D.
- El control de destellos reduce la energía adicional de los trazos de habilidades y ataques enemigos. Al 0 % se mantiene el color de base, la opacidad, el dibujo y la alerta de peligro. No equivale a un modo de seguridad para fotosensibilidad.

## Evidencia de esta entrega

Sobre el paquete ensamblado pasaron 43/43 scripts Python. La primera pasada detectó una dependencia del tema de pausa en la portada. Se corrigió inyectando el estilo desde cada menú y se repitió la suite completa sin relajar el control. La verificación estática cubre el esquema, los perfiles y los puntos de conexión.

Chromium WebGL2 con SwiftShader sobre expresiones adaptadas y geometría sintética procesó 68 muestras de trazos con distintas ganancias, 6 de escenario, 150 casos de proyección y 51 muestras de terreno y bordes. Se comprobó que el ajuste de destellos conserva el alfa. Los comandos se ejecutan desde godot-prototype.

```sh
for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done
python3 -B tests/integration_qa_v2/emissive_bloom.py --webgl
python3 -B tools/world_texture_presentation/check_projection.py
python3 -B tools/landscapes_c/surfaces.py --output /tmp/edran-graphics
python3 -B tools/landscapes_c/surfaces.py --output /tmp/edran-graphics --banks
```

## Pendiente para A y Dexo

No se ejecutó Godot. Quedan la compilación nativa, la persistencia efectiva, el uso táctil y el rendimiento en dispositivos. Tras importar la distribución de prueba, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/graphics_options.gd`. El smoke usa un archivo de preferencias descartable. Ejecutar también las regresiones de portada, pausa y bloom.

1. Cambiar a Ligero en portada, cancelar, volver y verificar el descarte. Repetir aplicando y confirmar que se conserva al reiniciar.
2. En pausa cambiar entre Original y Alto. Revisar sombras, bordes, suelo, tejados y nitidez del HUD. Probar en pantalla angosta y con mando.
3. Ajustar destellos a 0 %, viajar entre dos biomas y volver al Refugio. Confirmar las señales de ataque y que el bloom no se acumule. Revisar con y sin `--no-bloom`.
4. Probar ajustes individuales de color y densidad. Comprobar que los perfiles respetan los límites personales y que el mismo personaje conserva sus controles y progreso.

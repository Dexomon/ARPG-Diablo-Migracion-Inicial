# Emisión y bloom de campaña

Entrega C sobre #563 (`b179c716`). Los emisores aportan intensidad al color del propio objeto. El filtro Glow de Godot difunde los puntos más luminosos sobre su entorno en pantalla. Esto no añade luces que proyecten sombras ni iluminación indirecta.

## Integración

- La arena configura su único WorldEnvironment y conserva los colores, la niebla y la luz ambiental. Hay un perfil base y cinco regionales. Al regresar se recupera la configuración correspondiente al refugio.
- `scripts/landscapes_c/radiance.gd` usa las propiedades compatibles con GL Compatibility. `glow_enabled` activa el filtro. `glow_bloom` queda en cero porque fija un mínimo para **todos** los píxeles. La selección depende de `glow_hdr_threshold` y `glow_hdr_scale`. El umbral más alto corresponde a la nieve. El filtro responde al brillo final, por lo que también puede recoger reflejos muy intensos.
- Las piedras de tránsito, los portales y los anillos de acceso mantienen los colores y permisos originales. Las salidas selladas tienen menos energía. Faroles, cristales, brasas, fuegos fatuos y las vetas más intensas reciben acentos de emisión.
- El MultiMesh de habilidades de la campaña conserva su geometría, color y opacidad. El shader sin iluminación amplifica el centro de los trazos antes de la pasada de brillo. No se añaden nodos por impacto ni filtros al HUD. Sin cambios de daño, tiempos, progreso ni partidas.

## Evidencia

En el paquete de prueba montado pasaron 41 de 41 scripts Python de integración. El comando siguiente comprueba los seis perfiles y evalúa las expresiones de color con Chromium y WebGL 2.

```sh
python3 -B tests/integration_qa_v2/emissive_bloom.py --webgl
python3 -B tools/landscapes_c/surfaces.py --output /tmp/edran-bloom
python3 -B tools/landscapes_c/surfaces.py --banks --output /tmp/edran-bloom
```

Se midieron 34 muestras de trazos de 17 paletas y seis de materiales de escenario. Los centros superaron el umbral de entrada con los colores ensayados y los bordes conservaron su alfa. También se renderizaron las 51 muestras sintéticas del terreno en WebGL 2. Estas pruebas no ejecutan el filtro nativo de Godot.

## Para A y Dexo

Tras importar el proyecto montado, desde su raíz correr lo siguiente.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/emissive_bloom.gd
godot --headless --path . --script res://tests/integration_qa_v2/emissive_bloom.gd -- --no-bloom
godot --path .
godot --path . -- --no-bloom
```

Comparar la piedra del Refugio, un acceso bloqueado y otro abierto, las brasas de m3, la nieve de f2, el Abismo y habilidades simultáneas. Revisar en Android y PC que sigan legibles objetivos, avisos de daño y HUD, y comprobar los cambios de entorno al viajar y regresar. La opción de comparación desactiva solo el filtro. Quedan pendientes la ejecución con el motor, el resultado visual y el coste de GPU.

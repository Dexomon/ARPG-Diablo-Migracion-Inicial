# GODOT-077C · Personalización de las siete clases

Rama `feat/godot-077c-character-customization` sobre #417 (`4dd81f55171d9e07d35400c2b57de2d711a13af5`). Depende del vestuario de #417 y las animaciones de #416. Integración acumulativa a cargo de A. Queda pendiente la validación en Godot.

[Ver las siete clases con ropa inicial y equipo](towns_c/heroes.jpg)

La lámina se generó en Blender 4.3.2 con las mallas del juego y los colores predeterminados. La fila de arriba muestra el atuendo inicial y la de abajo simula las seis piezas de vestuario y joyería. La postura, la iluminación y la cámara son de estudio.

## Uso

1. Desde Personajes, tocar **Crear personaje**, elegir la clase y abrir **Personalizar rasgos, ropa y tintes**. En Expediciones usar **Personalizar personaje** después de elegir la clase.
2. Elegir rostro, cabello o tocado, complexión, prenda superior, prenda inferior y calzado. En **Tintes**, elegir una zona y tocar una muestra o abrir el selector junto a **Mezclar**. Hay nueve colores independientes para piel, pelo, ropa, bordes, pantalón, armadura, guantes, botas y zapatos.
3. Usar el giro y **Probar equipo** para comparar. Elegir armadura, guantes o botas activa la muestra. Elegir pelo, ropa o zapatos permite ver la base. **Mostrar casco** decide si la pieza equipada cubre el peinado. **Restaurar** recupera solo los valores de la clase actual. Cambiar de clase y volver conserva los borradores durante la creación.
4. Cerrar la edición, completar identidad y dificultad y revisar. La confirmación vuelve al atuendo inicial. En Expediciones el borrador se aplica al iniciar una expedición nueva. Cargar usa la apariencia guardada. La simulación de equipo nunca concede piezas.

## Contrato e integración

- `scripts/character/appearance.gd` define las clases, las variantes permitidas, la paleta y la proyección por ranura. El campo opcional `appearance` de `edran-character-4` lleva versión `edran-look-1`, clase, seis índices, la preferencia de casco y nueve valores RGB de seis dígitos. Se comprueban claves, dominios, clase y versión. Los índices enteros que JSON devuelve como flotantes se normalizan. No se cargan rutas ni estadísticas del aspecto.
- Una solicitud de creación con `{}` conserva la interfaz anterior. El enrutador completa los valores de la clase al crear. Al **leer** un perfil sin apariencia se usa el modelo anterior. Sin migración obligatoria y sin edición retroactiva. El modo temporal conserva el aspecto únicamente durante la sesión.
- La fábrica y el registro distinguen dos personajes de la misma clase, incluido el segundo perfil con ID opaco. La campaña vuelve a capturar la elección al guardar. Expediciones la incluye en el perfil verificado por `world_v2_rewards.gd`. La prueba de equipo y las ranuras se calculan en el momento de mostrar el modelo y no se serializan como parte de la apariencia.
- `scripts/character/hero_doll.gd` utiliza la jerarquía y mallas de los vecinos. Mantiene texturas privadas para el cuerpo, las muñecas, las cañas y los zapatos. Comparte el mismo modelo entre el código de vista previa y el de partida, con instancias independientes. Los cambios intercambian mallas y tintes conservando el giro y las articulaciones. El reproductor usa los gestos de #416 adaptados al eje frontal y una caída local. El modelo original sigue disponible para personajes anteriores.
- El actor de equipo consulta el inventario incluso si el arma no cambia. Casco, pecho, guantes, botas y amuleto cambian la vestimenta. El anillo añade un sello en la mano. El arma usa los anclajes de mano y el catálogo existente. Las variantes dependen de clase y ranura ocupada. Dos corazas de la misma clase comparten silueta. Los retratos 2D continúan siendo los de clase. Se mantienen los controles y la distribución de la portada y del salón.
- Se conserva la autoridad de movimiento, impactos, atributos, inventario y recompensas. El kit GLB de #417 debe incluirse en la importación. Las herramientas de presentación aisladas con los modelos antiguos siguen siendo independientes.

## Evidencia ejecutada

Montaje temporal de la fuente de este PR sobre los recursos de distribución `play/godot` en `715fb86`. Desde la raíz de ese proyecto se ejecutó lo siguiente.

```sh
set -e
for script in tests/integration_qa_v2/*.py; do python3 -B "$script"; done
```

Los **14 controles Python** finalizaron correctamente. `hero_wardrobe.py` enumeró 6.048 combinaciones de forma y vestuario por clase, 42.336 en total. También verificó 896 proyecciones en el catálogo (7 clases × 64 subconjuntos de equipo y joyería × 2 estados del casco), las mallas existentes y las coordenadas UV de los tintes. Estos recuentos son comprobaciones de datos. No implican haber renderizado cada combinación. Pasaron también los controles de los 61 componentes del kit, los 33 modelos de armas, las referencias de animación, los menús y los recorridos anteriores.

Desde la raíz de la fuente Godot se ejecutó `blender -b -t 6 --python-exit-code 1 -P tools/towns_c/gallery.py -- --heroes` para generar las 14 figuras de la lámina. Se revisaron los cambios con `git diff --cached --check` y se comprobaron referencias y delimitadores por inspección estática.

## Relevo para A

Por indicación de Dexo **no se ejecutó Godot**. Faltan importación, compilación de GDScript, guardado real, controles, animación y rendimiento. En el proyecto completo ya importado ejecutar como mínimo las siguientes pruebas.

```sh
godot --headless --path . --script res://tests/integration_qa_v2/hero_wardrobe.gd
godot --headless --path . --script res://tests/character_lobby/test_creation.gd
godot --headless --path . --script res://tests/character_lobby/test_lobby.gd
godot --headless --path . --script res://tests/character_lobby/test_roster12.gd
godot --headless --path . --script res://tests/ui/title_flow_smoke.gd
godot --headless --path . --script res://tests/integration_qa_v2/hero_motion.gd
```

La nueva prueba utiliza un directorio temporal propio para dos héroes de la misma clase y otro sin apariencia. En una **copia descartable** con importación limpia y sin el GLTF clásico del monje, ejecutar además `tests/character_lobby/test_missing_model.gd`. Mantiene la comprobación del retrato alternativo para el personaje anterior y ahora exige el modelo modular con giro en creación.

- Probar a 960×540, 1280×720 y 1920×1080. Revisar foco, desplazamiento del formulario, selector de color, cambio de clase, rotación, cancelación, confirmación y modo de retrato.
- Guardar y recargar dos personajes de la misma clase con tintes distintos. Equipar y retirar cada pieza manteniendo el arma. Comprobar gorro oculto, guantes, calzado y colores independientes. Repetir al viajar y restaurar una expedición y con un perfil previo a #417.
- Revisar agarres simples y dobles, intersecciones de ropa con brazos y equipo, ataque, habilidades, esquiva, caída y reaparición. Medir coste al editar colores y al mostrar siete personajes juntos antes de promover.

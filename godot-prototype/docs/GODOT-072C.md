# GODOT-072C · Equipo visible y personajes

Sobre #401. El aspecto depende de la base real de la pieza y de su ID. Se calcula un resto módulo tres sobre los bytes UTF-8, sin RNG, rareza, campos de guardado ni efectos estadísticos. El inventario sigue validando cada cambio de equipo.

![Estudio de poses en Blender con los modelos de distribución](arsenal_c/clases.jpg)

## Recorrido

- En campaña y Expediciones, si se empieza sin arma se intenta equipar la primera compatible que entra desde el suelo o como entrega de campo. La campaña ya puede conceder equipo inicial. Un cambio manual o la primera equipación desactiva la ayuda por el resto de la sesión, incluso tras desequipar. No se equipa la mochila preexistente al cargar. Las operaciones de menú de Expediciones quedan fuera del intento.
- En I, elegir un arma, pulsar el modelo para girarlo 45 grados y comparar la pieza que está en mano. La vista usa un mundo independiente de 216 × 216 y renderiza bajo demanda. Al equipar, la selección pasa a la ranura. Si el modelo no está disponible se conserva el icono.
- La señal del inventario actualiza las manos. El arco va a la izquierda, las garras y nudillos a ambas, el resto a la derecha. No se duplican objetos ni atributos. Se ocultan los antiguos accesorios fijos de arma en los modelos con anclajes. El escudo permanece.
- El guerrero utiliza su punto de anclaje o el hueso derecho. Las demás clases conservan las manos animadas. Se añaden insignias, hombreras y diademas sin sustituir los modelos originales. El gesto de ataque se sincroniza con su duración. La esquiva usa el clip disponible, con carrera como alternativa. No cambia el instante de impacto, el coste ni la invulnerabilidad.

## Comprobaciones

Desde la distribución completa ejecutar

```sh
python3 -B tools/arsenal_c/insignia.py
python3 tests/integration_qa_v2/arsenal_rigs.py
blender -b -t 4 --factory-startup --python-exit-code 1 --python tools/arsenal_c/lineup.py
```

Se verificaron las jerarquías de siete clases, seis clips de esquiva y la regeneración de 19 ornamentos y 33 armas. En la rama fuente pasar al verificador la ruta de la distribución como argumento. Blender 4.3.2 importó los modelos y produjo el estudio de poses, una aproximación independiente de las transformaciones. Se revisaron referencias, delimitadores y diferencias de Git.

## Pendiente con A y Dexo

Sin ejecución en Godot por pedido del propietario. Revisar I con mouse, mando y pantalla pequeña. Intentar primero una pieza incompatible y luego una válida. Recoger otra, intercambiarla y desequipar. Comprobar que no se equipe automáticamente la siguiente. Cargar con la ranura ocupada y vacía. Probar arco y daga en cazador, garras y daga en asesino, ambas manos del monje, escudo del paladín y guerrero, y artes arcanas en las dos clases. Verificar agarre, altura respecto del piso, intersecciones durante ataque, esquiva y derrota, y el coste de las superficies en hardware real. Una clase conserva su patrón de combate original aunque cambie de arma.

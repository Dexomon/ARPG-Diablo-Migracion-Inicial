# GODOT-064C · Expediciones, oficios y encuentros regionales

**Distribución para jugar** · [preview/edran-expediciones](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/preview/edran-expediciones). Reúne el proyecto raíz de 112A (`635baa0`) con los cambios de programación sobre #393. Este PR corresponde a la fuente. Para probar, usá la distribución que incluye Balance, Loot, arte y audio.

## Actualizar

Cerrá Godot. En el clon de la distribución, con directorio limpio, seleccioná la rama en GitHub Desktop o ejecutá lo siguiente.

```sh
git fetch origin
git switch preview/edran-expediciones
git pull --ff-only
```

Abrí el `project.godot` de la raíz, dejá que termine la importación y usá F5 sin argumentos de entrenamiento. El actualizador .cmd de A es exclusivo de play/godot. Para regresar, cambiá a `play/godot` desde Git. Evitá mezclar las dos distribuciones. Conservá una copia de tus guardados importantes.

## Primera partida

1. Portada → **Expediciones** → elegir clase → **Comenzar en el campo**. El acto I permite probar enseguida el rastro y el combate. Los actos II a V inician a niveles 15, 29, 43 y 57. Para esos saltos conviene comenzar en el refugio, fabricar un arma y equiparla. El golpe sin arma usa la referencia de nivel 1.
2. Seguí la brújula hacia enemigos. H alterna la dirección entre cacería y regreso. Es una guía por celdas transitables, sin teletransporte. Tab amplía el mapa y E cruza la puerta o interactúa. El rastro no revela terreno en el mapa. Las distancias son aproximadas.
3. WASD mueve, Shift corre, F o clic ataca, 1–6 activa habilidades, Espacio esquiva y Q cura. El HUD indica vida, recurso, enfriamientos, objetivo, escudo y avisos de ataque. Las barras dorada y turquesa indican XP y aguante. El contador de racha comparte la ventana de cinco segundos de la arena. Es visual y no acredita XP extra.
4. Esc pausa y abre el menú. I abre la mochila y K las habilidades. En el refugio se suman los servicios de #387–393, contratos, logros, temporada, fisuras y guardado manual. T abre el joyero, C el Cubo y P Paragon. Las pantallas rápidas conservan las reglas de simulación de World V2. Para detener un combate, usá la pausa de Esc.
5. **Prueba de nivel 70** abre el refugio del acto V en Maestro. Usá el herrero antes de intentar la extrema. Continúa el límite de una piedra inicial y tier 1. La extrema en tiempo habilita el premio de gema después de recoger la pieza. Guardar conserva el personaje de expedición, incluido el premio pendiente. Al cargar se reinician mapa, contratos, diario de expedición y piedra disponible. La campaña mantiene su entrada y guardados independientes. El personaje V2 comparte el checkpoint de World V2 de Administración. Guardar otro personaje V2 puede sustituirlo.

## Qué se integró

- Se recuperaron #384 y #385, hermanos de #386 sobre #383. La cadena #386–393 aporta recompensas de fisuras, gemas, servicios, Paragon y comparación de equipo. Se reutilizan las autoridades del juego y los recibos existentes.
- La portada ofrece una escena derivada del piloto. Se conserva el acceso técnico desde Administración. La nueva presentación usa ilustración y glifos de Edran, selección de clase, controles de pausa, brújula, audio ambiental y eventos de combate. No se sustituyen los menús ni la economía de campaña.
- Las formaciones se eligen con la semilla y el ID del grupo. Avalancha compacta la vanguardia. Pinza abre dos alas. Segunda línea demora la reserva hasta 2,45 s. Escolta protege al élite. Algunos exploradores patrullan dentro de su celda. Si el héroe entra a 7 m, golpea al enemigo o causa dos bajas, las reservas responden antes. El flanqueo se disipa al acercarse y cede al trazado de caminos si hay muros.
- Se mantienen grupos completos de 6–15, lote de 32, radio de 68 m, identidades, estadísticas, límites de alerta y recompensas. Se respetan las posiciones de supervivientes restaurados. Las alarmas y la formación son transitorias. Los guardianes, las oleadas de fisura y las poblaciones de campaña siguen sus reglas previas. Las nuevas tácticas se activan sólo en Expediciones.

## Validación pendiente

Por instrucción de Dexo no se ejecutó Godot. Se revisaron estáticamente los destinos en los datos de las 35 regiones y cinco refugios, las siete clases, las referencias directas y el diff. La conectividad de catálogo no garantiza el tránsito físico. Sin resultados de compilación, capturas, rendimiento, guardado ni jugabilidad de este ensamblado.

Para A y Dexo, revisar primero arranque y foco a 1280×720. Repetir con personaje nuevo y cargado. Probar entrada y salida de regiones, enemigos en esquinas y retorno durante una persecución. Verificar ausencia de duplicados al regresar y contrastar caídas con recibos. Medir tirones al activar varios grupos y comprobar si se distinguen oleadas, flancos y pausas. Comparar la versión normal con el piloto de Administración. Revisar cancelación de recetas, restauración del checkpoint V2, derrota dentro de una instancia y recarga desde portada. No promover a la rama habitual sin esta revisión.

# Mapas durante la sesión de juego normal

## Qué puede esperar el jugador

La instancia de la partida normal comienza al entrar con un personaje. Podés explorar, volver con H, por la piedra o por la puerta, vender, y usar el tránsito para regresar. La piedra te recibe en la misma región. Volver a pie utiliza la puerta. El mapa local muestra los sectores descubiertos y el mapa general sigue marcando las regiones visitadas. Una piedra activada permanece desbloqueada aunque el terreno de la siguiente sesión todavía esté cubierto.

Cargar una partida, cambiar de personaje, salir al título y volver a jugar o reiniciar la escena inicia otra sesión. No se recuperan de disco mapas, niebla, enemigos o botín del suelo. Entre sesiones se conservan las piedras activadas y los datos propios del personaje, como inventario, diario, experiencia y recibos de recompensas.

Este cambio cubre las 35 regiones normales de los cinco actos (campos, cuevas, casas, guaridas, ruinas, minas y sótanos). Los pueblos se abren como anexos que suspenden el campo. Las actividades de mazmorra con partida propia, Expedición V2 y Admin mantienen su ciclo anterior.

## Decisiones de implementación

- La salida al Refugio sustituía el puente de viaje con su semilla y sus registros. Arena mantiene ahora una referencia de sesión privada. region_journey sigue siendo nulo en el Refugio. Las entradas a las regiones ya visitadas reutilizan sus diseños, perfiles de enemigos y dificultad, aun al subir de nivel. Al salir del Refugio se toma la dificultad elegida para territorios nuevos. El tránsito se sigue validando por cercanía, activación, vida y nivel. La llegada a la piedra se calcula antes de revelar celdas.
- RegionSceneBridge conserva el registro de visitas y celdas por zona, enemigos derrotados, refuerzos, altares, sitios, encuentros, cofres y sus reclamos. Un retorno por puerta ya consumió su viaje. H usa un retorno lógico al Refugio. Si la muerte ocurre en un área secundaria sin salida directa, se renueva únicamente la ruta de tránsito. Los mapas permanecen disponibles.
- FieldMemory toma datos del mapa saliente justo antes de liberar su vista, usando su zoneId incluso si el viaje ya se confirmó. Sólo conserva datos. Los enemigos materializados recuperan posición, vida, escudo y fase usando el contrato de supervivientes existente. Los grupos lejanos pueden seguir pendientes de aparición. Las fichas recién promovidas a élite descartan el estado anterior del enemigo normal. Las acciones de ataque en vuelo, estados temporales y objetivos de IA no se reanudan.
- Los objetos pendientes conservan identidad, presentación y ubicación. Se consume cada lista al restaurarla y sólo se capturan objetos aún disponibles al salir. Una venta o recogida no se revierte. El emisor de recompensas mantiene la cadencia de botín. Los encuentros de viajeros conservan selección y registro. Los eventos cronometrados que por contrato fracasan al abandonar la zona siguen esa regla. Su resultado permanece registrado.
- El mapa se conserva aunque se active el objetivo de élites después de la primera visita. La autoridad de campaña elige sólo candidatos vivos y disponibles. La preparación no escribe en la región almacenada. Se valida de nuevo antes de confirmar. Si no hay candidatos quedan otras zonas elegibles o una sesión nueva. Los justificantes de élites derrotadas siguen siendo necesarios para validar la campaña. Sólo esos justificantes pueden contener información histórica de la generación. Las reservas sin reclamar no fijan la semilla futura. Se filtran de la copia de guardado y al empezar con un checkpoint anterior ya validado. No se cambia el esquema.
- El coste en RAM crece con las regiones recorridas y el botín dejado en el suelo. No se retienen nodos de las escenas inactivas en la memoria de campo ni se establece una expulsión que reinicie regiones. Falta perfilar una vuelta completa en hardware de juego.

## Verificación para A

Aplicar sobre #552 siguiendo la cadena de #549 y #550. Conservar las adaptaciones de A. Si hay que retirar esta entrega, revertir sólo este diferencial. No hay una migración de mapa que deshacer.

Desde el directorio del proyecto se puede comprobar el contrato estático con `python3 -B tests/integration_qa_v2/encargo_field_memory.py`. Valida el catálogo y las rutas de captura, restauración y guardado en el código fuente. No mide el comportamiento de Godot.

Por indicación de Dexo quedan pendientes de ejecución en una copia descartable e importada del proyecto las pruebas siguientes.

```sh
set -e
for caso in tests/integration_qa_v2/encargo_field_memory.gd tests/region_gameplay_smoke.gd tests/region_world_tour_smoke.gd tests/ui/playtest_integration_smoke.gd tests/campaign_gameplay/elite_smoke.gd tests/regional_gameplay/camp_smoke.gd tests/integration_qa_v2/encargo_live_acceptance_a.gd; do
    godot --headless --path . --script "res://$caso"
done
```

1. El caso nuevo abre la escena normal sin escritura, usa la semilla 713, mata y hiere enemigos, activa la piedra, vuelve con H y cambia de dificultad. Compara mapa, niebla, HP, baja, posición, emisor y botín. Recoge el objeto, viaja por cueva y puerta, comprueba que no reaparezca y vuelve por derrota.
2. La prueba reconstruye el perfil vía JSON en memoria y transfiere sus piedras a una segunda instancia con semilla 714. Comprobar también manualmente el ciclo de salir al título, cerrar el proceso y abrir un perfil de prueba anterior. Probar un diario con una prueba de élite cobrada y dos pendientes.
3. En una partida manual activar una piedra, abrir un cofre, dejar caer un objeto, regresar a vender otro al mercader, visitar el herrero y volver al mapa. Comprobar el objeto en el suelo, el cofre agotado, la venta, el progreso de exploración y el mismo trazado. Repetir con otra región y alternar ambas. Revisar el minimapa, el retorno por puerta y la exploración cerca de la piedra. Cambiar de personaje y verificar aislamiento. Medir memoria y tiempo de carga.

Resultado de esta entrega en copia temporal de play/godot 1a9509ca con el acumulado desde 83a3ae8f. Pasaron los 37 programas Python de tests/integration_qa_v2 y git diff --check. No se ejecutó Godot.

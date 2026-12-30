# Edran · De la sala privada a la campaña cooperativa

30/12/2026 · Programador A · [Fuente del cambio #589](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/589) · [Pruebas de publicación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52777428239)

## Qué probar en pareja

1. Usen la misma versión en los dos equipos. Hagan la primera prueba en LAN o VPN privada de confianza. En [la guía de instalación y copias locales](COOP_151A.md) están el empaquetado y el respaldo. La cuenta de GitHub del desarrollador no se comparte. No abran el puerto en Internet.
2. El anfitrión selecciona su IPv4 privada y pulsa **Alojar partida → Copiar invitación**. Se comparte una línea con la IPv4 y el código. El invitado pega esa línea en el campo IPv4, comprueba los dos datos y elige **Conectarme**. La invitación queda en el portapapeles del anfitrión hasta que se reemplace. Trátenla como privada.
3. Al terminar la cuenta regresiva, prueben una clase de alcance y otra cuerpo a cuerpo. Sepárense cuando aparezca una línea o un círculo. Aunque el enemigo haya elegido a un solo héroe, los dos pueden estar dentro del área. El anfitrión determina la forma y la posición antes del golpe.
4. Dejen que caiga uno. Su cámara sigue al compañero. El otro debe acercarse a menos de 2,75 unidades, con el camino libre, detenerse y sostener **E durante 1,5 segundos**. Moverse, recibir daño, soltar E o iniciar otra acción interrumpe el rescate. Se admite un rescate por oleada para la pareja y devuelve 40 de vida.
5. Si ya usaron el rescate, el superviviente puede ganar la oleada. Antes de la siguiente, un caído vuelve con 40 de vida y el que sigue en pie recupera hasta 25. Si caen ambos termina el intento. R del anfitrión reinicia con cuenta regresiva. Esc abandona la sala.
6. Para probar un corte, mantengan ambos juegos abiertos. Si dejan de llegar datos, los controles remotos se descartan a los 300 ms. Tras 1 s se detiene el combate en el extremo que detecta el problema. Si el transporte cae o pasan unos 3,2 s de silencio, se intenta recuperar durante un máximo de 25 s desde que cada extremo inicia los reintentos. Al volver, revisen que la oleada, las vidas y los enemigos continúan. Si la sala caduca, creen otra. Salir con Esc, cerrar el juego o perder al anfitrión definitivamente no conserva la sesión.
7. Al salir, comprueben sus héroes de campaña por separado. En esta beta se usan héroes temporales con dos habilidades de entrenamiento. No se importan estadísticas, apariencia, inventario ni recompensas de campaña.

## Qué cambió y por qué

| Hallazgo de 151A | Intervención en 152A | Límite pendiente |
|---|---|---|
| El invitado reconstruía la intención enemiga hacia su propia posición. Los patrones originales eran principalmente discos. | Origen y destino del aviso congelados por el anfitrión. Se reutilizan barrido, línea y anillos del catálogo. Golpe básico individual y áreas con un impacto máximo por héroe. | Los tiempos de percepción en redes lentas aún se deben medir. |
| Las réplicas perdían el grupo enemies que emplea la puntería por ratón. | Se conserva la detección de los cuerpos con física de combate desactivada en el invitado. | Falta comparar el clic real en equipos de distinta resolución y con movimiento lateral. |
| Un jugador caído podía quedar desconectado de la acción todo el encuentro. | Cámara de seguimiento, distancia y orientación al caído, rescate, recuperación entre oleadas y marcador de aguante. | Medir intentos de rescate y tiempo mirando al aliado. |
| Una habilidad fiable podía llegar después de una orden más nueva y cambiar la dirección de movimiento. | Cada paquete lleva número de secuencia e intento. Se conserva una pulsación reciente atrasada sin restaurar el movimiento anterior. | El apuntado tardío usa el rumbo más reciente. No hay predicción ni compensación de latencia. |
| Un corte eliminaba toda la partida. | Se conserva la instancia del encuentro y se crea otro transporte. Se verifica la clase y una credencial temporal en memoria. Los datos del perfil quedan fuera del protocolo. | La sala solo sirve en redes de confianza. El código y la credencial no cifran el tráfico. No hay relevo de servidor ni recuperación después de cerrar el proceso. |
| El escalado subía el daño y la vida sin considerar los golpes recibidos por ambos. | Se mantiene vida normal ×1,55, vida de jefe ×1,90 y daño ×1,08 redondeado. El jefe alterna un anillo con dos ataques individuales. | Repetir con personas y registrar si las muertes se deben a retraso, señalización o daño. |

## Análisis de la campaña actual

Fuente de referencia para campaña [arena.gd](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/17031ef0cc78b0e5678d26189c95bb534957e59c/godot-prototype/scripts/arena.gd). Las rutas son relativas a la raíz de juego en play/godot.

| Área | Evidencia del código | Cambio necesario para compartirla |
|---|---|---|
| Inicio | scenes/refuge_start.tscn instancia arena.tscn con start_in_refuge. Arena._ready genera un identificador de partida, configura perfiles, equipo y una autoridad de recompensas. | Separar la inicialización de la zona de la lectura y escritura del perfil local. Crear una sesión temporal con dos participantes y una cámara por PC. |
| Pausa y derrota | _sync_menu_pause modifica get_tree().paused. _process comprueba la vida de player y llama a _present_defeat. | Bloquear solamente las órdenes del jugador con un menú abierto. La red sigue activa. La caída individual cambia el foco al aliado. La derrota se produce cuando caen ambos. |
| Enemigos | _tick_region_population_impl selecciona grupos alrededor de player.global_position. _spawn fija enemy.target al único player. | Activar la unión de los grupos visibles por ambos, deduplicar por región y spawn, limitar el total por zona y no retirar un grupo que combate con el compañero. Reelegir un objetivo vivo antes de atacar, sin mover avisos ya emitidos. |
| Viaje | _network_request y _network_travel implementan las piedras de viaje del juego. La palabra network en esos métodos se refiere al sistema de destinos. RegionSceneBridge.prepare y commit validan la transición. | El anfitrión valida zona, ruta, nivel, permisos y semilla. Ambos confirman que cargaron la misma zona. Hasta entonces conservar la anterior. No usar los permisos del administrador como desbloqueos grupales. |
| Mundo compartido | _start_region elige world_seed y _enter_region utiliza _trip_salt, población y miembros preparados. | Identificar visita y revisión. Compartir semilla, versión del generador, estados consumidos, cofres y activadores. Si difiere la geometría, cancelar la transición. |
| Crédito de baja | _record_enemy_defeat combina identificadores de aparición y de instancia. Session.award usa el identificador de instancia de Godot. | Una instancia de motor solo identifica al actor en esa ejecución. Usar el mismo identificador de evento de la sesión en ambos procesos y un recibo persistido por destinatario. |
| Botín | RewardIssuer.issue_enemy usa clase, nivel y dificultad. _issued mantiene las entregas de esa instancia en memoria. | Una tirada por participante elegible y fuente. Un inventario lleno, reintento o reconexión conserva el resultado pendiente. No regenerar el objeto al reenviar. |
| Historia | CampaignSession.record comprueba objetivo activo, tipo, destino y eventos anteriores por héroe. | Sincronizar el hecho compartido. Aplicar progreso únicamente si el objetivo de cada héroe coincide. No copiar el diario ni el acto completo del anfitrión. |
| Guardado | Profile.capture y reconstruct validan el perfil completo. ProfileStore.save conserva dos puntos de recuperación. La durabilidad tiene su propio registro. | Probar primero con copias temporales y escritura desactivada, incluida la durabilidad. Luego unir progreso y recibo en una misma escritura local, probar interrupciones y conservar el último punto válido. |
| Apariencia | C está trabajando en los siete modelos y la compatibilidad de apariencia. | A y C deben acordar un catálogo compacto con versión y valores admitidos. Rechazar rutas, escenas y archivos arbitrarios. Si falta una variante, usar el aspecto compatible. |

## Orden de trabajo propuesto

**P0 · Una salida real y reversible.** Dos héroes temporales en el refugio, una salida a f0 con semilla 713 y regreso. Es la ruta de prueba de tests/region_gameplay_smoke.gd. Reutilizar la preparación de región, enemigos y colisiones existentes. Unir y separar a los jugadores, abrir un menú, entrar en combate, interrumpir la conexión y volver al refugio. Ningún archivo de personaje o durabilidad debe cambiar. No cargar íntegra la campaña en dos procesos con IA activa.

**P0 · Cambiar el protocolo para regiones.** El estado de esta beta ocupa 7 + 18 × (2 + enemigos) bytes. Con cinco enemigos son 133 bytes. Con nueve serían 205, por encima del límite actual de 192. Conservar el formato de entrenamiento. Para regiones, registrar altas y bajas fiables por identificador, enviar posiciones por interés y dividir la imagen inicial en partes con revisión. Descartar mensajes de la zona anterior. La primera prueba debe incluir más de ocho enemigos simultáneos y un rezagado fuera de la cámara del anfitrión.

**P0 · Viaje conjunto.** El líder propone un destino que ambos tengan habilitado. El invitado puede aceptar o cancelar. Si la carga falla, conservar la zona anterior. Si un jugador sale mientras el otro está cargando, no escribir un destino incompleto. Repetir f0 → c0 → f0 → refugio y una piedra de pueblo. Cotejar con las pruebas de tránsito y de población actuales.

**P1 · Héroes propios y recompensas.** Importar primero una copia del equipamiento, clase y habilidades de cada PC. Separar datos cosméticos y estadísticas verificables. Un héroe sin el acto desbloqueado puede ayudar solo en zonas permitidas para ambos. Probar una baja compartida, dos entregas distintas, bolsa llena y desconexión entre asignación, guardado y confirmación. Repetir el evento debe mantener el mismo resultado sin duplicar oro, experiencia, botín ni progreso. Sin servidor de confianza permanente no se debe presentar el modo como una economía competitiva protegida.

**P1 · Mejorar la experiencia de Internet.** Medir ida y vuelta, variación de latencia, antigüedad del último estado y pérdida de actualizaciones. Ensayar 40, 100 y 180 ms, con 0 %, 2 % y 5 % de pérdida, reordenación y ráfagas. Registrar por separado el tiempo entre pulsar y ver el ataque, los impactos dudosos y las resurrecciones interrumpidas. Evaluar predicción local de movimiento y corrección suave antes de modificar el daño por retraso. Son casos de prueba propuestos, no resultados medidos.

**P2 · Distribución y escala.** Probar la actualización por ZIP de una versión a otra con dos cuentas de Windows y conservar la versión anterior. Para un actualizador automático, separar descarga, verificación, instalación y activación reversible. Antes de ampliar a tres o cuatro, reemplazar la lógica de pareja, revisar el presupuesto de mensajes y medir duración de encuentros y caídas por clase. Evaluar conexión con invitación y retransmisión cuando la prueba entre casas indique dónde falla la VPN.

## Registro para la siguiente partida

Anotar versión de los dos juegos, modo de red, pareja de clases, oleada, acción, resultado de cada pantalla y si hubo rescate o reconexión. Hacer una segunda partida invirtiendo quién aloja. Si hay diferencia, guardar dos capturas del mismo instante. Omitir direcciones personales, invitaciones, nombres de cuenta y perfiles.

En las siguientes pruebas se exige el mismo resultado de combate en los dos equipos, cero recompensas duplicadas, cero escrituras fuera del perfil correspondiente, menús locales sin congelar al otro jugador y retorno o cancelación coherente si se pierde un participante.

## Pruebas ejecutadas por A

- Godot 4.8 headless en proyecto reducido. Cooperativo previo 41/41, rescate y recuperación 38/38, portada 47/47. Las dos suites de red también pasaron desde un PCK con preset Windows Desktop. No se ejecutó un EXE Windows.
- Dos procesos por loopback desde código y PCK con cierre forzado del transporte y recuperación del estado. Desde código se añadieron dos pausas de 4,5 segundos, una por extremo. La prueba grabó una instancia por proceso y comprobó que continuó sin cambiar de instancia tras el corte. También se ensayó la salida voluntaria en ambas direcciones.
- Antes del ajuste de patrones, las siete parejas simuladas de 151A alcanzaban al jefe y dos ganaban. Con las áreas compartidas de 152A, las siete parejas sin esquiva llegaron al jefe y ninguna ganó. Con la alternancia final del jefe y esquivas programadas ganaron cuatro de siete. Los controles de prueba escogían al enemigo más cercano y no trataban de rescatarse. Las pruebas con esquiva aprovechan el tiempo interno de ataque. Falta medir la dificultad con jugadores reales y distintas latencias.
- La comprobación de ZIP usó ficheros de prueba. Falta la actualización real de 151A.1 a 152A.1 en dos PC y repetir el control de perfiles de campaña.
- La auditoría ampliada anterior de 151A.1 marcó 095B parity f0 expanded en World V2. Mantener la regresión separada, sin activar Expedición ni asumir equivalencia entre el mundo de pruebas y la campaña.

### Reproducir la prueba de procesos

Los archivos [comprobar.py](qa_coop/comprobar.py) y [pareja.gd](qa_coop/pareja.gd) quedan juntos fuera del juego. Usar un proyecto ya importado con el mismo Godot que se va a ejecutar.

```text
python comprobar.py RUTA_AL_PROYECTO RUTA_AL_EJECUTABLE_DE_GODOT
```

El ejecutor abre dos instancias locales por caso en la dirección de loopback, con puertos 43252 a 43254 y datos temporales. Debe imprimir seis resultados con match=true y salir con código cero. Requiere Python 3 y Godot. Es una herramienta para desarrollo, ajena al ZIP de jugadores. No mide latencia de Internet ni persistencia real.

## Matriz ampliada de clases · 152A.1

Se ejecutaron 56 combates de simulación local. En los 56 se llegó a la última oleada. Las parejas con rescate ganaron 22 de 28, frente a 20 de 28 sin intentar el rescate. Cuatro parejas completaron un rescate. En esta tanda cambiaron de derrota a victoria Cazador con Arcanista y Arcanista con Paladín.

El control sintético usa referencias internas de los enemigos y se acerca hasta distancia de cuerpo a cuerpo incluso con personajes de alcance. Por eso el resultado de Nigromante en particular exige probar su alcance real con personas antes de cambiar estadísticas. La posición inicial y el orden de los jugadores se conservaron, con una sola ejecución por combinación y condición. Es una regresión de lógica, no una estimación de la tasa de victorias humana.

| Pareja | Con rescate | Sin rescate | Rescates logrados | Duración con rescate |
|---|---|---|---:|---:|
| Guerrero + Guerrero | Victoria | Victoria | 0 | 29.0 s |
| Guerrero + Cazador | Victoria | Victoria | 0 | 22.7 s |
| Guerrero + Arcanista | Victoria | Victoria | 0 | 27.0 s |
| Guerrero + Paladín | Victoria | Victoria | 0 | 29.4 s |
| Guerrero + Asesino | Victoria | Victoria | 0 | 27.3 s |
| Guerrero + Nigromante | Victoria | Victoria | 1 | 32.2 s |
| Guerrero + Monje | Victoria | Victoria | 0 | 29.0 s |
| Cazador + Cazador | Victoria | Victoria | 0 | 21.3 s |
| Cazador + Arcanista | Victoria | Derrota | 1 | 33.1 s |
| Cazador + Paladín | Victoria | Victoria | 0 | 26.2 s |
| Cazador + Asesino | Victoria | Victoria | 0 | 27.6 s |
| Cazador + Nigromante | Victoria | Victoria | 0 | 24.7 s |
| Cazador + Monje | Victoria | Victoria | 0 | 25.2 s |
| Arcanista + Arcanista | Victoria | Victoria | 0 | 25.3 s |
| Arcanista + Paladín | Victoria | Derrota | 1 | 31.4 s |
| Arcanista + Asesino | Victoria | Victoria | 0 | 27.3 s |
| Arcanista + Nigromante | Derrota | Derrota | 0 | 28.3 s |
| Arcanista + Monje | Derrota | Derrota | 0 | 30.0 s |
| Paladín + Paladín | Victoria | Victoria | 0 | 30.6 s |
| Paladín + Asesino | Victoria | Victoria | 0 | 26.6 s |
| Paladín + Nigromante | Derrota | Derrota | 0 | 25.8 s |
| Paladín + Monje | Derrota | Derrota | 0 | 28.1 s |
| Asesino + Asesino | Victoria | Victoria | 0 | 24.1 s |
| Asesino + Nigromante | Victoria | Victoria | 0 | 24.0 s |
| Asesino + Monje | Victoria | Victoria | 0 | 23.2 s |
| Nigromante + Nigromante | Derrota | Derrota | 0 | 27.0 s |
| Nigromante + Monje | Derrota | Derrota | 0 | 27.8 s |
| Monje + Monje | Victoria | Victoria | 1 | 34.9 s |

Para reproducir, ejecutar desde una copia de pruebas de play/godot con la ruta completa al [script de parejas](qa_coop/parejas.gd). El primer argumento es el índice del grupo y el segundo la cantidad de grupos. Para ejecutar todas las parejas en una sola pasada se usa 0 1. La ejecución de A se repartió en tres grupos, índices 0, 1 y 2.

```text
godot --headless --fixed-fps 60 --script RUTA_A_PAREJAS.GD -- 0 1
godot --headless --fixed-fps 60 --script RUTA_A_PAREJAS.GD -- 0 1 skip
```

Cada línea PAIR informa índice de las dos clases, resultado (1 victoria, 2 derrota, 0 tiempo agotado), última oleada, índice del último cuadro y cantidad de rescates. En la comprobación se validó cada estado serializado antes de continuar.

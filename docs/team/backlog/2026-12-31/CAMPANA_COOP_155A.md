> **Guía histórica.** Desde GODOT-156A.1 usá [Esc → Amigos](AMIGOS_156A.md). El flujo de sala que se describe abajo corresponde únicamente a 155A.

# Edran · Campaña cooperativa 155A

## Antes de empezar

1. Cerrá el juego y Godot. En cada PC, hacé una copia de la carpeta completa `%APPDATA%\Godot\app_userdata\Edran - Godot Prototype`. Los perfiles se guardan en `edran-character`. Los atuendos nuevos usan una versión cosmética que un ejecutable anterior puede no entender.
2. Si trabajás en el repositorio, seleccioná **play/godot → Fetch origin → Pull origin** en GitHub Desktop. Abrí el mismo proyecto. Verificá que la portada muestre **Campaña cooperativa** y que la sala indique **GODOT-155A.2**.
3. Para amigos, exportá otra vez el juego para Windows a una carpeta limpia. Arrastrá `Edran.exe` sobre [Empaquetar-Edran.cmd](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/play/godot/tools/windows/Empaquetar-Edran.cmd) con Python 3.8+ en tu PC. Compartí por privado el ZIP completo, incluidos los archivos de datos y bibliotecas que corresponda. No compartas tus guardados ni invitaciones públicas.
4. Cada amigo cierra el juego anterior y descomprime el ZIP completo en su carpeta habitual de instalación. Se reemplaza `Jugar-Edran.cmd`, conservando la subcarpeta de la versión anterior. El acceso abre la nueva carpeta. La descarga es manual. Todos deben abrir exactamente la misma versión y usar su propio usuario de Windows.

## Jugar en grupo

- Elijan personajes guardados. Si alguien todavía no tiene uno, puede crearlo en **Personajes** y volver a la portada. Para probar por primera vez conviene usar héroes nuevos de niveles parecidos.
- En la misma red local o en una VPN privada de confianza, abran **Campaña cooperativa**. **Entrenamiento en pareja** conserva la prueba con héroes temporales.
- El anfitrión selecciona su héroe y la IPv4 privada de la interfaz que comparte con sus amigos. Pulsa **Alojar partida → Copiar invitación**. La dirección 127.0.0.1 solo funciona en la misma PC.
- Los invitados seleccionan su propio héroe, pegan la línea completa en IPv4 y pulsan **Conectarme**. Todos deben figurar en la lista antes de que el anfitrión pulse **Entrar juntos al Refugio**. Se admite un anfitrión y hasta tres invitados.
- El anfitrión debe mantener abierto Edran. Si no conecta, comprueben versión, IPv4, código y permiso de Edran para UDP 32151 en la red privada. No abran puertos públicos. El código no cifra el tráfico. Usen una red de confianza.
- Al comenzar, sigan el diario de cada personaje. Para el primer encargo, visiten los cuatro interiores en orden, consulten a la Guía de Caminos y hablen con el Capitán en el tablón. Salgan por la misma ruta al mismo campo. La lista del grupo muestra la vida si están juntos y la ubicación si se separan.
- La partida sigue mientras mirás el inventario o el diario. Buscá un lugar seguro. La dificultad de la salida la fija el anfitrión. Guardá tu personaje con F6 o la opción normal de guardado. Tu dificultad personal se conserva al guardar.

## Si se corta la conexión

- Si un invitado pierde la red, su partida local se suspende al detectar el corte. El resto del grupo sigue jugando. El cartel de reconexión muestra el tiempo que queda.
- El anfitrión reserva su lugar durante 25 segundos desde que detecta la desconexión. Si vuelve la red, el invitado puede recuperar automáticamente su personaje, el mapa y el control del héroe sin abrir otra sala. Dejá el juego y la VPN abiertos mientras espera. La detección por falta de tráfico puede tardar unos seis segundos.
- Las bajas ocurridas durante la ausencia se retiran del mapa sin entregar al invitado XP, botín ni progreso retroactivo. Se mantienen la XP y los objetivos que ya tenía confirmados.
- Para dejar de esperar, pulsá **F10** durante el reintento. Si se agota el plazo o el anfitrión cierra la sala, cada invitado puede seguir en local. Guardá con **F6** antes de cerrar. Para reencontrarse después de abandonar la sesión, armen otra sala con los mismos personajes.
- La reserva funciona mientras el invitado mantiene abierto el mismo proceso. Al cerrar el juego se pierde la credencial temporal. La invitación inicial tampoco permite sumar un personaje nuevo a una partida que ya empezó. Si se cae el equipo anfitrión, otro jugador no asume el servidor.

## Habitantes de Edran

C incorporó variantes masculinas y femeninas para 18 linajes y 15 mallas de vestuario de oficio. Los 100 contactos de los 25 pueblos conservan sus identidades al regresar. La ropa de los vecinos depende del barrio o de la semilla y es independiente del movimiento. Los vendedores conservan su identidad y sus servicios habituales.

## Qué se comparte

Se utiliza la escena normal del Refugio, con sus rutas, servicios, mazmorras y misiones. La semilla y el nivel de referencia del anfitrión se fijan al salir. Cada héroe mantiene sus requisitos de acceso, conversaciones, descubrimientos, equipamiento, botín y campaña. Unir dos diarios en pasos distintos no completa los objetivos anteriores. Si ya existe un mapa fijado por el registro personal de élites puede no coincidir con el del grupo.

Una simulación por zona decide la vida y las bajas de los enemigos. El anfitrión tiene prioridad cuando está presente. En la misma zona, la baja se procesa una sola vez para cada héroe con las reglas habituales de XP por nivel, racha y enemigo. No se divide el valor entre los integrantes. Puede haber diferencias por nivel o rachas. El objetivo del diario avanza si corresponde a esa baja. Al regresar, las bajas de otros jugadores durante la ausencia no otorgan XP ni botín retroactivos. No se copian perfiles entre equipos.

### Balance de prueba

| Héroes al iniciar | Refuerzos sobre patrullas normales elegibles | Vida normal | Vida de jefes | Daño |
| --- | ---: | ---: | ---: | ---: |
| 1 · campaña individual | original | 100 % | 100 % | 100 % |
| 2 | +25 % | 155 % | 185 % | 108 % |
| 3 | +50 % | 210 % | 270 % | 116 % |
| 4 | +75 % | 265 % | 355 % | 124 % |

Los refuerzos se aplican a miembros normales de grupos itinerantes regionales. No duplican jefes, NPC ni objetivos de eventos. El porcentaje sobre el total del mapa es menor. La cantidad inicial se mantiene si se separan o se pierde la conexión. Volvé a la portada para reorganizar el grupo. No hay incorporación tardía a una sala iniciada ni migración del servidor.

## Pruebas y límites

- [Entrega de habitantes de C #598](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/598), [integración y reconexión #599](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/599) y [actualizaciones compactas de grupo #600](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/600).
- Godot 4.8 local sin ventana. El proyecto de prueba reducido usa un sustituto para la geometría del Refugio. Los archivos publicados conservan el modelo original. Se importó el vestuario civil y se comprobó dentro de un PCK de prueba generado con Windows Desktop. Tres procesos ejecutados desde el paquete con perfiles separados recuperaron el grupo y guardaron la XP. Esta prueba usó el motor local, no un EXE en Windows.
- Las primeras pruebas con desconexiones simultáneas revelaron problemas intermitentes con tráfico retrasado. Se separaron las conexiones de la simulación y se redujo el tamaño de las actualizaciones del grupo. Se hicieron cuatro ensayos locales con la sincronización compacta. Cada ensayo usó cuatro procesos y simuló un corte de nueve segundos para los tres invitados, con 180 ms de latencia de ida y vuelta y 5 % de pérdida de paquetes. Volvieron al mismo campo y pudieron compartir una baja y reabrir los perfiles. Es una muestra breve. El tiempo de regreso observado fue de unos 11 a 15 segundos desde el inicio del corte.
- Prueba adicional de F10. Durante la reconexión se suspende únicamente la escena del invitado, que conserva el personaje y la XP al elegir continuar localmente.
- Los equipos son de confianza. Falta probar con el EXE en distintas PC de Windows, desde casas diferentes y en sesiones largas. Revisar las misiones desfasadas, élites, visitas repetidas, equipamiento de aldeanos al caminar y latencia sostenida. Informar la versión que muestra la sala, número de participantes, acto, mapa, último objetivo completado y si el problema afecta al anfitrión o a uno de los invitados. No publicar códigos de invitación ni direcciones de la red.

## Registro de la comprobación de rutas

La auditoría 095B de World V2 comparaba los caminos actuales con los de antes de las patrullas de [088C](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/516). Para comprobarlo se ejecutó la búsqueda anterior a [171B](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/453) desde `38d3a8f9`, primero con la densidad de `81fbfd6c` y después con los grupos adicionales. En el primer caso coincidieron las 40 rutas de la referencia existente. En el segundo cambiaron 13 y los dos algoritmos coincidieron sobre las 40 rutas. La nueva referencia `patrols.json` procede de la implementación anterior sobre la densidad actual. Se conservaron `original.json`, `expanded.json` y la prueba de 1.050 casos. El cambio no habilita Expediciones ni modifica la geometría del mundo de campaña.

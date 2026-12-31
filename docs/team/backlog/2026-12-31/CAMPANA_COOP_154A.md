# Edran · Campaña cooperativa 154A

## Antes de empezar

1. Cerrá el juego y Godot. En cada PC, hacé una copia de la carpeta completa `%APPDATA%\Godot\app_userdata\Edran - Godot Prototype`. Los perfiles se guardan en `edran-character`. Los atuendos nuevos usan una versión cosmética que un ejecutable anterior puede no entender.
2. Si trabajás en el repositorio, seleccioná **play/godot → Fetch origin → Pull origin** en GitHub Desktop. Abrí el mismo proyecto. Verificá que la portada muestre **Campaña cooperativa** y que la sala indique **GODOT-154A.1**.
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

## Alcance y pruebas

- [Personalización de C integrada en #596](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/596) y [campaña cooperativa en #597](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/597).
- Pruebas locales con Godot 4.8 sin ventana y recursos parciales. Se usó una geometría de prueba para el Refugio solo en la copia local. La distribución de GitHub conserva el modelo original. El ensayo de cuatro conexiones comprueba invitación, cambio de autoridad al viajar y desconexión. La prueba de dos escenas comprueba la Guía, el tablón, la entrada en f0, el daño del invitado, la baja, el diario, la XP y la llegada posterior.
- Se ejecutaron procesos independientes en la misma máquina con directorios de usuario distintos. Dos y cuatro procesos desde el proyecto reducido, tres con un PCK de prueba exportado con el preset Windows Desktop. Se guardaron y reabrieron perfiles separados. En una semilla con cuatro jugadores se pasó de 2.301 a 3.598 enemigos lógicos regionales y los cuatro héroes recibieron 10 XP por la misma baja. Los enemigos se activan por proximidad.
- Ensayos adicionales por loopback con retardo y pérdida simulados. Una baja confirmada y perfiles reabiertos en cada caso. Dos procesos con 100 ms y 2 % de pérdida configurada, tres con 40 ms y 0 %, cuatro con 180 ms y 5 %. Son pruebas funcionales breves, sin medición sostenida de rendimiento.
- Se entró dos veces seguidas a la Cripta del Velo Cenizo desde dos instancias. Coincidieron mapa, daño al invitado, avisos de ataque, XP, contador de enemigos y regreso conjunto al Refugio. La sala se comprobó a 960 × 540, con y sin héroes y con cuatro integrantes.
- Pendientes de prueba en máquinas distintas y Windows real. Revisar combates largos con refuerzos dinámicos, habilidades de control, latencia sostenida, élites con diarios distintos, reingreso a mazmorras con diarios desparejos y continuidad de los cinco actos. La campaña no incluye todavía la recuperación de conexión del entrenamiento. Las partidas son de confianza, sin protección competitiva contra clientes modificados.

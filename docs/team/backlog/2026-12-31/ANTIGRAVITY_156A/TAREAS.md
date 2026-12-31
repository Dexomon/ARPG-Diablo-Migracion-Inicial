# Edran · Tareas E012–E031

Versión GODOT-156A.2 · [Cómo arrancar y entregar](README.md) · [Cola para el orquestador](COLA.json)

Los perfiles indican el tipo de trabajo. El orquestador elige entre los modelos que tenga habilitados. Cada bloque necesita implementación o prueba ejecutable y evidencia con una ruta de integración a la campaña normal.

## E012 · Entrar en una mazmorra en curso

**P0** · Claude · razonamiento · Independiente · Rama propuesta `feat/godot-e012-red`

Implementá un adaptador de visita de mazmorras para la campaña, empezando por crypt normal. Reuní actividad, semilla elegida de la instancia, nivel, dificultad, variante y contador de visita. Generá con DungeonBridge.prepare en memoria temporal. Reconstruí las bajas en orden con record_defeat y compará pendingSpawnIds, exitUnlocked y completed antes de cambiar de escena. La semilla de la visita ya iniciada no se recalcula con el contador siguiente. El flujo debe conservar el mismo anfitrión y la campaña individual.

**Criterios de aceptación**

Probá 100 semillas válidas, sin bajas, media sala, jefe derrotado y salida habilitada. Una baja duplicada, una variante desconocida, una transición de zona o una actividad ya cerrada cancelan la visita sin tocar al invitado. Cero XP y botín históricos. Entregá la API y una prueba que invoque el puente real.

**Archivos de referencia**

- `scripts/arena.gd`
- `scripts/coop/visit.gd`
- `scripts/integration/dungeon_scene_bridge.gd`
- `scripts/dungeons/dungeon_run.gd`
- `tests/dungeon_gameplay_smoke.gd`

**Escritura reservada**

`scripts/presentation_e/e012/` · `tests/presentation_e/e012/` · `tools/antigravity_e/e012/` · `docs/GODOT-E012.md` · `contracts/GODOT-E012.md`

## E013 · Sincronizar el estado al incorporar invitados

**P0** · Gemini · contexto largo · Independiente · Rama propuesta `feat/godot-e013-red`

Medí los paquetes reales de _admit, _resume, _send, _remember y _apply_party. Implementá lotes ordenados con revisión, límites por cantidad y bytes, comprobación de fin y descarte atómico de lotes incompletos. Separá el historial ya acreditado de las bajas nuevas. Reutilizá ENet privado y los asientos existentes. No enviar tokens en reportes, rutas, perfiles ni objetos.

**Criterios de aceptación**

Reproducí cuatro jugadores, una incorporación durante una baja, tres reconexiones simultáneas, mensajes tardíos, duplicados y fuera de orden. Probar 0, 1, 8, 9 y 8192 bajas sintéticas. Medí UTF-8 incluyendo caracteres acentuados. Ningún paquete supera 8192 bytes. Si cambia el formato, documentá el cambio para A y rechazá pares incompatibles.

**Archivos de referencia**

- `scripts/coop/campaign_link.gd`
- `scripts/coop/campaign.gd`
- `scripts/coop/visit.gd`
- `tests/coop/reconnect_155a.gd`

**Escritura reservada**

`scripts/presentation_e/e013/` · `tests/presentation_e/e013/` · `tools/antigravity_e/e013/` · `docs/GODOT-E013.md` · `contracts/GODOT-E013.md`

## E014 · Reunirse con el anfitrión sin salir de la partida

**P0** · Claude · implementación · Independiente · Rama propuesta `feat/godot-e014-viajes`

Implementá una orden voluntaria Reunirme con el anfitrión en la visita actual. Prepará el destino sin mutar la zona de origen. Usá entradas, puertas y puntos de tránsito legales, con comprobación del acto, revisión y presencia del anfitrión al confirmar. Sin activar Admin ni descubrir destinos permanentes. Este bloque cubre refugios, interiores, campos y pueblos.

**Criterios de aceptación**

Verificá los cinco actos con los destinos reales habilitados. Simulá combate, muerte, canalización, cambio de área, desconexión y fallo al guardar. Cualquier rechazo conserva posición, vida, enfriamientos, personaje y control. Repetir el clic no duplica el viaje. Proporcioná motivos visibles para cada rechazo.

**Archivos de referencia**

- `scripts/coop/visit.gd`
- `scripts/integration/settlement/transit_catalog.gd`
- `scripts/world_core/world_travel.gd`
- `scripts/arena.gd`
- `tests/coop/visit_156a.gd`

**Escritura reservada**

`scripts/presentation_e/e014/` · `tests/presentation_e/e014/` · `tools/antigravity_e/e014/` · `assets/edran_antigravity_e/e014/` · `scenes/antigravity_e/e014/` · `docs/GODOT-E014.md` · `contracts/GODOT-E014.md`

## E015 · Casos de campaña y guardados cruzados

**P0** · Gemini · contexto largo · Independiente · Rama propuesta `feat/godot-e015-misiones`

Recorré cada objetivo del catálogo. Armá fixtures legales mediante pruebas de campaña y el reductor real. Cruzá anfitrión adelantado y atrasado, visitante con otro acto y diario terminado, élites ya cobradas, diálogos de servicio, viaje y guardado F6. Implementá verificaciones automáticas del contrato de VisitorStory y un adaptador correctivo solo si reproducís divergencia.

**Criterios de aceptación**

Compará el perfil reconstruido antes, durante y después de visitar, incluida la salida por F10. Verificá ambas ranuras, faltante o corrupción intencional de la más reciente en el directorio temporal y regreso al personaje correcto. Ningún diario, descubrimiento o dificultad del anfitrión migra al invitado. La XP válida y el equipo recogido se conservan.

**Archivos de referencia**

- `scripts/integration/campaign/campaign_session.gd`
- `scripts/integration/campaign/elite_session.gd`
- `scripts/coop/visit.gd`
- `scripts/character/profile_store.gd`
- `tests/campaign_gameplay/elite_smoke.gd`
- `tests/campaign_gameplay/save_smoke.gd`

**Escritura reservada**

`scripts/presentation_e/e015/` · `tests/presentation_e/e015/` · `tools/antigravity_e/e015/` · `docs/GODOT-E015.md` · `contracts/GODOT-E015.md`

## E016 · Panel de Amigos y grupo dentro del HUD

**P0** · Gemini · visual · Independiente · Rama propuesta `feat/godot-e016-grupo`

Construí controles reutilizables con el estilo del inventario de Edran. Presentá anfitrión, invitados, zona, vida, estado de conexión, reconexión y un espacio para la orden de reunión. Disponibilidad, estado y mensajes provienen de un modelo de solo lectura. El botón emite una intención. Mostrá la invitación solo dentro de Amigos y ocultala en las capturas.

**Criterios de aceptación**

Mostrá 1 a 4 personajes en 960×540, 1280×720 y 1920×1080 con nombres largos y distintas zonas. Probar mouse, teclado, foco al volver con Escape, pegado, dos clics, desconexión y scroll. Ninguna captura de clics sobre el combate con panel cerrado. Probar que la pausa vuelva al cerrar la sesión.

**Archivos de referencia**

- `scripts/coop/lobby.gd`
- `scripts/coop/campaign.gd`
- `scripts/ui/pause_menu.gd`
- `scripts/ui/obsidian/menu.gd`
- `scripts/ui/obsidian/skin.gd`

**Escritura reservada**

`scripts/presentation_e/e016/` · `tests/presentation_e/e016/` · `tools/antigravity_e/e016/` · `assets/edran_antigravity_e/e016/` · `scenes/antigravity_e/e016/` · `docs/GODOT-E016.md` · `contracts/GODOT-E016.md`

## E017 · Banco de pruebas de red en la PC

**P0** · Claude · implementación · Independiente · Rama propuesta `feat/godot-e017-pruebas`

Creá un ejecutor para Windows que lance de 2 a 4 procesos Godot con perfiles descartables distintos, puertos locales y coordinación por archivos temporales. Usá Roster.create y el ingreso de campaña que usa el jugador. Incorporación escalonada, una baja previa, una compartida, desconexión y recuperación. Imprimí resultados legibles y JSON sin direcciones ni secretos.

**Criterios de aceptación**

Primero demostrá aislamiento de user://. Si no se puede comprobar, no escribas datos y usá una copia temporal del proyecto. Probar red normal y 180 ms, 5 % de pérdida, cortes de 9 y 30 s con proxy de loopback propio. F10 y cierre de anfitrión. Timeout y limpieza de procesos propios. Guardado legible al reabrir.

**Archivos de referencia**

- `tests/coop/visit_156a.gd`
- `tests/coop/world_154a.gd`
- `tests/coop/reconnect_155a.gd`
- `scripts/coop/link.gd`

**Escritura reservada**

`scripts/presentation_e/e017/` · `tests/presentation_e/e017/` · `tools/antigravity_e/e017/` · `docs/GODOT-E017.md` · `contracts/GODOT-E017.md`

## E018 · Perfilar tirones con grupos y botín

**P0** · Gemini · análisis y medición · Independiente · Rama propuesta `feat/godot-e018-rendimiento`

Prepará recorridos deterministas en la cámara jugable por un campo denso, una pelea, recogida de objetos, inventario, aldea y regreso. Perfilá el tiempo de selección de grupos, consultas de aliados, snapshots, efectos y actualización del HUD. Conservá la misma semilla, build y cantidad de actores entre mediciones.

**Criterios de aceptación**

Tomá tres corridas de 90 s por escenario tras 30 s de calentamiento para 1, 2 y 4 jugadores cuando el equipo lo permita. Reportá CPU, GPU, resolución, p50/p95/p99, cuadros superiores a 33 y 50 ms, nodos, memoria, actores y bytes/s. Diferenciá motor sin pantalla de prueba gráfica. Localizá las dos causas más costosas con trazas.

**Archivos de referencia**

- `scripts/integration/action_trace.gd`
- `scripts/integration/region_pack_activation.gd`
- `scripts/integration/region_population.gd`
- `scripts/coop/campaign.gd`
- `scripts/arena.gd`
- `tests/region_population_density_smoke.gd`

**Escritura reservada**

`scripts/presentation_e/e018/` · `tests/presentation_e/e018/` · `tools/antigravity_e/e018/` · `docs/GODOT-E018.md` · `contracts/GODOT-E018.md`

## E019 · Comprobar el equipamiento de los compañeros

**P0** · Gemini · visual · Independiente · Rama propuesta `feat/godot-e019-arte`

Retomá E001 y E010 con el aspecto real de C. Compará la misma identidad entre selección, personaje propio y compañero remoto. Generá la matriz de 7 clases × 18 linajes × 2 sexos y los atuendos válidos para cada uno. Medí apoyos, orientación, manos, rostro, recortes y anclajes de arma en reposo, caminata, carrera, ataque y esquiva. Producí una escena que reproduzca las diferencias.

**Criterios de aceptación**

Informe automático de las 252 identidades base y las variantes efectivamente válidas. Capturas con la cámara normal de al menos una pareja por clase y de cada defecto. No reexportar modelos correctos. Si falta Blender, avanzar con importación, medición y pruebas de Godot.

**Archivos de referencia**

- `scripts/coop/companion.gd`
- `scripts/hero_motion_c/rig.gd`
- `scripts/character/appearance.gd`
- `scripts/character/battle_attire.gd`
- `scripts/character/heroine_kit.gd`
- `tests/integration_qa_v2/c_ap3_lineage_qa.gd`
- `tests/integration_qa_v2/c_ap5_attire.gd`

**Escritura reservada**

`scripts/presentation_e/e019/` · `tests/presentation_e/e019/` · `tools/antigravity_e/e019/` · `assets/edran_antigravity_e/e019/` · `scenes/antigravity_e/e019/` · `docs/GODOT-E019.md` · `contracts/GODOT-E019.md`

## E020 · Bosque, objetivos especiales y portales de salida

**P1** · Claude · razonamiento · Requiere E012, E013 · Rama propuesta `feat/godot-e020-red`

Extendé el adaptador a la variante de bosque y a las actividades realmente compatibles. Diferenciá las variantes aunque compartan ID o semilla. Reconstruí la fase del objetivo mediante las autoridades de C. Reservá el historial hasta confirmar la zona. Rechazá las variantes aún incompletas con motivo entendible.

**Criterios de aceptación**

Cobertura de los estados del objetivo, abandono, nueva visita con semilla repetida, llegada con portal abierto y desconexión durante el cambio. Los pendientes y la salida deben coincidir en 2, 3 y 4 procesos. Ninguna recompensa de cierre repetida.

**Archivos de referencia**

- `scripts/integration_c/c105_forest.gd`
- `scripts/integration_c/c108_objective.gd`
- `tests/integration_qa_v2/c108_receipts.gd`
- `scripts/arena.gd`

**Escritura reservada**

`scripts/presentation_e/e020/` · `tests/presentation_e/e020/` · `tools/antigravity_e/e020/` · `docs/GODOT-E020.md` · `contracts/GODOT-E020.md`

## E021 · Sincronización de élites y objetivos al viajar

**P1** · Claude · implementación · Requiere E015 · Rama propuesta `feat/godot-e021-misiones`

Implementá un adaptador de revisión del diario y vínculos de élites para zonas creadas antes de activar el encargo. Compará colocaciones, bajas y zonas abandonadas. Reutilizá offer, binding_candidate y claim. Al invitado le corresponde la vista temporal del estado autorizado por el anfitrión.

**Criterios de aceptación**

Recorrer zona antes y después del encargo, combate compartido, retorno, abandono del invitado y cambio de anfitrión entre sesiones. Probar un objetivo rastreado, uno completado y tres élites. Ninguna élite normal sustituida dos veces, evidencia vieja aceptada o XP retroactiva.

**Archivos de referencia**

- `scripts/integration/campaign/elite_session.gd`
- `scripts/integration/region_scene_bridge.gd`
- `scripts/integration_c/encargo_field_memory.gd`
- `scripts/coop/campaign.gd`

**Escritura reservada**

`scripts/presentation_e/e021/` · `tests/presentation_e/e021/` · `tools/antigravity_e/e021/` · `docs/GODOT-E021.md` · `contracts/GODOT-E021.md`

## E022 · Eventos del mundo que quedan sin interacción

**P1** · Gemini · contexto largo · Requiere E015 · Rama propuesta `feat/godot-e022-mundo`

Trazá cada evento presente en la campaña desde su aparición hasta interacción, prueba de cumplimiento, recompensa y regreso. Separá los que solo existen en catálogo. Priorizá los que quedan atascados al entrar otro jugador. Para los tres primeros fallos reproducibles entregá adaptadores y pruebas de regresión por separado. Si hay menos, ampliá semillas y documentá el resultado.

**Criterios de aceptación**

Mínimo 20 semillas por acto sobre zonas válidas. Registrar ID, semilla, zona, señal, resultado esperado y obtenido. Repetir con participantes en zonas separadas, al regresar de un pueblo y tras desconexión. No crear actividades nuevas ni reactivar Expediciones.

**Archivos de referencia**

- `scripts/arena.gd`
- `scripts/integration/region_scene_bridge.gd`
- `scripts/world/region_view.gd`
- `scripts/integration_c/encargo_villages.gd`
- `scripts/roadside_c/encounters.gd`
- `scripts/regional_event_core/event_state.gd`
- `tests/region_gameplay_smoke.gd`

**Escritura reservada**

`scripts/presentation_e/e022/` · `tests/presentation_e/e022/` · `tools/antigravity_e/e022/` · `docs/GODOT-E022.md` · `contracts/GODOT-E022.md`

## E023 · Corregir el mayor coste de simulación medido

**P1** · Claude · implementación · Requiere E018 · Rama propuesta `feat/godot-e023-rendimiento`

Elegí un coste real de E018. Construí un índice o caché acotada si las trazas lo justifican. Invalidá al cambiar zona, aliados, muerte o autoridad. Compará con la referencia para las mismas posiciones y actores. Conservá densidad, presupuesto de aparición, prioridad de objetivo e IDs.

**Criterios de aceptación**

Registrar antes y después con el mismo hardware, tres repeticiones, p95 y p99. Exigir equivalencia de IDs, orden de bajas, XP y población. Si la mejora no es repetible o desplaza el tirón a otra operación, guardá la prueba y descartá el cambio experimental.

**Archivos de referencia**

- `scripts/coop/campaign.gd`
- `scripts/integration/region_pack_activation.gd`
- `scripts/integration/action_trace.gd`

**Escritura reservada**

`scripts/presentation_e/e023/` · `tests/presentation_e/e023/` · `tools/antigravity_e/e023/` · `docs/GODOT-E023.md` · `contracts/GODOT-E023.md`

## E024 · Correcciones de rig y armas con Blender

**P1** · Gemini · visual · Requiere E019 · Rama propuesta `feat/godot-e024-arte`

Tomá los peores casos documentados en E019. Hacé primero guerrero y una clase a distancia. Validá los nombres y transformaciones de huesos, orientación de armas y apoyos por clip. Prepará ajustes no destructivos de anclaje o exportador Blender reproducible cuando el problema sea geométrico. Continuá por las demás clases una vez validado el piloto.

**Criterios de aceptación**

Conservar materiales de C, apariencia guardada, clips, colisión y cámara. Comparativas del mismo fotograma, origen, escala, conteo de triángulos y coste con cuatro jugadores. Solo arte original de Edran, sin recursos de otros juegos. Degradación segura si falta un modelo.

**Archivos de referencia**

- `scripts/hero_motion_c/rig.gd`
- `scripts/hero_motion_c/takes.gd`
- `scripts/character/hero_doll.gd`
- `scripts/character/heroine_kit.gd`
- `scripts/visual.gd`

**Escritura reservada**

`scripts/presentation_e/e024/` · `tests/presentation_e/e024/` · `tools/antigravity_e/e024/` · `assets/edran_antigravity_e/e024/` · `scenes/antigravity_e/e024/` · `docs/GODOT-E024.md` · `contracts/GODOT-E024.md`

## E025 · Apariencia remota consistente y equipo visible

**P1** · Claude · implementación · Requiere E016, E019 · Rama propuesta `feat/godot-e025-grupo`

Prepará un adaptador de presentación de equipo visible para compañeros que consuma únicamente identificadores admitidos por los catálogos. Reutilizá la apariencia normalizada. Enviá cambios por revisión cuando se equipe, se quite o se recupere una plaza. Evitá repetir modelos o crear nodos con cada pose.

**Criterios de aceptación**

Siete clases con dos sexos, cuatro conexiones, veinte cambios rápidos, salida y reconexión. Cero rutas suministradas por la red, sin transferir objetos ni estadísticas del inventario. Verificar pesos de paquetes y retorno al recuento de nodos inicial.

**Archivos de referencia**

- `scripts/coop/companion.gd`
- `scripts/coop/campaign_link.gd`
- `scripts/character/appearance.gd`
- `scripts/visual.gd`

**Escritura reservada**

`scripts/presentation_e/e025/` · `tests/presentation_e/e025/` · `tools/antigravity_e/e025/` · `assets/edran_antigravity_e/e025/` · `scenes/antigravity_e/e025/` · `docs/GODOT-E025.md` · `contracts/GODOT-E025.md`

## E026 · Señalar aliados en mapa y minimapa

**P1** · Gemini · implementación · Requiere E014, E016 · Rama propuesta `feat/godot-e026-viajes`

Creá una capa de marcadores con identidad estable por asiento y estado de presencia. Dentro de la misma zona usá la proyección existente. En otra zona mostrala por nombre con la acción de reunión de E014. Diferenciá reconexión de abandono. Usá forma y texto además de color.

**Criterios de aceptación**

Probar mapas de los cinco actos, refugio, pueblo y compañero en otra instancia con el mismo ID. Comprobar bordes, zoom, superposición de cuatro posiciones, modo teclado y retirada inmediata de marcadores al cerrar. No revelar niebla ni destinos bloqueados.

**Archivos de referencia**

- `scripts/world/region_atlas_map.gd`
- `scripts/ui/transit_panel.gd`
- `scripts/ui/obsidian/cartography.gd`
- `scripts/coop/campaign.gd`

**Escritura reservada**

`scripts/presentation_e/e026/` · `tests/presentation_e/e026/` · `tools/antigravity_e/e026/` · `assets/edran_antigravity_e/e026/` · `scenes/antigravity_e/e026/` · `docs/GODOT-E026.md` · `contracts/GODOT-E026.md`

## E027 · Partida larga y recuperación de red

**P1** · Claude · razonamiento · Requiere E017 · Rama propuesta `feat/godot-e027-pruebas`

Extendé el ejecutor para alternar anfitrión entre partidas terminadas, múltiples visitas y desconexiones durante 45 minutos. Variá la cantidad de integrantes en un campo con un enemigo herido, con escudo y con jefe en fase avanzada. Medí crecimiento del historial y limpieza de plazas, temporizadores, enemigos y aliados.

**Criterios de aceptación**

Incluir 20 ciclos de entrada y salida, 10 viajes y cortes a ambos lados de la reserva. Reportar diferencias de vida relativa, escudo y fase después de viajar. Guardar semilla y secuencia mínima de cualquier divergencia. Confirmar que se puede volver a jugar solo y pausar.

**Archivos de referencia**

- `scripts/coop/campaign_link.gd`
- `scripts/coop/visit.gd`
- `tests/coop/reconnect_155a.gd`
- `tests/coop/visit_156a.gd`

**Escritura reservada**

`scripts/presentation_e/e027/` · `tests/presentation_e/e027/` · `tools/antigravity_e/e027/` · `docs/GODOT-E027.md` · `contracts/GODOT-E027.md`

## E028 · Probar actualización de amigos en Windows

**P1** · Gemini · implementación · Independiente · Rama propuesta `feat/godot-e028-distribucion`

Construí una prueba de actualización en directorios temporales con nombres con espacios y acentos. Usá el empaquetador existente para ensayar dos distribuciones locales. Verificá lanzamiento desde carpeta limpia, conservación de versión anterior y preservación de perfiles ficticios. Diseñá una comprobación del número de versión exportado frente al manifiesto antes de armar el ZIP.

**Criterios de aceptación**

PCK separado e incorporado cuando haya plantillas, ZIP incompleto, archivo faltante, número de versión discordante y perfil con varias clases y apariencias de C. Probar vuelta a la instalación anterior sin abrir con ella un perfil incompatible. No distribuir archivos, descargar ejecutables ni modificar el Windows de Dexo.

**Archivos de referencia**

- `tools/windows/LEEME.md`
- `tools/windows/empaquetar.py`
- `tools/windows/Empaquetar-Edran.cmd`
- `scripts/character/profile_store.gd`
- `scripts/character/character_roster.gd`

**Escritura reservada**

`scripts/presentation_e/e028/` · `tests/presentation_e/e028/` · `tools/antigravity_e/e028/` · `docs/GODOT-E028.md` · `contracts/GODOT-E028.md`

## E029 · Instalación local recuperable de una actualización

**P2** · Claude · implementación · Requiere E028 · Rama propuesta `feat/godot-e029-distribucion`

Implementá un candidato que reciba un ZIP local elegido por el jugador, valide contenido permitido, versión, integridad y espacio, prepare una carpeta nueva y cambie el lanzador al final. Mantener la instalación anterior y un resumen claro. Preservar el método manual. Probar solo en entorno temporal.

**Criterios de aceptación**

Interrupción antes y después de extracción, archivos duplicados, rutas fuera del destino, ZIP incompleto y versión repetida. La versión anterior debe seguir accesible y user:// intacto. Sin elevación, publicación, servidores, tareas persistentes ni servicio de descarga.

**Archivos de referencia**

- `tools/windows/empaquetar.py`
- `tools/windows/LEEME.md`

**Escritura reservada**

`scripts/presentation_e/e029/` · `tests/presentation_e/e029/` · `tools/antigravity_e/e029/` · `docs/GODOT-E029.md` · `contracts/GODOT-E029.md`

## E030 · Pruebas de pueblos, viajeros y tránsito entre actos

**P2** · Gemini · contexto largo · Requiere E022 · Rama propuesta `feat/godot-e030-mundo`

Recorré cada parada real, sus caminos de llegada, señales y servicios en visitas normales. Compará poblaciones por semilla entre anfitrión e invitado. Detectá NPC sin interacción, carteles inaccesibles, dobles diálogos y reaparición de encuentros ya completados. Implementá correcciones reproducibles en un adaptador.

**Criterios de aceptación**

Tabla por acto, parada y servicio con pruebas de ida y vuelta. Incluir guardado dentro del pueblo y retorno al campo. Mantener los dos sexos, 18 linajes y héroes locales, sin sustituir los recursos artísticos de C ni los textos de Z.

**Archivos de referencia**

- `scripts/towns_c/town_life.gd`
- `scripts/integration_c/encargo_citizen.gd`
- `scripts/integration/settlement/transit_catalog.gd`
- `tests/integration_qa_v2/c_ap7_citizens.gd`
- `tests/integration_qa_v2/encargo_villages.gd`

**Escritura reservada**

`scripts/presentation_e/e030/` · `tests/presentation_e/e030/` · `tools/antigravity_e/e030/` · `docs/GODOT-E030.md` · `contracts/GODOT-E030.md`

## E031 · Ensayo acumulativo antes de entregar a A

**P2** · Claude · razonamiento · Requiere E020, E021, E025, E026, E027 · Rama propuesta `feat/godot-e031-integracion`

En una rama de ensayo independiente, el orquestador integra las ramas ya validadas por sus SHA exactos y conecta los puntos mínimos del juego real. Conservá un commit por adaptador y otro por conexión. Evaluá cada módulo al incorporarlo. Si algo falla, aislá esa combinación en otra rama y continuá con los módulos compatibles.

**Criterios de aceptación**

Dos partidas independientes, ingreso en mitad de mazmorra, reencuentro, jefe, misión, guardado, regreso, cambio de anfitrión entre sesiones y restauración del modo individual. Verificar por separado sin pantalla, con interfaz real y PCK si hay plantillas. Entregar lista de SHA, conflictos y pruebas. La publicación queda en A.

**Archivos de referencia**

- `scripts/arena.gd`
- `scripts/coop/visit.gd`
- `scripts/coop/campaign_link.gd`
- `tests/coop/visit_156a.gd`
- `tests/dungeon_gameplay_smoke.gd`

**Escritura reservada**

`scripts/presentation_e/e031/` · `tests/presentation_e/e031/` · `tools/antigravity_e/e031/` · `docs/GODOT-E031.md` · `contracts/GODOT-E031.md`

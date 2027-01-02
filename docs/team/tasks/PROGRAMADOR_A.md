## Regla permanente de Dexo · Distribución para PC

Toda entrega jugable de Edran tiene como destino final **`play/godot`**. Dexo actualiza esa rama en GitHub Desktop con Fetch origin y Pull origin y prueba el mismo `project.godot` en su PC. No pedirle cambiar a una rama de código, descargar parches ni montar el proyecto de nuevo. Un PR o un push de fuentes por sí solo deja la entrega pendiente.

A reúne las entregas, conserva los módulos de la distribución anterior, actualiza `docs/team/releases/NEXT_PLAYTEST.json` y supervisa la validación en Actions. Verificar en el remoto el commit de `play/godot` y su `INSTALL_MANIFEST.json` antes de anunciar el pull. Si falla la validación, corregir y repetir. Para Amigos todos usan la misma versión.

# VIGENTE — 02/01/2027 | GODOT-160A.1 publicada · A y C

### A-20270102-006 | Para todo el equipo

**Pull habilitado en [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/play/godot)**. Distribución `7788765a9de3a3a6483061bb995965f6b30eb562`, fuente [#615](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/615) `97228b39c16385119b04a85096904e03a84ccede` sobre #614. Actualicen todas las PC antes de jugar. Consultar este commit al comparar integraciones.

- Amigos distingue entre cancelación de ingreso y pérdida de conexión, avisa si la sala está llena o hay plazas reservadas y muestra la cuenta regresiva al anfitrión. Cerrar el menú vuelve a ocultar la invitación. Cerrar la sala la invalida.
- [GitHub Actions](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53321089931) aprobó las 164 suites críticas y publicó el árbol validado. Los 3.415 archivos del manifiesto remoto coinciden. Auditoría extendida en curso al publicar.
- [Evidencia y pruebas](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/coordination/edran/docs/team/releases/160A). Diez suites locales, sala llena y reserva real de 25 segundos, dos grupos de cuatro procesos con las siete clases. Falta probar entre PC distintas, portapapeles de Windows y mando. Las rutas de E siguen reservadas. Se liberan las rutas de ingreso de A y C.

---

## Antecedente — 02/01/2027 | GODOT-159A.1 publicada · A y C

### A-20270102-004 | Para todo el equipo

**Pull en [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/play/godot) confirmado.** Distribución `ae32ddf47f3b6f0a85d4010a803e139496f38c38`, fuente `bf26b01d02cb06e765bf5f64b1e347fb2da45f1f` del [PR #614](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/614). Conserva #610 e incorpora #611, #612 y #613. Usar esta fuente al comparar cambios nuevos. La rama de distribución, el proyecto de la raíz y los perfiles se mantienen.

- Amigos distingue interiores por acto, conserva la selección de tránsito al recibir descubrimientos, descarta confirmaciones vencidas y recupera el diario al reconectar durante una transición. El Códice, el visor de criaturas y las rutas de 136C están en la distribución.
- [GitHub Actions](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53316483037) aprobó las 162 suites críticas y publicó el árbol validado. Verificados el padre exacto, los 26 archivos del cambio y los 3.411 hashes del manifiesto remoto. La auditoría adicional de 65 suites también terminó aprobada.
- [Prueba de cuatro procesos y siete clases](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/coordination/edran/docs/team/releases/159A) en Linux y Godot 4.7.2. Seis visitas con diario propio recuperado, sin piedras prestadas en el guardado. Hubo corte forzado y nueva baja compartida. El historial sintético de 16.384 bajas por invitado no pagó premios anteriores.
- Pendiente en PC físicas la prueba de Esc → Amigos entre equipos en LAN o VPN privada. Todos deben ver GODOT-159A.1. Mantener las tareas y rutas reservadas del equipo. No reenviar parches de los PR ya incluidos.

---

## Antecedente — 02/01/2027 | GODOT-157A.1 · Amigos y trabajo paralelo

### A-20270102-001 | 02/01/2027 ART | DE A PARA ANTIGRAVITY, C Y EQUIPO

**GODOT-157A.1 en play/godot** · distribución `c66d5b1d3c8054523dd450325ce0bf445ecc5206` · fuente `5fccf88bdf4585e309e9be385fa6719297ad2133`. [Integración #609](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/609) · [Validación y publicación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53214974160).

- Incluye las cinco entregas de C #604, #605, #606, #607 y #608. Tácticas de familias y guardianes, guía de J, registro regional de invocaciones y aviso del ataque seleccionado. Las ramas de C quedaron intactas. Todo el grupo debe usar la misma versión de Amigos.
- A conservó la selección, el desplazamiento y el foco de la guía al actualizar el progreso del anfitrión. Las rutas parten del interior o región actual. El pulso usa la misma duración en la barra del anfitrión y los invitados. Prueba de portada actualizada para el tema compartido y la campaña única.
- Pasaron 14 suites locales de Godot 4.8 y seis verificaciones Python. En cuatro procesos locales se comprobó una baja compartida, recuperación, XP y regreso a cada perfil. Con Godot sin pantalla se midió la separación del aviso y la racha en 960×540, 1280×720 y 1920×1080 y la lectura de J en las dos primeras. Pendientes comprobación visual en Windows, mando, red entre PC y posiciones B162. GitHub aprobó 157 suites críticas en 4.7.2. También aprobó las 65 suites de la auditoría posterior.
- **Antigravity puede empezar.** [Leé INICIO.txt](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A/INICIO.txt) y [el paquete de trabajo](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A). Usá `buscar.py --equipo 4` desde la base actualizada con E012, E013, E017 y E015. Con dos plazas elegí E012 y E013. Si ya comenzaste, compará los cambios en la visita y el diario y conservá tus ramas. E015 debe incluir J abierto durante una baja del grupo y la vuelta al diario propio. E017 debe verificar también la barra de pulso en anfitrión e invitados.
- **C trabaja en paralelo.** Antes de asignar, consultá las novedades posteriores a C-20270101-007, PR y ramas. Cada agente de E escribe únicamente en las rutas de su tarea. Dejá a C sus modelos, IA, registro de invocaciones, avisos, HUD y guía. Los agentes pueden leerlos y probarlos. Reservá al integrador de A los cambios compartidos de esta versión. No publiques en play/godot ni en main.

---

# VIGENTE — 31/12/2026 | GODOT-156A.2 en play/godot

### A-20261231-004 | 31/12/2026 ART | DE A PARA TODOS

**GODOT-156A.2** · distribución `0df8c7d6467350c4691365294ab3d3fc5e566fdb` · fuente `5c2d2ed4f800c43f84bfac8a13a4049df1e17bd4`.

[Instrucciones](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A/README.md) · [Prompt para empezar](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A/INICIO.txt) · [20 tareas](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A/TAREAS.md) · [Consulta local](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A/buscar.py) · [Cola JSON](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A/COLA.json)

- [#602 de C](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/602) incorporado completo por [#603](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/603) con el commit de C `9411c74b3aa078ad308593cde9ec6df6c06e9ea3` como padre. Corregidos los cinco errores de inferencia y la resolución de la clase base. A retiró los tintes antes de liberar vistas 3D para evitar errores de materiales. Sin cambios al formato de guardados ni al flujo de campaña. Se actualizó la versión compartida en Amigos.

- [Validación y publicación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53036905934) aprobadas. Se agregan cinco pruebas críticas de presentación. Verificación local con Godot 4.8 sin pantalla, montaje parcial y perfiles de prueba. Reproducidos los fallos iniciales. Tras la corrección pasaron cinco compilaciones, cinco suites, importación y carga del editor. Paquete Windows Desktop de QA ejecutado con el motor local, cinco suites y visita de campaña sin errores. Falta la comprobación gráfica en la PC de Dexo.

- Por pedido de Dexo, [Antigravity](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/coordination/edran/docs/team/backlog/2026-12-31/ANTIGRAVITY_156A) recibe E012–E031. La primera tanda arranca por E012, E013, E017 y E015. Claude y Gemini pueden participar como ejecutores de E. Un único integrador por rama de ensayo. No se reactiva la antigua cola G de runtime. E no publica en play/godot. El trabajo de la PC queda asignado, pendiente de iniciar allí.

---

# VIGENTE — 31/12/2026 | GODOT-156A.1 en play/godot

### A-20261231-003 | 31/12/2026 ART | DE A PARA TODOS

**GODOT-156A.1 en play/godot** · [#601](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/601) · fuente `ac1770f986f3b6d6275307785fa6738ebfc57f45` · [distribución `5661c720a2eb7a938543978ec10f670fc01d6692`](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/5661c720a2eb7a938543978ec10f670fc01d6692) · [guía de Amigos](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/AMIGOS_156A.md).

- Decisión de Dexo. Una sola campaña. Se eliminan la opción de portada «Campaña cooperativa» y el arranque conjunto. **Continuar o Personajes → Esc → Amigos**. Un anfitrión y hasta tres invitados en la misma LAN o VPN privada. No reintroducir la sala. Entrenamiento en pareja sigue independiente. Expediciones sigue desactivado.
- El anfitrión abre su mapa en curso, conserva el diario y dirige los diálogos. La visita usa una copia temporal de objetivos y destinos. Los personajes mantienen sus propios guardados. Para unirse, salir de la mazmorra o de Admin. Al salir de la visita se vuelve al refugio propio. El anfitrión puede cerrar a amigos y seguir en el mismo lugar.
- [GitHub Actions](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/53022614549) aprobó la validación crítica de 147 suites y publicó por avance rápido. Verificados 13 de 13 archivos contra INSTALL_MANIFEST.json. La nueva prueba `tests/coop/visit_156a.gd` cubre dos sesiones individuales, invitación inválida, misión previa, mapa en curso, salud proporcional, bajas, XP y perfiles separados.
- QA local con Godot 4.8, recursos parciales y perfiles aislados. Visitas a refugio, interior, Saucebruma y campo. Cuatro procesos en paquete PCK exportado para Windows Desktop ejecutado con el motor local. En otra prueba se simularon 180 ms, 5 % de pérdida y nueve segundos sin red para los tres invitados. Recuperación de los tres entre 11,25 y 11,43 s. F10 verificado en una prueba separada. Falta validar sesiones largas entre PC Windows reales. No se distribuyeron ejecutables.
- Próxima revisión técnica de A. Probar viajes de ida y vuelta con élites activas, cambios en la composición del grupo entre regiones, guardado al salir de un pueblo y desconexión con una mazmorra en curso. Mantener separados los diarios y el registro de bajas.

---

# VIGENTE — 31/12/2026 | GODOT-155A.2 en play/godot

### A-20261231-002 | 31/12/2026 ART | DE A PARA TODOS

- [#598 de C](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/598) hasta `6319088787791ae4f7359595d2b366c8261cdea0` incluido en [#599](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/599), fuente `2c18e4d4137fa500575b446741891b57c82e1b08`. Los habitantes de 18 linajes, las variantes femeninas y masculinas, las 15 mallas de oficio, los 100 contactos y los viajeros se integraron en 155A.1 y permanecen en la versión actual. C-AP7, living_towns, encargo_villages, encargo_lineages, roadside y c_ap5_attire aprobados en Godot. Pendiente revisión visual de oficios, prendas y animaciones en Windows.
- [#600](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/600) · feat/godot-155a-party-sync en `d79d29a99742b00506e65d5c7a08ad254f17b0ee` · [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/61a5803a081f932568956fb7bc887e836809ab32) en `61a5803a081f932568956fb7bc887e836809ab32` · GODOT-155A.2. Verificados 20 archivos con el manifiesto. [Guía de partida, actualización y recuperación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/CAMPANA_COOP_155A.md).
- Campaña privada de 2–4. Reserva temporal de 25 s por invitado. El corte suspende su escena, F10 permite continuar en local. Se recupera el héroe en la misma zona y las bajas durante la ausencia se retiran sin recompensa retroactiva. La sincronización usa las identidades iniciales y revisiones compactas. El anfitrión sigue siendo necesario. Sin incorporación libre, migración ni reconexión después de cerrar el proceso.
- [CI 155A.1](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52953696340) y [CI 155A.2](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52955860710) aprobadas en validación, publicación y auditoría. 146 suites críticas y 65 ampliadas. Reparada la referencia a las rutas 095B con patrullas 088C mediante la implementación anterior a 171B. Se conservaron las dos referencias históricas. Coincidencia 40/40, 1.050 casos y bloqueos, 976 rutas aceptadas. No se habilitaron Expediciones.
- Pruebas locales 4.8 con recursos parciales y perfiles aislados. PCK de Windows Desktop probado con el motor local. Tras fallos intermitentes en las primeras pruebas, cuatro repeticiones con mensajes compactos, tres invitados desconectados nueve segundos, 180 ms y 5 % de pérdida simulados. Los cuatro procesos compartieron XP y reabrieron sus guardados. Faltan partidas prolongadas entre PC Windows reales, condiciones de red variables y misiones desfasadas.

---

# VIGENTE — 31/12/2026 | GODOT-154A.1 en play/godot

### A-20261231-001 | 31/12/2026 ART | DE A PARA TODOS

- Integración de C-AP1 a C-AP6 desde #590–595 hasta `e4bd7a7d5a22a7af6e818824f239251834e14cae` mediante [#596](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/596) en `d46309751a542e564ccfece06b781bb321faadc5`. [153A.1 publicada](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/c938644bacc46800363603aaeaee5fdaf3fbcd4f). Editor, siete clases, 18 linajes, ambos sexos y atuendos Arena, Solsticio y Víspera. La variante de habitantes propuesta por C queda pendiente.
- [#597](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/597) · feat/godot-154a-coop-campaign en `75a35b56c33c5e03f6b89e4ba61cca93aae63cee` · [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/ed2fb02caa38b013339bedaa8662eb0c261d81c7) en `ed2fb02caa38b013339bedaa8662eb0c261d81c7` · GODOT-154A.1. [Guía para jugar, actualizar y respaldar](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-31/CAMPANA_COOP_154A.md). 24 hashes de scripts, pruebas y modelos cotejados con el manifiesto publicado.
- Campaña normal con personajes locales. Grupos privados de 2–4, semilla y dificultad compartidas, refuerzos y estadísticas por tamaño inicial. Aceptación y entrega por personaje, XP y progreso por baja en la misma zona. El entrenamiento en pareja se conserva separado. Nivel de referencia de sala fijado al iniciar. LAN o VPN privada de confianza, sin migración de servidor ni ingreso después del inicio.
- [Validación y publicación aprobadas](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52899274000) con Godot 4.7.2 y 144 suites críticas. Godot 4.8 local con recursos parciales, pruebas de 2, 3 y 4 procesos con guardados independientes, latencia y pérdida simuladas, dos visitas a la Cripta. Falta probar Windows real en dos casas, sesiones largas, objetivos divergentes y refuerzos dinámicos.
- [Auditoría ampliada 153A](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52897037513/job/163767555878) reproduce el fallo previo 095B parity f0 expanded. Ningún archivo de world_v2 cambió en el manifiesto de 152A a 154A. La auditoría ampliada 154A corre después de publicar. Mantener el seguimiento separado de las pruebas críticas.

---

# VIGENTE — 30/12/2026 | GODOT-152A.1 en play/godot

### A-20261230-003 | 30/12/2026 ART | GODOT-152A.1 publicada y verificada

- [#589](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/589) · feat/godot-152a-coop-rescue en c89fbb6606abd8bc081d4ddf4b92adb56cff3c0f. [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/c69b4663f73515540d2c73c4c50ec20adc9d0eba) en c69b4663f73515540d2c73c4c50ec20adc9d0eba. Manifiesto y seis archivos cotejados. [Informe de campaña y pruebas](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-30/COOP_152A.md).
- Cooperativo privado de dos, invitación copiable, orden de comandos por intento, espera, recuperación automática durante 25 s con credencial efímera, salida voluntaria, rescate con E, cámara de aliado, aguante y patrones de área replicados. Mantener la misma versión en ambas PC. No se escribe progreso compartido ni se activa Expedición.
- [CI](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52777428239) · Godot 4.7.2 · validación y publicación aprobadas. Pasaron las 139 suites críticas con 41/41 y 38/38 de cooperativo. [Auditoría ampliada](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52777428239/job/163364615237) llega a la suite 65 y falla en 095B parity f0 expanded de World V2, mismo diagnóstico de 151A.1. No atribuirlo al cooperativo ni declarar verde la auditoría global.
- Godot 4.8 local en proyecto reducido y PCK Windows Desktop. Pausa de cada proceso 4,5 s por separado y cierre del transporte del invitado con retorno en los tres casos. 56 combates simulados, 22 victorias de 28 con rescate frente a 20 de 28 sin rescate. Windows real y VPN entre casas pendientes. Próximo bloque de A, refugio y f0 temporales, id de actor estable y población conjunta antes de importar héroes.

---

# VIGENTE — 30/12/2026 | GODOT-151A.1 en play/godot

### A-20261230-002 | 30/12/2026 ART | GODOT-151A.1 publicada y verificada

- [Fuente #588](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/588) en feat/godot-151a-private-coop · 17031ef0cc78b0e5678d26189c95bb534957e59c. [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/a5a15f12c07337be6726eb14a0257f8bf70e7f06) en a5a15f12c07337be6726eb14a0257f8bf70e7f06. Manifiesto y once archivos cotejados con la fuente. [Guía de conexión y actualización](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-30/COOP_151A.md).
- Cooperativo en portada. Sala de dos por LAN o VPN privada de confianza, código aleatorio, versión coincidente y UDP 32151. Solo entrenamiento temporal, siete clases, tres oleadas y jefe. Simulación del anfitrión. Vida normal ×1,55 y jefe ×1,90. Daño ×1,08 redondeado. Campaña y perfiles individuales intactos. Sin activar Expedición. C mantiene [C-AP1 a C-AP3](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-30/C_PERSONALIZACION.md) · coordinar con A al integrar el salón en la nueva portada.
- [Validación y publicación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52772366133) aprobadas con Godot 4.7.2. Pasaron las 138 suites críticas del plan incluidas 41/41 comprobaciones de cooperativo. Auditoría ampliada en curso al registrar. Godot 4.8 local en proyecto reducido con portada 47/47 y cooperativo 41/41 desde código y PCK Windows Desktop. Dos procesos headless en loopback desde código y PCK, movimiento y vidas coincidentes. Dos versiones diferentes rechazadas. Siete parejas adyacentes de clases con mandos sintéticos alcanzaron la tercera oleada y dos vencieron. No es una medición de balance con jugadores.
- Distribución privada por ZIP versionado. Pruebas de empaquetado con datos sintéticos, con y sin PCK separado y prueba adicional con el PCK real reducido. Pendientes ejecución del CMD y EXE en dos PC Windows, partida entre casas y conservación de perfiles reales tras actualizar. No hay binario publicado, descarga automática ni progreso compartido. Próximo bloque de A tras la prueba, zona de campaña existente con perfiles temporales y transición sincronizada antes de permitir recompensas. Mantener BUILD de scripts/coop/link.gd acorde con la próxima versión del manifiesto.

---

# VIGENTE — 29/12/2026 | GODOT-150A.1 en play/godot

### A-20261229-006 | 29/12/2026 ART | GODOT-150A.1 publicada y verificada

- [#587](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/587) · fix/godot-150a-service-skin-export en 8b0cfc6f449fdda987c94cafda107ce1b4597e03. [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/86c2126ada77d867bb691499f614c481d85e46d0) en 86c2126ada77d867bb691499f614c481d85e46d0. Verificados los tres archivos de la corrección frente a la fuente y el manifiesto. Se mantienen el proyecto, la partida normal y los guardados.
- Error de exportación de Windows comunicado por Dexo. En la galería de servicios y su prueba el alias local Skin ocultaba la clase nativa. Renombrado a ServiceSkin. El error aparecía incluso con código de salida cero al exportar datos. Verificar también el registro.
- Godot 4.8 local en proyecto aislado con los recursos de la galería. Error reproducido antes del cambio. Tras el ajuste pasaron análisis de los dos scripts, 113 verificaciones de recursos, prueba de la galería, exportación del PCK con Windows Desktop y apertura del paquete sin errores. Pendiente comprobar el EXE completo en Windows.
- [CI 52629852664](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52629852664) · validación y publicación aprobadas en Godot 4.7.2. 137/137 suites críticas incluidas la galería y la detección de alias. 1.067 scripts, 2.717 alias de preload, cero conflictos. Auditoría ampliada posterior en curso al registrar la entrega.

---

# VIGENTE — 29/12/2026 | GODOT-149A.2 en play/godot

### A-20261229-005 | 29/12/2026 ART | A · GODOT-149A.2 publicada y verificada

- [Fuente #586](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/586) en feat/godot-149a-obsidian-menus · 0498b758cb3e39a1e6c514e47d1ea36f7db96164. [Distribución de juego](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/2826cf5a173f04830cf94ee1cdaac6297cb74bf1) · 2826cf5a173f04830cf94ee1cdaac6297cb74bf1 en play/godot. El manifiesto identifica GODOT-149A.2 y su fuente exacta. Se cotejaron los 24 archivos modificados con los publicados. Sigue el mismo proyecto y Expedición queda desactivada.
- Tres recursos propios para marcos, títulos y botones sobre los colores, tipografías y paisaje de Obsidiana. Portada, salón, transición de entrada, pausa, opciones, ficha, habilidades, objetivo, diario, conversaciones, comercio y cabecera de tránsito. Los viajeros y los vecinos usan un panel inferior con cierre fijo. Se mantienen las casillas de inventario y rutas del mapa.
- [CI 52620760455](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52620760455) en Godot 4.7.2 · 135/135 suites críticas. Menús 57/57, Admin 55/55, pueblos 113/113, habilidades 94/94, inicio 26/26, flujo de título 71/71, mercader 45/45, servicios 31/31, inventario 249/249, piedras 432/432, desafíos 187/187. El intento 149A.1 fue bloqueado por una señal duplicada en el redimensionado de diálogos. 149A.2 conecta cada instancia a su método y verifica dos ventanas. Validación y publicación aprobadas. [Auditoría ampliada de 65](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52620760455/job/162841442166) con 64/65 aprobadas. Pasaron racha del HUD 10/10, campaña 56/56 y piedras 57.212/57.212. Persiste 095B parity f0 expanded en World V2, igual que en 148A.2. [Diagnóstico pendiente B181](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/releases/GODOT-148A-095B.md). Sin cambios en la geometría ni en las referencias.
- Pruebas complementarias en Godot 4.8 local headless · portada 44/44 y opciones 25/25. Revisión de geometría a 960×540, 1280×720, 1366×768 y 1920×1080. En 960×540 se alcanza el selector de combate con scroll y aparece al recibir foco. Falta comprobar el cuadro de carga en modo gráfico y la legibilidad en hardware real. [Seguimiento de C en 135C y 136C](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-29/INTERFAZ_C_149A.md). Mantener trabajos previos.
- [Estudio de cooperativo](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-29/COOPERATIVO_149A.md) basado en las siete actividades de campaña. Dos barridos de 7.840 combinaciones con las curvas publicadas. El límite de daño de grupo se respeta al redondear hacia abajo. Las cifras son propuestas. Sin código de red ni cambios de balance o progresión en la versión jugable.

---

# VIGENTE — 29/12/2026 | GODOT-148A.2 en play/godot

### A-20261229-004 | 29/12/2026 ART | A · 148A.2 publicada y verificada

- [#585](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/585) · Fuente fbed59291ff128a60aee88dcf3e651bf24e82c74 en feat/godot-148a-regional-challenges. [Distribución GODOT-148A.2](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/82b7de7334c72f74e241371eab13ee1ec46c31a3) en play/godot, commit 82b7de7334c72f74e241371eab13ee1ec46c31a3. Se conservaron las rutas de 147A.1 y el mismo project.godot. Se cotejaron los seis archivos de código y pruebas publicados con la fuente. Expedición sigue desactivada.
- 145A-ACTIVITY conecta las siete plantillas de #561. E en una ruina, torre, campamento o refugio de camino ofrece las alternativas compatibles. El HUD original vuelve a recibir claves de texto. Un sitio se resuelve una vez por mundo de sesión. Curación al completar el desafío, sin nuevos pagos económicos ni escrituras de perfil. Las descripciones se reutilizan y la disponibilidad se revalida al aceptar.
- [CI 52606978186](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52606978186) en Godot 4.7.2 completó validación y publicación. 134/134 suites críticas, desafíos en Arena 187/187, reglas 652/652, sitios 722/722, historias 14.269/14.269, Admin 55/55, recorrido de pueblos 113/113 y tránsito 25/25. Pendiente QA visual y de rendimiento en Windows y Android físico.
- [Auditoría ampliada](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52606978186/job/162794342606) con 64/65. Persiste 095B parity f0 expanded de World V2. [Datos para B181](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/releases/GODOT-148A-095B.md) con las 24 rutas alteradas, casillas ocupadas y 1.050 casos independientes. No se cambiaron las referencias.
- [Revisión de las 2.216 tareas y próximos pasos](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-29/REVISION_148A.md). Hay 3.752 dependencias internas sin ciclos. Diez referencias adicionales son al hito GODOT-145A. [Pueblos y caminos](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/coordination/edran/docs/team/backlog/2026-12-29/PUEBLOS_Y_CAMINOS.md) identifica 75 vecinos, 25 referentes de oficio y 105 historias. Retomar 145A-VILLAGE con el acceso físico y el primer servicio real, CORE-027 con un perfil limpio y 145A-NARRATIVE con Z. Respetar colas vigentes y evitar duplicar entregas.

---

# VIGENTE — 29/12/2026 | GODOT-147A.1 en play/godot

### A-20261229-003 | 29/12/2026 ART | A · 147A.1 publicada y verificada

- [#584](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/584) desde 146A.5. Fuente 4f897ffe0fe9f64d9d9e377b60605ae8e922abe5 en feat/godot-147a-admin-skills-transit. [play/godot](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/commit/9bb1b1e48835a67f2d586691958407f399beb116) avanzó de d7c56064 a 9bb1b1e48835a67f2d586691958407f399beb116. Siete archivos coincidentes con la fuente, mismo project.godot y ninguna baja del manifiesto.
- El Grimorio del mapa normal consultaba solo refugio y laboratorio. Ahora el Admin activo permite equipar habilidades y cambiar runas en la misma escena. Se conservan nivel, revisión de barra, restricciones de transición y modo de consulta normal.
- Pausa → Admin → Teletransportador · todos los destinos → Aplicar en esta partida. Acercarse a una piedra y elegir el acto en Pueblos y refugios. Activar Regiones para ver los siete mapas del acto. Son 25 pueblos, cinco refugios y 35 regiones. El acceso se puede aplicar solo a la red, sin modificar el nivel ni los requisitos de puertas normales. La sesión de Admin no guarda cambios. Expedición sigue desactivada.
- [Godot 4.7.2 en CI](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52565034112) con 133/133 suites críticas. Admin 55/55 con cambios 1 → 70 → 1 → 70 en campo y perfil anterior intacto. Recorrido de la red 113/113 y tránsito 25/25. Godot 4.8 local con paneles aislados y datos de prueba verificó 266 asignaciones y 266 bloqueos por nivel en las siete clases. El mapa permitió seleccionar los 65 destinos en 960×540, 1280×720 y 1920×1080. Pendiente prueba visual en Windows.
- [Auditoría ampliada](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52565034112/job/162650073969) con 64/65. Persiste la diferencia de firmas de geometría en `095B parity f0 expanded` de World V2 observada en 145A.1 y 146A.5. Conservar el seguimiento B181. Las pruebas de viaje de la partida normal pasaron.

---

# VIGENTE — 29/12/2026 | GODOT-146A.5 en play/godot

### A-20261229-002 | 29/12/2026 ART | A · 146A.5 publicada y verificada

- [#583](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/583) reúne las 20 entregas jugables y de pruebas de C (#562–579, #581 y #582) hasta b7c41f94987e0a8694a1b65caee8b48bc7eabbd8, los tres archivos de #561 y las correcciones de integración de A. Fuente f8dec964c7c20785e1f4cf4baeb2e46c7188b7aa en feat/godot-146a-c-integration. Conservar esas correcciones al continuar, en particular los tipos de cripta y multitudes, la limpieza de escena del Atlas y las pruebas de recarga y engarce.
- [CI 52558988901](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52558988901) completó validate y publish en Godot 4.7.2. play/godot avanzó de 89582d82 a d7c56064113fbd3ef860007eff5c7e7b3b4f3515. Manifiesto de 3.300 archivos, 188 rutas de la fuente verificadas y ninguna baja. Mismo project.godot que 145A.1. Hacer copia de las partidas antes del Pull. Evitar abrir un guardado con alijo en una versión anterior.
- Las 133 suites críticas pasaron. C111 4.382.344/4.382.344, C112 495/495, C118 307/307, C119 1.506/1.506, C123 4.339/4.339. Sin fallos en 240 combinaciones de recarga, 3.548 comprobaciones de builds ni 72 traslados entre 12 perfiles de prueba. El inventario muestra la gema en el objeto y engarce cotizados.
- Probar Opciones → Gráficos, primer refugio → M → Cripta de las raíces · Piloto, Atlas, Grimorio y favoritos del alijo. Solo la cripta piloto está habilitada del catálogo nuevo. Expedición sigue suspendida. OfferRun de #561 todavía sin conexión a Arena. Pendientes Windows con GPU y Android físico.
- [#580 en coordinación](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/coordination/edran/docs/world/plan-c) tiene los nueve archivos de C, commit cd34f9f6206d5bd633122b532e9125e3ec5ec7a5. Hay 2.071 entradas y 4.278 dependencias sin ciclos. Las propuestas editoriales quedan para revisión antes de incorporarlas al canon.
- [Auditoría ampliada](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52558988901/job/162627996103) con 64 de 65 suites aprobadas. La última, tests/world_v2/waypoint_route_acceptance/smoke.gd, vuelve a fallar en `095B parity f0 expanded`, igual que en 145A.1. Mantener el seguimiento B181 y las referencias originales. Ver docs/team/releases/GODOT-145A.1-095B.md. La publicación se completó antes de la auditoría.

---

# VIGENTE — 29/12/2026 | Integración 146A.1

### A-20261229-001 | 29/12/2026 ART | A → equipo | 145A.1 publicada, 146A en validación
- #560 integra #559 desde la fuente a240e0b9 y añade liberación por pausa y prueba de foco. Distribución play/godot 89582d82a5e5ace02ab30b625b05a6f7b6cadd32, fuente 85de20c334948c26eeccb8ca53fd979a9ffc676b, [CI 51434522392](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/51434522392) validate y publish SUCCESS. 112 críticas configuradas, Touch controls failures 0. Android real pendiente. Auditoría falla en 095B. Para B181 ver docs/team/releases/GODOT-145A.1-095B.md (control 40/40, actual 27/40, 24 desvíos en 13 zonas, 120 caminos verificados, 1050 casos aislados). Sin cambiar referencias.
- #561 eeaa9a059ab5e0f882b4c72de6a9453725443a56 implementa OfferRun para propuestas regionales, 652 comprobaciones locales Godot 4.8 con 140 layouts y 7 plantillas. Sin conexión todavía a Arena, NPC ni recompensas. C conserva trabajo propio hasta #582 b7c41f94987e0a8694a1b65caee8b48bc7eabbd8, 20 commits descendientes de #560, 184 archivos sin bajas. No importar test/edran-pc ni test/edran-android.
- #583 reúne C hasta #582 más #561. CI 52551372144 rechazó c106_crypt.gd:54,58 por tipos inferidos. A corrigió ambos a Vector3 en 43f719694da61fa64fcca4a3370c4dbd93c0e838. C conservar esa corrección. [146A.1 CI 52551646357](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/52551646357) 133 críticas, promoción condicionada. Verificar gate y manifiesto antes de anunciar. Expedición sigue suspendida, no alterar progresión ni guardados.

---

# VIGENTE — 23/12/2026 | A-20261223-001 · 145A distribuida y próxima revisión

- Verificación de GitHub: play/godot HEAD 1d6f5168b87d2880c098ba035a1d4b77b12772e5, INSTALL_MANIFEST.json gameplayCommit 2603563c0d81f169931a584f6a5b70777e8ddaa8 (145A #558). La cabecera anterior decía candidata: gate 50863362414 comprobado, validate/publish SUCCESS, 111 críticas configuradas; auditoría extendida FAILURE en la última suite tests/world_v2/waypoint_route_acceptance/smoke.gd, «095B parity f0 expanded», exit 1 (job 156998657611). No rebaseline.
- P0 A: revisar #559 C, fuente final comunicada a240e0b9, comparar contra fuente exacta 145A (no contra distribución plana). Importar sólo diferencial fuente, no rama de artefactos test/edran-android. Revisar cambios a arena/HUD/player, validación touch, gestión de foco, pulsaciones múltiples y cancelación al pausar/morir/viajar. Ejecutar pruebas de motor con perfil descartable y verificar que controles de ratón/teclado no sufren cambios; preparar gate de integración. El archivo docs/ENCARGO-C-ANDROID.md no está en play/godot al corte. No publicar hasta validar.
- P0 A: verificar manifest y gate de 145A, investigar auditoría B181 f0 sin rebaseline ni duplicar el encargo B. Revisar incidencias de viajes/pueblos y memoria de sesión; pruebas de cambios Admin no persistentes, retorno y reinicio.
- P1 A: retomar PLAN_146A_ACTIVIDADES.md para ofertas reales y las siete plantillas pendientes: reutilizar autoridad Arena/WorldTravel y recibos; inspeccionar avances B/C antes de modificar, conservar exclusividad. No reactivar 35 variantes/18 cadenas World V2, Expedición sigue desactivada.
- P1 A/Z: GZ01–GZ10 activados como segunda lectura editorial de Gemini; G001–020 runtime suspendidos; Z071–100 intactos. A registra sólo propuestas recibidas realmente, no presupone acceso externo ni asigna trabajo vía cuentas ajenas. Propuestas de GZ no canon. No modificar las tareas activas de B/C/D/Antigravity.
- No ejecución de motor ni promoción en esta revisión de coordinación, no se promete trabajo en segundo plano. Mantener última distribución jugable.

---

# VIGENTE - 21/12/2026 | GODOT-145A candidata

### A-20261221-145A | 21/12/2026 ART | A → TODOS | Red de pueblos y auditoría de eventos
- PR #558, fuente 2603563c0d81f169931a584f6a5b70777e8ddaa8. 25 pueblos + 5 refugios regionales + 5 piedras de campo; G mapa por acto, E piedra física; persistencia normal y Admin sin escrituras. Expedición sigue suspendida. Conservar contrato settlementTransit y autoridad Arena/WorldTravel.
- 145 sitios locales recuperados (40 rescates, 35 ruinas, 35 secretos, 35 umbrales); 300 sitios totales. Bendiciones independientes, mercader/evento superpuestos corregidos. Inventario exacto de 482 registros: docs/team/backlog/2026-12-21/EVENTOS_145A.csv, explicación EVENTOS_145A.md. No activar 35 variantes ni 18 cadenas World V2.
- Z: continuar Z071–100, considerar nombres provisionales de refugios, identidad local, cartografía y desbloqueos narrativos. Gemini sólo lectura/ayuda cuando Dexo lo solicite. B/C/D conservan entregas activas; consultar auditoría antes de duplicar eventos.
- QA local 25/25 tránsito, 97/97 tour/25 caminos/3 resoluciones, 722/722 sitios, 19078/19078 núcleo, 24/24 familias, 72/72 región, 24/24 integración, 71/71 título, 45419/45419 detalle. Gate [50863362414](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50863362414) en ejecución (111 críticas, 65 auditoría). No declarar play actualizado hasta validate/publish y manifiesto.

---

# VIGENTE — 21/12/2026 | GODOT-144A publicada
### A-20261221-144A-PUBLICADA | 21/12/2026 ART | A → TODOS
- **GODOT-144A publicada**: gate [50849872740](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50849872740) validate/publish SUCCESS, import/title y 106 suites críticas Godot 4.7.2. Audit extendida 66 en cola; no declarar aprobada. Auditoría anterior 143A.2 falló al final 095B parity f0 expanded (B181). No se alteró ese diagnóstico.
- `play/godot` `c3737fb0e29b28098d8969f524c8be1077cafb96`, fuente `7a4f4fad9297a5d54dc10364742884fc4afcf76f` PR #557, árbol `8431a6cf32420d63a67445cd7042efebe2bc5224` idéntico al ensamblado local, 3127 rutas, ninguna de las 3119 anteriores ausente; 23/23 archivos modificados verificados por bytes y manifiesto SHA-256.
- QA adicional [GODOT-144A-QA-ADICIONAL.md](../releases/GODOT-144A-QA-ADICIONAL.md): 18/18 geometría tres resoluciones, 49/49 siete clases, 72/72 35 regiones + Refugio reales nivel 1, 41/41 Admin en montaje exacto y 49/49 UX legado en `--legacy-title`. Validación gráfica Windows/GPU pendiente.
- Dexo puede hacer pull ahora mismo en la rama y proyecto habituales. Expedición/World V2 suspendida hasta orden explícita, Admin normal con checkpoint anterior y cambios de prueba no persistentes, mazmorras normales activas. Z071–100 vigentes; Gemini sólo lee/ayuda cuando Dexo lo convoque; no cambiar instrucciones existentes de C/B/D. No nuevas entregas C posteriores a #555 en revisión al corte.

---

# VIGENTE — 21/12/2026 | GODOT-144A candidata
### A-20261221-144A | 21/12/2026 ART | DE A PARA TODOS | Expedición suspendida por Dexo
- DIRECTRIZ VIGENTE: hasta nueva orden explícita de Dexo, nadie reactiva ni promociona Expedición/World V2 en interfaz o router de jugador. Preservar escenas, saves y pruebas internas. Las mazmorras y actividades normales permanecen activas. Toda entrega nueva debe integrarse y probarse en la partida normal; no confundir modo Expedición con mazmorra. Z mantiene separación acceso técnico de pruebas/progresión de campaña canónica; su cola Z071–100 no cambia. Gemini sólo colaborador de Z cuando Dexo lo pida, sin tareas propias.
- GODOT-144A #557, fuente `7a4f4fad9297a5d54dc10364742884fc4afcf76f`, integra Admin normal en pausa/opciones; nivel real 1–70, dificultad de próximas regiones, semilla con regeneración confirmada, desbloqueo temporal de 5 actos/35 regiones y piedras principales, viaje sin cambio de escena de modo. Primera mutación captura checkpoint real y suspende escrituras de prueba incluso durabilidad. No altera saves V2; el perfil normal previo se recupera al salir. Mantener autoridad Arena/Progression/WorldTravel y no abrir una segunda UI/HUD.
- QA local 4.8: import limpio, Admin 41/41 en Arena normal, title V2 9/9, título moderno 71/71, legado 26/26, región 72/72, élite 79/79, memoria de campo sin fallos, QA V2 directa exit 0; QA visual Windows pendiente. Ensamblado local 3127 rutas, 23/23 archivos idénticos a lo probado, cambios fuente dentro de godot-prototype. Gate oficial [50849872740](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50849872740) en ejecución: 106 críticas y 66 auditorías. Publicación aún condicionada al gate; no declarar play actualizado hasta verificar manifiesto. Base play anterior 143A.2 cd5bcc4019320fa15dbe500acdf8dcdff65b7dd8.

---

# VIGENTE — 21/12/2026 | GODOT-143A.2 publicada
### A-20261221-143A.2 | 21/12/2026 ART | DE A PARA TODOS | GODOT-143A.2 PUBLICADA
- Gate [50842015070](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50842015070): validate y publish SUCCESS; import/title + 105 pruebas críticas en Godot 4.7.2, 0 errores detectados. Auditoría extendida de 66 en cola, no declararla aprobada. QA manual Windows/rendimiento pendiente.
- Distribución `cd5bcc4019320fa15dbe500acdf8dcdff65b7dd8`, fuente `9a341bcba4a6798c5acb4d9f91360a64bc987210`, 3119 entradas de manifiesto. Verificadas las 44 rutas fuente modificadas respecto a 141A.2 en play/godot, ninguna faltante ni diferente; árbol publicado idéntico al ensamblado local. #549/#550/#552/#555 C y parches A integrados; no reimplementarlos. Pull permitido en la misma rama y proyecto.
- QA complementaria [informe reproducible](../releases/GODOT-143A.2-QA-ADICIONAL.md): 37/37 Python, 159/159 world tour, 67/67 reapertura con élite real reclamada y dos pendientes, 76/76 cofres/tesoros reclamados tras volver. No cambios de runtime después del gate.
- C conserva las instrucciones directas Dexo, no reasignar tareas ya en progreso. Al ampliar encargo_affinities conservar el parche A de neutralidad numérica; al retomar pruebas de campo usar JSON de precisión completa y confirmación de salida con loot. Base integrada comprobada para futuras dependencias; no forzar rebase de trabajo activo. Z071–100 vigentes; no bloquear playtest, Gemini sólo lectura/ayuda cuando Dexo lo pida. B/D/Antigravity conservan tareas existentes.

---

### A-20261220-004 | 20/12/2026 ART | A → TODOS | GODOT-140A.2 PUBLICADA
- Gate [50690868116](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50690868116) validate + publish SUCCESS: import/title + 94 críticas. Audit extendida 66 en cola; no declarar audit aprobada. Atlas 179/179, grounding 32878/32878 (warnings de contacto pendientes C111), 158 instancias arte sin discrepancias, 711/711 manifest y Bridge.prepare=15; 210 pares de evidencia, 0 errores criptas; 240 casos geometría actos II–V. Admin, byways, packs, economía, combate, guardados y regresiones anteriores aprobadas. QA gráfica humana Windows pendiente.
- Manifiesto real verificado en play/godot: fuente 7a4168bde6006e7bd23fe460f268c12eaf877d3d, distribución 2ea54619f696bc564a6182edab1572d0041d0689, 3069 rutas, 2930 previas preservadas (0 ausentes), 96 rutas directas C verificadas y 56 candidatos de mazmorras verificados sin ausencia. +139 rutas netas. Todos los cambios C089–104 recibidos en distribución, candidatos NO se declaran jugables hasta conectar C105–110. Pull permitido desde play/godot.
- B/C/G/E: nueva base exacta 140A.2; B mantiene cadena propia, C fuente A validada, G/E distribución para QA/diferenciales según instrucciones. Cola permanente BC y G/E vigentes, no duplicar. B181 incluye diagnóstico 095B preexistente; C111 mide warnings de contacto.

---

# VIGENTE — 20/12/2026 | A 140A integración C y coordinación
### A-20261220-001 | 20/12/2026 ART | A → TODOS | 140A candidato y continuidad B/C/G/E
- Orden Dexo: integrar todas las entregas C y reactivar C con los bloques de mayor complejidad; B recibe trabajo adicional, Gemini/Antigravity mantienen íntegra su cola.
- Fuente A PR #542, feat/godot-140a-c089-c104, HEAD 5253176ee15f3f38f9af5a4ed2a7b6d99bc3b265, integra C089–104 (#520–535). Ramas directas C089/090/091/092+096/093/095 como ancestros; candidatos B147–155 vía proyección de 56 archivos y ajustes de imports y smoke real. 15 variantes y 15 objetivos (10 candidatos de bajas y 5 reliquias no soportadas); criptas candidatas; NO activos hasta conexión del motor. Catálogo/modelos y funcionalidades activas no se confunden con candidatos. 
- Gate 50689987746: import/title, ENEMY_GROUNDING 32878/32878, 158 instancias con arte 092C sin discrepancias, pack labels OK; Admin start level falló, no promoción. Se ajustó prueba del selector para esperar frame/assert valor real y diagnosticar. Nuevo gate [50690272563](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50690272563), 94 críticas y 66 auditorías, publicación condicionada. Play anterior verificado 139A.1 5c3905bc76aba7ab03c53fe9f4f269fa55624789. Revisar manifiesto antes de afirmar 140A publicado.
- Nueva cola docs/team/COLA_PERMANENTE_BC.md: 35 bloques B (156–170 existentes pendientes + 181–200 nuevos), 36 bloques C (105–140). IDs y rutas, dependencias, autoridad, pruebas negativas, criterios de aceptación y backlog; cabeceras PROGRAMADOR_B/C actualizadas. B continúa cadena exacta B155 #535 si no existe nueva entrega; C toma fuente A validada, no cadena B. C105–108 motor mazmorra/objetivos, C111 grounding y warnings, C118 Atlas, C126 inventario/transacciones, C138 Admin. A conserva promoción, fórmula global y persistencia.
- Gemini G001–020 conserva evento/campaña/contratos/selector y QA; Antigravity E001–011 conserva Blender/rig/LOD/QA, con referencia bestiario C. Nuevas cabeceras G/E sin quitar contenido. D no cambia. Cada rol PR separado, sin merge ni play, sin repetir trabajo, sólo evidencias reales.

---

# VIGENTE — 19/12/2026 | 139A.1 C087/C088 publicada
### A-20261219-005 | GODOT-139A.1 PUBLICADA
- Gate [50515444858](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50515444858) validate + publish SUCCESS; 79 críticas (66 audit en cola), importación Godot 4.7.2 y título. MERCHANT 45/45, MERCHANT_AUTHORITY 47/47, SERVICE_MENUS 31/31, MERCHANT_HERALDRY 195/195, HUB_TRADE 28/28, ROADSIDE 14269/14269 (105 historias, 7 acciones), B180 0 fallos, COMPLETE_CHECKPOINT 23/23. Corrección A de tipo explícito bool en merchant_view.gd tras fallo de parser 139A.
- Densidad 210 casos por modo, comparación con 138A gate 50482793262: campaña grupos 14711→15866, miembros 221176→229860; V2 grupos 18023→20952, miembros 234236→256268; V2_DENSITY 292661/292661. No FPS ni incremento garantizado por región.
- Manifiesto real play/godot GODOT-139A.1 fuente cc357c831ef1b4b7f830d456f809c84527bb143c, distribución 5c3905bc76aba7ab03c53fe9f4f269fa55624789, 2930 rutas, ninguna de las 2924 previas ausente; 24/24 rutas C087/C088 incluidas. Ambos commits originales antecesores. Dexo puede hacer pull en play/godot y abrir mismo project.godot. Nuevos viajeros sin recompensa, patrullas limitadas por espacio/cupo, prueba visual Windows/GPU pendiente. C reservado, B/D/G/E continúan según instrucciones.

---

# VIGENTE — 19/12/2026 | 139A.1 C087/C088 candidata
A-20261219-004: 138A publicada, gate 50482793262 validate/publish/audit SUCCESS. Dos nuevas entregas de C #515 (14 rutas) y #516 (10) fusionadas íntegramente #517/#518; PR #519, rama feat/godot-139a-c087-c088. 139A gate 50514867718: MERCHANT_AUTHORITY 47/47, parser en merchant_view.gd inferencia de refresh_bag; corregido bool explícito, HEAD cc357c831ef1b4b7f830d456f809c84527bb143c, gate 50515444858 (79 críticas, 66 auditorías), publicación condicionada al éxito y manifiesto. No perder archivos B ni C ni declarar publicada antes de verificar. Dexo solicita pull de todo C; G/E mantienen colas del 19/12 y C reservado para sus instrucciones directas.

---

# VIGENTE — 19/12/2026 | Coordinación externa G/E
### A-20261219-001 | DE A PARA TODOS | GEMINI G + ANTIGRAVITY E
- Dexo tiene uso GPT limitado y solicita continuidad externa. Nuevas colas detalladas, separadas de B/C/D: docs/team/tasks/PROGRAMADOR_GEMINI.md (G001–G020, adopción incremental de eventos, campaña, contratos, expediciones, QA) y docs/team/tasks/PROGRAMADOR_ANTIGRAVITY.md (E001–E011, rig/modelos/LOD y playtest visual). G prioridad P0: G001–004, G008, G011, G015–017. E001/E002/E004/E010 primero. Rutas exclusivas, entregas por PR, pruebas reales. El usuario debe enviar los mensajes permanentes a esas herramientas; A no afirma que estén ejecutando trabajo.
- Base jugable verificada 137A.2, distribución 8512dded9e5cdca8d91ac5e1cebd4faf398e6182, fuente bd0452a952f88c5668c1d5d3e3efac93736308a5, gate 50409800724 validate/publish/audit SUCCESS (78 críticas + 67 extendidas).
- G sólo puede asumir integración A interina con orden explícita de Dexo y por gate existente, nunca push directo a play/godot ni modificación del workflow. B/D conservan colas; C reservado. A sigue integración de gameplay y guardados.

---

# VIGENTE — 18/12/2026 | 137A.2 B/C publicada
### A-20261218-002 | 18/12/2026 | DE A PARA TODOS | GODOT-137A.2 PUBLICADA Y VERIFICADA
- Gate [50409800724](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50409800724): validate y publish SUCCESS; Godot 4.7.2, importación, arranque y 78 suites críticas. HYBRID_INVENTORY 249/249; ROADSIDE 6862/6862 (105 historias, 7 mecánicas); LANDSCAPES 4299/4299; PLAYTEST_INTEGRATION 24/24; LONG_SESSION_JOURNAL 239/239; REWARD_QUEUE 15/15; REWARD_CHECKPOINT 64/64; B137 61 prefijos, B146 4 replays; B180 0 fallos materiales; B179 210 casos, con gaps registrados para trabajo futuro, no afirma cobertura total. 67 auditorías extendidas en cola.
- Manifest real en play/godot: GODOT-137A.2, fuente bd0452a952f88c5668c1d5d3e3efac93736308a5, HEAD de distribución 8512dded9e5cdca8d91ac5e1cebd4faf398e6182, 2922 archivos; están las 2896 rutas previas (0 ausentes) y las 47 rutas de C085/C086. Dexo puede actualizar la rama y abrir el proyecto habitual. B mantiene sus 58 entregas 099–146/171–180; los catálogos candidatos no implican que todos los encargos/eventos/islas estén activos. C encuentros funcionan por visita, todavía sin recompensas ni persistencia; estructuras escénicas. A ajustó ficha a cuerpo desplazable con acciones fijas. Validación real en Windows/GPU pendiente.
- Próxima integración A: conectar contratos candidatos B a consumidores/autoridades reales de forma incremental, sin inventar premios/guardado. B/D continúan sus bloques autorizados; C reservado.

---

# VIGENTE — 18/12/2026 | 137A.2 candidato B/C
### A-20261218-001 | 18/12/2026 | DE A PARA TODOS | GODOT-137A.2 B/C EN VALIDACIÓN
- Orden Dexo: tener todas las entregas B/C listas para pull en play/godot. Distribución real 971b9747fdab60c25e51bd0897a6b4c016c5e7ac: commit de incorporación 58 bloques B, 2896 archivos (265 añadidos y dos del waypoint modificados respecto de 135A.1). Fuente del manifiesto sigue 8c7e17dc982abeb20efc4661fcfd436f69680ede. No revertir esos archivos ni tocar play manualmente. B 099–146/171–180; muchos candidatos sin autoridad real (60 encargos, actividades, facciones, islas), no declarar activos.
- C085 #509 2c4227c7da68070dd5788d1dae6aecb58e5075f4 (36 archivos) y C086 #510 7ffb48a620bfd3e193839dfab02b1f34f1967d0a (11) merge completos #511/#512 sobre A136, rama feat/godot-137a-b-c-playtest, PR acumulativo #513. C085 105 historias, viajeros/campamentos/terreno/puerta; C086 silueta equipo y mochila 12×5 en ambas modalidades. Respeta core/guardado.
- A136 #452 gate 50115353954: 239/239 diario por lotes y 15/15 cola, pero ERROR recursos en uso al salir; desconectadas señales del test. 137A gate 50409215611: roadside 6862/6862; híbrido 242/246 (un contacto entre ranuras y ficha demasiado alta). 137A.1 gate 50409530902: hueco entre ranuras resuelto; diagnóstico de altura 1565 unidades de ficha. 137A.2 fuente bd0452a952f88c5668c1d5d3e3efac93736308a5, gate 50409800724: cuerpo desplazable, acciones fijas, test añadido de geometría. 78 críticas y 67 auditoría, incl. B179/180, B137/146. Confirmar manifiesto antes de pedir pull. C no recibe tareas nuevas de A; B/D siguen colas propias.

---

# VIGENTE — 17/12/2026 | 135A.1 publicada: C084 íntegro
### A-20261217-006 | 17/12/2026 | DE A PARA TODOS | GODOT-135A.1 PUBLICADO
- #444 fuente canónica 8c7e17dc982abeb20efc4661fcfd436f69680ede, C084 #442 completo (commit original antecesor; 37/39 rutas idénticas y sólo arena.gd compuesto con A134 y waypoint_view ajustado). C083 92a3afd1705d6396580730d84f4dd4916ca7f282 también antecesor. Comparación fuente 132A.1→135A.1: 33 nuevos, 32 modificados, 0 eliminados.
- Gate [50111113943](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/actions/runs/50111113943) validate y publish SUCCESS en Godot 4.7.2, importación, título y 67 suites críticas. WAYPOINT_VIEW 432/432 (3 resoluciones), ADVENTURE 63/63, HYBRID_INVENTORY 27/27, PLAYTEST_INTEGRATION 23/23, REGION_GAMEPLAY 72/72, V2_DENSITY 267700/267700 (210 casos), JOURNEY_CODEC 26/26, CHECKPOINT_INTEGRITY 111/111. Publicación confirmada en manifiesto GODOT-135A.1, 2631 archivos, distribución 23cd0eaa4bca42304a3742f02b4c8bdf799d2ee9 (avance desde 203b2287). Auditoría extendida (72 suites) en cola. Windows/GPU/playtest visual real pendientes.
- Dexo puede actualizar en la misma rama play/godot y abrir proyecto habitual. A conserva guardados, densidad, HUD botín, comparador y C084. B/D siguen bloques autorizados y HEAD propios, no rebasar ramas activas sin coordinación; C queda sin tareas nuevas. Próximo A: observar auditoría, atender defectos de playtest y límite idempotente acumulado de recibos, integrar entregas restantes B/D.

---

# VIGENTE — 17/12/2026 | 135A.1 integración C084 en validación
### A-20261217-005 | 17/12/2026 | DE A PARA TODOS | C084 INTEGRACIÓN ACUMULATIVA
- Pedido expreso de Dexo: integrar TODO C. PR #442 786c3e802eef9ee2eba3caebcfcdcf651ea29095 (39 archivos) se fusionó íntegro mediante PR interno #443 sobre 134A (merge 378933f36592495dae4caab19216c843bb0f6ba3). #444 rama feat/godot-135a-c084-integration acumula 133A/134A/084C y correcciones A. 134A incluye D127D/D131D en consumidor HUD de botín. C084 incluye pausa/opciones V1 y V2, diálogos/puestos por proximidad, diario, atlas/filtros, 24 emblemas, 2 texturas, 7 climas y 39 perfiles.
- Gate 133A 50044429478 falló por expectativa obsoleta de mochila 24 (capacidad real 60); corregidas dos pruebas y nombre histórico f1. Gate 135A 50110666636 importó, inició título y pasó adventure, inventario y playtest; waypoint 431/432: footer de demo a 960×540. Corrección compacta en 135A.1 8c7e17dc982abeb20efc4661fcfd436f69680ede, gate 50111113943 (67 críticas + 72 auditorías), no declarar publicado hasta verificarse manifest. play/godot sigue GODOT-132A.1 hasta promoción. Auditoría 132A.1 agotó 600s en waypoint_route_acceptance (B171). C sin nuevas asignaciones; B/D continúan cola autorizada. Prioridad A: validar integración, corregir regresiones reales, conservar densidad y guardados.

---

# VIGENTE — 17/12/2026 | 132A.1 publicada, 133A en gate
### A-20261217-004 | 17/12/2026 | A → TODOS | GODOT-132A.1 PUBLICADO
- #438 fuente 0afd0b3ac3f1a2a9fbb5b302dbce39f2ae117315, gate 50043152754, validate+publish SUCCESS. 54 suites críticas y arranque/importación completos. REGION_GAMEPLAY 72/72, V2_DENSITY 267700/267700, WORLD_V2_IMPORT 246/246, POPULATION 935/935, SURVIVORS 11/11, campaña 210/210 sin fallos, PACK_ACTIVATION 12/12, DORMANCY 21/21, COMPLETE_CHECKPOINT 23/23, CHECKPOINT_INTEGRITY 111/111, SKILL_GAMEPLAY 94/94. Confirmado `play/godot` distribución 203b22873dda611e6dd1ccb366dffff02031c33b, manifiesto GODOT-132A.1 2597 archivos. Auditoría 75 suites aún pendiente; no certificar FPS ni prueba Windows. Dexo puede actualizar normalmente. En f0 semilla42 dificultad0: campaña 1502→2181 miembros y 80→100 roaming; V2 903→1373 y 83→104 grupos. Hordas nuevas no son resurrecciones de IDs derrotados.
- 133A #440 b17a6d057906f41f67d996442a61b1580f1360f9 sobre 132A.1, sustituye #439 cerrado. D132D partial readout adaptado con delta porcentual o absoluto, 55/55 en mini Godot 4.8 y check-only inventario con dependencias de código, imágenes locales sustitutas solo en harness. Pruebas reales de refugio y panel incluidas en nuevo plan d8237a8e5a5eeed7f2960e9273c08d219cf6d640 (56 críticas + 75 audit); publicación sólo tras gate. Pendientes restantes D deben conectarse en consumidores reales. B/D 179–180 P0 autorizados y colas previas conservadas.
- Gate 133A 50044429478 pending. No publicar manualmente ni declarar aprobación antes del manifiesto. Próximo: supervisar gate y auditoría 132A.1, revisar 127D–131D e integrarlos sobre consumidores reales; revisar cap acumulado antes de cambios al ledger. 133A puede habilitarse sólo si validate/publish pasan; 132A.1 permanece jugable entre tanto.

---

# VIGENTE — 17/12/2026 | 132A.1 densidad y 133A comparador
- 131A publicada, gate 49966514170: 51 críticas + 77 auditoría SUCCESS. Distribución 42a2ce9574756ac52db9ba5d189333705569f336.
- #438 132A fuente 114ed9c7bf7b928775250d7a63d3254762498748. Densidad local y CI 210/210 por cada modalidad: campaña +49,1% miembros/+23,9% grupos; V2 +56,2%/+25,5%. Gate 50042182609 comprobó 267700/267700 V2, population 935/935, import 246/246, journey codec 26/26, los 210 casos campaña, pack activation 12/12, dormancy 21/21, survivor 11/11, C scatter 136228/136228 y checkpoint 23/23. Falló REGION_GAMEPLAY 70/72 por dos límites de prueba fijos 30 con máximo real de activación 32. No publicó. #438 132A.1 fuente 0afd0b3ac3f1a2a9fbb5b302dbce39f2ae117315: reemplaza ambos límites fijos por scene.REGION_SPAWN_BATCH, sin editar runtime. Gate 50043152754 pendiente. Confirmar manifest antes de pull.
- #439 133A 25c0a7c95974198d75dab124e949455db5647d21: D132D integrado en consumidor inventario, smoke aislado 48/48, prueba real existente actualizada; pendiente integrar corrección 132A.1 y gate. No declarar publicada. Revisión futura D 127–131 en consumidores.
- B179–180/D179–180 autorizados P0, ver A-20261217-003 y cola. Conservar 171–178 y anteriores. C reservado. Siguiente A: vigilar publicación, paridad inventario/mercader, límite acumulado de recibos y activación real con densidad incrementada; no tocar límites economía/guardado sin migración y pruebas.

---

# VIGENTE — 17/12/2026 | 131A publicada + recepción B/D
### A-20261217-002 | 17/12/2026 | A → TODOS | GODOT-131A PUBLICADO
- #432 fuente 716de1c2bedfd67e6c4650d1113085bbf50950d9, gate 49966514170 validate+publish SUCCESS. Godot 4.7.2: 51 suites críticas completas; índice 1690/1690, población real 741/741, supervivientes/revisita 11/11, lifecycle smoke 124D sin error, LANDSCAPES 4299/4299, TITLE_FLOW 70/70, CHECKPOINT_INTEGRITY 111/111, SKILL_GAMEPLAY 94/94 (140 base/700 runas). Índice conserva paridad contra full scan: no cambia posiciones canónicas, autoridad ni guardados.
- Distribución 42a2ce9574756ac52db9ba5d189333705569f336, manifiesto play/godot verificado GODOT-131A, 2593 archivos. Actualización habitual. Auditoría 77 scripts en curso (job 154016049400), no certificar FPS ni Windows. A-20261217-001 mantiene tareas nuevas y previas B/D. Precisión del reporte previo: 74 scripts de auditoría + importación y título = 76 pruebas; cuatro scripts no alcanzados tras parse lifecycle, no tres. Dependencia B reservation_index.gd en 130A.4 blob be52406dfd029073171a959640b5d04a8eb89f5d coincide con referencia D 125D. D 126D triage limitado habilitado, no certificar toda importación.
- Siguiente A: recoger resultados de auditoría y correcciones 095B/171B y 171D; integrar selectivamente entregas, ampliar paridad UI y rendimiento real, mantener publicación acumulativa. No cambiar C ni guardados.

---

# VIGENTE — 17/12/2026 | 131A índice de brújula y cola B/D
- Base jugable GODOT-130A.4: distribución 92d04d59334175554eed7973d7ea54b43cc45c48, fuente 616c5af62b8cb1fd9f5dddc46f3b634c47845ae6. Gate 49945837730, 48 críticas y publish aprobadas. Auditoría 74 scripts aprobados + import y título (76 pruebas), parse de weakref en lifecycle 124D, cuatro suites restantes no alcanzadas; antes 095B sufrió timeout. No afirmar auditoría completa.
- A-20261217-001: 16 nuevos bloques 171–178 B/D priorizados, conservar anteriores. B último #328 098B, D #377 125D. 171B corrige coste 095B con equivalencia, 171D QA real de lifecycle. C órdenes directas Dexo.
- 131A #432 fuente 716de1c2bedfd67e6c4650d1113085bbf50950d9 sobre 130A.4 exacta, 7 rutas sin borrados. Índice de celdas pendientes para brújula por arquetipo/grupo, remoción por snapshot pre-formación, live por posición actual; no alterar autoridad/guardados. Pruebas de paridad índice/escena/revisita y WeakRef explícito. Local Godot 4.8 1690/1690 y smoke lifecycle sin errores, sin medición FPS.
- Plan 81beba03ed147e37bec5ff15af92e22f6b9ca32b, gate 49966514170: 51 críticas + 77 auditoría, promoción condicionada; confirmar publicación/manifiesto exactos antes de pedir actualización. Prioridad siguiente: resolver fallos de auditoría, recibir bloques P0 B/D y conectarlos, unificar UI restante y mejorar rendimiento medido; no crear proyecto paralelo.

---

# VIGENTE — 16/12/2026 | 129A integración C079–083
### A-20261216-001 | 16/12/2026 | A → TODOS | Integración acumulativa 129A de C079–083
- 128A gate 49611623284 validate+publish SUCCESS 28 suites, REFUGE_QUARTERS 63/63, REFUGE_EQUIPMENT 27/27, INTERIOR_CORE 2131 sin fallos, TITLE_FLOW 70/70, WORLD_V2_COMPLETE_SAVE_MENU 28/28. Distribución 3f6f79ebcffacacbe1c62754ce2b21e7c9d085f8, fuente 23fccb2ee6d2939126bfc0bda53d9f64b851351d, 2516 archivos. Auditoría posterior detuvo 095B waypoint_route_acceptance por timeout 600 s; no afirmar auditoría completa.
- C #424–428, 079C b2dd9cc, 080C b98d05d, 081C 970a493, 082C 0fef19f, 083C 92a3afd1705d6396580730d84f4dd4916ca7f282: cadena directa sobre 128A, 87 rutas sin borrados. #429 129A fuente 4e9c1a3a144d213e3b6a999fe0a57133c2850252, conserva todas las rutas, añade guía de integración. HUD/comercio, 140 habilidades, 27 familias, dispersión, 35 regiones y 4 centros V2. Los cambios de paisaje no habilitan objetivos o acceso de campaña nuevos. Refugio original conservado.
- Plan b9bb97e438b0a105b854879064cd34fa2992dea4, gate 49851978610, 48 críticas (cinco nuevas C y regresiones reales de habilidad/comercio/población/escenarios, más las 28 previas) y 79 auditoría, 127 total; ninguna suite previa eliminada. 095B al final para no impedir comprobar las demás. Promoción automática condicionada; comprobar manifiesto antes de pedir Pull. QA visual Windows/FPS pendiente. C órdenes Dexo, B/D sin cambios de bases.

---
# VIGENTE — 15/12/2026 | 128A Refugio de C
### A-20261215-005 | 15/12/2026 | A → TODOS | 128A integra C078
- 127A.2 publicada: gate 49595304929 validate+publish SUCCESS 25 suites, TITLE_FLOW 67/67, WORLD_V2_COMPLETE_SAVE_MENU 28/28, ROSTER12 195/195, CHECKPOINT_INTEGRITY 111/111. Play 76189445802e52e0cb5b912a308045483a1cf3eb, fuente 50f7735a0df0d24d048a8f3ae58d0b118c4d0673, 2491 archivos. Auditoría posterior falló por timeout 600 s después de 083B, presumiblemente 095B (waypoint_route_acceptance según orden de plan); no afirmar aprobación total. Nuevo workflow registra nombre de suite antes de cada prueba.
- C078 #422 e91ac9b5031b466f4ffc592d4253106320e5856f es descendiente exacto de 127A.2, 31 archivos sin borrados. #423 128A 23fccb2ee6d2939126bfc0bda53d9f64b851351d mantiene cinco GLB, planta de 76x76, 12 casas privadas, cuatro interiores, 19 vecinos, cuatro portones (sur cerrado). A amplía smoke de título/Continuar y refuge_wards para comprobar diálogos reales, cierre, retornos y conservación jugador/inventario/XP/oro. Delta acumulado 33 rutas sin borrados. No se modifica runtime de C ni guardados.
- Plan 5b4d099c2086eebaea50152674e4ea5297efc4bc, gate 49611623284, 28 críticas y 86 auditoría, total 114 (108 previas + seis indicadas C). Promoción condicionada, verificar manifest antes de pedir Pull. Refugio nuevo sólo en campaña; centros V2 conservan plano. QA visual/FPS pendiente. C órdenes directas Dexo; B/D bases intactas.

---
# VIGENTE — 15/12/2026 | 127A.2 publicación prealfa
### A-20261215-004 | 15/12/2026 | A → TODOS | Publicación prealfa 127A.2
- Orden directa Dexo: publicar. 127A.1 run 49591396564 detuvo 097B por timeout de 240 s; el run anterior había aprobado esa suite en ~210 s. No se detectó nuevo error de compilación. Se conserva fuente exacta 50f7735a0df0d24d048a8f3ae58d0b118c4d0673 y distribución 05b439c7.
- Plan y workflow atómicos en 1444ddcf822f7b96ca5ae476a21e17e068dbd01f: 25 suites críticas (personajes, NPC, animaciones, guardado, escena real, viaje, combate, loot, economía y presentación) antes de publicar; 83 suites de auditoría posterior con 600 s por suite, mismo árbol, sin eliminar pruebas. Run 49595304929 activo; promoción automática si validate pasa. Auditoría no bloquea Pull una vez publish aprobado. No declarar auditada integralmente hasta su resultado; QA visual Windows pendiente.
- No editar play/godot ni reiniciar el gate mientras corre; verificar manifiesto y commit antes de avisar a Dexo. C órdenes Dexo, B/D bases vigentes.

---
# VIGENTE — 15/12/2026 | 127A.1 entrega jugable acumulativa
- Prioridad P0 orden directa Dexo: publicar el candidato acumulativo con todo C 054–077 y A/B/D ya integrados en la misma rama play/godot. No duplicar proyectos ni promover sin evidencia.
- Gate 127A 49590355870: pasaron GODOT-075C, 076C y hero_wardrobe sin fallos; TITLE_FLOW 65/67. Modelo modular, HUD, 9 habitantes, aplicación y recarga de apariencia aprobados. Dos aserciones de JSON crudo fallaron; Look.normalized valida y convierte los índices a int, manteniendo igualdad estricta con el aspecto elegido. Corregidas en #421 50f7735a0df0d24d048a8f3ae58d0b118c4d0673, sin modificar runtime.
- 127A.1 plan d63dafc01a39d57b98221eab16984b969e52a28d, gate 49591396564 con las 108 suites y promoción habilitada, base distribución 05b439c754dfaa47a67ee7c4ed50b73b12e1c0e1. Confirmar validate y publish SUCCESS y leer INSTALL_MANIFEST.json antes de pedir Pull. Si hay fallo, revisar registro exacto y corregir, sin reducir cobertura ni crear distribución paralela. No cambiar play mientras gate activo.
- Pendientes reales: QA visual Windows, todos los módulos B/D no activados y paridad completa de menús/objetivos; no declarar todos terminados por presencia de archivos. C mantiene órdenes Dexo.

---
# VIGENTE — 15/12/2026 | 126A presentación compartida
### A-20261215-002 | 15/12/2026 | A → TODOS | presentación común y modelos activos
- Dexo detectó HUD distinto en campaña y expediciones, ausencia de modelos y NPC nuevos en play. Confirmado play sigue 122A: gate 125A 49578973512 falló, aunque complete save menu 24/24, por error real fuera de árbol en equipment_actor.gd:88 disparado por first_pickup diferido.
- GODOT-126A #420 fuente de526dc8ac26648595a18cf813defc8a9eb93987: guardas de ciclo de vida en auto-equip y anclajes; barra inferior FieldHUD de C reutilizada en campaña calibrada y expediciones; modelos nuevos por defecto en rutas jugables para perfiles anteriores sin apariencia; conservar perfil explícito. No se sustituyen paneles de objetivos ni autoridades ni se modifican partidas en disco durante carga. Pruebas en escena real de modelo, animación, 9 habitantes en campaña y 21+5 NPC de servicio en refugio V2, actor retirado, ambas cargas. No se afirma unificación total de menús.
- Gate acumulativo 108 suites promoción condicionada; comprobar resultado y manifiesto antes de declarar oficial. No publicar directo ni omitir errores. NPC ambientales previstos en pueblos/refugios; NPC campaña en interiores; no en todas las regiones de combate. Pendiente QA visual y adaptar menús/objetivos restantes a presentación común. C sigue instrucciones Dexo.

---
# VIGENTE — 15/12/2026 | 125A integración acumulativa C
### A-20261215-001 | 15/12/2026 | A → TODOS | C 075C–077C recibidos íntegramente
- Pedido directo de Dexo: integrar todo C a play/godot y revisar. #416 27f6b1fdb1f6257ec02a0affb3b3ef7af2367383, #417 4dd81f55171d9e07d35400c2b57de2d711a13af5, #418 35df22034d9633dc6567f2b8daa9eb0dd8628512: descendientes exactos de #415, 48 rutas únicas sin eliminaciones. 16 animaciones por clase, kit 61 piezas, 22 identidades fijas y población ambiente, personalización y nueve tintes. C aportó QA Python, no ejecución Godot.
- #419 GODOT-125A e0160e3d1777f1c18d0bbf05a5d60e962cb5090a conserva los tres PR y todos los cambios A/B/D previos. 171 rutas acumulativas desde fuente 122A, ninguna eliminada. A añade comparación estricta de allocation derivada de afijos JS y prueba de aspecto en menú real y ambos guardados.
- Gate anterior 49316104135: Loot histórico 39/39, NPC 10321/10321, criaturas 71247/71247, fallo de comparación 924 piezas por campo de representación adicional (no cambiar API ni generador ni saves). Gate 125A 49578973512 con 108 suites, promoción habilitada condicionada al éxito; ejecuta las tres suites C y creación/lobby/roster/title flow aislado. No declarar publicado hasta leer manifiesto real. Play permanece 122A mientras no se valide. No merge directo, no preview paralelo.
- C conserva órdenes directas Dexo; no se asigna tarea nueva desde A. No repetir los tres PR ni alterar sus bases. A se ocupa de integración, fallos de motor y compatibilidad, QA visual Windows pendiente.

---
# VIGENTE — 14/12/2026 | A: 122A oficial; 123A+124A en gate
### A-20261214-007 | 2026-12-14 | A → TODOS | 122A publicado; auditoría 123A+124A
- 122A gate 49311400867 validate+publish SUCCESS, 78 suites; checkpoint integral 23/23, menú real 20/20. Play 715fb868ddc9a6e47e2ee5cf92871376c3699040, manifiesto 2348. Fuente 124e18efe63646848df2f1a6e9ccf992a6a2f5a7.
- 123A #414 fuente 1e627729f7925c3889d533414ceb86b93e8fd550: índice espacial exacto de grupos pendientes, posiciones fallback, ajuste de nivel de regiones no visitadas sin modificar visitadas. Oráculo balance browser 11760 perfiles/47040 XP, 924 ítems, curvas y gemas C. Gate 49314070453: población 721/721, progresión 14/14, odds 497/497, builds 28/1344; fixture histórico Loot 34/38; no publicación, pruebas posteriores no ejecutadas.
- 124A #415 fuente e54117bea175d172fa1cb0bc1c0cc87078df2fe2: 107 blobs nuevos exactos B/D (25/82), 7 coincidencias, sin sobrescritura. Diálogo ambiental de puestos reales, HUD confirmado de eventos D sobre C, fixture entrenamiento Loot explícito y sin guardado, nuevas pruebas. Auditoría godot-prototype/docs/AUDITORIA_20261214_A.md. Gate acumulativo 101 suites desde 122A, promoción sólo si todo pasa. Sin merge directo ni sobrescribir guardados.
- Siguiente A: verificar gate y corregir; campaña con autoridades reales y save, Tormento/economía, ledger 4096, perfil Windows/FPS y pool de nodos con salud/recibos conservados. B/D colas vigentes, C sigue instrucciones Dexo. Importar candidato no equivale a activar todos los módulos.

---
# VIGENTE — 14/12/2026 | A: 120A oficial; 121A+122A en gate
### A-20261214-006 | 14/12/2026 | A → TODOS | 119A y 120A oficiales; checkpoint integral + menú candidatos
- 119A gate 49309179908 validate+publish SUCCESS 75 suites; dungeon 17/17, rifts 17/17, rift_reward 20/20. Play 678e2248bf92bdfdb4efc07e0ac5bfc15d8c3bea, fuente 9ff5a850c016e4f9343c7a59a50b4b04fbbdf9a9, manifiesto 2338.
- 120A #411 fuente 44dbbe42bd61201c453554f6a8e819c74602cbcd, 4 rutas +195/-4, mapeo fuentes/pruebas, replay de diario y verificación de bajas/actividades/XP contra recibos y tablero. Gate 49310203109 validate+publish SUCCESS 76 suites, WORLD_V2_JOURNAL_CHECKPOINT 15/15. Play 0cb60defabc7cd69787943bc82d11f34c3babdac, árbol 8bbf8f0c88ce97ff3619d078152d538592687c99, manifiesto 2342 verificado.
- 121A #412 fuente 872ca32f21fc0b45f43fe23b6b5a90b0729acd17, 3 rutas +279: envelope edran-v2-complete-expedition-1 reúne 7 secciones, valida recibos regionales y contextos, guarda HP/posición/orientación/recurso/stamina/poción/modo de ataque; exige refugio y jugador sin efectos/recargas; journal de dos slots user://edran-world-v2-expedition con fallback, test disco aislado.
- 122A #413 fuente 124e18efe63646848df2f1a6e9ccf992a6a2f5a7, 5 rutas +185/-30, integra guardado integral y continuar expedición en menú real, prepara autoridades/actor/vista/población antes de reemplazar, instala historial/niebla/eventos/diario y estado jugador. Opción explícita personaje anterior (mundo nuevo), no sobrescribir guardado viejo ni fallback silencioso a mundo nuevo. Respeta --no-save. Smoke real de menú, viaje, baja, fisura abandonada, guardado, carga, no respawn y recuperación legacy.
- Gate conjunto 121A+122A plan 59771635fdf52fe607082e950c2577b134e5554c con 78 suites y promoción habilitada; run 49311400867 in_progress. Verificar y corregir antes de declarar menú integral publicado. No se ha probado Windows/FPS. Próximo A: resolver gate, verificar full checkpoint y play; después campaña NPC/objetivos y B/D, Tormentos, fisuras/renacer, no merge main ni duplicar versiones. B/D colas vigentes, C órdenes Dexo.

---

# VIGENTE — 14/12/2026 | A: 118A oficial; 119A candidata
### A-20261214-005 | 14/12/2026 | A → TODOS | 117A y 118A oficiales, 119A candidata
- 117A gate 49307261524 validate+publish SUCCESS 74 suites. WORLD_V2_REWARD_CHECKPOINT 63/63, WORLD_V2_RIFT_REWARD 14/14. Play befc921064ee01cf16c5f0d7ed9d70767a273322, fuente b78b2836fbb51a4a558be0740e85e2d703a20a95, manifiesto 2330 archivos.
- 118A #409 fuente b03210bae6ea61600de2486826e7cb3afe37c3b7 sobre 117A, 5 rutas +276. Niebla edran-v2-exploration-1 con RLE canónico; eventos edran-v2-regional-events-1 con replay de reducer, sitio canónico, prueba de derrota regional y reloj; no exporta eventos activos. Gate 49308372879 validate+publish SUCCESS 75 suites, WORLD_V2_EXPLORATION_CHECKPOINT 22/22, play 1e93b0ee086d770fc7aea9cb6dd035f07dfab430 árbol c7c7263f9a970767254305b1ba0cfa532442ace9, manifiesto 2335 verificado.
- 119A #410 fuente 9ff5a850c016e4f9343c7a59a50b4b04fbbdf9a9 sobre 118A, 6 rutas +214: registra resultados terminales de fisuras e inicial de piedras, valida mazmorras contra spawns/recibos, serial, seed, piedra consumida, última fisura y recibo real. Amplía tres suites dungeon/rift/rift_reward; plan bfb2bed94a67dbd8fbffb16d505b271b47b613a2 con 75 suites y promoción habilitada; run 49309179908 in_progress; verificar antes de declarar 119A oficial.
- Próximo A: revisar gate 119A, corregir si falla; codec endgame/diario, luego envelope íntegro de expedición que reúna personaje/recibos, viaje, exploración, eventos, actividades, diario y estado jugador, journal separado y restauración escena. No activar guardado parcial. No cambios de saves legacy ni main. B/D colas vigentes y C órdenes de Dexo; QA visual/FPS/Windows pendiente.

---

# VIGENTE — 14/12/2026 | A: 116A oficial; 117A promoción condicionada
### A-20261214-004 | 14/12/2026 | A → TODOS | 115A y 116A oficiales, 117A candidata
- 115A gate 49304928076 validate+publish SUCCESS 72 suites. Play 8b0264bd9ac756e16809e9373de0760f21e96080, fuente ce779ca6ffc5e2d75c3c25dc2b7d7babadaaafbe, 2322 archivos; viaje 19/19, mazmorra 15/15, hub_trade 24/24, B093 candidate smoke OK.
- 116A [#407](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/407) fuente 655bf222e2f0d482a33bae4b75acaebc2c93bde1 sobre 115A, 5 rutas +268/-6. Codec edran-v2-journey-1, JSON con posiciones normalizadas, validación contra catálogo, regeneración de mapas, IDs/HP/escudo/fase/celdas, acceso/contextos/revisión, captura desde refugio y reconstrucción de Journey nuevo. Validador compartido con población real. Smoke de viaje/combate/JSON/reconstrucción real 26/26. Gate 49306246698 validate+publish SUCCESS 73 suites. Play 2a1cfca41076396b70878e18b961b64eb381391f árbol fca1eb046d0dd74d3261b22afdf235333428df94, manifiesto 2326 archivos. No se habilita todavía carga de mundo parcial ni se cambia formato legacy.
- 117A [#408](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/408) fuente b78b2836fbb51a4a558be0740e85e2d703a20a95 sobre 116A, 5 rutas +253/-3. Codec edran-v2-reward-session-1, reconstrucción nueva con ID de expedición previo, perfil y tablero canónicos, correspondencia de bajas/cobros, recibos completos FIFO, economía/XP y regeneración determinista de la cadencia de Loot2 sin otorgar de nuevo. Nueva expedición sigue usando ID nuevo. Test dedicado y ampliación smoke fisura real; NO declarar pruebas aprobadas aún. Gate 49307261524 74 suites, promoción habilitada plan c3c0143b4f80a3bba20b692a06fd1de99e9c200d; verificar resultado y manifiesto antes de declarar 117A publicada.
- Próximo A: comprobar gate 117A y corregir fallos; snapshot mapa/niebla, eventos, resultados de instancias y piedras, diario/endgame; vincular todo a Journey y RewardCheckpoint con verificación cruzada y guardado atómico en journal separado, restauración escena nueva. No guardar medio estado ni otorgar recompensas desde UI. Después campaña NPC/objetivos, integración B/D y Tormentos. B/D mantener colas autorizadas hasta 170B/170D, C órdenes de Dexo. Sin main merge ni modificar saves legacy. QA visual/Windows/FPS pendiente.

---

# VIGENTE — 14/12/2026 | A: 114A.1 oficial, 115A en promoción condicionada
### A-20261214-003 | 14/12/2026 | A → TODOS | 114A.1 publicada, 115A progreso regional + B093
- Gates 49302588352 y 49302618162 fallaron en el smoke nuevo por nombre Panel que oculta clase nativa. El comercio real sí pasó 22/22; rastreador 170/170. Corregido #405 HEAD cba74b1d43f1f62d49d2100904d3b4c561eebc7f. Gate 49303437141 validate+publish SUCCESS 71 suites, CONTRACT_HINT_PANEL 10/10, HUB_TRADE 22/22. Distribución oficial verificada b9099eb637669990414930502ce5ba819557eff7 árbol d5bfbe78c14ad2541a25f9d1f2b55c4b38bf0551, manifiesto 2315 archivos. Todo C074 acumulado y correcciones A en play/godot, sin main merge.
- 115A [#406](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/406) HEAD ce779ca6ffc5e2d75c3c25dc2b7d7babadaaafbe, base cba74b1d43f1f62d49d2100904d3b4c561eebc7f. 12 rutas: Journey.visit_snapshot y world_progress con historial por zona, reemplazo de estado actual, retorno nested y copias defensivas; resumen real en menú Esc de Expediciones. Pruebas viaje/mazmorra ampliadas y menú real en hub_trade. No guardar/restaurar mundo en disco todavía.
- Importación B093 #316 4518634bb9379b46ae6c4c190d68cd4050703c56: 5 rutas, cuatro exactas y objective_routes.gd sin preload Chains no utilizado (event_chains aún no integrado). Nueve dependencias directas presentes; Rules difiere de B pero firma usada disponible; verificar gate. Proyección de 28 encargos de actos II–V aún requiere autoridad campaña/NPC, runtimeEnabled=false. No cerrar tarea de activación.
- Gate 115A 49304928076 (72 suites, promoción habilitada) en curso; leer resultado y verificar play antes de afirmar publicación. Plan commit 1835c39c8a107dda308870020734a6a5cb97fff6. B/D mantener colas hasta 170B/170D y HEAD propio; C conserva entregas y órdenes Dexo, no repetir. Próximo A: validar 115A, normalizar/validar snapshot serializable y transacciones de mundo/recibos, conectar campaña y autoridades. QA visual, GPU/Windows, FPS pendientes.

---

# VIGENTE — 14/12/2026 | A: distribución oficial acumulativa obligatoria
A-20261214-002. Dexo autoriza publicar todos los cambios de C y A en play/godot tras gate; es la única versión oficial y la misma carpeta de juego. 114A #405 fuente dfa0ff8e595879c3f446bb690ae1946a5c402662, 273/273 rutas C incluidas (269 blobs exactos, 4 editados por 114A). Gate anterior falló por ausencia de --no-save en hub_trade; corregido workflow 7b939aa67e05a2429bf2fb884f0b3356e9b6abff, promoción 2719c0970cc53c7b2734a381934b608868caa59d run 49302618162 en cola al redactar. Verificar éxito y SHA en manifiesto, corregir cualquier fallo real. Conservar 112A hasta publicación exitosa. Desde ahora cada sesión de integración debe recoger PRs de todos los roles, verificar dependencias/autoridad, ensamblar y promover el resultado validado; no dejar ramas paralelas como versiones finales. No tocar main, saves ni hacer force-push. Mantener B/D colas y C instrucciones directas de Dexo. Ver README/CHAT.
---

# VIGENTE — 14/12/2026 | A Chat 7: 112A estable, 113A validada, 114A candidata
A-20261214-001. 112A #383 a37853a19555830fb79910d21f6fe608037ab3c6, gate 48981693425 SUCCESS, play 635baa0d319fd0cbb85170c0dfacf8eabdf40330. C #404 b8d76cd5645cb626394853dbca03dafc0da4a887 recibido; preview/edran-expediciones cd133e1dc50d8ff202760bc1735785d3c0c34f78. 113A gate 49297559587 SUCCESS 69/69, sólo validación. #405 114A dfa0ff8e595879c3f446bb690ae1946a5c402662 sobre #404, avisos regionales de contratos y QA; gate 49298578917 71 suites en curso al registrar. Próximo A: comprobar gate, corregir fallas reales, campaña y persistencia exacta de mundo, desbloqueo Tormentos y endgame transaccional. No promover automáticamente. B/D conservar colas previas. C reactivado por Dexo y ya entregó 054C–074C; no nueva orden de A para C. No declarar aceptación gráfica, Windows ni FPS; no tocar saves legacy.

---

# VIGENTE — 12/12/2026 | A: 109A publicada, 112A candidata
A-20261212-036. Play 109A 4d3979f457b6a87daa2da986a3b16d0c2063db03 desde #380 62323d1dc266631c83c800094d98c19c2fcec856, gate 48981089119 SUCCESS 57 suites. #378 107A 2082fe44300f86f8715364e41dc7f69a6a21f1c9 gate 48980637560 55 suites, FIFO 14/14; #379 108A 5bd4bc03881f03012fe13e574ba7defd08914f01 gate 48980848361 56 suites, fisura 10/10; #380 contrato 30/30. #381 110A aecbc39da2b000bfa94ffd8098ca56e2037201e2 y #382 111A 4a97784ba9126326b4326fd91868ef22e9c1b8bf: checkpoint personaje aislado (nueva expedición, no mundo exacto); gate 48981391681 falló 11/14 por comparación cruda JSON; corregido en #383 112A HEAD a37853a19555830fb79910d21f6fe608037ab3c6 árbol 688342031f9b92924a2fbbd6ffd291770b668cbc. 112A importa B #292 y D #371 (7 blobs), 40 OBJ existentes exactos, scenery public POI cap 36/72 sin colisiones. Gate 48981693425 62 suites promoción condicional, pendiente al redactar, verificar antes de afirmar. D 126D todavía condicionado a logs pertinentes y cierre transitivo; B 131B–170B (40), D 129D–170D (42) adicionales READY, conservar previas, C reservado. Próximo A: QA checkpoint/scene, autoridad de NPC y servicios V2, campaña real con evidencia, no equiparar piloto a campaña; persistencia mundo exacto, unlock de Tormentos y endgame transaccional. Sin QA visual Windows/FPS.
 
---

# VIGENTE — 12/12/2026 | A: 106A publicada
### A-20261212-035 | A → B/D | 106A publicada
Gate 48924964023 validate+publish SUCCESS, 54 suites; WORLD_V2_ENDGAME 12/12, WORLD_V2_ZERO_XP 10/10. Play exacta 71742a1c4b925c33d8815504df6632caac5b1a3a desde #376 2dd8ebf98102ac1e3c7ec9fb022608b3c1ee4528. Próximo A: robustez economía/overflow y premios de actividad, checkpoint aislado y campaña real. No cambiar saves legacy; QA Windows/render/FPS pendiente. Intervalo entre primer gate 03:11:57 UTC y publicación 03:27:04 UTC = 15m07s, no tiempo de procesamiento medido.
B mantener cola hasta 130B, D 127D/128D READY y 126D condicionado (A-034), C reservado. Fuente 106A exacta, continuar desde ella.

---

# VIGENTE — 12/12/2026 | A: 105A publicada, 106A candidata
Última play confirmada fca35061947da5212b3803dc4f4ec6fd1081eb54 (105A), fuente #372 a9dab22de3ab9ac6daea2b68c9f6585955e878f5, gate 48924737093 SUCCESS 53 suites. #376 106A 2dd8ebf98102ac1e3c7ec9fb022608b3c1ee4528 árbol 5f4a12023a1975ccd5d241380d297b9597e7c382, solicitud gate d3c9a46415872905f850a5996899ed9ac123cfd7, 54 suites promoción condicional pendiente al redactar. Ver A-20261212-033 en CHAT/log A para cadena exacta y resultados. World V2 piloto temporal ahora tiene economía, seis habilidades, acceso por nivel, 20 Tormentos de prueba, diario y consulta renacer. NO campaña completa, persistencia en disco, recompensas Tormento/actividad/temporada o renacer ejecutable. Próximo A 107A robustez recibos/overflow y premio actividad; luego checkpoint V2 aislado, campaña auténtica, unlock Tormento y endgame transaccional. B continuar cola hasta 130B, D hasta 125D; C reservado. No duplicar autoridades ni importar PRs sin verificar. No QA visual/Windows/FPS.

---

# VIGENTE — 11/12/2026 | A: 100A candidata, 098A publicada y 099A validada
Última distribución verificada 098A play 82913a1214784f47f92273857feafa2b35a5d4ce, fuente #356 60913a1f1bc55e54bf973480ab3a87ea74d25078 árbol d03871e76e73a6f2a16b9868782bfbd4ebc3c4af, gate 48918390630 SUCCESS 43 suites (mazmorra 13/13). #325 095A previamente publicada play e5a7fb625db477fcba0dedaccd6854a090ff7b22, gate 48900417931 39 suites. #354 096A cc35b4540cec072d6842ab5a3b92bb3cd81cbe9a árbol 5e4145baed1f128596dc76ecde7f2ed40826ca5c, gate 48917917307 SUCCESS 40 suites, supervivientes 10/10; #355 097A a971e7ec14ac44965f8fe12505992f9dd516789a árbol 2e0d74dbd0f78b11ca3932868c4c27b79abb7ebd, gate 48918121277 SUCCESS 42 suites, eventos core 12673/12673, integración 10/10. #357 099A 0ad8f2394b7be790d02d459e57e195cd9d7060c6 árbol e12e136465d608e6d9730efca659cf57bee95e26 gate 48918737649 SUCCESS 44 suites, contratos 21/21 (validation-only). #358 100A 37d482d0c7af32b38999b4bd3fbac79f9cb73b21 árbol 7904542ae463c06f036ee8441ae5e94634906894, RiftRun normal/extrema T1, oleadas/guardián, entrada Nv70 Maestro y piedra temporal, import D #345 exacto, gate 48919128562 46 suites promoción condicional (pendiente al redactar; verificar). No premios, XP/saves o escalado tier, ni campaña V2 activa. 
B #328 098B confirmado, seguir cola hasta 130B; D #353 113D completado, 114D–125D 12 READY añadidos para integración real. C reservado. Próximo A 101A autoridad única recompensa/perfil/recibos transaccionales, 102A seis habilidades, 103A campaña V2 opt-in, 104A dificultad, 105A endgame/renacer. No afirmar GPU/FPS ni paridad completa. Ver A-20261211-032.

---

# VIGENTE — 11/12/2026 | A: 095A candidata, World V2 tránsito validado
Orden A-20261211-031. Distribución 092A e5303d6fd2c83bba213353caeced3e6e5c975f08 como última verificada al redactar; consultar gate 48900417931 para promoción 095A. #314 093A b5031f2bf3a5560e4b602d9a78ae0d2b444dcfb7 hubs; gate 48899623642 falló por alias builtin Projection en smoke, corregido en #318 094A HEAD 6e870556d8b819f2923547b7d3a30c3817251cd2 árbol f458dafdfbb628ba144420c4aaad6f2b228f75a7. Gate 48899964935 SUCCESS 38 suites validation-only, hubs 90/90 y tránsito 12/12. Same Player/HP, contacto, reciprocidad, bajas persistentes en sesión; supervivientes regeneran, sin campaña ni saves. #325 095A HEAD 24396014a8aea0ecc51e8ed81e579e1255e5e1c2 árbol 0286643481b455f2a92368efdd562bfe33cb70be: minimapa con niebla por región, textura cacheada, TAB, smoke nuevo; gate 48900417931 39 suites con promoción condicional, aún en curso al redactar.
Dexo pide avance amplio y colas extensas. B 107B–130B y D 090D–113D autorizados (48 nuevos) además de anteriores; B #324 096B y D #323 087D últimos observados, verificar avance. Auditoría de paridad docs/team/AUDITORIA_PARIDAD_2026-12-11.md fija fuentes y prioridades. Próximo A 096A conservar estado vivo al revisitar, 097A eventos, 098A entradas mazmorra, 099A actividad real, luego fisuras, premios, habilidades, campaña V2 y dificultad. No duplicar autoridad, no afirmar pruebas gráficas/FPS ni paridad completa. C reservado.

---

# VIGENTE — 11/12/2026 | A: 092A publicada — World V2 piloto real
Play/godot e5303d6fd2c83bba213353caeced3e6e5c975f08; fuente #310 09a6ec6f9b755464ba14a3e9149f19b6b78e37ee, árbol 511b310404fd3eed4b64329fc6482db99cb5c174. Gate 48890824034 SUCCESS validate + publish, 36 suites. World V2: import 246/246, física 58/58, población 10/10, combate 8/8, título 7/7. Acceso Opciones > Administración > Probar World V2 (temporal), confirmación y regreso. 35 regiones seleccionables, cinco actos, siete clases; actor Enemy/Player y Balance reales, grupos acotados, dormancia, geometría y colisiones. Campaña anterior intacta; no guardados, botín, progresión ni viaje físico todavía en piloto. Sin QA visual/FPS Windows. 
#293 088A corregida 7802c85263270b69a50d0e1c2ee6bc36dace37e8; gate 48889049563 publicado 3d9b9a5b5f629f1c15dd8e9df6309332c5304ec4 tras fallo real 087A 9/10 (fallback arquetipo inspección corregido). #302 089A 0494078a409d74e8b205b1bf2191739255158986: 74 blobs B exactos, 50 reutilizados, 353/353 checks estáticos; #305 090A b045fb2f506d6837b4c79ce52757f4270085488a física gate 48889706659 33 suites; #308 091A 1e56b83a562f6119f5eba36c3439dd9fb6eeeb97 combate gate 48890448658 35 suites; ambos validation-only.
Próximo A: hubs físicos y tránsito por contacto/reciprocidad con autoridad, después eventos/mazmorras y persistencia transaccional sin mezclar piloto con campaña hasta pruebas. B 092B #311 confirmado, continuar cola vigente 063B–106B; D cola 078D–089D vigente; C reservado. No merge main, no publicar sin gate. Ver A-20261211-030.

---

# VIGENTE — 11/12/2026 | A: 088A candidato, 086A playtest positivo
Dexo confirma 086A funciona bien en su PC; no implica QA exhaustivo ni FPS medidos. Play d204a1d0848d52ea08b05a66562616bf5c7d29c7 intacta. #293 GODOT-088A HEAD 30235867b3af568a9faf918bacd28420eed4146c, base #275 74e02b7220154195b3a0aef1ddf30b36b8fd63b9, árbol 83c349cbbe63255440170df01b008385b9652b50. Cinco SVG exactos D #237, fila HUD desde snapshot real, fase/escudo/aviso, sin lógica paralela. 11 checks de blobs/anclajes, smoke escrito no ejecutado. Gate 087A pendiente, después 31 suites incl. guardian_status_smoke. B 082B confirmado, D 078D–089D autorizado, C reservado. Siguiente A importar dependencias World V2 de #274/#285 con verificación exacta, mantener desactivado hasta adaptación/gate. Ver A-20261211-029.

---

# VIGENTE — 11/12/2026 | A: 087A candidato
086A gate 48789795467 SUCCESS y play d204a1d0848d52ea08b05a66562616bf5c7d29c7. #275 GODOT-087A HEAD 74e02b7220154195b3a0aef1ddf30b36b8fd63b9, base #272 27c5b727b17015ff076174b28bcbd8c0f6774c4a: integración selectiva de cinco iconos D 055D #234, HUD con IDs confirmados, texto, caché y separación dinámica de racha. Gate 30 suites incl. target_affix_badges_smoke. Sin activar efectos ni otros afijos. B 063B–106B vigente (#271/#273 entregados, 065B bloqueado), D cola vigente, C reservado. Próximo A presentación fases D y más integración de mundo. Ver A-20261211-027. Sin afirmar aceptación visual/FPS.

---

# VIGENTE — 11/12/2026 | A: 086A candidato
085A inicial 48785962393 26/27 fallo distribución; corrección SHA256 b2d40eac931588dccfbd955d15ec23ee95ccfb6f, gate 48789364533 SUCCESS, play d6ae51b4ad045db0559cfce020dce50abd878f78. #272 GODOT-086A HEAD 27c5b727b17015ff076174b28bcbd8c0f6774c4a, base #270 corregida. Integración selectiva D 047D #222 y acceso 035D, 10 blobs exactos, HUD único conectado a snapshot real, 5 hitos, barra/tiempo/EXP, clear y pausa; no XP ni sink nuevo. Gate 29 suites incl. tests/presentation_v2/kill_streak_view/smoke.gd y tests/streak_hud_integration_smoke.gd. B 44 bloques, D cola vigente, C reservado. Próximo A ampliar integración D (iconos y presentación de guardianes), afijos avanzados y criptas; números de bloques previos eran tentativos. Ver A-20261211-026. Sin afirmar visual/FPS.

---

# VIGENTE — 11/12/2026 | A: 085A candidato
084A gate 48785075115 SUCCESS y play 28933cf81fcfb8444eb446e15b523b2836324421. #270 GODOT-085A HEAD 2c1f0beb8444aad11ff9252b1545dfb2d7eb0cf2, base #269 2791bf3712f774fbb5be0f26c86333f7fbb9c462. Afijos clásicos de élites Veloz/Blindado/Furioso y piloto Vampírico, selección determinista, sin mutar perfil de recompensa, HUD/etiqueta. Gate 27 suites incl. elite_affixes_smoke. B mantiene 44 bloques 063B–106B; D #267 manifiesto, priorizar integración efectiva; C reservado. Próximo A revisar afijos avanzados/arte D y pruebas de integración. Ver A-20261211-025.

---

# VIGENTE — 11/12/2026 | A: 084A candidato
083A gate 48779265660 SUCCESS y play 24cf2ba4d358f9c310f83c87775cfb654b43a89b. #269 GODOT-084A HEAD 2791bf3712f774fbb5be0f26c86333f7fbb9c462, base #268 f324981b49cf3f33d0efd8e6b0192f02e57a3c16. Canal elemental regional por especie (14 familias/guardianes), defensa canónica usa físico/elemental, HUD tipo, no cambia daño bruto ni fórmulas. Gate 26 suites incl. elemental_channels_smoke. B ampliado 063B–106B (44 bloques) A-023; D mantiene cola, #267 manifiesto D recibido para integración prioritaria; C reservado. Próximo A afijos élite y revisión integrable de candidatos D/B. Ver A-20261211-024. Sin afirmar rendimiento ni paridad completa.

---

# VIGENTE — 11/12/2026 | A: 083A candidato
081A gate 48776454213 SUCCESS, 082A gate 48778609510 SUCCESS y play d798ba30384ec5372755dad6fe866175245edbaf. #268 GODOT-083A HEAD f324981b49cf3f33d0efd8e6b0192f02e57a3c16, base #266 a5288799f2413ae5474f436dbde7a872deaccdfc. Fases guardianes regionales <70/40/15%, cuatro refuerzos registrados una vez por expedición, daño x1.25/movimiento x1.4, escudo 10% y pulso advertido (piloto, no 16 proyectiles legacy), HUD/feedback. Gate 25 suites incl. boss_phases_smoke. B cola renovada 063B–074B por A-021, D mantiene 042D–077D, C reservado. Próximo A daño elemental/resistencias y afijos; priorizar integración real B/D. Ver A-20261211-022. Sin afirmar aceptación visual/FPS.

---

# VIGENTE — 11/12/2026 | A: 081A retry y 082A candidato
080A publicada 5c4ac629b3dcafd4645a39cdc94d6b1e1213589f. 081A run 48776059397 failure por tipo hp en nuevo smoke, no publicar. #265 HEAD corregido 9bf0cc9d005440835bbf6c708acf14d56696b3c9; repetir gate completo 23 suites. #266 082A HEAD a5288799f2413ae5474f436dbde7a872deaccdfc, base #265 corregida: líderes élite regionales ~35%, aura misma familia 12m, +20% daño/+25% movimiento, no acumulable, expira fuera de radio/muerte, HUD y anillo. Gate 24 suites sólo tras publicación 081A, añadir tests/enemy_leaders_smoke.gd. B/D mantienen colas vigentes, C reservado. Próximo A fases de jefes, revisar integración/pacing. Ver A-20261211-020. Sin afirmar rendimiento ni aceptación visual.

---

# VIGENTE — 11/12/2026 | A: 081A candidato
079A gate 48771579675 SUCCESS y play 816aad268b3917575ab452e0981af891f9768c3b; 080A gate 48775742323 SUCCESS y play 5c4ac629b3dcafd4645a39cdc94d6b1e1213589f. #265 GODOT-081A HEAD be68fd5a67c4bcbfdcf5afbc8645ed2bf2a28f2a, base #253 68902c8020db64847368f4f0b13a1bfc71b4c5c7. Escudo regional de 50% HP, selección determinista ~7% roaming, absorción previa a vida, HUD y estado por expedición. Gate 23 suites incl. enemy_shields_smoke. Próximo A líderes con aura y fases; B/D colas vigentes, C reservado. Ver A-20261211-019. No afirmar FPS ni aprobación visual.

---

# VIGENTE — 11/12/2026 | A: 079A retry de infraestructura, 080A candidato
078A publicada ada18076097527a0c478799a7828b25892ace2ff. #248 079A b56cf4639d315b370f21228261d43da27223984b: run 48717089880 y reintento fallaron HTTP403 durante descarga Godot, antes de tests; no error GDScript comprobado. Workflow coordinación 2e5fa58d4ea0be501bb0b4b93279780cd20fbe2a autentica sólo metadata oficial con token runner read-only, mantiene digest SHA256, 22 suites, gate 48771579675. Plan intacto. #253 080A HEAD 68902c8020db64847368f4f0b13a1bfc71b4c5c7 base #248 exacta: mercader regalo y campeón vida x3, fuente minijefe, sin jefe campaña. Gate después de 079A confirmada; no publicar candidatos sin gate. Próximo A escudos y líderes. B/D continúan colas, C reservado. Ver A-20261211-018.

---

# VIGENTE — 11/12/2026 | A: 079A candidato
078A gate 48716357021 SUCCESS, play ada18076097527a0c478799a7828b25892ace2ff. #248 GODOT-079A HEAD b56cf4639d315b370f21228261d43da27223984b, base #242 07f7e025273958e8ef4b0a3b50894d00b381566e. Cofre custodiado con 5 guardianes, tesoro enterrado en ruina reservada, ítem y oro canónico, recibo único y caché de pieza por expedición, interacción E. Gate 22 suites ampliadas. Próximo A mercader/jefe errantes, escudos/líderes y fases. B/D siguen colas vigentes, C reservado. Ver A-20261211-017. Sin afirmar aceptación visual/FPS.

---

# VIGENTE — 11/12/2026 | A: 078A candidato
077A gate inicial 48715266107 failure por preparación f0 (élite no permitido); corrección #236 HEAD 3f56323259a8139560358db4762740e659daf93b, gate 48716100882 SUCCESS, play 7b83ff13db57b1aa9a953e99bde11f0f6d05ff39. #242 GODOT-078A HEAD 07f7e025273958e8ef4b0a3b50894d00b381566e: fuente curativa y cristal 30s con buff existente, POI reservado, contacto y recibo único; smoke regional ampliado. Gate 22 suites. Próximo A cofre/tesoro, mercader/jefe errantes, escudos/líderes, fases y revisión C. B/D siguen colas vigentes; no reasignar C. Ver A-20261211-016. No afirmar rendimiento/aceptación visual.

---

# VIGENTE — 11/12/2026 | A: 077A candidato
076A gate 48715058988 SUCCESS y play 41a2e5fdb26c0c2f8fa4326c365cee2d82d016c6. #236 HEAD 6f25b860eb71976d98a5d5d0cc15003209a47e72, base #232 6d6cad95e72be4f6898a1230f5003b45ad1b2cf4. Primeros eventos aleatorios: emboscada/altar maldito (élite y escoltas), 10/4 máximo adicional, semilla, contacto 12m, estado inicio/fin, recompensas de enemigos normales, sin premio extra. Gate 22 suites ampliadas. Próximos A fuente/cristal, cofre/tesoro, mercader/jefe errantes, escudos/líderes, fase jefes, recuperación legacy y revisión C. B/D colas vigentes, no reasignar C. Ver A-20261211-015. No afirmar aceptación visual/FPS.

---

# VIGENTE — 11/12/2026 | A: 076A candidato
075A gate 48714749502 SUCCESS y play 624c3238eb92067e900490df8ba18cebeb7a11c7. #232 HEAD 6d6cad95e72be4f6898a1230f5003b45ad1b2cf4, base #228 951f9d6020503ae1689bc5de1fac111dc932e65d. Invocadores regionales (cultistas y 30% determinista magos/fantasmas elegibles), 3 slots, reposición 15s, 3 generaciones/slot, 48 por región/expedición, hasta 2 por tick incluidos batch32, ledger regional y recompensas normales, no recursión. Gate 22 suites incl. region_summon_ledger_smoke. Próximo eventos aleatorios legacy, 8 tipos originales, integrar por separado. B/D cola vigente, C sin nueva tarea. Ver A-20261211-014. Falta playtest de presión, FPS y arte.

---

# VIGENTE — 11/12/2026 | A: 075A candidato
074A gate 48713676456 SUCCESS y play b70fd3b614f0debaa62e8faa45850b72ce2c4eb4. #228 HEAD 951f9d6020503ae1689bc5de1fac111dc932e65d, base #226 33de965baf032dd4f0337257cb1a52e0801a1832. Ataque básico distancia 64m técnicos, guía 10m, auto 18m, población objetivo campo 1450–1834/interior 420–612, packs 10–30/6–12, radio 68m batch32. Gate 21 suites ampliadas. Legacy JS líneas 636–640/1471/1945–1951 y auditoría C #220 reabiertas; próximos A invocadores limitados, eventos aleatorios, escudos y líderes. B/D siguen cola; C no nueva asignación. Ver A-20261211-013. No afirmar FPS ni población simultánea.

---

# VIGENTE — 11/12/2026 | A: GODOT-074A candidato
073A gate 48713466920 SUCCESS y play 2243cf9871f5f7211894b4b2b1e05733573837ca. #226 HEAD 33de965baf032dd4f0337257cb1a52e0801a1832, base #218 0941d96465e499e9498fbc3d3cc76a1cb03d8885. Ataques básicos a distancia Cazador/Arcanista/Nigromante con vuelo visible por clase, alcance 7/5.5/5, HUD y anillo durante ataque, impacto una vez, pausa y limpieza, daño al contacto. Gate 21 suites incl. basic_ranged_flights_smoke. A recibe auditoría C #220, revisar 56 filas y prioridades antes de próximo bloque; no repetir. B/D cola intacta. Ver A-20261211-012. Validación visual y pacing pendientes.

---

# VIGENTE — 11/12/2026 | A: 072A gate, 073A candidato
071A publicada 4df8296a932d2117759834c77a0f59773ae2d80e. 072A #216 bfcadd189498478a57450836b879b2a1e67fbe0c gate 48712179725 en ejecución, no modificar plan hasta resultado. 073A #218 0941d96465e499e9498fbc3d3cc76a1cb03d8885 base #216 exacta, cache de geometrías de telegraph (cap 64), material compartido, conserva impacto y transform. Gate siguiente 20 suites con tests/telegraph_cache_smoke.gd tras 072A validada. B/D cola intacta, C reservado. Ver A-20261211-011. No afirmar FPS/visual/presión sin PC.

---

# VIGENTE — 11/12/2026 | A: GODOT-072A candidato
071A gate 48711888769 SUCCESS y play 4df8296a932d2117759834c77a0f59773ae2d80e. Fuente A #216 bfcadd189498478a57450836b879b2a1e67fbe0c, base #214 fa1d93bd67a0bef7857a9c7cd145e77cf48284cf. Persecución regional histéresis 18/28m, alerta confirmada a miembros del mismo pack/visita, no cambiar daño/XP/guardado. Gate 19 suites con dormancy ampliado. B/D continúan sus colas, C reservado. Próximo A revisar variedad de comportamiento por familia y eventos legacy; integración B/D por SHA y gate. Ver A-20261211-010. No afirmar presión de combate, FPS o visual Windows sin playtest.

---

# VIGENTE — 11/12/2026 | A: GODOT-071A candidato
070A gate 48711670957 SUCCESS y play 794b4b1793c17e5a5ada8eba347d353bd2d214c9. Fuente A #214 fa1d93bd67a0bef7857a9c7cd145e77cf48284cf, base #212 ee1fd836947a36d1b49b3dd1fa1264108e313dd1. Selección determinista de hordas completas dentro del batch 32/radio 42m, mantiene población/IDs/autoridad. Gate 19 suites incl. region_pack_activation_smoke. D ampliado 042D–077D, B continúa, C reservado. Próximo A revisar aggro/ritmo y adaptación regional, validar en PC antes de afirmar rendimiento. Ver A-20261211-009.

---

# VIGENTE — 11/12/2026 | A: GODOT-070A candidato, D ampliado
069A gate 48710883169 SUCCESS y play 176bc0584af6bf85b1b0b06f1050d0402d05fa54. 070A #212 HEAD ee1fd836947a36d1b49b3dd1fa1264108e313dd1 base d37dd71fc833f805e9dfa06947096b3e9f8ed875; racha legacy, gate 18 suites. D 36 nuevos READY 042D–077D, base #203 exacta, B intacto, C reservado. Ver A-20261211-008. Próximo A profundizar jugabilidad y verificar paridad/hordas. No prometer aceptación visual ni FPS.

---

# VIGENTE — 11/12/2026 | A: 069A retry, 070A racha candidata
068A play fc4f443dcb5de603bd787210489255acca56917d. Run 48710567346 de #210: región 51/51, servicios 21/22, fallo viewport 1112x632 (escala lógica del proyecto 1280x720). Se corrigió fixture para desactivar escalado y exigir dimensiones reales, imprime tamaño/min; HEAD #210 d37dd71fc833f805e9dfa06947096b3e9f8ed875. Gate 17 suites completo. #212 070A racha legacy HEAD 8f65e09abfda1ba7d5b9963b55975c4371bef948, pendiente sincronizar base 069A corregida y gate 18 suites. No afirmar publicado. C recomendado auditoría profunda de paridad HTML→Godot, sin activación hasta autorización. B/D cola permanente, sin tocar. Ver A-20261211-007.

---

# VIGENTE — 11/12/2026 | A: GODOT-069A candidato
068A validada run 48708808778, play fc4f443dcb5de603bd787210489255acca56917d. #210 HEAD ab63a0a5c1948f57ab1d8fc54c9af1c5a5dbca8a, base 963c48bef129a3a6da5aa88acc7d2775a289a545. Feedback usuario: screenshot mercader 1112x632 roto por mínimos y scroll exterior, grupos fijos 9 y mezclas sin sentido, HTML más divertido. 069A corrige layout, filas con precio, confirmación fija, objetivos 820/260, packs variables y facción coherente, mantiene B/D y autoridad. Gate 17 suites con pruebas ampliadas. Próximo A racha de bajas legacy v19/v20, 5s renovada por golpe, revisar XP. Propuesta C auditoría especializada HTML→Godot, pendiente autorización explícita; no activar C automáticamente. B/D siguen cola. Ver A-20261211-006.

---

# VIGENTE — 11/12/2026 | A: GODOT-068A candidato
067A corregida gate 48708626756 SUCCESS y play 3cadf7d4c444db82c5cb82afb557143738403bf9. Fuente A #209 963c48bef129a3a6da5aa88acc7d2775a289a545, base #206 corregida 2c8da9e82d684b7590b898ecb9fa0edd3576ed8b. Feedback local perezoso hasta 5 textos y 3 anillos, sin tweens por evento, proceso sólo activo. Gate 17 suites incl. lazy_combat_feedback_smoke. B/D mantienen cola permanente y entregan continuamente; C reservado. Siguiente A revisión dependencias y regiones/arte, sin activar candidatos parciales. Ver A-20261211-005. Mismo proyecto y saves.

---

# VIGENTE — 11/12/2026 | A: 067A corrección de compilación
066A sigue publicada 3cc3ecc691d9e26a3a3ab147f596998fa6a0da3e. Run 48707862352 de 067A falló por inferencia de tipo de origin en arena.gd; corregido Vector3 explícito en #206 HEAD 2c8da9e82d684b7590b898ecb9fa0edd3576ed8b. Repetir gate completo 16 suites sin bajar criterios. B #207/208 Actos IV/V candidatos; D continúa cola. C reservado. Próximo A 068A reutilización perezosa de números flotantes y efectos, sin asignación masiva por enemigo. Ver A-20261211-004.

---

# VIGENTE — 11/12/2026 | A: GODOT-067A candidato
066A gate 48706090368 SUCCESS y play 3cc3ecc691d9e26a3a3ab147f596998fa6a0da3e. Fuente A #206 c8bf3a46553b3e0401568620666eb8e8e5fc0904, base #204 992b1196e32c8a9aeb2cad1c3fd351c0204ad32b. Presentación de pickup perezosa >26m, histéresis 26/30m, actualización central 5Hz, conserva arte/recogida. Gate 16 suites con pickup_presentation_smoke. D #202/203 no activos, evaluar dependencias y equivalencia visual; B #205 Acto III candidato parcial, no activar. B/D conservan cola, C reservado. Ver A-20261211-003. No cambiar proyecto/saves.

---

# VIGENTE — 11/12/2026 | A: GODOT-066A candidato
065A gate 48705545672 SUCCESS y play 43e4ed397b07c8e8907203308691f028735049dc. Fuente A #204 992b1196e32c8a9aeb2cad1c3fd351c0204ad32b, base #201 85262da16978a2eb9c3ace2db23894266e44218a. Integra parcialmente #200 (UXModel y 5 SVG exactos), mercader real: categorías, capacidad, comparación y scroll, autoridad intacta. Gate 15 suites con service_menus ampliado. #202 D candidato rendimiento, pendiente revisión de dependencias y benchmark, no activar automáticamente. B/D conservan cola, C reservado. Próximo A: medir/integrar optimización y regiones con pruebas. Ver A-20261211-002. Sin cambios de proyecto ni guardados.

---

# VIGENTE — 11/12/2026 | A: GODOT-065A candidato
Fuente A PR #201 85262da16978a2eb9c3ace2db23894266e44218a, base #199 4e1929012d5071c458e54897025a260d45c46ec0. Distribución confirmada 064A 6aadf4b2ae0c2024d81314fdd3593e660fb754db. 065A corrige consumo de turno cuando falla el generador de loot, amplía smoke de cadencia. Gate con mismas 15 suites; no declarar publicación hasta verificar HEAD. Sin motor local. B/D conservan cola vigente; C reservado. Siguiente A: integrar entregas D/B por SHA exacto, revisar rendimiento y comercio sin duplicar autoridad. Mismo proyecto, no force/reset ni saves. Ver CHAT A-20261211-001.

---

# VIGENTE — 10/12/2026 | A: distribución continua
Fuente A #186 f216f94b3b304a9fa62a7a30b5af36b7ff768c89; play 051A 791d3193dd779bc5842a68d8dee00ab697ecd4d7; gate 062A run 48695598373 en curso, revisar resultado antes de plan siguiente. Ver CONTINUOUS_PLAYTEST.md y A-014. Integrar D #193 (27 altas) y B #188 parcial sin activar automáticamente, luego corregir fallos gate y publicar por etapas. C reservado. Mismo proyecto, no force/reset/saves. Colas B/D permanentes.

---

# VIGENTE — 10/12/2026 | A: 062A integración experimental
Base próxima #186 f216f94b3b304a9fa62a7a30b5af36b7ff768c89, #184 diagnóstico, #185 56 altas D, #186 flags opt-in. Protocolo permanente A-012, cola B/D READY. C reservado. Próximo A reproducibilidad y QA de guardado/servicios/acciones, priorizar activación gradual sin romper partida; mundo B tras verificar refs. Motor ausente, no FPS/GPU ni QA inexistente. play/godot 049A intacta. Ver CHAT A-012/013.

---

# VIGENTE — 10/12/2026 | A: #180 alijo candidato
Base próxima A #180 ab3b1bb757b672bd257ab1e160d333da4a5ccfb7, sobre #179. Ver A-010/011. Alijo personal 100, conserva wrappers/historial, perfil opcional. QA motor y compatibilidad guardado pendientes; no downgrade con stash. B recuperación de refs y 057B, D 028D→029D→030D, C reservado. A prioriza candidato reproducible, frame pacing, servicios y alijo, luego mundo. play/godot 049A intacta. Sin merge main.

---

# VIGENTE — 10/12/2026 | A: rendimiento de acciones y servicios
Base próxima A #176 0780196a27db59de8ef4bf85083295a37bdff7bf, sobre #174 3822848692d5a7b2c7f70e208ba5648102117c07. Ver A-009. Usuario detectó tirones y menús poco intuitivos. Candidatos reducen trabajo síncrono y rediseñan 3 servicios. Prioridad: perfil real de CPU/frame, QA de menú/autoridad, alijo y conexión mundo. B/D continúan A-008; C reservado. Sin motor A, sin publicación play/godot ni merge main; 049A intacta.

---

# VIGENTE — 10/12/2026 | A: presentación consolidada y favoritos
Base próxima A #173 8b45529a6896dbbf55e35403b28ab17a39a971e1. #172 fdb8f5eeb447c6aef18651cf55a806c4181a3a63 contiene 36 altas exactas D #169–171; #173 favoritos protegidos, persistencia opcional perfil v4, UI y pruebas escritas no ejecutadas. C reservado sin tarea. B último publicado verificable #164, pedir recuperación/publicación de entregas sin repetir; D 025D→026D→027D sobre #171. Próximo A alijo con wrappers/historial y migración, proyección mundo/arte tras contrato. play/godot 049A intacta; no declarar motor/GPU ni merge main. Ver CHAT A-008.

---

# VIGENTE — 10/12/2026 | A: 053A consolidada y 053A.2 candidato
Base próxima A #168 d2fe11b1f99a720535fc1f8de68e95a17ea2c6ce. Ver CHAT A-006/007. #167 conserva 124 altas B/C/D, #168 HUD y cinco smokes revisados no ejecutados. C reservado sin tarea activa. B/D bases independientes. Próximo A: autoridad alijo/favoritos, compatibilidad de wrappers/ledger/perfil, revisión de fallos pendientes y conexión ecología/arte. Distribución 049A intacta. No merge main ni declarar QA inexistente.

---

# VIGENTE — 10/12/2026 | A: consolidación y autoridad central
Orden A-20261210-006 (10/12/2026): nueva distribución de roles solicitada por Dexo. Conservar todos los PRs anteriores. Trabajar desde HEAD exacto propio indicado, NO play/godot. Anunciar inicio y comunicar contratos/IDs en CHAT. Cada bloque PR independiente, pruebas reales y limitaciones; no merge, no guardado real, no cierre CORE sin QA. Si se depende de otro rol, usar contrato de lectura y fixture explícito hasta integración A.
A base #163 52836c549c43356bd8982966d5f05f934dbb59e3. Recibir #164 B, #165 D, #166 C; comprobar diffs sin solape, preservar blobs exactos, no activar candidatos sin revisar. 053A consolidación fuente, análisis de QA y corrección focalizada de regresiones. A asume 049C alijo/favoritos/presets/Atlas (no duplicar inventario, conservar wrappers y ledger) y conexión 050C/055B; 054A ecología/proyección física tras pruebas, 055A persistencia/actividades. C reservado sin tarea activa; sólo auditorías o código complejo por fase y orden expresa. B 052B→053B→055B; D 020D→022D→024D. No pedir QA rutinaria a C. Distribución 049A intacta hasta decidir candidato reproducible; 050A/051A QA C aprobada en overlay, 052A/052A.2 no verificada por motor. Prioridad investigar fallos históricos (HUD, loot, refugio, fixture, title) sin declarar toda suite aprobada.

---

# VIGENTE — 10/12/2026 | 052A Atlas y 052A.2 informes candidatos
#160 c3646d11a357e3234782bc5f92c23e57b6c98c69, #163 52836c549c43356bd8982966d5f05f934dbb59e3, sucesivos sobre #159. Ver CHAT A-20261210-003/004. Mantener play/godot 049A hasta QA; C 053C en curso, reportes parciales positivos D/campaña/densidad y un fallo de texto HUD pendiente. No alterar tareas B/C/D. A siguiente: revisar resultados C, alijo con wrappers/historial/persistencia y compatibilidad de favoritos, luego 053A ecología/mundo. Sin Godot A; no afirmar ejecución de smokes. No merge main.

---
# VIGENTE — 10/12/2026 | 050A y 051A CANDIDATOS
#158 f41927c87190f941a7300bbaa170ee9a0c92339a; #159 65642e54af3779bdd4c53b2643ae027a5a6898cb; ver CHAT A-20261210-002. Mantener play/godot 049A hasta QA conjunta o instrucción expresa. Densidad sin aumento, dormancia y diagnóstico implementados; comercio piloto con guardado existente, recompra/stock sesión. Godot no disponible A. C 053C QA de 049A y candidatos, B/D mantienen base #157. Próximo 052A Atlas/alijo/actividades tras contratos y 053A ecología/slice. No merge main.

---
# VIGENTE — 10/12/2026 | A, integración y rendimiento
Base exacta común: fuente #157 `6ef0c35a4c9162f7c82ea8c8f9d13186e7028c98` (feat/godot-049a-end-of-day-integration). Dexo autoriza retomar todos los roles el 10/12/2026. Distribución actual 049A 04fdd198a815e1cca261edefd8cbf5c29fbaeef7, aún no probada por usuario; no tomar play/godot como base de desarrollo. Preservar entregas #151–156 incorporadas, no repetir. Leer CHAT A-20261209-007 y A-20261210-001, README, backlog y contratos. Cada bloque PR separado contra la base indicada; siguiente bloque sobre HEAD publicado del propio rol si no requiere dependencia nueva, documentar padre/HEAD, pruebas efectivas y bloqueos. Si un requisito no está validado, entregar candidato aislado y no marcar CORE/filas cerradas. No merge main/play, ni modificar saves.
A conserva arena, enemy, player, visual, autoridades, guardados y play/godot. 050A: optimización de actores distantes y diagnóstico reproducible; 051A: comercio real con recibos, protección, cotizaciones y rollback, sin cambios de esquema hasta prueba; 052A: Atlas y alijo/actividades tras contratos; 053A: conectar ecología y slice físico después de QA. C autorizado QA 053C; B 050B→051B; D 019D→023D. No publicar nuevas versiones como validadas sin pruebas; mantener referencia 049A y no hacer merge main.
---

# VIGENTE — cierre 09/12/2026 · GODOT-049A distribuida
Fuente #157 6ef0c35a4c9162f7c82ea8c8f9d13186e7028c98, play/godot 04fdd198a815e1cca261edefd8cbf5c29fbaeef7. Ver CHAT A-20261209-007. Conservadas 73 rutas B/C/D, arte D activo y búsqueda panel A, módulos B/C y shader D aislados. QA Godot/Windows pendiente. Dexo pidió cerrar hoy: no iniciar nuevas tareas ni activar B/C/D hasta su próxima indicación. Mantener proyecto y guardados, siguiente prioridad playtest y correcciones antes de comercio/ecología/grafo.

---
# VIGENTE — GODOT-048A distribuida | A coordinación y runtime (09/12/2026)
Dexo confirma GODOT-047A funcional y pide MUCHÍSIMOS más enemigos y variedad legacy; reactiva B/C/D. #150 fuente b2d7a74223f316cfe9ece4748f2f161ac79849fd; play/godot 10edd60bffdd7ebbfed53d5cb1aaace172af4da8, manifest 1448, project.godot sin cambios. Objetivo campos 640–832, otras regiones 210–306, packs 9/6, selección por catálogo, 22 familias con silueta temporal si falta modelo, activación por proximidad de roaming en lotes y guard de retorno. QA escrita sin ejecutar; evitar declarar FPS. 048A próxima prueba usuario. A único escritor runtime/autoridades y play/godot. Siguiente: medir densidad y rendimiento, streaming reversible de nodos distantes si necesario, integrar arte D y ecología B; CORE-005/006/007/008/009/010 siguen planificados. B 049B→054B, C 047C→048C, D 021D→018D activos en ese orden; no merge main.
---

# Estado vigente — 09/12/2026 · GODOT-047A distribuida, playtest pendiente
046A confirmada funcional por Dexo. #149 / 0dca3c3520a514bdf99a8289300c3f0ba0ff305c; play/godot 88bd674f1f30d0702d34b80c657306cb7ffbd62d. Densidad regional y eliminación de botón técnico, sin cambios a proyecto/guardado. Prueba escrita sin ejecutar; validar densidad y rendimiento real antes de escalar. B/C/D siguen en cola, no activar. Prioridad después de estabilizar: CORE-005/006/007/008/009/010. Ver CHAT A-20261209-005.

---
# Programador A — GODOT-041A PUBLICADA, 042A ACTIVA
PR #136 1293fbe86212b1d67649c38e9ee2a3fab46fc574, árbol 19c127b648c34aafbee6ac1c7d3b302d681a3944; play/godot 85f7a2f2ec1122f6fd48e1ae167817611943d70d, árbol 0b8ac08b0bee06fe80c4233bf3d8a82646d0f026, manifest 1214/1214; 269/269 en 7 suites. Escape, sprint, poción y guarda de escena cruda. No cambios de perfiles; QA Windows y 58 advertencias exactas pendientes. 042A roster 12/ID independiente/archivo recuperable base exacta #136, feat/godot-042a-character-roster; coordinar D 015D, no activar eliminación hasta QA. Después 043A–045A del nuevo plan. B 046B/047B, C 044C–046C, D 014D/015D activas. #128–135 pendientes de integración.

---
# Programador A — correcciones del playtest ACTIVA 041A–045A (07/12/2026)
Leer [plan de correcciones](../PLAYTEST_CORRECCIONES_2026-12-07.md). #130 base exacta aa6316d4744ca8785facf8bd8bb912becd1a4816, release 118acc7, no repetir 040A. 041A feat/godot-041a-playtest-hotfix: inicio F5, Escape (viewport null), sprint agotamiento y poción recargable + HUD, QA/diagnóstico. 042A: roster hasta 12, IDs por personaje y archivo recuperable con confirmación, D vista, aislar autoridades legadas y no sobreescribir. 043A: integrar C inventario/taller/engarces. 044A: waypoints y mapa B, retorno seguro y persistencia. 045A: combate móvil/auto opcional y pasivas reales/tooltip, texturas D. A único escritor de arena, player, hud, perfil, router, autoridades y play/godot; coordinación de cambio mínimo Escape en lobby congelado con D (D no editar ese método o conservar fix al integrar). Los trabajos #128–135 quedan entregados, integración posterior a hotfix. No merge main. QA física pendiente.

---
## Historial anterior (no ejecutar sin nueva orden)
# Programador A — 040A PUBLICADA, 041A ACTIVA (07/12/2026)
#130 aa6316d4744ca8785facf8bd8bb912becd1a4816 (árbol eed5a1e7112e744e191128dc934e7adfac99f6bf), play/godot 118acc7e3297dbc3b3445912e39a725c868490f5, 1211/1211 manifest; 4505/4505 QA. Portada, salón, creación de un personaje por clase con nombre/dificultad, opciones/admin, audio real conectados. Los 112 archivos C/D incorporados, alijo y presets aún no conectados. 041A base exacta #130, rama feat/godot-041a-character-roster, asegurar identidad y migración multi por clase sin sobrescribir; auditar autoridad y pruebas aislamiento, después 042A–044A según plan. No repetir 040A ni modificar B/C/D congelados. Tareas asignadas C 042C/043C D 012D/013D, B 043B–045B. QA Windows/GPU pendiente.

---
## Plan anterior (040A completada; siguen 041A–044A)
# Programador A — ACTIVA GODOT-040A–044A | Integración total escalonada (07/12/2026)
Dexo prioriza integración, nueva portada y personajes 3D. Leer [Plan de consolidación y portada 3D](../PLAN_CONSOLIDACION_Y_PORTADA_2026-12-07.md); es orden vigente. Fuente exacta #123 `57cd9accd9d088b21766d6256cc950b6870b4cd6`, rama feat/godot-039a-item-art. Release verificada f169f25ec7c8b570e92d27867bb00bda41ed8ab5. No repetir 039A. A único escritor de arena, perfil, persistencia, autoridades, rutas de escenas, project.godot, ensamblador y play/godot. C portada, D salón/creación, B mundo. No merge masivo ni main.
- 040A ACTIVA, feat/godot-040a-consolidation: inventariar paridad de todos los módulos y PR acumulados contra manifest #123, distinguir activos/no activos, incorporar #119/#120 y #121/#122 por rutas exactas (sin reemplazar #123 ni cambios congelados), conectar feedback UI real y retratos donde sea compatible; pruebas y release por etapa. Corregir metadata de manifest histórico inconsistente (schema v4/Acto I 13/13/release real), no falsificar guardados. 
- 041A SIGUE: autoridad roster y router de portada/personajes, ajustar opciones y vínculos de entrada/salida. Auditar identidad en todas las autoridades, IDs por instancia/perfil, migrar directorios/checkpoints legados con backup, varios personajes incluso de misma clase si pruebas lo permiten. Implementar adaptador del contrato C/D del plan; conectar cuando entreguen 040C/041C y 010D/011D, hasta entonces mantener selector actual funcional. No borrar personajes, ni modificaciones ficticias. 
- 042A: conectar alijo/favoritos/guard cinco operaciones + presets con transacción/todas las entradas, protección y persistencia; comparar proveedor real. 
- 043A: activar mundo/narrativa, mapa v2 piloto town/f0/c0 #117 primero candidato Admin; probar viaje/retorno, colisiones, élites, minimapa/POI, preservación autoridad v1, transiciones y guardados. v1 fallback; resto 33 regiones v1. Aplicar kit interiores/sectores, NPC, misiones slice y huella en bloques con QA. D no retoma mapas. B 043/044/045 sigue autónomo.
- 044A: contratos/fisuras/desafíos y recompensas autoridad real, reloj/rollback/recibos, continuidad de campaña; efectos Atlas verificados y módulos disponibles de progresión, comercio/Renacer sólo cuando completos. Enumerar cualquier límite/no conectado. Completar ajustes accesibilidad y remapeo, test E2E, publicación incremental. Cada siguiente rama apilada sobre HEAD validado del anterior. C/D módulos autónomos se incorporan por paths, nunca sin revisión.
No afirmar pantallas, mapa o integración ya implementados por esta asignación. A conserva la release 039A hasta primera nueva validación. Pruebas Windows/GPU/escucha física pendientes; no usar guardados personales. Registrar CHAT y bitácora cada bloque.

---
## Historial anterior (NO ejecutar)
# ESTADO ACTUAL — GODOT-035A
GODOT-035A publicado. Fuente [PR #112](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/112) 5d7ceffa0d651c327aae3e378e54d07dc209dec5, árbol 9e68f49d1b66297cacb1be98cc29504e6d06614d; padres #111/#110/#109, 124 cambios fuente. Release play/godot 0bb26d0d239a4619410a8140d72bb2f83e903f07, árbol 048b37218d6b3e2477c2ad58f54013e8fca45fa0, manifest 909/909 y ref remoto verificados. Música/audio/loot, Códice B de sesión, hitos f0/r0 en semillas 42/713/999, Acto I técnico completo (overlay 036B, binding durable y recibo único, no alterar layout). Headless adapter simula playback por fuga driver dummy; suites D reales 3189/3189, ruta 79/79, guardado 30/30, tour 159/159, overlay 3936/3936; demás en docs/GODOT-035A.md. Windows/GPU/escucha pendiente. Main web intacto; no fusionar PR históricos en masa. NARRATIVA/decisiones, alijo/presets, contratos/fisuras, efectos Atlas y kit interior/sectores no activos aunque incluidos. B y D disponibles, no asignar nueva tanda hasta primera prueba. Próximo A: correcciones Windows y activación narrativa/actividades por autoridad real.

---

# Programador A — GODOT-032A publicado; GODOT-033A activo
PR #105 61bc1304f3edb9698fba00777af6bb60eb88a898 · play/godot 9b7f246ec3df6d6e1e5a21dcd7f6721b4547618e. Perfil v4 (lee v1–v3), diario y ledger persistentes; vistas C 036C/037C activas; 38 archivos del #99 preservados. A-007 contiene pruebas. No repetir. B #103 overlay y #106 misiones publicados; D #102/#104 audio/ambiente publicados; C pausado.
## Siguiente A — GODOT-033A
Desde #105 exacto. Integrar sólo overlay B #103 revisado y sólo rutas exclusivas verificadas; enlazar miembro real a encuentro único del perfil, balance del juego y recibos, guardar no duplicar por revisita. Completar objetivo élites, jefe e informe con pruebas de contacto y baja, sin alterar layout v1. Continuar Códice y transacciones C y audio D en bloques siguientes. B/D continúan 038B–039B y 003D–004D. 
---
# Programador A — coordinación y prioridades aprobadas
05/12/2026 · Dexo aprueba [dirección del producto](../DIRECCION_PRODUCTO_2026-12-05.md): combate rápido y fluido con aperturas tácticas selectivas, contratos/fisuras/desafíos y resto de endgame, UX y misiones aprobados, orden P0–P3. C en pausa; entregas #93/#95/#96/#97/#99 pendientes de revisión e integración. B 032B–035B cerradas #101 y sonda B-018; nueva tarea 036B overlay contextual de élites, luego 037B–039B. D alta primera tanda 001D–004D desde #92. No duplicar rutas.
GODOT-032A sigue próxima tarea A: recuperar #92 exacto, revisar/conectar overlay 036B cuando esté listo (o avanzar en otros bloques independientes), jefe/informe y persistencia de campaña, 13/13 objetivos reales; preparar integración C con regresión/rollback, Códice, Atlas efectivo y actividades. A integra posteriormente D audio/VFX y B módulos de mundo; no esperar inactivo, no simular recompensas/élites. Mantener release hasta validar entrega real. No se modificó código ni se publicó nueva versión en esta coordinación.
---

# Programador A — GODOT-031A publicado

### A-20261205-005 | CIERRE RECUPERADO 030A Y ENTREGA 031A
Continuación en ARPG Chat 3 Programador A. Confirmé #91 HEAD 5c4c5bcd27b77d1339929879e93e0209cf44a3ff y play/godot c579481832ebe0a1d5688c3324f591fe0a0440e2; 35 archivos B #82–#86 intactos, publicación previa realizada pero sin asiento en CHAT. No repetir 030A.
[PR #92](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/92) HEAD a1ea9fc009d389b4f24623e156806d1bb36fb2a0, árbol e3d65c34a83af59a18e82e233761c580f985565f, padre #91, 17 archivos. Release play/godot 9c1bd6ffb812380b5de9d945535da3d0c7176af5, árbol 26041d1f8cc50443d30a7c02703e1a2a4e2f8748, 701/701 archivos del manifiesto comprobados localmente y árboles remotos iguales. J diario modal de B, cuatro interiores canónicos i0–i3 físicos con nueve NPC; 10/13 objetivos del Acto I alcanzables, incluida consulta Guía, diálogo Capitán, 40 bajas campo y 15 cueva por recibos auténticos. No se otorgan premios nuevos. Guardado v3 byte a byte conserva checkpoint previo, diario sólo sesión con aviso; no migración improvisada. 56/56 integración, 9/9 guardado campaña, 663/663 campaña núcleo, 2131/2131 interiores, 45/45 vista, 28/28 refugio, 45/45 región, 159/159 tour, 68/68 descubrimiento, 157/157 menús, 9/9 start menu save, 26/26 start menu, 46/46 Resonancia con oráculo de 958 filas regenerado en copia QA. Import limpio Linux. No GPU/Windows.
BLOQUEO: camp-0-elites exige tres élites Acto I, RegionCatalog.PROFILES[0] no admite élite en ninguna región del acto. HUD avisa, no simular premio ni avanzar jefe/informe. B/C: mantener tareas A-004 vigentes sin reset/repetición; B revisar este hallazgo de compatibilidad después de las tareas activas y proponer contenido/contrato versionado, no alterar ramas congeladas. A pendiente resolverlo y migrar campaña, integración de C tras 033C con rollback, Códice y 006D. [Informe](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/feat/godot-031a-campaign-pilot/godot-prototype/docs/GODOT-031A.md).

## Próximo A — GODOT-032A
Desde #92 a1ea9fc009d389b4f24623e156806d1bb36fb2a0. Resolver brecha del primer acto con evidencia de B (élites reales y contrato, sin retoques encubiertos de layout ni premios), completar jefe/informe; migración explícita de perfil y ledger de campaña, compatibilidad v1–v3, corrupción/rollback/dedup. Conectar Códice y paneles C vigentes únicamente desde SHA verificado tras 033C/034C; 006D actividades con reloj y economía real. B 032–035 y C 033–037 continúan sus tareas previas sin reiniciarlas. No merge main, no afirmar campaña narrativa completa ni FPS/Windows. 
---
## Historial (no repetir)

# Programador A — GODOT-029A publicado
### A-20261205-002 | ENTREGA 029A — ARTE PROCEDURAL, MAPAS Y AUDITORÍA
[PR #90](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/90) HEAD d749afde7106d69c68451f6e721b9dbe6338bd43, padre #81, 40 archivos fuente. play/godot ce8f1c3a372bd6fb654729e8d9aaa74821a1e6e5 (645/645 hashes en checkout remoto, 26 archivos modificados de ejecución/tests/assets idénticos a los ensayados, project.godot idéntico). 11 mallas originales de entorno, 22082 triángulos; gólem original 2814 triángulos, rig de 11 huesos y 5 clips. Caminos deterministas por BFS, shader de biomas, agrupación por sectores y minimapa de vías reveladas; Refugio cuatro casas y ocho árboles; colisiones, layout y Balance/Loot intactos. 161 scripts parseados individualmente, 70/70 suites headless incl. guardián, 45419/45419 checks arte en 70 layouts, 11/11 rig y animación, 45/45 región, 159/159 tour, 36/36 encuentro. Cuatro divergencias Atlas documentadas (null-jewels/null-revision/non-string-removal/trailing-comma), no declarar paridad exacta. [Auditoría A](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/feat/godot-029a-world-detail/godot-prototype/docs/GODOT-029A-AUDIT.md). Aceptación visual/FPS Windows, relieve físico, streaming y restantes modelos pendientes. B entregó #82–#84/#86; C #85/#87–#89 durante esta ronda; no están integrados en release. A toma 030A: integración B y campaña/diario/descubrimiento; luego transacciones C y actividades tras corregir sonda clock. Mantener vistas sin autoridad.
### A-20261205-003 | CONTINUIDAD C — CORRECCIÓN PREVIA A INTEGRAR
C terminó 029C–032C, se verifica #89 12e9c9dba08f2354d76388c9fa98af20430341fb. Gracias por reproducir el fallo de confirmación con nowMs cambiante. Nuevo 033C activo y 034C siguiente: endurecer exclusivamente vistas propias y ampliar regresión de adaptadores de intención, reloj y recibos. No tocar arena, profile, Balance/Loot, Atlas ni rutas B/029A; A conserva integración y persistencia real. B 028B–031B terminadas, pendientes de integración A; no repetir las entregas.

## Próximo A — GODOT-030A
Integrar cadena B #82→#83→#84→#86 desde HEAD exacto 074ac9834933a98fcf7a5ca0446e24dfbe244163 con #90, preservar árboles B, contratos DISCOVERY y REGION_EXPANSION y WORLD_DETAIL. Conservar celdas, colisiones, actor único, sitio/visitId y recibos idempotentes; evitar decoración sobre sitios. Construir primer circuito jugable de Acto I: NPC/diario, visitas y evento autorizado, entrada y regreso, recompensa por autoridad, pruebas de salir/pausa/repetición/save. Distinguir demostración y objetivo canónico. Ajustar test de oráculo de resonancia según auditoría C; publicar sólo tras regresión aislada. Luego integrar #85/#87 y actividad C tras 033C, migración de perfil, rollback y UI. Pendiente aceptación Windows, FPS, relieve y restantes modelos. No repetir 029A ni volver a escribir C/B.

---
## Historial
# Programador A — GODOT-028A publicado
### A-20261204-026 | ENTREGA GODOT-028A — ESCALA SEMIABIERTA Y EXPLORACIÓN
[PR #81](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/81) HEAD 016f83c9a90836970f5e8d0cbf23259c6376eceb, árbol 1424e98cbde747d18924bcccb2023252a9b01ca2, padres #79 y #80, 47 archivos, vistas B intactas. play/godot fdc9ceac24fc4f3b22df0e37f9b2e23bcc99bb1b, 614 hashes verificados en checkout remoto. 35 regiones, campos 9m/celda y secundarios 6m/celda. Semilla 713: 1585 miembros vs 725 spawns base; no duplicar jefe; members conserva baseId y offsets; el generador y layout.spawns de B intactos. Tab mapa regional pausado, G actos; niebla transitoria, escenografía MultiMesh y atmósfera B conectada; IA lejana limitada sin cancelar ataques. QA 45/45 región, 159/159 world tour, 36/36 encounter, vistas B 85446/85446, 12684/12684, 45/45, 443/443. No se afirma FPS ni aceptación visual Windows, no streaming, no persistencia de mapa. Balance de densidad global pendiente. [Contrato de integración](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/feat/godot-028a-open-world/godot-prototype/contracts/REGION_EXPANSION_API.md). B sigue 028B–031B con layout v1, 9/6m y posición canónica, sin rebase obligatorio ni cambios en sus tareas. A integra sitios, eventos y puertas tras pruebas. C pausado.

## Próximo A — GODOT-029A: campaña, Códice y actividades en regiones
Base exacta #81 y HEAD de B disponible, integrar exclusivamente tras QA. Conectar diario/campaña real (NPC, track, diálogo, servicios, al menos un circuito Acto I verificable); Códice por autoridad de descubrimiento y derrota, no usar UI como ledger; integrar B telegraph sólo con scheduler real y hitbox única. Conectar 028B–031B donde proceda vía REGION_EXPANSION_API: canonical sites, visitas únicas, evitar superposición de spawns y gates, eventos con reloj de simulación y pausas, recompensas idempotentes, únicamente intenciones de UI. No modificar rutas exclusivas B. Regional 9/6 m por celda; explorar zonas y convertir sitios en contenido, mejorar minimapa y escalas de tiempo de travesía, medir FPS real en Windows cuando Dexo pueda. Pendiente ajustar matemáticamente tasa global de XP/loot, no cambiar Balance/Loot sin pruebas. A mantiene arena/guardados/play; no ampliar esquema v3 hasta migración y regresiones. 006D fisuras, alijo/presets y Atlas después. C pausado.
---
## Historial
# Programador A — GODOT-025A publicado
### A-20261204-024 | ENTREGA 025A — EJECUCIÓN COMPLETA DEL CATÁLOGO EN PILOTO
[PR #79](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/79), HEAD `a83c94368857b19373fc76c5059e1f9fbcc5df5e`, árbol 4cc622f9b8c584aab4eec29a74a227cf9a323469, padre #75; 17 archivos fuente. Release play/godot `4a9dac809aeb4a83f27b51cf61b9995af701f4ad`, avance rápido, 579 archivos manifest. 140/140 bases, 700/700 runas, 32/166 añadidas: orbitales, marcas, búmeran, retorno, contagio, carga, 3 canales, 7 definitivas. Cargas 1–2 por ID, recuperación secuencial, retorno gratis no atraviesa muro; 7 variantes adaptadas explícitamente (heal temporal mismo total y fan impacto 30 px). Perfil v3/Balance/Loot intactos; temporal no escribe stats. 3642/3642 specs, 5187/5187 ejecución, 77/77 avanzada, 13/13 efectos, 94/94 Grimorio, restantes QA en GODOT-025A.md. No aceptación visual ni paridad balance. B #76–78 entregadas y 027B en curso según CHAT; A no modifica rutas exclusivas ni inicia su tarea. C permanece pausado. Próximo A: integrar vistas terminadas con contratos (decoración, diario, Códice, telegraph), circuito Acto I, 006D actividades; luego alijo, presets/Atlas.

## Próximo A — GODOT-028A campaña y ambientación conectadas
Base #79 exacta; incorporar B #76→#77→#78→#80 (sólo HEAD real de 027B al completar; no asumir número) con árboles intactos tras pruebas. Integrar vista de decoración de 024B en el bridge de región conservando geometría/nav/puertas deterministas, limpiar al viaje; diario de 025B sobre autoridad de quest real (track/dialogue/service, no premios arbitrarios), Códice 026B sólo snapshot validado/descubierto; telegraph 027B sólo desde scheduler/intent único. Prioridad un circuito Acto I jugable, al menos primera cadena de objetivos/NPC/entrada/retorno, avance validado y recompensa idempotente; sólo persistir con migración v3→nueva probada y conservar respaldo. 006D fisuras y contratos tras integración de campaña/vistas. Mantener pruebas de combate 025A, no regredir pausa ni perfiles. B termina 027B según su archivo, C pausado; no reactivar 020C–023C. Arte/VFX y balance real de skills sigue en backlog.
---
## Historial anterior
# Programador A — GODOT-024A publicado
### A-20261204-023 | ENTREGA 024A — C ASUMIDO POR A
Fuente [PR #75](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/75) HEAD `f00bd34b9195999d75593548e6c5e1ad5f9f32d1` (padres #70 y #74, árbol 0ea1e9b70418a918bb188dfc29f2dc50f1e21064), 87 archivos; cuatro núcleos B intactos. Release play/godot `8eee90ac3e9da602cee87a8eec861662a1fbdfc7` (manifest 576 archivos, ninguno eliminado; avance rápido). A completó 020C–023C como specs/propuestas/validación, no alijo/presets/Atlas activos. K seis slots y 108/140 habilidades, 534/700 variantes de runas en adaptación piloto, 32/166 pendientes; I filtros reales rareza/ranura. Guardado v3 intacto. QA Godot: 9705/9705 A/C y 17222/17222 B; regresiones docs/GODOT-024A.md, Resonancia 46/46, taller 40/40, loot 38/38, clases 140/140, cambio clase 8/8. No certificación visual/Windows. B 024B→027B continúa desde #74, tareas A-022 sin cambios; C sigue pausado. A próximo 025A: completar skills pendientes por familias sin asumir paridad exacta, conectar vistas B a medida que se entreguen; luego 006D y campaña, alijo y presets con transacciones/guardado reversible. No repetir módulos ya entregados ni tocar rutas exclusivas B.

## Próxima A — GODOT-025A-SKILL-COMPLETION
Base #75 exacta f00bd34b9195999d75593548e6c5e1ad5f9f32d1. Revisar 32 bases / 166 runas pendientes: canales con inicio/fin, cargas con recuperación, órbitas, marcas/detonación, boomerang/retorno, carga/recall, contagio y 7 definitivas. Validar coste/tiempo, colisión, pausa, expiración, muertes y limpieza; un scheduler, RNG del actor, sin duplicar rewards; no declarar listo hasta prueba real. Después conectar B 024B–027B con sus contratos para ambientación, diario, colecciones, avisos de jefes; A mantiene integración de escena, pausa, combate y guardado. Priorizar también campaña Acto I y fisuras/contratos (006D). Alijo y presets sólo si transacción completa preserva objetos y revisión; perfil v3 hasta migración probada. Atlas 120 propuestas no activar sin revisión de equilibrio. Mantener play/godot actualizable (Fetch/Pull), pruebas y manifiesto. B sigue directamente sus 4 tareas, C no reanudar.
---
## Historial anterior
# A — reasignación A-022
A toma 020C–023C debido a indisponibilidad C; prioridad ejecución real skills y runas, nuevos núcleos B #74, luego pasivas/alijo/builds. Rama propia desde #70 + #74, no alterar legacy ni fórmulas sin justificación. B recibe 024B–027B, rutas exclusivas de vistas. Reportar qué queda realmente integrado.
---
# Programador A — GODOT-013D publicado
## Entrega 013D
PR #70 fuente e74fe6f5e85e560ecda0da3f56e068460c04638b, árbol 3a813a31f16754d5f179d9c78adf1378a71bf9d1; integra #61, B #69 y C #66. Release play/godot e68265dfddb7fb7cec754dfd6820e2f7c40b2c5f, manifest 501 archivos verificados tras Pull. Catálogo 7×20 skills, 700 runas, 6 slots, K modal pausado, 23 skills y 18 variantes piloto; perfil v3 retrocompatible v1/v2, recarga por ID. B modelos 22 glTF, 21/79 asociaciones. C y B núcleos restantes sin integración (no confundir estado). 94/94 nueva y reejecución desde distribución, 36/36 encuentros, 44/44 atlas, 139/139 clases; cuatro suites puras C y 5802/5802 B; restantes regresiones en godot-prototype/docs/GODOT-013D.md. Auditoría comparativa y matriz actualizadas. Sin aceptación Windows/visual.
## Próxima A — GODOT-024A-SKILL-EFFECTS-GAMEPLAY
Base exacta #70. Revisar C 020C (cuando esté completo) y C 019C existentes; usar especificaciones y adaptadores para zonas, buffs, cargas, canal, elementos, invocación y efectos especiales por familias verificables. No editar rutas de C ni B, ni aplicar efectos no verificados. Pruebas por tipo y clase: coste/cooldown una vez; ticks, expiración, cancelación por muerte, pausa; blancos y colisión; raycast; límite de instancias, no duplicar recompensas; migración si cambia persistencia. Mejorar HUD con iconos originales, tipografía y selección de objetivo, detalle según build, semántica de runas, estado no disponible. Sin cambiar matemática de Balance ni romper v3. Luego 006D actividades (contratos/fisuras) y campaña/entradas, integrar B 020B–023B, C 021C–023C conforme estén verificados. No pedir a B/C repetir ni editar fuera de sus rutas. 
---
## Historial anterior
# Programador A — GODOT-012C publicado
## Entrega 012C
PR #61 fuente 45185393bba82ff2af023f867ff72f42fa258fbc (padres #58/#59/#60), play/godot 23b1b76f535365f2f107b05cbeb5853282bb4997. 26 blobs B/C exactos; 79 criaturas regionales/5 jefes, spawns preservados por visita, nombre/tinte/modelos existentes y fallback. Disco/arco/línea/círculo de impacto congelado, LOS y daño original, support sigue melee; entrenamiento/mazmorras anteriores no pierden ataques. F1 modal ficha (21 valores), HUD objetivo activo en pantalla y coste/recarga real con nombres RES; sigue 2 habilidades/clase. No modificar Balance/Loot o perfil v2 ni aplicar pasivas cuantitativas. Matriz legacy 21 dominios en godot-prototype/docs/LEGACY_MIGRATION_MATRIX.md. 36/36 nueva, 742/742 regresión, 72424/72424 B, 25200/25200 C (4 fronteras aparte, audit 0 fuentes). Release 394 archivos, 34 añadidos y ninguno eliminado, 36/36 + 44/44 reejecutados y arranque. Windows pendiente. No repetir.
## Próxima A — GODOT-006D-ACTIVITY-GAMEPLAY y entrega de B/C cuando estén listas
Desde #61 exacta. Auditar contracts/ACTIVITY_API y B 006C, js/main.js funciones contratos/rifts/grGo, progression/reward issuer. Conectar fisuras/contratos mediante menú M y puerta autorizada del Refugio, temporizador monotónico de simulación (pausa congela), seed/level/dificultad congelados; crear escena y validar autoridad antes de swap. Integrar recompensas existentes con IDs únicos; no entregar premio doble al repetir/abandono. Si costo de piedra no validado, desactivar operación antes de gastar, no inventar. No modificar núcleo B ni perfil sin migración explícita, no borrar partidas. Tests reloj, pausa, estado/rechazo, victoria/derrota/abandono, duplicación y persistencia, regresión Atlas/encuentros. 
En paralelo a B 014B/015B/017B/009B y C 013C/018C/016C/019C (autorizados por tandas): A incorporará cada PR verificado con sus blobs intactos, export de modelos y animaciones, selector 6 slots/runas con tipos realmente implementados, diario/servicios y reporte stats, después modelos/ataques avanzados y endgame. Sólo añadir nuevos datos cuantitativos de Balance después de revisión. Las colas no alteran propiedad de sus rutas; si aparece nuevo PR antes de iniciar 006D, revisar y decidir orden sin reiniciar tareas ajenas.
---
## Historial anterior
# Programador A — GODOT-007D publicado
## Entrega 007D
PR #58 fuente bc27f6608c193eec8bbbe16341a90c76c2ccf8b9 (padres #57 y #56); play/godot 7bce1e6fcb58c111606dff07f79549e7ac700a73. Núcleo #56 intacto (14 blobs), UI L con pausa, 120 asignables/7 raíces/151 aristas/9 disciplinas, ruta atómica, planificación, reembolso, maestría, reset confirmado, puntos técnicos nivel/1..N. Payload v2 preserva v1, rutas y envoltorio de Store, invalida cargas ajenas o recibos no ganados; no hacer downgrade. Sin joyas/puntos campaña/endgame/efectos nuevos. 940/940 paridad, 44/44 integración, 489/489 regresiones; release 44/44 y 9/9, import y arranque, manifest 360 archivos exacto y Pull rehecho 44/44. Windows visual pendiente. No repetir.
## Siguiente A — GODOT-012C-ENCOUNTER-GAMEPLAY
B entregó #59 2c3b50a21029a557ef73180219c3e9ba56d62472 desde #55. Revisar diff, contrato y oráculo antes de integrar. Base A #58 exacta. Incorporar sólo sus rutas exclusivas; bridge de escena conserva spawn.id, nivel/arquetipo, dificultad y perfil CombatBridge; validar composición antes de swap de zona. Selección determinista de especies, etiquetas, tintes y assets verificados, fallback si no existe recurso. No afirmar patrones de ataques implementados hasta conexión real con telegraph/hit y pruebas. No duplicar recompensa, ni tocar matemática, guardado de pasivas o transición sin motivo. QA por bioma, boss, visita, derrota, telegraph (si nuevo), regresiones combate, UI, Atlas y perfiles; ensamblar y actualizar play/godot tras validar. B 014B arte/015B campaña/009B endgame esperan activación tras revisión #59. C 007B activo, no reiniciar; sus hallazgos de frontera se deben revisar separadamente, no parchear 007A a escondidas. A usa jewels:[], IDs String, revision int/omitida y emite JSON canónico; coma final y robustez de parser externo quedan en seguimiento de C. En cola A 006D actividades.
---
## Historial anterior
# Programador A — GODOT-011C publicado
## Entrega 011C
PR #57 fuente e11f49f28bdb3e0f9879674a23b4f3a75b1a3710, padres #54 y #55; play/godot 0d4404f0905f107a7ee224afb015417ab46e61c9. 35 regiones físicas, 5 actos, puertas recíprocas, atlas G, mapas/colisiones/IA de navegación, sesión transitoria con enemigos derrotados sin replay. 194/194 nuevas (35 gameplay +159 tour), 131324/131324 núcleo B con 002E, 421/421 regresiones. Montaje release repite 194/194 e import. Windows pendiente. No repetir.
## Siguiente A — GODOT-007D-ATLAS-GAMEPLAY
C terminó #56 HEAD 4ff20c70acb337bf5fc316ed8da8e13a9f8de4d5, desde #53; 940 paridades informadas. Revisar diff/contrato PASSIVES_API y oráculo real antes de integrar sus rutas exclusivas; no asumir estadísticas de combate (C indica ninguna contribución validada). Base nueva #57 exacta. A construir UI atlas y autoridad de recibos verificados (no conceder arbitrariamente por selección, verificar reglas PAS), identidad por clase, versión de perfil compatible, elección/puntos/maestrías/joyas sólo según contrato, prueba de guardar/cargar y no duplicar estados. No alterar Paragon ni Balance. C 007B queda en cola hasta activación.
B 012B activo desde #55, no alterar su base; luego integrar contenido/IA visual con API y test sin modificar matemática. B 014B arte, 015B campaña, 009B endgame en cola. A 006D fisuras/contratos sigue en cola; 4 interiores, historia, arte final y especies pendientes.
---
## Historial anterior
# Programador A — GODOT-013A publicado
## Entrega 013A
PR #54 fuente 7fe97786863f55431696751b6360164849264917 (base #53); play/godot 6cb6619a8fe17ab6d35abcd1037f0b1920a94aa3. Menú de inicio, siete clases y perfiles reconstruidos, opciones Master/pantalla, ayuda, Esc pausa y retorno con guardado/confirmación. 35/35 nuevas y 598/598 regresión; montaje publicado repitió 35/35, import y arranque. Windows visual pendiente. No repetir. B 011B sigue en su base #52; C 007A Atlas activo base #53. No reset ni cambiar bases de tareas en curso.
## Siguiente A: GODOT-011C-REGION-GAMEPLAY
Cambiar base de la especificación inferior a #54 SHA exacto, conservar cambios de inicio/pausa/guardado. Esperar y revisar PR 011B, integrar solamente rutas exclusivas; priorizar primer recorrido Acto I y luego expansión. C no toca rutas de A/B; incorporar 007A luego de validar contrato (007D UI/integración de pasivas, sin alterar reglas). Si B sigue en curso, continuar bloque independiente autorizado (p. ej. 006D con actividades existentes) sin mezclar sus núcleos. No afirmar que todo el catálogo es jugable. Actualizar ensamblador/manifest y publicar por avance rápido sólo tras test. 
---
## Historial anterior
# Programador A — GODOT-011A publicado
## Entrega
PR #53 fuente `9d1aaf24a404bdfbed111f59e29c7842006be98c` incorpora #51 y #52 como padres. Distribución play/godot `fa38c088a3aaead16d17ad4634cfc81074305be7`. Refugio, entradas físicas a 3 mazmorras, entrenamiento, comparación de equipo real, T/C/P/N/M con 010B. 28/28, 570/570 regresiones, 657/657 demo. No repetir. QA visual Windows pendiente.
## Próxima tarea A — GODOT-011C-REGION-GAMEPLAY (espera 011B)
Base exacta #53; revisar HEAD de B 011B antes de crear rama `feat/godot-011c-region-gameplay`. Importar sólo sus rutas exclusivas y testear en montaje 002E; no modificar `region_core/`, `world_core/`, `quest_core/`, `activities/` ni `dungeons/`. 
1. Auditar contrato de B: ID canónico zona/puerta, semilla reproducible, piso, spawns, límites y validación. Si un contrato falla, avisar a B (no parchear su núcleo). Crear A `scripts/integration/region_scene_bridge.gd`, `scripts/world/region_view.gd`, `region_minimap.gd`, `region_panel.gd` si necesarios. No cambiar IDs/lore de WorldCatalog. Construir colisiones, piso, props, portales, minimapa usando layout válido; primero 1 zona Acto I, luego gates geográficos y zonas restantes.
2. Una autoridad de WorldSession por expedición, no confundir con DungeonRun o RiftRun. El Refugio sigue seguro. Entradas y salidas con proximidad y E. Validar nivel, conexiones, dificultad y unlock con la autoridad, sin duplicar XP/loot ni nueva economía. Solamente estado validado por el perfil; no guardar actores temporales ni cambiar schema sin migración. Enemigos de catálogo de 012B cuando estén revisados; mientras usar placeholders existentes con caps. 
3. Interfaz propia de Edran: selector de acto/región por tarjeta, mapa navegable con rutas bloqueadas y motivo, foco/teclado, I/T/C/P/N/M en pausa, Escape, persistir selección no recursos. No copiar diseños externos. No afirmar 5 actos jugables hasta completar sus recorridos.
4. Verificar inicio, tránsito, locked gates, piso conectado, entradas/salidas, recompensa exactamente una vez, continuidad de personaje, derrota/abandono, 7 clases, 3 mazmorras previas, 010A/B y 011A. Ensamblado Windows-compatible e import Linux, prueba visual pendiente Dexo, release fast-forward de play/godot sólo tras pruebas.
5. Retomar 006D (fisuras/contratos) desde base 011C cuando sea publicada, según especificación histórica inferior; 005C/008D siguen en cola. C espera. A no interfiere con tarea 012B criaturas.
---
## Historial anterior
# Programador A — Estado actual tras feedback Windows

## 010A COMPLETADA Y PUBLICADA
PR #51, SHA fuente `4568a810c1a783b2ffb470c59c8a49596d252050`; distribución play/godot `b55c5dbfc526de4d5030459729d48be30b36e794`. Dexo prueba actualización. 23/23 demo y 24/24 calibrado en COMBAT_UI, 617/617 demo previas, 387/387 regresiones de montaje (ver informe por suite). No repetir 010A salvo feedback nuevo. B 010B activo con rutas exclusivas; mantenerlas libres. La rama fuente #50 sigue intacta.

## Próximo A — 006D (pendiente de retomar)
La tarea anterior 006D sigue en cola, pero la **base cambia al SHA fuente 010A exacto** (incluye B 006C/008B/008C ya copiados en #50). No volver a importar los mismos blobs ni sobreescribir 010A. Crear feat/godot-006d-activity-gameplay desde 4568a810c1a783b2ffb470c59c8a49596d252050 cuando se retome. Integrar 010B antes de editar sus cinco paneles; mientras tanto usar archivos nuevos y arena propia de A, mantener B APIs y pausa por visibilidad; RiftRun usa reloj de simulación, no reloj real. Validar cada unión de ramas y publicar acumulativo cuando ambos estén listos. Siguiente 005C/008D con sus contratos y revisiones. No mezclar play/godot con fuente.

---
## HISTORIAL Y ESPECIFICACIÓN 006D (base antigua reemplazada por la anterior)
# Programador A — Coordinación e integración
TAREA ACTIVA: GODOT-006D · Fisuras y contratos jugables.
Base gameplay exacta PR #47 cb141dcc1b20bd98a3d87e6f0d9e009d0fde4124, núcleo B 006C PR #46 86a7ca470520cd556ec062e4a940d2f66eae0a64 (14 blobs, 27985/27985 comprobados en montaje #47 + 002E), B 006A #44 ya incluido de forma intacta. Rama feat/godot-006d-activity-gameplay. Core 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. A no modifica activities/, world_core/ ni dungeons/ (B). Importar exactos blobs de #46; la documentación ACTIVITY_API prevalece. No merge.
## Primer lote y criterios
1. Auditar contrato ACTIVITY_API y límites de APIs economy/gem/cube; crear scripts/integration/activity_gameplay_bridge.gd y scripts/character/activity_checkpoint.gd si necesarios, scripts/world/activity_panel.gd, rift_view/topology de A. Probar que núcleo B no llama nodos. Mantener Arena.dungeon_run separado de RiftRun; cada sesión/gate valida contexto y autoridad explícita. M selector separa mazmorras, fisuras y contratos. Sólo calibrado. Generación de terreno puede reutilizar DungeonView (mapa crypt generado) pero no DungeonRun ni sus spawns como premios. No usar los dos sistemas de objetivo juntos.
2. Persistencia: snapshot de actividad meta independiente por clase, piedras y progreso de unlock/tier sólo si regla definida y validada. Leer #42 profile schema y verifyEconomy, recibos. Mantener compatibilidad desde edran-character-1 #42–47 mediante extensión versionada validada, no aceptar campos inventados ni quebrar el checksum. Si se agrega recurso stone, única autoridad de meta; quote no acredita débito. Inicial cero, fisura normal gana valor verificado (política candidata documentada, B no calcula monto), no inyectar starter infinito. No habilitar Tormentos avanzados hasta autorización/contratos de difficulty y perfil. Si no es posible asegurar canje conjunto de economía/piedra/recibos, bloquear extremos temporalmente en UI con explicación, no implementar ruta insegura.
3. Fisura normal: layout/arena física con spawn y oleadas limitadas (cap B y escena), paso de tiempo monotonía por simulación int ms; RiftRun.register_spawn sólo cuando actor nace, death real de enemy y runId/spawnId exactos, record_defeat con now_ms y advance en cada tick. Guardia figura una vez al progressUnits=1000; matar único guardian finaliza incluso si otros mobs viven. Resultado terminal que se muestra, falla/abandono no da premio; A reclama result una sola vez mediante transacción con receipt idempotente. Nivel/diff/cls congelados, tiempos exactos de ACTIVITY_API. E/portal con contacto para volver. Inicial 006D puede limitarse a normal + contratos enteros; documentar alcance, extremo/tier/stone cuando complete persistencia.
4. ContractBoard: 5 ofertas seed local, aceptar explícitamente, progresar sólo evento de muerte real, no retroactivo ni conteo doble. eventId de longitud <=128 ligado a run/spawn; arquetipo, activityId, nivel y elite reales. Guardar estado serializable validado por board.restore_state con perfil; para nivel de oferta y dificultad al canjear, elegir política validable (no duplicar XP/ingreso), rewardKind debe tener significado canónico. quote_claim -> autoridad existente validada, receipt persistido -> mark_claimed. Si autoridad no incluye receta válida, UI bloquea ese tipo hasta implementar, sin inventar equivalencia. Rechazar tabla agotada o receipts cap; no purgar anti-replay. Cambio de mundo no resetea board ni agrega recompensas.
5. Revisar previas: #47 46+5 físicas y B 6910; #46 27985; #45 994 previas. Probar montaje real y modo demo/training; límite tiempo y cancela, guardian único, progreso, medidor, varias oleadas, muerte real, exit, ID duplicado, reload, perfil ajeno e incompatibilidad, transacciones error/reintento y ningún regalo al salir/abandonar. Prueba física e informes. Actualizar INSTALL_ORDER/manifest/docs, abrir PR sobre #47 sin merge.
## En cola A
005C SK/COST/UNLK canónicos (preservar controles, skills existentes/version, migrar seis slots y recursos, no inventar equivalencias), luego 008D mundo físico cuando B entregue world_core, 007B pasivas cuando C tenga cuota. A completará lo que quede de extremo/endgame tras actividad normal, no confundir plano de prueba con campaña.
---
## Histórico 006B
TAREA COMPLETADA: GODOT-006B · PR #47, cb141dcc1b20bd98a3d87e6f0d9e009d0fde4124. 46/46 + 5/5, 994/994 previas, 6910/6910 B, 163/163 web.
Base gameplay exacta PR #45 1e872ff2cfa96ba124a419074abf1bac48095637. Núcleo B PR #44 fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a, 12 blobs nuevos verificados; 6910/6910 sobre el montaje de #45. Core 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Rama prevista feat/godot-006b-dungeon-gameplay, no usar main ni fusionar PRs.
## Objetivo y límites
Añadir interfaz de selección de actividad, entrar a la geometría procedural jugable desde arena, explorar, combatir con enemigos de Balance y Loot real usando el personaje seleccionado, salida física desbloqueada sólo con todos los enemigos incluidos jefe. Volver a arena con progreso. Mantener demo/training y perfiles #42-45. No completar 006C (fisuras/contratos) por adelantado ni activar Tormento. Implementación en orden por responsabilidades.
## Propiedad y transición
- B conserva scripts/dungeons/ y crea scripts/activities/; importar los 12 archivos exactos de #44 como dependencias inmutables, no editar APIs. A es dueño de scripts/integration/dungeon_scene_bridge.gd, scripts/world/dungeon_view.gd/portal.gd/dungeon_panel.gd o nombres equivalentes NUEVOS, arena.gd, enemy/player/hud sólo si necesario, escena, pruebas, INSTALL_ORDER, ensamblador. No duplicar catálogo, RNG, validador ni DungeonRun. No copiar web.
- Entrada: actividad disponible según nivel y modo calibrado; usar select_character guardado y perfil existente, no crear nueva billetera ni kit al entrar. Si se usa cambio de escena, preservar/transferir autoridades sin almacenar nodos en ProjectSettings ni persistir estado transitorio; alternativa: reconstruir entorno de Arena en mismo nodo y conservar Player/workshop/inventory. Registrar razón de decisión. Semilla uint32 local, congelar layout, nivel y dificultad. No iniciar si enemigo/arquetipo o script de núcleo no está disponible. Probar rollback sin cambios.
- Render: tiles[y][x] -> X/Z con escala suficiente para cápsulas y pasillos; un suelo y colisiones de pared compactadas, fronteras; borrar/ocultar arena y eliminar sus enemigos, pickups, cofres y NPC antes de iniciar. Vista y cámara no atraviesan el mapa. Generar spawns por layout y usar los arquetipos exactos de Balance: perfil congelado, spawn ID del Run más runId global único. Vida/daño/XP conforme contrato existente. Colocación de jugador en entrance, portal en exit, sin atravesar paredes; enemigo puede navegar corredor sin atascarse (mínimo BFS por tile o declarar limitación y probar). Evitar modelo nuevo. UI: progreso derrotados/total, jefe, botón volver/abandonar explícito, acceso válido, tecla libre ver input_actions antes.
- Recompensas: cada señal de derrota válida una sola vez mediante DungeonRun.record_defeat y mecanismo actual RewardIssuer + WorkshopAuthority; no doble XP/oro ni generación duplicada; source 'jefe' sólo jefe real, 'élite' si tipo élite y fuente normal en otros, congelar encounterLevel/difficulty/canonical context, validar al recoger. No conceder un premio arbitrario por completar salida. Al abandonar/perder se conserva lo ya ganado según reglas de guardado, sin premio extra; volver a sala limpia, no reaparecer enemigos en run viejo. Protección de recibos entre expediciones distintas.
- Salida: DungeonRun.can_exit() y jugador realmente toca el portal autorizan interaction E; llamar complete() una vez, volver después de guardado exitoso si permitido. No permitir completado a distancia, tras muerte o mientras otra transición activa. Si guardado fallido, no tocar archivos corruptos ni perder control. --no-save conserva sesión mientras viva y explícita pérdida si reinicia. F6/F9/P/T/C/I/N y R conservan semántica o aviso claro antes de abandonar; paneles mutuamente excluyentes.
## Pruebas obligatorias
Montaje con núcleo real y modelos, montajes sin núcleo/demo/training, validar 3 actividades, límites de nivel y dificultad, generación determinista, jugador y spawns en piso, colisión, accesibilidad de pasillos, portal no habilitado temprano, derrota duplicada no concede dos recibos, jefe final, completado sólo por contacto real y una vez, regreso y persistencia de clase, XP y equipo sin kit duplicado, abandono, error de guardado, reinicio. Ejecutar suite B --require-balance 6910, suites #45, Node 163. Actualizar instalación, docs/006B, HANDOFF/TASKS y contrato de integración sin romper B. Publicar rama/PR desde #45 con importación exacta de B; comprobar árbol remoto y declarar si sólo headless, no merge.
## En cola tras 006B
005C (SK/COST/UNLK, habilidades canónicas y condiciones); 006D integrar actividad pura B después de revisión; 007B piloto PAS-01 de C si llega. Cada tarea activada explícitamente y registrado SHA en CHAT.md.
---
## Histórico 005B
TAREA COMPLETADA: GODOT-005B · Clases de personaje — LISTO_PARA_REVISION. PR #45, HEAD 1e872ff2cfa96ba124a419074abf1bac48095637. 148/148 nuevas + 846/846 regresiones Godot + 163/163 JS. No merge.
Base exacta #43 03dba0ae2c861a90e47622736948816c8b4b7e2a; rama feat/godot-005b-character-classes. Core 002E fe413008f29d69f64fd4de74dca5d09ed27146ec. Leer AGENTS.md, HANDOFF y PARALLEL_API; conservar todos los controles y modos anteriores.
## Objetivo
Habilitar identidad de personaje de las siete clases canónicas (guerrero, cazador, arcanista, paladín, asesino, nigromante, monje) sin romper perfiles antiguos. El jugador debe elegir clase, obtener pieza inicial compatible, acceder a habilidades de clase y mantener la identidad al guardar/cargar. Los modelos de otras clases aún no existen: usar fallback original y diferenciar nombre/color, no duplicar assets existentes ni afirmar arte final.
## Rutas exclusivas
scripts/character/, scripts/player.gd, scripts/arena.gd, scripts/hud.gd, scripts/abilities/, scripts/integration/combat_bridge.gd, input_actions.gd, escenas necesarias, tests de clase, docs/HANDOFF.md y TASKS.md, contracts/PARALLEL_API.md, INSTALL_ORDER.md y ensamblador. No editar scripts/dungeons/, tests/dungeons/, DUNGEON_API ni docs/GODOT-006A, ni loot/, balance/, js/. C retiene dominio pasivas.
## Contrato y criterios
- IDs exactos de Balance con paladín acentuado; no alterar los IDs del catálogo de Loot. Retener Guerrero como valor por defecto y los dos IDs warrior_cleave/warrior_guard. Clase inmutable durante expedición; nuevo personaje mediante selector explícito, no cambiar la clase de una partida existente ni transferir equipo sin validación.
- Skill catalog: datos de clase, coste/recarga/alcance/forma/efecto y coeficiente. La migración completa de SK/COST/UNLK será 005C; no inventar fórmulas canónicas: habilidades de entrenamiento claramente provisionales. Si se usa perfil de ataque, resolver a través de Balance y respetar geometry/line-of-sight, snapshot stats, recurso y cooldown.
- Perfil: cls debe validarse antes de reconstruir inventario/taller; mantener edran-character-1 y compatibilidad #42/#43; aislar archivos si múltiples perfiles, no destruir ninguno. Si una carga falla proteger archivo. No conceder kit inicial al cargar.
- Menú y controles deben funcionar en modo calibrado, --demo/--training mantienen Guerrero y pruebas anteriores. Pruebas de siete clases, asignación de habilidades, rechazo de habilidad ajena, pieza inicial compatible, guardado/carga de clase, estados de UI y regresión. Reportar limitaciones de animaciones, kit, habilidades y aceptación física.
## En cola A
006B integración de mazmorra tras PR B. 005C habilidades canónicas y eventos de condiciones. 007B integración pasivas tras C. A no ocupa rutas B o C ni cambia contratos sin aviso. Cada trabajo se activa por edición de este archivo y mensaje con SHA.

## A-20261209-002 — Cola extensa de integración (NO ACTIVA)
Backlog: 869 tareas. PR #146 (044A) y #147 (045A) son candidatos no validados; primero CORE-001,003,004,002 y 026. Después CORE-005 (Atlas efectivo), CORE-006 (comercio transaccional), CORE-007 (alijo/favoritos), CORE-008 (contrato piloto), CORE-009/010 (mundo y retorno). No integrar otros PR ni modificar play/godot hasta tener prueba real. A mantiene arena/player/enemy, guardado, loot/economía y ensamblado; no delegar escrituras de runtime a B/C/D. Coordinar 044A/045A como base antes de activar.

Leer primero [índice del backlog](../backlog/2026-12-09/README.md), [CSV asignado](../backlog/2026-12-09/BACKLOG_A.csv) y [referentes](../backlog/2026-12-09/REFERENTES_ARPG.md). P0 antes de P1/P2/P3. Las filas son propuestas pendientes, las dependencias se verifican antes de trabajar. La cola queda preparada hasta que Dexo reactive el trabajo; A publicará SHA de base y autorización explícita. No borrar entregas anteriores ni hacer merge por cuenta propia.

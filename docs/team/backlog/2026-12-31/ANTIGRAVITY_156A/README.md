# Edran · Antigravity en la PC de Dexo

**Orden de A del 31 de diciembre de 2026.** Dexo habilita al orquestador de Antigravity para trabajar con los modelos de Claude y Gemini disponibles en su PC. Esta tanda tiene prioridad sobre la lista de arte E001–E011. Conservá cualquier avance previo y reutilizá lo que ya funcione. El rol de Gemini que colabora con Z en narrativa sigue separado. La tanda G001–G020 permanece suspendida.

[Prompt de arranque](INICIO.txt) · [20 tareas detalladas](TAREAS.md) · [Cola estructurada](COLA.json) · [Consulta local](buscar.py) · [Flujo de Amigos](../AMIGOS_156A.md)

## Base para esta tanda

- Repositorio `Dexomon/ARPG-Diablo-Migracion-Inicial` y coordinación en `coordination/edran`.
- La distribución inicial es `GODOT-157A.1`, commit `c66d5b1d3c8054523dd450325ce0bf445ecc5206` de `play/godot`, con `project.godot` en la raíz.
- Fuente acumulativa de A en `5fccf88bdf4585e309e9be385fa6719297ad2133` con el juego en `godot-prototype/`. Los agentes trabajan sobre copias de la distribución, que incluye las dependencias de todos los programadores. A traslada cada diferencial al árbol fuente y publica por validación automática.
- Si aparece otra versión, compará primero la cabecera de A, `INSTALL_MANIFEST.json`, la ruta y los contratos de cada tarea con este punto de partida. Conservá las ramas antiguas. Si un bloque cambió, registrá qué falta y avanzá en los que siguen siendo compatibles. El buscador se detiene ante un cambio de base para evitar dar por buena una comparación desactualizada.

## Reparto de trabajo

Consultá primero los modelos que permite elegir la cuenta. Los nombres de las familias son orientativos. Anotá el modelo real de cada responsable y cada revisor. Si el orquestador no permite elegir modelo por agente o ejecutar en paralelo, usá sesiones sucesivas con el mismo estado y rutas.

| Perfil sugerido si está disponible | Primera entrega | Siguientes bloques | Revisión independiente |
|---|---|---|---|
| Claude Opus o Claude con mayor capacidad de razonamiento | E012, incorporación a mazmorra | E020, E021, E027 y E031 | Protocolo de E013 y recuperación de guardados |
| Claude Sonnet o Claude orientado a implementación | E017, cuatro procesos en Windows | E014, E023, E025 y E029 | Controles del grupo y perfiles de rendimiento |
| Gemini Pro o Gemini de contexto amplio | E013, historial y mensajes de red | E018, E022 y E030 | Reconstrucción de mazmorras y protocolo de salida |
| Gemini rápido, por ejemplo Flash | E015, casos de campaña y perfiles | E028 y pruebas negativas de otros bloques | Repetición de fallos y cobertura de catálogos |
| Gemini con visión y acceso a herramientas gráficas | E016, panel de Amigos | E019, E024 y E026 | Capturas, recortes, materiales y legibilidad |
| Orquestador | Estado, conflictos y asignaciones | Pruebas acumulativas y conexión al juego | Una persona o agente diferente comprueba cada entrega |

**Con dos agentes** arrancá con E012 y E013. Después sumá E017 y E015. **Con cuatro** hacé esos cuatro a la vez. Los otros cuatro P0 son independientes. E028 es un noveno bloque disponible de prioridad P1. Cada agente trabaja en un solo bloque a la vez. Para E012 y E013 acordá los campos y límites del intercambio antes de conectar los adaptadores. No detengas la preparación de pruebas locales por esa dependencia.

## Inicio reproducible en Windows

Desde la carpeta del repositorio, comprobá que `origin` sea el proyecto de Dexo. Leé los archivos de instrucciones de la raíz y de la carpeta de destino, si existen. No imprimas URLs con credenciales. Revisá `git status --short --branch`, `git worktree list`, las ramas locales y remotas y los PR por identificador de tarea y por funcionalidad. Una rama publicada puede contener avances sin PR. Un PR cerrado puede adelantar parte del trabajo.

El siguiente ejemplo de PowerShell crea una copia separada para leer la coordinación. Elegí una ruta libre o reutilizá la copia de coordinación ya verificada. No ejecutes este bloque si el remoto no coincide.

```powershell
$repo = git rev-parse --show-toplevel
git fetch origin play/godot coordination/edran
if ($LASTEXITCODE -ne 0) { throw "No se pudieron actualizar las referencias" }
git show origin/coordination/edran:docs/team/tasks/PROGRAMADOR_ANTIGRAVITY.md
git rev-parse origin/play/godot
$coord = Join-Path (Split-Path $repo -Parent) "Edran-lectura-157A"
git worktree add --detach "$coord" origin/coordination/edran
if ($LASTEXITCODE -ne 0) { throw "Comprobá el worktree de lectura" }
$paquete = Join-Path $coord "docs/team/backlog/2026-12-31/ANTIGRAVITY_156A"
python "$paquete/buscar.py" --repo "$repo"
python "$paquete/buscar.py" --repo "$repo" --ver E012
```

Si Windows usa `py -3`, empleá ese lanzador. El buscador requiere Python 3.8 o posterior, solo lee Git y archivos locales y no instala paquetes. Sin Python, leé TAREAS.md y COLA.json y repetí las verificaciones con Git. Para comprobar que las dos ramas remotas están actualizadas también podés usar `git fetch origin` si la configuración local solo trajo las puntas solicitadas.

### Elegir el primer equipo

Dentro del worktree de lectura, ejecutá `python -B test_buscar.py` desde la carpeta de esta tanda para validar la cola sin tocar el proyecto. Desde la consola de arriba, `python "$paquete/buscar.py" --repo "$repo" --equipo 4` devuelve JSON con las propuestas y sus instrucciones. Ajustá el número de plazas libres de 1 a 4. Si ya hay un registro, agregá `--estado RUTA`. Los perfiles son orientativos. Gemini rápido puede tomar la matriz de E015 con revisión de Gemini de contexto largo.

El programa comprueba la base, las rutas de lectura y los directorios exclusivos de cada propuesta. Excluye tareas registradas y ramas descargadas que llevan el ID del bloque. El campo `revisar` permite retomar las que tengan rama o responsable. La consulta no ve PR sin rama local ni reservas escritas por C en el chat. Verificalos antes de asignar. El orquestador confirma cada responsable en su registro y crea los worktrees de las tareas elegidas.

Para empezar un bloque nuevo, compará el SHA y el manifiesto. Usá el comando siguiente solo cuando la tarea esté libre. Elegí otra carpeta si ya existe. Para retomar una rama ya abierta, reutilizá su worktree o agregá uno con el nombre de la rama sin `-b`.

```powershell
$partida = "c66d5b1d3c8054523dd450325ce0bf445ecc5206"
if ((git rev-parse origin/play/godot) -ne $partida) { throw "Revisá la base vigente" }
$destino = Join-Path (Split-Path $repo -Parent) "Edran-E012"
git worktree add -b feat/godot-e012-red "$destino" $partida
```

## Estado y reanudación

El orquestador es el único que escribe el registro local, guardado fuera de los worktrees. Indicá su ubicación con `--estado RUTA`. Al principio omití ese argumento. También se puede iniciar con un archivo JSON vacío `{}`. Cada clave es un ID de tarea. Los estados admitidos son `en_curso`, `bloqueado` y `validado`. Registrá rama, worktree, responsable, revisión, dependencia real y próximo paso. Para declarar un bloque validado son obligatorios el SHA de 40 caracteres y una referencia a la evidencia. Comprobá que el commit exista y contenga la solución antes de aceptar el estado. Un bloque validado localmente sigue pendiente de publicación por A.

```json
{
  "E012": {
    "estado": "en_curso",
    "rama": "feat/godot-e012-red",
    "proximo": "Probar una cripta con bajas previas"
  }
}
```

El buscador detecta ramas por código y comprueba dependencias. No consulta PR ni acredita resultados de pruebas. Si hay una coincidencia, investigala antes de duplicar trabajo. Las tareas con dependencias parten de los SHA validados que las implementan. Para combinar varias, creá una rama local de ensayo y aplicá únicamente los commits de prerrequisitos mediante cherry-pick, registrando su origen. Ante conflictos conservá el trabajo, aislá el ensayo y elegí un bloque independiente.

## Contratos que deben conservarse

- Una sola campaña, accesible por Continuar o Personajes. Se invita desde Esc → Amigos. Nunca crear otra sala de inicio, activar Expediciones o usar Admin para saltarse permisos de viaje. Mantené la partida individual jugable sin red.
- El anfitrión conserva su mapa, conversaciones, bajas, fases, objetivos y dificultad. El invitado conserva equipo, XP nueva, apariencia, diario, dificultad y destinos propios al salir. Usá los guardados y autoridades de progreso existentes. Cero premios retroactivos o duplicados. Probá el caso de mundos en actos distintos.
- Usá escenas, contenido, personajes y catálogos existentes. Los archivos que figuran en `leer` son referencias. Cada agente solo modifica sus rutas de `escribir`. En módulos de lógica pura sin interfaz usá la ruta de scripts asignada como adaptador de integración, sin crear otra autoridad. Las carpetas se identifican por código, incluso si dos agentes trabajan sobre la misma funcionalidad.
- Para cada bloque terminado, el orquestador puede conectar la implementación en una rama nueva `review/edran-eNNN` con un commit aislado de integración. Es el único que edita puntos compartidos en esas ramas de ensayo. En particular, `arena.gd`, `scripts/coop/` y los menús se conectan de a un cambio por vez. No editar formatos de perfil, proyecto, recursos de C, controles de publicación, secretos o contenido narrativo canónico. Si hace falta una migración, dejar un contrato y un test para A.
- Los módulos nuevos deben poder probarse con sus dependencias reales antes del ensayo acumulativo. Una galería por sí sola no acredita que el resultado esté conectado al juego. Usá comparativas visuales a la misma resolución, semilla y cámara para interfaces y modelos. Si falta un recurso, preservá el original.
- No modificar la copia de trabajo de Dexo, perfiles reales, ramas ajenas ni instalaciones. Sin instalaciones globales, cambios al firewall, descargas de ejecutables ni uso de servicios pagos por cuenta propia. Los ensayos de red son entre procesos de prueba en loopback o equipos privados autorizados. Toda captura oculta invitaciones, direcciones y datos personales.

## Comprobación y entrega

1. Identificá el ejecutable real de Godot. Registrá versión, sistema y renderer. El control de GitHub utiliza 4.7.2. Repetí la prueba con la versión de la PC para detectar diferencias del editor. Si falta Blender, continuá con las otras tareas.
2. Para cualquier ejecución usá una copia de proyecto y datos de prueba aislados. Antes de abrir una partida en Windows comprobá con una sonda sin escrituras que `OS.get_user_data_dir()` resuelve a un directorio de QA distinto del de Dexo. Si hace falta, personalizá el nombre del proyecto en una copia temporal no versionada. Nunca lances pruebas de guardado contra el perfil normal.
3. Ejecutá importación con `godot --headless --editor --import`, compilación con `godot --headless --check-only --script res://ruta.gd` por script cambiado y pruebas con `godot --headless --script res://tests/ruta.gd`. Reemplazá los ejemplos por rutas verificadas y usá `--path` para apuntar al proyecto de ensayo. Revisá los logs completos incluso si el motor devuelve 0. Separá errores de compilación, ejecución, importación y limpieza de recursos.
4. Para red y campaña corré las pruebas de `tests/coop/` que correspondan y al menos `visit_156a.gd`, `world_154a.gd` y `reconnect_155a.gd` en el montaje de integración. En la PC de Dexo verificá la apertura gráfica y compilá también `scripts/presentation_v2/rig_extension/rig_extension_view.gd` por su herencia. Repetí las cinco pruebas añadidas al control de 156A.2 en `tests/presentation_v2/` con las rutas `equipment/equipment_smoke.gd`, `loot_services/loot_services_smoke.gd`, `rigs/rig_smoke.gd`, `rig_extension/rig_extension_smoke.gd` y `action_feedback_pool/pool_smoke.gd`. En el trabajo de rendimiento evitá correr en paralelo otros escenarios que compitan por la misma GPU.
5. Antes de entregar ejecutá `git diff --check` y revisá el listado completo de cambios frente al SHA base. Evitá incluir cachés, exportaciones, guardados, credenciales o diagnósticos personales. Hacé un commit por avance comprobable. Guardá estado aunque se agote el cupo de un modelo.
6. Si está habilitada la publicación del equipo, usá únicamente ramas propias y PR en borrador contra la base de revisión de A. Para una rama que nació de la distribución, el destino de comparación es `play/godot` solo para revisar el diferencial. Sin merge ni push directo. Si no hay permiso, conservá el commit local y entregá nombre de la rama, SHA y comandos para que A identifique los cambios.

Cada entrega indica **ID, implementación, responsable, revisor, base, HEAD, PR o rama local, rutas, dependencias, integración, reproducción, métricas, pruebas aprobadas, pruebas pendientes, riesgos y próximo bloque**. Solo A puede marcar un cambio publicado tras verificar su manifiesto. Ante un fallo, incluí zona, semilla, pasos y primer error. Nunca compenses un fallo desactivando una prueba.

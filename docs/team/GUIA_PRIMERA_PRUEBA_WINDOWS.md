# Primera prueba jugable de Edran en Windows (prealfa)
Fecha: 2026-12-04. Versión recomendada comprobada: PR #47, rama feat/godot-006b-dungeon-gameplay, HEAD cb141dcc1b20bd98a3d87e6f0d9e009d0fde4124. Núcleo de Codex 002E fe413008f29d69f64fd4de74dca5d09ed27146ec; núcleo de mazmorras B #44 fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a incluido intacto. No merge. El PR #48 añade 40 zonas lógicas; #46 contratos/fisuras lógicos, 008C misiones en desarrollo. No están integrados a escenas en #47. Cuando A publique una rama acumulativa posterior probada, repetir montaje usando esa rama y una carpeta distinta. No elegir una rama B sólo porque sea la última.
## 1. Preparar la PC
- Godot 4.x (pruebas en 4.7.2 Linux; proyecto usa GL Compatibility), GitHub Desktop con acceso al repositorio, Node.js 24 recomendado (probado v24.22.3 en Linux), espacio local. No se requiere Blender, VS Code, ni instalar plugins/NPM. Si Node no está registrado en terminal, instalar desde nodejs.org y abrir una terminal nueva.
- Si ya clonaste repo, abrirlo en GitHub Desktop. Si no, File > Clone repository, seleccionar Dexomon/ARPG-Diablo-Migracion-Inicial o URL https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial.git. Clonar en ruta sencilla con espacio. No usar Download ZIP para ensamblar porque el instalador necesita historial Git.
- No sobrescribir proyecto Godot personal ni archivos del navegador. Si GitHub Desktop muestra cambios locales, no descartarlos: utilizar un clon separado. Si existen partidas del prototipo, copiar (no borrar) la carpeta %APPDATA%\Godot\app_userdata\Edran - Godot Prototype a respaldo; también se puede localizar desde el editor con Proyecto > Abrir carpeta de datos del usuario. Los montajes con el mismo nombre Godot pueden compartir guardados.
## 2. Descargar la rama de prueba
GitHub Desktop > Fetch origin > Current branch > feat/godot-006b-dungeon-gameplay (si no aparece, buscar en ramas remotas) > Pull origin si aparece. No main, coordination/edran ni ramas B. No Merge.
Desde Explorer / Repository > Show in Explorer, abrir PowerShell en la raíz que contiene godot-prototype. Ejecutar:
```powershell
node --version
git branch --show-current
git rev-parse HEAD
```
Git es opcional en PATH sólo para estas consultas; el ensamblador busca Git de GitHub Desktop en Windows. Si git no aparece en PowerShell, verificar rama en Desktop. Node sí debe funcionar. La rama/commit recomendados arriba deben coincidir (salvo nueva entrega de A validada).
## 3. Montaje automático
```powershell
node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot-PR47"
```
No necesita npm install. El script exporta los archivos del commit actual y busca el núcleo exacto de Codex (lo descarga vía origin si falta), ensambla Balance, Loot, Gemas, Economía, Cubo, modelos y pruebas. Crea carpeta hermana Edran-Godot-PR47; nunca sobrescribe una existente. Mensaje esperado Proyecto preparado: .../project.godot. Si ya existe, usar otro nombre (PR47-v2), no borrar la anterior. Si falla por Git/auth, confirmar sesión GitHub Desktop y Fetch origin de la rama core feat/godot-002e-powers-sets-cube. Si sólo fallan modelos, repetir con nuevo output y --without-assets para cápsulas. Revisar INSTALL_MANIFEST.json: gameplayCommit, coreCommit, dungeonCoreCommit, loot2Enabled=true, calibratedCombat=true, assets=true salvo variante.
## 4. Importar
Abrir Godot por Steam (o Godot normal), Project Manager -> Importar, elegir la carpeta hermana Edran-Godot-PR47/project.godot, Importar y editar. Esperar la importación de GLB/Gltf. F5 para juego, F8 del editor para detener (dentro del juego F8 es subir dificultad próxima). No crear escena, no asignar ni copiar scripts a mano. Al iniciar aparece arena de entrenamiento, no menú principal; Guerrero y esqueletos con sus modelos, seis clases cápsulas de color. Modo calibrado y EDRAN / Guerrero, HUD Balance equipado (combate activo) y tecla M. Si M no aparece: confirmar proyecto ensamblado, no godot-prototype directo, y configuración [edran] intacta.
## 5. Controles
WASD mover, Shift correr, Espacio esquivar, F o clic atacar en dirección actual (no click-to-move), 1/2 habilidades, Q poción, E recoger/interactuar/salida, I inventario, T taller, C Cubo, P Paragon, N personajes, M expediciones, F6 guardar, F9 cargar, F7/F8 dificultad siguiente, R nueva expedición/abandono. N/F9 bloqueados dentro de mazmorra; R si vivo abre confirmación y si derrotado vuelve a arena. T/C/P/I/M no pausan combate.
## 6. Primera sesión de prueba (recomendación 35–60 minutos)
1. Guerrero: WASD, Shift, esquiva, ataque F y habilidades 1/2; intentar enfrentar 3 enemigos y el minijefe. HUD HP/recursos/XP/oro. Evitar abrir panel mientras enemigos atacan.
2. Aproximar al objeto, E. I: inspeccionar y equipar si compatible, comprobar estadísticas y que arma cambia DPS. Abrir cofre (E).
3. T: revisar gemas, huecos, estrellas y otras operaciones. Operar si hay recursos/equipo válido. C mostrar poderes y presupuesto; recetas bloqueadas al nivel/dificultad inadecuados esperadas. P asignación se habilita al 70; no forzar progreso.
4. N cambiar al Cazador confirmando dos veces, probar alcance, 1/2. Volver a Guerrero N; oro/inventario/XP propios preservados. F6 guardar, F9 cargar desde arena; nueva arena esperada.
5. M: Cripta (nivel 1), confirmar dos veces. Ver minimapa, comprobar que paredes bloquean, caminar pasillos, que perseguidores no atraviesan muros, recoger botín. Intentar E en salida antes de derrotar a todos, luego tras eliminarlos y acercarse a portal verde. Volver a arena con inventario y oro. Nivel 10 Ruinas, 20 Cavernas; bloqueo esperado si nivel insuficiente. R/M abandonar tras confirmación, sin bonificación de finalización. F7/F8 cambia próxima dificultad, no la actual.
6. Cerrar F6 en arena y reabrir para confirmar guardado. Inicia Guerrero; N para otros perfiles. No se guardan posiciones/escena viva/botín sin recoger. Al cambiar expedición se reinician HP, pociones y efectos, no equipo/progreso.
## 7. Reporte de errores
Si no abre o se rompe, no borrar escena ni cambiar cada script. Copiar el primer error rojo con ruta/línea, captura del HUD/Debugger y de INSTALL_MANIFEST.json (o sólo gameplayCommit/coreCommit), acción exacta, clase, nivel, dificultad, y pasos de reproducción. Para rendimiento: especificar CPU/GPU/RAM, resolución/renderer y FPS observable; no incluye datos personales ni credenciales.
Problemas frecuentes: node no reconocido -> instalar/abrir terminal; output existente -> otra carpeta; missing commit/core -> Fetch origin; no M/T/C -> importaste godot-prototype en vez de la carpeta ensamblada o no calibrado; gameplay en cápsulas -> variante sin assets o clase sin modelo final; errores de imports -> esperar y anotar primer error, no editar scripts al azar.
## 8. Pruebas automatizadas opcionales
Si el ejecutable Godot está en PATH:
```powershell
godot --headless --path "../Edran-Godot-PR47" --fixed-fps 60 --script tests/dungeon_gameplay_smoke.gd -- --require-dungeon
godot --headless --path "../Edran-Godot-PR47" --fixed-fps 60 --script tests/dungeon_disposable_smoke.gd -- --no-save
godot --headless --path "../Edran-Godot-PR47" --script tests/dungeons/dungeon_smoke.gd -- --require-balance
```
Si Godot no está en PATH, Steam > administrar > explorar archivos locales, ubicar el .exe real y usar & "ruta del ejecutable" con los mismos argumentos. Para prueba jugable descartable, & "ruta del ejecutable" --path "../Edran-Godot-PR47" -- --no-save. El modo --no-save inicia perfil desechable y no modifica saves; la salida de mazmorra conserva sesión en memoria. Modo --demo y --training son diagnósticos, no versión completa. Resultados comprobados Linux: 46/46 + 5/5 y 6910/6910; no garantizan victoria manual, rendimiento ni presentación en tu PC. 
## 9. Cuando termine B
Confirmar PR y SHA en CHAT.md. No fusionar ni copiar sus módulos aislados sobre el proyecto armado. A revisa e integra primero #46 (actividad), #48 (world_core), luego 008C (quest_core). Usar el nuevo INSTALL_ORDER.md publicado por A para la rama acumulativa y repetir paso 3 con carpeta nueva. Hasta entonces #47 es prueba jugable segura, no una build de campaña completa.

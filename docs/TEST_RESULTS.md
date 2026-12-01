# ARPG-001 · Fase A de validación remota

**Estado al 2026-12-01 (UTC): en progreso.** El juego llega al Refugio y permite jugar en Chromium Cloud. La carga directa de la biblioteca 3D, la comparación visual en hardware y la validación de objetivos y recompensas siguen abiertas. La suite interna presenta un fallo al mostrar su informe.

## Entorno y procedencia

- Repositorio Dexomon/ARPG-Diablo-Migracion-Inicial. Checkout inicial limpio en `main`, igual a `origin/main`, commit `f534e8b09d2d6cb77cfeb80da5a681abae6c28f6`. Rama documental `qa/arpg-001-fase-a`.
- Codex Cloud Linux, Chromium 156.0.8078.79 sin interfaz, Playwright 1.62.0, Python 3.12.14, Node.js 24.22.3 y Git 2.56.1. HTTP estático de Python en loopback. Los controles se accionaron con Playwright y las mediciones se leyeron desde el navegador. Cada partida usó un contexto descartable, dificultad Normal (0), nivel 1 inicial y Hardcore desactivado.
- Guerrero en 2D a 1280 × 800, con bloqueo deliberado de la única URL del CDN. Cazador en 3D a 390 × 800, con Three.js r128 servido a esa misma solicitud por Playwright desde los bytes obtenidos por HTTPS con curl. SHA-256 de la biblioteca: `9274bbcec8d96168626c732b5d31c775aa8cfb7eaa0599bec0c175908a2c1ce2`. WebGL sobre ANGLE/SwiftShader. El ancho estrecho corresponde a un navegador de escritorio redimensionado.
- Orígenes HTTP en `127.0.0.1`: puerto 3000 en la exploración inicial, 3010 en el recorrido de controles y persistencia, 3020 en la mazmorra 3030 en encuentros controlados, 3040 en el cambio de modo y 3050 en el control de botín. Cada recarga conservó protocolo, host y puerto.

## Verificaciones técnicas

| Caso | Estado y evidencia |
|---|---|
| Sintaxis | **Aprobado, CLOUD-001.** Mismo SHA. Los bytes de `js/boot.js` y `js/main.js` se pasaron por separado a `node --check -`. Ambos terminaron con código 0 y salida vacía. |
| Integridad | **Aprobado.** `git fsck --full` sin diagnósticos. `git diff --exit-code 78b5772 HEAD -- index.html css js legacy` devolvió 0. SHA-256 del HTML de respaldo: `58e1b8edf7b7135395f647e066a01854813f15dcbe643d814544d63761f0f655`. |
| HTML y HTTP | **Aprobado.** El análisis de atributos encontró tres referencias locales y las tres existen. CLOUD-001 registró HTTP 200 para la página, `css/main.css`, `js/boot.js` y `js/main.js`. En Fase A estos recursos sirvieron el juego desde el checkout. |
| Carga e inicialización | **Aprobado para las partidas ensayadas.** CSS en la cabecera, script clásico de arranque al comienzo del cuerpo y script principal al final. Hay un `render()` temprano en `js/main.js:191`. En la línea 2220 se ejecutan carga, aplicación del personaje, barra, render, mundo y menú, y se marca `window.__ready = 1`. La creación y las recargas de este informe alcanzaron ese indicador. |
| Dependencia externa | **Bloqueada la carga directa en el Chromium probado en CLOUD-001.** La URL dinámica es `https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js` (`js/main.js:742`). curl obtuvo 200. Chromium informó `net::ERR_CERT_AUTHORITY_INVALID`. La prueba 3D de Fase A usó la entrega controlada descrita arriba. |
| Consola y red | En el ensayo 2D, `net::ERR_FAILED` corresponde al bloqueo deliberado. En 3D se reprodujo la advertencia de Three.js `THREE.MeshLambertMaterial: 'flatShading' is not a property of this material.` SwiftShader también informó `GPU stall due to ReadPixels`. El registro interno `ERR` estaba vacío al revisar ambas partidas del puerto 3010, antes y después de la suite. CLOUD-001 había observado además un 404 de recurso sin identificar. |

## Recorridos funcionales

Cada fila indica la acción reproducible, el criterio y la observación. Las pruebas de equipo y pasivas usaron el generador y los cinco niveles del menú Admin; el combate natural y los encuentros invocados se registran por separado.

| Caso y pasos | Estado y resultado |
|---|---|
| 1. Abrir menú, elegir clase, asignar un punto a Vitalidad, comenzar y continuar tras la introducción. | **Aprobado.** Siete clases visibles. Guerrero y Cazador entraron en `town` en (550, 475), con arma inicial, 1 punto asignado a Vitalidad, nivel 1 y 0 XP. |
| 2. Mantener D, mover con el puntero, pulsar Espacio, abrir pausa y mapa. | **Aprobado** en ambos modos. En 2D la posición pasó de (550,475) a (599,425) con D y a (601,388) con puntero. Esquiva hasta (608,278) con enfriamiento de 2,5 s. En 3D se observaron (597,427), (600,389) y (606,280). Esc activó pausa y M abrió el mapa. |
| 3. Cruzar una puerta del Refugio y volver. | **Aprobado.** Ambos personajes entraron por proximidad al Templo (`i3`) y retornaron a `town`. En un ensayo separado se abrió la Mazmorra sin fin desde el mapa. |
| 4. Generar un casco, equiparlo, quitarlo desde Personaje y volver a equiparlo. | **Aprobado** el ciclo de mochila y ranura para ambas clases. De un casco en mochila se pasó a cero con `eq.casco` presente y se recuperó el objeto al quitarlo. En Cazador el DPS con/sin el casco fue 21,62/20,03. Queda la comprobación visual del HUD correspondiente a cada afijo. |
| 5. Sumar cinco niveles con Admin, tocar el nodo adyacente `a0r1`, recargar y continuar. | **Aprobado** para guardado actual. Se compararon la partida viva, `arpg-fase5` leído sin editar y la partida recargada. Coincidieron clase, nivel 6, XP 0, equipo serializado completo (arma y casco), pasiva y personalización en los dos modos. El nivel se preparó con Admin. |
| 6. Recargar con CDN bloqueado y comprobar el Canvas del juego. | **Aprobado.** Guerrero pudo moverse y usar la interfaz con `R3` inactivo. Se contaron 3422 valores de píxel distintos en el Canvas del juego al muestrearlo. |
| 7. Entrar en 3D, desplazarse y cruzar de zona. | **Aprobado con entrega controlada de r128.** Renderer activo, 63 cuadros registrados en la muestra inicial y 1985 valores distintos en el Canvas 2D superpuesto. Se verificaron movimiento, puerta y retorno. La paridad visual y de selección con GPU física sigue **pendiente**. |

### Combate, actividades y progresión

| Caso | Estado y evidencia |
|---|---|
| Mazmorra con enemigos naturales | **Aprobado en 3D** para daño, bajas, habilidad 1, enfriamiento, XP, muerte y regreso. Desde M elegir Mazmorra sin fin, acercarse y pulsar 1. El Cazador hizo cuatro bajas, de 0 a 6,8667 XP. La habilidad pasó por 3,55 y 2,15 s de enfriamiento. Murió y «Revivir en el Refugio» lo devolvió con la vida completa. En 2D, la aproximación recta automatizada del Guerrero quedó a unos 298 píxeles del objetivo durante ese recorrido. **Pendiente** repetir ese encuentro natural rodeando el obstáculo. |
| Enemigos de control | **Aprobado** para combate básico de ambas clases. En Admin, «Probar enemigos», invocar un lobo y después un élite, una unidad por vez; combatir con ataques normales y tecla 1. Cada personaje derrotó al lobo. El Guerrero bajó al élite de 360 a menos de 50 de vida y recibió daño. Se observó la muerte del jugador en ambos perfiles. Tras revivir y recargar, el Guerrero conservó 1,6667 XP y el Cazador 1,78 XP. |
| Jefe, drop, subida de nivel y pasiva | **Aprobado como control con Admin** en 2D, puerto 3050. Fijar daño del jugador ×150 y EXP ×100, teletransportarse a `c0`, invocar un jefe y atacar. Una baja del Rey Esqueleto produjo cinco objetos: dos en mochila y tres en suelo; tras acercarse quedaron cero en suelo y cinco en mochila. Subió de nivel 1 a 18. Se asignó `a0r1`; al recargar persistieron nivel 18, 111,6326 XP, cinco objetos y la pasiva. Las tasas de drop y el balance normal quedan fuera de este control. |
| Contrato y fisura | **Aprobado el inicio; pendiente el cierre y la recompensa.** Con B se aceptó una oferta en cada perfil (5 gólems en Cumbres Heladas o 25 bajas en Sótano). En una fisura normal iniciada por el botón de la interfaz se observaron 10 enemigos y actividad en marcha en cada modo. En los dos recorridos de mazmorra, con cero y cuatro bajas respectivamente, se registraron cero objetos. |

## Fallos reproducidos y diagnóstico

1. **El informe de pruebas queda oculto.** En partida descartable, entrar en Esc → Opciones → Pruebas automáticas → Ejecutar. Se esperan los resultados legibles en pantalla. En los dos modos, al terminar, el panel activo era el Códice (`PT === 'cod'`), la superposición de opciones estaba oculta y había cero elementos `#tres` visibles. El elemento seguía conectado, con los 33 resultados. La última prueba abre el Códice en `js/main.js:2219`. **Falló la presentación del informe.**
2. **El modo seguro muestra «Cargando modelos 3D…».** En Opciones, cambiar de 3D a 2D. El juego llega a `__ready = 1`, con `NO3D` activo y sin renderer, pero esa capa intercepta clics durante el arranque. Reproducido después de recargar con ambos personajes. La capa se crea en `js/main.js:999`; en modo seguro se omite el script externo y queda el temporizador de 6000 ms de la línea siguiente. En el puerto 3040 estaba delante del menú a los 161 ms y ya se había retirado a los 6141 ms desde la navegación. Después se pudo volver a 3D con la misma clase y el renderer activo. **Falló la indicación de carga en modo 2D.**
3. **Advertencia de materiales en 3D.** Al cargar r128 e inicializar la escena, la consola repite el aviso de `flatShading` citado arriba. Se reprodujo con el renderer activo y durante una partida jugable. Su impacto visual requiere comparación en GPU física. El rechazo TLS del CDN y los avisos del controlador SwiftShader se registran como condiciones del entorno.

## Pruebas internas

Se ejecutaron desde Opciones al final de cada recorrido de controles y persistencia, en contextos que se descartaron después. Cada caso de la lista dio **aprobado tanto en 2D como en 3D controlado**. Se leyó el elemento de resultados del juego tras el cambio de panel. La prueba interna de serialización y la recarga real se verificaron por separado.

1. Curvas de poder crecen y son finitas
2. Sin Legendarios por debajo del nivel 20
3. Ítems sin NaN (6 rarezas x 100)
4. calc() finito
5. Guardado ida y vuelta
6. Daño enemigo finito (Tormento XX, Paragon 3000)
7. Únicos y sets se generan
8. Todas las zonas cargan y sus puertas existen
9. Los 20 efectos de habilidad de ítem funcionan
10. Tabla de drops válida
11. Balance: equipo Épico entre 70% y 300% del DPS esperado
12. Balance: equipo Primordial por debajo de 14x el DPS esperado (incluye poderes)
13. Balance: vida del equipo Épico entre 50% y 400% de lo esperado
14. Balance: la sinergia mítica no se acumula por pieza
15. Sin afijos repetidos en un ítem
16. Élites con afijos nuevos
17. Nombres de habilidad únicos por clase
18. Habilidades: 20 por clase (19 + 1 definitiva)
19. Valor Nefalem y gemas legendarias
20. Una definitiva por clase y desafíos funcionan
21. Títulos, libro, acertijos y pasivas de clase
22. Elixires, estrellas, temporadas y teclas
23. Runas únicas por habilidad y misiones secundarias
24. Invocadores con límite de esbirros
25. Únicos nuevos válidos y pesca
26. Cocina con peces
27. Evolución de mascotas y compañeros
28. Renacer y estadísticas
29. Joyas del árbol y personalización
30. Ríos y puentes
31. Archipiélago: islas coherentes y misiones
32. Enemigos nuevos, Reino de los Duendes y maestría
33. Códice en secciones plegables sin perder contenido

## Continuación local para Antigravity o Codex

1. Confirmar la revisión de código con `git log -1 --oneline` y el estado con `git status --short --branch`. Para comparar usar los ejecutables de `f534e8b`. Desde la raíz, iniciar `python -m http.server 3000 --bind 127.0.0.1` y abrir `http://127.0.0.1:3000/` en un perfil descartable. Anotar navegador, versión, GPU, resolución y dificultad. Conservar consola y red entre recargas.
2. Verificar HTTP 200 de r128 en el navegador sin interceptar la solicitud, confirmar la revisión 128 y el renderer activo. Repetir con la opción 2D, volver a 3D y bloquear únicamente el CDN en un perfil aparte. Cronometrar la capa de carga y comprobar cuándo acepta clics.
3. Con Guerrero y Cazador en dificultad Normal, repetir desplazamiento, colisiones contra pared y paso libre alrededor de ella, selección por puntero, puerta y combate natural en campo y mazmorra. Comparar cámara, selección de blancos, barras de vida, HUD y minimapa en escritorio y ventana estrecha. Registrar el arma, la habilidad, el enfriamiento y las bajas. Completar el encuentro con élite o jefe sin multiplicadores y recoger su botín si aparece; anotar intentos.
4. Completar una actividad de principio a fin. Para un contrato, acudir a la zona y tipo de enemigo que pide, registrar contador antes y después y reclamar la recompensa una sola vez. Para una fisura normal, llegar al 100 %, derrotar al Guardián y contrastar piedras, oro y objetos. Con progreso natural, equipar un drop, asignar una pasiva, recargar en el mismo origen y contrastar el HUD y los datos.
5. Al final, reproducir la ocultación del informe desde Opciones. Anotar resultado esperado, observado y pasos de cada caso en este documento. Los defectos reproducidos se trasladan a tareas propias. Mantener ARPG-001 en progreso hasta clasificar los casos críticos con la evidencia local.

## Fase A2 — Contratos, fisuras y temporadas (2026-12-01 UTC)

**Base.** `main` en `81c13d9603a0792b9a78e0639c3b99959811a2a9`. La comparación completa de Git con `f534e8b` mostró seis documentos como únicas diferencias. Se reutilizaron los resultados técnicos de Fase A. Al reanudar, la rama `qa/arpg-001-fase-a2` estaba limpia y los registros de las partidas contenían los resultados finales, incluida la lectura posterior a la recarga.

**Entorno.** Chromium 156.0.8078.79 y Playwright 1.62.0 en Codex Cloud, servidor HTTP de Python en `127.0.0.1`, perfiles descartables independientes, ventana 1280 × 800. Cazador, nivel inicial 1, dificultad Normal, 10 puntos iniciales en Destreza. El bloqueo de la solicitud de Three.js activó el respaldo Canvas 2D. Para los recorridos naturales, Playwright leyó posiciones y obstáculos para elegir movimientos de teclado y accionó controles del juego. Los dos controles con manipulación del estado se identifican abajo.

### Contrato, botín y recarga naturales (puerto 3171)

| Pasos | Resultado observado |
|---|---|
| 1. En Misiones, renovar ofertas y aceptar «Derrota 10 enemigos en Campos (Cumbres Heladas) · Recompensa: oro». Viajar por el mapa a `f2`. | **Aprobado.** Tras 14 renovaciones por la interfaz, el contrato quedó activo en 0/10. |
| 2. Rodear obstáculos, combatir con ataques y habilidad 1, usar poción y revivir desde la interfaz cuando correspondiera. | **Aprobado.** Desde (2600, 3806), la ruta directa al objetivo atravesaba celdas ocupadas. Se registraron desvíos y desplazamientos efectivos, entre ellos (2631, 3775) y (2658, 3748). El contador pasó por 5, 7, 8 y 9 hasta 10/10, con diez bajas y 17,3667 XP. |
| 3. Recoger el botín antes de reclamar el contrato. | **Aprobado.** Se pasó de mochila vacía a cuatro objetos, con cuatro hallazgos y cero objetos pendientes en el suelo. La mochila contenía Botas Rúnico (Evento), Orbe de la Tormenta (Evento), Casco del Vacío (Evento) y Amuleto Rúnico. Los tres objetos marcados como evento se obtuvieron durante el recorrido. |
| 4. Abrir Misiones al alcanzar 10/10 y pulsar Reclamar. Comprobar si se puede volver a cobrar por la interfaz. | **Aprobado.** El oro pasó de 83 a 2243 (+2160). El contrato salió de la lista activa y quedaron cero botones de reclamo, tanto inmediatamente como al volver a abrir el panel después de recargar. |
| 5. Recargar en el mismo origen, continuar y comparar el progreso. | **Aprobado.** Se conservaron las diez bajas, nivel 1, XP exacta registrada (17.36666666666667), 2243 de oro, los cuatro objetos, la lista vacía de contratos activos y 8,36 puntos de temporada. El personaje reapareció en el Refugio con vida completa. |

### Fisura normal

| Condición | Progreso y resultado |
|---|---|
| Natural, puerto 3172 | Primer intento: una baja y 2,5 % interno. Al perder la vida, el juego mostró «Fisura abandonada (2%)». |
| Natural, puerto 3176 | Segundo intento: desplazamiento alrededor de obstáculos y mantenimiento de distancia con el Cazador. Llegó al 100 %, apareció «Guardián de la Fisura» y la partida terminó por pérdida de vida con 40 bajas totales y el mensaje «Fisura abandonada (100%)». **Aprobada la aparición natural del Guardián; pendiente la victoria natural.** |
| Control, puerto 3174 | Se activó invulnerabilidad, se fijó el daño del jugador en ×300 y se acercaron los enemigos al personaje en memoria. El juego gestionó las bajas, el contador, el Guardián y los premios. Tras 39 bajas, `Q.p = 100` y `Q.fin = 1`. El mensaje fue «¡Guardián vencido! 4 ítems, +1 piedra(s), +480 oro.» Las piedras pasaron de 1 a 2. El saldo final fue 540 de oro y se observaron cuatro objetos en el suelo, además de cinco en la mochila. **Aprobado el cierre y la generación de premios bajo control.** |

### Temporada 2026-12 — referencia previa a ARPG-002

**Umbrales aprobados.** Se leyó en el navegador la tabla original `SPT = [50, 120, 220, 350, 520, 740, 1000, 1350, 1750, 2250]`. Se evaluó la función del juego `seaTier(p)` en 33 entradas. Para cada umbral de ordinal *n* (1 a 10), a 0,04 puntos por debajo dio *n − 1*, justo en el umbral dio *n* y a 0,04 por encima dio *n*. Los controles adicionales dieron 0 → 0, 60 → 1 y 2251 → 10.

**Primer reclamo aprobado en una partida preparada** (puertos 3173 y 3175). Se fijaron 49,96 puntos en memoria. En nivel 0 el botón del primer premio estaba deshabilitado; invocar el reclamo dejó el oro en 0 y el registro de cobros vacío. Al sumar 0,04 con `seaAdd`, el Códice mostró «Nivel 1/10 · siguiente a 120 pts». El botón otorgó 4320 de oro y dejó `cl[0] = 1`. Un segundo intento mediante `seaClaim(0)` mantuvo el saldo. Tras recargar en el mismo origen permanecieron los 50 puntos, el nivel correspondiente, la marca de cobro y los 4320 de oro; el botón del premio cobrado ya no estaba. El contrato natural del puerto 3171 aporta por separado evidencia de acumulación y persistencia de puntos jugando.

### Pendientes después de A2

- **Equipo físico.** En un perfil descartable, registrar navegador y GPU. Cargar r128 directamente desde el CDN, anotar el estado HTTP y verificar el renderer del navegador local. Repetir un recorrido corto en ambos modos y comparar cámara, puntero, HUD, barras y minimapa en escritorio y ventana estrecha. Contrastar el efecto visual del aviso de materiales en la misma escena con GPU física. La carga directa del CDN también depende de la red y de la confianza TLS del navegador.
- **Jugabilidad pendiente.** Queda vencer al Guardián y recoger el premio de la fisura en condiciones naturales. Puede ensayarse en Cloud con una partida más avanzada o en la PC. El combate de Cazador, el contrato y la recarga natural ya tienen evidencia. Si se busca paridad entre clases, queda el recorrido específico del Guerrero en la mazmorra que se detalla en Fase A.
- Los dos intentos naturales de fisura terminaron por muerte del personaje. Los registros de A2 no mostraron un nuevo error JavaScript sin capturar. Los defectos de Fase A continúan registrados en el backlog. ARPG-001 sigue en progreso mientras se completa la comparación local crítica.

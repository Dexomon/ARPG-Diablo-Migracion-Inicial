# ARPG-007LAB — Cámara de pruebas visual de Balance 2.0 y Loot 2.0

Base main `6be4a77854bdbe3a88bbab59a2725c972e021aa8`, PR #10 integrado. Rama `feat/arpg-007lab-visual`. Subentrega de laboratorio antes de 007F, no una integración al motor. ARPG-001B pendiente, ARPG-002 bloqueada, ARPG-007 abierta.

## Abrir

Desde la raíz del repositorio, en VS Code con Live Server, abrir `loot-lab/index.html` con Live Server. Alternativamente, ejecutar `python -m http.server 8000` desde la raíz y abrir `http://localhost:8000/loot-lab/`. No abrir por file://: los módulos ES requieren un origen HTTP compatible. No es necesario instalar dependencias para el laboratorio. En PC y móvil el mismo HTML se adapta al ancho; no se publica un servicio web ni se configura acceso remoto. La página no se enlaza desde el motor ni altera su arranque. El enlace Volver al juego apunta al index original.

## Funcionalidad

- Escenario: siete clases, niveles 1–70, cuatro dificultades básicas y veinte Tormentos, semilla uint32 y fuentes 007D. Aplicar escenario antes de generar. Los Tormentos requieren nivel 70; al seleccionarlos la UI propone 70 y al bajar el nivel propone Maestro. Desbloqueos sintéticos de Tormento 20 y Fisura 100 al nivel 70 para facilitar la prueba de elegibilidad.
- Sesión inicial reproducible: Guerrero 70, Tormento X, semilla 20261201, 24 piezas generadas, primera compatible por cada ranura vacía (sin selección óptima), 18 gemas ordinarias R5 y seis legendarias R0. Billetera ficticia: 1.000.000 oro, 250 polvo y 30 catalizadores de cada tipo. No hay drops de gemas o catalizadores en esta tarea: son provisiones explícitas de prueba.
- Inventario de hasta 120 piezas totales, incluidas las equipadas. Generación por lotes de diez en UI (API de 1–30). Filtros por ranura y rareza/calidad, orden iLvl descendente, nombre, rareza textual y color, estado de equipamiento y gemas. Selección inspecciona tiradas, presupuesto, procedencia y requisito. Al descartar se exige pieza desequipada y sin gemas; confirmación de UI.
- Equipo: siete ranuras del evaluador, equipar sustituye sólo la ranura correspondiente, la pieza anterior sigue en inventario. Cambiar clase/nivel desequipa las incompatibles, no las destruye. Cambiar dificultad/semilla/fuente no cambia la procedencia de las piezas anteriores. Identidad mediante ordinal creciente de la sesión. Sin motor de guardado: recargar/reiniciar recrea una sesión; no se lee ni escribe localStorage ni se modifica partida alguna.
- Comparador puro: calcula antes/después de la sustitución mediante evaluateGemCharacter, simulateRotation, enemy y defense. Muestra DPS sostenido, vida, EHP físico/elemental, TTK normal/élite/jefe, estadísticas efectivas y aportes por fuente; comparación de DPS/vida/EHP/TTK normal. Sin arma se muestra DPS 0 y TTK indefinido como raya. El color de delta distingue ganancia/pérdida; menor TTK es favorable. No son mediciones de una rotación real.
- Taller: cotización socketQuote y transact de 007E para añadir hasta tres engarces, elegir catalizador específico/universal o materiales, insertar/retirar, combinar tres gemas iguales, aplicar XP de fisura simulada, ver saldo real de la sesión. La validación de gemas legendarias activas también se aplica al intentar modificar equipo activo antes de aceptar el estado. Condiciones legendarias explícitas, no eventos reales. Las gemas de prueba se pueden crear directamente en rangos admitidos; máximo 200 sueltas al otorgarlas. No hay persistencia ni autoridad; el laboratorio no entrega recompensas al juego.

## Arquitectura

- loot-lab/index.html, style.css: interfaz autónoma oscura, color y texto de rareza, controles etiquetados, regiones con encabezados y estado aria-live. Tres columnas amplias, dos intermedias, una móvil; botones táctiles y foco visible. Sin librerías externas ni imágenes de terceros.
- loot-lab/model.mjs: estado de sesión, comandos puros y comparador, consume módulos reales de character/loot/gems/calibration/encounters. No duplica sus fórmulas.
- loot-lab/app.mjs: controlador DOM, crea texto mediante textContent y opciones, conecta acciones a model. No importa main.js, Three.js ni Canvas.
- tests/balance-v2/visual-lab.test.mjs: seis pruebas adicionales.
- tools/balance-v2/visual-smoke.py: smoke opcional offline con Playwright Python y Chromium ya disponibles; no son dependencias de ejecución de la página.

## Verificaciones ejecutadas

Entorno temporal Linux Node 22.16.0. Se cotejaron los 19 archivos .mjs anteriores con sus blob SHA de main. Regresión previa 53/53; ampliada 59/59, 0 fallos, 0 omitidas. Se verifican 7×24 contextos de generación, determinismo, procedencia, cambio de escenario, comparación sin mutación, equipar/desequipar, descarte, cotización, cobro, inserción/retirada, combinación, XP, condiciones y límites. Se verificó sintaxis de app.mjs. Los seis archivos nuevos de código/interfaz/pruebas se cotejan por hash con los ejecutados.

Se intentó la navegación HTTP por loopback en Chromium, bloqueada por política del entorno (ERR_BLOCKED_BY_ADMINISTRATOR). Se ejecutó después un harness offline: mismo HTML y CSS embebido, mismos módulos con sólo los especificadores relativos reescritos a un import map de data URLs, sin alterar su lógica. Chromium 144.0.7559.96, 1440×900, 390×844 y 320×720; tres recorridos aprobados. Cada recorrido verifica arranque con 24 piezas y 7 equipadas, 7 clases/24 dificultades, cambio a TXX, generación de 10 piezas, origen, filtro arma, cotización/cobro de engarce, inserción/retirada, combinación, XP legendaria, cambio a nivel 1 con desequipado automático; sin errores JS ni scroll horizontal de documento. Se capturó PC y móvil mediante el mismo harness. No se verificó el servicio HTTP normal ni dispositivo físico. Falta prueba de Live Server en la computadora del propietario, navegadores adicionales y revisión de accesibilidad completa.

```sh
node --test tests/balance-v2/*.test.mjs
node --check loot-lab/app.mjs
# Opcional, sólo si Playwright Python y Chromium están disponibles:
python tools/balance-v2/visual-smoke.py
```

CHROMIUM_PATH permite indicar el ejecutable de Chromium para el smoke.

## Continuación

007F: fabricación y economía, con tasas de adquisición, transacciones y materiales. No integrar al juego hasta cumplir las dependencias oficiales y prueba física. Los presupuestos siguen siendo candidatos; esta interfaz permite experimentar con los módulos existentes, no añade poderes de equipamiento ni sets ni recalibra curvas.

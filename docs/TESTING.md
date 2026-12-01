# Protocolo de verificación del ARPG

## Evidencia disponible

[EXTRACTION_CHECKS.json](EXTRACTION_CHECKS.json) registra resultados históricos satisfactorios para las comprobaciones de sintaxis de los dos scripts y las referencias del HTML. ARPG-000 comprobó documentación, Git y preservación de los archivos. Los pasos siguientes quedan pendientes de ejecución en ARPG-001.

## Preparación y sintaxis

1. Abrí en VS Code la carpeta que contiene `index.html`. Si Live Server ya está disponible, hacé clic derecho en ese archivo y elegí **Open with Live Server**. Usá la dirección que abra la extensión. Si Live Server no está disponible y ya hay Python, el [README](../README.md) documenta cómo servir la carpeta sin esa extensión.
2. Usá un perfil de navegador descartable. Crear personaje, borrar partida o probar Hardcore puede cambiar el almacenamiento. Conservá el mismo origen (protocolo, host y puerto) al verificar una recarga.
3. Con Node.js disponible y desde la raíz, comprobá sintaxis sin ejecutar el código del navegador.

   ```sh
   node --check js/boot.js
   node --check js/main.js
   ```

   Registrá código de salida y mensaje. Si Node.js no está disponible, marcá esa comprobación como bloqueada y continuá con los casos de navegador.

4. Abrí las herramientas de desarrollo con F12. En **Consola**, habilitá la conservación del registro durante recargas. En **Red**, confirmá que se cargan los scripts y el CSS locales. En modo 3D comprobá la solicitud de Three.js. Registrá errores JavaScript, problemas de red y fallos WebGL con su ubicación.

## Casos manuales propuestos

| Caso | Pasos y resultado esperado |
|---|---|
| Inicio y personaje | Abrir el menú principal, iniciar una partida, revisar las clases visibles, confirmar una clase y entrar al Refugio. Verificar clase, atributos iniciales y ausencia de errores que bloqueen el flujo. Repetir con una clase de ataque a distancia. |
| Movimiento y combate | Mover con WASD o flechas y con puntero. Probar colisiones, esquiva y pausa. En campo, enfrentar enemigos normales y, si es accesible, un élite o jefe. Verificar daño, muerte, efecto de las habilidades habilitadas y enfriamientos. |
| Botín y equipo | Recoger un objeto, abrir la mochila, equiparlo y volver a quitarlo. Verificar correspondencia entre ranura, inventario, atributos y HUD. Si un drop no aparece, registrar la condición y probar el generador por separado como control, si está disponible. |
| Experiencia y pasivas | Registrar XP antes y después de bajas. Al subir de nivel, comprobar el progreso y asignar una pasiva alcanzable. Documentar con datos de partida si se usa una opción de administración para alcanzar el umbral. |
| Mapas y actividades | Salir del Refugio, abrir mapa, usar una puerta y volver. Probar una cueva o mazmorra accesible y, cuando se pueda iniciar con el estado disponible, un contrato o fisura. Verificar transición, objetivo y recompensa. |
| Guardado y carga | Realizar una acción que dispare el guardado, como equipar un objeto o asignar una pasiva. Antes de recargar, anotar clase, nivel, XP, equipo y pasivas. Recargar en el mismo origen, elegir continuar y contrastar los datos. Revisar `arpg-fase5` en las herramientas de almacenamiento sin editarlo. |
| Regresión 2D/3D | Repetir inicio, desplazamiento, cruce de zona y combate en cada modo mediante la opción del menú. Comparar cámara, clics, barras de vida, HUD, minimapa y legibilidad en escritorio y ventana estrecha. En un perfil descartable, bloquear solo la solicitud del CDN y recargar para observar si el juego es utilizable en 2D. |
| Pruebas internas | Desde Opciones, ejecutar las pruebas con una partida descartable y después de las pruebas manuales. Registrar cada resultado. La suite cambia elementos del estado y de las zonas. |

## Registro de resultados

Para cada caso, registrar commit, fecha, navegador y versión, URL de prueba, modo gráfico, clase, dificultad y estado inicial. Anotar pasos numerados, resultado esperado, resultado observado y estado (**aprobado**, **falló**, **bloqueado** o **pendiente**). Adjuntar el mensaje de consola y, si aporta contexto, captura o video sin datos sensibles. Si el caso depende del azar, indicar intentos y condiciones. Incorporar al [HANDOFF](HANDOFF.md) el resumen y los pasos de reproducción de fallos.

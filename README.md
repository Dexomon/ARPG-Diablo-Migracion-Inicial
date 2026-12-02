# ARPG – Migración inicial

Esta carpeta contiene una primera extracción estructural del prototipo existente. No es una reescritura del juego.

## Qué se movió
- `index.html`: estructura de interfaz y elementos del DOM.
- `css/main.css`: estilos que estaban dentro de la etiqueta `<style>`.
- `js/boot.js`: pequeño script de arranque que prepara el estado inicial y el manejador de errores.
- `js/main.js`: script principal del juego, conservado como JavaScript clásico para mantener disponibles las funciones globales usadas por los atributos `onclick` existentes.
- `legacy/`: copia intacta del HTML original recibido.
- `docs/`: estado y plan de migración.

## Cómo abrirlo
Recomendado: abrir esta carpeta en VS Code y ejecutar `index.html` con la extensión **Live Server**. También se puede servir la carpeta con Python: `python -m http.server 8000` y abrir `http://localhost:8000`.

No abras `legacy/ARPG – Fase 1 (1).html` para probar la versión migrada: ese archivo es la copia de respaldo.

## Importante
Esta etapa todavía no divide la lógica del juego por sistemas. `main.js` sigue siendo un archivo grande a propósito: primero comprobamos que la extracción de HTML/CSS/JS arranque correctamente. En las siguientes etapas separaremos sistemas completos, respetando dependencias y orden de inicialización. No convertir `main.js` a `type=module` ni mover funciones aisladas sin revisar sus dependencias globales.

## Modo experimental Loot 2.0

Desde el menú principal elegí **Probar Loot 2.0 (partida separada)** o abrí `index.html?loot2=1` mediante el mismo servidor. Combatí y regresá al Refugio; Pausa → **Loot 2.0 · Taller experimental** abre el equipo, herrero, joyero y Cubo. El botín y materiales 2.0 persisten en un guardado independiente; el combate clásico sigue como control y las estadísticas 2.0 son una vista previa. Volvé al modo clásico desde el menú sin borrar su partida. [Uso, alcance y pendientes](docs/ARPG-007I1.md).

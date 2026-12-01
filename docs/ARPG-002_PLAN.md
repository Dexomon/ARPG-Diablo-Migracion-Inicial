# ARPG-002-PREP — Primera extracción de balance

**Recomendación:** extraer juntos los diez umbrales de temporada (`SPT`) y la función que traduce puntos a nivel (`seaTier(p)`). Se puede verificar cada salto de nivel con entradas deterministas. El guardado, los premios y el Códice seguirán consumiendo el mismo resultado.

Base de análisis: `main` en `5362fdb`. El checkout inicial de Cloud estaba limpio en `qa/arpg-001-fase-a`, commit `6e04956`. El árbol de archivos coincide con el del merge de esa rama en `main`. La [Fase A](TEST_RESULTS.md) probó los ejecutables de `f534e8b` y registró 33/33 casos internos en 2D y en 3D con entrega controlada de Three.js r128. Las líneas siguientes corresponden a [main.js](../js/main.js) en la base analizada.

## Tres candidatos

| Unidad y tamaño | Entradas y consumidores | Beneficio, riesgo y cobertura |
|---|---|---|
| **A. Umbrales de temporada.** `SPT` y `seaTier(p)`, parte de la línea 1855. Diez enteros y una función flecha. | La función cuenta umbrales que cumplen `p >= x`. Solo lee su argumento y la tabla. La usan `seaS` para el historial mensual, `seaMax` para el máximo, `seaAdd` para anunciar avances, `seaClaim` para habilitar premios y `renderCod` para mostrar el nivel. El Códice lee además `SPT[t]` para mostrar el próximo umbral (1856–1866). | **Riesgo más bajo.** Aísla la regla completa; no se encontraron escrituras posteriores en la tabla ni reasignaciones de la función. La prueba interna de la línea 1868 acredita 60 puntos → nivel 1. Para aceptar la extracción se deben probar todos los límites y el reclamo tras una recarga. |
| **B. Bonificación de experiencia por dificultad.** `xpBonus(d)`, líneas 48–49. Cuatro valores iniciales y dos tramos exponenciales. | Solo lee `d`, literales y `Math.pow`. La llaman `killMobs`, `kill`, `openCache`, la tabla de dificultad y `difHTML` (138, 172, 226, 286 y 1481). El selector del DOM alimenta a varios consumidores; la concesión de XP modifica `S`. | **Riesgo bajo.** Es fácil comparar la curva de forma aislada, pero una diferencia afecta cada baja. No se encontró una redefinición ni una prueba interna exhaustiva. Exigir igualdad exacta para 0–103, en particular 3/4 y 13/14; contrastar porcentaje visible y XP de una baja controlada con la base. |
| **C. Multiplicadores de vida y daño enemigos.** `hpMult(d)` y `dmgMult(d)`, línea 50. Dos funciones flecha en una declaración. | Leen al invocarse `CFG.hpScale` y `CFG.dmgScale`. Alimentan los cálculos de enemigos, la tabla de dificultad y el panel de Admin. La vida parte de 1,6 (línea 5) y pasa a 1,8 en la línea 1477, después del primer `render()` (191). | **Riesgo medio.** Reuniría las fórmulas de combate, pero capturar una escala al cargar el archivo alteraría los resultados. La prueba interna de la línea 962 exige daño finito en Tormento XX. Comparar base y extracción para 0–103 con ambas escalas de vida y comprobar el primer render y el estado final. |

### Por qué empezar por A

`const` fija el identificador y permite modificar el contenido de una tabla. En el arranque se amplían `CFG.afx` (485) y `CFG.classes` (1142), se modifican habilidades de `SK` (1019) y se reconstruye `DIFS` hasta Tormento C (1478). También hay dos declaraciones de `weights` (51 y 482) y funciones como `kill` que otras secciones capturan y reasignan. La ubicación de la primera declaración por sí sola no identifica el comportamiento en ejecución.

En A, los efectos están en los consumidores. `seaS` toca fecha y guardado, `SR` contiene acciones que conceden premios, y `renderCod` actualiza el DOM. Se puede separar el cálculo dejando esos contratos en su posición. La misma línea 1855 declara también `SEAS`, los nombres de los meses temáticos que usa el Códice.

## Implementación futura de ARPG-002

**Condición de inicio.** ARPG-001 sigue en progreso y ARPG-002 está bloqueada. Completar los casos críticos de Fase B y registrar sus resultados: carga directa de r128 con GPU física, comparación de cámara, puntero, HUD y minimapa, combate natural en 2D, cierre de actividad con recompensa y recarga con progreso natural. Registrar fallos reproducibles en tareas propias y obtener autorización para implementar la extracción. [Protocolo](TESTING.md) · [Continuación local](TEST_RESULTS.md)

1. **Guardar la referencia.** Anotar el SHA de partida y comprobar que las definiciones y sus consumidores coinciden con este análisis. Capturar la tabla y las salidas de la función original para los valores de aceptación.
2. **Crear `js/season-balance.js`.** Copiar la declaración léxica global `const SPT` y después `const seaTier`, conservando el array y la expresión `p => SPT.filter(x => p >= x).length`. Mantener los identificadores disponibles por nombre desde otros scripts clásicos.
3. **Ajustar `js/main.js`.** Dejar `SEAS` como declaración completa en la línea de origen y retirar las dos definiciones trasladadas. Conservar en su posición `SR`, la actualización de `S.sea`, el historial y los consumidores de la tabla.
4. **Ajustar `index.html`.** Mantener `js/boot.js` al comienzo del cuerpo e insertar el nuevo script clásico inmediatamente antes de `js/main.js` al final del cuerpo. El orden de evaluación será `boot.js → season-balance.js → main.js`. Usar etiquetas clásicas síncronas para conservar el ámbito global y los manejadores del HTML. [Decisiones ADR-001 y ADR-003](DECISIONS.md)

## Criterios de aceptación de la extracción

- **Igualdad numérica.** En contextos separados de Node, comparar el código del SHA base con el extraído. Exigir los mismos diez umbrales, en este orden: `[50,120,220,350,520,740,1000,1350,1750,2250]`. Probar 0, 60 y 2251 (niveles 0, 1 y 10). Para cada umbral de índice `i` desde cero, exigir nivel `i` en `umbral − 0,04` y nivel `i + 1` tanto en el umbral como en `umbral + 0,04`. Comparar también contra la salida original en todos los casos.
- **Carga.** Ejecutar `node --check` por separado sobre los tres scripts. Servir el checkout por HTTP y verificar que el nuevo recurso devuelve 200, que ambas declaraciones son accesibles al arrancar `main.js` y que se alcanza `window.__ready === 1` y el Refugio en 2D y 3D.
- **Consumidores y guardado.** Con una partida descartable, cruzar el primer umbral y comprobar en el Códice nivel 1 y siguiente umbral 120. Reclamar el primer premio, registrar el cambio, recargar en el mismo origen y comprobar que el nivel y el reclamo persisten y el premio solo se acredita una vez.
- **Regresión.** Tras los recorridos manuales, ejecutar las 33 pruebas internas en cada modo y comparar con la Fase A y la línea base local. Si persiste el defecto de presentación, leer los resultados desde `#tres`. Exigir los mismos resultados, ausencia de errores nuevos y diff ejecutable limitado a los tres archivos previstos. Estas comprobaciones corresponden a la implementación futura.

Los tres defectos observados en Fase A tienen reproducción, prioridad y aceptación en las entradas ARPG-004 a ARPG-006 del [backlog](TASKS.md).

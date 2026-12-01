# Diseño del juego

## Concepto

ARPG de fantasía oscura con vista isométrica. El jugador crea un personaje, parte del Refugio, explora zonas y combate en tiempo real. Las recompensas de combate y de actividades alimentan el equipo y la progresión, que permiten afrontar dificultades mayores.

## Mecánicas presentes en el código

| Sistema | Implementación identificada |
|---|---|
| Clases y personajes | Guerrero, Cazador, Arcanista, Paladín, Asesino, Nigromante y Monje. El creador incluye atributos iniciales y opciones de apariencia. Hay mascotas y compañeros. Véanse `CFG.classes`, `CLN` y `ccShow()`. |
| Combate | Movimiento, ataques, habilidades, recursos, enfriamientos, esquiva y pociones. Hay proyectiles, zonas de efecto, críticos, mitigación y efectos temporales. Véanse `step()`, `cast()`, `hurt()` y `ouch()`. |
| Habilidades | Barra editable de seis ranuras, desbloqueos por nivel, reserva por clase, runas y habilidades definitivas. Véanse `POOL`, `applyBar()` y las secciones v21, v31 y v34. |
| Enemigos y jefes | Familias de monstruos, élites con afijos, invocadores, mini-jefes y jefes con fases. Véanse `mkT()`, `BOSSES` y las secciones v23 y v27. |
| Inventario y equipamiento | Botín en el suelo, rarezas, afijos, objetos únicos y sets, mochila, alijo, gemas y ranuras. El equipo altera los atributos. Hay venta, desmantelado y mejoras. Véanse `gen()`, `lootX()`, `equip()` y las secciones v10–v11 y v15. |
| Progresión | Experiencia hasta nivel 70, Paragon, árbol de pasivas, ascendencias, Hardcore y renacer. Véanse `kill()`, `TREE`, `PARA` y las secciones v16, v23 y v39. |
| Misiones | Campaña, contratos, eventos, misiones secundarias con decisiones y desafíos diarios y semanales. Véanse `bounty()`, `runQ()` y las secciones v9, v31 y v34. |
| Exploración | Refugio con NPC, zonas conectadas por puertas, mapa, cuevas y mazmorras, salas secretas y archipiélago con viajes en barco. Véanse `startWorld()`, `loadZone()` y las secciones v17, v33 y v42. |
| Endgame | Dificultades Tormento, fisuras normales y extremas, Paragon, gemas legendarias, temporada y renacer. Véanse `riftQ()` y las secciones v24, v30, v33 y v39. |

## Estado de verificación

- **Implementado en código** corresponde al inventario anterior. La presencia de una ruta o regla en código no acredita su funcionamiento completo.
- **Verificación funcional parcial.** Las Fases A y A2 registraron recorridos naturales y controles en Chromium. La comparación con hardware físico sigue pendiente. [Resultados](TEST_RESULTS.md). El [registro histórico](EXTRACTION_CHECKS.json) cubre la extracción de archivos y ARPG-000 hizo revisión estática. El [protocolo](TESTING.md) define las pruebas de ejecución.
- **Parcial según el código**. La opción de idioma traduce parte de la interfaz (sección v13). Los mapas generados que se conservan al volver a una zona pertenecen a la sesión, según la sección v20. Esa conservación no equivale a persistir la zona completa al cerrar el navegador.
- **Propuesta futura**. Consolidar la identidad visual una vez establecida la base funcional y realizadas las primeras extracciones. Los cambios de balance, nuevas mecánicas y rediseños requieren su propia tarea.

## Dirección artística

Fantasía oscura, gótica, medieval y atmosférica, con Diablo IV como referencia de contraste y tono. Usar recursos originales, una paleta de carbón y piedra, metal envejecido, acentos rojo sangre y ámbar y tipografía sobria. Priorizar la legibilidad del HUD, del botín y de los efectos de combate antes de ampliar el ornamento.

## Dirección propuesta para la transición

Balance 2.0 debe hacer explicable cada mejora y su efecto sobre el combate. UI 2.0 organiza decisiones de personaje, mundo y endgame y devuelve el foco al objetivo jugable. Combate 2.0 se evaluará con una misma escena de referencia: reconocer el peligro, elegir blanco, esquivar y retomar el ataque con teclado, mando o toque. Separar el efecto de los controles del efecto de cambiar las estadísticas.

Para construir una identidad propia, tomar el Refugio y un encargo existente como primera muestra narrativa. Documentar quién lo pide, qué cambia en el lugar y cómo el premio refleja ese conflicto. Diseñar vocabulario de facciones, siluetas, materiales y señales de peligro reconocibles en ambos renderizadores. Revisar nombres y recursos de presentación antes de extenderlos, conservando las claves internas de progreso. [Hoja de ruta](MASTER_ROADMAP.md)

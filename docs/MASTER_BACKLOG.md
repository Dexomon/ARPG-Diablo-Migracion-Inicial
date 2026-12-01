# Backlog maestro

La ejecución de ARPG-000 a ARPG-006 se sigue en [TASKS](TASKS.md). ARPG-000 está completada; ARPG-002-PREP produjo el [plan de extracción](ARPG-002_PLAN.md). Las filas con identificadores existentes remiten a ese trabajo. P0 protege la referencia funcional y la integridad de partidas; P1 habilita la transición; P2 amplía o pule sobre una base estable. Todas las nuevas entradas son propuestas para revisión.

## Agregar

| ID · prioridad · estado | Dependencias | Alcance | Riesgo | Aceptación |
|---|---|---|---|---|
| ARPG-007 · P1 · propuesta | Evidencia A/A2; ARPG-001 para referencia física | Laboratorio de reglas v1/v2 con fixtures, reloj y semillas por subsistema. | Azar global, métricas parciales o fixtures irreales. | Repetición exacta de trazas y reporte pareado con incertidumbre, versión y entradas. [Protocolo](BALANCE_V2.md) |
| ARPG-008 · P1 · propuesta | ARPG-007 y caracterización de pagos | Contexto inmutable y procedencia por encuentro, actividad y recompensa. | Enemigos conservados, invocaciones y cobros tardíos mezclan contextos. | Pasan controles A/A, B/B y A→B en mapa y fisura; al recargar no se duplica un pago. |
| ARPG-009 · P2 · propuesta | Inventario narrativo y aprobación del propietario | Glosario original, guía visual y muestra del Refugio, un encargo y su desenlace. | Cambios de nombres pueden romper referencias o dificultar reconocer mecánicas. | Nombres de presentación separados de IDs; guion, materiales y lectura del objetivo aprobados en una muestra jugable. |

## Modificar

| ID · prioridad · estado | Dependencias | Alcance | Riesgo | Aceptación |
|---|---|---|---|---|
| ARPG-002 · P1 · bloqueada | Casos críticos de ARPG-001 | Primera extracción de temporada, manteniendo scripts clásicos. | Orden de carga y umbrales. | Paridad en 33 entradas, reclamo y recarga según plan vigente. |
| ARPG-003 · P1 · propuesta | ARPG-001 y revisión de ARPG-002 | Encapsular guardado versionado y separar sus entradas del DOM. | Pérdida de equipo, pasivas o cobros. | Guardado anterior y actual se restauran en copias, con respaldo y reclamo único. |
| ARPG-010 · P1 · propuesta | ARPG-002, ARPG-007 | Catálogo, orden de operadores y evaluador compatible para atributos, críticos, defensa, recursos y curación. | Doble aplicación de buffs y confusión DPS/daño aplicado. | Un resultado explicado por fuente; paridad v1 en fixtures y simulación de impacto. |
| ARPG-011 · P1 · propuesta | ARPG-008/010, ARPG-003 para cambios persistentes | Migrar por entregas XP/Paragon, economía, botín, fisuras y Renacer. | Inflación, salto de poder o degradación de partidas antiguas. | Por entrega: entradas/salidas trazables, guardado reversible, bandas aprobadas y control de reclamo repetido. |

## Corregir

| ID · prioridad · estado | Dependencias | Alcance | Riesgo | Aceptación |
|---|---|---|---|---|
| ARPG-004 · P1 · propuesta | Reproducción de Fase A | Visibilidad del informe de suite tras abrir Códice. | Omitir la última prueba. | Informe visible con todos los resultados en ambos modos. |
| ARPG-005 · P1 · propuesta | Reproducción de Fase A | Espera de carga 3D en modo seguro. | Bloquear el inicio normal o el respaldo. | Menú 2D interactivo al estar listo y retorno 3D probado con éxito y error de CDN. |
| ARPG-006 · P2 · propuesta | Fase A y referencia de GPU | Aviso de material en Three.js r128. | Cambio de apariencia. | Consola sin el aviso y comparación de escena en GPU física. |
| ARPG-012 · P1 · propuesta | ARPG-007 | Aislar origen de modificadores en ambos promedios de Tormento. | Doble conteo o aumento accidental de potencia. | Una pieza contribuye una vez, buff virtual cero veces; diferencias de DPS/vida registradas y aprobadas. |
| ARPG-013 · P1 · propuesta | ARPG-007 y decisión de elegibilidad | Unificar requisito efectivo, pesos por fuente y texto de rareza. | Alterar premios garantizados o una excepción de fisura. | Matriz de niveles, TII/TV y fuente normal/GR concordante con interfaz y excepciones aprobadas. |
| ARPG-014 · P1 · propuesta | ARPG-007, ARPG-003 para saneado | Límites de precisión y valores no finitos en combate, XP y guardado. | Conversión silenciosa a null o pérdida de moneda. | Fixture extremo detectado antes de persistir; guardado válido recuperable con política de rango documentada. |

## Eliminar o reemplazar

| ID · prioridad · estado | Dependencias | Alcance | Riesgo | Aceptación |
|---|---|---|---|---|
| ARPG-015 · P1 · propuesta | ARPG-003/008/010 | Reemplazar lecturas del DOM en simulación y escrituras de guardado durante consultas por comandos y vistas explícitos. | Cambiar el instante de autosave o la pausa. | Comparar antes/después al equipar, cobrar, recargar y cerrar; abrir paneles y comparar piezas conserva el estado. |
| ARPG-016 · P2 · propuesta | ARPG-015/017 y paridad de acciones | Retirar rutas de presentación y fórmulas duplicadas tras migrar sus consumidores. | Desaparece una acción contextual o exclusiva de una clase. | Matriz de equivalencia sin huecos, confirmaciones y accesos alternativos verificados; revisión de vuelta disponible. |

## Mejorar

| ID · prioridad · estado | Dependencias | Alcance | Riesgo | Aceptación |
|---|---|---|---|---|
| ARPG-001 · P0 · en progreso | ARPG-000 | Completar referencia física y contrastar pendientes de A2. | Confundir control administrativo con progreso natural. | Casos críticos con entorno y resultado según TESTING y TEST_RESULTS. |
| ARPG-017 · P1 · propuesta | Inventario UI; ARPG-015 para migrar cada ruta | Nueve destinos y HUD esencial, por recorridos completos. | Perder controles, foco, servicios NPC o funciones de Códice. | Matriz de [UI 2.0](UI_V2.md) verificada en ancha/estrecha y con entradas existentes. |
| ARPG-018 · P1 · propuesta | ARPG-001/007, medidas de ARPG-010 | Combate 2.0: percepción de peligro, selección, obstáculos, respuesta de habilidades y esquiva. | Afinar números para compensar un error de cámara o lectura. | Comparar mismo encuentro y build con entradas grabadas y prueba humana; mejora acordada en legibilidad/respuesta sin nuevas regresiones. |
| ARPG-019 · P2 · propuesta de investigación | Escena reproducible y GPU física | Perfilar cachés, texturas, geometrías, materiales propios/compartidos al viajar o cambiar aspecto. | Falso positivo por calentamiento o liberación prematura de un recurso compartido. | Informe de series repetidas, meseta o crecimiento, propietario y reproducción. Si se confirma fuga, delimitar su corrección por separado. |

El orden entre grupos lo fija la [hoja de ruta](MASTER_ROADMAP.md); la categoría describe el tipo de cambio. La comparación de fuentes de dificultad se resuelve en ARPG-008, y la decisión sobre las curvas y la compresión se apoya en ARPG-007/010/011.

# Auditoría de eventos y pueblos — A / 145A

## Actualización del 29 de diciembre

Las siete plantillas se conectaron en la partida normal en [#585](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/585). Ver [revisión, pruebas y dificultades](../2026-12-29/REVISION_148A.md) y [pueblos y caminos](../2026-12-29/PUEBLOS_Y_CAMINOS.md). La curación y el cierre único se aplican al sitio en el mundo actual. Sigue pendiente cualquier premio económico persistente. Las variantes y cadenas de Expedición siguen suspendidas.

## Estado histórico del 21 de diciembre


Inventario trazable por ID en `EVENTOS_145A.csv`: separa los eventos locales físicos de candidatos de sistemas no conectados. No sumar sus conteos como si todos fueran eventos jugables distintos: variantes, cadenas y misiones pueden referenciar el mismo sitio.

## P0 — sitios existentes recuperados en este bloque

| Familia | Cantidad | Estado antes | Acción normal ahora |
|---|---:|---|---|
| Rescate en refugios de camino (`shelter`, `rest`) | 40 | Descripción/descubrimiento | Encontrar y liberar 3 viajeros, que se retiran a punto seguro. |
| Ruinas (`ruin`) | 35 | Descripción | Reconocer marcadores de investigación reales. |
| Secretos (`secret`) | 35 | Descripción / bendición independiente | Interactuar con marcadores de descifrado. |
| Umbrales (`threshold`) | 35 | Descripción | Reconocer la ruta a través de señales físicas; no crea una mazmorra ficticia. |
| Campamentos, santuarios, torres, enclaves y variantes previas | 155 | Evento activo | Conservar y probar regresión. |

Los 35 mapas tienen 8 sitios base; los cinco campos tienen 4 adicionales. Total 300 sitios, 145 recuperados. El catálogo tiene ahora 8 familias y 40 definiciones por bioma. Mantener las diferencias de ambientación por región y no confundir recompensa única con persistencia entre personajes.

## P1 — actividades que requieren integración de autoridad

En `scripts/regional_activity_content/catalog.gd`: 12 plantillas. Cinco tienen correspondencia con familias previas de eventos: trail-hunt, camp-hunt, shelter-rescue, enclave-defense, relic-research. Siete propuestas pendientes de vincular de manera específica: search-rescue, watch-defense, ruin-research, elite-watch, elite-camp, timed-signals, timed-patrol. La investigación local de ruinas de 145A no implementa automáticamente la plantilla ruin-research.

Trabajos: auditar ofertas y sus requisitos, reutilizar E/tablón y objetivos de Arena, temporizadores vinculados a actividad, cancelación al viajar, recibo de recompensa idempotente, persistencia y pruebas de cada plantilla. No otorgar recompensas mediante presentación o texto.

## P1 — pueblos y narrativa

- 25 pueblos con 75 contactos civiles y 25 zonas de oficio. Verificar uno por uno contactos, diálogos, comerciantes y puntos de servicio. Las fachadas de oficio no equivalen a interiores jugables. Diseñar interiores y comerciantes según identidad del pueblo, no copiar todos los servicios en todos los pueblos.
- 7 misiones + 7 eventos candidatos de bosque y 28 misiones regionales de actos II–V en quest_content_v2: Z verifica coherencia, raza, facción, cronología y requisitos por campaña. A conecta objetivos y estado después. No desbloquear por entrar físicamente en una región ni habilitar Expedición.
- Mantener progresión narrativa gradual; distinguir descubrimiento de piedra, acceso por nivel vigente y permisos narrativos futuros. Mapa actual es esquema por acto; pendiente cartografía geográfica validada con la biblia y posiciones definitivas.
- Diferenciar visual y narrativamente los cinco refugios, con arquitectura propia en próximos bloques. El refugio comparte servicios/alijo y arquitectura base en 145A.

## P2 — sistemas suspendidos o ambientales

- 35 variantes de eventos regionales y 18 cadenas de World V2 declaran runtimeEnabled=false. Se registran por ID, sin activar. Tras autorización expresa, integrar al modo normal si encajan (etapas, intermediarios, fallo/cancelación y recompensa), no enviar a Expedición.
- 80 hitos visuales candidatos en landmark_core: algunos se colocan como paisaje mediante planner. No son automáticamente eventos sin terminar. Clasificar por ID: miradores/vetas pueden quedar ambientales; mercados y patios pueden tener NPC/observación; monumentos y ruinas pueden tener inspección; puentes fragmentarios no implican ruta real. Verificar colocación y accesibilidad antes de agregar mecánica.
- 105 relatos de camino en 35 regiones: planner de roadside selecciona encuentros, con interacciones existentes; no todos deben aparecer simultáneamente. Decoración y campamentos neutrales no son contratos. Verificar cada clase de interacción, persistencia y autoridad si se añade recompensa.
- Emboscada, altar maldito, cofre custodiado y jefe errante ya tienen manejadores de aparición/resolución en juego normal. Contratos, fisuras y sistemas extremos que dependan de World V2 quedan pendientes de diseño normal, no se reactivan.

Criterio para cerrar tareas: ubicación accesible, acción real, feedback HUD/diálogo claro, objetivo y resultado verificables, cancelación segura, no doble recompensa, prueba en modo normal y prueba de regresión. Gemini no recibe tareas directas; Z conserva su revisión de narrativa y el usuario decide cuándo emplear a Gemini.

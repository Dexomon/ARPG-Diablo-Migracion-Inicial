# GODOT-146A propuesta de continuación — eventos normales con ofertas

## Actualización del 29 de diciembre

Las siete plantillas se conectaron en la partida normal en [#585](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/585). Ver [revisión, pruebas y dificultades](../2026-12-29/REVISION_148A.md) y [pueblos y caminos](../2026-12-29/PUEBLOS_Y_CAMINOS.md). La curación y el cierre único se aplican al sitio en el mundo actual. Sigue pendiente cualquier premio económico persistente. Las variantes y cadenas de Expedición siguen suspendidas.

## Estado histórico del 21 de diciembre


Estado: diseño técnico para próximo bloque; no afirmar implementado. Base prevista 145A validada, nunca Expedición. A conserva autoridad, B/C/D entregas vigentes; primero comprobar ramas nuevas y evitar duplicar. Gemini no recibe tareas.

## 1. Oferta regional: adaptador de autoridad
Reutilizar regional_activity_content/offers.gd, catalog.gd, los IDs exactos del inventario 145A y el catálogo local. Construir contexto de selección con layout real, visitId estable, revisión, nivel/dificultad, capacidades realmente conectadas, sitios accesibles y disponibilidad de enemigos vivos no reservados. No anunciar capability proposal/* hasta que el objetivo esté conectado. Un sitio no puede estar ocupado por evento local + contrato simultáneamente. Exponer ofertas en tablón o contacto local sin mover al jugador de modo; para campo mostrar oferta local sólo si interactúa con el objeto/NPC correspondiente.

## 2. Siete plantillas (orden de trabajo)
| ID | Dificultad mínima normal (índice) | Pasos exactos del catálogo | Criterio |
|---|---:|---|---|
| ruin-research | 0 | 3 inspecciones en 75 s, informe en 40 s | Reutilizar marcadores survey sin resolver dos recibos por el mismo sitio. |
| search-rescue | 1 | 2 señales/50 s, 2 escoltas/90 s, confirmación/30 s | Dos NPC vivos reales; comprobar llegada a seguro, no clic a distancia. Diferente de shelter-rescue, que libera tres. |
| watch-defense | 1 | señal/25 s, 6 amenazas/90 s, informe/30 s | Seis IDs vivos reservados, muerte real, informe local; no contar neutrales ni jefes. |
| timed-signals | 1 | 3 señales/45 s | Marcadores distintos y alcanzables; reloj del estado se pausa con menú. |
| elite-watch | 1 | señal/45 s, 1 élite/100 s, reporte/30 s | Identidad de élite regional verificada y reserva; no contar jefe u otra actividad. |
| elite-camp | 2 | señal/40 s, 2 élites/120 s | Dos IDs distintos, capacidad disponible antes de ofertar. |
| timed-patrol | 2 | 4 bajas normales/60 s, retorno/25 s | Cuatro amenazas normales reservadas, contacto final en origen. |

## 3. Contrato de ejecución
- El estado tiene offerId, visitId, siteId, revision, fase, IDs de marcador y enemigos, reloj y estado final. No duplicar autoridad en HUD ni aceptar count de la UI.
- E produce una ocurrencia verificada por distancia/contacto; bajas sólo por notificación de enemigo real; rescate por NPC y zona segura. Usar las familias existentes si semánticamente coinciden.
- Descartar oferta vencida, otra semilla o visita, revisión vieja, nivel/dificultad no válidos, destino inexistente, sitio terminado, enemigo no reservado. Si población no alcanza, no ofrecer. No crear NPC o enemigos al abrir UI.
- Cancelar/liberar reservas al abandonar región, morir, cambiar vía tránsito, salir de personaje. Ocultar HUD en pueblo/interior. Guardado de resultado/recibo por personaje debe tolerar fallo de escritura; nunca entregar premio nuevo tras recargar recibo válido.
- Recompensas: definir con Balance/Loot existente, no inventar nuevos porcentajes ni dar XP desde la UI. Conservar producto de derrota normal y recompensa de actividad explícita. Registrar razón terminal (éxito/fallo/abandono).
- Pruebas: fixtures de 35 regiones × dificultad × semillas, casos reales E y combate por siete plantillas; reloj, pausa, anterior/siguiente fase, enemigo duplicado, transición entre pueblos y refugios, desconexión de contrato, perfil aislado, guardado anterior compatible, Admin sin persistencia y GUI tres tamaños. Mantener 145A sin regresiones.

## 4. Separado del bloque
No confundir 7 plantillas con 35 variantes World V2 y 18 cadenas, todas suspendidas. Z debe validar identidad cultural y campaña de 42 propuestas narrativas; 80 hitos visuales requieren clasificación por lugar, no convertir paisaje en misión mecánica automáticamente. Pueblos: comprobar 75 contactos y 25 zonas de oficio, evitar prometer tiendas sólo decorativas; cartografía definitiva tras biblia.

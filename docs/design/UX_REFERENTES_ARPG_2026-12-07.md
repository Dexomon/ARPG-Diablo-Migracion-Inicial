# Edran — auditoría comparativa de UX ARPG

Fecha de revisión: 7 diciembre 2026. Alcance: interfaces, interacción y comodidad, no una reproducción de interfaces ajenas ni un análisis exhaustivo de todos los ARPG existentes. Se estudiaron guías, anuncios y documentación pública; no se ejecutaron estos juegos. Se auditó el código de Edran en 036A y se implementó una segunda iteración 037A. Las recomendaciones no afirman que el contenido pendiente esté listo.

## Referentes y criterios
| Juego | Lección de UX | Estado Edran | Acción |
|---|---|---|---|
| Diablo III | Habilidades por ranura y runas; materiales separados; actividades de aventura | K, seis ranuras, variantes y taller; diario y selector de mazmorras | Jerarquía visual, acceso fácil, menú de actividades futuro |
| Diablo IV | Accesibilidad, filtros, protección de favoritos y marcadores de mapa | HUD compacto, filtros básicos, navegación Esc | Opciones de tamaño, reasignación, contraste; favoritos sólo con protección autoritativa |
| Path of Exile | Árbol y filtrado de botín configurables | Atlas piloto y filtros de mochila, sin filtro de suelo | Búsqueda de nodos, ruta y regreso al origen; filtros avanzados más adelante |
| Path of Exile 2 | Modificadores enlazados a habilidad y progresión avanzada | Runas ligadas a habilidad, Atlas | Explicación contextual, no sumar nuevas categorías por imitación |
| Last Epoch | Comparaciones y detalle bajo demanda, fabricación enfocada | Comparador canónico, taller por categorías | Atributos/engarces por nombre, cotizaciones persistentes en pantalla |
| Grim Dawn | Gestión directa de equipo y ficha con stats; acceso a habilidades | I, F1 y K separados | Clic derecho, resumen de stats y pestañas |
| Torchlight II | Reducir interrupciones de gestión (mascota mercader) | Comercio no completo; talleres en Refugio | Menos clics y viajes; no añadir mascota por defecto |
| Minecraft Dungeons II | Equipamiento rápido y vista de efectos | Códice, ficha, inspector | Resumen de atributos y detalle organizado |
| Titan Quest II | Separación entre mejoras y habilidades activas; reducir complejidad de maestrías | Atlas y Paragon separados | Nomenclatura entendible, estados y enlaces claros |

## Criterios de aceptación y backlog
1. Información primero: vida, recurso, nivel, habilidades, cooldown, acción contextual, objetivo actual; el resto en otro nivel de detalle. Nunca ocultar requisitos o consecuencias de operaciones.
2. Inventario: búsqueda por nombre y rareza, sort sólo de vista, equipar/desequipar directo por ID. Próximo: favoritos protegidos por autoridad de reciclaje/consumo (persistencia versionada), alijo/pestañas por tipo, comparaciones al pasar cursor sin tapar cuadrícula.
3. Ficha: cuatro tarjetas resumen confiables (DPS básico estimado, vida actual, armadura, resistencia); pestañas Resumen/Ofensiva/Defensa/Utilidad/Detalles. No usar DPS como sustituto universal de daño de habilidades.
4. Habilidades: iconos individuales originales y galería con filtros, posible previsualización de efectos de entrenamiento sin alterar perfil. No repetir tooltip largo en todos los botones.
5. Atlas: búsqueda por etiqueta o ID y regreso a raíz, estados combinando iconos y colores, tooltip con ruta. Próximo: zoom/arrastre, resumen de beneficios cuando se implemente autoridad de efectos; declarar claramente que todavía no afectan combate.
6. Taller/Cubo: cotización fija y confirmación explícita; nombres humanos en selectores, selección de pieza y operación separadas. No prometer coste ni resultado si núcleo no cotiza. Próximo: previsualización verificada de transferencia, favorito y operaciones en lote seguras.
7. Diario: activos primero; historial y bloqueados opcionales, progreso del acto y conversación arriba. Próximo: marcadores en mundo/mapa y señales de misión; requiere coordinar mapa con B/D.
8. Mapa/actividades: preservar acceso físico y aclarar cuándo es consulta o entrada; zoom, leyenda, puntos de viaje permitidos, flechas de objetivos, fichas de contrato/fisura/desafío con requisitos y recompensa autorizada. B/D diseñan e integran mapas ampliados. Núcleos piloto no equivalen a actividades publicadas.
9. Opciones: escala HUD y texto, reasignar teclado/mouse y mando, iconos de alto contraste, control de números/etiquetas, subtítulos. Mantener laboratorio sin perfiles.
10. Onboarding: tutorial contextual por acción en vez de manual; prueba de usuario sin instrucciones, medir tiempo/errores al equipar, elegir habilidad, seguir objetivo y crear gema.
11. Identidad: paleta pizarra/cobre, glifos y assets propios, no copiar visualmente menús de otros juegos.
12. Interacciones: juego teclado WASD + mouse, accesos clicables y pausa. Evitar que escribir en búsqueda active teclas de gameplay. Evaluar modo alternativo click-to-move separado, no cambiar controles actuales sin prueba de combate.

## Fuentes públicas
- Blizzard, [habilidades activas y runas](https://eu.diablo3.blizzard.com/en-us/class/crusader/active/), [Adventure Mode](https://news.blizzard.com/en-gb/article/19842936/patch-2-3-0-preview-adventure-mode), [materiales separados](https://news.blizzard.com/en-us/article/20597130/first-look-patch-2-5-0).
- Blizzard, [accesibilidad Diablo IV](https://news.blizzard.com/en-us/article/23954932/combatting-demons-with-accessibility-in-diablo-iv), [notas de UI 1.0–1.2](https://news.blizzard.com/en-us/article/24092662/diablo-iv-patch-notes-1-0-1-2).
- Grinding Gear Games, [filtros y árbol PoE](https://store.steampowered.com/news/posts/?appids=238960&enddate=1610913746&feed=steam_community_announcements), [PoE 2](https://pathofexile2.com/es).
- Eleventh Hour Games, [guía comunitaria alojada en foro oficial](https://forum.lastepoch.com/t/community-game-guide/26057), [notas de UI](https://forum.lastepoch.com/t/last-epoch-shattered-omens-patch-notes/80571).
- Crate Entertainment, [Grim Dawn Character Basics](https://www.grimdawn.com/guide/character/character-basics/), [filtro de botín](https://www.grimdawn.com/guide/items/the-hunt-for-loot/).
- Runic, [Torchlight II](https://store.steampowered.com/app/200710/Torchlight_II/).
- Xbox Wire, [Minecraft Dungeons II novedades de gamescom 2026](https://news.xbox.com/en-us/2026/08/26/minecraft-dungeons-ii-new-features-gamescom-2026/).
- THQ Nordic/Grimlore, [Titan Quest II notas de Early Access](https://store.steampowered.com/news/app/1154030?emclan=103582791474011817&emgid=523122454653043460).

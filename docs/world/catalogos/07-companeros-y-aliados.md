# 07 — Compañeros, mascotas y aliados narrativos

**Biblia v0.8 · Vista de consulta.** Separación deliberada entre compañeros de combate efectivos y aliados de historia. Los nombres inéditos de v0.1–0.7 permanecen provisionales salvo directrices expresas del propietario. Si una ficha cambia, actualizar la fuente y esta vista en la misma revisión. No son datos ejecutables.

## Compañeros y mascotas del prototipo (base main 5b748e8)

Inventario estático de js/main.js, definición COMP/PETS y setAl/allyTick/adopt en líneas 630–635. Los IDs y nombres son los visibles en esa revisión; no certifica funcionamiento actual en navegador.

| Clave técnica | Nombre visible | Categoría | Estado narrativo |
|---|---|---|---|
| templ | Templario | Compañero | Sin identidad personal definitiva |
| arq | Arquera | Compañero | Sin identidad personal definitiva |
| hech | Hechicera | Compañero | Sin identidad personal definitiva |
| lobo | Lobo | Mascota | Fauna, por desarrollar |
| buho | Búho | Mascota | Fauna, por desarrollar |
| golem | Gólem de bolsillo | Mascota | Constructo, por desarrollar |

En esta base, la tienda ofrecía mascotas y compañeros mediante adopt, y allyTick ejecutaba seguimiento y ataque; no cambiar costes, límites, capacidades ni persistencia aquí. No se han diseñado nombres, biografías o misiones de los tres compañeros reclutables. No transformar un NPC narrativo en slot de compañero sin una tarea y aceptación propias.

## Aliados narrativos candidatos

| ID | Nombre | Función |
|---|---|---|
| NPC-001 | Elira Vann, humana | Sobrevive y organiza evacuación y rutas marítimas; testifica ante el consejo. Su conflicto es asumir responsabilidad sin cargarla toda al jugador. |
| NPC-003 | Naelia Sair, Sairen | Sobrevive y conserva una copia del diario; guía el retorno de supervivientes, rescate de documento y expediciones. |
| NPC-005 | Brena Tal, Khorai | Mantiene viva la red logística; trabaja con el Refugio y gremios. Testigo de hechos externos, no de conversaciones privadas de la torre. |
| NPC-006 | Ceyr Aven, Avarim | Es dado por desaparecido durante la retirada; reaparece en una estación insular como superviviente. No hay confirmación de muerte antes del rescate. |
| NPC-008 | Neris Damar, Demar | Sobrevive, enfrenta sospechas injustas tras las incursiones y ayuda a distinguir aliados de enemigos de la Hondura. No es portavoz única de su linaje. |
| NPC-020 | Ardan Piedra Clara, magistrado Tharun | Coordinador de auxilio del Consejo; discute el cierre total de pasos con otros consejeros. NPC civil importante y aliado diplomático, no compañero obligatorio. |
| NPC-022 | Mera la de los Caminos, constructora Tharun | Independiente, protege a trabajadores y ayuda a abrir rutas. NPC de taller, interlocutora y posible aliada. |
| NPC-023 | Kaldor del Paso Roto, exguardia Tharun | Rechaza a Sárevan pero entra en conflicto con el Consejo por normas de tránsito. Puede protagonizar misión de rescate, mediación o duelo de prueba; desenlace por diseñar. |

Tarek fallece; sus notas pueden ayudar, no se vuelve compañero vivo. Irden y Mael son rivales tras la fuga. Vhor es antagonista candidato. Ceyr sólo está disponible después del rescate. Un aliado narrativo puede guiar, comerciar, aportar información, colaborar o aparecer en una misión sin seguir al jugador en combate. Tharun elegible como protagonista no implica que se haya aprobado un gigante compañero permanente. 

[Personajes](02-personajes.md) · [expedición](../04-expedicion-y-destinos.md) · [gigantes](../04-gigantes-tharun.md) · [código fuente histórico](../../../js/main.js).

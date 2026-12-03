# WORLD-003 — Geografía de la primera campaña (borrador inicial)

**Revisión 0.4 · Propuesta sujeta a revisión del propietario.** Se adelanta el esqueleto geográfico para comprobar que las reglas de WORLD-002 y la campaña permiten un recorrido coherente. No se cierra WORLD-003. Los nombres y distancias son candidatos de diseño; no son coordenadas de producción ni claves del motor.

**Ampliación 0.5:** este esquema describe una sola región continental de Edran y la ruta de campaña principal. Consultar [atlas mundial](03-atlas-mundial.md), [catálogo de asentamientos](03-pueblos-y-ciudades.md) y [guerras y pactos](03-guerras-y-pactos.md). Se mantienen los IDs REG-001–014; los nuevos continentes y archipiélagos no son niveles implementados.

## El continente conocido: Nárvena (nombre de trabajo)

Una masa continental occidental con montañas al norte, un bosque y riberas al oeste, llanuras agrícolas y río navegable en el centro, tierras áridas de meseta al este y costa al sur. El mundo no termina en sus mares; existen islas, rutas extranjeras, culturas y regiones no observadas. No afirmar que todos los pueblos conocidos pertenecen a un único reino.

El gran río baja desde las montañas al sur. La capital se encuentra en un cruce alto y relativamente protegido de crecidas; mercancías recorren el río hacia el puerto. Un Refugio de camino conecta un brazo comercial occidental con la ruta del puerto a la capital. Los exploradores salen del puerto al mar desconocido; la torre se ubica más allá de los derroteros regulares. El barco debe regresar con diario y testimonios antes de que el original viaje a la torre. No se propone teletransportación ni distorsión de distancia de la alternativa A.

## Lugares y relaciones

| ID narrativo | Nombre de trabajo | Tipo / ubicación | Función |
|---|---|---|---|
| REG-001 | Torre de la Custodia | Recinto bajo el mar exterior | Prisión, biblioteca y descubrimiento inicial; acceso por expedición |
| REG-002 | Velmara | Capital junto al río central | Rey, libro, archivo, mercado de gran escala |
| REG-003 | El Refugio | Villa de enlace al suroeste de la capital | Inicio jugable, auxilio, descanso, rutas y talleres |
| REG-004 | Puerto de Bruma | Costa sur, desembocadura del río | Astilleros, pesca, almacenes, expediciones marítimas |
| REG-005 | Montes del Umbral | Cordillera norte | Canteras, minas, nacientes, pasos, fortificaciones |
| REG-006 | Bosque de Lúvara | Oeste húmedo | Madera, animales, aldeas, rutas alternativas |
| REG-007 | Llanuras de Arven | Cuenca central | Grano, textiles, ganadería, barcazas, villas |
| REG-008 | Meseta de Neral | Este, región de lluvia escasa | Sal, minerales, oasis, caravanas, ciudades de piedra |
| REG-009 | Las Dos Riberas | Cruce fluvial al oeste de la capital | Dos ciudades autónomas, mercado y puente compartido |
| REG-010 | Humedales de Sileva | Delta y litoral oriental | Fauna, humedales, pesca, canales y depósitos |
| REG-011 | Desfiladero de la Linde | Montes del Umbral | Anclaje de Odrava, frontera disputada |
| REG-012 | Archivo de las Terrazas | Ciudad de la Meseta de Neral | Anclaje de Mairen, capas de archivos y santuarios |
| REG-013 | Puente de las Promesas | Las Dos Riberas | Anclaje de Ithrel, lugar de acuerdos interurbanos |
| REG-014 | Cuenca del Renuevo | Humedales de Sileva | Anclaje de Véscara, red de agua y recuperación |

REG-001 mantiene el ID reservado en WORLD-002; las regiones superiores y los asentamientos se relacionarán mediante un catálogo más completo. El mapa del Atlas de pasivas no representa esta geografía. Los nombres del prototipo se mantienen como claves técnicas hasta definir una traducción de presentación.

## Diagrama de conexiones, no escala

```
                   MONTES DEL UMBRAL
                        Linde (Odrava)
                         | río norte
Bosque de Lúvara — Dos Riberas — Velmara — Meseta de Neral
                    (Ithrel)       |        Terrazas (Mairen)
                         \  Llanuras de Arven
                          Refugio — ruta de abasto
                                 | río y camino
                         Puerto de Bruma — Humedales de Sileva
                                 |            (Véscara)
                            mar exterior
                                 |
                           Torre de la Custodia
```

El esquema no fija orientaciones milimétricas ni relaciones de subordinación política. El clima se justifica con relieve, humedad y agua: las montañas alimentan el río, la cuenca central es fértil sin magia obligatoria, la meseta queda parcialmente en sombra de lluvia y el delta recibe agua/nutrientes. Las fronteras se decidirán después de asignar culturas y tratados.

## Escalas de viaje candidatas

- Refugio a Puerto: 2–3 jornadas por ruta ordinaria.
- Refugio a Velmara: 3–5 jornadas según camino y carga.
- Velmara a pasos de montaña/archivos del este: 6–12 jornadas según ruta.
- Puerto a la torre: varias semanas de travesía de mar abierto, el trayecto exacto depende de posición y vientos. Un barco de regreso no aparece de inmediato en la capital.
- Los tiempos son decisiones de ficción y no duración que debe jugarse literalmente. Usar escenas/resúmenes de viaje, mapas de etapas y transiciones.

## Cambios de la campaña

Antes de la guerra, rutas y pueblos tienen conflictos propios, comercio, festividades y fauna. Tras la fuga de Sárevan: guardias cambian de alineación, mercaderes buscan rutas alternativas, comunidades reciben desplazados, santuarios se convierten en puntos de disputa. El Arquitecto necesita controlar una red de lugares, no todo el continente simultáneamente. Sus enemigos tampoco forman automáticamente una alianza universal.

El orden candidato de restituciones crea un recorrido geográfico variado: norte (Límite), este (Testimonio), oeste (Vínculos), sur/delta (Renuevo). Son visitas en distintos momentos de la guerra, no cuatro puertas cerradas hasta hallar objetos idénticos. Para rutas iniciales y endgame, cada bioma contiene también zonas que no dependen del conflicto central.

## Pendientes de WORLD-003

Dibujar mapa de ficción con fronteras, relieve, drenaje, distancias, al menos dos ciudades/pueblos relevantes por región, lugares de descanso de Titanes no necesariamente conocidos y rutas marítimas. Inventariar todas las localizaciones del prototipo y asignar relaciones antes de renombrar. Revisar nombres, demografía y qué territorios pertenecen a qué culturas. No añadir mapas reales, escenas, viajes o simulación hasta tarea de integración independiente.

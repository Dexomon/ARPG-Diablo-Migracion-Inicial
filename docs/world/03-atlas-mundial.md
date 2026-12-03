# WORLD-003 — Atlas del mundo conocido y desconocido

**Revisión 0.7.** Dexo solicita un mundo considerablemente mayor, razas mezcladas y sociedades diversas, conflictos anteriores a la guerra y libros diegéticos. Los nombres, escalas y distribuciones siguientes son propuestas, no modelos, mapas ni fronteras implementados. Se conserva el continente inicial [Nárvena](03-geografia-candidata.md), con Velmara, el Refugio, el Puerto de Bruma y los cuatro anclajes. La primera campaña no necesita explorar el mundo entero.

## 1. Escala y estructura

El mundo de trabajo se denomina **Edran** (nombre provisional). Cuatro grandes masas continentales, dos conjuntos insulares y mares que las conectan. Existen territorios no cartografiados; no se fija el tamaño real del planeta, número de continentes totales, población mundial o longitud de costa. El Infierno es un ámbito distinto con accesos anclados, no un quinto continente geográfico; los mares no son portales por defecto.

| ID territorial | Nombre | Posición conceptual | Territorios / identidades diferenciadas |
|---|---|---|---|
| REG-015 | Nárvena | Centro-occidente; clima templado, relieve norte, mesetas al este y litoral meridional | Reino custodio de Velmara, ciudades fluviales autónomas, comunidades del bosque, ligas mineras, costas y desiertos |
| REG-016 | Kharavel | Este del Mar de las Velas; grandes mesetas, grietas, estepas, valles fértiles | Confederación de cuencas; ciudades fortificadas, caravanas, observatorios, clanes de piedra |
| REG-017 | Eirvann | Norte y noroeste; fiordos, tundra, bosques fríos, volcanismo localizado | Asambleas de valle, puertos de estación, fortalezas de frontera, comunidades de altura |
| REG-018 | Namaris | Sur del Mar de las Velas; selvas, sabanas, deltas y cordilleras húmedas | Ciudades de canales, ligas de riego, sociedades forestales y reinos de piedra |
| REG-019 | Islas de la Senda | Cadenas insulares entre Nárvena y Kharavel | Puertos libres, santuarios marinos, balizas, talleres de embarcaciones |
| REG-020 | Archipiélago del Último Viento | Océano exterior al oeste; rutas poco frecuentes, tormentas y tierras aisladas | Comunidades insulares, ruinas, fauna marina y observatorios; algunas islas desconocidas |
| DIM-001 | Infierno / La Hondura | Ámbito no geográfico conectado por puertas limitadas | Dominios demoníacos diversos, rutas propias, jurisdicciones hostiles y neutrales; no equivale a ultratumba universal |

Torre REG-001: mar exterior, más allá de rutas meridionales ordinarias de Nárvena, alejada de los archipiélagos comerciales y visible sólo a corta distancia. No fijar coordenadas exactas antes de diseñar acceso y profundidad.

## 2. Esquema de conexiones (no escala)

```
            EIRVANN
        fiordos / rutas de invierno
                |
 Último Viento -- NÁRVENA -- Islas de la Senda -- KHARAVEL
       mar exterior | capital / Refugio / puerto  /
                     Mar de las Velas -----------
                         |
                       NAMARIS
                        deltas

        Torre REG-001: mar exterior meridional
        DIM-001: accesos físicos específicos, no escala del mapa
```

Escalas de viaje ficticias propuestas: jornadas dentro de una región; semanas entre extremos de un continente; semanas o meses entre continentes por rutas de vela y estaciones. Los viajes son abreviados por escenas, mapas y transiciones en gameplay, no tiempos de espera reales. No confundir ruta conocida con frontera política. Las sociedades no usan un calendario único. La circulación depende de caminos, puentes, mulas, barcazas, navegación, agua y estaciones; las rutas mágicas requieren condiciones ya definidas, no conectividad ilimitada. La lengua mercantil común no reemplaza lenguas locales ni el Veyr antiguo.

## 3. Distribución narrativa de la campaña

- Actos I–III: Nárvena y torre; establecer cotidianeidad, instituciones, diferencias regionales y consecuencias del engaño. Deben existir lugares seguros y amenazas anteriores al retorno.
- Actos IV–VI: gran parte de Nárvena, enclaves de otras tierras y primeras incursiones limitadas en DIM-001. Las guerras de otros continentes se manifiestan mediante mercaderes, refugiados, embajadas, expediciones y consecuencias locales, no promesa de una simulación mundial.
- Contenido posterior/expansiones: regiones remotas con historias propias, rivalidades, ruinas, culturas, mitologías menores y especies. No convertir cada descubrimiento en una extensión del mismo pacto ni hacer que el antagonista de toda expansión sea Sárevan.
- Nárvena contiene los cuatro anclajes de restitución ya establecidos (REG-011–014). Conocer otros continentes no cambia que la primera salvaguarda titánica esté en su ámbito original; precisar historia de esos anclajes en WORLD-002/006.
- El atlas editorial es una meta de contenido. No se determina aún la cantidad de mapas jugables, dimensiones, nivel de detalle, número de polígonos ni coste de producción. Primero una región vertical completa.

## 4. Ecología y culturas

Edran no se divide en territorios de una sola raza por definición. Las rutas comerciales y migraciones anteriores al año 0 produjeron convivencias, matrimonios, lenguas compartidas, comunidades desplazadas y ciudades de composición diferente. Los pueblos desarrollaron métodos para sobrevivir a criaturas y negociar con entidades menores tras la ruptura del orden de los cinco. No todos los lugares tuvieron veinte siglos de paz ni estabilidad.

Con la [ampliación de razas](04-razas-fantasticas.md) se proponen 18 linajes y se suman seis asentamientos regionales a los 32 previos. Los Tharun de talla gigante requieren espacios y abastecimiento específicos, no un continente nuevo ni identificación con los Titanes. Son NPC y enemigos, nunca personajes jugables. [Historia política](03-historia-antigua-y-reinos.md) vincula seis sociedades anteriores con el mapa actual. Mantener el mapa de cuatro continentes y dos archipiélagos.

Las categorías de fauna, linajes conscientes, espíritus y estructuras animadas se distinguen: un animal hostil no es una raza moralmente enemiga. Los enemigos de una facción se identifican por conducta, rol y afiliación. El [catálogo de pueblos y ciudades](03-pueblos-y-ciudades.md) amplía las relaciones. Las escalas de población son estimaciones ficticias a revisar según abastecimiento y asentamientos asociados; no se simulan NPC uno a uno.

## 5. Compatibilidad con regiones del prototipo

Inventario observado en js/main.js del main base 5b748e8, BIO y zinfo: Bosque Maldito, Desierto de Ceniza, Cumbres Heladas, Ciudadela Caída, Abismo Infernal, Refugio (town), archipiélago e islas procedurales. Se propone tratarlos como lugares locales, no continentes: Bosque Maldito = un tramo peligroso del Bosque de Lúvara; Desierto de Ceniza = sector de Neral; Cumbres Heladas = sierra del Umbral; Ciudadela Caída = fortaleza en frontera del centro; Abismo Infernal = acceso y recinto limitado de DIM-001. Mantener IDs, portales, nombres visibles, niveles y destinos en código hasta un PR de integración. La presencia de rutas en el código no verifica su funcionamiento completo.

Las islas del prototipo no son automáticamente países o todas las islas de Edran. Sus destinos, escala y comercio se ampliarán en WORLD-007. Las zonas actuales conservan comportamientos y nombres hasta revisión separada.

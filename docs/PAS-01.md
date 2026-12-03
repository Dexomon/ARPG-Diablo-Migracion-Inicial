# PAS-01 — Atlas de disciplinas

Núcleo experimental sobre `main@a102532`. La referencia de diseño es el [plan del propietario](ARPG-Pasivas-2.0-Plan.md). Las cifras de combate y los nombres de trabajo siguen sujetos a diseño. El motor, los guardados de ambos perfiles y las pasivas clásicas siguen usando sus proveedores habituales.

## Catálogo piloto

| Grupo | Disciplina de muestra | Asignables |
|---|---|---:|
| Guerrero | Dominio del hierro | 12 |
| Cazador | Rastreo | 12 |
| Arcanista | Canalización | 12 |
| Paladín | Égida | 12 |
| Asesino | Sigilo | 12 |
| Nigromante | Vínculos | 12 |
| Monje | Cadencia | 12 |
| Compartido | Vitalidad | 18 |
| Compartido | Resguardo | 18 |

A los 120 asignables se suman siete raíces gratuitas. Los IDs son independientes del nombre que ve el diseñador. Cada muestra tiene una etiqueta de intención y uno de los seis tipos del plan. Los ramales tienen enlaces alternativos. Desde cada raíz se puede llegar a cualquier posición general sin pasar por otra raíz. Los 28 territorios de 60 nodos son la meta de PAS-03.

## Reglas candidatas y decisiones del piloto

- **Puntos.** El consumidor entrega los recibos autorizados para ese personaje. Los fixtures conceden un punto por identificador único entre 70 de nivel, 30 de campaña y 20 de endgame. El conjunto se sincroniza por identidad. Importar exige que cada recibo esté respaldado por la autoridad externa. Los hitos son de prueba hasta que se diseñe la progresión.
- **Costes.** La propuesta de este piloto cobra un punto por posición y dos por clave, con un máximo de tres claves. La cotización calcula el camino de menor coste adicional con Dijkstra, contempla los nodos ya comprados y el cupo de claves. Devuelve la ruta y su asequibilidad incluso cuando faltan puntos.
- **Maestrías.** El piloto permite una opción entre dos por nodo después de adquirir la maestría y sus dos notables de referencia. Para retirar un notable requerido, primero se deselige la opción. Las etiquetas de maestría se guardan para probar las reglas de selección.
- **Joyas.** Cada engarce comprado admite una referencia de prueba propiedad del personaje. Un ID sólo puede aparecer una vez. Retirar el engarce o reiniciar libera la referencia. Los costes y potencias de joyas de producción se calibrarán por separado.
- **Operaciones.** Asignar, reembolsar, planificar, elegir, engarzar y reiniciar producen instantáneas nuevas. Reembolsar exige conservar la conexión con la raíz propia. Los planes guardan objetivos offline y sobreviven al reinicio de asignaciones. La selección de objetivos y la cotización tienen coste cero en el libro de puntos.
- **Persistencia experimental.** El JSON contiene esquema 2, identidad y SHA-256 de reglas del catálogo, clase, revisión, recibos, asignaciones, maestrías, referencias y objetivos. La raíz se deriva de la clase. La huella cubre rutas, costes, tipo, opciones y requisitos; las etiquetas traducibles quedan fuera. Al importar se recalculan saldo y restricciones. El llamador puede exigir una revisión concreta. La huella comprueba compatibilidad de catálogo; la autoridad del progreso debe venir del consumidor.
- **Límite de esta entrega.** El núcleo sólo produce datos y validaciones. Los efectos, la UI, el adaptador de estadísticas y la migración de partidas corresponden a entregas posteriores. El JSON provisional de esquema 1 del primer borrador se rechaza. Ese esquema nunca se conectó a un guardado jugable.

## Reproducción

Desde la raíz, con Node 24 y su Web Crypto integrado:

```sh
node --test --test-isolation=none tests/passives-v2/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
```

```js
import {pilotAtlas} from './js/passives-v2/pilot.mjs';

const atlas = await pilotAtlas();
const authority = {earned:['nivel/1'], jewels:[]};
const initial = atlas.empty('guerrero', authority);
const route = atlas.quote(initial, 'hierro-1', authority);
const trained = atlas.allocate(initial, route.path[0], authority);
const restored = atlas.deserialize(atlas.serialize(trained, authority), authority, trained.revision);
```

La prueba de estrés construye un grafo independiente de 28 × 60 asignables más siete raíces. Cotiza un extremo a 1.680 puntos, compra los 120 permitidos, rechaza el punto 121, serializa, recarga y reembolsa los 120. Esta prueba mide el comportamiento del núcleo con un catálogo grande y no requiere renderizador.

Resultado en Node v24.22.3: 10/10 pruebas específicas y 143/143 en la regresión completa (25,94 s), sin fallos ni omisiones.

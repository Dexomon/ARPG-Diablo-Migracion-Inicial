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
- **Persistencia experimental.** El JSON contiene esquema 3, ID estable de personaje, identidad y SHA-256 de reglas del catálogo, clase, revisión, recibos, asignaciones, maestrías, referencias y objetivos. La raíz se deriva de la clase. La huella cubre rutas, costes, tipo, opciones y requisitos; las etiquetas traducibles quedan fuera. Al importar se recalculan saldo y restricciones. El llamador puede exigir una revisión concreta. La huella comprueba compatibilidad de catálogo; la autoridad del progreso debe venir del consumidor.
- **Límite de esta entrega.** El núcleo sólo produce datos y validaciones. Los efectos, la UI, el adaptador de estadísticas y la migración de partidas corresponden a entregas posteriores. Los esquemas provisionales 1 y 2 carecen de propietario verificable y se rechazan. Ambos se usaron exclusivamente en el laboratorio.

## Reproducción

Desde la raíz, con Node 24 y su Web Crypto integrado:

```sh
node --test --test-isolation=none tests/passives-v2/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
```

```js
import {pilotAtlas} from './js/passives-v2/pilot.mjs';

const atlas = await pilotAtlas();
const authority = {characterId:'partida-17/personaje-2', cls:'guerrero', earned:['nivel/1'], jewels:[]};
const initial = atlas.empty('guerrero', authority);
const route = atlas.quote(initial, 'hierro-1', authority);
const trained = atlas.allocate(initial, route.path[0], authority);
const restored = atlas.deserialize(atlas.serialize(trained, authority), authority, trained.revision);
```

La prueba de estrés construye un grafo independiente de 28 × 60 asignables más siete raíces. Cotiza un extremo a 1.680 puntos, compra los 120 permitidos, rechaza el punto 121, serializa, recarga y reembolsa los 120. Esta prueba mide el comportamiento del núcleo con un catálogo grande y no requiere renderizador.

## Revisión correctiva del PR #23

Cada maestría requiere exactamente dos notables distintos de su región. El constructor comprueba el catálogo completo antes de publicar el grafo. La importación y los comandos comprueban que el ID y la clase coincidan con la autoridad que proporciona el consumidor. El consumidor debe obtener ambos del personaje activo por un canal independiente del JSON. El esquema identifica al propietario; autenticar archivos editados externamente exigiría una autoridad de persistencia adicional.

El visor podrá leer cuatro propiedades congeladas. `nodes` expone fichas por orden de ID; `edges` contiene pares de IDs en orden canónico, uno por conexión bidireccional; `regions` contiene fichas con `id` y `nodeIds`; `roots` relaciona cada clase con su ID de raíz. Las listas internas y fichas también están congeladas. El piloto conserva 120 asignables más siete raíces.

La cola de prioridad de Dijkstra usa un montículo binario. La búsqueda registra el mejor coste por par de nodo y cupo consumido al encolar. Así conserva las alternativas que llegan a un cruce con más claves disponibles. El desempate usa el número de claves y el ID. En el piloto, las 840 cotizaciones desde raíces vacías coincidieron en coste con una relajación independiente de aristas y pudieron comprarse en el orden indicado.

### Medición reproducible

```sh
node tools/passives-v2/routes.mjs
```

El comando mide la API pública de cotización en un grafo sintético determinista de 1.687 nodos y 4.818 aristas. Incluye anillos, atajos y consultas con cero a tres claves ya compradas. Tras 28 consultas de calentamiento se miden dos vueltas de 28, en el mismo orden. Se informa la mediana y el percentil 95 por rango más próximo. La suma de costes de las 56 rutas medidas fue 1.230 en ambas revisiones.

| Implementación | Mediana | p95 |
|---|---:|---:|
| PR antes de corregir, `7658105` | 93,94 ms | 233,20 ms |
| Cola de prioridad | 1,91 ms | 3,21 ms |

Medición en Node v24.22.3, Linux Cloud, CPU AMD EPYC 9V74. Para reproducir la línea base, copiar el mismo script en `tools/passives-v2/` de un checkout de `7658105` y ejecutar el comando allí. La auditoría independiente informó 91,39 ms y 417,88 ms; la comparación de la tabla utiliza exclusivamente las dos ejecuciones de este entorno. Son tiempos de cálculo en Node. El coste de interacción y renderizado en dispositivos físicos corresponde al futuro visor.

Resultado de esta revisión: 15/15 pruebas específicas y 148/148 en la regresión completa (25,81 s), sin fallos ni omisiones.

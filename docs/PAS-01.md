# PAS-01 — Atlas de disciplinas

Núcleo experimental basado en `main@a102532`, después de los PR #20 y #21. Se importa desde Node o desde un consumidor explícito. El juego sigue usando el árbol clásico. El Atlas carece de importadores en el arranque y de acceso a DOM, almacenamiento, equipo o fórmulas de daño.

## Alcance del piloto

El catálogo tiene 120 posiciones asignables y siete raíces de clase gratuitas. Las raíces quedan fuera del presupuesto. El piloto distribuye las posiciones en 28 regiones. Como topología provisional, las regiones forman un anillo, cada una tiene un ramal y las siete clases empiezan a intervalos de cuatro regiones. Ocho regiones contienen cinco posiciones y veinte contienen cuatro. Los identificadores de posición permiten probar rutas sin adjudicarles atributos, poderes ni nombres de lore.

La autoridad que llama al módulo suministra el presupuesto de puntos como entero seguro no negativo. El piloto cobra un punto por nodo. El motor del grafo admite costes enteros positivos por posición. El reembolso devuelve exactamente el coste correspondiente. La obtención de puntos por progresión y los valores de las bonificaciones quedan pendientes de contrastar con la especificación del propietario.

## Contrato y persistencia

- `createAtlas(definition)` copia el catálogo y valida identificadores, regiones, costes, raíces y aristas. Cada posición debe ser alcanzable desde cada clase sin usar raíces ajenas como puentes.
- `empty(cls)` crea el libro de asignaciones inicial. `allocate` exige una ruta de posiciones asignadas hasta la raíz propia y saldo suficiente. `refund` recalcula la conectividad: permite rutas alternativas y rechaza deshacer un puente si se perderían posiciones. Ambas operaciones devuelven una nueva instantánea.
- `validate` recalcula gasto y saldo. `serialize` emite versión de esquema, versión de atlas, clase e identificadores ordenados. `deserialize` vuelve a validar todo frente al catálogo y presupuesto del llamador. Se puede descartar el resultado de una operación fallida conservando la instantánea anterior.
- El JSON pertenece a un consumidor experimental. Integrarlo en un perfil clásico o Loot 2.0 requerirá un contrato posterior de migración y de aplicación exclusiva de bonificaciones.

```js
import {pilotAtlas} from './js/passives-v2/pilot.mjs';

const atlas = pilotAtlas();
const initial = atlas.empty('guerrero');
const trained = atlas.allocate(initial, 'r1-n1', 1);
const restored = atlas.deserialize(atlas.serialize(trained, 1), 1);
const refunded = atlas.refund(restored, 'r1-n1', 1);
```

## Verificación

```sh
node --test --test-isolation=none tests/passives-v2/*.test.mjs
node --test --test-isolation=none tests/*/*.test.mjs
```

El estrés usa una topología independiente de 28 regiones de 60 posiciones y siete raíces adicionales. Asigna las 1.680, serializa y recupera el estado, intenta retirar un puente y reembolsa las 1.680 en orden inverso. La búsqueda de conectividad es iterativa y revisa como máximo los nodos y aristas seleccionados a partir de la raíz. Cada cambio valida la instantánea de entrada y la de salida; la serialización ordena los IDs para producir una representación estable.

## Estado de la especificación

Se consultaron `AGENTS.md`, `docs/MECANICAS_FUTURAS.txt`, el registro de tareas y la entrega. Al preparar el borrador, `ARPG-Pasivas-2.0-Plan.md` no estaba disponible en el repositorio ni en los adjuntos accesibles. Revisar contra ese archivo las regiones, el coste, la política de reembolso, los presupuestos y el formato antes de aprobar la entrega.

Con Node v24.22.3 la regresión completa pasó 140/140 en 27,7 segundos. Siete pruebas corresponden al Atlas, incluido el estrés de asignación y reembolso. Las otras 133 corresponden al juego, los laboratorios y los modelos.

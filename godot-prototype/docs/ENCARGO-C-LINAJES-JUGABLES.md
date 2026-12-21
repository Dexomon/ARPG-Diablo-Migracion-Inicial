# Elegir un linaje en Edran

En **Crear → Elegí una clase → Personalizar → Linaje** se puede elegir cualquiera de los 18 [linajes de la biblia](../../docs/world/catalogos/04-razas.md) para cualquiera de las siete clases. La autorización incluye a los Tharun y actualiza la restricción jugable de la etapa civil. Sigue abierta la representación de la escala de un gigante en el mapa. La decisión no asigna nación, actitud frente al jugador, oficio, moral ni facción a nadie.

El primer cambio conserva las prendas y sus tintes. Al volver se recupera el borrador de cada pareja de clase y linaje durante la sesión. Probá otra fisonomía, diadema o pendientes, los cuatro tonos del linaje y el selector libre. Vaelun puede prescindir de astas y Durgan de barba. El casco abierto deja lugar a los rasgos de la cabeza. Las botas cubren las pezuñas y la pechera oculta el manto. Probar equipo sólo cambia la vista. Antes de confirmar, la ficha indica el linaje elegido.

**Ver gesto** en la vista 3D de un linaje nuevo permite probar 17 movimientos. Caminar y correr se repiten hasta elegir Reposo u otro gesto, o salir del editor. Los gestos de una sola ejecución vuelven al reposo. No hay ataques, proyectiles ni daño en esta vista. El control se oculta con movimiento reducido o en la vista de lista.

![Referencia de caras y siluetas de la fase civil, render de Blender](lineages_c/linajes.jpg)

La imagen anterior muestra los modelos civiles que se reutilizan. Las alturas de los héroes se adaptan a la cámara. La escala de Tharun se limita a 1,38, la de Grivak a 0,76 y la de Durgan a 0,80. Garo, el vecino del puente, conserva la escala 3. El tamaño de la figura no determina el alcance, la colisión, las puertas accesibles o el área de un ataque.

## Identidad y movimiento

Cada variante parte de los gestos de la clase humana. Se aplican pequeñas rotaciones al crear la figura. Se mantienen la duración de las acciones, las claves de posición, los pies y los controles. El balanceo de las colas se trata aparte. Las descripciones de movimiento expresan la intención visual pendiente de inspección en Godot.

| Linaje | Detalle de Edran | Gesto propuesto |
|---|---|---|
| Humanos | Entre las granjas de Senda de Cal y los muelles de Bruma, las familias humanas conservan costumbres muy distintas. | Conserva las animaciones de cada clase. |
| Orvel | Los Orvel son de constitución compacta. En las galerías de Tarn trabajan junto a cuadrillas de los valles. | Pecho inclinado y apoyo compacto. |
| Lethari | Los Lethari distinguen formas con muy poca luz. En Alderoc, sus escuelas de escucha comparten el bosque con correos Avarim. | Barbilla alta y manos elevadas al conjurar. |
| Sairen | Los Sairen pueden bucear durante un tiempo. Las boyas del estuario marcan dónde volver a tomar aire. | Giro fluido y balanceo amplio. |
| Khorai | Las placas de los Khorai los protegen del clima seco. El reparto del agua también decide el destino de sus caravanas. | Poca inclinación al esquivar y recuperación corta de hombros. |
| Avarim | Los Avarim mantienen el equilibrio en pasos de altura. Incluso los correos más expertos aseguran sus cuerdas. | Brazos abiertos para equilibrarse en los virajes. |
| Nethren | Las prendas de las familias Nethren cambian con la estación. En los fiordos, los almacenes se preparan antes del hielo. | Guardia separada y retroceso visible al recibir un golpe. |
| Demares | Los Demares proceden de la Hondura. Algunos protegen a quienes cruzan las puertas y otros se oponen a su apertura. | Torso erguido y mayor elevación de los brazos al invocar. |
| Gharok | En la asamblea de Ghar-Kalan los clanes Gharok discuten las tasas del agua junto a viajeros y comerciantes. | Peso hacia delante y hombros abiertos al golpear. |
| Mavari | En Mavra del Ocaso, familias Mavari y Vaelun enlazan sus patios mediante balcones que dan al mercado nocturno. | Postura de acecho y cola que acompaña la esquiva más inclinada. |
| Drakhen | Los Drakhen de Arakh trabajan el esmalte y observan el cielo. Sus casas discrepan sobre las leyendas de los dragones. | Pecho alto, brazos separados y giro de cola. |
| Durgan | En Durgal conviven talleres Durgan de bancos bajos y galerías altas para recibir a los vecinos de Tarn. | Guardia compacta y lanzamiento bajo. |
| Tharun | Los Tharun son mortales de gran estatura. La Carta de las Gradas reparte entre varias comunidades el mantenimiento de los puentes. | Brazos muy separados y retroceso amplio al caer. |
| Zareth | En Ssar-Keth hay barrios Zareth elevados sobre el delta. El nivel de los canales importa tanto como el de los diques. | Paso ondulante con contrapeso de la cola. |
| Grivak | Las cooperativas Grivak reclaman voz en los concejos. El derecho a guardar mercancía hizo historia en las Casas Menores. | Postura muy adelantada y quiebres laterales. |
| Vaelun | Hay Vaelun con y sin cornamenta. Sus comunidades atraviesan llanuras, bosques y ciudades. | Cuello erguido y esquiva ladeada. |
| Kireth | Cada Kireth decide por cuenta propia. En los concejos del delta se oyen opiniones distintas sobre cada canal. | Torso estable y recuperación contenida. |
| Elyndar | Los Elyndar se desplazan con sus propias raíces. En Lúvara colaboran en la recuperación de suelos. | Movimiento erguido, manos altas y reacción amplia al golpe. |

## Afinidades para decidir con el propietario

**Propuesta inactiva.** Las ventajas y costes se pueden consultar en Afinidades. Ninguno se guarda ni alimenta Balance, Loot o el combate. La propuesta humana representa entrenamiento adaptable, sin atribuir una facultad biológica universal. Se podría mantener al humano neutral como referencia. Conviene decidirlo antes de probar el balance.

Cada porcentaje es relativo al valor inicial. En un crítico con 50 % adicional, una mejora del 4 % daría 52 % adicional. El índice de esquiva tampoco equivale a probabilidad directa. Menor gasto y menor tiempo de recarga son favorables. El daño básico se propone sólo para el golpe generador y el de habilidad para acciones activas distintas del básico. Una acción no debería recibir ambos. El gasto al correr presupone una regla de gasto que deberá verificarse para cada clase.

| Linaje | Tres ventajas | Tres contrapartidas |
|---|---|---|
| Humanos | Recurso generado +5% · Curación de poción +5% · Tiempo de recarga -2% | Armadura -6% · Resistencia -6% · Daño crítico adicional -4% |
| Orvel | Armadura +6% · Vida máxima +3% · Daño básico +3% | Ataques por segundo -2% · Índice de esquiva -6% · Gasto al correr +5% |
| Lethari | Daño crítico adicional +4% · Índice de esquiva +6% · Tiempo de recarga -2% | Vida máxima -3% · Armadura -6% · Curación de poción -5% |
| Sairen | Resistencia +6% · Recurso generado +5% · Gasto al correr -5% | Armadura -6% · Daño básico -3% · Daño crítico adicional -4% |
| Khorai | Armadura +6% · Gasto al correr -5% · Coste de recurso -3% | Índice de esquiva -6% · Tiempo de recarga +2% · Curación de poción -5% |
| Avarim | Índice de esquiva +6% · Ataques por segundo +2% · Gasto al correr -5% | Vida máxima -3% · Armadura -6% · Daño básico -3% |
| Nethren | Vida máxima +3% · Resistencia +6% · Curación de poción +5% | Ataques por segundo -2% · Gasto al correr +5% · Coste de recurso +3% |
| Demares | Daño de habilidades +2% · Resistencia +6% · Coste de recurso -3% | Vida máxima -3% · Curación de poción -5% · Daño básico -3% |
| Gharok | Daño básico +3% · Vida máxima +3% · Daño crítico adicional +4% | Resistencia -6% · Coste de recurso +3% · Tiempo de recarga +2% |
| Mavari | Ataques por segundo +2% · Índice de esquiva +6% · Daño crítico adicional +4% | Armadura -6% · Resistencia -6% · Curación de poción -5% |
| Drakhen | Daño de habilidades +2% · Armadura +6% · Resistencia +6% | Coste de recurso +3% · Gasto al correr +5% · Ataques por segundo -2% |
| Durgan | Armadura +6% · Daño básico +3% · Curación de poción +5% | Índice de esquiva -6% · Gasto al correr +5% · Daño de habilidades -2% |
| Tharun | Vida máxima +3% · Daño básico +3% · Armadura +6% | Ataques por segundo -2% · Índice de esquiva -6% · Tiempo de recarga +2% |
| Zareth | Índice de esquiva +6% · Recurso generado +5% · Resistencia +6% | Vida máxima -3% · Curación de poción -5% · Daño crítico adicional -4% |
| Grivak | Tiempo de recarga -2% · Coste de recurso -3% · Ataques por segundo +2% | Vida máxima -3% · Daño básico -3% · Resistencia -6% |
| Vaelun | Gasto al correr -5% · Índice de esquiva +6% · Curación de poción +5% | Armadura -6% · Daño crítico adicional -4% · Daño de habilidades -2% |
| Kireth | Armadura +6% · Ataques por segundo +2% · Recurso generado +5% | Curación de poción -5% · Daño crítico adicional -4% · Gasto al correr +5% |
| Elyndar | Curación de poción +5% · Vida máxima +3% · Recurso generado +5% | Ataques por segundo -2% · Gasto al correr +5% · Daño básico -3% |

### Decisiones antes de activar los valores

- Comparar las 126 parejas con y sin afinidades, al principio, a mitad de campaña y a nivel máximo. Medir el tiempo de eliminación, daño recibido, segundos sin recurso y distancia recorrida entre dos grupos. Mantener iguales equipo, habilidades, acciones y semilla.
- Contrastar en particular la combinación de velocidad, esquiva y crítico de Mavari con las rotaciones de Asesino. Comparar a Gharok y Tharun con ataques básicos del Guerrero. Revisar el coste, la recarga y la velocidad de Grivak con habilidades de canalización. Una ventaja acumulativa puede resultar dominante aunque sus tres números sean pequeños.
- Evitar costes ficticios si una clase no consume un recurso o ya alcanzó un tope. Si una afinidad no tiene un atributo verificable, rediseñarla antes de habilitarla. Acordar la política para personajes antiguos antes de atribuirles bonificaciones humanas.
- Mantener fuera de la elección las tasas de XP, oro, botín, acceso a misiones y presupuesto del Atlas. No hay resultados de balance jugable en esta entrega.

[Integración, comprobaciones y pruebas pendientes](../contracts/ENCARGO-C-LINAJES-JUGABLES.md)

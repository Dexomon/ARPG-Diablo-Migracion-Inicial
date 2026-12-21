# Atlas de caminos vecinales de Edran

Pedido directo de Dexo sobre la cadena #543 → #544 → #545. Se conservan los cinco pueblos previos. Las veinte ampliaciones y sus personajes son propuestas locales de juego. La biblia mantiene su autoridad sobre regiones, ciudades, pueblos y sucesos.

## Cómo encontrarlos

Cada campo comunica con h, c y r. Desde c se llega a m. Buscá el cartel a la derecha de la piedra de tránsito y, si no hay piedra, a la derecha de la puerta por la que llegaste. Alejate del círculo de viaje y usá E junto al cartel una vez despejado el camino. E también permite hablar con los vecinos identificados. Usá H o la señal de salida para volver al mismo mapa.

### I · Lúvara

| Zona | Pueblo | Plaza | Referencias de la biblia |
|---|---|---|---|
| f0 · Sendero de las Raíces | Saucebruma | Plaza del Aljibe | AS-005, PAC-003, REG-006 |
| h0 · Aldea de los Sauces | Saucedal de Cal | Patio de la Molienda | AS-006, REG-006 |
| c0 · Catacumbas de la Hiedra | Umbría de Alderoc | Patio de las Esporas | AS-005, PAC-003, REG-006 |
| r0 · Pantano de los Faroles | Junco de Lúvara | Plaza de la Compuerta | AS-011, REG-006 |
| m0 · Cantera de Niebla | Corteza Hueca | Ronda de los Injertos | PAC-020, REG-006 |

### II · Neral

| Zona | Pueblo | Plaza | Referencias de la biblia |
|---|---|---|---|
| f1 · Mar de Cenizas | Calderroja | Lonja de los Hornos | REG-008, AS-008 |
| h1 · Caravasar de las Tres Lunas | Posta del Tercer Pozo | Corral de las Tinajas | REG-008, AS-016, PAC-004 |
| c1 · Cañón de los Ecos | Viento de Laja | Mirador del Correo | REG-008, PAC-015, AS-014 |
| r1 · Acueducto Sepultado | Acequia Alta | Patio de los Copistas | REG-008, AS-008, REG-012 |
| m1 · Galerías de Sal Roja | Sal de Cobre | Lonja del Vidrio | REG-008, AS-015, PAC-004 |

### III · Montes del Umbral

| Zona | Pueblo | Plaza | Referencias de la biblia |
|---|---|---|---|
| f2 · Paso de los Vientos | Nevaclara | Patio de las Agujas | REG-005, PAC-002 |
| h2 · Fortaleza del Viento Norte | Patio de Oltar | Balanza de la Linde | REG-005, AS-007, PAC-002 |
| c2 · Glaciar de los Susurros | Techos de Lana | Patio de las Calderas | REG-005, AS-020 |
| r2 · Viaducto de Escarcha | Paso del Doble Arco | Plaza de las Cargas | REG-005, AS-037, PAC-012 |
| m2 · Forja de la Montaña Hueca | Torno de Durgal | Reloj de las Galerías | REG-005, AS-036, AS-004, PAC-011 |

### IV · Frontera central

| Zona | Pueblo | Plaza | Referencias de la biblia |
|---|---|---|---|
| f3 · Distrito de las Cenizas | Broncealto | Foro del Meridiano | AS-001, PAC-009 |
| h3 · Mercado de las Máscaras | Patio de las Llaves | Mercado de las Casas Menores | PAC-019, AS-001 |
| c3 · Cisternas de los Exiliados | Bajo de las Barcas | Patio del Remo | AS-009, AS-010, PAC-001 |
| r3 · Archivo de los Sellos | Sello Partido | Archivo de la Intemperie | AS-001, PAC-009 |
| m3 · Fundición del Bastión | Tregua de Hierro | Patio del Yunque | PAC-011, AS-004 |

### V · Límite de la Hondura

| Zona | Pueblo | Plaza | Referencias de la biblia |
|---|---|---|---|
| f4 · Umbral de los Fragmentos | Veloquieto | Atrio de las Órbitas | DIM-001, PAC-008 |
| h4 · Santuario del Pacto Roto | Umbral de los Huéspedes | Patio de las Dos Lámparas | DIM-001, PAC-021, AS-030 |
| c4 · Laberinto de la Penumbra | Cámara de la Vigilia | Claustro del Sello | DIM-001, PAC-008 |
| r4 · Archipiélago de Obsidiana | Baliza de Obsidiana | Rada de los Ausentes | DIM-001, PAC-006, AS-031 |
| m4 · Venas del Vacío | Nudo de Escoria | Atrio del Contrapeso | DIM-001, PAC-008 |

## Continuidad

Los cinco actos técnicos del catálogo son lugares. Los seis capítulos de la premisa H siguen siendo una propuesta de secuencia narrativa. No se usa el índice del bioma como condición de misión. El marco de trabajo es el año 700. Los textos tempranos tratan sobre disputas previas, el transporte y los oficios. En la frontera y la Hondura aparecen auxilio, desplazados, sellos y cortes de rutas. Son escenas fijas y no se adaptan todavía a las elecciones del personaje.

La correspondencia geográfica sigue [el atlas, apartado 5](../../docs/world/03-atlas-mundial.md). Los identificadores AS y PAC señalan influencias de [comunidades](../../docs/world/03-pueblos-y-ciudades.md) y [pactos](../../docs/world/03-guerras-y-pactos.md). Por ejemplo, una posta de Neral recibe viajeros de Los Tres Pozos y una cuadrilla del Umbral conoce el puente Tharun. Las ciudades de origen conservan su ubicación. Se mantienen la [cronología](../../docs/world/02-cronologia.md), los límites del [retorno](../../docs/world/02-lengua-y-retorno.md) y los distintos intereses de [la Hondura](../../docs/world/05-amenazas-y-hondura.md). Los diálogos no conceden Veyr, misiones ni adelantos del desenlace.

## Evidencia y pendientes

- Desde godot-prototype, ejecutar `python3 -B tests/integration_qa_v2/encargo_villages.py`. El catálogo dio 25 planos, 25 hitos y 75 contactos con nombres y líneas distintos. La simulación de recorridos a 0,5 m con margen de 40 cm alcanzó 174 fachadas de viviendas, 25 de iglesias, los contactos y las salidas. También comprueba puntos de paso peatonal. Es un modelo de obstáculos estáticos, sin físicas ni oclusión de cámara.
- El diferencial acumulado desde 7a4168bd aplicó en una copia temporal de la distribución 2ea54619. En esa raíz, 33 de 33 scripts Python correctos con `for t in tests/integration_qa_v2/*.py; do python3 -B "$t" || exit 1; done`. El control de referencias a docs/world se ejecuta en la fuente, donde existe la biblia.
- Pendiente con A en Godot, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/encargo_villages.gd`. Después recorrer f → h, f → r y f → c → m en los cinco actos. Revisar llegada por diferentes puertas, prioridad del tránsito, bloqueo con enemigos, lectura a baja resolución, edificios y cámara. Verificar que H conserva vida, botín, enemigos y posición, y que no habilita viaje rápido desde las zonas secundarias.
- Las viviendas e iglesias son exteriores. El [primer lote de linajes civiles](ENCARGO-C-LINAJES.md) amplía los modelos y actualiza dos topónimos. Las facciones hostiles siguen pendientes.

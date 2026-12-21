extends RefCounted
## Local communities. AS and PAC identify influences, not new world destinations.
const PLACES := {
	"f0": {
		"name": "Saucebruma",
		"square": "Plaza del Aljibe",
		"colors": [ "526542", "b69468", "44684c", "d3ad58" ],
		"center": [ -2, 0 ],
		"church": [ -3, -13 ],
		"homes": [ [  -14,  -8 ], [  -15,  2 ], [  -11,  12 ], [  9,  -11 ], [  13,  -1 ], [  10,  10 ] ],
		"locals": [
			["Lina, aguadora", "El pozo canta cuando las raíces beben. Escuchalo al anochecer."],
			["Roel, cestero", "Marcaba con cintas el sendero del sauce. Esta mañana faltaban tres."],
			["Ema, sacristana", "Las campanas llaman a la plaza cuando alguien vuelve del bosque."]
		],
		"landmark": "well",
		"threads": [ "AS-005", "PAC-003", "REG-006" ],
		"memory": "Lúvara · Las dos marcas del brocal dan turno a leñadores y recolectores. Cada familia que corta deja una franja de sombra para las setas."
	},
	"h0": {
		"name": "Saucedal de Cal",
		"square": "Patio de la Molienda",
		"colors": [ "78864a", "caba91", "805330", "e9c262" ],
		"center": [ -3.0, -3.0 ],
		"church": [ 8, -1 ],
		"homes": [ [  5,  7 ], [  5,  -10 ], [  -3,  -14 ], [  -12,  -11 ], [  -15,  -2 ], [  -9,  6 ] ],
		"locals": [
			["Maela, molinera", "En cada saco coso una espiga. Ayer me devolvieron uno con dos."],
			["Berto, boyero", "Me pagan por rueda que llega entera. ¿Viste el barro de la cuesta?"],
			["Ona, granera", "En la iglesia guardamos grano para sembrar. La llave la tienen las tres familias."]
		],
		"landmark": "mill",
		"threads": [ "AS-006", "REG-006" ],
		"memory": "Lúvara · El sello del molino garantiza el peso de la harina hasta Senda de Cal. Las deudas del transporte se discuten en Velmara."
	},
	"c0": {
		"name": "Umbría de Alderoc",
		"square": "Patio de las Esporas",
		"colors": [ "364f40", "948169", "304950", "b8d987" ],
		"center": [ -1.5, -3.0 ],
		"church": [ -7, -16 ],
		"homes": [ [  7,  10 ], [  12,  -1 ], [  12,  -9 ], [  5,  -16 ], [  -14,  -9 ], [  -14,  -1 ], [  -9,  10 ] ],
		"locals": [
			["Yria, resinera", "La resina clara es para los sellos. La oscura tapa las goteras."],
			["Vico, vigía", "Los aprendices Lethari reconocen un hacha por el eco. A mí me faltan dos inviernos."],
			["Neli, mensajera", "Las pasarelas de Alderoc crujen distinto cuando hay alguien debajo."]
		],
		"landmark": "mushrooms",
		"threads": [ "AS-005", "PAC-003", "REG-006" ],
		"memory": "Lúvara · En esta escuela de escucha, las tablillas de la Carta de las Dos Ventanas marcan las horas en que se puede talar."
	},
	"r0": {
		"name": "Junco de Lúvara",
		"square": "Plaza de la Compuerta",
		"colors": [ "425e54", "a78f65", "375559", "8ecfc3" ],
		"center": [ 0.0, -3.0 ],
		"church": [ -15, 2 ],
		"homes": [ [  7,  6 ], [  15,  3 ], [  10,  -6 ], [  10,  -15 ], [  -1,  -14 ], [  -10,  -15 ], [  -10,  -7 ], [  -6,  6 ] ],
		"locals": [
			["Dalma, herbolaria", "Con dos dedos menos de agua podríamos recoger la segunda cosecha."],
			["Suil, redero", "Si ves una boya verde, dejala. Ahí salimos a respirar los que tendemos las redes."],
			["Ibon, guardadique", "Mi madre me dejó la palanca del dique y las quejas de todo el valle."]
		],
		"landmark": "sluice",
		"threads": [ "AS-011", "REG-006" ],
		"memory": "Lúvara · Una cuadrilla de Salvia de Sileva enseñó a medir el agua. El nivel que mueve el molino ahoga la raíz de las hierbas medicinales."
	},
	"m0": {
		"name": "Corteza Hueca",
		"square": "Ronda de los Injertos",
		"colors": [ "506046", "936845", "613b32", "c98c55" ],
		"center": [ 1.5, -3.0 ],
		"church": [ 2, -14 ],
		"homes": [ [  8,  8 ], [  16,  -1 ], [  12,  -13 ], [  -9,  -12 ], [  -13,  0 ], [  -5,  8 ] ],
		"locals": [
			["Aina, injertadora", "Apoyo mis raíces en la tierra. Si hay agua, siento el frescor antes de que broten las hojas."],
			["Nes, cantero", "Clavá el pico en la veta gris y hasta las hojas tiemblan."],
			["Milo, rastreador", "Los Vaelun pidieron que dejemos el paso del arroyo sin carros. Ya vuelven las crías."]
		],
		"landmark": "tree",
		"threads": [ "PAC-020", "REG-006" ],
		"memory": "Lúvara · Las Arboledas Compartidas conservan suelo vivo sobre las viejas galerías. La veta se trabaja desde el costado."
	},
	"f1": {
		"name": "Calderroja",
		"square": "Lonja de los Hornos",
		"colors": [ "604434", "ae6645", "583b34", "f78b37" ],
		"center": [ 3, -2 ],
		"church": [ 15, -7 ],
		"homes": [ [  -14,  -12 ], [  -5,  -13 ], [  5,  -14 ], [  -10,  -3 ], [  -10,  6 ], [  14,  4 ], [  11,  13 ] ],
		"locals": [
			["Dara, fundidora", "La fragua calienta la plaza entera. Acá nadie cena a solas."],
			["Nilo, carretero", "En la última caravana llegó un carro vacío con los ejes aún calientes."],
			["Bel, campanero", "El bronce de esta iglesia viene de herramientas que ya no tenían arreglo."]
		],
		"landmark": "kiln",
		"threads": [ "REG-008", "AS-008" ],
		"memory": "Neral · Los hornos de Calderroja cuecen tejas para las cisternas de Meral. Cada lote lleva la marca del barrio que entregó el agua."
	},
	"h1": {
		"name": "Posta del Tercer Pozo",
		"square": "Corral de las Tinajas",
		"colors": [ "b08752", "dcb17c", "854138", "54bca3" ],
		"center": [ 3.0, -3.0 ],
		"church": [ -8, -9 ],
		"homes": [ [  11,  7 ], [  15,  0 ], [  14,  -8 ], [  9,  -15 ], [  -2,  -16 ], [  -9,  -1 ], [  -5,  8 ] ],
		"locals": [
			["Rumi, aguatero", "La primera tinaja es para los que llegan a pie. La segunda, para los animales."],
			["Zeda, escriba", "Cada clan jura haber limpiado el pozo. Ninguno firma la tablilla."],
			["Hadra, caravanera", "Los Gharok de Ghar-Kalan traen forraje. A cambio les guardo sitio a la sombra."]
		],
		"landmark": "jars",
		"threads": [ "REG-008", "AS-016", "PAC-004" ],
		"memory": "Neral · Una caravana de Los Tres Pozos dejó aquí una copia del Contrato de las Cisternas. La posta ensaya su propio reparto."
	},
	"c1": {
		"name": "Viento de Laja",
		"square": "Mirador del Correo",
		"colors": [ "95704d", "c89969", "663739", "f6ce72" ],
		"center": [ -3.0, -1.5 ],
		"church": [ -16, 3 ],
		"homes": [ [  5,  9 ], [  9,  2 ], [  10,  -5 ], [  6,  -12 ], [  -2,  -15 ], [  -11,  -13 ], [  -15,  -5 ], [  -10,  8 ] ],
		"locals": [
			["Oria, señalera", "Si los paños giran en sentidos opuestos, esperá para bajar."],
			["Jano, esmaltador", "La escuela Drakhen de Arakh manda estas placas. El sol apenas les quita color."],
			["Arel, correo", "Aprendí el equilibrio con los Avarim. Todavía cruzo con cuerda."]
		],
		"landmark": "vanes",
		"threads": [ "REG-008", "PAC-015", "AS-014" ],
		"memory": "Neral · Correos de Rahl y artesanos de Arakh comparten las señales del cañón desde la tregua. Cada veleta lleva dos firmas."
	},
	"r1": {
		"name": "Acequia Alta",
		"square": "Patio de los Copistas",
		"colors": [ "a57547", "e6bc88", "964633", "4ab8b5" ],
		"center": [ -1.5, -1.5 ],
		"church": [ -14, -1 ],
		"homes": [ [  8,  12 ], [  12,  1 ], [  11,  -14 ], [  0,  -14 ], [  -15,  -11 ], [  -12,  12 ] ],
		"locals": [
			["Mara, copista", "Esta copia tiene una terraza más que el original. Contalas desde el arco."],
			["Calen, pocero", "Los de arriba se quedaron sin lluvia y los de abajo sin cubos."],
			["Del, encuadernador", "El cuero de la tapa aún tiene arena. Alguien leyó estos folios en pleno camino."]
		],
		"landmark": "aqueduct",
		"threads": [ "REG-008", "AS-008", "REG-012" ],
		"memory": "Neral · Los copistas de Meral separan los recibos de agua de los títulos de propiedad. Los dos archivos ocupan orillas distintas."
	},
	"m1": {
		"name": "Sal de Cobre",
		"square": "Lonja del Vidrio",
		"colors": [ "ad775c", "e3ac82", "833e4a", "e8a28c" ],
		"center": [ 0.0, -1.5 ],
		"church": [ -11, 1 ],
		"homes": [ [  5,  8 ], [  15,  3 ], [  10,  -7 ], [  7,  -16 ], [  -5,  -11 ], [  -15,  -8 ], [  -10,  11 ] ],
		"locals": [
			["Sima, salinera", "La sal roja raya el cristal. Nos pagan por llevar cada cosa en una alforja."],
			["Navir, soplador", "Tomo el turno de noche. A esta hora el vidrio rojo se distingue hasta en el fondo del horno."],
			["Vera, pesadora", "Los sellos de los dos barrios encajan como las mitades de una nuez."]
		],
		"landmark": "glass",
		"threads": [ "REG-008", "AS-015", "PAC-004" ],
		"memory": "Neral · Familias de Sarenq trajeron el oficio del vidrio. Los turnos de noche y de día reciben la misma medida de agua."
	},
	"f2": {
		"name": "Nevaclara",
		"square": "Patio de las Agujas",
		"colors": [ "a5b5be", "807575", "d8e7e7", "56b8cc" ],
		"center": [ 0, 2 ],
		"church": [ -13, -5 ],
		"homes": [ [  -14,  6 ], [  -11,  15 ], [  -3,  -12 ], [  6,  -10 ], [  14,  -4 ], [  15,  6 ], [  11,  14 ] ],
		"locals": [
			["Inés, vidriera", "Las agujas azules no se derriten. Nacen de nuevo después de cada tormenta."],
			["Udo, rastreador", "Ayer vi huellas sobre el lago. Llegaban al centro y ahí se terminaban."],
			["Sol, farolera", "Dejamos una lámpara junto a cada casa para guiar a los viajeros."]
		],
		"landmark": "ice",
		"threads": [ "REG-005", "PAC-002" ],
		"memory": "Montes del Umbral · En tiempos del armisticio se dejaban aquí agujas de cristal por los pasos abiertos. Una funda de lana señala el cierre de invierno."
	},
	"h2": {
		"name": "Patio de Oltar",
		"square": "Balanza de la Linde",
		"colors": [ "758490", "9c978e", "384753", "da9456" ],
		"center": [ 1.5, -1.5 ],
		"church": [ -12, 4 ],
		"homes": [ [  9,  9 ], [  16,  3 ], [  16,  -6 ], [  9,  -13 ], [  1,  -13 ], [  -6,  -13 ], [  -12,  -7 ], [  -6,  10 ] ],
		"locals": [
			["Tura, portera", "Los de Oltar aceptan el sello de Tarn si el cobre sigue frío."],
			["Meren, curtidor", "Las capas Nethren tienen dos forros. El de dentro se seca mientras usás el de fuera."],
			["Ivo, arriero", "Pesaron la nieve del carro como mercancía. Hoy traje una escoba."]
		],
		"landmark": "scales",
		"threads": [ "REG-005", "AS-007", "PAC-002" ],
		"memory": "Montes del Umbral · El patio exterior de la Linde admite huéspedes. Se pesa el cargamento delante de dos testigos antes de cobrar el paso."
	},
	"c2": {
		"name": "Techos de Lana",
		"square": "Patio de las Calderas",
		"colors": [ "a2aeb6", "b69472", "60516a", "e2b067" ],
		"center": [ 3.0, -1.5 ],
		"church": [ 11, 9 ],
		"homes": [ [  15,  1 ], [  13,  -10 ], [  4,  -16 ], [  -7,  -10 ], [  -9,  1 ], [  -5,  9 ] ],
		"locals": [
			["Bren, calderero", "Abrid la llave por turnos, que la última casa también tiene niños."],
			["Dina, pastora", "Cuando cambia el viento tapo las rendijas con lana sin hilar."],
			["Arlet, posadera", "Cada viajero deja un tronco. Si no trae ninguno, le alcanza con cortar dos."]
		],
		"landmark": "boiler",
		"threads": [ "REG-005", "AS-020" ],
		"memory": "Montes del Umbral · Viajeros de Halm de Nieve enseñaron a levantar graneros sobre el hielo y a calentar varias casas con una caldera."
	},
	"r2": {
		"name": "Paso del Doble Arco",
		"square": "Plaza de las Cargas",
		"colors": [ "879693", "b9aba1", "594139", "c78447" ],
		"center": [ -3.0, 0.0 ],
		"church": [ -10, 12 ],
		"homes": [ [  5,  12 ], [  10,  2 ], [  9,  -7 ], [  1,  -13 ], [  -7,  -13 ], [  -15,  -6 ], [  -17,  4 ] ],
		"locals": [
			["Garo, aparejador", "La marca de arriba es para nuestros carros. La de abajo, para las mulas de los valles."],
			["Fara, cordelera", "Cada baranda lleva dos cuerdas. Mi padre sabía trenzarlas sin mirar."],
			["Luan, veedor", "El puente lo pagamos entre todos. Ni una leva figura en la Carta de las Gradas."]
		],
		"landmark": "bridge",
		"threads": [ "REG-005", "AS-037", "PAC-012" ],
		"memory": "Montes del Umbral · Los constructores del Valle de las Siete Gradas dejaron un modelo del puente de doble paso para las cuadrillas locales."
	},
	"m2": {
		"name": "Torno de Durgal",
		"square": "Reloj de las Galerías",
		"colors": [ "677887", "998777", "395067", "e69f5d" ],
		"center": [ -1.5, 0.0 ],
		"church": [ -14, 5 ],
		"homes": [ [  7,  13 ], [  12,  4 ], [  12,  -4 ], [  9,  -13 ], [  -2,  -13 ], [  -12,  -13 ], [  -14,  -5 ], [  -9,  13 ] ],
		"locals": [
			["Pela, fundidora", "En Durgal fundía ruedas de reloj. Ahora hago moldes que ocupan toda la nave."],
			["Ruy, capataz", "La cuadrilla Orvel dejó tres lámparas encendidas. Aún queda gente abajo."],
			["Alia, aprendiz", "El reloj adelanta cuando abren la galería sur. Voy a revisar el eje."]
		],
		"landmark": "clock",
		"threads": [ "REG-005", "AS-036", "AS-004", "PAC-011" ],
		"memory": "Montes del Umbral · Durgal y Tarn marcan el relevo con el mismo reloj desde el Convenio de Canteras y Pasos."
	},
	"f3": {
		"name": "Broncealto",
		"square": "Foro del Meridiano",
		"colors": [ "666153", "b5a280", "396365", "d5a149" ],
		"center": [ -3, -3 ],
		"church": [ -12, -13 ],
		"homes": [ [  -16,  -2 ], [  -16,  7 ], [  -9,  13 ], [  0,  -15 ], [  10,  -15 ], [  10,  -6 ], [  11,  3 ], [  11,  12 ] ],
		"locals": [
			["Ciro, relojero", "Cuando la sombra toca la raya de cobre abren los puestos del mercado."],
			["Alba, escribana", "Alguien arrancó del registro los nombres de toda una calle."],
			["Teo, centinela", "Antes hacíamos la ronda por arriba. Hoy cuidamos las puertas a pie."]
		],
		"landmark": "meridian",
		"threads": [ "AS-001", "PAC-009" ],
		"memory": "Frontera central · Tras la caída de la fortaleza los escribanos de Velmara instalaron mesas al sol. Hasta las copias de emergencia llevan dos sellos."
	},
	"h3": {
		"name": "Patio de las Llaves",
		"square": "Mercado de las Casas Menores",
		"colors": [ "60544b", "a98a65", "553e56", "c588c0" ],
		"center": [ 0.0, 0.0 ],
		"church": [ 8, -8 ],
		"homes": [ [  6,  9 ], [  16,  3 ], [  0,  -16 ], [  -8,  -8 ], [  -16,  2 ], [  -7,  9 ] ],
		"locals": [
			["Eria, cerrajera", "Los dueños de las máscaras pagan por guardar el nombre en otra caja."],
			["Wen, estibador", "La Carta de las Casas Menores nos ganó una silla en el consejo. Ahora falta que nos oigan."],
			["Vila, pregonera", "Un vecino leyó en voz alta la lista de ausentes. Al final respondieron dos."]
		],
		"landmark": "keys",
		"threads": [ "PAC-019", "AS-001" ],
		"memory": "Frontera central · Las cooperativas Grivak guardan una llave de cada almacén reconstruido. La segunda queda en manos del barrio."
	},
	"c3": {
		"name": "Bajo de las Barcas",
		"square": "Patio del Remo",
		"colors": [ "435b5a", "8b826d", "32444b", "e3ba69" ],
		"center": [ 1.5, 0.0 ],
		"church": [ 8, 11 ],
		"homes": [ [  16,  4 ], [  14,  -8 ], [  6,  -12 ], [  -4,  -12 ], [  -12,  -6 ], [  -13,  4 ], [  -6,  11 ] ],
		"locals": [
			["Rena, barquera", "En mi barca se sientan mezclados. Al tocar tierra vuelven a discutir el peaje."],
			["Lucas, panadero", "La primera hornada viaja por agua al barrio de los derrumbes."],
			["Oriel, carpintero", "El puente sigue en disputa. Al menos pudimos reparar los remos."]
		],
		"landmark": "boat",
		"threads": [ "AS-009", "AS-010", "PAC-001" ],
		"memory": "Frontera central · Familias de Avral y Nivora usan los canales de la fortaleza para repartir cereal. La tregua todavía rige en el muelle."
	},
	"r3": {
		"name": "Sello Partido",
		"square": "Archivo de la Intemperie",
		"colors": [ "706058", "b69b79", "704436", "d5ae69" ],
		"center": [ 3.0, 0.0 ],
		"church": [ -9, 3 ],
		"homes": [ [  11,  11 ], [  14,  4 ], [  15,  -3 ], [  10,  -11 ], [  2,  -15 ], [  -4,  -11 ], [  -8,  -4 ], [  -5,  11 ] ],
		"locals": [
			["Bruna, archivera", "Dos testigos pueden rehacer un registro. A veces cuesta encontrarlos en la misma orilla."],
			["Lera, tintorera", "La tinta azul resiste el agua. El problema es el humo."],
			["Gal, testigo", "Me acuerdo de todas las caras de aquella fila, hasta del perro que esperaba afuera."]
		],
		"landmark": "archive",
		"threads": [ "AS-001", "PAC-009" ],
		"memory": "Frontera central · Cuando el techo del archivo cedió, la parroquia tendió las actas mojadas en cuerdas. Las familias buscan los nombres perdidos."
	},
	"m3": {
		"name": "Tregua de Hierro",
		"square": "Patio del Yunque",
		"colors": [ "534748", "95665a", "3f3a42", "f1884c" ],
		"center": [ -3.0, 1.5 ],
		"church": [ -13, -8 ],
		"homes": [ [  5,  13 ], [  13,  3 ], [  7,  -9 ], [  -3,  -14 ], [  -17,  5 ], [  -11,  14 ] ],
		"locals": [
			["Paz, remachadora", "En la primera viga escribimos el nombre del barrio que queda del otro lado."],
			["Biel, herrero", "El consejo pide clavos, la guardia pide escudos. Cada noche reparto el carbón."],
			["Nira, aguadora", "Ya no tiramos el agua de la forja. Los tintoreros vienen a buscarla."]
		],
		"landmark": "anvil",
		"threads": [ "PAC-011", "AS-004" ],
		"memory": "Frontera central · La fundición del bastión entrega hierro para los pasos de auxilio. Los delegados de Tarn cuentan las vigas antes del reparto."
	},
	"f4": {
		"name": "Veloquieto",
		"square": "Atrio de las Órbitas",
		"colors": [ "443950", "82748e", "363148", "85dcbb" ],
		"center": [ 1, -1 ],
		"church": [ 8, -14 ],
		"homes": [ [  -6,  -14 ], [  -15,  -5 ], [  -13,  5 ], [  -8,  14 ], [  15,  -5 ], [  13,  5 ], [  8,  14 ] ],
		"locals": [
			["Ada, astrónoma", "El aro de cobre sigue una estrella que ya no se ve desde aquí."],
			["Silo, lapidario", "Si oís tu nombre en el cristal, esperá a que lo repita otra voz."],
			["Nara, cantora", "La iglesia tiene dos coros. Uno canta y el otro escucha cómo responde el valle."]
		],
		"landmark": "rings",
		"threads": [ "DIM-001", "PAC-008" ],
		"memory": "Límite de la Hondura · Los custodios comparan las órbitas con las marcas de antes de la guerra. Si se apartan, avisan a las dos orillas."
	},
	"h4": {
		"name": "Umbral de los Huéspedes",
		"square": "Patio de las Dos Lámparas",
		"colors": [ "494059", "947b77", "3e3456", "65cfba" ],
		"center": [ -1.5, 1.5 ],
		"church": [ 12, 6 ],
		"homes": [ [  8,  14 ], [  12,  -5 ], [  3,  -12 ], [  -8,  -12 ], [  -14,  -6 ], [  -14,  4 ], [  -9,  14 ] ],
		"locals": [
			["Elia, intérprete", "Una familia de los Demares me recibió cuando se cerró el paso. Hoy me toca poner la mesa."],
			["Tilo, farolero", "Dos luces encendidas significan que hay sitio. Una sola pide mantas."],
			["Darael, piloto", "Vine desde Cairel siguiendo las señales de auxilio. Mi tripulación se quedó a ayudar."]
		],
		"landmark": "lamps",
		"threads": [ "DIM-001", "PAC-021", "AS-030" ],
		"memory": "Límite de la Hondura · Navegantes de Cairel trajeron el convenio de hospitalidad. Las cartas de tránsito se examinan de una en una."
	},
	"c4": {
		"name": "Cámara de la Vigilia",
		"square": "Claustro del Sello",
		"colors": [ "343048", "73617b", "2a2638", "b295ef" ],
		"center": [ 0.0, 1.5 ],
		"church": [ -15, 7 ],
		"homes": [ [  6,  11 ], [  15,  8 ], [  11,  -1 ], [  9,  -12 ], [  1,  -9 ], [  -10,  -11 ], [  -11,  -1 ], [  -7,  10 ] ],
		"locals": [
			["Gael, custodio", "Cuando asoma luz entre las losas, golpeo tres veces para avisar al otro puesto."],
			["Rima, tallista", "Las marcas antiguas se gastan primero por la izquierda. Sigo buscando la razón."],
			["Noé, celador", "Anoche nos llegó un aviso desde dentro. Pudimos sacar a toda la guardia."]
		],
		"landmark": "seal",
		"threads": [ "DIM-001", "PAC-008" ],
		"memory": "Límite de la Hondura · La guardia conserva en piedra cada fallo del cierre. Las primeras muescas son anteriores a la guerra."
	},
	"r4": {
		"name": "Baliza de Obsidiana",
		"square": "Rada de los Ausentes",
		"colors": [ "373747", "726579", "36354c", "6ebac7" ],
		"center": [ 1.5, 1.5 ],
		"church": [ -6, 12 ],
		"homes": [ [  10,  12 ], [  16,  2 ], [  13,  -7 ], [  2,  -10 ], [  -8,  -8 ], [  -13,  3 ] ],
		"locals": [
			["Lira, campanera", "La campana grave marca suelo firme. La aguda pide que esperes."],
			["Hugo, rescatista", "El viento cambia de golpe. Atá la cuerda a la cintura, nunca a la muñeca."],
			["Uma, cronista", "En la isla registrábamos barcos. Aquí anotamos quién cruzó y quién volvió."]
		],
		"landmark": "beacon",
		"threads": [ "DIM-001", "PAC-006", "AS-031" ],
		"memory": "Límite de la Hondura · Rescatistas de la Isla de las Campanas adaptaron su código de niebla a los pasos entre fragmentos."
	},
	"m4": {
		"name": "Nudo de Escoria",
		"square": "Atrio del Contrapeso",
		"colors": [ "493838", "886459", "33293a", "ec976d" ],
		"center": [ 3.0, 1.5 ],
		"church": [ 14, -4 ],
		"homes": [ [  11,  12 ], [  15,  5 ], [  9,  -11 ], [  -2,  -11 ], [  -8,  -4 ], [  -9,  4 ], [  -5,  12 ] ],
		"locals": [
			["Sera, poleísta", "Los de abajo tiran dos veces cuando quieren subir medicinas. Tres si hay heridos."],
			["Naim, cantero", "En la Hondura hay dominios que nos mandan piedra para reparar el cierre."],
			["Luz, contable", "En mis libros figuran por separado los que cruzan, los que comercian y los que vienen armados."]
		],
		"landmark": "winch",
		"threads": [ "DIM-001", "PAC-008" ],
		"memory": "Límite de la Hondura · Una cuadrilla mixta sostiene el paso de carga. Los contrapesos se bajan a mano si cede el anclaje."
	}
}

extends RefCounted
## Local proposals for the inhabited routes. Keep canonical settlement IDs separate.
const WORKS := {
	"f0":{"name":"Patio de las resinas","person":"Irien, selladora","key":"avarim","craft":"trees","angle":28,"line":"Una gota de resina en cada nudo. Si el agua sube, todavía podremos leer quién abrió la compuerta."},
	"h0":{"name":"Portal del molino","person":"Alda, pesadora","key":"human","craft":"stores","angle":16,"line":"Dejo una pesa en cada orilla. Así pueden reclamarme los dos molinos aunque se lleve el puente la crecida."},
	"c0":{"name":"Escuela del susurro","person":"Sael, afinador","key":"lethari","craft":"signals","angle":312,"line":"Los correos de Alderoc dan dos golpes en la tabla. Un tercero sería el eco de una pasarela rota."},
	"r0":{"name":"Muelle de las sondas","person":"Tessai, buza","key":"sairen","craft":"water","angle":154,"line":"Atá el cabo al poste bajo. Desde ahí siempre alcanzo la boya antes de tener que respirar."},
	"m0":{"name":"Bancales de rebrote","person":"Varel, injertador","key":"elyndar","craft":"trees","angle":66,"line":"Anoche sentí la piedra tibia bajo mis raíces. Moví el bancal de los brotes al costado de sombra."},
	"f1":{"name":"Hornos del agua","person":"Iskar, alfarera","key":"khorai","craft":"kiln","angle":326,"line":"Las tejas con dos incisiones van al canal de Meral. Si las mezclamos con las del horno, la sal abre una grieta."},
	"h1":{"name":"Patio de los odres","person":"Rogha, mediador","key":"gharok","craft":"water","angle":187,"line":"Mi caravana paga por animal. Los hortelanos quieren contar los odres. Por eso medimos juntos la cisterna al alba."},
	"c1":{"name":"Balcón de señales","person":"Arvek, esmaltador","key":"drakhen","craft":"signals","angle":126,"line":"El azul de Arakh aguanta la arena. El ángulo del espejo lo elige la mensajera de Rahl desde el risco de enfrente."},
	"r1":{"name":"Galería de las cuentas","person":"Neralis, archivera","key":"lethari","craft":"archive","angle":114,"line":"La sombra alcanza este peldaño a la hora del reparto. Aquí anoto los turnos y al otro lado se cobran las tasas."},
	"m1":{"name":"Patio del vidrio","person":"Tarek, soplador","key":"khorai","craft":"kiln","angle":167,"line":"Dejo un hilo de vidrio sobre la mesa. Los del turno de noche ven por su curva cuánto calor queda en la cuba."},
	"f2":{"name":"Posta del deshielo","person":"Vesna, guía","key":"nethren","craft":"signals","angle":271,"line":"Una aguja recta marca nieve firme. Si la ves inclinada hacia el valle, seguí el cordel hasta la posta."},
	"h2":{"name":"Patio de las balanzas","person":"Kelm, inspector","key":"orvel","craft":"stores","angle":90,"line":"Pesamos la carga al llegar y al partir. Así nadie cobra peaje por la nieve que se pegó a las ruedas."},
	"c2":{"name":"Desván de invierno","person":"Ulla, tejedora","key":"nethren","craft":"stores","angle":197,"line":"Cada techo lleva una franja distinta. En la ventisca se reconoce el granero por las tres vueltas de lana oscura."},
	"r2":{"name":"Banco del segundo arco","person":"Brin, maestra de juntas","key":"durgan","craft":"kiln","angle":135,"line":"Garo lee la vara desde la otra orilla. Yo reviso la junta baja. Si ambas medidas cambian, cerramos los dos pasos."},
	"m2":{"name":"Galería de los relevos","person":"Korda, relojera","key":"durgan","craft":"signals","angle":90,"line":"En Tarn oyen el golpe grave y aquí el agudo. Alineamos las ruedas antes de que el primer relevo entre al túnel."},
	"f3":{"name":"Pórtico de las huellas","person":"Leris, mensajera","key":"mavari","craft":"archive","angle":25,"line":"Traje las copias por los balcones. Las escaleras de la oficina todavía están bajo los escombros."},
	"h3":{"name":"Casa de las dos llaves","person":"Nek, depositario","key":"grivak","craft":"stores","angle":290,"line":"Esta caja sólo abre con la llave del depositante y la del concejo. Probá a girar la mía sola."},
	"c3":{"name":"Escala del canal","person":"Sethra, piloto","key":"zareth","craft":"water","angle":90,"line":"La marca verde te da paso hasta Nivora. Cuando el agua la tapa, las barcazas de Avral esperan aquí."},
	"r3":{"name":"Patio de los calcos","person":"Elen, restauradora","key":"human","craft":"archive","angle":18,"line":"Los sellos partidos dejan dos sombras. Las dibujo separadas antes de juntar los bordes en el libro."},
	"m3":{"name":"Fragua del relevo","person":"Daro, fundidor","key":"orvel","craft":"kiln","angle":66,"line":"Traje de Tarn una campana mellada. Así el martillo de la fragua vecina jamás se confunde con el fin del turno."},
	"f4":{"name":"Patio de la última luz","person":"Ruva, rastreadora","key":"vaelun","craft":"trees","angle":311,"line":"En la llanura seguía las lindes por el olor a hojas. Aquí planté dos hileras para encontrar la salida en la penumbra."},
	"h4":{"name":"Mesa de acogida","person":"Eshai, testigo","key":"demares","craft":"archive","angle":132,"line":"Firmé mi propio salvoconducto ante dos testigos. En Cairel enseñan a preguntar el nombre antes de juzgar al viajero."},
	"c4":{"name":"Sala de las fisuras","person":"Ziri, auscultadora","key":"kireth","craft":"signals","angle":132,"line":"Apoyo las antenas en la tabla. Si el sonido se divide, llamo a Rima para que marque la grieta en la piedra."},
	"r4":{"name":"Patio de los cabos","person":"Maira, balicera","key":"sairen","craft":"water","angle":69,"line":"En la Isla de las Campanas usábamos tres nudos para señalar un cabo de rescate. Hasta en la oscuridad se reconocen."},
	"m4":{"name":"Andén de la escoria","person":"Ivarn, apuntalador","key":"demares","craft":"kiln","angle":6,"line":"Mi cuadrilla golpea el puntal por este lado. Si contestan desde el otro, sabemos que aún queda paso."}
}

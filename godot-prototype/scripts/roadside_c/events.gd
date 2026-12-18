extends RefCounted
## Title, role, action, request, target, outcome. Local encounters only.
const STORIES := {
	"f0":[
		["Las botas sin dueño", "Rastreadora", "indicio", "Vi pisadas pequeñas entre dos pares de botas vacías. ¿Podés leer el barro?", "Huellas junto al roble", "Son huellas de zorro. Me quedo más tranquila."],
		["Caldo para el relevo", "Cocinero de posta", "encender", "El relevo llega al anochecer. Ayudame a prender la cocina del camino.", "Fogón de hierro", "El caldo ya humea. Van a olerlo desde la curva."],
		["El paso del carbonero", "Carbonero", "guardia", "Una cuadrilla tomó el claro donde secaba mi leña. Despejá su campamento.", "Claro del carbón", "Todavía quedan troncos secos. Mañana vuelvo con la carreta."]
	],
	"c0":[
		["El nombre bajo el musgo", "Copista", "indicio", "Alguien raspó el nombre de una losa. Buscá las letras bajo la hiedra.", "Losa cubierta", "Era una firma de cantero. La guardaré junto al dibujo."],
		["La lámpara de turno", "Sepulturera", "encender", "Mis compañeros siguen la luz del nicho. Dejá encendida la lámpara.", "Nicho de guardia", "Ahora encontrarán la salida aunque se apague mi candil."],
		["Siete cuentas verdes", "Peregrino", "recoger", "Se cortó el cordón de mi rosario. Guardé las cuentas en una cajita y la olvidé.", "Caja de cuentas", "Están las siete. Esta vez voy a usar hilo encerado."]
	],
	"h0":[
		["El corral abierto", "Pastora", "reparar", "Si no ajustamos el pestillo, las cabras van a dormir en el huerto.", "Portillo del corral", "Escuché el cierre desde acá. Mi huerto te lo agradece."],
		["Bandera de harina", "Molinero", "señal", "Cuando vea el paño blanco, mi hermana traerá el grano. Izalo por mí.", "Poste del molino", "Ahí viene su carro. El horno no tendrá que esperar."],
		["Un ladrido en el patio", "Aldeana", "rescate", "Oigo arañazos dentro de una jaula abandonada. Abrila con cuidado.", "Jaula del patio", "¡Es mi perro! Ya me parecía reconocer ese ladrido."]
	],
	"l0":[
		["Un trono de prestado", "Custodio", "guardia", "Los intrusos levantaron tiendas sobre la explanada de las ofrendas. Expulsalos.", "Explanada ocupada", "El santuario vuelve a estar en silencio."],
		["La cera negra", "Cerera", "recoger", "Necesito la muestra que dejé enfriando en un cofre junto a los cirios.", "Cofre de cera", "Con esta mezcla los cirios durarán toda la vigilia."],
		["El peso de la corona", "Tallista", "indicio", "Quiero saber qué sostenía la estatua. Buscá marcas en su pedestal.", "Pedestal hundido", "Dos apoyos. Llevaba una balanza, después de todo."]
	],
	"r0":[
		["Tres luces en la bruma", "Barquera", "encender", "Falta una luz para marcar el canal profundo. Prendé la de la orilla.", "Boya de aceite", "Veo las tres en línea. Ya puedo volver al embarcadero."],
		["El cebo equivocado", "Pescador", "rescate", "Una garza quedó en la trampa de anguilas. Soltala antes de que suba el agua.", "Nasa torcida", "Le vi abrir las alas. Voy a cambiar el tamaño de la malla."],
		["La sirga suelta", "Remera", "reparar", "El tirón de la corriente arrancó la abrazadera de amarre. Sujetala.", "Amarre del canal", "La cuerda está tensa otra vez. Subí la carga a tierra firme."]
	],
	"m0":[
		["Un golpe de más", "Capataz", "señal", "El turno de arriba espera la señal para detener el torno. Levantá el banderín.", "Torno del tajo", "El cable dejó de vibrar. Ahora se puede cruzar."],
		["Herramientas prestadas", "Aprendiz de cantera", "recoger", "El maestro vuelve en una hora. ¿Me traés su estuche de cinceles?", "Estuche de cuero", "Conozco cada muesca de esos mangos. Son los suyos."],
		["Una veta disputada", "Picapedrera", "guardia", "Se atrincheraron donde cargamos los bloques. Necesito recuperar el tajo.", "Tajo cercado", "La cantera queda libre. Voy a avisar a los demás."]
	],
	"s0":[
		["La última promesa", "Escribana", "indicio", "La última línea del juramento se perdió en mi copia. Revisá el original.", "Tabla de juramentos", "«Y volver por los rezagados». Eso faltaba."],
		["Brasas para el duelo", "Deudo", "encender", "No quiero dejar esta cripta a oscuras. Encendé el brasero de despedida.", "Brasero de cobre", "Gracias. Desde acá parece que hubiera amanecido."],
		["La urna inclinada", "Albañil", "reparar", "La base de la urna cedió con la humedad. Asegurá el puntal.", "Puntal de la cripta", "Ya no se inclina. Tendré tiempo de mezclar la argamasa."]
	],
	"f1":[
		["La caravana del este", "Guía de dunas", "señal", "El viento borró el camino de las mulas. Marcá la salida con el paño rojo.", "Jalón del este", "Ya veo al primer arriero siguiendo el paño."],
		["El odre de reserva", "Aguadora", "recoger", "Enterré un odre a la sombra de un arcón. Me hace falta para el regreso.", "Reserva de agua", "El cuero está fresco. Alcanzará hasta el próximo pozo."],
		["Turno de saqueo", "Escolta", "guardia", "El camino de las caravanas quedó en manos de una banda. Despejá las tiendas.", "Vivac de ceniza", "Voy a traer los carros antes de que vuelva el viento."]
	],
	"c1":[
		["Dos ecos y un silencio", "Explorador", "indicio", "Hay una grieta que devuelve dos ecos. Averiguá qué tiene detrás.", "Grieta resonante", "Una cavidad seca. Podría servirnos de refugio."],
		["El halcón del desfiladero", "Cetrera", "rescate", "El viento hizo caer la jaula de mi halcón. Abrila si la encontrás.", "Jaula entre rocas", "Ahí viene, directo al guante. No perdió una pluma."],
		["Una cuerda por el barranco", "Cordelero", "reparar", "La pasarela perdió el último nudo. Sujetá el cabo al poste.", "Cabo del desfiladero", "Ese nudo va a aguantar incluso a las bestias de carga."]
	],
	"h1":[
		["Té de las tres lunas", "Posadera", "encender", "El patio se llenó de huéspedes y el hornillo sigue frío. ¿Me ayudás?", "Hornillo de latón", "El agua empieza a cantar. Ya puedo servir las tazas."],
		["La deuda del escribiente", "Contable", "recoger", "El libro de huéspedes quedó en el arca del patio. Lo necesito para cerrar cuentas.", "Arca de registros", "El tercer cuarto ya estaba pago. Por poco cobro dos veces."],
		["El patio tomado", "Encargado de cuadras", "guardia", "Un grupo armado se instaló en la parada de los animales. Sacalos de allí.", "Patio de carga", "Las bestias pueden descansar sin llevar las riendas puestas."]
	],
	"l1":[
		["La sombra partida", "Astrónoma", "indicio", "Una mitad del reloj solar da una hora imposible. Revisá sus marcas.", "Cuadrante partido", "Montaron la mitad oeste al revés. Lo anotaré."],
		["Luto de arena", "Peregrina del sol", "señal", "La procesión se dispersó con la tormenta. Izá el emblema del cortejo.", "Asta funeraria", "Distingo sus siluetas. El cortejo vuelve a reunirse."],
		["La tumba del cuidador", "Vigilante", "guardia", "Han clavado estacas junto a la tumba de mi maestro. Liberá el lugar.", "Tumba cercada", "Voy a retirar las estacas y alisar la arena."]
	],
	"r1":[
		["El sello del depósito", "Fontanero", "reparar", "La compuerta pierde agua por el eje. Ajustá el pasador.", "Válvula de piedra", "El hilo de agua se detuvo. La reserva aguantará la noche."],
		["Una sombra en la rejilla", "Recolectora", "rescate", "Un pequeño lagarto quedó bajo la rejilla de arena. Abrí la trampilla.", "Rejilla del canal", "Salió disparado hacia las piedras. Qué rápido se mueve."],
		["Agua de otro tiempo", "Agrimensor", "indicio", "Necesito la altura de la antigua crecida. Buscá la raya blanca en el muro.", "Marca de cal", "La crecida llegaba hasta mi hombro. Cuánta agua pasaba por aquí."]
	],
	"m1":[
		["Las sales del boticario", "Boticaria", "recoger", "Mi ayudante dejó tres frascos junto al salero. Traeme el estuche.", "Muestras de sal roja", "La sal más oscura servirá para conservar mis hierbas."],
		["Carbón mojado", "Fundidor", "encender", "La sal apagó el horno pequeño. Probá con la yesca del cajón.", "Horno de pruebas", "Ya toma temperatura. No tendré que desechar la mezcla."],
		["Un peaje de sal", "Transportista", "guardia", "Nos exigen un saco por cada carro. Terminá con el puesto que bloquea la carga.", "Peaje clandestino", "El siguiente carro pasará entero."]
	],
	"s1":[
		["El índice quebrado", "Bibliotecario", "reparar", "La bisagra del índice de vidrio no cierra. Recolocá su perno.", "Atril de vidrio", "Las láminas ya giran sin rozarse."],
		["Alfabeto de polvo", "Traductora", "indicio", "Las letras aparecen al mirar de costado. Revisá la placa esmerilada.", "Placa translúcida", "Era un orden de lectura. Empezaremos por la derecha."],
		["El mensajero alado", "Archivera", "rescate", "Olvidaron liberar la paloma de los pedidos. Abrí la portezuela.", "Palomar de la biblioteca", "Ya salió con la lista. Espero que todavía tengan tinta."]
	],
	"f2":[
		["Puesto de ventisca", "Montañesa", "encender", "El frío nos sigue de cerca. Encendé el fuego del puesto de descanso.", "Refugio de brasas", "Ya se secan los guantes. Qué alivio."],
		["Campanas entre la nieve", "Pastor de altura", "señal", "El rebaño reconoce las cintas azules. Desplegá la señal del collado.", "Mástil del collado", "Se oyen los cencerros. Tomaron la subida correcta."],
		["Los dueños del paso", "Porteadora", "guardia", "Una avanzada ocupa la única explanada apta para descargar. Necesito que la despejes.", "Avanzada nevada", "Voy a soltar los fardos antes de que se me hielen las manos."]
	],
	"c2":[
		["Una voz bajo el hielo", "Geóloga", "indicio", "Ese crujido se repite cada pocos minutos. Buscá el origen en la grieta.", "Hendidura azul", "Es agua corriendo bajo nosotros. Mejor pisar con cuidado."],
		["El zorro blanco", "Peletero retirado", "rescate", "Una de mis viejas trampas sigue funcionando. Liberá al zorro y cerrá el hierro.", "Cepo olvidado", "Se confundió con la nieve en dos saltos. No pienso volver a poner trampas."],
		["Un mapa congelado", "Cartógrafa", "recoger", "Dejé mis calcos en un tubo al abrigo del hielo. Traelos antes del deshielo.", "Tubo de mapas", "Las líneas quedaron intactas. Podré dibujar el glaciar completo."]
	],
	"h2":[
		["La guardia del norte", "Centinela", "guardia", "Se adueñaron del patio al cambiar la guardia. Recuperá el puesto.", "Patio del norte", "Por fin podemos volver a encender las lámparas de guardia."],
		["Dientes de hierro", "Cerrajero", "reparar", "El rastrillo se traba con el hielo. Asegurá la cadena al contrapeso.", "Seguro del rastrillo", "La cadena vuelve a correr sin tirones."],
		["El estandarte descolorido", "Abanderada", "señal", "Con esta neblina el relevo pierde la torre. Izá el banderín de franjas.", "Poste de vigía", "Ya respondieron desde el otro lado del valle."]
	],
	"l2":[
		["La corona suena hueca", "Lapidario", "indicio", "Quiero saber por qué zumba el cristal central. Revisá la base.", "Cristal hueco", "El aire entra por abajo. Eso explica el canto."],
		["Luz contra el hielo", "Talladora", "encender", "La escarcha borró mi dibujo. Prendé una luz baja junto al cristal.", "Lámpara de talla", "Con esa luz vuelvo a distinguir todos los cortes."],
		["Un brillo robado", "Guardiana de sala", "guardia", "Un grupo está arrancando cristales para fortificar su campamento. Detenelo.", "Bastión de esquirlas", "Al menos la corona sigue en pie. Recogeré los fragmentos."]
	],
	"r2":[
		["Los clavos del puente", "Remachador", "recoger", "La última caja de clavos está en el puesto de obra. ¿Me la alcanzás?", "Caja de remaches", "Son los de cabeza ancha. Justo los que faltaban."],
		["Bajo la baranda", "Carpintera", "reparar", "Las tablas se separaron con la helada. Apretá la abrazadera del borde.", "Abrazadera del viaducto", "Ya no se mueve ni con el viento de frente."],
		["El cuervo correo", "Postillón", "rescate", "La cesta del cuervo quedó atascada. Soltá el gancho para que salga.", "Cesta de mensajes", "Lleva el aviso de hielo a la otra orilla."]
	],
	"m2":[
		["El último fuelle", "Forjadora", "reparar", "Una costura del fuelle perdió los broches. Ajustalos mientras sostengo el tubo.", "Fuelle de la fragua", "Volvió el aire. Mirá cómo se avivan las brasas."],
		["Hierro al rojo", "Templador", "encender", "La pieza se va a enfriar. Prendé el hogar de recalentado.", "Hogar de temple", "Todavía podemos darle forma sin quebrarla."],
		["El turno de los usurpadores", "Minero de guardia", "guardia", "Una partida armada tomó el almacén de la fragua. Despejá su campamento.", "Almacén de lingotes", "Conté los lingotes. Ni uno menos."]
	],
	"s2":[
		["El cielo invertido", "Estudiante de astronomía", "indicio", "La estrella más alta aparece abajo en mi carta. Revisá el espejo.", "Espejo del observatorio", "El reflejo estaba invertido. Voy a corregir la carta."],
		["Una lente sin huellas", "Pulidora", "recoger", "Necesito la lente que guardé con paños de lana. Traeme el estuche cerrado.", "Estuche acolchado", "No tiene ni una raya. Esta noche veremos muy lejos."],
		["Aviso de aurora", "Vigía del cielo", "señal", "El cielo se está tiñendo de verde. Levantá la bandera para avisar a los aprendices.", "Asta de observación", "Suben corriendo con los cuadernos abiertos."]
	],
	"f3":[
		["La ronda del distrito", "Sereno", "guardia", "La ronda no pasa desde que fortificaron la avenida. Despejá la empalizada.", "Avanzada de la avenida", "Esta noche volveré a dar las horas."],
		["El mensaje de la chimenea", "Deshollinadora", "indicio", "En el hollín quedaron unas iniciales. ¿Podés leerlas antes de que llueva?", "Piedra ennegrecida", "Es la marca de mi antiguo gremio. Queda otro taller en pie."],
		["Restos de la panadería", "Panadera", "encender", "Conservé masa para una hornada. Encendé el horno del puesto.", "Horno de ladrillo", "Hacía mucho que esta calle no olía a pan."]
	],
	"c3":[
		["La llave de desagüe", "Operario de cisterna", "reparar", "La rueda gira en falso y el agua sube. Encajá otra vez el eje.", "Rueda de desagüe", "El agua bajó dos dedos mientras volvías."],
		["Una rata con collar", "Cuidadora", "rescate", "Mi rata de compañía quedó en una ratonera del depósito. Abrila despacio.", "Trampa del depósito", "Reconoció mi silbido. No volveré a perderla de vista."],
		["La ruta del agua", "Dibujante", "señal", "Los de abajo necesitan saber qué canal está limpio. Alzá la tela verde.", "Señal de cisterna", "Cerraron los canales sucios. Ahora podrán llenar los baldes."]
	],
	"h3":[
		["El rostro de madera", "Mascarero", "recoger", "Una máscara sin pintar quedó en el baúl de las telas. Traela por las cintas.", "Baúl de disfraces", "El cedro aún huele a bosque. Será una máscara magnífica."],
		["Un precio demasiado alto", "Vendedora ambulante", "guardia", "Tomaron los puestos vacíos y cerraron el mercado. Hacé retroceder a los ocupantes.", "Puestos ocupados", "Los vecinos ya están desplegando los toldos."],
		["La máscara sin ojos", "Investigadora", "indicio", "Hay una máscara sin aberturas. Buscá la inscripción del reverso.", "Máscara sellada", "Era un molde de aprendiz. El misterio tenía una explicación sencilla."]
	],
	"l3":[
		["Audiencia a oscuras", "Ujier", "encender", "Falta luz para leer las peticiones. Prendé el candelero del salón.", "Candelero ceremonial", "Las letras vuelven a distinguirse. Gracias por tu pulso."],
		["Una silla vacía", "Cronista", "indicio", "Alguien retiró la silla del consejero. Revisá las marcas del suelo.", "Marcas de arrastre", "La arrastraron hasta un lateral para reparar la tarima."],
		["El cerco del salón", "Alabardera", "guardia", "Levantaron un campamento delante del estrado. Recuperá el acceso.", "Cerco del estrado", "Las puertas del salón pueden volver a abrirse."]
	],
	"r3":[
		["El sello extraviado", "Notaria", "recoger", "Guardé el sello de bronce bajo llave y perdí el cofre de vista. ¿Podés traerlo?", "Cofre notarial", "Todavía encaja en la marca del último pliego."],
		["Un aviso para los copistas", "Celador de archivo", "señal", "El depósito está listo para recibir documentos. Desplegá el paño de entrada.", "Atril de avisos", "La primera fila de copistas ya cruza el patio."],
		["El estante vencido", "Encuadernadora", "reparar", "Los tomos de registro pesan demasiado. Enderezá la cuña del estante.", "Soporte de registros", "Podemos ordenar los libros por año otra vez."]
	],
	"m3":[
		["El carbón del bastión", "Fogonera", "encender", "Las brasas se consumieron durante la marcha. Volvé a prender el horno auxiliar.", "Horno del bastión", "Ya escucho el soplido de la llama en el conducto."],
		["La jaula del canario", "Prospector", "rescate", "El canario está inquieto y se trabó su jaula. Dejalo salir a tomar aire.", "Jaula de latón", "Ya lo oigo cantar desde la galería alta."],
		["Reserva de cobre", "Maestra de moldes", "guardia", "Los invasores instalaron sus tiendas encima del cobre. Despejá el depósito.", "Montón de cobre", "Queda metal para todos los moldes."]
	],
	"s3":[
		["El vitral oscuro", "Vidriera", "indicio", "El dibujo no coincide con la ventana. Examiná el marco de la cripta.", "Marco de plomo", "Falta un panel entero. Ahora sé qué pieza buscar."],
		["Cuerda del campanario", "Campanero", "reparar", "El extremo de la cuerda se soltó del yugo. Sujetalo al pasador.", "Yugo de campana", "Una sola campanada bastará para llamar al relevo."],
		["Los cirios del coro", "Sacristana", "recoger", "Los nuevos cirios esperan en un arca junto al coro. Traelos antes del oficio.", "Arca de los cirios", "Hay uno para cada cantor. Nadie tendrá que compartir."]
	],
	"f4":[
		["El faro de fragmentos", "Farera", "encender", "Los reflejos del suelo confunden a los viajeros. Encendé una luz fija.", "Faro del umbral", "Esa llama se distingue hasta con los ojos entrecerrados."],
		["Los carros detenidos", "Arriero", "guardia", "Una patrulla acampó donde damos vuelta los carros. Liberá el paso.", "Cerco de los carros", "Los ejes ya pueden girar sin rozar las estacas."],
		["La piedra que flota", "Naturalista", "indicio", "Vi una piedra suspendida sobre la grieta. Buscá qué la sostiene.", "Piedra suspendida", "Un filamento de vidrio. A simple vista era invisible."]
	],
	"c4":[
		["Salida de emergencia", "Guía del laberinto", "señal", "Dejé una pista para quienes vienen detrás. Levantá el indicador en la bifurcación.", "Poste de las dos sendas", "Veo la señal entre los recodos. Ya pueden orientarse."],
		["El grillo de la suerte", "Músico viajero", "rescate", "Mi grillo dejó de cantar dentro de la caja. Abrila para que vuelva al aire libre.", "Caja de resonancia", "Ahora canta desde las piedras. Tiene mejor acústica."],
		["La pared que respira", "Maestra de cantera", "indicio", "Siento una corriente detrás del muro. Revisá la junta abierta.", "Junta del laberinto", "El aire viene de una galería superior. Es buen sitio para descansar."]
	],
	"h4":[
		["Las dos mitades", "Mediadora", "recoger", "Guardé los trozos de la tablilla en el arcón del santuario. Los necesito juntos.", "Arcón del pacto", "Encajan a la perfección. Se puede leer la fecha."],
		["La mesa de acuerdos", "Ebanista", "reparar", "La mesa se inclina hacia un lado. Ajustá la pata corta con la cuña.", "Mesa del santuario", "Los tinteros por fin se quedan quietos."],
		["Fin de la tregua", "Vigía del pacto", "guardia", "Un destacamento se instaló sobre el lugar de reunión. Retirá la amenaza.", "Campamento del pacto", "La gente puede volver a reunirse sin escolta."]
	],
	"l4":[
		["La grieta del trono", "Escultora", "indicio", "La fractura cruza la inscripción. Fijate si alcanza el respaldo.", "Escalón quebrado", "Solo cedió el peldaño. Bastará una grapa de bronce."],
		["Una orden pendiente", "Heraldo", "señal", "Los mensajeros esperan el signo de retirada. Levantá la cinta negra.", "Insignia del heraldo", "Todos recibieron la orden. Ahora me toca partir."],
		["Estandartes en las gradas", "Guardia del estrado", "guardia", "Ocuparon las gradas y clavaron sus emblemas. Despejá el campamento.", "Puestos de las gradas", "Se acabó la guardia forzada. Voy a recoger nuestras enseñas."]
	],
	"r4":[
		["Cabo de obsidiana", "Marinera", "reparar", "La roca cortó la amarra de la balsa. Pasá el cabo por el aro de hierro.", "Aro de la balsa", "La balsa se mantiene junto al muelle."],
		["Un destello en la isla", "Buscador de vidrio", "recoger", "Dejé mis pequeñas muestras a salvo en una caja. ¿Podés recuperarla?", "Caja de obsidiana", "Cada fragmento refleja un color distinto."],
		["El ave de la marea", "Observadora de aves", "rescate", "Una gaviota quedó enredada en una cesta de pesca. Abrile la tapa.", "Cesta del islote", "Se fue hacia la isla pequeña. Ahí debe de tener el nido."]
	],
	"m4":[
		["La última carga", "Jefa de extracción", "guardia", "Los asaltantes cercaron el carro de herramientas. Expulsalos antes del cambio de turno.", "Vagoneta cercada", "Recuperamos hasta la última pala."],
		["Un pulso en la veta", "Ensayador", "indicio", "La piedra emite un brillo regular. Mirá qué cambia entre dos pulsos.", "Veta palpitante", "La luz sigue la vibración del torno. Detendré la rueda para comprobarlo."],
		["La mecha violeta", "Lamparera", "encender", "Las lámparas comunes duran poco aquí. Probá la nueva mecha del puesto.", "Lámpara violeta", "La llama sigue pareja. Voy a preparar otra docena."]
	],
	"s4":[
		["El reloj de los gigantes", "Relojero", "reparar", "El mecanismo antiguo perdió un pasador. Fijá la rueda más pequeña.", "Rueda de bronce", "La aguja avanza otra vez. Tiene un ritmo extrañamente lento."],
		["Un saludo desde lejos", "Mensajera", "señal", "La retaguardia espera noticias de nuestra llegada. Mostrales el paño dorado.", "Mástil de los titanes", "Me devolvieron la señal. Saben que llegamos."],
		["El recuerdo más pequeño", "Conservador", "recoger", "Encontré una figura diminuta junto a las estatuas. Traeme el estuche donde la guardé.", "Estuche de la miniatura", "Tiene las mismas proporciones que el coloso. Era el modelo del escultor."]
	]
}

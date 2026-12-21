# WORLD-008 — Continuidad Godot y universo de Edran (v0.9)

Fecha editorial: 21/12/2026. Fuentes fijas: [141A.2 publicada](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/tree/1a9509caf33273dd8f07ee4ea0f194005a480413), [C #549](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/549), [C #550](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/550), [C #552](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/552) (snapshot 379d3db6139d72e104802a06012f4b8860b06ce1). Este registro es editorial: **observado** en código no significa publicado o jugable; **aceptado por Dexo** es una decisión; **propuesta A/C** requiere revisión y no cambia runtime.

## Anclajes y reconciliaciones

- Se conserva la verdad del pacto: libro indestructible, hallazgo en año 0, 700 años, cinco grandes dioses, cuatro sacrificios, la prisión titánica de Sárevan y cuatro restituciones cuyo resultado permanece en letargo. El jugador no es elegido por origen; Sárevan lo identifica después de Ithrel.
- Aceptado: 18 linajes × 7 clases, incluido Tharun (revoca v0.7). La representación humanoide preserva clases y equipo. Tharun a 1,38 como avatar, 3 como Garo, no es una explicación física ni una transformación canonizada. Humanos sin pros/contras; restantes afinidades propuestas e inactivas. Sin restricción de servicios por origen.
- Existen 38 AS de escala mundial. Los 25 pueblos anexos son instancias locales, no nuevas identidades AS. Junco de Lúvara y Paso del Doble Arco evitan confundir lugares distantes. Paso del Doble Arco está cerca de Umbral, no en AS-037. Las alusiones al comercio y pactos son influencia, no equivalencia geográfica.
- Los templos de las plazas/iglesias pueden ser lugares de reunión, almacén, archivo y culto local. Propuesta: su culto no se decide por un modelo de fachada; no crear un dios mayor adicional, ni nombrar una religión universal sin autorización.
- Se conserva la ordenanza de Irkal como conflicto histórico discutible, y los recintos restrictivos de Dhor-Vann, Orveth y Arakh. #552 no construye esos interiores; no aplicar sus restricciones al Refugio ni a interlocutores locales. El protagonista debe tener ruta legal equivalente para los objetivos esenciales.

## Campaña y orden de revelaciones

La biblia propone seis capítulos; Godot tiene cinco bandas de acto, 35 regiones, un núcleo de Refugio y cuatro interiores técnicos en V1. No es una correspondencia 1:1. Propuesta A: I–III del relato serán la preparación, archivo y segunda expedición a la torre, mediante escenas/encargos de una campaña real todavía por conectar; el regreso, guerra y búsqueda de vestigios reutilizan los cinco conjuntos regionales. Corresponder cada banda a un lugar, no a una fecha. El capítulo VI será resolución aún abierta, no un sexto acto técnico publicado.

| Banda Godot | Función narrativa propuesta | Jefe existente y vestigio |
|---|---|---|
| I Bosque Maldito | Lúvara: pactos de bosque, auxilio y custodia de sepulturas | BO-001 Rey Esqueleto: sujeto/destinatario LNG-002 |
| II Desierto de Ceniza | Neral: mantenimiento de cisternas, archivos y galerías | BO-002 Matriarca Araña: procedencia LNG-004 (Mairen) |
| III Cumbres Heladas | Montes del Umbral: pasos, trabajo mineral, anclaje | BO-003 Coloso de Magma: límite LNG-003 (Odrava) |
| IV Ciudadela Caída | Frontera central de Dos Riberas: registros perdidos, rutas y pactos | BO-004 Señor del Vacío: vínculo legítimo LNG-005 (Ithrel) |
| V Abismo Infernal | Límite de la Hondura: refugios, señales y auxilio entre dominios | BO-005 Dragón Ancestral: restitución LNG-006 (Véscara) |

Riesgo P0: el catálogo técnico permite recorrer cinco actos en su propio orden; el orden narrativo pide Odrava antes que Mairen. Mantener IDs y niveles. Propuesta a validar: victoria en II deja evidencia pendiente de interpretación; restitución sólo después de la evidencia III y del original recuperado, con recibos finitos; no forzar matar dos veces ni invertir sin aprobación. El acceso Admin, derrota de jefe repetible, fisuras o retorno al Refugio jamás completan Veyr por sí solos. La presencia de diálogos que aluden a la guerra en un mapa accesible antes de la fuga necesita que el consumidor real seleccione la fase; mientras no exista, catalogar como voz posterior a EVE-004, no afirmar que ya se implementó.

## Pueblos y personas

Inventario de 35 zonas y los 25 exteriores según #552. Las diez claves de guarida/sótano no contienen un pueblo en este lote. Cada fila refleja texto de presentación de world_catalog.gd y referencias de encargo_settlements.gd, no coordenadas ni nuevos REG/AS. Los registros locales se identifican por zona + índice 0–3 estable, sin ocupar NPC-009–019. 100 personas distintas por nombre en esta lista, no necesariamente únicas en todo el mundo.

| Acto | ID técnico | Región de juego | Pueblo y plaza | Referencias |
|---|---|---|---|---|
| 1 | f0 | Sendero de las Raíces | Saucebruma · Plaza del Aljibe | AS-005, PAC-003, REG-006 |
| 1 | h0 | Aldea de los Sauces | Saucedal de Cal · Patio de la Molienda | AS-006, REG-006 |
| 1 | c0 | Catacumbas de la Hiedra | Umbría de Alderoc · Patio de las Esporas | AS-005, PAC-003, REG-006 |
| 1 | r0 | Pantano de los Faroles | Junco de Lúvara · Plaza de la Compuerta | AS-011, REG-006 |
| 1 | m0 | Cantera de Niebla | Corteza Hueca · Ronda de los Injertos | PAC-020, REG-006 |
| 1 | l0 | Santuario del Rey Sepulto | — | Sin pueblo local en este snapshot |
| 1 | s0 | Cripta de los Juramentos | — | Sin pueblo local en este snapshot |
| 2 | f1 | Mar de Cenizas | Calderroja · Lonja de los Hornos | REG-008, AS-008 |
| 2 | h1 | Caravasar de las Tres Lunas | Posta del Tercer Pozo · Corral de las Tinajas | REG-008, AS-016, PAC-004 |
| 2 | c1 | Cañón de los Ecos | Viento de Laja · Mirador del Correo | REG-008, PAC-015, AS-014 |
| 2 | r1 | Acueducto Sepultado | Acequia Alta · Patio de los Copistas | REG-008, AS-008, REG-012 |
| 2 | m1 | Galerías de Sal Roja | Sal de Cobre · Lonja del Vidrio | REG-008, AS-015, PAC-004 |
| 2 | l1 | Necrópolis del Sol Partido | — | Sin pueblo local en este snapshot |
| 2 | s1 | Biblioteca de Vidrio | — | Sin pueblo local en este snapshot |
| 3 | f2 | Paso de los Vientos | Nevaclara · Patio de las Agujas | REG-005, PAC-002 |
| 3 | h2 | Fortaleza del Viento Norte | Patio de Oltar · Balanza de la Linde | REG-005, AS-007, PAC-002 |
| 3 | c2 | Glaciar de los Susurros | Techos de Lana · Patio de las Calderas | REG-005, AS-020 |
| 3 | r2 | Viaducto de Escarcha | Paso del Doble Arco · Plaza de las Cargas | REG-005, AS-037, PAC-012 |
| 3 | m2 | Forja de la Montaña Hueca | Torno de Durgal · Reloj de las Galerías | REG-005, AS-036, AS-004, PAC-011 |
| 3 | l2 | Corona de Cristal | — | Sin pueblo local en este snapshot |
| 3 | s2 | Observatorio del Invierno | — | Sin pueblo local en este snapshot |
| 4 | f3 | Distrito de las Cenizas | Broncealto · Foro del Meridiano | AS-001, PAC-009 |
| 4 | h3 | Mercado de las Máscaras | Patio de las Llaves · Mercado de las Casas Menores | PAC-019, AS-001 |
| 4 | c3 | Cisternas de los Exiliados | Bajo de las Barcas · Patio del Remo | AS-009, AS-010, PAC-001 |
| 4 | r3 | Archivo de los Sellos | Sello Partido · Archivo de la Intemperie | AS-001, PAC-009 |
| 4 | m3 | Fundición del Bastión | Tregua de Hierro · Patio del Yunque | PAC-011, AS-004 |
| 4 | l3 | Palacio del Trono Vacío | — | Sin pueblo local en este snapshot |
| 4 | s3 | Cripta de la Catedral | — | Sin pueblo local en este snapshot |
| 5 | f4 | Umbral de los Fragmentos | Veloquieto · Atrio de las Órbitas | DIM-001, PAC-008 |
| 5 | h4 | Santuario del Pacto Roto | Umbral de los Huéspedes · Patio de las Dos Lámparas | DIM-001, PAC-021, AS-030 |
| 5 | c4 | Laberinto de la Penumbra | Cámara de la Vigilia · Claustro del Sello | DIM-001, PAC-008 |
| 5 | r4 | Archipiélago de Obsidiana | Baliza de Obsidiana · Rada de los Ausentes | DIM-001, PAC-006, AS-031 |
| 5 | m4 | Venas del Vacío | Nudo de Escoria · Atrio del Contrapeso | DIM-001, PAC-008 |
| 5 | l4 | Trono de la Ruptura | — | Sin pueblo local en este snapshot |
| 5 | s4 | Memoria de los Titanes | — | Sin pueblo local en este snapshot |

### Criterios de aprobación editorial

Propuesta adoptable para el catálogo local: preservar nombres, oficios y memorias de C como relatos situados, no hechos absolutos ni un censo mundial. Los 25 patios del PR #552 no son ciudades independientes. Las conversaciones no otorgan recompensa ni alta de misión. Garo, agrimensor Tharun de r2, no corresponde a NPC-020–023. Tarek de Sal de Cobre (Khorai, soplador) es homónimo local de Tarek de la expedición; se distingue por oficio y asentamiento, no altera su destino. Revisión posterior: si la UI necesita nombre único visible, consensuar un apellido técnico o local; no modificar IDs.

### f0 · Saucebruma

**Población visible (no censo):** Lethari, Avarim, Humanos, Vaelun. **Referentes:** Lina, aguadora (Humanos); Roel, cestero (Vaelun); Ema, sacristana (Lethari); Irien, selladora (Avarim).

**Lugar de oficio:** Patio de las resinas. **Memoria local:** Lúvara · Las dos marcas del brocal dan turno a leñadores y recolectores. Cada familia que corta deja una franja de sombra para las setas.

**Voz del patio:** «Una gota de resina en cada nudo. Si el agua sube, todavía podremos leer quién abrió la compuerta.»

### h0 · Saucedal de Cal

**Población visible (no censo):** Humanos, Orvel. **Referentes:** Maela, molinera (Humanos); Berto, boyero (Humanos); Ona, granera (Grivak); Alda, pesadora (Humanos).

**Lugar de oficio:** Portal del molino. **Memoria local:** Lúvara · El sello del molino garantiza el peso de la harina hasta Senda de Cal. Las deudas del transporte se discuten en Velmara.

**Voz del patio:** «Dejo una pesa en cada orilla. Así pueden reclamarme los dos molinos aunque se lleve el puente la crecida.»

### c0 · Umbría de Alderoc

**Población visible (no censo):** Lethari, Avarim, Mavari, Vaelun. **Referentes:** Yria, resinera (Lethari); Vico, vigía (Mavari); Neli, mensajera (Avarim); Sael, afinador (Lethari).

**Lugar de oficio:** Escuela del susurro. **Memoria local:** Lúvara · En esta escuela de escucha, las tablillas de la Carta de las Dos Ventanas marcan las horas en que se puede talar.

**Voz del patio:** «Los correos de Alderoc dan dos golpes en la tabla. Un tercero sería el eco de una pasarela rota.»

### r0 · Junco de Lúvara

**Población visible (no censo):** Sairen, Humanos, Kireth, Zareth. **Referentes:** Dalma, herbolaria (Humanos); Suil, redero (Sairen); Ibon, guardadique (Kireth); Tessai, buza (Sairen).

**Lugar de oficio:** Muelle de las sondas. **Memoria local:** Lúvara · Una cuadrilla de Salvia de Sileva enseñó a medir el agua. El nivel que mueve el molino ahoga la raíz de las hierbas medicinales.

**Voz del patio:** «Atá el cabo al poste bajo. Desde ahí siempre alcanzo la boya antes de tener que respirar.»

### m0 · Corteza Hueca

**Población visible (no censo):** Elyndar, Vaelun, Mavari. **Referentes:** Aina, injertadora (Elyndar); Nes, cantero (Orvel); Milo, rastreador (Vaelun); Varel, injertador (Elyndar).

**Lugar de oficio:** Bancales de rebrote. **Memoria local:** Lúvara · Las Arboledas Compartidas conservan suelo vivo sobre las viejas galerías. La veta se trabaja desde el costado.

**Voz del patio:** «Anoche sentí la piedra tibia bajo mis raíces. Moví el bancal de los brotes al costado de sombra.»

### f1 · Calderroja

**Población visible (no censo):** Khorai, Humanos, Lethari. **Referentes:** Dara, fundidora (Khorai); Nilo, carretero (Humanos); Bel, campanero (Durgan); Iskar, alfarera (Khorai).

**Lugar de oficio:** Hornos del agua. **Memoria local:** Neral · Los hornos de Calderroja cuecen tejas para las cisternas de Meral. Cada lote lleva la marca del barrio que entregó el agua.

**Voz del patio:** «Las tejas con dos incisiones van al canal de Meral. Si las mezclamos con las del horno, la sal abre una grieta.»

### h1 · Posta del Tercer Pozo

**Población visible (no censo):** Khorai, Gharok, Humanos, Grivak. **Referentes:** Rumi, aguatero (Khorai); Zeda, escriba (Humanos); Hadra, caravanera (Gharok); Rogha, mediador (Gharok).

**Lugar de oficio:** Patio de los odres. **Memoria local:** Neral · Una caravana de Los Tres Pozos dejó aquí una copia del Contrato de las Cisternas. La posta ensaya su propio reparto.

**Voz del patio:** «Mi caravana paga por animal. Los hortelanos quieren contar los odres. Por eso medimos juntos la cisterna al alba.»

### c1 · Viento de Laja

**Población visible (no censo):** Avarim, Drakhen, Humanos. **Referentes:** Oria, señalera (Avarim); Jano, esmaltador (Drakhen); Arel, correo (Avarim); Arvek, esmaltador (Drakhen).

**Lugar de oficio:** Balcón de señales. **Memoria local:** Neral · Correos de Rahl y artesanos de Arakh comparten las señales del cañón desde la tregua. Cada veleta lleva dos firmas.

**Voz del patio:** «El azul de Arakh aguanta la arena. El ángulo del espejo lo elige la mensajera de Rahl desde el risco de enfrente.»

### r1 · Acequia Alta

**Población visible (no censo):** Khorai, Humanos, Lethari. **Referentes:** Mara, copista (Lethari); Calen, pocero (Khorai); Del, encuadernador (Humanos); Neralis, archivera (Lethari).

**Lugar de oficio:** Galería de las cuentas. **Memoria local:** Neral · Los copistas de Meral separan los recibos de agua de los títulos de propiedad. Los dos archivos ocupan orillas distintas.

**Voz del patio:** «La sombra alcanza este peldaño a la hora del reparto. Aquí anoto los turnos y al otro lado se cobran las tasas.»

### m1 · Sal de Cobre

**Población visible (no censo):** Khorai, Lethari, Humanos. **Referentes:** Sima, salinera (Khorai); Navir, soplador (Lethari); Vera, pesadora (Humanos); Tarek, soplador (Khorai).

**Lugar de oficio:** Patio del vidrio. **Memoria local:** Neral · Familias de Sarenq trajeron el oficio del vidrio. Los turnos de noche y de día reciben la misma medida de agua.

**Voz del patio:** «Dejo un hilo de vidrio sobre la mesa. Los del turno de noche ven por su curva cuánto calor queda en la cuba.»

### f2 · Nevaclara

**Población visible (no censo):** Nethren, Orvel, Humanos. **Referentes:** Inés, vidriera (Humanos); Udo, rastreador (Nethren); Sol, farolera (Orvel); Vesna, guía (Nethren).

**Lugar de oficio:** Posta del deshielo. **Memoria local:** Montes del Umbral · En tiempos del armisticio se dejaban aquí agujas de cristal por los pasos abiertos. Una funda de lana señala el cierre de invierno.

**Voz del patio:** «Una aguja recta marca nieve firme. Si la ves inclinada hacia el valle, seguí el cordel hasta la posta.»

### h2 · Patio de Oltar

**Población visible (no censo):** Orvel, Nethren, Humanos. **Referentes:** Tura, portera (Orvel); Meren, curtidor (Nethren); Ivo, arriero (Humanos); Kelm, inspector (Orvel).

**Lugar de oficio:** Patio de las balanzas. **Memoria local:** Montes del Umbral · El patio exterior de la Linde admite huéspedes. Se pesa el cargamento delante de dos testigos antes de cobrar el paso.

**Voz del patio:** «Pesamos la carga al llegar y al partir. Así nadie cobra peaje por la nieve que se pegó a las ruedas.»

### c2 · Techos de Lana

**Población visible (no censo):** Nethren, Humanos, Durgan. **Referentes:** Bren, calderero (Nethren); Dina, pastora (Nethren); Arlet, posadera (Humanos); Ulla, tejedora (Nethren).

**Lugar de oficio:** Desván de invierno. **Memoria local:** Montes del Umbral · Viajeros de Halm de Nieve enseñaron a levantar graneros sobre el hielo y a calentar varias casas con una caldera.

**Voz del patio:** «Cada techo lleva una franja distinta. En la ventisca se reconoce el granero por las tres vueltas de lana oscura.»

### r2 · Paso del Doble Arco

**Población visible (no censo):** Humanos, Durgan, Nethren. **Referentes:** Garo, aparejador (Tharun); Fara, cordelera (Nethren); Luan, veedor (Humanos); Brin, maestra de juntas (Durgan).

**Lugar de oficio:** Banco del segundo arco. **Memoria local:** Montes del Umbral · Los constructores del Valle de las Siete Gradas dejaron un modelo del puente de doble paso para las cuadrillas locales.

**Voz del patio:** «Garo lee la vara desde la otra orilla. Yo reviso la junta baja. Si ambas medidas cambian, cerramos los dos pasos.»

### m2 · Torno de Durgal

**Población visible (no censo):** Durgan, Orvel, Humanos. **Referentes:** Pela, fundidora (Durgan); Ruy, capataz (Orvel); Alia, aprendiz (Durgan); Korda, relojera (Durgan).

**Lugar de oficio:** Galería de los relevos. **Memoria local:** Montes del Umbral · Durgal y Tarn marcan el relevo con el mismo reloj desde el Convenio de Canteras y Pasos.

**Voz del patio:** «En Tarn oyen el golpe grave y aquí el agudo. Alineamos las ruedas antes de que el primer relevo entre al túnel.»

### f3 · Broncealto

**Población visible (no censo):** Humanos, Orvel, Lethari, Sairen, Durgan, Gharok, Mavari. **Referentes:** Ciro, relojero (Durgan); Alba, escribana (Humanos); Teo, centinela (Gharok); Leris, mensajera (Mavari).

**Lugar de oficio:** Pórtico de las huellas. **Memoria local:** Frontera central · Tras la caída de la fortaleza los escribanos de Velmara instalaron mesas al sol. Hasta las copias de emergencia llevan dos sellos.

**Voz del patio:** «Traje las copias por los balcones. Las escaleras de la oficina todavía están bajo los escombros.»

### h3 · Patio de las Llaves

**Población visible (no censo):** Grivak, Humanos, Gharok. **Referentes:** Eria, cerrajera (Grivak); Wen, estibador (Grivak); Vila, pregonera (Humanos); Nek, depositario (Grivak).

**Lugar de oficio:** Casa de las dos llaves. **Memoria local:** Frontera central · Las cooperativas Grivak guardan una llave de cada almacén reconstruido. La segunda queda en manos del barrio.

**Voz del patio:** «Esta caja sólo abre con la llave del depositante y la del concejo. Probá a girar la mía sola.»

### c3 · Bajo de las Barcas

**Población visible (no censo):** Sairen, Lethari, Humanos, Zareth. **Referentes:** Rena, barquera (Sairen); Lucas, panadero (Humanos); Oriel, carpintero (Zareth); Sethra, piloto (Zareth).

**Lugar de oficio:** Escala del canal. **Memoria local:** Frontera central · Familias de Avral y Nivora usan los canales de la fortaleza para repartir cereal. La tregua todavía rige en el muelle.

**Voz del patio:** «La marca verde te da paso hasta Nivora. Cuando el agua la tapa, las barcazas de Avral esperan aquí.»

### r3 · Sello Partido

**Población visible (no censo):** Humanos, Lethari, Orvel, Grivak, Mavari. **Referentes:** Bruna, archivera (Humanos); Lera, tintorera (Lethari); Gal, testigo (Mavari); Elen, restauradora (Humanos).

**Lugar de oficio:** Patio de los calcos. **Memoria local:** Frontera central · Cuando el techo del archivo cedió, la parroquia tendió las actas mojadas en cuerdas. Las familias buscan los nombres perdidos.

**Voz del patio:** «Los sellos partidos dejan dos sombras. Las dibujo separadas antes de juntar los bordes en el libro.»

### m3 · Tregua de Hierro

**Población visible (no censo):** Orvel, Durgan, Humanos. **Referentes:** Paz, remachadora (Orvel); Biel, herrero (Humanos); Nira, aguadora (Durgan); Daro, fundidor (Orvel).

**Lugar de oficio:** Fragua del relevo. **Memoria local:** Frontera central · La fundición del bastión entrega hierro para los pasos de auxilio. Los delegados de Tarn cuentan las vigas antes del reparto.

**Voz del patio:** «Traje de Tarn una campana mellada. Así el martillo de la fragua vecina jamás se confunde con el fin del turno.»

### f4 · Veloquieto

**Población visible (no censo):** Humanos, Demares, Lethari, Vaelun. **Referentes:** Ada, astrónoma (Humanos); Silo, lapidario (Demares); Nara, cantora (Lethari); Ruva, rastreadora (Vaelun).

**Lugar de oficio:** Patio de la última luz. **Memoria local:** Límite de la Hondura · Los custodios comparan las órbitas con las marcas de antes de la guerra. Si se apartan, avisan a las dos orillas.

**Voz del patio:** «En la llanura seguía las lindes por el olor a hojas. Aquí planté dos hileras para encontrar la salida en la penumbra.»

### h4 · Umbral de los Huéspedes

**Población visible (no censo):** Demares, Humanos, Mavari, Grivak. **Referentes:** Elia, intérprete (Humanos); Tilo, farolero (Demares); Darael, piloto (Mavari); Eshai, testigo (Demares).

**Lugar de oficio:** Mesa de acogida. **Memoria local:** Límite de la Hondura · Navegantes de Cairel trajeron el convenio de hospitalidad. Las cartas de tránsito se examinan de una en una.

**Voz del patio:** «Firmé mi propio salvoconducto ante dos testigos. En Cairel enseñan a preguntar el nombre antes de juzgar al viajero.»

### c4 · Cámara de la Vigilia

**Población visible (no censo):** Demares, Orvel, Humanos, Kireth. **Referentes:** Gael, custodio (Demares); Rima, tallista (Orvel); Noé, celador (Humanos); Ziri, auscultadora (Kireth).

**Lugar de oficio:** Sala de las fisuras. **Memoria local:** Límite de la Hondura · La guardia conserva en piedra cada fallo del cierre. Las primeras muescas son anteriores a la guerra.

**Voz del patio:** «Apoyo las antenas en la tabla. Si el sonido se divide, llamo a Rima para que marque la grieta en la piedra.»

### r4 · Baliza de Obsidiana

**Población visible (no censo):** Sairen, Humanos, Avarim. **Referentes:** Lira, campanera (Sairen); Hugo, rescatista (Humanos); Uma, cronista (Avarim); Maira, balicera (Sairen).

**Lugar de oficio:** Patio de los cabos. **Memoria local:** Límite de la Hondura · Rescatistas de la Isla de las Campanas adaptaron su código de niebla a los pasos entre fragmentos.

**Voz del patio:** «En la Isla de las Campanas usábamos tres nudos para señalar un cabo de rescate. Hasta en la oscuridad se reconocen.»

### m4 · Nudo de Escoria

**Población visible (no censo):** Demares, Humanos, Orvel, Durgan. **Referentes:** Sera, poleísta (Durgan); Naim, cantero (Demares); Luz, contable (Humanos); Ivarn, apuntalador (Demares).

**Lugar de oficio:** Andén de la escoria. **Memoria local:** Límite de la Hondura · Una cuadrilla mixta sostiene el paso de carga. Los contrapesos se bajan a mano si cede el anclaje.

**Voz del patio:** «Mi cuadrilla golpea el puntal por este lado. Si contestan desde el otro, sabemos que aún queda paso.»


## Bestiario y facciones

Fuente de inventario: creature_catalog.gd de Godot y [C092–096](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/523). 22 familias técnicas, 32 diseños base, 18 LOD adicionales y cinco jefes (cifras de arte, no especies). Clasificación siguiente es propuesta narrativa por arquetipo, no nuevos stats o moral de linaje.

| Grupo | Familias técnicas y rótulos | Interpretación propuesta |
|---|---|---|
| Fauna y formas territoriales | Lobo (wolf), Araña (spider), Huargo (wolfdark), Murciélago (bat), Escorpión (scorp), Lobo de hielo (frostwolf), Masa viscosa (slime) | No monopolizadas por Sárevan; la ruptura de cuidados y corredores cambia migraciones y territorialidad. |
| Muertos y ecos | Esqueleto (skeleton), Gúl (ghoul), Esqueleto arquero (archerS), Fantasma (ghost), Espectro (wraith) | Sepulturas y vínculos desordenados; distinguir un eco de la persona histórica. No equiparar toda nigromancia con hostilidad. |
| Constructos y flora | Gólem (golem), Ent corrupto (treant) | Guardianes de piedra o vegetación alterada. Un Ent corrupto no es un Elyndar por defecto. |
| Visitantes o fuerzas de Hondura | Diablillo (imp), Diablillo de lava (lavaImp) | Procedencia candidata de dominios hostiles; no equivalen al linaje Demar/Demares consciente. |
| Adversarios de adscripción no resuelta | Trasgo (goblin), Ogro (ogre), Arquero hostil (archer), Mago hostil (mage), Caballero caído (knight), Cultista hostil (cultist) | Los rótulos son arquetipos hostiles, no identidades étnicas. Trasgo no equivale automáticamente a Grivak; Ogro no equivale a Tharun; decidir facción/identidad de cada unidad o especie antes de narrar. |

Las patrullas, campamentos y élites de C088/C093 usan afiliación de encuentro y rótulos, no determinan origen biológico. Los ocho estilos de movimiento (C #543) son presentación; no equivalen a ocho especies. La Concordia y los dominios hostiles son organizaciones/entidades concretas; no convertir comerciantes Demares, Grivak o Tharun en enemigos por linaje. Vhor sigue candidato distinto de Coloso y Dragón. El Dragón Ancestral no demuestra parentesco Drakhen. El reparto civil no añade variantes militares por sí mismo.

## Sistemas y estado

| Entrega observada | Estado al inventariar | Interpretación / trabajo narrativo |
|---|---|---|
| C085–088, 35 zonas, 105 historias de camino, comerciantes, patrullas y campamentos | presentes en 141A.2; historias son acciones por visita, sin premio persistente | Recuperar señales, negociar, reparar y auxiliar; no afirmar que toda petición es misión de historia o que concede oro/XP. [105 historias](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/1a9509caf33273dd8f07ee4ea0f194005a480413/docs/landscapes_c/encuentros.md). |
| C089 atlas orbital de pasivas, C090 Admin, C091 sendas | publicados, instrumentos de juego | Atlas de aprendizaje no mapa planetario; Admin no cuenta como historia. Sendas orientan hacia testigos y puestos, no sustituyen rutas políticas. |
| C092–096 bestiario, grounding, vuelo, rótulos | publicado | Se describen arriba; arte no equivale a canon de especie, rango o facción. |
| C094, C097–104: 15 variantes de mazmorra, 15 objetivos, pistas y 5 criptas | archivos candidatos, no afirmar todos consumidos por runtime | Vincular inscripción, condición y evidencia al testimonio; reservar restitución sólo a fuente de historia verificada. |
| #543–546, pueblos/derrota | disponible 141A.2 normal | 25 entradas, 75 diálogos iniciales; derrota recuperable con 10/100 desgaste y herrero gratis; mecánica, no poder del Libro ni retorno de los dioses. No describir resurrección literal de cada personaje. |
| #549–552, linajes, patios, AS-002 | integrados en rama A, promoción condicionada | 18 linajes, 126 elecciones, 100 contactos, 25 referentes, 17 linajes en calles del Refugio normal, Garo en r2. Humanos neutrales; otras afinidades inactivas. No se altera la población de Expedición. |
| Memoria de mapas en retorno de Refugio | encargo de C en curso, fuera de snapshot #552 | Debe preservar exploración y grupos durante sesión, no prometer persistencia tras cerrar juego; no duplicar premios ni vincularla a magia. |

## Próximas decisiones y pruebas de continuidad

- P0: conectar fase de campaña con voces pre/post-EVE-004 y testigos de la expedición. Evitar que las memorias posteriores aparezcan antes de que el jugador conozca la fuga. Probar nuevas partidas, saltos de región, Admin y recepción repetida de evidencia.
- P0: elegir qué momentos reales de prólogo/archivo/torre preceden a los cinco territorios. Resolver Odrava/Mairen sin renumerar jefes ni alterar niveles. Registrar si vencer a BO-002 antes de BO-003 conserva la evidencia sin duplicarla.
- P1: ampliar fichas de los 38 AS según sus leyes, población aproximada y figuras distintas de los habitantes locales. AS-002 abierto a viajeros; no declarar los 17 linajes visibles como composición demográfica. Preparar alternativas de acceso para recinto restrictivo y tamaño Tharun.
- P1: distinguir especies, afiliación, identidad civil, actitudes y roles, incluido Trasgo vs Grivak y Ent vs Elyndar. Las afiliaciones futuras no se pueden deducir de cabezas o vestuario.
- P1: evaluar propuestas de ventajas de linaje en sandbox, humano neutral, sin afectar la campaña ni el acceso al equipo; decisión del propietario antes de modificar fórmulas, guardados o presupuesto de poder.
- P2: traducciones/nombres completos de personas, representación Tharun de escala real y culto de 25 templos; no inventar nueva cosmología. Preservar todos los libros anteriores, no redactar más todavía.

Fuentes relacionadas: [historia](02-campana-y-guerra.md), [jefes](06-bosses-y-revelaciones.md), [pueblos](03-pueblos-y-ciudades.md), [linajes](catalogos/04-razas.md), [decisiones](01-decisiones.md), [bestiario](catalogos/08-enemigos-y-bestiario.md).


## Adenda A — continuidad con C #555 (21/12/2026)
Fuente candidata [GODOT-143A.2 / PR #554](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/554), snapshot `9a341bcba4a6798c5acb4d9f91360a64bc987210`, incluye [C #555](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/555). Consulta INSTALL_MANIFEST de play/godot para confirmar publicación, no inferirla por esta nota. En las 35 regiones normales, el viaje conserva memoria durante la sesión de exploración, niebla, enemigos vivos (posición/salud), cofres y suelo/botín pendiente. Reiniciar juego no conserva esa memoria de campo; los perfiles/waypoints siguen sus contratos persistentes. No convertir ese funcionamiento técnico en una ley de la ficción ni en progreso narrativo. No aplicar a Expedición por analogía.
Dexo precisó que el acceso abierto actual es de playtest: el relato debe desbloquear cada espacio por causalidad y mostrar cambios graduales de NPC, rutas, amenazas y ambiente. Z061–070 contienen la directriz y propuestas; [Z071–100](../team/tasks/PROGRAMADOR_Z.md) desarrollarán grafo 35 zonas, fases, retorno, evidencias y reconciliación de memoria, con piloto Saucebruma. Se distinguen hechos persistentes de campaña, vistas derivadas por fase, memoria de sesión y actividades repetibles. No se modifica ni bloquea el juego en esta edición. Las fases concretas, el final y la manera de conciliar las restituciones requieren diseño y aprobación; no canonizar las escenas candidatas.

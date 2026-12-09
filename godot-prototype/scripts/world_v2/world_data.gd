extends RefCounted
# Datos candidatos; sin mutaciones del catálogo v1.
const DATA := {
  "version": "edran-world-v2-candidate-1",
  "regions": {
    "f0": {
      "id": "f0",
      "name": "Sendero de las Raíces",
      "actIndex": 0,
      "kind": "field",
      "biome": "forest",
      "role": "Cruces del bosque y viajeros dispersos",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Viajeros y puestos de camino",
      "layoutConcept": "bosque de bucles con tres cruces y río",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-f0-01"
    },
    "c0": {
      "id": "c0",
      "name": "Catacumbas de la Hiedra",
      "actIndex": 0,
      "kind": "cave",
      "biome": "forest",
      "role": "Refugios bajo raíces y galerías",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Vestigios de galerías de refugio",
      "layoutConcept": "galerías circulares con accesos laterales",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-c0-01"
    },
    "h0": {
      "id": "h0",
      "name": "Aldea de los Sauces",
      "actIndex": 0,
      "kind": "house",
      "biome": "forest",
      "role": "Aldea con oficios rurales y huertos",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Habitantes rurales; presencia candidata",
      "layoutConcept": "calles cortas, casas y huertos",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-h0-01"
    },
    "l0": {
      "id": "l0",
      "name": "Santuario del Rey Sepulto",
      "actIndex": 0,
      "kind": "lair",
      "biome": "forest",
      "role": "Patios de aproximación al santuario",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Culto funerario antiguo",
      "layoutConcept": "procesión de patios y arena de jefe",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-l0-01"
    },
    "r0": {
      "id": "r0",
      "name": "Pantano de los Faroles",
      "actIndex": 0,
      "kind": "ruins",
      "biome": "forest",
      "role": "Cruces por pasarelas y faroles",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Constructores de pasarelas",
      "layoutConcept": "pasarelas y charcas con atajos",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-r0-01"
    },
    "m0": {
      "id": "m0",
      "name": "Cantera de Niebla",
      "actIndex": 0,
      "kind": "mine",
      "biome": "forest",
      "role": "Cantera en terrazas y refugios obreros",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Canteros históricos",
      "layoutConcept": "terrazas descendentes y túneles",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-m0-01"
    },
    "s0": {
      "id": "s0",
      "name": "Cripta de los Juramentos",
      "actIndex": 0,
      "kind": "basement",
      "biome": "forest",
      "role": "Juramentos en cámaras y retorno lateral",
      "climate": "Húmedo, niebla y vegetación cerrada",
      "civilization": "Custodios de juramentos",
      "layoutConcept": "cámaras de llaves y salida alternativa",
      "eventTheme": "Rescate de viajeros y corrupción de raíces",
      "hubId": "hub/act-0",
      "status": "proposal",
      "backlogId": "REG-s0-01"
    },
    "f1": {
      "id": "f1",
      "name": "Mar de Cenizas",
      "actIndex": 1,
      "kind": "field",
      "biome": "ash",
      "role": "Orientación por dunas y oasis",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Caravanas y guías",
      "layoutConcept": "dunas abiertas con oasis visibles a distancia",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-f1-01"
    },
    "c1": {
      "id": "c1",
      "name": "Cañón de los Ecos",
      "actIndex": 1,
      "kind": "cave",
      "biome": "ash",
      "role": "Paso protegido del viento por garganta",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Canteros y pasos antiguos",
      "layoutConcept": "garganta ramificada y arcos de piedra",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-c1-01"
    },
    "h1": {
      "id": "h1",
      "name": "Caravasar de las Tres Lunas",
      "actIndex": 1,
      "kind": "house",
      "biome": "ash",
      "role": "Patios de caravanas y comercio",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Comerciantes itinerantes; presencia candidata",
      "layoutConcept": "mercado, caravanas y patios interiores",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-h1-01"
    },
    "l1": {
      "id": "l1",
      "name": "Necrópolis del Sol Partido",
      "actIndex": 1,
      "kind": "lair",
      "biome": "ash",
      "role": "Calzada y cámara funeraria",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Vestigios funerarios",
      "layoutConcept": "calzada monumental, tumbas y cámara final",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-l1-01"
    },
    "r1": {
      "id": "r1",
      "name": "Acueducto Sepultado",
      "actIndex": 1,
      "kind": "ruins",
      "biome": "ash",
      "role": "Canales antiguos y cruces elevados",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Constructores de acueductos",
      "layoutConcept": "canales secos y cruces elevados",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-r1-01"
    },
    "m1": {
      "id": "m1",
      "name": "Galerías de Sal Roja",
      "actIndex": 1,
      "kind": "mine",
      "biome": "ash",
      "role": "Pozos salinos y extracción histórica",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Mineros de sal",
      "layoutConcept": "laberinto de pozos y túneles salinos",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-m1-01"
    },
    "s1": {
      "id": "s1",
      "name": "Biblioteca de Vidrio",
      "actIndex": 1,
      "kind": "basement",
      "biome": "ash",
      "role": "Salas excavadas de consulta",
      "climate": "Árido, polvo y contraste térmico",
      "civilization": "Escribas históricos",
      "layoutConcept": "salas excavadas con accesos por ruinas",
      "eventTheme": "Caravanas perdidas y tormentas de arena",
      "hubId": "hub/act-1",
      "status": "proposal",
      "backlogId": "REG-s1-01"
    },
    "f2": {
      "id": "f2",
      "name": "Paso de los Vientos",
      "actIndex": 2,
      "kind": "field",
      "biome": "frost",
      "role": "Paso expuesto entre refugios",
      "climate": "Frío, viento y hielo",
      "civilization": "Guardias de paso",
      "layoutConcept": "ruta de montaña con refugios y puentes",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-f2-01"
    },
    "c2": {
      "id": "c2",
      "name": "Glaciar de los Susurros",
      "actIndex": 2,
      "kind": "cave",
      "biome": "frost",
      "role": "Galerías de hielo y recovecos",
      "climate": "Frío, viento y hielo",
      "civilization": "Refugios excavados",
      "layoutConcept": "fisuras de hielo y galerías cruzadas",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-c2-01"
    },
    "h2": {
      "id": "h2",
      "name": "Fortaleza del Viento Norte",
      "actIndex": 2,
      "kind": "house",
      "biome": "frost",
      "role": "Fortaleza de paso y señales de guardia",
      "climate": "Frío, viento y hielo",
      "civilization": "Guardia de montaña; presencia candidata",
      "layoutConcept": "murallas, patio y torres",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-h2-01"
    },
    "l2": {
      "id": "l2",
      "name": "Corona de Cristal",
      "actIndex": 2,
      "kind": "lair",
      "biome": "frost",
      "role": "Ascenso a la cima ceremonial",
      "climate": "Frío, viento y hielo",
      "civilization": "Vestigios ceremoniales",
      "layoutConcept": "ascenso escalonado y cima amplia",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-l2-01"
    },
    "r2": {
      "id": "r2",
      "name": "Viaducto de Escarcha",
      "actIndex": 2,
      "kind": "ruins",
      "biome": "frost",
      "role": "Miradores y pasos sobre hielo",
      "climate": "Frío, viento y hielo",
      "civilization": "Constructores de viaductos",
      "layoutConcept": "puentes angostos y miradores",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-r2-01"
    },
    "m2": {
      "id": "m2",
      "name": "Forja de la Montaña Hueca",
      "actIndex": 2,
      "kind": "mine",
      "biome": "frost",
      "role": "Cámaras de forja y túneles",
      "climate": "Frío, viento y hielo",
      "civilization": "Forjadores de montaña",
      "layoutConcept": "rampas mineras y cámaras calientes",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-m2-01"
    },
    "s2": {
      "id": "s2",
      "name": "Observatorio del Invierno",
      "actIndex": 2,
      "kind": "basement",
      "biome": "frost",
      "role": "Observatorio de anillos y visión",
      "climate": "Frío, viento y hielo",
      "civilization": "Observadores históricos",
      "layoutConcept": "plataformas altas y anillos de acceso",
      "eventTheme": "Refugios aislados y avalanchas ambientales",
      "hubId": "hub/act-2",
      "status": "proposal",
      "backlogId": "REG-s2-01"
    },
    "f3": {
      "id": "f3",
      "name": "Distrito de las Cenizas",
      "actIndex": 3,
      "kind": "field",
      "biome": "citadel",
      "role": "Red de calles y plazas de acceso",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Supervivientes y patrullas",
      "layoutConcept": "red urbana de calles y patios",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-f3-01"
    },
    "c3": {
      "id": "c3",
      "name": "Cisternas de los Exiliados",
      "actIndex": 3,
      "kind": "cave",
      "biome": "citadel",
      "role": "Drenaje de distritos y esclusas",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Antiguos cuidadores de cisternas",
      "layoutConcept": "alcantarillas y esclusas",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-c3-01"
    },
    "h3": {
      "id": "h3",
      "name": "Mercado de las Máscaras",
      "actIndex": 3,
      "kind": "house",
      "biome": "citadel",
      "role": "Plazas de intercambio y talleres",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Mercaderes y supervivientes; presencia candidata",
      "layoutConcept": "plazas conectadas y comercios",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-h3-01"
    },
    "l3": {
      "id": "l3",
      "name": "Palacio del Trono Vacío",
      "actIndex": 3,
      "kind": "lair",
      "biome": "citadel",
      "role": "Salones y sala de audiencia",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Vestigios de autoridad perdida",
      "layoutConcept": "salones ceremoniales con rutas convergentes",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-l3-01"
    },
    "r3": {
      "id": "r3",
      "name": "Archivo de los Sellos",
      "actIndex": 3,
      "kind": "ruins",
      "biome": "citadel",
      "role": "Archivo de registros y patios",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Archiveros históricos",
      "layoutConcept": "biblioteca y patios interiores",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-r3-01"
    },
    "m3": {
      "id": "m3",
      "name": "Fundición del Bastión",
      "actIndex": 3,
      "kind": "mine",
      "biome": "citadel",
      "role": "Fundición y naves de trabajo",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Trabajadores de fundición",
      "layoutConcept": "naves industriales y hornos",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-m3-01"
    },
    "s3": {
      "id": "s3",
      "name": "Cripta de la Catedral",
      "actIndex": 3,
      "kind": "basement",
      "biome": "citadel",
      "role": "Capillas bajo la catedral",
      "climate": "Ceniza urbana, humedad en subsuelo",
      "civilization": "Custodios de criptas",
      "layoutConcept": "naves, capillas y catacumbas",
      "eventTheme": "Reconquista de distritos y supervivientes",
      "hubId": "hub/act-3",
      "status": "proposal",
      "backlogId": "REG-s3-01"
    },
    "f4": {
      "id": "f4",
      "name": "Umbral de los Fragmentos",
      "actIndex": 4,
      "kind": "field",
      "biome": "abyss",
      "role": "Tránsito entre plataformas",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Exploradores del umbral",
      "layoutConcept": "islas conectadas por portales",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-f4-01"
    },
    "c4": {
      "id": "c4",
      "name": "Laberinto de la Penumbra",
      "actIndex": 4,
      "kind": "cave",
      "biome": "abyss",
      "role": "Cámaras de retorno radial",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Arquitectura de tránsito antigua",
      "layoutConcept": "cámaras radiales con retornos señalizados",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-c4-01"
    },
    "h4": {
      "id": "h4",
      "name": "Santuario del Pacto Roto",
      "actIndex": 4,
      "kind": "house",
      "biome": "abyss",
      "role": "Patios rituales y memoria del pacto",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Custodios del santuario; presencia candidata",
      "layoutConcept": "patios flotantes y altares",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-h4-01"
    },
    "l4": {
      "id": "l4",
      "name": "Trono de la Ruptura",
      "actIndex": 4,
      "kind": "lair",
      "biome": "abyss",
      "role": "Convergencia de plataformas al núcleo",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Vestigios del pacto",
      "layoutConcept": "arena de fases con acceso convergente",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-l4-01"
    },
    "r4": {
      "id": "r4",
      "name": "Archipiélago de Obsidiana",
      "actIndex": 4,
      "kind": "ruins",
      "biome": "abyss",
      "role": "Islas de obsidiana y enlaces señalizados",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Constructores no identificados",
      "layoutConcept": "islas de formas distintas y conexiones cambiantes controladas",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-r4-01"
    },
    "m4": {
      "id": "m4",
      "name": "Venas del Vacío",
      "actIndex": 4,
      "kind": "mine",
      "biome": "abyss",
      "role": "Cámaras minerales y galerías orgánicas",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Origen no confirmado",
      "layoutConcept": "túneles orgánicos y cámaras de energía",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-m4-01"
    },
    "s4": {
      "id": "s4",
      "name": "Memoria de los Titanes",
      "actIndex": 4,
      "kind": "basement",
      "biome": "abyss",
      "role": "Monolitos y registros de Titanes",
      "climate": "Energía inestable y superficies minerales",
      "civilization": "Origen no confirmado",
      "layoutConcept": "secuencia de monolitos y cámaras de visión",
      "eventTheme": "Sellos, portales y memorias de los dioses",
      "hubId": "hub/act-4",
      "status": "proposal",
      "backlogId": "REG-s4-01"
    }
  },
  "hubs": {
    "hub/act-0": {
      "id": "hub/act-0",
      "actIndex": 0,
      "name": "Refugio del Alba",
      "entryZone": "f0",
      "services": [
        "guide",
        "shelter"
      ],
      "status": "proposal"
    },
    "hub/act-1": {
      "id": "hub/act-1",
      "actIndex": 1,
      "name": "Oasis de Sahran",
      "entryZone": "f1",
      "services": [
        "merchant",
        "guide"
      ],
      "status": "proposal"
    },
    "hub/act-2": {
      "id": "hub/act-2",
      "actIndex": 2,
      "name": "Bastión del Paso Blanco",
      "entryZone": "f2",
      "services": [
        "blacksmith",
        "shelter"
      ],
      "status": "proposal"
    },
    "hub/act-3": {
      "id": "hub/act-3",
      "actIndex": 3,
      "name": "Barrio de la Última Guardia",
      "entryZone": "f3",
      "services": [
        "merchant",
        "blacksmith"
      ],
      "status": "proposal"
    },
    "hub/act-4": {
      "id": "hub/act-4",
      "actIndex": 4,
      "name": "Umbral de los Cuatro",
      "entryZone": "f4",
      "services": [
        "guide",
        "temple"
      ],
      "status": "proposal"
    }
  },
  "edges": [
    [
      "f0",
      "h0"
    ],
    [
      "f0",
      "r0"
    ],
    [
      "h0",
      "c0"
    ],
    [
      "c0",
      "m0"
    ],
    [
      "r0",
      "m0"
    ],
    [
      "h0",
      "s0"
    ],
    [
      "s0",
      "l0"
    ],
    [
      "m0",
      "l0"
    ],
    [
      "f1",
      "h1"
    ],
    [
      "f1",
      "c1"
    ],
    [
      "f1",
      "r1"
    ],
    [
      "c1",
      "m1"
    ],
    [
      "m1",
      "l1"
    ],
    [
      "h1",
      "r1"
    ],
    [
      "r1",
      "s1"
    ],
    [
      "s1",
      "l1"
    ],
    [
      "f2",
      "r2"
    ],
    [
      "r2",
      "h2"
    ],
    [
      "h2",
      "c2"
    ],
    [
      "c2",
      "m2"
    ],
    [
      "h2",
      "s2"
    ],
    [
      "s2",
      "l2"
    ],
    [
      "m2",
      "l2"
    ],
    [
      "f3",
      "h3"
    ],
    [
      "f3",
      "c3"
    ],
    [
      "h3",
      "r3"
    ],
    [
      "h3",
      "m3"
    ],
    [
      "c3",
      "m3"
    ],
    [
      "c3",
      "s3"
    ],
    [
      "r3",
      "s3"
    ],
    [
      "r3",
      "l3"
    ],
    [
      "s3",
      "l3"
    ],
    [
      "m3",
      "l3"
    ],
    [
      "f4",
      "r4"
    ],
    [
      "r4",
      "c4"
    ],
    [
      "r4",
      "h4"
    ],
    [
      "c4",
      "m4"
    ],
    [
      "m4",
      "s4"
    ],
    [
      "h4",
      "s4"
    ],
    [
      "h4",
      "l4"
    ],
    [
      "s4",
      "l4"
    ],
    [
      "town",
      "hub/act-0"
    ],
    [
      "hub/act-0",
      "f0"
    ],
    [
      "f0",
      "f1"
    ],
    [
      "town",
      "hub/act-1"
    ],
    [
      "hub/act-1",
      "f1"
    ],
    [
      "f1",
      "f2"
    ],
    [
      "town",
      "hub/act-2"
    ],
    [
      "hub/act-2",
      "f2"
    ],
    [
      "f2",
      "f3"
    ],
    [
      "town",
      "hub/act-3"
    ],
    [
      "hub/act-3",
      "f3"
    ],
    [
      "f3",
      "f4"
    ],
    [
      "town",
      "hub/act-4"
    ],
    [
      "hub/act-4",
      "f4"
    ],
    [
      "town",
      "i0"
    ],
    [
      "town",
      "i1"
    ],
    [
      "town",
      "i2"
    ],
    [
      "town",
      "i3"
    ]
  ],
  "adjustments": []
}

extends RefCounted
const DATA := [
  {
    "id": "event-variant/f0/rescue",
    "zoneId": "f0",
    "family": "rescue",
    "siteId": "site/f0/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Sendero de las Raíces",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Cruces del bosque y viajeros dispersos",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/c0/defense",
    "zoneId": "c0",
    "family": "defense",
    "siteId": "site/c0/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Catacumbas de la Hiedra",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Refugios bajo raíces y galerías",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/h0/research",
    "zoneId": "h0",
    "family": "research",
    "siteId": "site/h0/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Aldea de los Sauces",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Aldea con oficios rurales y huertos",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/l0/escort",
    "zoneId": "l0",
    "family": "escort",
    "siteId": "site/l0/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Santuario del Rey Sepulto",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Patios de aproximación al santuario",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/r0/ambush",
    "zoneId": "r0",
    "family": "ambush",
    "siteId": "site/r0/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Pantano de los Faroles",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Cruces por pasarelas y faroles",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/m0/rescue",
    "zoneId": "m0",
    "family": "rescue",
    "siteId": "site/m0/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Cantera de Niebla",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Cantera en terrazas y refugios obreros",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/s0/defense",
    "zoneId": "s0",
    "family": "defense",
    "siteId": "site/s0/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Cripta de los Juramentos",
    "theme": "Rescate de viajeros y corrupción de raíces",
    "context": "Juramentos en cámaras y retorno lateral",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/f1/escort",
    "zoneId": "f1",
    "family": "escort",
    "siteId": "site/f1/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Mar de Cenizas",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Orientación por dunas y oasis",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/c1/ambush",
    "zoneId": "c1",
    "family": "ambush",
    "siteId": "site/c1/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Cañón de los Ecos",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Paso protegido del viento por garganta",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/h1/rescue",
    "zoneId": "h1",
    "family": "rescue",
    "siteId": "site/h1/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Caravasar de las Tres Lunas",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Patios de caravanas y comercio",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/l1/defense",
    "zoneId": "l1",
    "family": "defense",
    "siteId": "site/l1/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Necrópolis del Sol Partido",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Calzada y cámara funeraria",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/r1/research",
    "zoneId": "r1",
    "family": "research",
    "siteId": "site/r1/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Acueducto Sepultado",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Canales antiguos y cruces elevados",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/m1/escort",
    "zoneId": "m1",
    "family": "escort",
    "siteId": "site/m1/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Galerías de Sal Roja",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Pozos salinos y extracción histórica",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/s1/ambush",
    "zoneId": "s1",
    "family": "ambush",
    "siteId": "site/s1/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Biblioteca de Vidrio",
    "theme": "Caravanas perdidas y tormentas de arena",
    "context": "Salas excavadas de consulta",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/f2/defense",
    "zoneId": "f2",
    "family": "defense",
    "siteId": "site/f2/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Paso de los Vientos",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Paso expuesto entre refugios",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/c2/research",
    "zoneId": "c2",
    "family": "research",
    "siteId": "site/c2/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Glaciar de los Susurros",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Galerías de hielo y recovecos",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/h2/escort",
    "zoneId": "h2",
    "family": "escort",
    "siteId": "site/h2/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Fortaleza del Viento Norte",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Fortaleza de paso y señales de guardia",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/l2/ambush",
    "zoneId": "l2",
    "family": "ambush",
    "siteId": "site/l2/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Corona de Cristal",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Ascenso a la cima ceremonial",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/r2/rescue",
    "zoneId": "r2",
    "family": "rescue",
    "siteId": "site/r2/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Viaducto de Escarcha",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Miradores y pasos sobre hielo",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/m2/defense",
    "zoneId": "m2",
    "family": "defense",
    "siteId": "site/m2/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Forja de la Montaña Hueca",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Cámaras de forja y túneles",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/s2/research",
    "zoneId": "s2",
    "family": "research",
    "siteId": "site/s2/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Observatorio del Invierno",
    "theme": "Refugios aislados y avalanchas ambientales",
    "context": "Observatorio de anillos y visión",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/f3/ambush",
    "zoneId": "f3",
    "family": "ambush",
    "siteId": "site/f3/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Distrito de las Cenizas",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Red de calles y plazas de acceso",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/c3/rescue",
    "zoneId": "c3",
    "family": "rescue",
    "siteId": "site/c3/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Cisternas de los Exiliados",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Drenaje de distritos y esclusas",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/h3/defense",
    "zoneId": "h3",
    "family": "defense",
    "siteId": "site/h3/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Mercado de las Máscaras",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Plazas de intercambio y talleres",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/l3/research",
    "zoneId": "l3",
    "family": "research",
    "siteId": "site/l3/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Palacio del Trono Vacío",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Salones y sala de audiencia",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/r3/escort",
    "zoneId": "r3",
    "family": "escort",
    "siteId": "site/r3/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Archivo de los Sellos",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Archivo de registros y patios",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/m3/ambush",
    "zoneId": "m3",
    "family": "ambush",
    "siteId": "site/m3/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Fundición del Bastión",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Fundición y naves de trabajo",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/s3/rescue",
    "zoneId": "s3",
    "family": "rescue",
    "siteId": "site/s3/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Cripta de la Catedral",
    "theme": "Reconquista de distritos y supervivientes",
    "context": "Capillas bajo la catedral",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/f4/research",
    "zoneId": "f4",
    "family": "research",
    "siteId": "site/f4/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Umbral de los Fragmentos",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Tránsito entre plataformas",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/c4/escort",
    "zoneId": "c4",
    "family": "escort",
    "siteId": "site/c4/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Laberinto de la Penumbra",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Cámaras de retorno radial",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/h4/ambush",
    "zoneId": "h4",
    "family": "ambush",
    "siteId": "site/h4/camp",
    "templateId": "camp-hunt",
    "title": "Emboscada — Santuario del Pacto Roto",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Patios rituales y memoria del pacto",
    "phases": [
      "warn",
      "repel",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/l4/rescue",
    "zoneId": "l4",
    "family": "rescue",
    "siteId": "site/l4/shelter",
    "templateId": "shelter-rescue",
    "title": "Auxilio — Trono de la Ruptura",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Convergencia de plataformas al núcleo",
    "phases": [
      "inspect",
      "rescue",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/r4/defense",
    "zoneId": "r4",
    "family": "defense",
    "siteId": "site/r4/enclave",
    "templateId": "enclave-defense",
    "title": "Custodia — Archipiélago de Obsidiana",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Islas de obsidiana y enlaces señalizados",
    "phases": [
      "signal",
      "defend",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/m4/research",
    "zoneId": "m4",
    "family": "research",
    "siteId": "site/m4/ruin",
    "templateId": "ruin-research",
    "title": "Investigación — Venas del Vacío",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Cámaras minerales y galerías orgánicas",
    "phases": [
      "inspect",
      "document",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-variant/s4/escort",
    "zoneId": "s4",
    "family": "escort",
    "siteId": "site/s4/shelter",
    "templateId": "search-rescue",
    "title": "Acompañamiento — Memoria de los Titanes",
    "theme": "Sellos, portales y memorias de los dioses",
    "context": "Monolitos y registros de Titanes",
    "phases": [
      "rendezvous",
      "escort",
      "report"
    ],
    "failureConditions": [
      "authority_cancelled",
      "site_unavailable",
      "objective_failed"
    ],
    "runtimeEnabled": false
  }
]

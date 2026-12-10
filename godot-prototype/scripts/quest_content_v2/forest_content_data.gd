extends RefCounted
const DATA := {
  "version": "edran-forest-content-2-candidate",
  "campaignIds": [
    "camp-0-arrival",
    "camp-0-interior-0",
    "camp-0-interior-1",
    "camp-0-interior-2",
    "camp-0-interior-3",
    "camp-0-orient",
    "camp-0-brief",
    "camp-0-field",
    "camp-0-field-defeats",
    "camp-0-cave-defeats",
    "camp-0-elites",
    "camp-0-boss",
    "camp-0-report"
  ],
  "factions": {
    "FAC-002": {
      "id": "FAC-002",
      "name": "Custodia del Testimonio",
      "purpose": "Preservar el archivo y validar evidencias",
      "status": "reference",
      "localPresence": "unconfirmed"
    },
    "FAC-003": {
      "id": "FAC-003",
      "name": "Liga de los Derroteros",
      "purpose": "Intercambio marítimo y terrestre, expediciones",
      "status": "reference",
      "localPresence": "unconfirmed"
    },
    "FAC-004": {
      "id": "FAC-004",
      "name": "Órdenes de la Linde",
      "purpose": "Auxilio y protección de comunidades",
      "status": "reference",
      "localPresence": "unconfirmed"
    },
    "FAC-006": {
      "id": "FAC-006",
      "name": "Asamblea de talleres",
      "purpose": "Representar artesanos, aprendices y abasto",
      "status": "reference",
      "localPresence": "unconfirmed"
    },
    "FAC-008": {
      "id": "FAC-008",
      "name": "Red de Refugios",
      "purpose": "Asistencia a viajeros y comunidades, continuidad de rutas",
      "status": "reference",
      "localPresence": "unconfirmed"
    },
    "FAC-014": {
      "id": "FAC-014",
      "name": "Compañía de las Tres Sendas",
      "purpose": "Exploradores de terreno, cazadores y contratos de contención; riesgo de priorizar clientes sobre comunidades",
      "status": "reference",
      "localPresence": "unconfirmed"
    },
    "FAC-019": {
      "id": "FAC-019",
      "name": "Cámara de los Senderos",
      "purpose": "Concejos de Mavra, propietarios y custodios Vaelun/Elyndar, mensajeros Avarim y productores de origen diverso",
      "status": "reference",
      "localPresence": "unconfirmed"
    }
  },
  "quests": [
    {
      "id": "forest-v2/trail-register",
      "title": "El registro de los viajeros",
      "zoneId": "f0",
      "factionId": "FAC-008",
      "npcId": "mapa",
      "campaignPrerequisites": [
        "camp-0-brief"
      ],
      "prerequisites": [],
      "secretSite": "",
      "steps": [
        {
          "id": "outpost",
          "kind": "inspect",
          "zoneId": "f0",
          "targetId": "site/f0/outpost",
          "text": "Registrá las señales de tránsito del puesto de vigía.",
          "count": 1
        },
        {
          "id": "camp",
          "kind": "inspect",
          "zoneId": "f0",
          "targetId": "site/f0/camp",
          "text": "Contrastá el registro con el campamento sin alterar sus objetos.",
          "count": 1
        },
        {
          "id": "report",
          "kind": "npc",
          "zoneId": "i3",
          "targetId": "mapa",
          "text": "Entregá el registro a la Guía.",
          "count": 1
        }
      ],
      "dialogue": "No prometas que la senda está libre; anotá lo que pudiste comprobar.",
      "rewardKind": "journal",
      "status": "proposal"
    },
    {
      "id": "forest-v2/echoes",
      "title": "Ecos entre las galerías",
      "zoneId": "c0",
      "factionId": "FAC-002",
      "npcId": "mapa",
      "campaignPrerequisites": [
        "camp-0-field"
      ],
      "prerequisites": [
        "forest-v2/trail-register"
      ],
      "secretSite": "",
      "steps": [
        {
          "id": "camp",
          "kind": "inspect",
          "zoneId": "c0",
          "targetId": "site/c0/camp",
          "text": "Inspeccioná el puesto de sondaje.",
          "count": 1
        },
        {
          "id": "ruin",
          "kind": "inspect",
          "zoneId": "c0",
          "targetId": "site/c0/ruin",
          "text": "Contrastá las marcas de la bóveda.",
          "count": 1
        },
        {
          "id": "report",
          "kind": "npc",
          "zoneId": "i3",
          "targetId": "mapa",
          "text": "Presentá las observaciones.",
          "count": 1
        }
      ],
      "dialogue": "Una marca antigua y una reparación reciente pueden parecerse. No necesitamos una certeza inventada.",
      "rewardKind": "journal",
      "status": "proposal"
    },
    {
      "id": "forest-v2/willow-supplies",
      "title": "Los patios de los Sauces",
      "zoneId": "h0",
      "factionId": "FAC-006",
      "npcId": "herrero",
      "campaignPrerequisites": [
        "camp-0-brief"
      ],
      "prerequisites": [],
      "secretSite": "",
      "steps": [
        {
          "id": "camp",
          "kind": "inspect",
          "zoneId": "h0",
          "targetId": "site/h0/camp",
          "text": "Comprobá el estado del puesto de registro.",
          "count": 1
        },
        {
          "id": "shelter",
          "kind": "inspect",
          "zoneId": "h0",
          "targetId": "site/h0/shelter",
          "text": "Reconocé un lugar de descanso candidato.",
          "count": 1
        },
        {
          "id": "report",
          "kind": "npc",
          "zoneId": "i0",
          "targetId": "herrero",
          "text": "Comunicá qué herramientas harían falta.",
          "count": 1
        }
      ],
      "dialogue": "El oficio empieza por reconocer qué falta, no por prometer una reparación que todavía no hicimos.",
      "rewardKind": "materials_request",
      "status": "proposal"
    },
    {
      "id": "forest-v2/lantern-path",
      "title": "Faroles de regreso",
      "zoneId": "r0",
      "factionId": "FAC-019",
      "npcId": "mapa",
      "campaignPrerequisites": [
        "camp-0-field"
      ],
      "prerequisites": [],
      "secretSite": "",
      "steps": [
        {
          "id": "tower",
          "kind": "inspect",
          "zoneId": "r0",
          "targetId": "site/r0/tower",
          "text": "Identificá la señal de orientación.",
          "count": 1
        },
        {
          "id": "threshold",
          "kind": "inspect",
          "zoneId": "r0",
          "targetId": "site/r0/threshold",
          "text": "Inspeccioná el paso ornamental sin asumir que es una salida.",
          "count": 1
        },
        {
          "id": "report",
          "kind": "npc",
          "zoneId": "i3",
          "targetId": "mapa",
          "text": "Comunicá la ruta observada.",
          "count": 1
        }
      ],
      "dialogue": "Los cruces pertenecen a quienes los usan y a quienes los mantienen; no des por resuelto ese acuerdo.",
      "rewardKind": "journal",
      "status": "proposal"
    },
    {
      "id": "forest-v2/quarry-watch",
      "title": "El turno de la cantera",
      "zoneId": "m0",
      "factionId": "FAC-014",
      "npcId": "tablon",
      "campaignPrerequisites": [
        "camp-0-field"
      ],
      "prerequisites": [
        "forest-v2/echoes"
      ],
      "secretSite": "",
      "steps": [
        {
          "id": "scout",
          "kind": "inspect",
          "zoneId": "m0",
          "targetId": "site/m0/camp",
          "text": "Reconocé el puesto de mineros.",
          "count": 1
        },
        {
          "id": "clear",
          "kind": "event_result",
          "zoneId": "m0",
          "targetId": "event/forest/clear",
          "text": "Presentá el resultado autorizado del encargo de limpieza.",
          "count": 1
        },
        {
          "id": "report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "text": "Informá al Capitán.",
          "count": 1
        }
      ],
      "dialogue": "Un encargo de contención no convierte a todos los habitantes del lugar en enemigos.",
      "rewardKind": "contract_review",
      "status": "proposal"
    },
    {
      "id": "forest-v2/oath-mark",
      "title": "Una cláusula sin firma",
      "zoneId": "s0",
      "factionId": "FAC-002",
      "npcId": "mapa",
      "campaignPrerequisites": [
        "camp-0-field"
      ],
      "prerequisites": [],
      "secretSite": "site/s0/secret",
      "steps": [
        {
          "id": "secret",
          "kind": "inspect",
          "zoneId": "s0",
          "targetId": "site/s0/secret",
          "text": "Registrá la inscripción descubierta.",
          "count": 1
        },
        {
          "id": "altar",
          "kind": "inspect",
          "zoneId": "s0",
          "targetId": "site/s0/altar",
          "text": "Compará el pedestal con la inscripción.",
          "count": 1
        },
        {
          "id": "report",
          "kind": "npc",
          "zoneId": "i3",
          "targetId": "mapa",
          "text": "Entregá la nota sin atribuir autoría.",
          "count": 1
        }
      ],
      "dialogue": "No tenemos pruebas del autor de esa inscripción. Guardarla también es una forma de aprender.",
      "rewardKind": "journal",
      "status": "proposal"
    },
    {
      "id": "forest-v2/silent-courts",
      "title": "Los patios del silencio",
      "zoneId": "l0",
      "factionId": "FAC-004",
      "npcId": "tablon",
      "campaignPrerequisites": [
        "camp-0-boss"
      ],
      "prerequisites": [],
      "secretSite": "",
      "steps": [
        {
          "id": "camp",
          "kind": "inspect",
          "zoneId": "l0",
          "targetId": "site/l0/camp",
          "text": "Reconocé el puesto de observación después del objetivo de campaña.",
          "count": 1
        },
        {
          "id": "return",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "text": "Presentá el informe de regreso.",
          "count": 1
        }
      ],
      "dialogue": "No confundas la derrota de un adversario con el final de todos los peligros.",
      "rewardKind": "journal",
      "status": "proposal"
    }
  ],
  "events": [
    {
      "id": "forest-event/f0/shelter-rescue",
      "zoneId": "f0",
      "templateId": "shelter-rescue",
      "siteId": "site/f0/shelter",
      "eventId": "event/forest/rescue",
      "factionId": "FAC-008",
      "capability": "event/rescue",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    },
    {
      "id": "forest-event/c0/camp-hunt",
      "zoneId": "c0",
      "templateId": "camp-hunt",
      "siteId": "site/c0/camp",
      "eventId": "event/forest/clear",
      "factionId": "FAC-014",
      "capability": "event/clear",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    },
    {
      "id": "forest-event/h0/enclave-defense",
      "zoneId": "h0",
      "templateId": "enclave-defense",
      "siteId": "site/h0/enclave",
      "eventId": "event/forest/defend",
      "factionId": "FAC-004",
      "capability": "event/defend",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    },
    {
      "id": "forest-event/r0/trail-hunt",
      "zoneId": "r0",
      "templateId": "trail-hunt",
      "siteId": "site/r0/tower",
      "eventId": "event/forest/roaming",
      "factionId": "FAC-019",
      "capability": "event/roaming",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    },
    {
      "id": "forest-event/m0/camp-hunt",
      "zoneId": "m0",
      "templateId": "camp-hunt",
      "siteId": "site/m0/camp",
      "eventId": "event/forest/clear",
      "factionId": "FAC-014",
      "capability": "event/clear",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    },
    {
      "id": "forest-event/s0/relic-research",
      "zoneId": "s0",
      "templateId": "relic-research",
      "siteId": "site/s0/altar",
      "eventId": "event/forest/relic",
      "factionId": "FAC-002",
      "capability": "event/relic",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    },
    {
      "id": "forest-event/l0/relic-research",
      "zoneId": "l0",
      "templateId": "relic-research",
      "siteId": "site/l0/altar",
      "eventId": "event/forest/relic",
      "factionId": "FAC-002",
      "capability": "event/relic",
      "status": "requires_authority",
      "rewardKind": "activity_result_intent"
    }
  ]
}

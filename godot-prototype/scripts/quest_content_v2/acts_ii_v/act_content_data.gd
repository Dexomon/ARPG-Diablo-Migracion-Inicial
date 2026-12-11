extends RefCounted
## Optional survey design; not runtime progression.
const DATA := {
  "quests": [
    {
      "id": "regional-quest-v2/f1/survey",
      "act": 1,
      "zoneId": "f1",
      "title": "Inventario de los oasis",
      "description": "Registrá las señales de los puestos de caravana y el refugio; no atribuyas su abandono a una facción.",
      "npcId": "tablon",
      "factionReference": "FAC-003",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/f1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "f1",
          "targetId": "site/f1/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "f1",
          "targetId": "site/f1/shelter",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/f1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/f1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/c1/survey",
      "act": 1,
      "zoneId": "c1",
      "title": "Lecturas del cañón",
      "description": "Compará el puesto de sondaje con la bóveda hendida.",
      "npcId": "tablon",
      "factionReference": "FAC-014",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/c1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "c1",
          "targetId": "site/c1/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "c1",
          "targetId": "site/c1/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/c1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/c1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/h1/survey",
      "act": 1,
      "zoneId": "h1",
      "title": "Registro de caravanas",
      "description": "Contrastá el puesto de registro y el patio derruido.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/h1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "h1",
          "targetId": "site/h1/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "h1",
          "targetId": "site/h1/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/h1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/h1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/r1/survey",
      "act": 1,
      "zoneId": "r1",
      "title": "Marcas del acueducto",
      "description": "Registrá los vestigios y el obelisco de señales.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/r1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "r1",
          "targetId": "site/r1/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "r1",
          "targetId": "site/r1/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/r1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/r1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/m1/survey",
      "act": 1,
      "zoneId": "m1",
      "title": "Vetas sin dueño",
      "description": "Compará las marcas de extracción y el puesto de mineros.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/m1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "m1",
          "targetId": "site/m1/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "m1",
          "targetId": "site/m1/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/m1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/m1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/s1/survey",
      "act": 1,
      "zoneId": "s1",
      "title": "Índice de vidrio",
      "description": "Catalogá el pedestal y la bodega hundida sin traducir inscripciones.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/s1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "s1",
          "targetId": "site/s1/altar",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "s1",
          "targetId": "site/s1/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/s1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/s1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/l1/survey",
      "act": 1,
      "zoneId": "l1",
      "title": "Testimonio del sol partido",
      "description": "Registrá el pórtico y el anillo del recinto sin interpretar su origen.",
      "npcId": "tablon",
      "factionReference": "FAC-004",
      "campaignPrerequisites": [
        "camp-1-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/l1/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "l1",
          "targetId": "site/l1/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l1/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "l1",
          "targetId": "site/l1/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l1/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/l1/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/l1/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/f2/survey",
      "act": 2,
      "zoneId": "f2",
      "title": "Refugios del viento",
      "description": "Registrá el refugio y la atalaya para orientar a los viajeros.",
      "npcId": "tablon",
      "factionReference": "FAC-003",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/f2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "f2",
          "targetId": "site/f2/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "f2",
          "targetId": "site/f2/shelter",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/f2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/f2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/c2/survey",
      "act": 2,
      "zoneId": "c2",
      "title": "Ecos bajo el hielo",
      "description": "Compará el nicho de descanso y la bóveda hendida.",
      "npcId": "tablon",
      "factionReference": "FAC-014",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/c2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "c2",
          "targetId": "site/c2/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "c2",
          "targetId": "site/c2/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/c2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/c2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/h2/survey",
      "act": 2,
      "zoneId": "h2",
      "title": "Inventario de la fortaleza",
      "description": "Registrá las señales del zaguán y del patio.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/h2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "h2",
          "targetId": "site/h2/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "h2",
          "targetId": "site/h2/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/h2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/h2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/r2/survey",
      "act": 2,
      "zoneId": "r2",
      "title": "Estribos del viaducto",
      "description": "Compará el arco y el obelisco sin asumir que los pasos son transitables.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/r2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "r2",
          "targetId": "site/r2/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "r2",
          "targetId": "site/r2/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/r2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/r2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/m2/survey",
      "act": 2,
      "zoneId": "m2",
      "title": "Registro de los hornos",
      "description": "Registrá el arco de extracción y las marcas de sondaje.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/m2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "m2",
          "targetId": "site/m2/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "m2",
          "targetId": "site/m2/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/m2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/m2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/s2/survey",
      "act": 2,
      "zoneId": "s2",
      "title": "Cartografía de las estrellas",
      "description": "Catalogá las marcas del depósito y la columna.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/s2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "s2",
          "targetId": "site/s2/altar",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "s2",
          "targetId": "site/s2/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/s2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/s2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/l2/survey",
      "act": 2,
      "zoneId": "l2",
      "title": "Testimonio de la corona",
      "description": "Registrá los límites del recinto sin atribuirlos a los titanes.",
      "npcId": "tablon",
      "factionReference": "FAC-004",
      "campaignPrerequisites": [
        "camp-2-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/l2/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "l2",
          "targetId": "site/l2/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l2/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "l2",
          "targetId": "site/l2/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l2/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/l2/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/l2/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/f3/survey",
      "act": 3,
      "zoneId": "f3",
      "title": "Calles sin registro",
      "description": "Compará los puestos de vigía y el arco de orientación.",
      "npcId": "tablon",
      "factionReference": "FAC-003",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/f3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "f3",
          "targetId": "site/f3/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "f3",
          "targetId": "site/f3/shelter",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/f3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/f3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/c3/survey",
      "act": 3,
      "zoneId": "c3",
      "title": "Esclusas olvidadas",
      "description": "Registrá los accesos y los puestos de sondaje.",
      "npcId": "tablon",
      "factionReference": "FAC-014",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/c3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "c3",
          "targetId": "site/c3/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "c3",
          "targetId": "site/c3/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/c3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/c3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/h3/survey",
      "act": 3,
      "zoneId": "h3",
      "title": "Memoria del mercado",
      "description": "Catalogá el puesto de registro y el patio sin atribuir propiedades.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/h3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "h3",
          "targetId": "site/h3/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "h3",
          "targetId": "site/h3/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/h3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/h3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/r3/survey",
      "act": 3,
      "zoneId": "r3",
      "title": "Los sellos del archivo",
      "description": "Registrá las marcas del vestíbulo y el santuario.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/r3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "r3",
          "targetId": "site/r3/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "r3",
          "targetId": "site/r3/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/r3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/r3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/m3/survey",
      "act": 3,
      "zoneId": "m3",
      "title": "Inventario de la fundición",
      "description": "Compará el puesto de mineros y el arco de extracción.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/m3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "m3",
          "targetId": "site/m3/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "m3",
          "targetId": "site/m3/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/m3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/m3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/s3/survey",
      "act": 3,
      "zoneId": "s3",
      "title": "Nombres de la cripta",
      "description": "Catalogá los pedestales y las inscripciones sin revelar secretos.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/s3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "s3",
          "targetId": "site/s3/altar",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "s3",
          "targetId": "site/s3/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/s3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/s3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/l3/survey",
      "act": 3,
      "zoneId": "l3",
      "title": "Crónica del trono vacío",
      "description": "Registrá el anillo y el pórtico del recinto.",
      "npcId": "tablon",
      "factionReference": "FAC-004",
      "campaignPrerequisites": [
        "camp-3-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/l3/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "l3",
          "targetId": "site/l3/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l3/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "l3",
          "targetId": "site/l3/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l3/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/l3/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/l3/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/f4/survey",
      "act": 4,
      "zoneId": "f4",
      "title": "Mapa de los fragmentos",
      "description": "Registrá las señales y los arcos; no asumas que son portales activos.",
      "npcId": "tablon",
      "factionReference": "FAC-003",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/f4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "f4",
          "targetId": "site/f4/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "f4",
          "targetId": "site/f4/shelter",
          "count": 1
        },
        {
          "id": "regional-quest-v2/f4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/f4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/f4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/c4/survey",
      "act": 4,
      "zoneId": "c4",
      "title": "Señales de retorno",
      "description": "Compará el umbral de veta y el nicho de descanso.",
      "npcId": "tablon",
      "factionReference": "FAC-014",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/c4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "c4",
          "targetId": "site/c4/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "c4",
          "targetId": "site/c4/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/c4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/c4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/c4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/h4/survey",
      "act": 4,
      "zoneId": "h4",
      "title": "Memoria del pacto",
      "description": "Catalogá el altar y el patio sin interpretar el pacto.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/h4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "h4",
          "targetId": "site/h4/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "h4",
          "targetId": "site/h4/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/h4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/h4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/h4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/r4/survey",
      "act": 4,
      "zoneId": "r4",
      "title": "Islas de obsidiana",
      "description": "Registrá el obelisco y el arco sin asumir que permiten viajar.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/r4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "r4",
          "targetId": "site/r4/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "r4",
          "targetId": "site/r4/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/r4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/r4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/r4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/m4/survey",
      "act": 4,
      "zoneId": "m4",
      "title": "Pulso del vacío",
      "description": "Catalogá las marcas de extracción y el puesto de sondaje.",
      "npcId": "tablon",
      "factionReference": "FAC-006",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/m4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "m4",
          "targetId": "site/m4/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "m4",
          "targetId": "site/m4/camp",
          "count": 1
        },
        {
          "id": "regional-quest-v2/m4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/m4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/m4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/s4/survey",
      "act": 4,
      "zoneId": "s4",
      "title": "Monolitos sin traducción",
      "description": "Registrá el pedestal y la columna; no traduzcas el idioma antiguo.",
      "npcId": "tablon",
      "factionReference": "FAC-002",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/s4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "s4",
          "targetId": "site/s4/altar",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "s4",
          "targetId": "site/s4/tower",
          "count": 1
        },
        {
          "id": "regional-quest-v2/s4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/s4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/s4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    },
    {
      "id": "regional-quest-v2/l4/survey",
      "act": 4,
      "zoneId": "l4",
      "title": "Testimonio de la ruptura",
      "description": "Registrá el pórtico y el anillo del recinto; no atribuyas identidad al antagonista.",
      "npcId": "tablon",
      "factionReference": "FAC-004",
      "campaignPrerequisites": [
        "camp-4-field"
      ],
      "optional": true,
      "steps": [
        {
          "id": "regional-quest-v2/l4/survey/inspect-1",
          "kind": "inspect",
          "zoneId": "l4",
          "targetId": "site/l4/threshold",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l4/survey/inspect-2",
          "kind": "inspect",
          "zoneId": "l4",
          "targetId": "site/l4/ruin",
          "count": 1
        },
        {
          "id": "regional-quest-v2/l4/survey/report",
          "kind": "npc",
          "zoneId": "i2",
          "targetId": "tablon",
          "count": 1
        }
      ],
      "activityReferences": [
        {
          "templateId": "camp-hunt",
          "siteId": "site/l4/camp"
        },
        {
          "templateId": "ruin-research",
          "siteId": "site/l4/ruin"
        }
      ],
      "expeditionIntent": {
        "route": "survey-return",
        "requiresAuthority": true
      },
      "status": "proposal"
    }
  ]
}

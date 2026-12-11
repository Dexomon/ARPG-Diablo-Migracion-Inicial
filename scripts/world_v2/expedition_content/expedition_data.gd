extends RefCounted
## Thematic route references, never a replacement activity or dungeon authority.
const DATA := [
  {
    "id": "expedition-v2/cenizas/contract",
    "act": 1,
    "title": "Senda de las vetas",
    "activityType": "contract",
    "dungeonId": "crypt",
    "route": [
      "f1",
      "c1",
      "m1",
      "l1"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/c1/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/m1/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l1",
    "minLevel": 15,
    "status": "proposal",
    "returnRoute": [
      "l1",
      "m1",
      "c1",
      "f1"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/c1/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/cenizas/rift",
    "act": 1,
    "title": "Camino de los vestigios",
    "activityType": "rift",
    "dungeonId": "ruins",
    "route": [
      "f1",
      "r1",
      "s1",
      "l1"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/r1/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s1/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l1",
    "minLevel": 15,
    "status": "proposal",
    "returnRoute": [
      "l1",
      "s1",
      "r1",
      "f1"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/r1/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/cenizas/extreme_rift",
    "act": 1,
    "title": "Circuito de caravanas",
    "activityType": "extreme_rift",
    "dungeonId": "caverns",
    "route": [
      "f1",
      "h1",
      "r1",
      "s1",
      "l1"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/h1/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s1/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l1",
    "minLevel": 70,
    "status": "proposal",
    "returnRoute": [
      "l1",
      "s1",
      "r1",
      "h1",
      "f1"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/h1/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/escarcha/contract",
    "act": 2,
    "title": "Ruta de la forja",
    "activityType": "contract",
    "dungeonId": "crypt",
    "route": [
      "f2",
      "r2",
      "h2",
      "c2",
      "m2",
      "l2"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/r2/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/m2/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l2",
    "minLevel": 29,
    "status": "proposal",
    "returnRoute": [
      "l2",
      "m2",
      "c2",
      "h2",
      "r2",
      "f2"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/r2/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/escarcha/rift",
    "act": 2,
    "title": "Sendero del observatorio",
    "activityType": "rift",
    "dungeonId": "ruins",
    "route": [
      "f2",
      "r2",
      "h2",
      "s2",
      "l2"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/r2/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s2/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l2",
    "minLevel": 29,
    "status": "proposal",
    "returnRoute": [
      "l2",
      "s2",
      "h2",
      "r2",
      "f2"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/r2/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/escarcha/extreme_rift",
    "act": 2,
    "title": "Circuito glacial de regreso",
    "activityType": "extreme_rift",
    "dungeonId": "caverns",
    "route": [
      "f2",
      "r2",
      "h2",
      "s2",
      "l2",
      "m2",
      "c2",
      "h2",
      "s2",
      "l2"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/c2/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s2/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l2",
    "minLevel": 70,
    "status": "proposal",
    "returnRoute": [
      "l2",
      "s2",
      "h2",
      "c2",
      "m2",
      "l2",
      "s2",
      "h2",
      "r2",
      "f2"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/c2/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/ciudadela/contract",
    "act": 3,
    "title": "Ruta de las fundiciones",
    "activityType": "contract",
    "dungeonId": "crypt",
    "route": [
      "f3",
      "c3",
      "m3",
      "l3"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/c3/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/m3/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l3",
    "minLevel": 43,
    "status": "proposal",
    "returnRoute": [
      "l3",
      "m3",
      "c3",
      "f3"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/c3/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/ciudadela/rift",
    "act": 3,
    "title": "Sendero del archivo",
    "activityType": "rift",
    "dungeonId": "ruins",
    "route": [
      "f3",
      "h3",
      "r3",
      "l3"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/h3/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/r3/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l3",
    "minLevel": 43,
    "status": "proposal",
    "returnRoute": [
      "l3",
      "r3",
      "h3",
      "f3"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/h3/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/ciudadela/extreme_rift",
    "act": 3,
    "title": "Circuito de las criptas",
    "activityType": "extreme_rift",
    "dungeonId": "caverns",
    "route": [
      "f3",
      "c3",
      "s3",
      "l3"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/c3/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s3/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l3",
    "minLevel": 70,
    "status": "proposal",
    "returnRoute": [
      "l3",
      "s3",
      "c3",
      "f3"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/c3/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/abismo/contract",
    "act": 4,
    "title": "Ruta de los núcleos",
    "activityType": "contract",
    "dungeonId": "crypt",
    "route": [
      "f4",
      "r4",
      "c4",
      "m4",
      "s4",
      "l4"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/r4/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s4/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l4",
    "minLevel": 57,
    "status": "proposal",
    "returnRoute": [
      "l4",
      "s4",
      "m4",
      "c4",
      "r4",
      "f4"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/r4/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/abismo/rift",
    "act": 4,
    "title": "Sendero del pacto",
    "activityType": "rift",
    "dungeonId": "ruins",
    "route": [
      "f4",
      "r4",
      "h4",
      "l4"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/r4/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/h4/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l4",
    "minLevel": 57,
    "status": "proposal",
    "returnRoute": [
      "l4",
      "h4",
      "r4",
      "f4"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/r4/ruin"
    },
    "guardianIntentOnly": true
  },
  {
    "id": "expedition-v2/abismo/extreme_rift",
    "act": 4,
    "title": "Circuito de memorias",
    "activityType": "extreme_rift",
    "dungeonId": "caverns",
    "route": [
      "f4",
      "r4",
      "h4",
      "s4",
      "l4"
    ],
    "objectives": [
      {
        "kind": "inspect",
        "siteId": "site/r4/ruin"
      },
      {
        "kind": "inspect",
        "siteId": "site/s4/altar"
      },
      {
        "kind": "report",
        "npcId": "tablon"
      }
    ],
    "guardianZone": "l4",
    "minLevel": 70,
    "status": "proposal",
    "returnRoute": [
      "l4",
      "s4",
      "h4",
      "r4",
      "f4"
    ],
    "eventReference": {
      "templateId": "ruin-research",
      "siteId": "site/r4/ruin"
    },
    "guardianIntentOnly": true
  }
]

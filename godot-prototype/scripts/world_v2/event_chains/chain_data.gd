extends RefCounted
const DATA := [
  {
    "id": "event-chain/0/1",
    "act": 0,
    "title": "Vigías del bosque",
    "stages": [
      {
        "id": "event-chain/0/1/stage-1",
        "kind": "activity",
        "zoneId": "f0",
        "variantId": "event-variant/f0/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/f0/shelter"
      },
      {
        "id": "event-chain/0/1/return",
        "kind": "return",
        "zoneId": "f0",
        "siteId": "site/f0/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/0/2",
    "act": 0,
    "title": "Refugios de raíz",
    "stages": [
      {
        "id": "event-chain/0/2/stage-1",
        "kind": "activity",
        "zoneId": "f0",
        "variantId": "event-variant/f0/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/f0/shelter"
      },
      {
        "id": "event-chain/0/2/stage-2",
        "kind": "activity",
        "zoneId": "h0",
        "variantId": "event-variant/h0/research",
        "templateId": "ruin-research",
        "siteId": "site/h0/ruin"
      },
      {
        "id": "event-chain/0/2/return",
        "kind": "return",
        "zoneId": "f0",
        "siteId": "site/f0/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/0/3",
    "act": 0,
    "title": "Noticias del pantano",
    "stages": [
      {
        "id": "event-chain/0/3/stage-1",
        "kind": "activity",
        "zoneId": "f0",
        "variantId": "event-variant/f0/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/f0/shelter"
      },
      {
        "id": "event-chain/0/3/stage-2",
        "kind": "activity",
        "zoneId": "r0",
        "variantId": "event-variant/r0/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/r0/camp"
      },
      {
        "id": "event-chain/0/3/stage-3",
        "kind": "activity",
        "zoneId": "m0",
        "variantId": "event-variant/m0/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/m0/shelter"
      },
      {
        "id": "event-chain/0/3/return",
        "kind": "return",
        "zoneId": "f0",
        "siteId": "site/f0/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/0/4",
    "act": 0,
    "title": "Registro de la cripta",
    "stages": [
      {
        "id": "event-chain/0/4/stage-1",
        "kind": "activity",
        "zoneId": "h0",
        "variantId": "event-variant/h0/research",
        "templateId": "ruin-research",
        "siteId": "site/h0/ruin"
      },
      {
        "id": "event-chain/0/4/stage-2",
        "kind": "activity",
        "zoneId": "s0",
        "variantId": "event-variant/s0/defense",
        "templateId": "enclave-defense",
        "siteId": "site/s0/enclave"
      },
      {
        "id": "event-chain/0/4/return",
        "kind": "return",
        "zoneId": "h0",
        "siteId": "site/h0/ruin"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/1/5",
    "act": 1,
    "title": "Caravanas del polvo",
    "stages": [
      {
        "id": "event-chain/1/5/stage-1",
        "kind": "activity",
        "zoneId": "f1",
        "variantId": "event-variant/f1/escort",
        "templateId": "search-rescue",
        "siteId": "site/f1/shelter"
      },
      {
        "id": "event-chain/1/5/return",
        "kind": "return",
        "zoneId": "f1",
        "siteId": "site/f1/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/1/6",
    "act": 1,
    "title": "Puestos de la ceniza",
    "stages": [
      {
        "id": "event-chain/1/6/stage-1",
        "kind": "activity",
        "zoneId": "f1",
        "variantId": "event-variant/f1/escort",
        "templateId": "search-rescue",
        "siteId": "site/f1/shelter"
      },
      {
        "id": "event-chain/1/6/stage-2",
        "kind": "activity",
        "zoneId": "c1",
        "variantId": "event-variant/c1/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/c1/camp"
      },
      {
        "id": "event-chain/1/6/stage-3",
        "kind": "activity",
        "zoneId": "m1",
        "variantId": "event-variant/m1/escort",
        "templateId": "search-rescue",
        "siteId": "site/m1/shelter"
      },
      {
        "id": "event-chain/1/6/return",
        "kind": "return",
        "zoneId": "f1",
        "siteId": "site/f1/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/1/7",
    "act": 1,
    "title": "Vestigios del oasis",
    "stages": [
      {
        "id": "event-chain/1/7/stage-1",
        "kind": "activity",
        "zoneId": "f1",
        "variantId": "event-variant/f1/escort",
        "templateId": "search-rescue",
        "siteId": "site/f1/shelter"
      },
      {
        "id": "event-chain/1/7/stage-2",
        "kind": "activity",
        "zoneId": "h1",
        "variantId": "event-variant/h1/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/h1/shelter"
      },
      {
        "id": "event-chain/1/7/stage-3",
        "kind": "activity",
        "zoneId": "r1",
        "variantId": "event-variant/r1/research",
        "templateId": "ruin-research",
        "siteId": "site/r1/ruin"
      },
      {
        "id": "event-chain/1/7/return",
        "kind": "return",
        "zoneId": "f1",
        "siteId": "site/f1/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/1/8",
    "act": 1,
    "title": "Custodia del recinto",
    "stages": [
      {
        "id": "event-chain/1/8/stage-1",
        "kind": "activity",
        "zoneId": "r1",
        "variantId": "event-variant/r1/research",
        "templateId": "ruin-research",
        "siteId": "site/r1/ruin"
      },
      {
        "id": "event-chain/1/8/stage-2",
        "kind": "activity",
        "zoneId": "s1",
        "variantId": "event-variant/s1/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/s1/camp"
      },
      {
        "id": "event-chain/1/8/stage-3",
        "kind": "activity",
        "zoneId": "l1",
        "variantId": "event-variant/l1/defense",
        "templateId": "enclave-defense",
        "siteId": "site/l1/enclave"
      },
      {
        "id": "event-chain/1/8/return",
        "kind": "return",
        "zoneId": "r1",
        "siteId": "site/r1/ruin"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/2/9",
    "act": 2,
    "title": "Señales de escarcha",
    "stages": [
      {
        "id": "event-chain/2/9/stage-1",
        "kind": "activity",
        "zoneId": "f2",
        "variantId": "event-variant/f2/defense",
        "templateId": "enclave-defense",
        "siteId": "site/f2/enclave"
      },
      {
        "id": "event-chain/2/9/return",
        "kind": "return",
        "zoneId": "f2",
        "siteId": "site/f2/enclave"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/2/10",
    "act": 2,
    "title": "Paso de los refugios",
    "stages": [
      {
        "id": "event-chain/2/10/stage-1",
        "kind": "activity",
        "zoneId": "f2",
        "variantId": "event-variant/f2/defense",
        "templateId": "enclave-defense",
        "siteId": "site/f2/enclave"
      },
      {
        "id": "event-chain/2/10/stage-2",
        "kind": "activity",
        "zoneId": "r2",
        "variantId": "event-variant/r2/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/r2/shelter"
      },
      {
        "id": "event-chain/2/10/stage-3",
        "kind": "activity",
        "zoneId": "h2",
        "variantId": "event-variant/h2/escort",
        "templateId": "search-rescue",
        "siteId": "site/h2/shelter"
      },
      {
        "id": "event-chain/2/10/return",
        "kind": "return",
        "zoneId": "f2",
        "siteId": "site/f2/enclave"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/2/11",
    "act": 2,
    "title": "Galerías del viento",
    "stages": [
      {
        "id": "event-chain/2/11/stage-1",
        "kind": "activity",
        "zoneId": "h2",
        "variantId": "event-variant/h2/escort",
        "templateId": "search-rescue",
        "siteId": "site/h2/shelter"
      },
      {
        "id": "event-chain/2/11/stage-2",
        "kind": "activity",
        "zoneId": "c2",
        "variantId": "event-variant/c2/research",
        "templateId": "ruin-research",
        "siteId": "site/c2/ruin"
      },
      {
        "id": "event-chain/2/11/stage-3",
        "kind": "activity",
        "zoneId": "m2",
        "variantId": "event-variant/m2/defense",
        "templateId": "enclave-defense",
        "siteId": "site/m2/enclave"
      },
      {
        "id": "event-chain/2/11/return",
        "kind": "return",
        "zoneId": "h2",
        "siteId": "site/h2/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/2/12",
    "act": 2,
    "title": "Informe del observatorio",
    "stages": [
      {
        "id": "event-chain/2/12/stage-1",
        "kind": "activity",
        "zoneId": "h2",
        "variantId": "event-variant/h2/escort",
        "templateId": "search-rescue",
        "siteId": "site/h2/shelter"
      },
      {
        "id": "event-chain/2/12/stage-2",
        "kind": "activity",
        "zoneId": "s2",
        "variantId": "event-variant/s2/research",
        "templateId": "ruin-research",
        "siteId": "site/s2/ruin"
      },
      {
        "id": "event-chain/2/12/stage-3",
        "kind": "activity",
        "zoneId": "l2",
        "variantId": "event-variant/l2/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/l2/camp"
      },
      {
        "id": "event-chain/2/12/return",
        "kind": "return",
        "zoneId": "h2",
        "siteId": "site/h2/shelter"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/3/13",
    "act": 3,
    "title": "Patrulla de ceniza",
    "stages": [
      {
        "id": "event-chain/3/13/stage-1",
        "kind": "activity",
        "zoneId": "f3",
        "variantId": "event-variant/f3/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/f3/camp"
      },
      {
        "id": "event-chain/3/13/return",
        "kind": "return",
        "zoneId": "f3",
        "siteId": "site/f3/camp"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/3/14",
    "act": 3,
    "title": "Voces del mercado",
    "stages": [
      {
        "id": "event-chain/3/14/stage-1",
        "kind": "activity",
        "zoneId": "f3",
        "variantId": "event-variant/f3/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/f3/camp"
      },
      {
        "id": "event-chain/3/14/stage-2",
        "kind": "activity",
        "zoneId": "h3",
        "variantId": "event-variant/h3/defense",
        "templateId": "enclave-defense",
        "siteId": "site/h3/enclave"
      },
      {
        "id": "event-chain/3/14/stage-3",
        "kind": "activity",
        "zoneId": "r3",
        "variantId": "event-variant/r3/escort",
        "templateId": "search-rescue",
        "siteId": "site/r3/shelter"
      },
      {
        "id": "event-chain/3/14/return",
        "kind": "return",
        "zoneId": "f3",
        "siteId": "site/f3/camp"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/3/15",
    "act": 3,
    "title": "Registro de las esclusas",
    "stages": [
      {
        "id": "event-chain/3/15/stage-1",
        "kind": "activity",
        "zoneId": "f3",
        "variantId": "event-variant/f3/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/f3/camp"
      },
      {
        "id": "event-chain/3/15/stage-2",
        "kind": "activity",
        "zoneId": "c3",
        "variantId": "event-variant/c3/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/c3/shelter"
      },
      {
        "id": "event-chain/3/15/stage-3",
        "kind": "activity",
        "zoneId": "s3",
        "variantId": "event-variant/s3/rescue",
        "templateId": "shelter-rescue",
        "siteId": "site/s3/shelter"
      },
      {
        "id": "event-chain/3/15/return",
        "kind": "return",
        "zoneId": "f3",
        "siteId": "site/f3/camp"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/4/16",
    "act": 4,
    "title": "Fragmentos del umbral",
    "stages": [
      {
        "id": "event-chain/4/16/stage-1",
        "kind": "activity",
        "zoneId": "f4",
        "variantId": "event-variant/f4/research",
        "templateId": "ruin-research",
        "siteId": "site/f4/ruin"
      },
      {
        "id": "event-chain/4/16/return",
        "kind": "return",
        "zoneId": "f4",
        "siteId": "site/f4/ruin"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/4/17",
    "act": 4,
    "title": "Huellas de obsidiana",
    "stages": [
      {
        "id": "event-chain/4/17/stage-1",
        "kind": "activity",
        "zoneId": "f4",
        "variantId": "event-variant/f4/research",
        "templateId": "ruin-research",
        "siteId": "site/f4/ruin"
      },
      {
        "id": "event-chain/4/17/stage-2",
        "kind": "activity",
        "zoneId": "r4",
        "variantId": "event-variant/r4/defense",
        "templateId": "enclave-defense",
        "siteId": "site/r4/enclave"
      },
      {
        "id": "event-chain/4/17/stage-3",
        "kind": "activity",
        "zoneId": "c4",
        "variantId": "event-variant/c4/escort",
        "templateId": "search-rescue",
        "siteId": "site/c4/shelter"
      },
      {
        "id": "event-chain/4/17/return",
        "kind": "return",
        "zoneId": "f4",
        "siteId": "site/f4/ruin"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  },
  {
    "id": "event-chain/4/18",
    "act": 4,
    "title": "Memorias del pacto",
    "stages": [
      {
        "id": "event-chain/4/18/stage-1",
        "kind": "activity",
        "zoneId": "r4",
        "variantId": "event-variant/r4/defense",
        "templateId": "enclave-defense",
        "siteId": "site/r4/enclave"
      },
      {
        "id": "event-chain/4/18/stage-2",
        "kind": "activity",
        "zoneId": "h4",
        "variantId": "event-variant/h4/ambush",
        "templateId": "camp-hunt",
        "siteId": "site/h4/camp"
      },
      {
        "id": "event-chain/4/18/stage-3",
        "kind": "activity",
        "zoneId": "s4",
        "variantId": "event-variant/s4/escort",
        "templateId": "search-rescue",
        "siteId": "site/s4/shelter"
      },
      {
        "id": "event-chain/4/18/return",
        "kind": "return",
        "zoneId": "r4",
        "siteId": "site/r4/enclave"
      }
    ],
    "cancelConditions": [
      "access_lost",
      "activity_failed",
      "abandoned"
    ],
    "runtimeEnabled": false
  }
]

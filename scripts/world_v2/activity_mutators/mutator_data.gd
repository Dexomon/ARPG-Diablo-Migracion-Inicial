extends RefCounted
## Design-only secondary challenge descriptors; never alter canonical rules.
const DATA := [
  {
    "id": "mutator-v2/contract/single-survey",
    "activityType": "contract",
    "title": "Reconocimiento dirigido",
    "minDifficulty": 0,
    "metric": "inspectedSites",
    "target": 1,
    "op": "gte"
  },
  {
    "id": "mutator-v2/contract/route-record",
    "activityType": "contract",
    "title": "Registro del itinerario",
    "minDifficulty": 1,
    "metric": "routeOrder",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/contract/double-survey",
    "activityType": "contract",
    "title": "Doble reconocimiento",
    "minDifficulty": 3,
    "metric": "inspectedSites",
    "target": 2,
    "op": "gte"
  },
  {
    "id": "mutator-v2/contract/return-report",
    "activityType": "contract",
    "title": "Informe de regreso",
    "minDifficulty": 4,
    "metric": "reported",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/contract/complete-return",
    "activityType": "contract",
    "title": "Circuito de retorno",
    "minDifficulty": 8,
    "metric": "returned",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/rift/route-record",
    "activityType": "rift",
    "title": "Itinerario de vestigios",
    "minDifficulty": 0,
    "metric": "routeOrder",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/rift/single-survey",
    "activityType": "rift",
    "title": "Vestigio reconocido",
    "minDifficulty": 1,
    "metric": "inspectedSites",
    "target": 1,
    "op": "gte"
  },
  {
    "id": "mutator-v2/rift/guardian-observed",
    "activityType": "rift",
    "title": "Guardián confirmado",
    "minDifficulty": 3,
    "metric": "canonicalGuardianWon",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/rift/double-survey",
    "activityType": "rift",
    "title": "Dos vestigios",
    "minDifficulty": 4,
    "metric": "inspectedSites",
    "target": 2,
    "op": "gte"
  },
  {
    "id": "mutator-v2/rift/complete-return",
    "activityType": "rift",
    "title": "Regreso documentado",
    "minDifficulty": 8,
    "metric": "returned",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/extreme_rift/time-14",
    "activityType": "extreme_rift",
    "title": "Margen de un minuto",
    "minDifficulty": 3,
    "metric": "elapsedMs",
    "target": 840000,
    "op": "lte"
  },
  {
    "id": "mutator-v2/extreme_rift/guardian-observed",
    "activityType": "extreme_rift",
    "title": "Guardián confirmado",
    "minDifficulty": 3,
    "metric": "canonicalGuardianWon",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/extreme_rift/time-13",
    "activityType": "extreme_rift",
    "title": "Margen de dos minutos",
    "minDifficulty": 4,
    "metric": "elapsedMs",
    "target": 780000,
    "op": "lte"
  },
  {
    "id": "mutator-v2/extreme_rift/route-record",
    "activityType": "extreme_rift",
    "title": "Circuito documentado",
    "minDifficulty": 8,
    "metric": "routeOrder",
    "target": true,
    "op": "eq"
  },
  {
    "id": "mutator-v2/extreme_rift/time-12",
    "activityType": "extreme_rift",
    "title": "Margen de tres minutos",
    "minDifficulty": 13,
    "metric": "elapsedMs",
    "target": 720000,
    "op": "lte"
  }
]

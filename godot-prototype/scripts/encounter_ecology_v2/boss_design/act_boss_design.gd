extends RefCounted
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const DATA := [
  {
    "zoneId": "l1",
    "bossId": "ash-matriarca-arana",
    "mechanicId": "fan",
    "phaseIntents": [
      {
        "phase": 0,
        "text": "Reconocer el aviso de abanico",
        "belowHp": 1,
        "mechanicId": "fan"
      },
      {
        "phase": 1,
        "text": "Distinguir la presión de criaturas auxiliares",
        "belowHp": 0.7,
        "mechanicId": "phase-minions"
      },
      {
        "phase": 2,
        "text": "Mantener visible la transición",
        "belowHp": 0.4,
        "mechanicId": "phase-2"
      },
      {
        "phase": 3,
        "text": "Reconocer el aviso de anillo",
        "belowHp": 0.15,
        "mechanicId": "phase-ring"
      }
    ],
    "status": "intent-only",
    "requiresAuthority": true
  },
  {
    "zoneId": "l2",
    "bossId": "frost-coloso-magma",
    "mechanicId": "magma",
    "phaseIntents": [
      {
        "phase": 0,
        "text": "Reconocer el aviso circular",
        "belowHp": 1,
        "mechanicId": "magma"
      },
      {
        "phase": 1,
        "text": "Distinguir auxiliares del guardián",
        "belowHp": 0.7,
        "mechanicId": "phase-minions"
      },
      {
        "phase": 2,
        "text": "Observar el cambio de fase",
        "belowHp": 0.4,
        "mechanicId": "phase-2"
      },
      {
        "phase": 3,
        "text": "Reconocer el aviso de anillo",
        "belowHp": 0.15,
        "mechanicId": "phase-ring"
      }
    ],
    "status": "intent-only",
    "requiresAuthority": true
  },
  {
    "zoneId": "l3",
    "bossId": "citadel-senor-vacio",
    "mechanicId": "nova",
    "phaseIntents": [
      {
        "phase": 0,
        "text": "Reconocer el aviso de vacío",
        "belowHp": 1,
        "mechanicId": "nova"
      },
      {
        "phase": 1,
        "text": "Distinguir auxiliares del guardián",
        "belowHp": 0.7,
        "mechanicId": "phase-minions"
      },
      {
        "phase": 2,
        "text": "Observar el cambio de fase",
        "belowHp": 0.4,
        "mechanicId": "phase-2"
      },
      {
        "phase": 3,
        "text": "Reconocer el aviso de anillo",
        "belowHp": 0.15,
        "mechanicId": "phase-ring"
      }
    ],
    "status": "intent-only",
    "requiresAuthority": true
  },
  {
    "zoneId": "l4",
    "bossId": "abyss-dragon-ancestral",
    "mechanicId": "breath",
    "phaseIntents": [
      {
        "phase": 0,
        "text": "Reconocer el aviso de aliento",
        "belowHp": 1,
        "mechanicId": "breath"
      },
      {
        "phase": 1,
        "text": "Distinguir auxiliares del guardián",
        "belowHp": 0.7,
        "mechanicId": "phase-minions"
      },
      {
        "phase": 2,
        "text": "Observar el cambio de fase",
        "belowHp": 0.4,
        "mechanicId": "phase-2"
      },
      {
        "phase": 3,
        "text": "Reconocer el aviso de anillo",
        "belowHp": 0.15,
        "mechanicId": "phase-ring"
      }
    ],
    "status": "intent-only",
    "requiresAuthority": true
  }
]

static func describe(zone_id: String) -> Dictionary:
	var guardian := Ecology.guardian(zone_id)
	for row in DATA:
		if row.zoneId==zone_id and guardian.get("creatureId","")==row.bossId:
			return row.duplicate(true)
	return {}

## Only the phase confirmed by A; does not infer HP or advance a clock.
static func phase_intent(zone_id: String,boss_id: String,confirmed_phase: int) -> Dictionary:
	var row := describe(zone_id)
	if row.is_empty() or row.bossId!=boss_id or confirmed_phase<0 or confirmed_phase>3:
		return {}
	return row.phaseIntents[confirmed_phase].duplicate(true)

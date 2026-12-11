extends RefCounted
## Design-only fictional creature animation and cadence labels; not an AI controller.
const DATA := {
  "goblin": {
    "locomotion": "scurry",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 650,
    "cadence": "burst"
  },
  "wolf": {
    "locomotion": "lope",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 900,
    "cadence": "pursuit"
  },
  "spider": {
    "locomotion": "crawl",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 850,
    "cadence": "stalk"
  },
  "archer": {
    "locomotion": "stride",
    "minDistance": 5,
    "maxDistance": 8,
    "recoveryMs": 1100,
    "cadence": "aim"
  },
  "treant": {
    "locomotion": "heavy-step",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 1600,
    "cadence": "anchor"
  },
  "wolfdark": {
    "locomotion": "lope",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 1200,
    "cadence": "pursuit"
  },
  "cultist": {
    "locomotion": "stride",
    "minDistance": 4,
    "maxDistance": 7,
    "recoveryMs": 1800,
    "cadence": "support"
  },
  "skeleton": {
    "locomotion": "stride",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 950,
    "cadence": "advance"
  },
  "bat": {
    "locomotion": "hover-grounded",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 700,
    "cadence": "burst"
  },
  "mage": {
    "locomotion": "stride",
    "minDistance": 6,
    "maxDistance": 9,
    "recoveryMs": 1600,
    "cadence": "cast"
  },
  "ogre": {
    "locomotion": "heavy-step",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 1900,
    "cadence": "anchor"
  },
  "scorp": {
    "locomotion": "crawl",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 1100,
    "cadence": "stalk"
  },
  "ghoul": {
    "locomotion": "lurch",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 1050,
    "cadence": "advance"
  },
  "archerS": {
    "locomotion": "stride",
    "minDistance": 5,
    "maxDistance": 9,
    "recoveryMs": 1300,
    "cadence": "aim"
  },
  "ghost": {
    "locomotion": "hover-grounded",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 1150,
    "cadence": "drift"
  },
  "golem": {
    "locomotion": "heavy-step",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 2100,
    "cadence": "anchor"
  },
  "frostwolf": {
    "locomotion": "lope",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 1000,
    "cadence": "pursuit"
  },
  "wraith": {
    "locomotion": "hover-grounded",
    "minDistance": 5,
    "maxDistance": 8,
    "recoveryMs": 1450,
    "cadence": "cast"
  },
  "knight": {
    "locomotion": "guarded-step",
    "minDistance": 1,
    "maxDistance": 3,
    "recoveryMs": 1500,
    "cadence": "advance"
  },
  "imp": {
    "locomotion": "hop-grounded",
    "minDistance": 4,
    "maxDistance": 7,
    "recoveryMs": 850,
    "cadence": "aim"
  },
  "lavaImp": {
    "locomotion": "hop-grounded",
    "minDistance": 5,
    "maxDistance": 8,
    "recoveryMs": 1400,
    "cadence": "cast"
  },
  "slime": {
    "locomotion": "ooze",
    "minDistance": 1,
    "maxDistance": 2,
    "recoveryMs": 1250,
    "cadence": "stalk"
  }
}

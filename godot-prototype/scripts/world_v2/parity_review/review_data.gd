extends RefCounted
const DATA := {
  "version": "edran-world-parity-review-1",
  "sourceB": "36398aa52e11d42ebb4a2a9970f4ba2e85e12f76",
  "baseB": "2531e4e7017dbdcc996c8a3f246b8e51e4569f66",
  "targetA": "74e02b7220154195b3a0aef1ddf30b36b8fd63b9",
  "cReference": "d48ed29c2e25a94fb000b03f5e340114c465ed22",
  "cBlob": "870447fce1497334a4f45fe1c948ffe7bbd26d35",
  "htmlReference": "968ce8afcd63efc4d6c9b0a8ed2050b0ec9cc0d2",
  "htmlBlob": "e76871c836366856b1da3abcd14ac91c05e95deb",
  "entries": [
    {
      "block": 63,
      "pr": 271,
      "head": "beacdfdd86f81c734b6aa5c0fd52b8451a49fef3",
      "base": "2531e4e7017dbdcc996c8a3f246b8e51e4569f66",
      "files": 6,
      "additions": 832,
      "state": "open",
      "merged": false
    },
    {
      "block": 64,
      "pr": 273,
      "head": "70214a9546385a25a2c7fd6e214b9cdae64e310d",
      "base": "beacdfdd86f81c734b6aa5c0fd52b8451a49fef3",
      "files": 6,
      "additions": 436,
      "state": "open",
      "merged": false
    },
    {
      "block": 66,
      "pr": 274,
      "head": "5536b6050fa217738c331a0433d9e8f05faea689",
      "base": "70214a9546385a25a2c7fd6e214b9cdae64e310d",
      "files": 6,
      "additions": 823,
      "state": "open",
      "merged": false
    },
    {
      "block": 67,
      "pr": 276,
      "head": "d0615d511b6086614b706935785c1d7ecbe99312",
      "base": "5536b6050fa217738c331a0433d9e8f05faea689",
      "files": 5,
      "additions": 176,
      "state": "open",
      "merged": false
    },
    {
      "block": 68,
      "pr": 277,
      "head": "b6a0ae7a61d049cf77e2bd81616381e3d8520937",
      "base": "d0615d511b6086614b706935785c1d7ecbe99312",
      "files": 5,
      "additions": 215,
      "state": "open",
      "merged": false
    },
    {
      "block": 69,
      "pr": 278,
      "head": "3a292fb0f12fdd7a7eace646d0faaa38a697fcb9",
      "base": "b6a0ae7a61d049cf77e2bd81616381e3d8520937",
      "files": 5,
      "additions": 190,
      "state": "open",
      "merged": false
    },
    {
      "block": 70,
      "pr": 279,
      "head": "d6b6e2c5972084528bfbe9ef2af900a73314bbc3",
      "base": "3a292fb0f12fdd7a7eace646d0faaa38a697fcb9",
      "files": 5,
      "additions": 201,
      "state": "open",
      "merged": false
    },
    {
      "block": 71,
      "pr": 280,
      "head": "a5319e0e62a80143ac365c3973550e642f53aaa3",
      "base": "d6b6e2c5972084528bfbe9ef2af900a73314bbc3",
      "files": 6,
      "additions": 122,
      "state": "open",
      "merged": false
    },
    {
      "block": 72,
      "pr": 281,
      "head": "f3b0d3f35dfef6787bd99eab198dcd0b81dfe477",
      "base": "a5319e0e62a80143ac365c3973550e642f53aaa3",
      "files": 6,
      "additions": 143,
      "state": "open",
      "merged": false
    },
    {
      "block": 73,
      "pr": 282,
      "head": "36398aa52e11d42ebb4a2a9970f4ba2e85e12f76",
      "base": "f3b0d3f35dfef6787bd99eab198dcd0b81dfe477",
      "files": 5,
      "additions": 114,
      "state": "open",
      "merged": false
    }
  ],
  "gaps": [
    {
      "id": "graph",
      "priority": 0,
      "sourceLine": 1326,
      "cMatrix": "Mapa de sesión y piedras de viaje",
      "aStatus": "legacy_graph",
      "bBlocks": [
        66,
        73
      ],
      "next": [
        75,
        76,
        77,
        78,
        79,
        80,
        81,
        95
      ],
      "risk": "Legacy graph and candidate graph differ; explicit arrival and return authority; preserve receipts."
    },
    {
      "id": "population",
      "priority": 0,
      "sourceLine": 1290,
      "cMatrix": "Hordas y composición por facción",
      "aStatus": "legacy_population_active",
      "bBlocks": [
        67,
        70,
        73
      ],
      "next": [
        75,
        82,
        83,
        84,
        85
      ],
      "risk": "Do not run Population.compose over V2 packs; density and empty route evidence require comparison."
    },
    {
      "id": "events",
      "priority": 0,
      "sourceLine": 637,
      "cMatrix": "Campamentos, reliquias y defensa",
      "aStatus": "four_roaming_types_plus_site_systems",
      "bBlocks": [
        63,
        69
      ],
      "next": [
        87,
        88,
        99
      ],
      "risk": "A #275 contains roaming event types and separate site systems; do not conflate eight legacy types with pilot families or duplicate receipt authority."
    },
    {
      "id": "guardians",
      "priority": 1,
      "sourceLine": 1946,
      "cMatrix": "IA, escudos, líderes e invocadores",
      "aStatus": "partial_runtime",
      "bBlocks": [
        68
      ],
      "next": [
        86,
        98
      ],
      "risk": "A owns phase/HP and summon ledger; candidate slots only."
    },
    {
      "id": "secret_crypt",
      "priority": 1,
      "sourceLine": 1953,
      "cMatrix": "Secretos, acertijos y criptas con llave",
      "aStatus": "candidate_not_activated",
      "bBlocks": [
        64,
        71
      ],
      "next": [
        89,
        90,
        92
      ],
      "risk": "Legacy c/m/r and key guardian differ from s/l candidate; no claim of parity or key mechanic."
    },
    {
      "id": "goblin_realm",
      "priority": 1,
      "sourceLine": 2214,
      "cMatrix": "Duende, portal y reino temporal",
      "aStatus": "candidate_not_activated",
      "bBlocks": [
        72
      ],
      "next": [
        89,
        99
      ],
      "risk": "Candidate secret approach is not legacy timed realm; portal lifecycle remains A."
    },
    {
      "id": "terrain",
      "priority": 1,
      "sourceLine": 2100,
      "cMatrix": "Ríos, puentes y caminos",
      "aStatus": "candidate_not_activated",
      "bBlocks": [
        70,
        73
      ],
      "next": [
        82,
        96
      ],
      "risk": "Semantic terrain labels and flat grids do not demonstrate river barriers or bridges."
    },
    {
      "id": "dungeons",
      "priority": 1,
      "sourceLine": 1207,
      "cMatrix": "Mazmorra interminable y guardianes periódicos",
      "aStatus": "legacy_dungeon_partial",
      "bBlocks": [
        71
      ],
      "next": [
        89,
        90,
        91,
        92
      ],
      "risk": "Themed detours are not new topology or endless progression."
    },
    {
      "id": "endgame",
      "priority": 1,
      "sourceLine": 263,
      "cMatrix": "Contratos, fisuras normales y mayores",
      "aStatus": "legacy_rules_partial",
      "bBlocks": [
        66
      ],
      "next": [
        97,
        100,
        101,
        102
      ],
      "risk": "No new payment, timers, unlock or rewards; end-to-end runtime test required."
    },
    {
      "id": "qa",
      "priority": 0,
      "sourceLine": 1435,
      "cMatrix": "Rendimiento en grupos numerosos",
      "aStatus": "no_B_engine_evidence",
      "bBlocks": [
        66,
        70,
        73
      ],
      "next": [
        103,
        104,
        105,
        106
      ],
      "risk": "A and C historical runs do not validate B's GDScript; no FPS or engine claims."
    }
  ],
  "conditionalBlocked": [
    65
  ]
}

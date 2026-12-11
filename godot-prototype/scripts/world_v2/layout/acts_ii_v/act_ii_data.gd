extends RefCounted
## Explicit Act II sector plans, not rotations of forest.
const DATA := {
  "f1": {
    "size": [
      112,
      76
    ],
    "style": "ash-dune-oases",
    "rooms": [
      [
        18,
        38,
        28,
        30
      ],
      [
        45,
        17,
        24,
        22
      ],
      [
        46,
        57,
        30,
        24
      ],
      [
        78,
        25,
        28,
        30
      ],
      [
        94,
        57,
        28,
        24
      ],
      [
        76,
        53,
        18,
        18
      ]
    ],
    "links": [
      [
        0,
        1
      ],
      [
        0,
        2
      ],
      [
        1,
        3
      ],
      [
        2,
        5
      ],
      [
        3,
        4
      ],
      [
        5,
        4
      ],
      [
        3,
        5
      ]
    ],
    "names": [
      "Oasis del oeste",
      "Duna del vigía",
      "Cuenca de las caravanas",
      "Arcos del sol",
      "Pozo oriental",
      "Paso de los espejos"
    ],
    "density": 180,
    "gateRooms": {
      "c1": 0,
      "f0": 1,
      "f2": 2,
      "h1": 3,
      "hub/act-1": 4,
      "r1": 5
    }
  },
  "c1": {
    "size": [
      92,
      80
    ],
    "style": "ash-forked-canyon",
    "rooms": [
      [
        15,
        40,
        22,
        24
      ],
      [
        35,
        40,
        20,
        18
      ],
      [
        53,
        16,
        24,
        20
      ],
      [
        53,
        64,
        24,
        22
      ],
      [
        76,
        24,
        22,
        24
      ],
      [
        76,
        56,
        22,
        24
      ]
    ],
    "links": [
      [
        0,
        1
      ],
      [
        1,
        2
      ],
      [
        1,
        3
      ],
      [
        2,
        4
      ],
      [
        3,
        5
      ],
      [
        4,
        5
      ]
    ],
    "names": [
      "Boca del eco",
      "Garganta",
      "Cornisa norte",
      "Cauce profundo",
      "Arco quebrado",
      "Mirador del salitre"
    ],
    "density": 150,
    "gateRooms": {
      "f1": 0,
      "m1": 1
    }
  },
  "h1": {
    "size": [
      90,
      70
    ],
    "style": "ash-caravan-courtyards",
    "rooms": [
      [
        16,
        35,
        22,
        26
      ],
      [
        43,
        15,
        24,
        20
      ],
      [
        43,
        35,
        28,
        20
      ],
      [
        43,
        55,
        24,
        20
      ],
      [
        72,
        18,
        24,
        24
      ],
      [
        72,
        52,
        24,
        24
      ]
    ],
    "links": [
      [
        0,
        2
      ],
      [
        2,
        1
      ],
      [
        2,
        3
      ],
      [
        1,
        4
      ],
      [
        3,
        5
      ],
      [
        4,
        5
      ],
      [
        2,
        4
      ]
    ],
    "names": [
      "Zaguán",
      "Patio de las tiendas",
      "Mercado central",
      "Establos",
      "Patio lunar",
      "Almacenes"
    ],
    "density": 145,
    "gateRooms": {
      "f1": 0,
      "r1": 1
    }
  },
  "r1": {
    "size": [
      104,
      76
    ],
    "style": "ash-aqueduct-crossings",
    "rooms": [
      [
        16,
        20,
        22,
        24
      ],
      [
        16,
        56,
        22,
        24
      ],
      [
        50,
        20,
        26,
        18
      ],
      [
        50,
        56,
        26,
        18
      ],
      [
        84,
        20,
        24,
        24
      ],
      [
        84,
        56,
        24,
        24
      ],
      [
        50,
        38,
        18,
        16
      ]
    ],
    "links": [
      [
        0,
        2
      ],
      [
        2,
        4
      ],
      [
        1,
        3
      ],
      [
        3,
        5
      ],
      [
        2,
        6
      ],
      [
        6,
        3
      ],
      [
        0,
        1
      ],
      [
        4,
        5
      ]
    ],
    "names": [
      "Pilar occidental",
      "Aljibe bajo",
      "Canal alto",
      "Canal seco",
      "Torre del agua",
      "Depósito este",
      "Cruce central"
    ],
    "density": 150,
    "gateRooms": {
      "f1": 0,
      "h1": 1,
      "s1": 2
    }
  },
  "m1": {
    "size": [
      90,
      82
    ],
    "style": "ash-salt-wells",
    "rooms": [
      [
        16,
        18,
        22,
        22
      ],
      [
        40,
        18,
        20,
        20
      ],
      [
        70,
        18,
        24,
        22
      ],
      [
        70,
        42,
        22,
        20
      ],
      [
        70,
        65,
        24,
        22
      ],
      [
        40,
        65,
        20,
        20
      ],
      [
        16,
        65,
        22,
        22
      ],
      [
        16,
        42,
        20,
        20
      ]
    ],
    "links": [
      [
        0,
        1
      ],
      [
        1,
        2
      ],
      [
        2,
        3
      ],
      [
        3,
        4
      ],
      [
        4,
        5
      ],
      [
        5,
        6
      ],
      [
        6,
        7
      ],
      [
        7,
        0
      ],
      [
        1,
        5
      ]
    ],
    "names": [
      "Boca de sal",
      "Veta clara",
      "Pozo norte",
      "Galería roja",
      "Pozo hondo",
      "Cámara de cristales",
      "Descanso minero",
      "Veta occidental"
    ],
    "density": 140,
    "gateRooms": {
      "c1": 0,
      "l1": 1
    }
  },
  "s1": {
    "size": [
      82,
      76
    ],
    "style": "ash-glass-archives",
    "rooms": [
      [
        15,
        38,
        22,
        24
      ],
      [
        37,
        16,
        20,
        22
      ],
      [
        37,
        38,
        20,
        20
      ],
      [
        37,
        60,
        20,
        22
      ],
      [
        63,
        16,
        24,
        22
      ],
      [
        63,
        38,
        24,
        20
      ],
      [
        63,
        60,
        24,
        22
      ]
    ],
    "links": [
      [
        0,
        2
      ],
      [
        2,
        1
      ],
      [
        2,
        3
      ],
      [
        2,
        5
      ],
      [
        1,
        4
      ],
      [
        3,
        6
      ],
      [
        4,
        5
      ],
      [
        5,
        6
      ]
    ],
    "names": [
      "Vestíbulo",
      "Archivo de mapas",
      "Sala de lectura",
      "Depósito",
      "Escribas",
      "Sala de vidrio",
      "Cámara sellada"
    ],
    "density": 140,
    "gateRooms": {
      "l1": 0,
      "r1": 1
    }
  },
  "l1": {
    "size": [
      92,
      88
    ],
    "style": "ash-split-sun-necropolis",
    "rooms": [
      [
        46,
        14,
        28,
        20
      ],
      [
        46,
        36,
        24,
        20
      ],
      [
        18,
        36,
        24,
        22
      ],
      [
        74,
        36,
        24,
        22
      ],
      [
        18,
        64,
        24,
        24
      ],
      [
        74,
        64,
        24,
        24
      ],
      [
        46,
        70,
        30,
        28
      ]
    ],
    "links": [
      [
        0,
        1
      ],
      [
        1,
        2
      ],
      [
        1,
        3
      ],
      [
        2,
        4
      ],
      [
        3,
        5
      ],
      [
        4,
        6
      ],
      [
        5,
        6
      ],
      [
        1,
        6
      ]
    ],
    "names": [
      "Calzada solar",
      "Atrio funerario",
      "Tumbas del alba",
      "Tumbas del ocaso",
      "Osario oeste",
      "Osario este",
      "Cámara del sol partido"
    ],
    "density": 145,
    "gateRooms": {
      "m1": 0,
      "s1": 1
    }
  }
}

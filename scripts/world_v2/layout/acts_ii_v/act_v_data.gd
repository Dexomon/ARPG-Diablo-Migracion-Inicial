extends RefCounted
## Abyss authored candidate; islands linked by flat corridors, not functional portals.
const DATA := {
  "f4": {
    "size": [
      132,
      104
    ],
    "style": "abyss-fragment-islands",
    "rooms": [
      [
        16,
        52,
        24,
        28
      ],
      [
        43,
        17,
        26,
        24
      ],
      [
        43,
        83,
        26,
        28
      ],
      [
        70,
        52,
        30,
        28
      ],
      [
        101,
        17,
        28,
        24
      ],
      [
        101,
        83,
        28,
        28
      ],
      [
        116,
        52,
        24,
        26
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
        3
      ],
      [
        3,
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
      ]
    ],
    "names": [
      "Umbral del fragmento",
      "Isla del eco",
      "Isla de la memoria",
      "Nexo de los cuatro",
      "Fragmento del alba",
      "Fragmento del ocaso",
      "Isla del retorno"
    ],
    "density": 190,
    "gateRooms": {
      "f3": 0,
      "hub/act-4": 1,
      "r4": 2
    }
  },
  "c4": {
    "size": [
      112,
      104
    ],
    "style": "abyss-radial-labyrinth",
    "rooms": [
      [
        56,
        52,
        24,
        24
      ],
      [
        56,
        15,
        26,
        22
      ],
      [
        20,
        28,
        26,
        24
      ],
      [
        20,
        76,
        26,
        24
      ],
      [
        56,
        89,
        26,
        22
      ],
      [
        92,
        76,
        26,
        24
      ],
      [
        92,
        28,
        26,
        24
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
        0,
        3
      ],
      [
        0,
        4
      ],
      [
        0,
        5
      ],
      [
        0,
        6
      ],
      [
        1,
        2
      ],
      [
        3,
        4
      ],
      [
        5,
        6
      ]
    ],
    "names": [
      "Cámara radial",
      "Umbral de sombra",
      "Galería del eco",
      "Galería del silencio",
      "Hito del retorno",
      "Galería del olvido",
      "Galería de luz"
    ],
    "density": 155,
    "gateRooms": {
      "m4": 0,
      "r4": 1
    }
  },
  "h4": {
    "size": [
      106,
      90
    ],
    "style": "abyss-broken-pact",
    "rooms": [
      [
        16,
        45,
        24,
        28
      ],
      [
        40,
        17,
        24,
        24
      ],
      [
        40,
        73,
        24,
        24
      ],
      [
        68,
        45,
        28,
        24
      ],
      [
        88,
        17,
        24,
        24
      ],
      [
        88,
        73,
        24,
        24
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
        3
      ],
      [
        3,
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
      "Pórtico del pacto",
      "Patio del testigo",
      "Patio del escriba",
      "Altar quebrado",
      "Atrio de las promesas",
      "Atrio del retorno"
    ],
    "density": 150,
    "gateRooms": {
      "l4": 0,
      "r4": 1,
      "s4": 2
    }
  },
  "r4": {
    "size": [
      134,
      94
    ],
    "style": "abyss-obsidian-archipelago",
    "rooms": [
      [
        17,
        18,
        24,
        24
      ],
      [
        17,
        75,
        24,
        24
      ],
      [
        46,
        45,
        28,
        24
      ],
      [
        78,
        17,
        26,
        24
      ],
      [
        78,
        75,
        26,
        24
      ],
      [
        108,
        45,
        30,
        28
      ]
    ],
    "links": [
      [
        0,
        2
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
      ],
      [
        0,
        1
      ]
    ],
    "names": [
      "Isla de las astillas",
      "Isla del vidrio negro",
      "Paso de los reflejos",
      "Isla de la ceniza fría",
      "Isla de la piedra negra",
      "Archipiélago interior"
    ],
    "density": 160,
    "gateRooms": {
      "c4": 0,
      "f4": 1,
      "h4": 2
    }
  },
  "m4": {
    "size": [
      108,
      100
    ],
    "style": "abyss-veins",
    "rooms": [
      [
        15,
        50,
        24,
        24
      ],
      [
        39,
        21,
        24,
        24
      ],
      [
        39,
        79,
        24,
        24
      ],
      [
        64,
        34,
        24,
        22
      ],
      [
        64,
        66,
        24,
        22
      ],
      [
        91,
        16,
        24,
        22
      ],
      [
        91,
        50,
        24,
        24
      ],
      [
        91,
        84,
        24,
        22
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
        4
      ],
      [
        3,
        4
      ],
      [
        3,
        5
      ],
      [
        3,
        6
      ],
      [
        4,
        6
      ],
      [
        4,
        7
      ],
      [
        6,
        7
      ]
    ],
    "names": [
      "Boca del vacío",
      "Vena de obsidiana",
      "Vena de ceniza",
      "Cámara del pulso",
      "Cámara del eco",
      "Núcleo superior",
      "Núcleo central",
      "Núcleo inferior"
    ],
    "density": 165,
    "gateRooms": {
      "c4": 0,
      "s4": 1
    }
  },
  "s4": {
    "size": [
      100,
      112
    ],
    "style": "abyss-titan-memory",
    "rooms": [
      [
        50,
        16,
        26,
        22
      ],
      [
        22,
        39,
        26,
        24
      ],
      [
        78,
        39,
        26,
        24
      ],
      [
        50,
        62,
        28,
        24
      ],
      [
        22,
        86,
        26,
        24
      ],
      [
        78,
        86,
        26,
        24
      ],
      [
        50,
        96,
        28,
        24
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
        3
      ],
      [
        3,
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
        2
      ]
    ],
    "names": [
      "Monolito del origen",
      "Memoria de la tierra",
      "Memoria del cielo",
      "Cámara de la visión",
      "Memoria de los pactos",
      "Memoria del silencio",
      "Memoria de los titanes"
    ],
    "density": 150,
    "gateRooms": {
      "h4": 0,
      "l4": 1,
      "m4": 2
    }
  },
  "l4": {
    "size": [
      126,
      110
    ],
    "style": "abyss-throne-convergence",
    "rooms": [
      [
        18,
        55,
        26,
        28
      ],
      [
        44,
        20,
        26,
        26
      ],
      [
        44,
        90,
        26,
        26
      ],
      [
        75,
        20,
        28,
        26
      ],
      [
        75,
        90,
        28,
        26
      ],
      [
        75,
        55,
        28,
        28
      ],
      [
        108,
        55,
        32,
        32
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
        5,
        6
      ],
      [
        3,
        6
      ],
      [
        4,
        6
      ]
    ],
    "names": [
      "Umbral de la ruptura",
      "Atrio del primer sello",
      "Atrio del último sello",
      "Galería del juramento",
      "Galería de la memoria",
      "Nexo final",
      "Trono de la Ruptura"
    ],
    "density": 160,
    "gateRooms": {
      "h4": 0,
      "s4": 1
    }
  }
}

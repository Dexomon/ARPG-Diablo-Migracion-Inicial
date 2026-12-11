extends RefCounted
## Authored citadel plans: street grid, industrial ring, crypt and palace.
const DATA := {
  "f3": {
    "size": [
      120,
      90
    ],
    "style": "citadel-urban-grid",
    "rooms": [
      [
        16,
        20,
        24,
        24
      ],
      [
        45,
        20,
        26,
        24
      ],
      [
        78,
        20,
        26,
        24
      ],
      [
        103,
        20,
        24,
        24
      ],
      [
        16,
        66,
        24,
        28
      ],
      [
        45,
        66,
        26,
        28
      ],
      [
        78,
        66,
        26,
        28
      ],
      [
        103,
        66,
        24,
        28
      ],
      [
        61,
        43,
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
        1,
        2
      ],
      [
        2,
        3
      ],
      [
        0,
        4
      ],
      [
        1,
        5
      ],
      [
        2,
        6
      ],
      [
        3,
        7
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
        1,
        8
      ],
      [
        6,
        8
      ]
    ],
    "names": [
      "Puerta de las cenizas",
      "Calle de los escribas",
      "Plaza del bronce",
      "Barrio del este",
      "Patio de los artesanos",
      "Calle de los exiliados",
      "Plaza del reloj",
      "Pórtico oriental",
      "Encrucijada de la guardia"
    ],
    "density": 180,
    "gateRooms": {
      "c3": 0,
      "f2": 1,
      "f4": 2,
      "h3": 3,
      "hub/act-3": 4
    }
  },
  "c3": {
    "size": [
      106,
      76
    ],
    "style": "citadel-cistern-locks",
    "rooms": [
      [
        15,
        38,
        22,
        28
      ],
      [
        37,
        18,
        22,
        22
      ],
      [
        37,
        58,
        22,
        22
      ],
      [
        61,
        18,
        22,
        22
      ],
      [
        61,
        58,
        22,
        22
      ],
      [
        87,
        38,
        28,
        28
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
        3,
        4
      ]
    ],
    "names": [
      "Boca de la cisterna",
      "Esclusa alta",
      "Esclusa baja",
      "Depósito norte",
      "Depósito sur",
      "Aljibe central"
    ],
    "density": 150,
    "gateRooms": {
      "f3": 0,
      "m3": 1,
      "s3": 2
    }
  },
  "h3": {
    "size": [
      102,
      88
    ],
    "style": "citadel-mask-market",
    "rooms": [
      [
        18,
        44,
        24,
        28
      ],
      [
        42,
        20,
        24,
        24
      ],
      [
        42,
        68,
        24,
        24
      ],
      [
        70,
        20,
        26,
        24
      ],
      [
        70,
        68,
        26,
        24
      ],
      [
        70,
        44,
        22,
        20
      ],
      [
        88,
        44,
        22,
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
        1,
        2
      ]
    ],
    "names": [
      "Entrada de los mercaderes",
      "Plaza de los tejidos",
      "Patio de las especias",
      "Galería de las máscaras",
      "Plaza de los músicos",
      "Intercambio central",
      "Pórtico de los gremios"
    ],
    "density": 145,
    "gateRooms": {
      "f3": 0,
      "m3": 1,
      "r3": 2
    }
  },
  "r3": {
    "size": [
      110,
      82
    ],
    "style": "citadel-sealed-archive",
    "rooms": [
      [
        16,
        41,
        24,
        26
      ],
      [
        43,
        17,
        26,
        22
      ],
      [
        43,
        41,
        24,
        20
      ],
      [
        43,
        65,
        26,
        22
      ],
      [
        78,
        17,
        28,
        22
      ],
      [
        78,
        65,
        28,
        22
      ],
      [
        94,
        41,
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
        6
      ],
      [
        5,
        6
      ],
      [
        2,
        6
      ]
    ],
    "names": [
      "Vestíbulo de los sellos",
      "Archivo de juramentos",
      "Patio de las letras",
      "Archivo de los nombres",
      "Galería de los pactos",
      "Depósito de crónicas",
      "Cámara del sello"
    ],
    "density": 155,
    "gateRooms": {
      "h3": 0,
      "l3": 1,
      "s3": 2
    }
  },
  "m3": {
    "size": [
      112,
      80
    ],
    "style": "citadel-industrial-foundry",
    "rooms": [
      [
        16,
        20,
        24,
        24
      ],
      [
        44,
        20,
        26,
        24
      ],
      [
        75,
        20,
        28,
        24
      ],
      [
        96,
        40,
        24,
        24
      ],
      [
        75,
        60,
        28,
        24
      ],
      [
        44,
        60,
        26,
        24
      ],
      [
        16,
        60,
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
        0
      ],
      [
        1,
        5
      ]
    ],
    "names": [
      "Patio del mineral",
      "Nave de moldes",
      "Horno norte",
      "Sala de enfriamiento",
      "Horno sur",
      "Nave de herramientas",
      "Almacén de escoria"
    ],
    "density": 155,
    "gateRooms": {
      "c3": 0,
      "h3": 1,
      "l3": 2
    }
  },
  "s3": {
    "size": [
      88,
      104
    ],
    "style": "citadel-cathedral-crypt",
    "rooms": [
      [
        44,
        16,
        24,
        24
      ],
      [
        44,
        40,
        24,
        22
      ],
      [
        18,
        40,
        24,
        22
      ],
      [
        70,
        40,
        24,
        22
      ],
      [
        18,
        72,
        24,
        26
      ],
      [
        70,
        72,
        24,
        26
      ],
      [
        44,
        88,
        26,
        22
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
      "Escalinata de la cripta",
      "Nave inferior",
      "Capilla occidental",
      "Capilla oriental",
      "Catacumbas del alba",
      "Catacumbas del ocaso",
      "Cámara de los nombres"
    ],
    "density": 140,
    "gateRooms": {
      "c3": 0,
      "l3": 1,
      "r3": 2
    }
  },
  "l3": {
    "size": [
      116,
      94
    ],
    "style": "citadel-empty-throne",
    "rooms": [
      [
        18,
        47,
        26,
        28
      ],
      [
        44,
        20,
        26,
        24
      ],
      [
        44,
        74,
        26,
        24
      ],
      [
        70,
        20,
        26,
        24
      ],
      [
        70,
        74,
        26,
        24
      ],
      [
        70,
        47,
        24,
        24
      ],
      [
        99,
        47,
        30,
        30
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
      "Atrio de la vigilia",
      "Salón de los estandartes",
      "Salón de las ofrendas",
      "Galería del consejo",
      "Galería de los reyes",
      "Antealtar",
      "Trono vacío"
    ],
    "density": 150,
    "gateRooms": {
      "m3": 0,
      "r3": 1,
      "s3": 2
    }
  }
}

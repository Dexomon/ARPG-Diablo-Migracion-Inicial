extends RefCounted
## Authored frost plans; all slopes and bridges are flat candidate geometry.
const DATA := {
  "f2": {
    "size": [
      116,
      82
    ],
    "style": "frost-mountain-trail",
    "rooms": [
      [
        16,
        63,
        24,
        26
      ],
      [
        38,
        53,
        20,
        22
      ],
      [
        57,
        36,
        26,
        22
      ],
      [
        82,
        17,
        24,
        22
      ],
      [
        98,
        40,
        26,
        24
      ],
      [
        81,
        64,
        24,
        22
      ],
      [
        42,
        18,
        22,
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
        3,
        4
      ],
      [
        4,
        5
      ],
      [
        5,
        1
      ],
      [
        2,
        6
      ],
      [
        6,
        3
      ]
    ],
    "names": [
      "Refugio de la cuerda",
      "Ladera del viento",
      "Paso de las agujas",
      "Mirador blanco",
      "Puente de la cornisa",
      "Valle resguardado",
      "Hito del deshielo"
    ],
    "density": 180,
    "gateRooms": {
      "f1": 0,
      "f3": 1,
      "hub/act-2": 2,
      "r2": 3
    }
  },
  "c2": {
    "size": [
      98,
      86
    ],
    "style": "frost-glacial-fissures",
    "rooms": [
      [
        15,
        43,
        22,
        28
      ],
      [
        39,
        18,
        22,
        22
      ],
      [
        39,
        65,
        22,
        24
      ],
      [
        63,
        43,
        22,
        24
      ],
      [
        83,
        18,
        22,
        22
      ],
      [
        83,
        65,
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
      "Boca azul",
      "Fisura de la aurora",
      "Galería de los murmullos",
      "Cámara del glaciar",
      "Pilar de hielo",
      "Salida del deshielo"
    ],
    "density": 150,
    "gateRooms": {
      "h2": 0,
      "m2": 1
    }
  },
  "h2": {
    "size": [
      100,
      78
    ],
    "style": "frost-fortress",
    "rooms": [
      [
        16,
        39,
        24,
        26
      ],
      [
        40,
        39,
        22,
        22
      ],
      [
        40,
        14,
        22,
        20
      ],
      [
        40,
        63,
        22,
        20
      ],
      [
        72,
        16,
        26,
        22
      ],
      [
        72,
        61,
        26,
        22
      ],
      [
        80,
        39,
        30,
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
      "Barbacana",
      "Patio de armas",
      "Torre de la vigía",
      "Cuartel de invierno",
      "Muralla norte",
      "Muralla sur",
      "Gran patio"
    ],
    "density": 145,
    "gateRooms": {
      "c2": 0,
      "r2": 1,
      "s2": 2
    }
  },
  "r2": {
    "size": [
      118,
      66
    ],
    "style": "frost-viaduct",
    "rooms": [
      [
        16,
        32,
        24,
        28
      ],
      [
        42,
        15,
        24,
        20
      ],
      [
        42,
        49,
        24,
        20
      ],
      [
        71,
        32,
        26,
        24
      ],
      [
        100,
        15,
        24,
        20
      ],
      [
        100,
        49,
        24,
        20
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
      "Estribo oeste",
      "Mirador del alba",
      "Refugio bajo",
      "Cruce de escarcha",
      "Estribo alto",
      "Estribo este"
    ],
    "density": 150,
    "gateRooms": {
      "f2": 0,
      "h2": 1
    }
  },
  "m2": {
    "size": [
      100,
      88
    ],
    "style": "frost-thermal-forge",
    "rooms": [
      [
        16,
        17,
        24,
        24
      ],
      [
        44,
        17,
        24,
        22
      ],
      [
        78,
        17,
        28,
        24
      ],
      [
        78,
        44,
        26,
        24
      ],
      [
        78,
        70,
        28,
        24
      ],
      [
        44,
        70,
        24,
        24
      ],
      [
        16,
        70,
        24,
        24
      ],
      [
        44,
        44,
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
        7
      ],
      [
        7,
        1
      ],
      [
        7,
        3
      ]
    ],
    "names": [
      "Boca mineral",
      "Veta del carbón",
      "Hornacina caliente",
      "Cámara de fuelles",
      "Forja antigua",
      "Reserva mineral",
      "Pozo de agua",
      "Cruce de rampas"
    ],
    "density": 155,
    "gateRooms": {
      "c2": 0,
      "l2": 1
    }
  },
  "s2": {
    "size": [
      86,
      90
    ],
    "style": "frost-observatory",
    "rooms": [
      [
        43,
        15,
        26,
        22
      ],
      [
        18,
        35,
        24,
        22
      ],
      [
        68,
        35,
        24,
        22
      ],
      [
        43,
        45,
        22,
        22
      ],
      [
        18,
        69,
        24,
        24
      ],
      [
        68,
        69,
        24,
        24
      ],
      [
        43,
        75,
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
        3
      ],
      [
        1,
        4
      ],
      [
        2,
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
        3,
        6
      ]
    ],
    "names": [
      "Escalinata",
      "Mirador lunar",
      "Mirador solar",
      "Rosa de los vientos",
      "Archivo austral",
      "Archivo boreal",
      "Cúpula"
    ],
    "density": 140,
    "gateRooms": {
      "h2": 0,
      "l2": 1
    }
  },
  "l2": {
    "size": [
      100,
      104
    ],
    "style": "frost-crystal-crown",
    "rooms": [
      [
        50,
        15,
        28,
        22
      ],
      [
        26,
        36,
        26,
        22
      ],
      [
        74,
        36,
        26,
        22
      ],
      [
        50,
        55,
        26,
        22
      ],
      [
        25,
        79,
        26,
        24
      ],
      [
        75,
        79,
        26,
        24
      ],
      [
        50,
        88,
        30,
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
      "Senda de cristal",
      "Escalón occidental",
      "Escalón oriental",
      "Atrio de las agujas",
      "Vigilia oeste",
      "Vigilia este",
      "Corona de cristal"
    ],
    "density": 150,
    "gateRooms": {
      "m2": 0,
      "s2": 1
    }
  }
}

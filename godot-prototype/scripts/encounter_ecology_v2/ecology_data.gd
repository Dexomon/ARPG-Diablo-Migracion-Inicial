extends RefCounted
# Catálogo propuesto, no assets, IA ni spawner.
const DATA := {
  "version": "edran-encounter-ecology-2-candidate",
  "families": {
    "goblin": {
      "familyKey": "goblin",
      "name": "Trasgo",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#77945B",
      "preferredGroup": "escaramuza",
      "habitat": "avanzadas y objetos abandonados",
      "formationRole": "hostigador",
      "groupBehavior": "grupos con vanguardia y reserva",
      "backlogId": "MOB-goblin-01",
      "status": "proposal"
    },
    "wolf": {
      "familyKey": "wolf",
      "name": "Lobo",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#948879",
      "preferredGroup": "manada",
      "habitat": "claros y corredores naturales",
      "formationRole": "perseguidor",
      "groupBehavior": "parejas y flancos",
      "backlogId": "MOB-wolf-01",
      "status": "proposal"
    },
    "spider": {
      "familyKey": "spider",
      "name": "Araña",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#705D54",
      "preferredGroup": "enjambre",
      "habitat": "rincones húmedos y entradas bajas",
      "formationRole": "acechador",
      "groupBehavior": "núcleos dispersos y laterales",
      "backlogId": "MOB-spider-01",
      "status": "proposal"
    },
    "archer": {
      "familyKey": "archer",
      "name": "Arquero hostil",
      "role": "ranged",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "tint": "#B9A385",
      "preferredGroup": "tiradores",
      "habitat": "miradores y claros amplios",
      "formationRole": "tirador",
      "groupBehavior": "segunda línea con cobertura",
      "backlogId": "MOB-archer-01",
      "status": "proposal"
    },
    "treant": {
      "familyKey": "treant",
      "name": "Ent corrupto",
      "role": "melee",
      "profiles": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "tint": "#4F805C",
      "preferredGroup": "guardia",
      "habitat": "claros de raíces y arbolado",
      "formationRole": "ancla",
      "groupBehavior": "núcleo con frente resistente",
      "backlogId": "MOB-treant-01",
      "status": "proposal"
    },
    "wolfdark": {
      "familyKey": "wolfdark",
      "name": "Huargo",
      "role": "melee",
      "profiles": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#65626D",
      "preferredGroup": "manada",
      "habitat": "umbrales y senderos densos",
      "formationRole": "perseguidor",
      "groupBehavior": "vanguardia y acompañantes rápidos",
      "backlogId": "MOB-wolfdark-01",
      "status": "proposal"
    },
    "cultist": {
      "familyKey": "cultist",
      "name": "Cultista hostil",
      "role": "support",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "support-signal",
      "tint": "#985E88",
      "preferredGroup": "apoyo",
      "habitat": "vestigios de culto",
      "formationRole": "apoyo",
      "groupBehavior": "centro protegido",
      "backlogId": "MOB-cultist-01",
      "status": "proposal"
    },
    "skeleton": {
      "familyKey": "skeleton",
      "name": "Esqueleto",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "skeleton",
      "patternId": "close-strike",
      "tint": "#D8D0BE",
      "preferredGroup": "guardia",
      "habitat": "criptas y ruinas",
      "formationRole": "vanguardia",
      "groupBehavior": "frentes con huecos entre grupos",
      "backlogId": "MOB-skeleton-01",
      "status": "proposal"
    },
    "bat": {
      "familyKey": "bat",
      "name": "Murciélago",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#8B789E",
      "preferredGroup": "enjambre",
      "habitat": "cavernas y techos abiertos",
      "formationRole": "hostigador",
      "groupBehavior": "pequeños racimos con salida",
      "backlogId": "MOB-bat-01",
      "status": "proposal"
    },
    "mage": {
      "familyKey": "mage",
      "name": "Mago hostil",
      "role": "ranged",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "ground-ring",
      "tint": "#8E99C8",
      "preferredGroup": "tiradores",
      "habitat": "ruinas y estancias amplias",
      "formationRole": "tirador",
      "groupBehavior": "segunda línea y aliados de frente",
      "backlogId": "MOB-mage-01",
      "status": "proposal"
    },
    "ogre": {
      "familyKey": "ogre",
      "name": "Ogro",
      "role": "melee",
      "profiles": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "tint": "#AB8565",
      "preferredGroup": "guardia",
      "habitat": "patios y áreas anchas",
      "formationRole": "ancla",
      "groupBehavior": "núcleo pesado y acompañantes dispersos",
      "backlogId": "MOB-ogre-01",
      "status": "proposal"
    },
    "scorp": {
      "familyKey": "scorp",
      "name": "Escorpión",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#BF8B55",
      "preferredGroup": "enjambre",
      "habitat": "arenales y galerías secas",
      "formationRole": "acechador",
      "groupBehavior": "grupos bajos entre zonas de paso",
      "backlogId": "MOB-scorp-01",
      "status": "proposal"
    },
    "ghoul": {
      "familyKey": "ghoul",
      "name": "Gúl",
      "role": "melee",
      "profiles": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#82986F",
      "preferredGroup": "escaramuza",
      "habitat": "restos de asentamientos y criptas",
      "formationRole": "vanguardia",
      "groupBehavior": "avance escalonado",
      "backlogId": "MOB-ghoul-01",
      "status": "proposal"
    },
    "archerS": {
      "familyKey": "archerS",
      "name": "Esqueleto arquero",
      "role": "ranged",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "tint": "#B9B8C7",
      "preferredGroup": "tiradores",
      "habitat": "nichos abiertos y patios",
      "formationRole": "tirador",
      "groupBehavior": "línea posterior separada",
      "backlogId": "MOB-archerS-01",
      "status": "proposal"
    },
    "ghost": {
      "familyKey": "ghost",
      "name": "Fantasma",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#9DC6CA",
      "preferredGroup": "escaramuza",
      "habitat": "lugares abandonados y umbrales",
      "formationRole": "hostigador",
      "groupBehavior": "grupos dispersos",
      "backlogId": "MOB-ghost-01",
      "status": "proposal"
    },
    "golem": {
      "familyKey": "golem",
      "name": "Gólem",
      "role": "melee",
      "profiles": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "tint": "#8898A0",
      "preferredGroup": "guardia",
      "habitat": "canteras y cámaras monumentales",
      "formationRole": "ancla",
      "groupBehavior": "núcleo con espacio alrededor",
      "backlogId": "MOB-golem-01",
      "status": "proposal"
    },
    "frostwolf": {
      "familyKey": "frostwolf",
      "name": "Lobo de hielo",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#B2D1E7",
      "preferredGroup": "manada",
      "habitat": "pasos helados y claros",
      "formationRole": "perseguidor",
      "groupBehavior": "parejas escalonadas",
      "backlogId": "MOB-frostwolf-01",
      "status": "proposal"
    },
    "wraith": {
      "familyKey": "wraith",
      "name": "Espectro",
      "role": "ranged",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "tint": "#9792CF",
      "preferredGroup": "tiradores",
      "habitat": "ruinas y lugares de memoria",
      "formationRole": "tirador",
      "groupBehavior": "apoyos a distancia",
      "backlogId": "MOB-wraith-01",
      "status": "proposal"
    },
    "knight": {
      "familyKey": "knight",
      "name": "Caballero caído",
      "role": "melee",
      "profiles": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "tint": "#959DA9",
      "preferredGroup": "guardia",
      "habitat": "patios y salones abandonados",
      "formationRole": "vanguardia",
      "groupBehavior": "frente organizado y reserva",
      "backlogId": "MOB-knight-01",
      "status": "proposal"
    },
    "imp": {
      "familyKey": "imp",
      "name": "Diablillo",
      "role": "ranged",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "tint": "#C47769",
      "preferredGroup": "tiradores",
      "habitat": "umbrales y patios",
      "formationRole": "tirador",
      "groupBehavior": "pequeños equipos junto a melee",
      "backlogId": "MOB-imp-01",
      "status": "proposal"
    },
    "lavaImp": {
      "familyKey": "lavaImp",
      "name": "Diablillo de lava",
      "role": "ranged",
      "profiles": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "ground-ring",
      "tint": "#D08A55",
      "preferredGroup": "tiradores",
      "habitat": "basalto y cámaras minerales",
      "formationRole": "tirador",
      "groupBehavior": "segunda línea con espacios libres",
      "backlogId": "MOB-lavaImp-01",
      "status": "proposal"
    },
    "slime": {
      "familyKey": "slime",
      "name": "Masa viscosa",
      "role": "melee",
      "profiles": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "tint": "#7AA98E",
      "preferredGroup": "enjambre",
      "habitat": "zonas húmedas y depresiones",
      "formationRole": "acechador",
      "groupBehavior": "racimos fuera de corredores",
      "backlogId": "MOB-slime-01",
      "status": "proposal"
    }
  },
  "variants": {
    "ecology/forest/goblin/local": {
      "id": "ecology/forest/goblin/local",
      "creatureId": "forest-goblin",
      "familyKey": "goblin",
      "biome": "forest",
      "actIndex": 0,
      "name": "Trasgo de los senderos",
      "habitat": "claros de raíces y refugios; avanzadas y objetos abandonados",
      "groupBehavior": "grupos con vanguardia y reserva; intercalar pausas junto a senderos",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/wolf/local": {
      "id": "ecology/forest/wolf/local",
      "creatureId": "forest-wolf",
      "familyKey": "wolf",
      "biome": "forest",
      "actIndex": 0,
      "name": "Lobo de los senderos",
      "habitat": "claros de raíces y refugios; claros y corredores naturales",
      "groupBehavior": "parejas y flancos; intercalar pausas junto a senderos",
      "formationRole": "perseguidor",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/spider/local": {
      "id": "ecology/forest/spider/local",
      "creatureId": "forest-spider",
      "familyKey": "spider",
      "biome": "forest",
      "actIndex": 0,
      "name": "Araña de los senderos",
      "habitat": "claros de raíces y refugios; rincones húmedos y entradas bajas",
      "groupBehavior": "núcleos dispersos y laterales; intercalar pausas junto a senderos",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/archer/local": {
      "id": "ecology/forest/archer/local",
      "creatureId": "forest-archer",
      "familyKey": "archer",
      "biome": "forest",
      "actIndex": 0,
      "name": "Arquero hostil de los senderos",
      "habitat": "claros de raíces y refugios; miradores y claros amplios",
      "groupBehavior": "segunda línea con cobertura; intercalar pausas junto a senderos",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/forest/treant/local": {
      "id": "ecology/forest/treant/local",
      "creatureId": "forest-treant",
      "familyKey": "treant",
      "biome": "forest",
      "actIndex": 0,
      "name": "Ent corrupto de los senderos",
      "habitat": "claros de raíces y refugios; claros de raíces y arbolado",
      "groupBehavior": "núcleo con frente resistente; intercalar pausas junto a senderos",
      "formationRole": "ancla",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/forest/wolfdark/local": {
      "id": "ecology/forest/wolfdark/local",
      "creatureId": "forest-wolfdark",
      "familyKey": "wolfdark",
      "biome": "forest",
      "actIndex": 0,
      "name": "Huargo de los senderos",
      "habitat": "claros de raíces y refugios; umbrales y senderos densos",
      "groupBehavior": "vanguardia y acompañantes rápidos; intercalar pausas junto a senderos",
      "formationRole": "perseguidor",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/cultist/local": {
      "id": "ecology/forest/cultist/local",
      "creatureId": "forest-cultist",
      "familyKey": "cultist",
      "biome": "forest",
      "actIndex": 0,
      "name": "Cultista hostil de los senderos",
      "habitat": "claros de raíces y refugios; vestigios de culto",
      "groupBehavior": "centro protegido; intercalar pausas junto a senderos",
      "formationRole": "apoyo",
      "role": "support",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "support-signal",
      "status": "proposal"
    },
    "ecology/forest/bat/local": {
      "id": "ecology/forest/bat/local",
      "creatureId": "forest-bat",
      "familyKey": "bat",
      "biome": "forest",
      "actIndex": 0,
      "name": "Murciélago de los senderos",
      "habitat": "claros de raíces y refugios; cavernas y techos abiertos",
      "groupBehavior": "pequeños racimos con salida; intercalar pausas junto a senderos",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/slime/local": {
      "id": "ecology/forest/slime/local",
      "creatureId": "forest-slime",
      "familyKey": "slime",
      "biome": "forest",
      "actIndex": 0,
      "name": "Masa viscosa de los senderos",
      "habitat": "claros de raíces y refugios; zonas húmedas y depresiones",
      "groupBehavior": "racimos fuera de corredores; intercalar pausas junto a senderos",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/skeleton/local": {
      "id": "ecology/forest/skeleton/local",
      "creatureId": "forest-skeleton",
      "familyKey": "skeleton",
      "biome": "forest",
      "actIndex": 0,
      "name": "Esqueleto de los senderos",
      "habitat": "claros de raíces y refugios; criptas y ruinas",
      "groupBehavior": "frentes con huecos entre grupos; intercalar pausas junto a senderos",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente"
      ],
      "modelKey": "skeleton",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/scorp/local": {
      "id": "ecology/forest/scorp/local",
      "creatureId": "forest-scorp",
      "familyKey": "scorp",
      "biome": "forest",
      "actIndex": 0,
      "name": "Escorpión de los senderos",
      "habitat": "claros de raíces y refugios; arenales y galerías secas",
      "groupBehavior": "grupos bajos entre zonas de paso; intercalar pausas junto a senderos",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/ghoul/local": {
      "id": "ecology/forest/ghoul/local",
      "creatureId": "forest-ghoul",
      "familyKey": "ghoul",
      "biome": "forest",
      "actIndex": 0,
      "name": "Gúl de los senderos",
      "habitat": "claros de raíces y refugios; restos de asentamientos y criptas",
      "groupBehavior": "avance escalonado; intercalar pausas junto a senderos",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/ghost/local": {
      "id": "ecology/forest/ghost/local",
      "creatureId": "forest-ghost",
      "familyKey": "ghost",
      "biome": "forest",
      "actIndex": 0,
      "name": "Fantasma de los senderos",
      "habitat": "claros de raíces y refugios; lugares abandonados y umbrales",
      "groupBehavior": "grupos dispersos; intercalar pausas junto a senderos",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/forest/imp/local": {
      "id": "ecology/forest/imp/local",
      "creatureId": "forest-imp",
      "familyKey": "imp",
      "biome": "forest",
      "actIndex": 0,
      "name": "Diablillo de los senderos",
      "habitat": "claros de raíces y refugios; umbrales y patios",
      "groupBehavior": "pequeños equipos junto a melee; intercalar pausas junto a senderos",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/forest/wraith/local": {
      "id": "ecology/forest/wraith/local",
      "creatureId": "forest-wraith",
      "familyKey": "wraith",
      "biome": "forest",
      "actIndex": 0,
      "name": "Espectro de los senderos",
      "habitat": "claros de raíces y refugios; ruinas y lugares de memoria",
      "groupBehavior": "apoyos a distancia; intercalar pausas junto a senderos",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/ash/skeleton/local": {
      "id": "ecology/ash/skeleton/local",
      "creatureId": "ash-skeleton",
      "familyKey": "skeleton",
      "biome": "ash",
      "actIndex": 1,
      "name": "Esqueleto del polvo",
      "habitat": "canales secos, patios y dunas; criptas y ruinas",
      "groupBehavior": "frentes con huecos entre grupos; separar grupos por refugios del viento",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "skeleton",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/bat/local": {
      "id": "ecology/ash/bat/local",
      "creatureId": "ash-bat",
      "familyKey": "bat",
      "biome": "ash",
      "actIndex": 1,
      "name": "Murciélago del polvo",
      "habitat": "canales secos, patios y dunas; cavernas y techos abiertos",
      "groupBehavior": "pequeños racimos con salida; separar grupos por refugios del viento",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/mage/local": {
      "id": "ecology/ash/mage/local",
      "creatureId": "ash-mage",
      "familyKey": "mage",
      "biome": "ash",
      "actIndex": 1,
      "name": "Mago hostil del polvo",
      "habitat": "canales secos, patios y dunas; ruinas y estancias amplias",
      "groupBehavior": "segunda línea y aliados de frente; separar grupos por refugios del viento",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "ground-ring",
      "status": "proposal"
    },
    "ecology/ash/ogre/local": {
      "id": "ecology/ash/ogre/local",
      "creatureId": "ash-ogre",
      "familyKey": "ogre",
      "biome": "ash",
      "actIndex": 1,
      "name": "Ogro del polvo",
      "habitat": "canales secos, patios y dunas; patios y áreas anchas",
      "groupBehavior": "núcleo pesado y acompañantes dispersos; separar grupos por refugios del viento",
      "formationRole": "ancla",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/ash/scorp/local": {
      "id": "ecology/ash/scorp/local",
      "creatureId": "ash-scorp",
      "familyKey": "scorp",
      "biome": "ash",
      "actIndex": 1,
      "name": "Escorpión del polvo",
      "habitat": "canales secos, patios y dunas; arenales y galerías secas",
      "groupBehavior": "grupos bajos entre zonas de paso; separar grupos por refugios del viento",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/ghoul/local": {
      "id": "ecology/ash/ghoul/local",
      "creatureId": "ash-ghoul",
      "familyKey": "ghoul",
      "biome": "ash",
      "actIndex": 1,
      "name": "Gúl del polvo",
      "habitat": "canales secos, patios y dunas; restos de asentamientos y criptas",
      "groupBehavior": "avance escalonado; separar grupos por refugios del viento",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/archerS/local": {
      "id": "ecology/ash/archerS/local",
      "creatureId": "ash-archerS",
      "familyKey": "archerS",
      "biome": "ash",
      "actIndex": 1,
      "name": "Esqueleto arquero del polvo",
      "habitat": "canales secos, patios y dunas; nichos abiertos y patios",
      "groupBehavior": "línea posterior separada; separar grupos por refugios del viento",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/ash/spider/local": {
      "id": "ecology/ash/spider/local",
      "creatureId": "ash-spider",
      "familyKey": "spider",
      "biome": "ash",
      "actIndex": 1,
      "name": "Araña del polvo",
      "habitat": "canales secos, patios y dunas; rincones húmedos y entradas bajas",
      "groupBehavior": "núcleos dispersos y laterales; separar grupos por refugios del viento",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/slime/local": {
      "id": "ecology/ash/slime/local",
      "creatureId": "ash-slime",
      "familyKey": "slime",
      "biome": "ash",
      "actIndex": 1,
      "name": "Masa viscosa del polvo",
      "habitat": "canales secos, patios y dunas; zonas húmedas y depresiones",
      "groupBehavior": "racimos fuera de corredores; separar grupos por refugios del viento",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/ghost/local": {
      "id": "ecology/ash/ghost/local",
      "creatureId": "ash-ghost",
      "familyKey": "ghost",
      "biome": "ash",
      "actIndex": 1,
      "name": "Fantasma del polvo",
      "habitat": "canales secos, patios y dunas; lugares abandonados y umbrales",
      "groupBehavior": "grupos dispersos; separar grupos por refugios del viento",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/imp/local": {
      "id": "ecology/ash/imp/local",
      "creatureId": "ash-imp",
      "familyKey": "imp",
      "biome": "ash",
      "actIndex": 1,
      "name": "Diablillo del polvo",
      "habitat": "canales secos, patios y dunas; umbrales y patios",
      "groupBehavior": "pequeños equipos junto a melee; separar grupos por refugios del viento",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/ash/goblin/local": {
      "id": "ecology/ash/goblin/local",
      "creatureId": "ash-goblin",
      "familyKey": "goblin",
      "biome": "ash",
      "actIndex": 1,
      "name": "Trasgo del polvo",
      "habitat": "canales secos, patios y dunas; avanzadas y objetos abandonados",
      "groupBehavior": "grupos con vanguardia y reserva; separar grupos por refugios del viento",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/ash/wraith/local": {
      "id": "ecology/ash/wraith/local",
      "creatureId": "ash-wraith",
      "familyKey": "wraith",
      "biome": "ash",
      "actIndex": 1,
      "name": "Espectro del polvo",
      "habitat": "canales secos, patios y dunas; ruinas y lugares de memoria",
      "groupBehavior": "apoyos a distancia; separar grupos por refugios del viento",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/ash/cultist/local": {
      "id": "ecology/ash/cultist/local",
      "creatureId": "ash-cultist",
      "familyKey": "cultist",
      "biome": "ash",
      "actIndex": 1,
      "name": "Cultista hostil del polvo",
      "habitat": "canales secos, patios y dunas; vestigios de culto",
      "groupBehavior": "centro protegido; separar grupos por refugios del viento",
      "formationRole": "apoyo",
      "role": "support",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "support-signal",
      "status": "proposal"
    },
    "ecology/frost/ghost/local": {
      "id": "ecology/frost/ghost/local",
      "creatureId": "frost-ghost",
      "familyKey": "ghost",
      "biome": "frost",
      "actIndex": 2,
      "name": "Fantasma del paso helado",
      "habitat": "miradores, túneles y refugios; lugares abandonados y umbrales",
      "groupBehavior": "grupos dispersos; dejar libre el paso estrecho",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/golem/local": {
      "id": "ecology/frost/golem/local",
      "creatureId": "frost-golem",
      "familyKey": "golem",
      "biome": "frost",
      "actIndex": 2,
      "name": "Gólem del paso helado",
      "habitat": "miradores, túneles y refugios; canteras y cámaras monumentales",
      "groupBehavior": "núcleo con espacio alrededor; dejar libre el paso estrecho",
      "formationRole": "ancla",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/frost/archer/local": {
      "id": "ecology/frost/archer/local",
      "creatureId": "frost-archer",
      "familyKey": "archer",
      "biome": "frost",
      "actIndex": 2,
      "name": "Arquero hostil del paso helado",
      "habitat": "miradores, túneles y refugios; miradores y claros amplios",
      "groupBehavior": "segunda línea con cobertura; dejar libre el paso estrecho",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/frost/wolf/local": {
      "id": "ecology/frost/wolf/local",
      "creatureId": "frost-wolf",
      "familyKey": "wolf",
      "biome": "frost",
      "actIndex": 2,
      "name": "Lobo del paso helado",
      "habitat": "miradores, túneles y refugios; claros y corredores naturales",
      "groupBehavior": "parejas y flancos; dejar libre el paso estrecho",
      "formationRole": "perseguidor",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/frostwolf/local": {
      "id": "ecology/frost/frostwolf/local",
      "creatureId": "frost-frostwolf",
      "familyKey": "frostwolf",
      "biome": "frost",
      "actIndex": 2,
      "name": "Lobo de hielo del paso helado",
      "habitat": "miradores, túneles y refugios; pasos helados y claros",
      "groupBehavior": "parejas escalonadas; dejar libre el paso estrecho",
      "formationRole": "perseguidor",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/wraith/local": {
      "id": "ecology/frost/wraith/local",
      "creatureId": "frost-wraith",
      "familyKey": "wraith",
      "biome": "frost",
      "actIndex": 2,
      "name": "Espectro del paso helado",
      "habitat": "miradores, túneles y refugios; ruinas y lugares de memoria",
      "groupBehavior": "apoyos a distancia; dejar libre el paso estrecho",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/frost/archerS/local": {
      "id": "ecology/frost/archerS/local",
      "creatureId": "frost-archerS",
      "familyKey": "archerS",
      "biome": "frost",
      "actIndex": 2,
      "name": "Esqueleto arquero del paso helado",
      "habitat": "miradores, túneles y refugios; nichos abiertos y patios",
      "groupBehavior": "línea posterior separada; dejar libre el paso estrecho",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/frost/spider/local": {
      "id": "ecology/frost/spider/local",
      "creatureId": "frost-spider",
      "familyKey": "spider",
      "biome": "frost",
      "actIndex": 2,
      "name": "Araña del paso helado",
      "habitat": "miradores, túneles y refugios; rincones húmedos y entradas bajas",
      "groupBehavior": "núcleos dispersos y laterales; dejar libre el paso estrecho",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/bat/local": {
      "id": "ecology/frost/bat/local",
      "creatureId": "frost-bat",
      "familyKey": "bat",
      "biome": "frost",
      "actIndex": 2,
      "name": "Murciélago del paso helado",
      "habitat": "miradores, túneles y refugios; cavernas y techos abiertos",
      "groupBehavior": "pequeños racimos con salida; dejar libre el paso estrecho",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/slime/local": {
      "id": "ecology/frost/slime/local",
      "creatureId": "frost-slime",
      "familyKey": "slime",
      "biome": "frost",
      "actIndex": 2,
      "name": "Masa viscosa del paso helado",
      "habitat": "miradores, túneles y refugios; zonas húmedas y depresiones",
      "groupBehavior": "racimos fuera de corredores; dejar libre el paso estrecho",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/skeleton/local": {
      "id": "ecology/frost/skeleton/local",
      "creatureId": "frost-skeleton",
      "familyKey": "skeleton",
      "biome": "frost",
      "actIndex": 2,
      "name": "Esqueleto del paso helado",
      "habitat": "miradores, túneles y refugios; criptas y ruinas",
      "groupBehavior": "frentes con huecos entre grupos; dejar libre el paso estrecho",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "skeleton",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/scorp/local": {
      "id": "ecology/frost/scorp/local",
      "creatureId": "frost-scorp",
      "familyKey": "scorp",
      "biome": "frost",
      "actIndex": 2,
      "name": "Escorpión del paso helado",
      "habitat": "miradores, túneles y refugios; arenales y galerías secas",
      "groupBehavior": "grupos bajos entre zonas de paso; dejar libre el paso estrecho",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/ghoul/local": {
      "id": "ecology/frost/ghoul/local",
      "creatureId": "frost-ghoul",
      "familyKey": "ghoul",
      "biome": "frost",
      "actIndex": 2,
      "name": "Gúl del paso helado",
      "habitat": "miradores, túneles y refugios; restos de asentamientos y criptas",
      "groupBehavior": "avance escalonado; dejar libre el paso estrecho",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/imp/local": {
      "id": "ecology/frost/imp/local",
      "creatureId": "frost-imp",
      "familyKey": "imp",
      "biome": "frost",
      "actIndex": 2,
      "name": "Diablillo del paso helado",
      "habitat": "miradores, túneles y refugios; umbrales y patios",
      "groupBehavior": "pequeños equipos junto a melee; dejar libre el paso estrecho",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/frost/goblin/local": {
      "id": "ecology/frost/goblin/local",
      "creatureId": "frost-goblin",
      "familyKey": "goblin",
      "biome": "frost",
      "actIndex": 2,
      "name": "Trasgo del paso helado",
      "habitat": "miradores, túneles y refugios; avanzadas y objetos abandonados",
      "groupBehavior": "grupos con vanguardia y reserva; dejar libre el paso estrecho",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/frost/cultist/local": {
      "id": "ecology/frost/cultist/local",
      "creatureId": "frost-cultist",
      "familyKey": "cultist",
      "biome": "frost",
      "actIndex": 2,
      "name": "Cultista hostil del paso helado",
      "habitat": "miradores, túneles y refugios; vestigios de culto",
      "groupBehavior": "centro protegido; dejar libre el paso estrecho",
      "formationRole": "apoyo",
      "role": "support",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "support-signal",
      "status": "proposal"
    },
    "ecology/citadel/skeleton/local": {
      "id": "ecology/citadel/skeleton/local",
      "creatureId": "citadel-skeleton",
      "familyKey": "skeleton",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Esqueleto de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; criptas y ruinas",
      "groupBehavior": "frentes con huecos entre grupos; usar patios como área de encuentro",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "skeleton",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/golem/local": {
      "id": "ecology/citadel/golem/local",
      "creatureId": "citadel-golem",
      "familyKey": "golem",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Gólem de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; canteras y cámaras monumentales",
      "groupBehavior": "núcleo con espacio alrededor; usar patios como área de encuentro",
      "formationRole": "ancla",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/citadel/mage/local": {
      "id": "ecology/citadel/mage/local",
      "creatureId": "citadel-mage",
      "familyKey": "mage",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Mago hostil de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; ruinas y estancias amplias",
      "groupBehavior": "segunda línea y aliados de frente; usar patios como área de encuentro",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "ground-ring",
      "status": "proposal"
    },
    "ecology/citadel/ghost/local": {
      "id": "ecology/citadel/ghost/local",
      "creatureId": "citadel-ghost",
      "familyKey": "ghost",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Fantasma de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; lugares abandonados y umbrales",
      "groupBehavior": "grupos dispersos; usar patios como área de encuentro",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/knight/local": {
      "id": "ecology/citadel/knight/local",
      "creatureId": "citadel-knight",
      "familyKey": "knight",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Caballero caído de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; patios y salones abandonados",
      "groupBehavior": "frente organizado y reserva; usar patios como área de encuentro",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/citadel/cultist/local": {
      "id": "ecology/citadel/cultist/local",
      "creatureId": "citadel-cultist",
      "familyKey": "cultist",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Cultista hostil de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; vestigios de culto",
      "groupBehavior": "centro protegido; usar patios como área de encuentro",
      "formationRole": "apoyo",
      "role": "support",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "support-signal",
      "status": "proposal"
    },
    "ecology/citadel/ghoul/local": {
      "id": "ecology/citadel/ghoul/local",
      "creatureId": "citadel-ghoul",
      "familyKey": "ghoul",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Gúl de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; restos de asentamientos y criptas",
      "groupBehavior": "avance escalonado; usar patios como área de encuentro",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/spider/local": {
      "id": "ecology/citadel/spider/local",
      "creatureId": "citadel-spider",
      "familyKey": "spider",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Araña de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; rincones húmedos y entradas bajas",
      "groupBehavior": "núcleos dispersos y laterales; usar patios como área de encuentro",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/bat/local": {
      "id": "ecology/citadel/bat/local",
      "creatureId": "citadel-bat",
      "familyKey": "bat",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Murciélago de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; cavernas y techos abiertos",
      "groupBehavior": "pequeños racimos con salida; usar patios como área de encuentro",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/slime/local": {
      "id": "ecology/citadel/slime/local",
      "creatureId": "citadel-slime",
      "familyKey": "slime",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Masa viscosa de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; zonas húmedas y depresiones",
      "groupBehavior": "racimos fuera de corredores; usar patios como área de encuentro",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/scorp/local": {
      "id": "ecology/citadel/scorp/local",
      "creatureId": "citadel-scorp",
      "familyKey": "scorp",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Escorpión de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; arenales y galerías secas",
      "groupBehavior": "grupos bajos entre zonas de paso; usar patios como área de encuentro",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/imp/local": {
      "id": "ecology/citadel/imp/local",
      "creatureId": "citadel-imp",
      "familyKey": "imp",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Diablillo de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; umbrales y patios",
      "groupBehavior": "pequeños equipos junto a melee; usar patios como área de encuentro",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/citadel/goblin/local": {
      "id": "ecology/citadel/goblin/local",
      "creatureId": "citadel-goblin",
      "familyKey": "goblin",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Trasgo de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; avanzadas y objetos abandonados",
      "groupBehavior": "grupos con vanguardia y reserva; usar patios como área de encuentro",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/citadel/wraith/local": {
      "id": "ecology/citadel/wraith/local",
      "creatureId": "citadel-wraith",
      "familyKey": "wraith",
      "biome": "citadel",
      "actIndex": 3,
      "name": "Espectro de los distritos",
      "habitat": "plazas, naves y ruinas urbanas; ruinas y lugares de memoria",
      "groupBehavior": "apoyos a distancia; usar patios como área de encuentro",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/abyss/imp/local": {
      "id": "ecology/abyss/imp/local",
      "creatureId": "abyss-imp",
      "familyKey": "imp",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Diablillo del umbral",
      "habitat": "plataformas y cámaras minerales; umbrales y patios",
      "groupBehavior": "pequeños equipos junto a melee; reservar accesos entre plataformas",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/abyss/ogre/local": {
      "id": "ecology/abyss/ogre/local",
      "creatureId": "abyss-ogre",
      "familyKey": "ogre",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Ogro del umbral",
      "habitat": "plataformas y cámaras minerales; patios y áreas anchas",
      "groupBehavior": "núcleo pesado y acompañantes dispersos; reservar accesos entre plataformas",
      "formationRole": "ancla",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/abyss/bat/local": {
      "id": "ecology/abyss/bat/local",
      "creatureId": "abyss-bat",
      "familyKey": "bat",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Murciélago del umbral",
      "habitat": "plataformas y cámaras minerales; cavernas y techos abiertos",
      "groupBehavior": "pequeños racimos con salida; reservar accesos entre plataformas",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/mage/local": {
      "id": "ecology/abyss/mage/local",
      "creatureId": "abyss-mage",
      "familyKey": "mage",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Mago hostil del umbral",
      "habitat": "plataformas y cámaras minerales; ruinas y estancias amplias",
      "groupBehavior": "segunda línea y aliados de frente; reservar accesos entre plataformas",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "ground-ring",
      "status": "proposal"
    },
    "ecology/abyss/lavaImp/local": {
      "id": "ecology/abyss/lavaImp/local",
      "creatureId": "abyss-lavaImp",
      "familyKey": "lavaImp",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Diablillo de lava del umbral",
      "habitat": "plataformas y cámaras minerales; basalto y cámaras minerales",
      "groupBehavior": "segunda línea con espacios libres; reservar accesos entre plataformas",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "ground-ring",
      "status": "proposal"
    },
    "ecology/abyss/knight/local": {
      "id": "ecology/abyss/knight/local",
      "creatureId": "abyss-knight",
      "familyKey": "knight",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Caballero caído del umbral",
      "habitat": "plataformas y cámaras minerales; patios y salones abandonados",
      "groupBehavior": "frente organizado y reserva; reservar accesos entre plataformas",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "wide-sweep",
      "status": "proposal"
    },
    "ecology/abyss/wraith/local": {
      "id": "ecology/abyss/wraith/local",
      "creatureId": "abyss-wraith",
      "familyKey": "wraith",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Espectro del umbral",
      "habitat": "plataformas y cámaras minerales; ruinas y lugares de memoria",
      "groupBehavior": "apoyos a distancia; reservar accesos entre plataformas",
      "formationRole": "tirador",
      "role": "ranged",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "aimed-line",
      "status": "proposal"
    },
    "ecology/abyss/spider/local": {
      "id": "ecology/abyss/spider/local",
      "creatureId": "abyss-spider",
      "familyKey": "spider",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Araña del umbral",
      "habitat": "plataformas y cámaras minerales; rincones húmedos y entradas bajas",
      "groupBehavior": "núcleos dispersos y laterales; reservar accesos entre plataformas",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/slime/local": {
      "id": "ecology/abyss/slime/local",
      "creatureId": "abyss-slime",
      "familyKey": "slime",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Masa viscosa del umbral",
      "habitat": "plataformas y cámaras minerales; zonas húmedas y depresiones",
      "groupBehavior": "racimos fuera de corredores; reservar accesos entre plataformas",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/skeleton/local": {
      "id": "ecology/abyss/skeleton/local",
      "creatureId": "abyss-skeleton",
      "familyKey": "skeleton",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Esqueleto del umbral",
      "habitat": "plataformas y cámaras minerales; criptas y ruinas",
      "groupBehavior": "frentes con huecos entre grupos; reservar accesos entre plataformas",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "skeleton",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/scorp/local": {
      "id": "ecology/abyss/scorp/local",
      "creatureId": "abyss-scorp",
      "familyKey": "scorp",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Escorpión del umbral",
      "habitat": "plataformas y cámaras minerales; arenales y galerías secas",
      "groupBehavior": "grupos bajos entre zonas de paso; reservar accesos entre plataformas",
      "formationRole": "acechador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/ghoul/local": {
      "id": "ecology/abyss/ghoul/local",
      "creatureId": "abyss-ghoul",
      "familyKey": "ghoul",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Gúl del umbral",
      "habitat": "plataformas y cámaras minerales; restos de asentamientos y criptas",
      "groupBehavior": "avance escalonado; reservar accesos entre plataformas",
      "formationRole": "vanguardia",
      "role": "melee",
      "archetypes": [
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/ghost/local": {
      "id": "ecology/abyss/ghost/local",
      "creatureId": "abyss-ghost",
      "familyKey": "ghost",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Fantasma del umbral",
      "habitat": "plataformas y cámaras minerales; lugares abandonados y umbrales",
      "groupBehavior": "grupos dispersos; reservar accesos entre plataformas",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/goblin/local": {
      "id": "ecology/abyss/goblin/local",
      "creatureId": "abyss-goblin",
      "familyKey": "goblin",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Trasgo del umbral",
      "habitat": "plataformas y cámaras minerales; avanzadas y objetos abandonados",
      "groupBehavior": "grupos con vanguardia y reserva; reservar accesos entre plataformas",
      "formationRole": "hostigador",
      "role": "melee",
      "archetypes": [
        "frágil",
        "normal",
        "resistente",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "close-strike",
      "status": "proposal"
    },
    "ecology/abyss/cultist/local": {
      "id": "ecology/abyss/cultist/local",
      "creatureId": "abyss-cultist",
      "familyKey": "cultist",
      "biome": "abyss",
      "actIndex": 4,
      "name": "Cultista hostil del umbral",
      "habitat": "plataformas y cámaras minerales; vestigios de culto",
      "groupBehavior": "centro protegido; reservar accesos entre plataformas",
      "formationRole": "apoyo",
      "role": "support",
      "archetypes": [
        "frágil",
        "normal",
        "élite"
      ],
      "modelKey": "placeholder",
      "patternId": "support-signal",
      "status": "proposal"
    }
  },
  "bosses": [
    {
      "creatureId": "forest-rey-esqueleto",
      "name": "Rey Esqueleto",
      "role": "support",
      "modelKey": "skeleton_king",
      "patternId": "support-signal",
      "archetypes": [
        "jefe"
      ],
      "zoneId": "l0",
      "status": "legacy"
    },
    {
      "creatureId": "ash-matriarca-arana",
      "name": "Matriarca Araña",
      "role": "ranged",
      "modelKey": "placeholder",
      "patternId": "guardian-wave",
      "archetypes": [
        "jefe"
      ],
      "zoneId": "l1",
      "status": "legacy"
    },
    {
      "creatureId": "frost-coloso-magma",
      "name": "Coloso de Magma",
      "role": "ranged",
      "modelKey": "placeholder",
      "patternId": "guardian-ring",
      "archetypes": [
        "jefe"
      ],
      "zoneId": "l2",
      "status": "legacy"
    },
    {
      "creatureId": "citadel-senor-vacio",
      "name": "Señor del Vacío",
      "role": "ranged",
      "modelKey": "placeholder",
      "patternId": "guardian-ring",
      "archetypes": [
        "jefe"
      ],
      "zoneId": "l3",
      "status": "legacy"
    },
    {
      "creatureId": "abyss-dragon-ancestral",
      "name": "Dragón Ancestral",
      "role": "ranged",
      "modelKey": "placeholder",
      "patternId": "guardian-wave",
      "archetypes": [
        "jefe"
      ],
      "zoneId": "l4",
      "status": "legacy"
    }
  ],
  "templates": {
    "mixed": {
      "name": "Encuentro mixto",
      "preferredGroups": [
        "escaramuza",
        "apoyo"
      ],
      "preferredRoles": [
        "melee",
        "ranged",
        "support"
      ]
    },
    "pack": {
      "name": "Manada",
      "preferredGroups": [
        "manada"
      ],
      "preferredRoles": [
        "melee"
      ]
    },
    "swarm": {
      "name": "Enjambre",
      "preferredGroups": [
        "enjambre"
      ],
      "preferredRoles": [
        "melee"
      ]
    },
    "ranged": {
      "name": "Tiradores",
      "preferredGroups": [
        "tiradores",
        "apoyo"
      ],
      "preferredRoles": [
        "ranged",
        "support"
      ]
    },
    "guard": {
      "name": "Guardia",
      "preferredGroups": [
        "guardia",
        "apoyo"
      ],
      "preferredRoles": [
        "melee",
        "support"
      ]
    },
    "elite": {
      "name": "Escolta de élite",
      "preferredGroups": [
        "guardia",
        "tiradores"
      ],
      "preferredRoles": [
        "melee",
        "ranged"
      ]
    }
  },
  "field": [
    [
      "goblin",
      "wolf",
      "spider",
      "archer",
      "treant",
      "wolfdark",
      "cultist"
    ],
    [
      "skeleton",
      "bat",
      "mage",
      "ogre",
      "scorp",
      "ghoul",
      "archerS"
    ],
    [
      "ghost",
      "golem",
      "archer",
      "wolf",
      "frostwolf",
      "wraith",
      "archerS"
    ],
    [
      "skeleton",
      "golem",
      "mage",
      "ghost",
      "knight",
      "cultist",
      "ghoul"
    ],
    [
      "imp",
      "ogre",
      "bat",
      "mage",
      "lavaImp",
      "knight",
      "wraith"
    ]
  ],
  "cave": [
    "spider",
    "bat",
    "slime",
    "skeleton",
    "scorp",
    "ghoul"
  ],
  "house": [
    "ghost",
    "skeleton",
    "imp",
    "goblin",
    "wraith",
    "cultist"
  ],
  "actProfiles": [
    [
      "frágil",
      "normal",
      "resistente"
    ],
    [
      "frágil",
      "normal",
      "élite"
    ],
    [
      "normal",
      "resistente",
      "élite"
    ],
    [
      "normal",
      "resistente",
      "élite"
    ],
    [
      "frágil",
      "normal",
      "resistente",
      "élite"
    ]
  ],
  "biomes": [
    "forest",
    "ash",
    "frost",
    "citadel",
    "abyss"
  ]
}

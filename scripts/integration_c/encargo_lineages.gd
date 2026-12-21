extends RefCounted
## Visual keys only. None of these looks grants abilities, hostility or player access.
## Scale is relative to the 1.79 m citizen. The surveyor uses a 3:1 rig.
const LOOKS := {
	"human": {"name":"Humanos","scale":1.0,"build":0,"skin":[],"hair":[]},
	"orvel": {"name":"Orvel","scale":0.87,"build":1,"skin":["aa7153","be8c67"],"hair":["472d23","754836"]},
	"lethari": {"name":"Lethari","scale":1.02,"build":2,"skin":["8d7898","c29992"],"hair":["394067","c7d7df"]},
	"sairen": {"name":"Sairen","scale":0.97,"build":0,"skin":["579c9c","6085a3"],"hair":["15465d","294c59"]},
	"khorai": {"name":"Khorai","scale":1.04,"build":1,"skin":["b86e46","905740"],"hair":["71362a","734829"]},
	"avarim": {"name":"Avarim","scale":0.94,"build":2,"skin":["c7b494","cc9165"],"hair":["326390","79453f"]},
	"nethren": {"name":"Nethren","scale":1.08,"build":1,"skin":["b38874","a57e7c"],"hair":["e2daca","b5cad5"]},
	"demares": {"name":"Demares","scale":1.01,"build":0,"skin":["74425f","655a86"],"hair":["c68147","405273"]},
	"gharok": {"name":"Gharok","scale":1.17,"build":1,"skin":["7e8e55","96705a"],"hair":["302c23","522f2a"]},
	"mavari": {"name":"Mavari","scale":0.95,"build":2,"skin":["cf8748","bba394"],"hair":["5c3728","524548"]},
	"drakhen": {"name":"Drakhen","scale":1.13,"build":1,"skin":["98443a","4b7989"],"hair":["56242a","263d54"]},
	"durgan": {"name":"Durgan","scale":0.67,"build":1,"skin":["b87e5b","ad724a"],"hair":["81361f","625046"]},
	"tharun": {"name":"Tharun","scale":3.0,"build":1,"skin":["ae7651","b47e5c"],"hair":["51392e","5c4136"]},
	"zareth": {"name":"Zareth","scale":1.02,"build":0,"skin":["559470","78a076"],"hair":["284e3b","3a6961"]},
	"grivak": {"name":"Grivak","scale":0.59,"build":2,"skin":["8aa45c","b49461"],"hair":["573126","393337"]},
	"vaelun": {"name":"Vaelun","scale":0.99,"build":2,"skin":["bc8059","9c6c53"],"hair":["654431","44302b"]},
	"kireth": {"name":"Kireth","scale":0.96,"build":2,"skin":["467c75","885879"],"hair":["172f36","3b3147"]},
	"elyndar": {"name":"Elyndar","scale":1.07,"build":0,"skin":["976846","745f3d"],"hair":["4b854a","769442"]}
}

## Short observations for the optional conversation panel. No bonuses or plot gates.
const NOTES := {
	"human": "Entre las granjas de Senda de Cal y los muelles de Bruma, las familias humanas conservan costumbres muy distintas.",
	"orvel": "Los Orvel son de constitución compacta. En las galerías de Tarn trabajan junto a cuadrillas de los valles.",
	"lethari": "Los Lethari distinguen formas con muy poca luz. En Alderoc, sus escuelas de escucha comparten el bosque con correos Avarim.",
	"sairen": "Los Sairen pueden bucear durante un tiempo. Las boyas del estuario marcan dónde volver a tomar aire.",
	"khorai": "Las placas de los Khorai los protegen del clima seco. El reparto del agua también decide el destino de sus caravanas.",
	"avarim": "Los Avarim mantienen el equilibrio en pasos de altura. Incluso los correos más expertos aseguran sus cuerdas.",
	"nethren": "Las prendas de las familias Nethren cambian con la estación. En los fiordos, los almacenes se preparan antes del hielo.",
	"demares": "Los Demares proceden de la Hondura. Algunos protegen a quienes cruzan las puertas y otros se oponen a su apertura.",
	"gharok": "En la asamblea de Ghar-Kalan los clanes Gharok discuten las tasas del agua junto a viajeros y comerciantes.",
	"mavari": "En Mavra del Ocaso, familias Mavari y Vaelun enlazan sus patios mediante balcones que dan al mercado nocturno.",
	"drakhen": "Los Drakhen de Arakh trabajan el esmalte y observan el cielo. Sus casas discrepan sobre las leyendas de los dragones.",
	"durgan": "En Durgal conviven talleres Durgan de bancos bajos y galerías altas para recibir a los vecinos de Tarn.",
	"tharun": "Los Tharun son mortales de gran estatura. La Carta de las Gradas reparte entre varias comunidades el mantenimiento de los puentes.",
	"zareth": "En Ssar-Keth hay barrios Zareth elevados sobre el delta. El nivel de los canales importa tanto como el de los diques.",
	"grivak": "Las cooperativas Grivak reclaman voz en los concejos. El derecho a guardar mercancía hizo historia en las Casas Menores.",
	"vaelun": "Hay Vaelun con y sin cornamenta. Sus comunidades atraviesan llanuras, bosques y ciudades.",
	"kireth": "Cada Kireth decide por cuenta propia. En los concejos del delta se oyen opiniones distintas sobre cada canal.",
	"elyndar": "Los Elyndar se desplazan con sus propias raíces. En Lúvara colaboran en la recuperación de suelos."
}

## Three named residents in dialogue order. The final array is the street pool.
## Immigrants, traders and guests are individual casting choices, not population rules.
const CAST := {
	"f0":["human","vaelun","lethari",["lethari","avarim","human","vaelun"]],
	"h0":["human","human","grivak",["human","human","human","human","orvel"]],
	"c0":["lethari","mavari","avarim",["lethari","avarim","lethari","avarim","mavari","vaelun"]],
	"r0":["human","sairen","kireth",["sairen","human","sairen","human","kireth","zareth"]],
	"m0":["elyndar","orvel","vaelun",["elyndar","elyndar","vaelun","mavari"]],
	"f1":["khorai","human","durgan",["khorai","human","lethari"]],
	"h1":["khorai","human","gharok",["khorai","gharok","human","grivak"]],
	"c1":["avarim","drakhen","avarim",["avarim","avarim","avarim","drakhen","human"]],
	"r1":["lethari","khorai","human",["khorai","human","lethari"]],
	"m1":["khorai","lethari","human",["khorai","lethari","khorai","lethari","human"]],
	"f2":["human","nethren","orvel",["nethren","orvel","human"]],
	"h2":["orvel","nethren","human",["orvel","nethren","orvel","nethren","human"]],
	"c2":["nethren","nethren","human",["nethren","nethren","nethren","nethren","human","durgan"]],
	"r2":["tharun","nethren","human",["human","durgan","nethren"]],
	"m2":["durgan","orvel","durgan",["durgan","durgan","durgan","orvel","human"]],
	"f3":["durgan","human","gharok",["human","orvel","lethari","sairen","durgan","gharok","mavari"]],
	"h3":["grivak","grivak","human",["grivak","grivak","human","gharok"]],
	"c3":["sairen","human","zareth",["sairen","lethari","human","sairen","lethari","zareth"]],
	"r3":["human","lethari","mavari",["human","lethari","orvel","grivak","mavari"]],
	"m3":["orvel","human","durgan",["orvel","orvel","durgan","human"]],
	"f4":["human","demares","lethari",["human","demares","lethari","vaelun"]],
	"h4":["human","demares","mavari",["demares","human","mavari","grivak"]],
	"c4":["demares","orvel","human",["demares","orvel","human","kireth"]],
	"r4":["sairen","human","avarim",["sairen","human","sairen","human","avarim"]],
	"m4":["durgan","demares","human",["demares","human","orvel","durgan"]]
}

static func local_key(zone: String, speaker: int, ordinal: int) -> String:
	var cast: Array = CAST[zone]
	if speaker>=0:
		return cast[speaker]
	var pool: Array = cast[3]
	return pool[(ordinal+zone.unicode_at(0))%pool.size()]

static func description(zone: String, speaker: int) -> String:
	return LOOKS[local_key(zone,speaker,0)].name

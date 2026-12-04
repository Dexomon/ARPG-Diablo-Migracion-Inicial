extends RefCounted

# Orden del catálogo y del muestreo de afijos en 007D.1.
const BASES := [
	{"id":"mandoble","name":"Mandoble Furia","slot":"arma","aps":0.9,"classes":["guerrero"]},
	{"id":"martillo","name":"Martillo Colosal","slot":"arma","aps":0.75,"classes":["guerrero"]},
	{"id":"hacha","name":"Hacha de Guerra","slot":"arma","aps":1.05,"classes":["guerrero","paladín"]},
	{"id":"maza","name":"Maza Sagrada","slot":"arma","aps":1,"classes":["paladín"]},
	{"id":"daga","name":"Daga","slot":"arma","aps":1.55,"classes":["cazador","asesino"]},
	{"id":"garras","name":"Garras del Asesino","slot":"arma","aps":1.6,"classes":["asesino"]},
	{"id":"nudillos","name":"Guantes de Monje","slot":"arma","aps":1.7,"classes":["monje"]},
	{"id":"arco","name":"Arco Rúnico","slot":"arma","aps":1.15,"classes":["cazador"]},
	{"id":"baculo","name":"Báculo","slot":"arma","aps":0.95,"classes":["arcanista","nigromante"]},
	{"id":"guadana","name":"Guadaña","slot":"arma","aps":0.9,"classes":["arcanista","nigromante"]},
	{"id":"varita","name":"Varita Arcana","slot":"arma","aps":1.35,"classes":["arcanista","nigromante"]},
	{"id":"casco","name":"Casco","slot":"casco","aps":null,"classes":["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]},
	{"id":"pecho","name":"Coraza","slot":"pecho","aps":null,"classes":["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]},
	{"id":"guantes","name":"Guantes","slot":"guantes","aps":null,"classes":["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]},
	{"id":"botas","name":"Botas","slot":"botas","aps":null,"classes":["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]},
	{"id":"anillo","name":"Anillo","slot":"anillo","aps":null,"classes":["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]},
	{"id":"amuleto","name":"Amuleto","slot":"amuleto","aps":null,"classes":["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]}
]
const AFFIXES := {
	"arma": ["str","dex","int","vit","additive","critExtra","attacksPerSecond"],
	"casco": ["str","dex","int","vit","armor","resistance","critChance"],
	"pecho": ["str","dex","int","vit","armor","resistance","health","reduction"],
	"guantes": ["str","dex","int","vit","armor","attacksPerSecond","critChance","critExtra"],
	"botas": ["str","dex","int","vit","armor","resistance","health"],
	"anillo": ["str","dex","int","vit","critChance","critExtra","additive","cooldown","resourceCost"],
	"amuleto": ["str","dex","int","vit","resistance","critChance","critExtra","additive","cooldown","resourceCost","reduction"]
}

extends RefCounted
## Face, hair/headwear, torso build, outer garment, lower garment, sleeve,
## leg, calf, footwear, accessory, height, complexion, hair, coat, trim, leggings.
## Authored colours follow the original portraits. Only ambient people use an RNG.
const FIXED := {
	"herrero":[1,0,1,1,2,1,1,1,1,6,1.05,"b58756","4b3530","777d83","cd6332","392c2e"],
	"armero":[0,8,1,2,3,2,2,2,2,7,1.01,"bc9672","393130","536674","803f39","3b3543"],
	"mercader":[4,4,1,3,1,0,1,1,3,1,0.99,"a67250","342b30","755c42","963c4b","354041"],
	"joyero":[3,6,2,0,5,3,0,0,3,0,0.93,"d2a27f","614a3e","4c6973","2d9d98","2e374a"],
	"tablon":[1,1,1,5,3,2,2,2,2,7,1.07,"bd956c","655346","705449","913b37","363747"],
	"cocinero":[0,7,1,1,2,1,1,0,0,1,0.97,"8e6148","342a26","986046","e0b054","353446"],
	"posadero":[2,2,1,0,2,3,1,1,0,1,1.0,"cf9e76","50332d","53664b","af7132","3e3235"],
	"mapa":[5,5,2,4,5,0,0,1,1,4,0.97,"c29b79","453b34","425d66","4a8879","283344"],
	"sacerdote":[4,9,0,6,4,3,0,3,0,3,1.01,"ad8365","9a9382","68536e","96557e","3b2946"],
	"training_keeper":[1,3,1,2,0,1,2,2,1,8,1.02,"a6785c","8c7864","466982","365576","362836"],
	"NPC-001":[2,3,0,5,3,2,2,2,2,0,1.04,"b78465","493138","526c72","326b84","253043"],
	"NPC-002":[0,8,1,1,0,2,1,2,1,6,1.0,"c69c76","59493b","60686e","bc803b","423830"],
	"NPC-003":[5,2,2,4,5,3,0,1,3,4,0.98,"a57553","33282a","496b6c","4aa69f","302943"],
	"NPC-004":[0,5,0,6,4,0,0,3,0,5,1.04,"d0a37d","50402e","554e70","49366d","24243d"],
	"NPC-005":[2,2,1,3,1,1,1,0,3,5,0.98,"b88d6f","3c2a22","6a7251","a6662c","49342e"],
	"NPC-006":[0,1,2,4,0,0,0,3,1,8,0.94,"a97554","513b2f","6a5547","923e35","40312b"],
	"NPC-007":[1,8,1,5,3,2,2,2,2,2,1.06,"c09674","46332e","5b626c","3b525c","383034"],
	"NPC-008":[5,3,0,0,0,1,1,3,0,7,1.0,"99755d","3c3032","45656a","619ba6","243644"],
	"NPC-020":[4,1,0,6,4,3,0,1,3,5,1.02,"cfab85","a99782","676477","733254","392938"],
	"NPC-021":[1,8,1,5,1,2,2,2,2,3,1.08,"916b54","302b31","565460","59232e","23242c"],
	"NPC-022":[2,1,1,1,2,1,2,1,1,6,1.0,"af8566","55352c","76604a","436659","372b24"],
	"NPC-023":[4,5,0,4,1,0,1,1,1,8,1.02,"c2a17f","685649","5c6b78","9ab3b5","34434c"]
}
const SKINS := ["d49e77","995d41","c88c61","794731","edc096","ad7853"]
const HAIR := ["3a2423","714431","b36938","29202a","c3a682","685a55"]
const COATS := ["367369","883f46","405580","a5713c","466676","834d70","737347","714437"]
const TRIMS := ["d2aa62","9f4b37","3b747d","d0b884","70873c","5878a3","623f68"]
const LEGGINGS := ["483442","3e454c","5e4337","30374b","464937"]
const BUILD := [1.0,1.14,.91]

static func resident(rng: RandomNumberGenerator) -> Array:
	return [rng.randi_range(0,5),rng.randi_range(0,6),rng.randi_range(0,2),
		[0,1,3,4][rng.randi_range(0,3)],[0,1,2,4,5][rng.randi_range(0,4)],
		[0,1,3][rng.randi_range(0,2)],rng.randi_range(0,1),[0,1,3][rng.randi_range(0,2)],
		[0,1,3][rng.randi_range(0,2)],[0,1,2,4,5,7,8,9][rng.randi_range(0,7)],
		rng.randf_range(.89,1.055),SKINS[rng.randi()%SKINS.size()],HAIR[rng.randi()%HAIR.size()],
		COATS[rng.randi()%COATS.size()],TRIMS[rng.randi()%TRIMS.size()],LEGGINGS[rng.randi()%LEGGINGS.size()]]

static func dyes(profile: Array) -> Array:
	return [profile[11],profile[12],profile[13],profile[15],profile[14],
		"543323","efbc63","f5e4bf","1e1721","843f37","555969","5ff1e0",
		"39252a","be8853","e2cfaa" if profile[1]==7 else "94462c","a7b6c0"]

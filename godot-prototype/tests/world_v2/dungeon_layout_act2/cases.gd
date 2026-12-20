extends RefCounted
## id, seed, difficulty, floor count, FNV32, guardian X/Y
const CASES := [
	["dungeon-variant/1/crypt", 0, 0, 252, 2453979165, 29, 8],
	["dungeon-variant/1/crypt", 42, 2, 270, 765067063, 34, 9],
	["dungeon-variant/1/crypt", 1337, 1, 263, 349243404, 32, 7],
	["dungeon-variant/1/crypt", 2026, 2, 240, 2764549095, 29, 6],
	["dungeon-variant/1/crypt", 4294967295, 3, 281, 4121080168, 31, 6],
	["dungeon-variant/1/ruins", 0, 0, 462, 572936460, 21, 32],
	["dungeon-variant/1/ruins", 42, 2, 502, 4122885910, 17, 35],
	["dungeon-variant/1/ruins", 1337, 1, 490, 3209757076, 17, 32],
	["dungeon-variant/1/ruins", 2026, 2, 470, 2392920690, 17, 35],
	["dungeon-variant/1/ruins", 4294967295, 3, 529, 1161771089, 20, 35],
	["dungeon-variant/1/caverns", 0, 0, 717, 3166762436, 40, 35],
	["dungeon-variant/1/caverns", 42, 2, 787, 1353815772, 34, 34],
	["dungeon-variant/1/caverns", 1337, 1, 744, 2125483151, 36, 37],
	["dungeon-variant/1/caverns", 2026, 2, 740, 1564962925, 32, 35],
	["dungeon-variant/1/caverns", 4294967295, 3, 868, 2901247897, 33, 38]
]

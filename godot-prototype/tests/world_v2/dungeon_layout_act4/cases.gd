extends RefCounted
## id, seed, difficulty, floor count, FNV32, guardian X/Y
const CASES := [
	["dungeon-variant/3/crypt", 0, 0, 265, 1393232996, 29, 8],
	["dungeon-variant/3/crypt", 42, 2, 268, 1508932507, 34, 9],
	["dungeon-variant/3/crypt", 1337, 1, 253, 969127372, 32, 7],
	["dungeon-variant/3/crypt", 2026, 2, 226, 3992738299, 29, 6],
	["dungeon-variant/3/crypt", 4294967295, 3, 275, 2274292074, 31, 6],
	["dungeon-variant/3/ruins", 0, 0, 474, 3336628288, 34, 32],
	["dungeon-variant/3/ruins", 42, 2, 504, 2035170976, 30, 35],
	["dungeon-variant/3/ruins", 1337, 1, 489, 498284971, 30, 32],
	["dungeon-variant/3/ruins", 2026, 2, 469, 3289215369, 30, 35],
	["dungeon-variant/3/ruins", 4294967295, 3, 547, 3348545469, 33, 35],
	["dungeon-variant/3/caverns", 0, 0, 744, 4059225979, 40, 7],
	["dungeon-variant/3/caverns", 42, 2, 792, 2056731253, 34, 6],
	["dungeon-variant/3/caverns", 1337, 1, 724, 1109007525, 36, 9],
	["dungeon-variant/3/caverns", 2026, 2, 744, 1777090507, 32, 7],
	["dungeon-variant/3/caverns", 4294967295, 3, 864, 2557258811, 33, 10]
]

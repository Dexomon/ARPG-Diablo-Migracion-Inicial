extends RefCounted
## id, seed, difficulty, floor count, FNV32, guardian X/Y
const CASES := [
	["dungeon-variant/4/crypt", 0, 0, 256, 2516687989, 17, 8],
	["dungeon-variant/4/crypt", 42, 2, 261, 3399803400, 22, 9],
	["dungeon-variant/4/crypt", 1337, 1, 260, 1470599089, 20, 7],
	["dungeon-variant/4/crypt", 2026, 2, 240, 1872941305, 17, 6],
	["dungeon-variant/4/crypt", 4294967295, 3, 277, 622387554, 19, 6],
	["dungeon-variant/4/ruins", 0, 0, 478, 137156, 8, 19],
	["dungeon-variant/4/ruins", 42, 2, 499, 3654302517, 4, 22],
	["dungeon-variant/4/ruins", 1337, 1, 489, 3910944217, 4, 19],
	["dungeon-variant/4/ruins", 2026, 2, 471, 3994003375, 4, 22],
	["dungeon-variant/4/ruins", 4294967295, 3, 539, 4013095943, 7, 22],
	["dungeon-variant/4/caverns", 0, 0, 722, 2691395581, 12, 7],
	["dungeon-variant/4/caverns", 42, 2, 788, 2994157133, 6, 6],
	["dungeon-variant/4/caverns", 1337, 1, 754, 4058252461, 8, 9],
	["dungeon-variant/4/caverns", 2026, 2, 746, 180507991, 4, 7],
	["dungeon-variant/4/caverns", 4294967295, 3, 828, 892985811, 5, 10]
]

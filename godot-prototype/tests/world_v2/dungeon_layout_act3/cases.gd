extends RefCounted
## id, seed, difficulty, floor count, FNV32, guardian X/Y
const CASES := [
	["dungeon-variant/2/crypt", 0, 0, 269, 79211370, 5, 20],
	["dungeon-variant/2/crypt", 42, 2, 264, 3999485191, 10, 21],
	["dungeon-variant/2/crypt", 1337, 1, 265, 493759086, 8, 19],
	["dungeon-variant/2/crypt", 2026, 2, 235, 2377147260, 5, 18],
	["dungeon-variant/2/crypt", 4294967295, 3, 285, 261771686, 7, 18],
	["dungeon-variant/2/ruins", 0, 0, 480, 2139214740, 8, 6],
	["dungeon-variant/2/ruins", 42, 2, 501, 4141528847, 4, 9],
	["dungeon-variant/2/ruins", 1337, 1, 497, 3559697443, 4, 6],
	["dungeon-variant/2/ruins", 2026, 2, 465, 272931897, 4, 9],
	["dungeon-variant/2/ruins", 4294967295, 3, 535, 2085159789, 7, 9],
	["dungeon-variant/2/caverns", 0, 0, 739, 3928269798, 12, 35],
	["dungeon-variant/2/caverns", 42, 2, 797, 4058869576, 6, 34],
	["dungeon-variant/2/caverns", 1337, 1, 760, 3432687387, 8, 37],
	["dungeon-variant/2/caverns", 2026, 2, 753, 3932359566, 4, 35],
	["dungeon-variant/2/caverns", 4294967295, 3, 842, 3468280473, 5, 38]
]

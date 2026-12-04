extends RefCounted

const CLASSES := ["guerrero","cazador","arcanista","paladin","asesino","nigromante","monje"]
const LIMITS := {"nivel":70,"campaña":30,"endgame":20}
const MAX_SAFE := 9007199254740991

static func atlas_class(cls: Variant) -> String:
	if cls=="paladín": return "paladin"
	return cls if cls in CLASSES else ""

static func natural(n: Variant) -> bool:
	return (n is int or n is float) and n>=0 and n<=MAX_SAFE and floor(n)==n

static func text(value: Variant) -> bool:
	return value is String and not value.is_empty()

static func identity(value: Variant) -> bool:
	if not text(value): return false
	for ch in value:
		var cp: int=ch.unicode_at(0)
		if cp not in [9,10,11,12,13,32,160,5760,8232,8233,8239,8287,12288,65279] and not (cp>=8192 and cp<=8202): return true
	return false

# JS Array.sort compares UTF-16 code units, including when IDs contain emoji.
static func before(a: String,b: String) -> bool:
	var x := a.to_utf16_buffer()
	var y := b.to_utf16_buffer()
	for i in range(0,mini(x.size(),y.size()),2):
		var diff := x.decode_u16(i)-y.decode_u16(i)
		if diff!=0: return diff<0
	return x.size()<y.size()

static func ordered(input: Variant) -> Variant:
	if not input is Array: return null
	var seen := {}
	for id in input:
		if not text(id) or seen.has(id): return null
		seen[id]=true
	var ids := seen.keys()
	ids.sort_custom(before)
	return ids

static func receipts(input: Variant) -> Variant:
	if not input is Array or input.size()>120: return null
	var ids: Variant=ordered(input)
	if ids==null: return null
	for id in ids:
		var parts: PackedStringArray=id.split("/")
		if parts.size()!=2 or not LIMITS.has(parts[0]): return null
		var n := parts[1].to_int()
		if n<1 or n>LIMITS[parts[0]] or str(n)!=parts[1]: return null
	return ids

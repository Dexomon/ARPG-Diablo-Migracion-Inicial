extends RefCounted
## Only admission to new stock. Never filter the owner's bag or buyback.
const SLOTS := {
	"mercader":["arma","guantes","botas","anillo","amuleto"],
	"herrero":["arma","casco","pecho","guantes","botas"],
	"armero":["arma","casco","pecho","guantes"],
}

static func armored(piece: Dictionary) -> bool:
	for affix in piece.get("affixes",[]):
		if affix.stat == "armor" and affix.value > 0:
			return true
	return false

static func accepts(vendor: String, piece: Dictionary) -> bool:
	if piece.slot not in SLOTS.get(vendor,[]):
		return false
	if piece.slot in ["botas","guantes"]:
		return armored(piece) == (vendor != "mercader")
	return true

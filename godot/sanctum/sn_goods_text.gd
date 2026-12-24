extends RefCounted
## THE WORDS AND THE PLACES OF THE THINGS (sn_goods.gd draws them). Who speaks: sn_lore.gd. All of it is *proposed*, none of it is in LORE.md.
## ITEMS: n name, kg, cat, mat, stack, say (what the visitor says of it), read (what is written on it: krator/interact/kreading.gd)

const BROUGHT := ["sanctum_dispensation", "sanctum_tablet", "sanctum_petition"]
const HOLDS := {}
const LIES := {}


static func items() -> Dictionary:
	var out := {}
	for q: Array in LIST:
		out["sanctum_" + str(q[0])] = {"n": q[1], "kg": q[2], "cat": q[3], "mat": q[4], "stack": q[5], "say": q[6]}
	return out


const LIST := [
	["dispensation", "dispensation", 0.02, "goods", "paper", 1, "Three seals."],
	["tablet", "tablet of office", 0.12, "goods", "bone", 1, "My tablet."],
	["petition", "folded petition", 0.01, "goods", "paper", 1, "Small."],
	["check", "cloakroom check", 0.02, "goods", "brass", 1, "Brass."],
	["bun", "steamed bun", 0.12, "food", "food", 6, ""],
	["cup", "celadon cup", 0.14, "goods", "ceramic", 4, ""],
	["leaf", "fan-leaf", 0.001, "goods", "paper", 10, ""],
	["chip", "chip of white stone", 0.03, "goods", "stone", 5, ""],
	["form", "blank form", 0.01, "goods", "paper", 20, ""],
	["brush", "writing brush", 0.02, "goods", "wood", 4, ""],
	["ink", "ink stick", 0.03, "goods", "stone", 6, ""],
	["stamp", "received stamp", 0.09, "goods", "wood", 1, ""],
	["capsule", "tube carrier", 0.35, "goods", "brass", 2, ""],
	["fuse", "glass fuse", 0.02, "goods", "glass", 8, ""],
	["tile", "white tile", 0.22, "goods", "ceramic", 4, ""],
	["mask", "porcelain mask", 0.31, "goods", "ceramic", 1, ""],
	["plate", "blank name plate", 0.16, "goods", "silver", 4, ""],
	["graver", "graver", 0.04, "tool", "steel", 1, ""],
	["bird", "paper bird", 0.003, "goods", "paper", 5, ""],
	["glasses", "reading glasses", 0.03, "goods", "horn", 1, ""],
	["thread", "reel of green thread", 0.03, "goods", "cloth", 6, ""],
	["pear", "pear", 0.16, "food", "food", 6, ""],
	["spoon", "notched spoon", 0.03, "goods", "wood", 4, ""],
	["ribbon", "silk ribbon", 0.005, "goods", "cloth", 5, ""],
	["peg", "low coat peg", 0.08, "goods", "bronze", 2, ""],
	["comb", "silver comb", 0.07, "goods", "silver", 1, ""],
	["pictures", "picture book", 0.24, "goods", "paper", 1, ""],
	["letter", "sealed letter", 0.02, "goods", "paper", 1, ""],
	["letters", "bundle of letters", 0.16, "goods", "paper", 1, ""],
	["oil", "flask of lamp oil", 0.21, "goods", "ceramic", 3, ""],
	["wick", "coil of wick", 0.04, "goods", "cloth", 6, ""],
	["wax", "stick of black wax", 0.03, "goods", "wax", 6, ""],
	["seeds", "twist of seeds", 0.01, "goods", "paper", 6, ""],
	["shears", "hedge shears", 0.28, "tool", "iron", 1, ""],
	["tea", "bag of tea", 0.06, "food", "cloth", 4, ""],
	["key", "bronze key", 0.03, "goods", "bronze", 1, ""],
	["mirror", "hand mirror", 0.22, "goods", "bronze", 1, ""],
	["doll", "cloth doll", 0.05, "goods", "cloth", 1, ""],
	["boat", "toy barge", 0.09, "goods", "wood", 1, ""],
	["cog", "clock wheel", 0.11, "goods", "bronze", 1, ""],
	["finger", "porcelain finger", 0.03, "goods", "ceramic", 1, ""],
	["tin", "tin of pastilles", 0.07, "food", "brass", 1, ""],
	["blanket", "felt blanket", 1.3, "goods", "cloth", 1, ""],
	["tally", "split tally", 0.02, "goods", "wood", 3, ""],
]

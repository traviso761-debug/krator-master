extends "res://esper/es_town.gd"
## Eidolon's town: Esper's town module (esper/es_town.gd) on eidolon-laid.json (settlements/eidolon/src/40-eid-town.js): the
## lots are the three vassal kits' (iziz-vernacular, talia, pylon), the curtain's Talia wall pieces, towers and gates, and the
## faubourg's tents, all through KratorMultikitCity from Eidolon's own subset packs (godot/data/eidolon/kits/). The laid file
## carries no `wall`, `gates`, `towers` or `fields` (the curtain is kit lots), so Esper's mud-brick wall, Dasri gate-houses and
## date gardens are not drawn.


func _init() -> void:
	default_kit = "iziz-vernacular"
	preload_camel_protos = false
	kit_order = ["iziz-vernacular", "talia", "pylon", "tents"]


## the curtain's gates (tal_east_gate, 20 x 10 m): two piers either side of a 6 m passage, not one solid box
func _lot_colliders(L: Dictionary, add_box: Callable, _body: StaticBody3D) -> int:
	if str(L["key"]) != "tal_east_gate":
		return 0
	var ry: float = float(L.get("ry", 0.0))
	var y: float = float(L["y"])
	var h := 9.0
	var side := (20.0 - 6.0) * 0.5
	for sgn: float in [-1.0, 1.0]:
		var off := Vector3((3.0 + side * 0.5) * sgn, 0.0, 0.0).rotated(Vector3.UP, ry)
		add_box.call(Vector3(float(L["x"]), y + h * 0.5, float(L["z"])) + off, Vector3(side, h, 10.0), ry)
	return 2

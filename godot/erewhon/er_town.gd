extends "res://esper/es_town.gd"
## Erehwon town overrides: seats waterfront quay/ghat decks cleanly at -517.8 m (+2.2 m above Lake Erehwon)
## even where their lakeward steps/boats overhang the submerged harbour basin.


func _plan_lots() -> Array:
	var out: Array = super._plan_lots()
	for L_v: Variant in out:
		var L: Dictionary = L_v
		var k: String = str(L.get("key", ""))
		if k in ["xa_harbour_quay", "xa_quay", "xa_ghat"]:
			var land_y: float = _gy(float(L["x"]), float(L["z"]) + 4.0)
			L["y"] = maxf(land_y - 0.1, -517.8)
	return out

extends "res://esper/es_town.gd"
## Mantis's town: Esper's town module on mantis-laid.json, with the systemic venue the all-builds plan assigns Mantis
## (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 "Atmospheric & Modal Transshipment Caravanserais", the Companion
## Appendix's Mantis row: the Getmastarz & Goldanda joint caravan guild-houses and camel-to-mule staging).

## the transshipment yard: the Iziz Vernacular's caravanserai (kits/iziz-vernacular, 36 x 30 m; Mantis already draws that
## kit, so no further pack loads) outside the Caravan Gate, north of the caravan track 50 m east of the wall, its gate (local
## +z) onto the track: where the Jabal caravans' camels change to the Yuni road's mules. Not in mantis-laid.json
## (settlements/mantis's layer writes that): added on load, so the town and any later sim see the same lot. The site clears
## every laid lot by 1 m, the ways by 2 m, the wall, its gates and towers, and the caravan track (ground.json tracks) by 6 m
## (freesite search, 2026-12-15); mn_flora keeps the region's trees and stones off it.
## Mantis has no sim yet (stage M3): the lot only, its venue kind recorded on it for the sim to take.
const VENUE_LOTS := [
	{"id": "mn.lot.transshipment", "kit": "iziz-vernacular", "key": "vern_caravanserai", "v": 0, "cls": "civic", "civic": true,
		"x": 885.0, "z": -92.0, "ry": 0.0, "w": 36.0, "d": 30.0, "h": 12.0, "people": 0, "district": "caravan-road",
		"role": "transshipment-yard", "venue": "transshipment_yard"},
]


func load_data() -> bool:
	if not super.load_data():
		return false
	var lots: Array = laid.get("lots", [])
	var have := {}
	for L_v: Variant in lots:
		have[str((L_v as Dictionary).get("id", ""))] = true
	for A_v: Variant in VENUE_LOTS:
		if have.has(str((A_v as Dictionary)["id"])):
			continue
		var L: Dictionary = (A_v as Dictionary).duplicate()
		L["y"] = _foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
		lots.append(L)
	return true

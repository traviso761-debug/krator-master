extends "res://esper/es_town.gd"
## Upsprings' village: Esper's town module (esper/es_town.gd) on upsprings-laid.json (settlements/upsprings/src/40-us-village.js,
## core/hamlet's Yuni row): the Yuni pieces from Upsprings' own subset pack (godot/data/upsprings/kits/), the lanes. No wall,
## gates, towers or gardens. The gate gun is an extra the works draw (upsprings/us_works.gd), not a kit piece.


func _init() -> void:
	default_kit = "yuni"
	preload_camel_protos = false
	kit_order = ["yuni"]


## the muster yard is a court the trains wait in, not a block: the caravanserai collides by its four ranges (3 m deep) with a
## 10 m gate in each end the road runs through (the range road through the yard: in at the valley's end, out at the range's)
func _lot_colliders(L: Dictionary, add_box: Callable, _body: StaticBody3D) -> int:
	if str(L["key"]) != "trade_caravanserai":
		return 0
	var w := float(L["w"])
	var d := float(L["d"])
	var h := minf(float(L.get("h", 8.0)), 9.0)
	var ry := float(L.get("ry", 0.0))
	var c := Vector3(float(L["x"]), float(L["y"]) + h * 0.5, float(L["z"]))
	var T := 3.0
	var gate := 10.0
	var n := 0
	for sx: float in [-1.0, 1.0]:   # the long sides
		add_box.call(c + Vector3(sx * (w * 0.5 - T * 0.5), 0, 0).rotated(Vector3.UP, ry), Vector3(T, h, d), ry)
		n += 1
	var seg := (w - gate) * 0.5
	for sz: float in [-1.0, 1.0]:   # each end: two pieces either side of its gate
		for sx2: float in [-1.0, 1.0]:
			var off := Vector3(sx2 * (gate * 0.5 + seg * 0.5), 0, sz * (d * 0.5 - T * 0.5))
			add_box.call(c + off.rotated(Vector3.UP, ry), Vector3(seg, h, T), ry)
			n += 1
	return n

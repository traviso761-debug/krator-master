extends "res://esper/es_ground.gd"
## A placed town's ground in the open world (xanadu/xa_placed_sites_mount.gd): the town's own ground record (its tracks, its
## water, its pans) with the heights of the region's drawn ground, in the town's own frame and datum. The town's page ground was
## stamped into the region as a cut, so both agree on the town's footprint, and past it the town's roads, camels and camps
## stand on the open world. Draws nothing and collides with nothing: the region's ground does both.

var region: RefCounted = null
var off := Vector2.ZERO          # the town's zero in the scene frame
var lift := 0.0                  # the drawn height of the town's zero datum


func height_at(x: float, z: float) -> float:
	return float(region.call("height_at", x + off.x, z + off.y)) - lift


## Lightweight loader for PlacedSitesMount setup: reads ground.json metadata + ONLY the single grid (`"near"` or `"mid"`)
## needed to slice the town cut, skipping redundant catch-bowl height.png/height.f32/wide/wet/climate/channel loads.
func load_for_cut(which: String = "near") -> bool:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_dir + "ground.json"))
	if not (doc is Dictionary):
		push_error("xa_placed_ground: %sground.json will not load" % data_dir)
		return false
	meta = doc as Dictionary
	var nm: Dictionary = meta["near"]
	var mm: Dictionary = meta["mid"]
	n_near = int(nm["n"])
	c_near = float(nm["cell"])
	h_near = float(nm["half"])
	n_mid = int(mm["n"])
	c_mid = float(mm["cell"])
	h_mid = float(mm["half"])
	lakes = meta.get("lakes", []) as Array
	litho_palette = meta.get("litho_palette", []) as Array
	if meta.get("px") is Array:
		site_px = Vector2(float((meta["px"] as Array)[0]), float((meta["px"] as Array)[1]))
	leat = (meta["leat"] as Dictionary)["pts"] as Array if meta.has("leat") else []
	river = (meta["river"] as Dictionary)["pts"] as Array if meta.has("river") else []
	if meta.get("region") is String:
		region_dir = str(meta["region"])
	if meta.get("layers") is Dictionary:
		var ly: Dictionary = meta["layers"]
		layers_dir = str(ly.get("dir", LAYERS))
		if ly.get("slots") is Dictionary:
			layer_slots = (ly["slots"] as Dictionary).duplicate()
	if which == "mid":
		mid = FileAccess.get_file_as_bytes(data_dir + str(mm["file"])).to_float32_array()
		return mid.size() == n_mid * n_mid
	near = FileAccess.get_file_as_bytes(data_dir + str(nm["file"])).to_float32_array()
	return near.size() == n_near * n_near

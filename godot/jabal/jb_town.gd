extends "res://esper/es_town.gd"
## Jabal's town: Esper's town module (esper/es_town.gd) on jabal-laid.json (settlements/jabal/src/40-jb-city.js), with what a
## walled city of two rings needs and Esper's one ring does not, kept here so Esper's own pages stay as they are:
##   THE TOWERS   the laid towers name their own piece (the Dasri kit's corner tower on the city wall and the citadel's ring),
##                not Esper's watch post; each faces out from its own ring's centre (`from`, else the city's centre)
##   THE GATES    the citadel gate faces out from the citadel (`from`), the city's three from the souq
##   THE WALL     the city's egg and the citadel's ring are two closed chains: each drawn round its own centre (a wall's
##                battered face and its merlons are on the side away from the centre), the citadel's from its first run
##                (`brk`) on


func _plan_lots() -> Array:
	if not _lots_cache.is_empty():
		return _lots_cache
	var out: Array = super._plan_lots()
	var by_id := {}
	for t_v: Variant in (laid.get("towers", []) as Array):
		by_id[str((t_v as Dictionary)["id"])] = t_v
	for g_v: Variant in (laid.get("gates", []) as Array):
		by_id[str((g_v as Dictionary)["id"]) + ".house"] = g_v
	var cen_a: Array = laid.get("centre", [0, 0])
	for L_v: Variant in out:
		var L: Dictionary = L_v
		var id := str(L["id"])
		if not by_id.has(id):
			continue
		var r: Dictionary = by_id[id]
		var fr: Array = r.get("from", cen_a)
		var od := Vector2(float(r["x"]) - float(fr[0]), float(r["z"]) - float(fr[1])).normalized()
		L["ry"] = atan2(od.x, od.y)
		if r.has("key"):
			L["key"] = str(r["key"])
			L["y"] = _foot_y(float(r["x"]), float(r["z"]), float(L["ry"]), float(r.get("w", 9.6)), float(r.get("d", 9.6)))
		else:
			L["y"] = _foot_y(float(r["x"]), float(r["z"]), float(L["ry"]), 13.6, 8.6)
	return out


func build_wall(wall_root: Node3D) -> void:
	var all: Array = laid.get("wall", [])
	var cen0: Array = laid.get("centre", [0, 0])
	var city: Array = []
	var cit: Array = []
	var on_cit := false
	for r_v: Variant in all:
		if bool((r_v as Dictionary).get("brk", false)):
			on_cit = true
		(cit if on_cit else city).append(r_v)
	laid["wall"] = city
	super.build_wall(wall_root)
	if not cit.is_empty():
		var c: Dictionary = laid.get("citadel", {})
		laid["wall"] = cit
		laid["centre"] = [float(c.get("x", 0.0)), float(c.get("z", 0.0))]
		super.build_wall(wall_root)
	laid["wall"] = all
	laid["centre"] = cen0
	stats["wall_chains"] = 2 if not cit.is_empty() else 1

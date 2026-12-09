extends RefCounted
## A lake town of Lake Erehwon mounted in the open world (openworld/xanadu-sphere/handoffs/02-SETTLEMENTS.md step 1): the page's
## lots and ways (godot/data/xanadu-lake/towns.json, settlements/xanadu-lake/tools/export_godot_lake_towns.js) carried from the
## page's frame into the sphere's, then into the scene's.
##
## THE FRAMES. towns.json keeps each town's lots in xanadu_lake_town.gd's frame: the page's turned a half-turn (x' = -x, z' = -z,
## ry' = ry + PI). The page sits in the world as world = the pin + Ry(rot)(page - centre) (89zp xlWorldFrame, towns.json's
## "frame"), Ry as three.js's and Godot's: (x, z) -> (x cos a + z sin a, -x sin a + z cos a); a building's yaw turns by rot
## with it. The pin is the town table's row (godot/data/xanadu-sphere/towns.json, its x, z: the sphere's frame, metres east
## and south of px 960,1540; core/world's frame is the same axes moved, so the table's pin and the page's land together).
## Heights: a land piece stands on the open world's ground (its footprint's lowest corner, the rest dug in), a piece on the
## water at the page's height over the lake's level.

const LAKE_TOWNS := "res://data/xanadu-lake/towns.json"


## the page's point (from towns.json's frame) as an offset from the pin, metres in the sphere's frame
static func page_to_offset(frame: Dictionary, x_godot: float, z_godot: float) -> Vector2:
	var c: Array = frame.get("centre", [0.0, 0.0])
	var dx := -x_godot - float(c[0])
	var dz := -z_godot - float(c[1])
	var a := float(frame.get("rot", 0.0))
	return Vector2(dx * cos(a) + dz * sin(a), -dx * sin(a) + dz * cos(a))


## a lot's yaw in the sphere's frame (towns.json's ry is the page's plus a half-turn)
static func lot_yaw(frame: Dictionary, ry_godot: float) -> float:
	return ry_godot - PI + float(frame.get("rot", 0.0))


## every lot of a town as {lot, p: Vector2 (sphere frame), yaw}; `pin` the table row's x, z
static func world_lots(town: Dictionary, pin: Vector2) -> Array:
	var fr: Dictionary = town.get("frame", {})
	var out: Array = []
	for L_v: Variant in (town.get("lots", []) as Array):
		var L: Dictionary = L_v
		out.append({"lot": L, "p": pin + page_to_offset(fr, float(L["x"]), float(L["z"])), "yaw": lot_yaw(fr, float(L.get("ry", 0.0)))})
	return out


## a town's ways in the sphere's frame: [{cls, w, pts: [[x, z], ...]}]
static func world_ways(town: Dictionary, pin: Vector2) -> Array:
	var fr: Dictionary = town.get("frame", {})
	var out: Array = []
	for w_v: Variant in (town.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts: Array = []
		for p_v: Variant in (w["pts"] as Array):
			var q := pin + page_to_offset(fr, float((p_v as Array)[0]), float((p_v as Array)[1]))
			pts.append([q.x, q.y])
		out.append({"cls": str(w.get("cls", "side")), "w": float(w.get("w", 5.0)), "tag": str(w.get("tag", "")), "pts": pts})
	return out


## the footprint's corners and middle in the sphere's frame (a lot of w x d turned by yaw about p)
static func footprint(p: Vector2, yaw: float, w: float, d: float) -> Array:
	var c := cos(yaw)
	var s := sin(yaw)
	var out: Array = [p]
	for sx: float in [-0.5, 0.5]:
		for sz: float in [-0.5, 0.5]:
			var lx := sx * w
			var lz := sz * d
			out.append(p + Vector2(lx * c + lz * s, -lx * s + lz * c))
	return out

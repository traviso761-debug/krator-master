extends RefCounted
## A TRIAL (owner, 2026-12-15: "do test run on 1"): the Mega City decals (assets/third-party/licensed/city-decals, in the
## private submodule) on a Xanadu lake town's houses, behind xanadu_lake_town's --decals. Age, not damage: rising damp and
## moss at a wall's foot, water stains under the eaves, plaster cracks and peels at mid height; mud and leaves on the ground
## at the house's door side. No lettering and no city-only kinds (asphalt, manholes, drains, exhaust soot) on a lake town.
## Each wall decal is seated on the wall a ray finds (the town's own colliders, the walls' boxes), turned into it; a foot
## decal by its own size so its hard lower edge stands on the ground (KThirdParty.wall_decal_y). Seeded per lot (KRand), so
## the same town ages the same way every load. Without the licensed packs it draws nothing.
##
##   var n := XaLakeDecals.decorate(root, lots, space, height_at, seed)   # after a physics frame: the colliders in place

const KTP := preload("res://krator/kthirdparty.gd")
const KRand := preload("res://tests/rand/krand.gd")
const FOOT := ["Wall_RisingDamp", "Wall_Moss"]
const HIGH := ["Wall_WaterStain", "Wall_SillDrip", "Wall_Efflorescence"]
const MID := ["Wall_PlasterCrack", "Wall_PlasterPeelBrickS", "Wall_PlasterPeelBrickM", "Wall_PlasterRepairPatch", "Wall_DirtSplat",
	"Wall_WallScuffs", "Wall_CrackSpider"]
const GROUND := ["Sidewalk_MudSplash", "Sidewalk_LeafScatter", "Sidewalk_LeafPile"]
const MAX_LOTS := 70
const RADIUS := 170.0        # metres round the town's centre (the walker's first look)


static func _names(designs: Array) -> Array:
	var out: Array = []
	for n: String in KTP.decal_index():
		for d: String in designs:
			if n.begins_with("Decal_" + d + "_"):
				out.append(n)
	out.sort()
	return out


static func _pick(list: Array, h: int) -> String:
	return String(list[posmod(h, list.size())]) if not list.is_empty() else ""


## a wall under the ray: {at, n} with n facing back along the ray, or {}
static func _wall(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return {}
	var n: Vector3 = hit["normal"]
	if absf(n.y) > 0.3:
		return {}
	return {"at": hit["position"], "n": Vector3(n.x, 0.0, n.z).normalized()}


## the wall decals placed by the last decorate, {name, at, n}: for the shot batch's frame_decal
static var placed: Array = []


static func _place_wall(root: Node3D, name: String, at: Vector3, n: Vector3) -> bool:
	var d := KTP.decal(name)
	if d == null:
		return false
	root.add_child(d)
	# a wall decal's scene turns the Decal +90 degrees about X, so it projects along -Z: turn -Z into the wall (-n)
	d.global_transform = Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)) * d.transform.basis, at + n * 0.05)
	placed.append({"name": name, "at": at, "n": n})
	return true


static func decorate(root: Node3D, lots: Array, space: PhysicsDirectSpaceState3D, height_at: Callable, seed_v: int) -> Dictionary:
	var st := {"lots": 0, "wall": 0, "ground": 0, "missed": 0}
	placed.clear()
	if not KTP.licensed_present():
		return st
	var foot := _names(FOOT)
	var high := _names(HIGH)
	var mid := _names(MID)
	var ground := _names(GROUND)
	var near: Array = []
	for L: Dictionary in lots:
		if Vector2(float(L["x"]), float(L["z"])).length() < RADIUS and float(L.get("h", 0.0)) > 2.5:
			near.append(L)
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return Vector2(float(a["x"]), float(a["z"])).length() < Vector2(float(b["x"]), float(b["z"])).length())
	for L: Dictionary in near.slice(0, MAX_LOTS):
		var lx := float(L["x"])
		var lz := float(L["z"])
		var g := float(height_at.call(lx, lz))
		var h0 := KRand.hash_ints(seed_v, [int(round(lx * 10.0)), int(round(lz * 10.0))])
		var reach := maxf(float(L.get("w", 8.0)), float(L.get("d", 8.0))) + 6.0
		# the door side first (the lot faces down its ry: -z of its frame), then one more side by the seed
		var ry := float(L.get("ry", 0.0))
		var sides := [Vector3(sin(ry + PI), 0.0, cos(ry + PI))]
		var turn: float = [PI * 0.5, -PI * 0.5, 0.0][posmod(h0 >> 3, 3)]
		sides.append(Vector3(sin(ry + PI + turn), 0.0, cos(ry + PI + turn)))
		st["lots"] = int(st["lots"]) + 1
		for si in sides.size():
			var out: Vector3 = sides[si]
			var hs := KRand.hash_ints(h0, [si])
			var across := out.cross(Vector3.UP)
			var off := (float(posmod(hs, 1000)) / 1000.0 - 0.5) * float(L.get("w", 8.0)) * 0.5
			var base := Vector3(lx, 0.0, lz) + across * off
			# the foot: rising damp or moss, its lower edge on the ground
			var fname := _pick(foot, hs >> 4)
			var fy := g + KTP.wall_decal_y(fname, 0.6)
			var w := _wall(space, base + out * reach + Vector3(0, fy, 0), base + Vector3(0, fy, 0))
			if not w.is_empty() and absf(float(height_at.call((w["at"] as Vector3).x, (w["at"] as Vector3).z)) - g) < 0.6:
				var wy := float(height_at.call((w["at"] as Vector3).x, (w["at"] as Vector3).z))
				var at: Vector3 = w["at"]
				at.y = wy + KTP.wall_decal_y(fname, 0.6)
				if _place_wall(root, fname, at, w["n"]):
					st["wall"] = int(st["wall"]) + 1
				# mud or leaves on the ground before it
				var gname := _pick(ground, hs >> 9)
				var gd := KTP.decal(gname)
				if gd != null:
					root.add_child(gd)
					var gp: Vector3 = (w["at"] as Vector3) + (w["n"] as Vector3) * 1.4
					gd.global_transform = Transform3D(Basis(Vector3.UP, float(posmod(hs >> 13, 628)) / 100.0),
						Vector3(gp.x, float(height_at.call(gp.x, gp.z)) + 0.05, gp.z))
					st["ground"] = int(st["ground"]) + 1
			else:
				st["missed"] = int(st["missed"]) + 1
			# higher: a stain or a crack, on half the sides
			if posmod(hs >> 17, 2) == 0:
				var hname := _pick(high if posmod(hs >> 19, 3) == 0 else mid, hs >> 21)
				var hy := g + 1.6 + float(posmod(hs >> 5, 100)) / 100.0 * minf(float(L.get("h", 4.0)) - 2.4, 3.0)
				var w2 := _wall(space, base + out * reach + Vector3(0, hy, 0), base + Vector3(0, hy, 0))
				if not w2.is_empty() and _place_wall(root, hname, w2["at"], w2["n"]):
					st["wall"] = int(st["wall"]) + 1
	return st

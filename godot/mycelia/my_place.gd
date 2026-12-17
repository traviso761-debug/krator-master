extends RefCounted
## Mycelia's placement: where each species grows on the drawn ground (`my_ground.gd`), as plain records
## {id, form, pos, ry, s}. Each species walks its own grid of cells; a cell's draws come from KRand.cell(species seed,
## ix, iz) alone, never from how many draws came before (godot/mycelia/PLAN.md, rules). An instance is seated on the
## lowest of eight points round its base, sunk by a part of its radius; trees keep their crowns clear of each other.
##
##   var recs := MyPlace.place(ground, MySpecies.SPECIES)   -> Array of records, in a fixed order

const KRand := preload("res://tests/rand/krand.gd")
const MySpecies := preload("res://mycelia/my_species.gd")

const SEED := 0x4D5950

## Per species: the cell side (m), the chance a cell holds one, for a tree the stage weights (an old closed canopy:
## few young, godot biomes reference 3), and the grove community it belongs to ("home"; none: grows anywhere).
const ST_OLD := [0.04, 0.08, 0.18, 0.4, 0.3]
const ST_MID := [0.06, 0.12, 0.26, 0.34, 0.22]
const RULES := {
	"pagoda_cap_tree": {"cell": 22.0, "p": 0.8, "stages": ST_OLD, "home": "amber", "stray": 0.01},
	"chalice_parasol": {"cell": 26.0, "p": 0.75, "stages": ST_OLD, "home": "amber"},
	"pillar_cap": {"cell": 24.0, "p": 0.75, "stages": ST_OLD, "home": "violet"},
	"bone_bell": {"cell": 22.0, "p": 0.7, "stages": ST_OLD, "home": "pale"},
	"parasol_cap_tree": {"cell": 18.0, "p": 0.7, "stages": ST_MID, "home": "pale"},
	"gill_parasol": {"cell": 18.0, "p": 0.7, "stages": ST_MID, "home": "amber"},
	"cage_lantern": {"cell": 18.0, "p": 0.65, "stages": ST_MID, "home": "coral"},
	"stilt_parasol": {"cell": 15.0, "p": 0.65, "stages": ST_MID, "home": "amber"},
	"gill_coral_tree": {"cell": 14.0, "p": 0.7, "stages": ST_MID, "home": "coral"},
	"rope_puff_tree": {"cell": 14.0, "p": 0.65, "stages": ST_MID, "home": "pale"},
	"bead_cone": {"cell": 13.0, "p": 0.65, "stages": ST_MID, "home": "pale"},
	"braid_cap": {"cell": 13.0, "p": 0.65, "stages": ST_MID, "home": "violet"},
	"medusa_cap": {"cell": 11.0, "p": 0.65, "stages": ST_MID, "home": "coral"},
	"bell_cap_tree": {"cell": 10.0, "p": 0.65, "stages": ST_MID, "home": "violet"},
	"shelf_stump": {"cell": 16.0, "p": 0.35},
	"spore_vent": {"cell": 10.0, "p": 0.7},
	"inkcap_column": {"cell": 6.0, "p": 0.45},
	"lantern_stalk": {"cell": 7.0, "p": 0.3},
	"lamp_cap": {"cell": 7.0, "p": 0.55, "home": "violet"},
	"puffball_cluster": {"cell": 8.0, "p": 0.3},
	"coral_fungus": {"cell": 7.0, "p": 0.45, "home": "coral"},
	"antler_fungus": {"cell": 6.0, "p": 0.3},
	"candle_cluster": {"cell": 6.0, "p": 0.25},
	"trumpet_cluster": {"cell": 7.0, "p": 0.5, "home": "amber"},
	"tube_shrub": {"cell": 7.0, "p": 0.5, "home": "pale"},
	"cushion_sponge": {"cell": 7.0, "p": 0.5, "home": "pale"},
	"spore_bracken": {"cell": 4.5, "p": 0.55},
	"feather_fungus": {"cell": 4.0, "p": 0.4},
	"hyphal_tuft": {"cell": 3.5, "p": 0.4},
	"teal_cushion": {"cell": 7.0, "p": 0.55, "home": "coral"},
	"glow_cluster": {"cell": 6.0, "p": 0.5, "home": "violet"},
	"cup_cluster": {"cell": 6.0, "p": 0.25},
	"gold_pins": {"cell": 5.0, "p": 0.3},
	"mushroom_troop": {"cell": 5.0, "p": 0.35},
	"glow_moss_mat": {"cell": 6.0, "p": 0.5},
	"shelf_bracket": {"cell": 4.0, "p": 0.4},
	"thread_veil": {"cell": 5.0, "p": 0.6},
}
## The order species are placed in: the big first, so the small fill round them.
const ORDER := ["pagoda_cap_tree", "chalice_parasol", "pillar_cap", "bone_bell", "parasol_cap_tree", "gill_parasol",
		"cage_lantern", "stilt_parasol", "gill_coral_tree", "rope_puff_tree", "bead_cone", "braid_cap", "medusa_cap",
		"bell_cap_tree", "shelf_stump", "spore_vent", "inkcap_column", "lantern_stalk", "lamp_cap", "puffball_cluster",
		"coral_fungus", "antler_fungus", "candle_cluster", "trumpet_cluster", "tube_shrub", "cushion_sponge",
		"spore_bracken", "feather_fungus", "hyphal_tuft",
		"teal_cushion", "glow_cluster", "cup_cluster", "gold_pins", "mushroom_troop", "glow_moss_mat", "shelf_bracket",
		"thread_veil"]
## Outside its home community a species keeps this share of its chance: groves of a kind, with strays between them.
const STRAY := 0.04


## The grove communities: two broad noise fields (about 200 m across) cut the forest into four, with soft edges.
## Returns each community's weight at (x, z), 0..1, summing to 1.
static func community(x: float, z: float) -> Dictionary:
	var a := smoothstep(-0.12, 0.12, KRand.gfbm(x / 190.0 + 3.1, z / 190.0 - 7.7, 2, SEED ^ 0x51))
	var b := smoothstep(-0.12, 0.12, KRand.gfbm(x / 170.0 - 5.3, z / 170.0 + 2.9, 2, SEED ^ 0xA7))
	return {"amber": a * b, "violet": a * (1.0 - b), "pale": (1.0 - a) * b, "coral": (1.0 - a) * (1.0 - b)}

static func _habitat_ok(ground: RefCounted, want: String, x: float, z: float) -> bool:
	var kind: String = ground.call("kind_at", x, z)
	match want:
		"flat":
			return kind != "wall"
		"floor":
			return kind == "floor" or kind == "mid"
		"top":
			return kind == "top"
	return false


## The lowest of eight points round (x, z) at radius r, and the highest (for the slope test).
static func _ring(ground: RefCounted, x: float, z: float, r: float) -> Vector2:
	var mn := INF
	var mx := -INF
	for k in 8:
		var a := TAU * float(k) / 8.0
		var y: float = ground.call("height_at", x + cos(a) * r, z + sin(a) * r)
		mn = minf(mn, y)
		mx = maxf(mx, y)
	var c: float = ground.call("height_at", x, z)
	return Vector2(minf(mn, c), maxf(mx, c))


static func place(ground: RefCounted, species: Dictionary, only := []) -> Array:
	var recs: Array = []
	var trees: Array = []   # [x, z, r] of the crowns placed, kept clear of each other
	var size: Vector2 = ground.call("size")
	var gx0: float = ground.get("x0")
	var gz0: float = ground.get("z0")
	var pool_y: float = ground.get("pool_y")
	for id: String in ORDER:
		if not only.is_empty() and not only.has(id):
			continue
		var rule: Dictionary = RULES[id]
		var spec: Dictionary = species[id]
		var cell: float = rule["cell"]
		var sd := KRand.child(SEED, id)
		var cx := int(ceil(size.x / cell))
		var cz := int(ceil(size.y / cell))
		for iz in cz:
			for ix in cx:
				var r := KRand.Stream.new(KRand.cell(sd, ix, iz))
				var u0 := r.next()
				var x := gx0 + (float(ix) + r.range_f(0.1, 0.9)) * cell
				var z := gz0 + (float(iz) + r.range_f(0.1, 0.9)) * cell
				var p_eff := float(rule["p"])
				if rule.has("home"):
					var st := float(rule.get("stray", STRAY))
					p_eff *= st + (1.0 - st) * float(community(x, z)[rule["home"]])
				if u0 > p_eff:
					continue
				var ry := r.range_f(0.0, TAU)
				var s := r.range_f(0.85, 1.15)
				var u := r.next()
				var form := 0
				if rule.has("stages"):
					var acc := 0.0
					var w: Array = rule["stages"]
					for k in w.size():
						acc += float(w[k])
						if u <= acc:
							form = k
							break
						form = k
				else:
					form = int(floor(u * 3.0)) % 3
				if not ground.call("inside", x, z, 3.0):
					continue
				var rad: float = float(spec["radius"]) * s
				if rule.has("stages"):
					rad *= float(MySpecies.STAGE_K[form])
				var hab: String = spec["habitat"]
				if hab == "wall":
					var rec := _on_wall(ground, id, form, x, z, s)
					if not rec.is_empty():
						recs.append(rec)
					continue
				if hab == "rim":
					var rim: Dictionary = ground.call("rim_at", x, z)
					if not rim["rim"]:
						continue
					var dir: Vector3 = rim["dir"]
					var edge: Vector3 = rim["edge"]
					# the threads hang 0.15 to 0.6 m out from the edge: as long as the drop below them is clear
					var o := MySpecies.LIP_IN * s
					var clear_d: float = edge.y - float(ground.call("height_at", edge.x + dir.x * o, edge.z + dir.z * o))
					if clear_d < 3.0:
						continue
					var longest: float = [7.2, 9.6, 12.0][form] * s
					recs.append({"id": id, "form": form, "pos": edge + Vector3(0, 0.02, 0),
							"ry": atan2(dir.x, dir.z), "s": s, "sy": clampf((clear_d - 0.8) / longest, 0.25, 1.0)})
					continue
				if not _habitat_ok(ground, hab, x, z):
					continue
				var foot := MySpecies.foot(id, form, s)
				var ring := _ring(ground, x, z, foot)
				# no plant on a slope steeper than its footing allows, none in the pools
				if ring.y - ring.x > maxf(0.5, foot * 0.5):
					continue
				if ring.x < pool_y + 0.35:
					continue
				var is_tree := int(spec["forms"]) == 5
				if is_tree or id == "shelf_stump" or id == "spore_vent" or id == "inkcap_column" or id == "lamp_cap":
					var clear := true
					for t: Array in trees:
						var need := (rad + float(t[2])) * (0.55 if is_tree else 0.8)
						if Vector2(x - float(t[0]), z - float(t[1])).length() < need:
							clear = false
							break
					if not clear:
						continue
					trees.append([x, z, rad if is_tree else rad * 0.6])
				# sunk by a part of the radius below the lowest point, so no edge stands in the air
				var y := ring.x - minf(0.25, foot * 0.1)
				recs.append({"id": id, "form": form, "pos": Vector3(x, y, z), "ry": ry, "s": s})
	return recs


## A wall species on the steep ground near (x, z): on the surface point, facing out of the wall (+Z along the
## ground's horizontal normal), a little lower so its shelves sit on the face.
## A wall species on the steep ground at (x, z), laid on the wall's own plane: local +Z the ground's normal (out of
## the face), local +Y up the face, so a cluster stacked up its local Y follows the face and none of it sinks in.
static func _on_wall(ground: RefCounted, id: String, form: int, x: float, z: float, s: float) -> Dictionary:
	var n: Vector3 = ground.call("normal_at", x, z)
	if n.y > 0.45 or n.y < 0.02:
		return {}
	var up := (Vector3.UP - n * n.y).normalized()
	var side := up.cross(n).normalized()
	var y: float = ground.call("height_at", x, z)
	return {"id": id, "form": form, "pos": Vector3(x, y, z) + n * 0.04, "basis": [side, up, n], "s": s}


## A record's transform: its basis (a wall species) or its turn about +Y, its scale (and the threads' sy).
static func xform(rec: Dictionary) -> Transform3D:
	var s: float = rec["s"]
	var b: Basis
	if rec.has("basis"):
		var cols: Array = rec["basis"]
		b = Basis(cols[0] as Vector3, cols[1] as Vector3, cols[2] as Vector3)
	else:
		b = Basis(Vector3.UP, float(rec["ry"]))
	b = b * Basis.from_scale(Vector3(s, s * float(rec.get("sy", 1.0)), s))
	return Transform3D(b, rec["pos"] as Vector3)


## Counts by species, for the test and the scene's report.
static func counts(recs: Array) -> Dictionary:
	var out := {}
	for r: Dictionary in recs:
		out[r["id"]] = int(out.get(r["id"], 0)) + 1
	return out

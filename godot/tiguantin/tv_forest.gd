extends "res://guari/gu_puna.gd"
## The cloud forest round Tiguantin Viejo (settlements/tiguantin-viejo/PLAN.md stage V1): the puna's module (guari/gu_puna.gd: Esper's
## desert module, its rocks, its exclusion grid and its far hash of the town's works, the block's rock in the stones) with the
## wet face's plants in place of the puna's, every one the region's flora module's species (krator/catch_bowl_flora.gd):
##   THE CANOPY    the montane forest on a 13 m lattice to 1 km (the crowns close), then a 26 m one to 2.2 km: `monsoon_canopy` the laurels, `mantis_fig` the strangler figs,
##                 `monsoon_palm` the wax palms (the Andes' cloud forest grows them at 2,000-3,100 m) where the ground is wetter.
##                 STAND-INS: the flora has no cloud-forest laurel, tree fern or epiphyte-laden crown yet (PLAN.md, the owed list);
##                 the monsoon forest's trees are tinted mossier and cooler for it
##   THE CLEARINGS the town's ground (its exclusion) and the pastures the herders keep open (a 380 m field, about a fifth of the
##                 face), where the sward and the understorey's forbs take over
##   THE UNDERSTOREY ferns, shrubs, forbs and fallen logs under the canopy; sedge on the wet ground; nothing on a cliff (the
##                 forest holds to the face's steep ground: trees to 51 degrees, the understorey to 54)
## cover_at(x, z) is the canopy's cover (0..1) for the sward's sampler (tiguantin/tv_sampler.gd: the grass thins under the crowns).

const TREE_R := 1000.0
const TREE_CELL := 13.0
## the far canopy: 1-2.2 km on a 26 m lattice, crowns a third wider, the mid meshes only (the forest does not stop at the ring)
const CANOPY_FAR_R := 2200.0
const CANOPY_FAR_CELL := 26.0

var counts_forest := {"trees": 0, "under": 0}


## the flora's mid-distance buckets start at its hero distance, measured to the bucket's bounds, whose centre is the ring's: a
## ring round the eye would never show them. The canopy's own tag (lv2 near, lv1 far, per tree) keeps the two apart, so its
## far buckets are drawn from the eye out
func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> void:
	super.setup(p_scene, p_ground, p_cam)
	for sp_key: String in ["monsoon_canopy", "mantis_fig", "monsoon_palm"]:
		for part: String in ["_lv1_bark", "_lv1_leaf"]:
			var mmi: Variant = (flora.get("_buckets") as Dictionary).get(sp_key + part)
			if mmi is MultiMeshInstance3D:
				(mmi as MultiMeshInstance3D).visibility_range_begin = 0.0
				(mmi as MultiMeshInstance3D).visibility_range_end = CANOPY_FAR_R + 600.0


## the pastures the herders keep open: 0 in a clearing, 1 in the forest (a 380 m field, about a fifth of the ground open)
func open_at(x: float, z: float) -> float:
	return smoothstep(0.22, 0.44, _vnoise(x, z, 380.0, 71))


## the canopy's cover over a point, for the sward: the forest's own, none on the town's ground or a clearing
func cover_at(x: float, z: float) -> float:
	if _ex_at(x, z):
		return 0.0
	return 0.82 * open_at(x, z)


func _forest_tree(u: float, wet: float, palm: float) -> String:
	if wet > 0.55:
		return "monsoon_palm" if u < 0.5 else ""
	if u < 0.10 + 0.25 * palm:
		return "monsoon_palm"
	if u > 0.72:
		return "mantis_fig"
	return "monsoon_canopy"


func _compute_scrub(p: Vector3) -> Dictionary:
	var tab: Dictionary = FloraScript.SPECIES
	var lists := {}
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var trees := 0
	var under := 0
	# 1. THE CANOPY: the near lattice to TREE_R, then the far one from TREE_R to CANOPY_FAR_R
	trees += _canopy(lists, tab, p, origin, TREE_CELL, 0.0, TREE_R, 61, 1.0)
	trees += _canopy(lists, tab, p, origin, CANOPY_FAR_CELL, TREE_R, CANOPY_FAR_R, 67, 1.35)
	# 2. THE UNDERSTOREY
	var n := int(ceil(SCRUB_R / 4.0))
	var ci := int(floor(p.x / 4.0))
	var cj := int(floor(p.z / 4.0))
	var s2 := SCRUB_R * SCRUB_R
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 63, i, j)
			var x := (float(i) + KRand.unit(h)) * 4.0
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * 4.0
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > s2:
				continue
			if _ex_at(x, z) or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
				continue
			var wet := float(ground.wet_at(x, z))
			var stand := open_at(x, z)
			var dens: float = 0.30 + 0.45 * stand + 0.2 * smoothstep(0.3, 0.7, wet)
			if KRand.unit(KRand.mix32(h + 2)) > dens:
				continue
			var g := height_at(x, z)
			if Vector2(height_at(x + 3.0, z) - g, height_at(x, z + 3.0) - g).length() / 3.0 > 1.4:
				continue
			var us := KRand.unit(KRand.mix32(h + 3))
			var sp_key := ""
			if wet > 0.45:
				sp_key = "bobby_sedge" if us < 0.6 else "monsoon_fern"
			elif stand < 0.5:
				sp_key = "monsoon_forb" if us < 0.5 else ("bobby_sedge" if us < 0.8 else "")
			else:
				sp_key = "monsoon_fern" if us < 0.46 else ("monsoon_shrub" if us < 0.72 else ("monsoon_forb" if us < 0.92 else ("fallen_log" if us < 0.97 else "")))
			if sp_key == "" or not tab.has(sp_key):
				continue
			var sp: Dictionary = tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), KRand.unit(KRand.mix32(h + 5)))
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.08)).scaled(Vector3(cr, hh, cr))
			var sh := 0.84 + 0.24 * KRand.unit(KRand.mix32(h + 8))
			FloraScript._push_species_inst(lists, sp_key, "u", b, Vector3(x - origin.x, g - origin.y - 0.08, z - origin.z), Color(sh * 0.9, sh * 1.04, sh * 0.9))
			under += 1
	var bufs := {}
	for bid: String in lists.keys():
		bufs[bid] = PackedFloat32Array(lists[bid])
	return {"origin": origin, "bufs": bufs, "count": trees + under, "trees": trees, "under": under, "clusters": 0}


## one lattice of the canopy: a tree a cell (cell m) between r0 and r1 of p, its crown scaled by crown_k
func _canopy(lists: Dictionary, tab: Dictionary, p: Vector3, origin: Vector3, cell: float, r0: float, r1: float, salt: int, crown_k: float) -> int:
	var trees := 0
	var r2 := r1 * r1
	var q2 := r0 * r0
	var n := int(ceil(r1 / cell))
	var ci := int(floor(p.x / cell))
	var cj := int(floor(p.z / cell))
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + salt, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * cell
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * cell
			var dd := (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
			if dd > r2 or dd < q2:
				continue
			var stand := open_at(x, z)
			if KRand.unit(KRand.mix32(h + 2)) > 0.86 * stand:
				continue
			if _ex_at(x, z) or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
				continue
			var g := height_at(x, z)
			if Vector2(height_at(x + 4.0, z) - g, height_at(x, z + 4.0) - g).length() / 4.0 > 1.25:   # the cloud forest holds to the face's steep ground, to about 51 degrees
				continue
			var wet := float(ground.wet_at(x, z))
			var sp_key := _forest_tree(KRand.unit(KRand.mix32(h + 3)), wet, smoothstep(0.4, 0.8, _vnoise(x, z, 240.0, 73)))
			if sp_key == "" or not tab.has(sp_key):
				continue
			var sp: Dictionary = tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), 0.15 + 0.7 * KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), 0.15 + 0.7 * KRand.unit(KRand.mix32(h + 5))) * crown_k
			if sp_key == "monsoon_palm":
				hh *= 1.25        # the wax palm stands taller and thinner than the lowland palm
				cr *= 0.75
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.07)).scaled(Vector3(cr, hh, cr))
			var sh := 0.80 + 0.22 * KRand.unit(KRand.mix32(h + 8))
			# mossier and cooler than the lowland forest: the cloud's green
			var col := Color(sh * 0.86, sh * 1.02, sh * 0.90)
			var d2: float = (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
			var tag := "lv2" if d2 <= FloraScript.HERO_DIST * FloraScript.HERO_DIST else "lv1"
			FloraScript._push_species_inst(lists, sp_key, tag, b, Vector3(x - origin.x, g - origin.y - 0.1, z - origin.z), col)
			trees += 1
	return trees


func _apply(res: Dictionary) -> void:
	super._apply(res)
	if res.has("scrub"):
		counts_forest["trees"] = int((res["scrub"] as Dictionary).get("trees", 0))
		counts_forest["under"] = int((res["scrub"] as Dictionary).get("under", 0))

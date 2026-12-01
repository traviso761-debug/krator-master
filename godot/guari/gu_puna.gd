extends "res://esper/es_desert.gd"
## The puna round Guari (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1). Esper's desert module (esper/es_desert.gd: the
## region's boulders, the stone fields, the outcrops, the worker-thread rings) with the plateau's own plants in place of the
## desert scrub, every one a species of the region's flora module (krator/catch_bowl_flora.gd), its meshes and LOD buckets,
## placed by the bake's climate and rock (ground.json's clim: the rain, the temperature at the ground's own height, the block):
##   THE OPEN PUNA     ichu (`savanna_grass`, the golden bunchgrass) a stride or two apart in clumps, thinning with the cold up
##                     the blocks; yareta (`shear_cushion`) in lumpy clusters of three to seven domes, as it grows, most on the
##                     rocky ground; poppies; the giant puya (`giant_puya`) in its own stands where a 600 m field says so.
##                     The tola (`tola`, krator/catch_bowl_flora.gd's own: the resinous dark-olive dome of fine scale leaves)
##                     in its tolares, patches on a 320 m field over the dry, milder ground, thinning out with the cold;
##                     three LODs, each plant tagged by its distance from the eye when the ring is built (TOLA_LODS)
##   THE BOFEDALES     the cushion bogs along the streams and round the lagunas (the wet field): sedge (`bobby_sedge`),
##                     cushions, poppies; nothing in a laguna's water
##   THE ROCKY SLOPES  the megabreccia's block faces: queñua (`gate_krummholz`, the twisted Polylepis) in sheltered stands,
##                     puya, yareta clusters in the rock, a tola here and there on the gentler faces, thin ichu; nothing on a cliff
##   THE STONES        the stone fields round the eye take their block's rock (the ground shader's lithology palette)
## Placed in Guari's frame by core/rand's hashes (KRand), never on the capital's ground once the town is laid (G6: the
## exclusion grid is empty until then).

const PUNA_R := 230.0
const PUNA_CELL := 3.0
## the stones' colours by the block's rock (the ground shader's litho_colour, as instance colours)
const LITHO := [Color(0.34, 0.38, 0.46), Color(0.80, 0.78, 0.73), Color(0.64, 0.33, 0.18), Color(0.58, 0.47, 0.35), Color(0.22, 0.22, 0.25)]

var counts := {"yareta_clusters": 0, "on_cliffs": 0, "tola": 0, "tola_lods": {}}


## G1 has no town: an empty exclusion grid (the town's lots, platforms, canals and roads go in it in G6)
func _build_exclusion() -> void:
	ex_n = int(2.0 * EX_HALF / EX_CELL)
	ex.resize(ex_n * ex_n)
	ex.fill(0)


func _litho(x: float, z: float) -> Color:
	var c: Vector3 = ground.call("clim_at", x, z)
	var u: float = c.z
	var k := 0 if u < 0.28 else (1 if u < 0.45 else (2 if u < 0.62 else (3 if u < 0.86 else 4)))
	return LITHO[k]


## the ground under a boulder's foot: its block's rock
func surface_tint_at(x: float, z: float) -> Color:
	return _litho(x, z)


## the rocks and the stones keep out of the lagunas
func rock_allowed_at(x: float, z: float) -> bool:
	return super.rock_allowed_at(x, z) and (ground.call("lake_at", x, z) as Dictionary).is_empty()


func _puna_species(x: float, z: float, u: float, wet: float, slope: float, cold: float) -> String:
	if wet > 0.35:
		# the bofedal: sedge and cushions on the bog, poppies on its drier hummocks
		if u < 0.52:
			return "bobby_sedge"
		if u < 0.88:
			return "shear_cushion"
		return "alpine_poppy"
	if slope > 0.95:
		return ""
	if slope > 0.30:
		# the block faces: queñua's twisted stands where they are sheltered, puya, yareta in the rock, thin ichu
		if u > 0.88 and cold < 0.7:
			return "gate_krummholz"
		if u > 0.79:
			return "giant_puya"
		if u > 0.73:
			return "shear_cushion"
		if u > 0.62 and cold < 0.75 and slope < 0.6:
			return "tola"
		return "savanna_grass" if u < 0.40 else ""
	var puya_stand: float = smoothstep(0.66, 0.82, _vnoise(x, z, 600.0, 31))
	if u > 1.0 - 0.06 * puya_stand:
		return "giant_puya"
	# the tolares: the shrub in patches over the dry, milder puna, a third of the ground where the field is strongest
	var tolar: float = smoothstep(0.48, 0.70, _vnoise(x, z, 320.0, 47)) * (1.0 - smoothstep(0.12, 0.35, wet)) * (1.0 - smoothstep(0.55, 0.9, cold))
	if u > 0.55 and u < 0.55 + 0.34 * tolar:
		return "tola"
	if u < 0.93 - 0.25 * cold:
		return "savanna_grass"
	if u < 0.955:
		return "shear_cushion"
	return "alpine_poppy"


## the ring of plants round the camera (the desert module's scrub ring, with the puna's density, its climate and its colours)
func _compute_scrub(p: Vector3) -> Dictionary:
	var sp_tab: Dictionary = FloraScript.SPECIES
	var lists := {}
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var n := int(ceil(PUNA_R / PUNA_CELL))
	var ci := int(floor(p.x / PUNA_CELL))
	var cj := int(floor(p.z / PUNA_CELL))
	var r2 := PUNA_R * PUNA_R
	var count := 0
	var clusters := 0
	var tolas := 0
	var tola_lods := {}
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 57, i, j)
			var x := (float(i) + KRand.unit(h)) * PUNA_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * PUNA_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2:
				continue
			var wet := float(ground.wet_at(x, z))
			# the climate: the cover thins with the cold (the ground's own temperature, from the bake) and the dry
			var cl: Vector3 = ground.call("clim_at", x, z)
			var cover := 1.0
			var cold := 0.0
			if cl.x >= 0.0:
				cover = smoothstep(-4.0, 5.0, cl.y) * smoothstep(250.0, 700.0, cl.x)
				cold = 1.0 - smoothstep(-2.0, 6.0, cl.y)
			# the ichu in clumps over the open ground (a 60 m field), dense on the bog
			var clump := _vnoise(x, z, 60.0, 19)
			var dens: float = (0.42 + 0.45 * smoothstep(0.25, 0.70, clump)) * (0.25 + 0.75 * cover) + 0.30 * smoothstep(0.30, 0.65, wet)
			if KRand.unit(KRand.mix32(h + 2)) > dens:
				continue
			if _ex_at(x, z) or wet > 0.97 or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
				continue
			var g := height_at(x, z)
			var slope := Vector2(height_at(x + 3.0, z) - g, height_at(x, z + 3.0) - g).length() / 3.0
			var sp_key := _puna_species(x, z, KRand.unit(KRand.mix32(h + 3)), wet, slope, cold)
			if sp_key == "" or not sp_tab.has(sp_key):
				continue
			var sp: Dictionary = sp_tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), KRand.unit(KRand.mix32(h + 5)))
			if sp_key == "savanna_grass":
				# the ichu is a tussock to the knee or the waist, not the savanna's head-high grass
				hh *= 0.62
				cr *= 0.70
			var sh := 0.84 + 0.28 * KRand.unit(KRand.mix32(h + 8))
			# the ichu dries gold on the dry ground and stays greener by the bog
			var col := Color(sh, sh, sh)
			if sp_key == "savanna_grass":
				col = Color(sh * 1.08, sh * (0.94 + 0.10 * wet), sh * (0.70 + 0.16 * wet))
			var tag := "lv2" if str(sp["tier"]) == "tree" else "u"
			if sp_key == "tola":
				# its level by its distance from the eye (the ring is rebuilt as the eye moves)
				var dd := sqrt((x - p.x) * (x - p.x) + (z - p.z) * (z - p.z))
				for L_v: Variant in FloraScript.TOLA_LODS:
					if dd >= float((L_v as Array)[1]):
						tag = String((L_v as Array)[0])
				tola_lods[tag] = int(tola_lods.get(tag, 0)) + 1
				tolas += 1
				# resin-dark olive, some yellower
				var ol := 0.86 + 0.26 * KRand.unit(KRand.mix32(h + 9))
				col = Color(sh * ol, sh * (0.94 + 0.08 * ol), sh * 0.82)
			if sp_key == "shear_cushion" and wet < 0.35:
				# YARETA: a lumpy cluster of three to seven domes, lime green, grown together round the first (a cushion
				# centuries old), each dome seated on the ground under it
				var nd := 3 + int(KRand.unit(KRand.mix32(h + 11)) * 5.0)
				var big := 0.9 + 0.9 * KRand.unit(KRand.mix32(h + 12))
				for q in range(nd):
					var hq := KRand.mix32(h + 20 + q * 5)
					var ang := KRand.unit(hq) * TAU
					var rr := 0.0 if q == 0 else big * (0.45 + 0.55 * KRand.unit(KRand.mix32(hq + 1)))
					var qx := x + cos(ang) * rr
					var qz := z + sin(ang) * rr
					var s := big * (1.0 if q == 0 else 0.55 + 0.35 * KRand.unit(KRand.mix32(hq + 2)))
					var bq := Basis(Vector3.UP, KRand.unit(KRand.mix32(hq + 3)) * TAU).scaled(Vector3(s * 1.25, s * 0.75, s * 1.25))
					var gq := height_at(qx, qz)
					var lime := 0.9 + 0.2 * KRand.unit(KRand.mix32(hq + 4))
					FloraScript._push_species_inst(lists, sp_key, tag, bq, Vector3(qx - origin.x, gq - origin.y - 0.12 * s, qz - origin.z), Color(0.95 * lime, 1.30 * lime, 0.55 * lime))
					count += 1
				clusters += 1
				continue
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.08)).scaled(Vector3(cr, hh, cr))
			FloraScript._push_species_inst(lists, sp_key, tag, b, Vector3(x - origin.x, g - origin.y - 0.06, z - origin.z), col)
			count += 1
	var bufs := {}
	for bid: String in lists.keys():
		bufs[bid] = PackedFloat32Array(lists[bid])
	return {"origin": origin, "bufs": bufs, "count": count, "clusters": clusters, "tola": tolas, "tola_lods": tola_lods}


func _apply(res: Dictionary) -> void:
	super._apply(res)
	if res.has("scrub"):
		counts["yareta_clusters"] = int((res["scrub"] as Dictionary).get("clusters", 0))
		counts["tola"] = int((res["scrub"] as Dictionary).get("tola", 0))
		counts["tola_lods"] = (res["scrub"] as Dictionary).get("tola_lods", {})


## the stones round the eye, in their block's rock (the desert module's stone ring, its colours from the bake's lithology)
func _compute_stones(p: Vector3) -> Dictionary:
	var res: Dictionary = super._compute_stones(p)
	var xfs: Array = res["xfs"]
	var cols: Array = res["cols"]
	for k in range(xfs.size()):
		for q in range((xfs[k] as Array).size()):
			var o: Vector3 = ((xfs[k] as Array)[q] as Transform3D).origin
			var lc: Color = _litho(o.x, o.z)
			var shade: float = (((cols[k] as Array)[q]) as Color).r / 0.45
			(cols[k] as Array)[q] = Color(lc.r * shade, lc.g * shade, lc.b * shade)
	return res

extends "res://esper/es_desert.gd"
## The puna round Guari (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1). Esper's desert module (esper/es_desert.gd: the
## region's boulders, the stone fields, the outcrops, the worker-thread rings) with the plateau's own plants in place of the
## desert scrub, every one a species of the region's flora module (krator/catch_bowl_flora.gd), its meshes and LOD buckets:
##   THE OPEN PUNA     ichu (`savanna_grass`, the golden bunchgrass) a stride or two apart in clumps, yareta
##                     (`shear_cushion`), poppies, and the giant puya (`giant_puya`) in its own stands where a 600 m field
##                     says so. No tola yet: the region's flora has no low resinous shrub (its saltbush and broom both draw
##                     as little fan-crowned trees on the GPU), so the tola waits for a native mesh (PLAN-PLATEAU.md, G1)
##   THE BOFEDALES     the cushion bogs along the streams (ground.json's wet field): sedge (`bobby_sedge`), cushions, poppies
##   THE ROCKY SLOPES  queñua (`gate_krummholz`, the twisted Polylepis), puya and thin ichu on the steep ground
## Placed in Guari's frame by core/rand's hashes (KRand), never on the capital's ground once the town is laid (G6: the
## exclusion grid is empty until then).

const PUNA_R := 230.0
const PUNA_CELL := 3.0


## G1 has no town: an empty exclusion grid (the town's lots, platforms, canals and roads go in it in G6)
func _build_exclusion() -> void:
	ex_n = int(2.0 * EX_HALF / EX_CELL)
	ex.resize(ex_n * ex_n)
	ex.fill(0)


## the puna's ground under a boulder's foot: brown volcanic soil
func surface_tint_at(_x: float, _z: float) -> Color:
	return Color(0.50, 0.40, 0.30)


func _puna_species(x: float, z: float, u: float, wet: float, slope: float) -> String:
	if wet > 0.35:
		# the bofedal: sedge and cushions on the bog, poppies on its drier hummocks
		if u < 0.52:
			return "bobby_sedge"
		if u < 0.88:
			return "shear_cushion"
		return "alpine_poppy"
	if slope > 0.30:
		# the rocky slopes: queñua's twisted stands where they are sheltered, puya, thin ichu
		if u > 0.86:
			return "gate_krummholz"
		if u > 0.76:
			return "giant_puya"
		return "savanna_grass" if u < 0.45 else ""
	var puya_stand: float = smoothstep(0.66, 0.82, _vnoise(x, z, 600.0, 31))
	if u > 1.0 - 0.06 * puya_stand:
		return "giant_puya"
	if u < 0.86:
		return "savanna_grass"
	if u < 0.95:
		return "shear_cushion"
	return "alpine_poppy"


## the ring of plants round the camera (the desert module's scrub ring, with the puna's density and its colours)
func _compute_scrub(p: Vector3) -> Dictionary:
	var sp_tab: Dictionary = FloraScript.SPECIES
	var lists := {}
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var n := int(ceil(PUNA_R / PUNA_CELL))
	var ci := int(floor(p.x / PUNA_CELL))
	var cj := int(floor(p.z / PUNA_CELL))
	var r2 := PUNA_R * PUNA_R
	var count := 0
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
			# the ichu in clumps over the open ground (a 60 m field), dense on the bog
			var clump := _vnoise(x, z, 60.0, 19)
			var dens: float = 0.42 + 0.45 * smoothstep(0.25, 0.70, clump) + 0.30 * smoothstep(0.30, 0.65, wet)
			if KRand.unit(KRand.mix32(h + 2)) > dens:
				continue
			if _ex_at(x, z) or wet > 0.97:
				continue
			var g := height_at(x, z)
			var slope := Vector2(height_at(x + 3.0, z) - g, height_at(x, z + 3.0) - g).length() / 3.0
			var sp_key := _puna_species(x, z, KRand.unit(KRand.mix32(h + 3)), wet, slope)
			if sp_key == "" or not sp_tab.has(sp_key):
				continue
			var sp: Dictionary = sp_tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), KRand.unit(KRand.mix32(h + 5)))
			if sp_key == "savanna_grass":
				# the ichu is a tussock to the knee or the waist, not the savanna's head-high grass
				hh *= 0.62
				cr *= 0.70
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.08)).scaled(Vector3(cr, hh, cr))
			var sh := 0.84 + 0.28 * KRand.unit(KRand.mix32(h + 8))
			# the ichu dries gold on the dry ground and stays greener by the bog
			var col := Color(sh, sh, sh)
			if sp_key == "savanna_grass":
				col = Color(sh * 1.06, sh * (0.96 + 0.10 * wet), sh * (0.80 + 0.12 * wet))
			var tag := "lv2" if str(sp["tier"]) == "tree" else "u"
			FloraScript._push_species_inst(lists, sp_key, tag, b, Vector3(x - origin.x, g - origin.y - 0.06, z - origin.z), col)
			count += 1
	var bufs := {}
	for bid: String in lists.keys():
		bufs[bid] = PackedFloat32Array(lists[bid])
	return {"origin": origin, "bufs": bufs, "count": count}

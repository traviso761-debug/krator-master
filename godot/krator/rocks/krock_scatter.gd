extends RefCounted
## The rock planner (rock placement research, phase C): pure data, safe on a worker. plan_cell(G, tier, ix, iz, ctx) returns
## the cell's rock records from the ground's own queries and nothing else; the same cell gives the same records whatever
## order the cells are planned in (each slot is hashed from the class's seed and the cell's world-absolute index, never a
## running stream). G is any object with height_at(x, z), wet_at(x, z), lake_at(x, z), clim_at(x, z) (rain mm, temperature C,
## lithology) and rock_colour_at(x, z, clim); bed_at and trail_near are used when it has them (krator/xa_region_ground.gd has
## all of them).
##
## Classes (rocks.json "classes"; each its own lattice, seeded KRand.child(seed, "rocks.<class>")):
##   talus     at the foot of what the ground shader draws as rock: a face (up < 0.80 - slope_shift, es_ground.gdshader's own
##             `rocky` line) within 40 m upslope; the blocks grow with the distance from the face, long axis downslope
##   meadow    sparse, on gentle ground, gated by a 90 m value noise, so ground never reads as a lawn
##   riverbed  where the bake's wet field is over 0.55 and the water no deeper than 0.4 m; flattened, a wet line
##   erratic   lone large boulders on cold flats (under 4 C)
##   outcrop   a tor or an outcrop formation (krock_formation.gd) on a convex crest, along the bedding's strike
##   field     (only by the biomes' rules, opts.lie) stones and clusters of them wherever the soil is stony, as many as it is, in drifts:
##             the repo's own scans (krock_catalog own), in the biome's own rubble, so it needs no licensed pack
## Never on a face, in a keep-out (station boxes: their own builders place their rock, rule 8; town cuts and footprints), on a
## trail's tread, or under water (but the riverbed's shallows). A town whose own ground is known (`cuts`: krator/xa_region_ground.gd
## town_cuts) keeps them off by its weight there, and not by the square it is written in, which is 4 to 6 km wide round a lake
## village. A station whose floors, blocks and pools are known (`squares`: krator/near_ground.gd open_ground) has the land's loose stones
## in its square too (LOOSE), off all of those: the rock it is made of stays its builder's. Seated by the ruins rule: every low support point at or under the ground, then sunk by the class's burial.

const KRand := preload("res://tests/rand/krand.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const Form := preload("res://krator/rocks/krock_formation.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

const NEAR_CELL := 64.0
const FAR_CELL := 256.0
const FACE_UP := 0.80           # es_ground.gdshader: rocky = clamp((0.80 - slope_shift - up) / (0.15 * soft), 0, 1)
const TALUS_REACH := 40.0
const NORMAL_E := 2.0
const TRAIL_PAD := 3.0
const FIELD_UP := 0.77          # (40 degrees: a loose stone rolls off anything steeper)
const LOOSE: Array[String] = ["field", "lone"]     # what lies loose on the land. (The licensed packs' loose classes keep out of a station's square)
const FLOOR_BIN := 32.0         # (krator/near_ground.gd open_ground's)
const TOWN_W := 0.5             # the weight of a town's own ground from which none lies there: some 140 m from its lots, ways and fields


static func cell_m(tier: String) -> float:
	return NEAR_CELL if tier == "near" else FAR_CELL


## the planner's context: the world seed, the data, the drawn world's slope shift (xanadu_open sets 0.15), the keep-outs as
## plain arrays (Rect2 boxes and [x, z, r] discs, scene frame) and the gates (a test turns one off for its negative)
static func make_ctx(world_seed: int, opts := {}) -> Dictionary:
	return {
		"seed": world_seed,
		"D": Cat.data(),
		"slope_shift": float(opts.get("slope_shift", 0.15)),
		"keep_rects": opts.get("keep_rects", []),
		"keep_discs": opts.get("keep_discs", []),
		"cuts": opts.get("cuts", []),
		"squares": opts.get("squares", []),
		"floors": opts.get("floors", {}),
		"waters": opts.get("waters", []),
		"gates": {"face": true, "keep": true, "water": true, "trail": true}.merged(opts.get("gates", {}), true),
		"dens_k": float(opts.get("dens_k", 1.0)),
		"own": bool(opts.get("own", false)),    # the repo's own stones are measured (krock_catalog own): the class "field" is laid, by the rules
		"packs": bool(opts.get("packs", true)), # and the licensed ones: every other class
		"lie": opts.get("lie"),                 # the biomes' rules (krator/biome_lie.gd): each biome's own rock, scree angle and soil. null: by the climate and the bake's rock colour
		# (2026-12-21, the SE basins: Ricochet's range) a place's own weight on a class: a Callable (x, z, cls) -> Vector2(density
		# multiplier, size multiplier), read at each cell's centre (density) and each rock (size); pure, the workers call it.
		# Absent (every other world): no change
		"place_k": opts.get("place_k"),
		"trail_near": opts.get("trail_near"),   # a ground without trail_near: a Callable (x, z) -> Vector2(distance, _) (the Eastern Highlands' trails)
	}


static func normal_at(G: Object, x: float, z: float, e := NORMAL_E) -> Vector3:
	var hl: float = G.call("height_at", x - e, z)
	var hr: float = G.call("height_at", x + e, z)
	var hd: float = G.call("height_at", x, z - e)
	var hu: float = G.call("height_at", x, z + e)
	return Vector3(hl - hr, 2.0 * e, hd - hu).normalized()


## whether a piece r metres about would lie on a trail that is worn into the ground (krator/land_ways.gd): one lies up to the tread's edge, and small ones
## on it are the near ground's own
static func on_way(G: Object, x: float, z: float, r: float) -> bool:
	var ways: Variant = G.get("land_ways")
	return ways != null and absf(float((ways as RefCounted).call("near", x, z, 1.1 + r))) < 1.1 + r


## y: the ground's height there, which a pool is told by
static func kept_out(x: float, z: float, r: float, ctx: Dictionary, cls := "", y := INF) -> bool:
	for b: Rect2 in ctx["keep_rects"]:
		if b.grow(r).has_point(Vector2(x, z)):
			return true
	for d: Array in ctx["keep_discs"]:
		if Vector2(x - float(d[0]), z - float(d[1])).length() < float(d[2]) + r:
			return true
	for c: Dictionary in ctx["cuts"]:
		if (c["box"] as Rect2).has_point(Vector2(x, z)) and XsLakeMount.cut_w(c, x, z) > TOWN_W:
			return true
	for q: Rect2 in ctx["squares"]:
		if q.grow(r).has_point(Vector2(x, z)):
			if cls not in LOOSE:
				return true
			for b: Vector4 in (ctx["floors"] as Dictionary).get(Vector2i(floori(x / FLOOR_BIN), floori(z / FLOOR_BIN)), []):
				if x > b.x - r and x < b.z + r and z > b.y - r and z < b.w + r:
					return true
			for w: Array in ctx["waters"]:
				if y < float(w[1]) + 0.05 and (w[0] as Rect2).grow(r).has_point(Vector2(x, z)):
					return true
			break
	return false


## (geology, cover) from the bake's rock colour and the climate (rocks.json "looks" "rules")
static func look_for(rc: Color, cl: Vector3) -> Array:
	var v := rc.r * 0.299 + rc.g * 0.587 + rc.b * 0.114
	var warm := rc.r - rc.b
	var geo := "granite"
	if rc.a <= 0.0:
		geo = "granite"
	elif v < 0.30:
		geo = "basalt"
	elif warm > 0.18:
		geo = "redsand"
	elif warm > 0.10:
		geo = "sandstone"
	elif v > 0.58:
		geo = "limestone"
	var rain := cl.x
	var t := cl.y
	var cover := "bare"
	if cl.x < 0.0:
		cover = "bare"
	elif t < 1.0:
		cover = "snow"
	elif t > 4.0 and rain > 900.0:
		cover = "moss"
	elif rain < 320.0 and t > 12.0:
		cover = "sand"
	elif t < 6.0 or rain < 600.0:
		cover = "lichen"
	return [geo, cover]


## an approximate soil colour for the skirt (the region has no ground-colour query): sRGB, by the climate
static func soil_srgb(cl: Vector3, rc: Color) -> Color:
	if cl.x < 0.0:
		return Color(0.42, 0.38, 0.30)
	var t := cl.y
	var rain := cl.x
	if t < -1.0:
		return Color(0.82, 0.84, 0.88)
	var dry := Color(0.58, 0.49, 0.37)
	var mid := Color(0.40, 0.36, 0.26)
	var wet := Color(0.27, 0.28, 0.19)
	var c := dry.lerp(mid, smoothstep(250.0, 700.0, rain)).lerp(wet, smoothstep(800.0, 1600.0, rain))
	return c.lerp(rc if rc.a > 0.0 else c, 0.25)


## the instance signal packed in one float (rock_triplanar.gdshader decodes it): value jitter and cover bias 0..1 in 6 bits
## each, the wet line's height over the ground (m, -2..+6.19 in 2 mm steps; null = none) in 12 bits
static func pack_signal(jit01: float, bias01: float, wet_dy: Variant) -> float:
	var jq := clampi(roundi(jit01 * 63.0), 0, 63)
	var bq := clampi(roundi(bias01 * 63.0), 0, 63)
	var wq := 0 if wet_dy == null else clampi(roundi((float(wet_dy) + 2.0) / 0.002), 1, 4095)
	return float(jq * 262144 + bq * 4096 + wq)


static func unpack_signal(f: float) -> Array:
	var pk := roundi(f)
	return [float(pk / 262144) / 63.0, float((pk / 4096) % 64) / 63.0, (null if pk % 4096 == 0 else float(pk % 4096) * 0.002 - 2.0)]


## the cell's records: [{uid, cls, key, mir, set, geo, cover, xf, color, custom, r, h}], key "set/rock" or "F:recipe:geo:seed"
static func plan_cell(G: Object, tier: String, ix: int, iz: int, ctx: Dictionary) -> Array:
	var D: Dictionary = ctx["D"]
	var out: Array = []
	var cm := cell_m(tier)
	var sub := 3 if tier == "near" else 2
	var sc := cm / float(sub)
	var classes: Dictionary = D.get("classes", {})
	for cls: String in classes:
		var C: Dictionary = classes[cls]
		var own := bool(C.get("own", false))
		if str(C.get("tier")) != tier or not bool(ctx.get("own", false) if own else ctx.get("packs", true)) or (own and ctx.get("lie") == null):
			continue
		if C.has("sub"):
			sub = int(C["sub"])
			sc = cm / float(sub)
		var cs := KRand.child(int(ctx["seed"]), "rocks." + cls)
		# dens_k (a test's knob, 1 in the world): more slots taken, so a gate switched off is seen to matter
		var dk := float(ctx.get("dens_k", 1.0))
		if ctx.get("place_k") is Callable:
			dk *= ((ctx["place_k"] as Callable).call((float(ix) + 0.5) * cm, (float(iz) + 0.5) * cm, cls) as Vector2).x
		var p_slot := minf(1.0, float(C["dens_ha"]) * dk * sc * sc / 10000.0)
		for k in sub * sub:
			var h := KRand.hash_ints(cs, [ix, iz, k])
			if KRand.unit(h) >= p_slot:
				continue
			var x := float(ix) * cm + (float(k % sub) + 0.5 + (KRand.unit(KRand.mix32(h ^ 0x68E31DA4)) - 0.5) * 0.8) * sc
			var z := float(iz) * cm + (float(k / sub) + 0.5 + (KRand.unit(KRand.mix32(h ^ 0x1B56C4E9)) - 0.5) * 0.8) * sc
			var par := _try(G, cls, C, x, z, h, ctx, {})
			if par.is_empty():
				continue
			out.append(par)
			var kids: Array = C.get("kids", [0, 0])
			var nk := int(kids[0]) + int(KRand.unit(KRand.mix32(h ^ 0x2C1B3C6D)) * float(int(kids[1]) - int(kids[0]) + 1))
			for j in nk:
				var hk := KRand.hash_ints(cs, [ix, iz, k, j + 1])
				var ang := KRand.unit(hk) * TAU
				var dist := float(par["r"]) * lerpf(0.6, 2.5, KRand.unit(KRand.mix32(hk ^ 0x5F356495)))
				var dn: Vector2 = par["down"]
				var off := Vector2.from_angle(ang) * dist + dn * dist * 0.5
				var kid := _try(G, cls, C, x + off.x, z + off.y, hk, ctx, par)
				if not kid.is_empty():
					out.append(kid)
		sub = 3 if tier == "near" else 2
		sc = cm / float(sub)
	for r: Dictionary in out:
		r.erase("down")
		r.erase("pool")
	return out


static func _try(G: Object, cls: String, C: Dictionary, x: float, z: float, h: int, ctx: Dictionary, par: Dictionary) -> Dictionary:
	var D: Dictionary = ctx["D"]
	var gates: Dictionary = ctx["gates"]
	var shift := float(ctx["slope_shift"])
	var row: Object = (ctx["lie"] as RefCounted).call("row_at", x, z) if ctx.get("lie") != null else null
	var face_up: float = row.get("face") if row != null else FACE_UP - shift
	var u := func(salt: int) -> float: return KRand.unit(KRand.mix32(h ^ salt))
	var gh: float = G.call("height_at", x, z)
	var n := normal_at(G, x, z)
	var up := n.y
	if bool(gates["face"]) and up < face_up:
		return {}
	var rr: Array = C["r"]
	var r_guess := float(rr[1])
	if bool(gates["keep"]) and kept_out(x, z, r_guess, ctx, cls, gh):
		return {}
	if bool(gates["trail"]) and (G.has_method("trail_near") or ctx["trail_near"] is Callable):
		var tn: Vector2 = G.call("trail_near", x, z) if G.has_method("trail_near") else (ctx["trail_near"] as Callable).call(x, z)
		if tn.x < TRAIL_PAD + r_guess or on_way(G, x, z, r_guess):
			return {}
	var L: Dictionary = G.call("lake_at", x, z)
	var depth := (float(L["level"]) - gh) if not L.is_empty() else -INF
	var wet_dy: Variant = null
	if cls == "riverbed":
		if bool(gates["water"]) and depth > 0.4:
			return {}
		if depth > -INF:
			wet_dy = depth + 0.3
	elif bool(gates["water"]) and depth > -0.05:
		return {}
	var downv := Vector2(n.x, n.z)
	var down := downv.normalized() if downv.length() > 1e-4 else Vector2.ZERO
	var cl: Vector3 = G.call("clim_at", x, z)
	var size_k := 1.0
	var is_kid := not par.is_empty()
	# the class's ground
	if not is_kid:
		match cls:
			"talus":
				if up > (float((row.get("scree") as Vector2).x) if row != null else face_up + 0.16):
					return {}
				var dface := INF
				var s := 4.0
				while s <= TALUS_REACH:
					var q := Vector2(x, z) - down * s
					if normal_at(G, q.x, q.y).y < face_up:
						dface = s
						break
					s += 4.0
				if dface == INF:
					return {}
				size_k = 0.6 + 0.8 * dface / TALUS_REACH
				if u.call(0x7A11) > 1.0 - dface / (TALUS_REACH * 1.2):
					return {}
			"meadow":
				if up < 0.9 - shift * 0.5:
					return {}
				if KRand.vnoise(x / 90.0, 0.5, z / 90.0, KRand.child(int(ctx["seed"]), "rocks.meadow.gate")) < 0.58:
					return {}
			"riverbed":
				var wv: float = G.call("wet_at", x, z)
				if wv < 0.55:
					return {}
				if wet_dy == null:
					wet_dy = 0.35
			"field":
				var wet: float = G.call("wet_at", x, z)
				if up < FIELD_UP or wet > 0.55:
					return {}
				var many := (ctx["lie"] as RefCounted).call("grass", x, z, gh, up, wet) as PackedFloat32Array
				var drift := KRand.vnoise(x / 52.0, 0.5, z / 52.0, KRand.child(int(ctx["seed"]), "rocks.field.drift"))
				if u.call(0x7A11) > many[6] * lerpf(0.12, 1.0, smoothstep(0.36, 0.70, drift)):
					return {}
			"erratic":
				if cl.x < 0.0 or cl.y > 4.0 or up < 0.93 - shift * 0.5:
					return {}
			"outcrop":
				if up < 0.75 - shift:
					return {}
				var m := 0.0
				for a in 4:
					var o := Vector2.from_angle(float(a) * PI * 0.5 + 0.4) * 12.0
					m += float(G.call("height_at", x + o.x, z + o.y))
				# a crest convex by 0.8 m over 12 m; a place's density weight over 1 eases it (every slot is already tried for
				# outcrops, so a weight on the slots alone sets none more: se_basins_open.gd RICOCHET_ROCKS, 2026-12-22)
				var need := 0.8
				if ctx.get("place_k") is Callable:
					need /= maxf(1.0, ((ctx["place_k"] as Callable).call(x, z, cls) as Vector2).x)
				if gh - m * 0.25 < need:
					return {}
	var rc: Color = row.get("stone") if row != null else G.call("rock_colour_at", x, z, cl)
	var gc := look_for(rc, cl)
	var own := bool(C.get("own", false))
	var geo: String = "" if own else (gc[0] if row == null else row.get("loose"))
	var cover: String = "" if own else gc[1]
	# the piece and its size
	var key := ""
	var mir: bool = float(u.call(0x3141)) < 0.5 and bool(C.get("mirror", true))
	var meta := {}
	var set_id := ""
	var pool: Array = []
	var target_r: float
	if is_kid:
		target_r = float(par["r"]) * lerpf(0.35, 0.7, u.call(0x1D2F))
	else:
		var uu: float = u.call(0x2E3D)
		target_r = lerpf(float(rr[0]), float(rr[1]), uu * uu) * size_k
	if C.has("recipes"):
		var recs: Array = C["recipes"]
		var recipe := str(recs[int(u.call(0x4B5A) * recs.size()) % recs.size()])
		var seeds := int(((D["recipes"] as Dictionary)[recipe] as Dictionary).get("seeds", 8))
		# a class's pool (rocks.json): the far classes draw from a few layouts a world, so a far block shares a few nodes
		seeds = mini(seeds, int(C.get("pool", seeds)))
		var si := int(u.call(0x5C6B) * seeds) % seeds
		var lay := Form.layout(D, recipe, geo, si)
		if lay.is_empty():
			return {}
		key = "F:%s:%s:%d" % [recipe, geo, si]
		mir = false
		set_id = lay["set"]
		meta = {"r": lay["r"], "h": lay["h"], "sup": lay["sup"]}
	else:
		if own and is_kid:
			pool = par["pool"]
		else:
			for kd: String in C["kinds"]:
				pool.append_array(Cat.rocks_for(D, kd, geo))
		if pool.is_empty():
			return {}
		if own and not is_kid:
			# (each 128 m draws from three of the shapes, so it is three nodes)
			var at1 := KRand.hash_ints(KRand.child(int(ctx["seed"]), "rocks.field.pool"), [floori(x / 128.0), floori(z / 128.0)])
			pool = [pool[posmod(at1, pool.size())], pool[posmod(at1 + 2, pool.size())], pool[posmod(at1 + 5, pool.size())]]
		elif C.has("pool") and pool.size() > int(C["pool"]):
			# the world's few pieces of this class and geology: a window of the list, placed by the world seed
			var n_keep := int(C["pool"])
			var at0 := posmod(KRand.hash_ints(KRand.child(int(ctx["seed"]), "pool." + cls), [KRand.child(0, geo)]), pool.size())
			var kept: Array = []
			for i in n_keep:
				kept.append(pool[(at0 + i) % pool.size()])
			pool = kept
		key = str(pool[int(u.call(0x6D7C) * pool.size()) % pool.size()])
		set_id = key.get_slice("/", 0)
		var m: Dictionary = (D["meta"] as Dictionary)[key]
		meta = {"r": m["r"], "h": m["h"], "sup": Form.sup_of(D, key, mir)}
	if bool(gates["keep"]) and kept_out(x, z, target_r, ctx, cls, gh):
		return {}
	# the transform: scale (bounded, non-uniform within the set's anisotropy), lean to the ground, yaw by class, tilt, burial
	var mr := maxf(float(meta["r"]), 0.05)
	var s0: float
	if key.begins_with("F:"):
		s0 = clampf(target_r / mr, 0.7, 1.4)
	else:
		var sb := Cat.scale_bounds(D, key)
		s0 = clampf(target_r / mr, sb.x, sb.y)
	if ctx.get("place_k") is Callable:
		s0 *= ((ctx["place_k"] as Callable).call(x, z, cls) as Vector2).y
	var amax := float(((D["sets"] as Dictionary).get(set_id, {}) as Dictionary).get("aniso_max", 1.3))
	var sx := s0 * lerpf(0.8, 1.25, u.call(0x7E8D))
	var sz := s0 * lerpf(0.8, 1.25, u.call(0x8F9E))
	if maxf(sx, sz) / minf(sx, sz) > amax:
		sz = sx * (amax if sz > sx else 1.0 / amax)
	var syr: Array = C.get("sy", [0.7, 1.0])
	var sy := (sx + sz) * 0.5 * lerpf(float(syr[0]), float(syr[1]), u.call(0x9AAF))
	var lean := Basis(Quaternion(Vector3.UP, Vector3.UP.slerp(n, float(C.get("lean", 0.5))).normalized()))
	var yaw: float = u.call(0xABB0) * TAU
	if cls == "talus" and down != Vector2.ZERO:
		yaw = atan2(down.x, down.y) + (u.call(0xBCC1) - 0.5) * deg_to_rad(70.0)
	elif cls == "outcrop" and G.has_method("bed_at"):
		var bd: Vector2 = G.call("bed_at", x, z)
		if bd.length() > 1e-3:
			yaw = atan2(bd.x, bd.y) + PI * 0.5 + (u.call(0xBCC1) - 0.5) * deg_to_rad(40.0)
	var ta: float = u.call(0xCDD2) * TAU
	var tilt := Basis(Vector3(cos(ta), 0.0, sin(ta)), deg_to_rad(float(C.get("tilt_deg", 15))) * float(u.call(0xDEE3)))
	var rot := Basis.IDENTITY
	var r_world := mr * maxf(sx, sz)
	if own and r_world < float(D.get("small_any_rotation_r", 0.9)) and u.call(0xEFF4) < 0.6:
		# (a scan's belly is flat and its back round: overturned it lay in the turf like a saucer. So any side to the front, and leaning as far as 65 degrees)
		var to_side: float = u.call(0x1111) * TAU
		rot = Basis(Vector3(cos(to_side), 0.0, sin(to_side)), deg_to_rad(65.0) * float(u.call(0x2222))) * Basis(Vector3.UP, u.call(0x3333) * TAU)
	elif not key.begins_with("F:") and r_world < float(D.get("small_any_rotation_r", 0.9)) and u.call(0xEFF4) < 0.6:
		rot = Basis(Quaternion(Vector3(u.call(0x1111) - 0.5, u.call(0x2222) - 0.5, u.call(0x3333) - 0.5).normalized(), u.call(0x4444) * TAU))
	var B := lean * Basis(Vector3.UP, yaw) * tilt * rot * Basis.from_scale(Vector3(sx, sy, sz))
	var slope01 := clampf((1.0 - up) / 0.35, 0.0, 1.0)
	var into := -down * (0.25 * r_world * smoothstep(0.24, 0.65, 1.0 - up))
	var px := x + into.x
	var pz := z + into.y
	if into != Vector2.ZERO and normal_at(G, px, pz).y < face_up:
		px = x
		pz = z
	var seat := seat_y(G, B, meta["sup"], px, pz)
	var hs := _height_of(B, meta["sup"])
	var bur: Array = C.get("bury", [0.1, 0.3])
	var bury := hs * lerpf(float(bur[0]), float(bur[1]), slope01)
	var gmin: float = seat["gmin"]
	var y: float = float(seat["y"]) - bury
	var xf := Transform3D(B, Vector3(px, y, pz))
	var rc_lin := (rc if rc.a > 0.0 else Color(0.5, 0.48, 0.45)).srgb_to_linear()
	var soil := soil_srgb(cl, rc).srgb_to_linear() if row == null else ((row.get("scree_c") if cls == "talus" else row.get("floor_c")) as Color).srgb_to_linear()
	if own:
		rc_lin = row.call("stone_of", u.call(0x7777), u.call(0x8888), u.call(0x9999))
		soil = row.call("soil_of", up)
	var bias01: float = u.call(0x5555)
	if cls == "riverbed":
		bias01 = minf(bias01 + 0.25, 1.0)
	return {
		"uid": h, "cls": cls, "key": key, "mir": mir, "set": set_id, "geo": geo, "cover": cover, "xf": xf,
		"color": Color(rc_lin.r, rc_lin.g, rc_lin.b, gmin),
		"custom": Color(soil.r, soil.g, soil.b, pack_signal(u.call(0x6666), bias01, wet_dy)),
		"r": r_world, "h": hs, "down": down, "pool": pool,
	}


static func _height_of(B: Basis, sup: Array) -> float:
	var lo := INF
	var hi := -INF
	for p: Vector3 in sup:
		var y := (B * p).y
		lo = minf(lo, y)
		hi = maxf(hi, y)
	return hi - lo


## the low support points (the lowest 15 % of the rotated rock, at least three) and the seat that puts each at or under the
## ground: y such that max over them of (point y - ground) is 0. {y, gmin, low: [Vector3 offsets]}
## band: the share of the rock's height counted as its foot. Seating takes SEAT_BAND, the audit the narrower AUDIT_BAND, so a
## point at the band's edge (a transform read back in single precision can move it across) is always one the seat counted
const SEAT_BAND := 0.25
const AUDIT_BAND := 0.15


static func low_points(B: Basis, sup: Array, band := SEAT_BAND) -> Array:
	var P: Array = []
	var lo := INF
	var hi := -INF
	for p: Vector3 in sup:
		var q := B * p
		P.append(q)
		lo = minf(lo, q.y)
		hi = maxf(hi, q.y)
	P.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y < b.y)
	var out: Array = []
	for q: Vector3 in P:
		if q.y <= lo + band * (hi - lo) or out.size() < 3:
			out.append(q)
	return out


static func seat_y(G: Object, B: Basis, sup: Array, px: float, pz: float) -> Dictionary:
	var y := INF
	var gmin := INF
	for q: Vector3 in low_points(B, sup):
		var g: float = G.call("height_at", px + q.x, pz + q.z)
		y = minf(y, g - q.y)
		gmin = minf(gmin, g)
	return {"y": y, "gmin": gmin}


## the worst lift of a record's low points over the ground (m; at most 0 when it is seated): the test's audit
static func seat_error(G: Object, rec: Dictionary, D: Dictionary) -> float:
	var xf: Transform3D = rec["xf"]
	var sup: Array
	var key: String = rec["key"]
	if key.begins_with("F:"):
		var p := key.split(":")
		sup = Form.layout(D, p[1], p[2], int(p[3]))["sup"]
	else:
		sup = Form.sup_of(D, key, bool(rec["mir"]))
	var worst := -INF
	for q: Vector3 in low_points(xf.basis, sup, AUDIT_BAND):
		var w := xf.origin + q
		worst = maxf(worst, w.y - float(G.call("height_at", w.x, w.z)))
	return worst

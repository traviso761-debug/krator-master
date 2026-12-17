extends RefCounted
## Mycelial "grass": the sward of hyphal blades over Mycelia's flats. Not a species record (there are far too many
## tufts for records): a layer of its own, a few tuft meshes drawn as MultiMeshes in small tiles that fade out near
## the camera's reach. Each tuft is fine pale blades, white at the root through cream to a faint lilac tip; one
## variant in eight carries glowing tips (the sward's own faint light at night).
##
## Where it grows: every flat cell of the drawn ground (never a wall, never under the pool level), thinned by a broad
## noise into lush stretches and bare patches, damper and denser toward the canyon floors, kept off the trunks and
## mounds of the placed records. A cell's draws come from KRand.cell(SEED, ix, iz) alone.
##
##   var tufts := MyGrass.place(ground, records)    -> {"v|tx|tz": [Transform3D, ...]}, "count", "lit"
##   var m := MyGrass.tuft(v)                       -> {"mesh", "glows"}

const MyMesh := preload("res://mycelia/my_mesh.gd")
const KRand := preload("res://tests/rand/krand.gd")
const MySpecies := preload("res://mycelia/my_species.gd")
const MyGround := preload("res://mycelia/my_ground.gd")

const SEED := 0x4D4752
## One tuft at most per cell (m); the tufts reach 0.35 m round, so a full sward closes.
const CELL := 0.6
## Tile side (m) for the MultiMeshes, and the distance past which a tile is not drawn.
const TILE := 20.0
const REACH := 48.0
## Variants 0..2 plain, 3 with glowing tips.
const VARIANTS := 4
const LIT := 3
## Records whose base the sward keeps off, and how far past their foot.
const KEEP_OFF := 0.25


## One tuft: 16 to 22 blades from a small disc, arching outward. Variant LIT ends each blade in a glowing tip.
static func tuft(v: int) -> Dictionary:
	var r := KRand.Stream.new(KRand.hash_ints(SEED, [v, 0x7F]))
	var B := MyMesh.buf()
	var T := MyMesh.buf()
	var n := 22 + v * 3
	var c_root := MyMesh.lin("#d3cbbd")
	var c_mid := MyMesh.lin("#f7f3ea")
	var c_tip := MyMesh.lin("#e6dcf2")
	var g := MyMesh.lin("#c9a8ff")
	for i in n:
		var a := r.range_f(0.0, TAU)
		var d := sqrt(r.next()) * 0.2
		var out := Vector3(cos(a), 0.0, sin(a))
		var base := out * d + Vector3(0, -0.02, 0)
		var h := r.range_f(0.2, 0.42) * (1.0 + 0.15 * float(v % 3))
		var lean := r.range_f(0.15, 0.45)
		var dir := (Vector3.UP + out * lean).normalized()
		var side := out.rotated(Vector3.UP, PI * 0.5 + r.range_f(-0.5, 0.5))
		var bend := out * h * r.range_f(0.15, 0.4) + Vector3(0, -h * 0.12, 0)
		if v == LIT:
			# the blade to 80%, then its last fifth as the glowing tip
			MyMesh.blade(B, base, dir, h * 0.8, r.range_f(0.03, 0.045), side, bend * 0.64, c_root, c_mid)
			var tip0 := base + dir * h * 0.8 + bend * 0.64
			MyMesh.blade(T, tip0, (dir + bend.normalized() * 0.5).normalized(), h * 0.22, 0.03, side, bend * 0.08, g, g)
		else:
			MyMesh.blade(B, base, dir, h, r.range_f(0.03, 0.05), side, bend, c_root, c_mid.lerp(c_tip, r.next()))
	var parts: Array = [[B, MyMesh.body("organic.fungus.stalk", 0.9, Vector2.ONE, true)]]
	if v == LIT:
		parts.append([T, MyMesh.glow("organic.fungus.stalk", g, 1.4, Vector2.ONE, true)])
	return {"mesh": MyMesh.build(parts), "glows": []}


## The lush field (lush stretches and bare patches, about 16 m across): a noise sampled once on a 2 m lattice and
## read back bilinearly, so the sward's cells do not each pay for three octaves of noise.
const LUSH_STEP := 2.0


static func lush_grid(gx0: float, gz0: float, size: Vector2) -> Dictionary:
	var nx := int(ceil(size.x / LUSH_STEP)) + 2
	var nz := int(ceil(size.y / LUSH_STEP)) + 2
	var a := PackedFloat32Array()
	a.resize(nx * nz)
	for j in nz:
		for i in nx:
			var x := gx0 + float(i) * LUSH_STEP
			var z := gz0 + float(j) * LUSH_STEP
			a[j * nx + i] = smoothstep(-0.45, 0.1, KRand.gfbm(x / 16.0 + 5.3, z / 16.0 - 1.7, 3, SEED ^ 0x33))
	return {"a": a, "nx": nx, "nz": nz, "x0": gx0, "z0": gz0}


static func lush_at(L: Dictionary, x: float, z: float) -> float:
	var a: PackedFloat32Array = L["a"]
	var nx: int = L["nx"]
	var fx := clampf((x - float(L["x0"])) / LUSH_STEP, 0.0, float(nx) - 1.001)
	var fz := clampf((z - float(L["z0"])) / LUSH_STEP, 0.0, float(L["nz"]) - 1.001)
	var i := int(fx)
	var j := int(fz)
	var tx := fx - float(i)
	var tz := fz - float(j)
	var k := j * nx + i
	return lerpf(lerpf(a[k], a[k + 1], tx), lerpf(a[k + nx], a[k + nx + 1], tx), tz)


## The sward's density at (x, z), 0..1, given the lush field there, before the records are kept clear.
static func density(ground: MyGround, lush: float, x: float, z: float) -> float:
	if lush <= 0.0:
		return 0.0
	var n := ground.normal_at(x, z)
	if n.y < 0.8:
		return 0.0
	var y := ground.height_at(x, z)
	if y < ground.pool_y + 0.3:
		return 0.0
	# damper toward the floors: fuller there, a little thinner on the dry mesa tops
	var damp := 0.78 + 0.22 * clampf((-y - 6.0) / 20.0, 0.0, 1.0)
	return lush * damp * smoothstep(0.8, 0.9, n.y)


## The tufts, grouped by variant and tile. Seated on the lowest of the centre and four points 0.16 m round it (the
## blade roots stand 2 cm into the ground, so no root shows on a slope the sward allows).
static func place(ground_in: RefCounted, records: Array) -> Dictionary:
	var ground: MyGround = ground_in
	var gx0 := ground.x0
	var gz0 := ground.z0
	var size := ground.size()
	var L := lush_grid(gx0, gz0, size)
	# the circles to keep off: every record whose base is a trunk, a mound or a stand (not the small ground fungi)
	var keep := {}
	for rec: Dictionary in records:
		var id: String = rec["id"]
		var spec: Dictionary = MySpecies.SPECIES[id]
		if String(spec["habitat"]) in ["wall", "rim"]:
			continue
		var f: float = MySpecies.foot(id, int(rec["form"]), float(rec["s"]))
		if int(spec["forms"]) != 5 and float(spec["radius"]) < 1.0:
			continue
		var p: Vector3 = rec["pos"]
		var k := Vector2i(int(floor((p.x - gx0) / 8.0)), int(floor((p.z - gz0) / 8.0)))
		if not keep.has(k):
			keep[k] = []
		(keep[k] as Array).append(Vector3(p.x, p.z, f + KEEP_OFF))
	var out := {}
	var count := 0
	var lit := 0
	var cx := int(ceil(size.x / CELL))
	var cz := int(ceil(size.y / CELL))
	for iz in cz:
		for ix in cx:
			var r := KRand.Stream.new(KRand.cell(SEED, ix, iz))
			var u0 := r.next()
			if u0 > 0.92:
				continue
			var x := gx0 + (float(ix) + r.range_f(0.05, 0.95)) * CELL
			var z := gz0 + (float(iz) + r.range_f(0.05, 0.95)) * CELL
			var ry := r.range_f(0.0, TAU)
			var s := r.range_f(0.75, 1.3)
			var uv := r.next()
			var lush := lush_at(L, x, z)
			# the cheap test first: the lush field alone bounds the density
			if u0 > lush * 0.92:
				continue
			if not ground.inside(x, z, 1.0):
				continue
			if u0 > density(ground, lush, x, z) * 0.92:
				continue
			var kk := Vector2i(int(floor((x - gx0) / 8.0)), int(floor((z - gz0) / 8.0)))
			var clear := true
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var lst: Variant = keep.get(kk + Vector2i(dx, dz))
					if lst == null:
						continue
					for c: Vector3 in lst:
						if Vector2(x - c.x, z - c.y).length() < c.z:
							clear = false
							break
					if not clear:
						break
				if not clear:
					break
			if not clear:
				continue
			var y0 := ground.height_at(x, z)
			var y := y0
			for k in 4:
				var a := TAU * float(k) / 4.0 + ry
				y = minf(y, ground.height_at(x + cos(a) * 0.16 * s, z + sin(a) * 0.16 * s))
			# a seat more than 0.2 m under its centre is a lip or a pit edge, and one near the pools is wet: no tuft
			if y0 - y > 0.2 or y < ground.pool_y + 0.25:
				continue
			var v := LIT if uv < 0.12 else int(floor((uv - 0.12) / 0.88 * 2.999))
			if v == LIT:
				lit += 1
			var key := "%d|%d|%d" % [v, int(floor((x - gx0) / TILE)), int(floor((z - gz0) / TILE))]
			if not out.has(key):
				out[key] = []
			(out[key] as Array).append(Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
			count += 1
	return {"tiles": out, "count": count, "lit": lit, "keep": keep}
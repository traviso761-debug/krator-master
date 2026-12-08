extends RefCounted
## THE UPLANDS' MAQUIS (the owner, 2026-12-08: "the upland should implement any features from its particular biome station
## that are unimplemented"). The kit's dry zone (biomes/xanadu/src/60-biome-xanadu-floor.js plantDry; the cloud station's
## leeward shoulders, "a second pass on the uplands: denser garrigue") grows four shrubs the flora library never exported:
## lavender, broom, cistus and rosemary, in mounds a metre or two across, some 30% of what it plants. The library
## (godot/data/xanadu-flora, core/world/94-world-export.js) carries only its garrigue tuft for the whole zone, so the sphere's
## dry uplands read as bare tufts. These are those four, built here to the kit's recipes (its sizes, its counts at the hero
## level, its colours, sRGB as the kit writes them), as undergrowth prototypes xanadu/xa_flora.gd adds to its pools:
##   lavender  a grey-green mound (R .5-.9, .7 high) and 8-14 purple flower spikes on it
##   broom     two tufts of upright green rods (.8-1.5 m), yellow pea flowers among them
##   cistus    a dark-green mound (R .7-1.3), pink and white rock-roses with yellow hearts on its skin
##   rosemary  three tufts of dark needle-leaved rods (.6-1.1 m), pale blue flowers
## Two variants each (a seeded draw of the kit's ranges), keyed "ug|xa_<shrub>|a" and "|b" as the library keys its clusters.
## Deterministic (KRand on the variant's seed). Outward faces wind as Godot's primitives do (their arrays are copied).

const KRand := preload("res://tests/rand/krand.gd")
const KINDS := ["xa_lavender", "xa_broom", "xa_cistus", "xa_rosemary"]
const SEED := 0x6d61715

static var _sphere := {}
static var _cyl := {}


## {pkey: {"H", "crown_r", "parts": [{"mesh", "material", "use_colors"}]}} for the four shrubs, two variants each
static func protos() -> Dictionary:
	var out := {}
	var mat := material()
	for ki in range(KINDS.size()):
		for v in range(2):
			var r := _Rng.new(KRand.cell(SEED + ki, v, 0))
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var ext := _build(str(KINDS[ki]), st, r)
			var mesh := st.commit()
			out["ug|%s|%s" % [KINDS[ki], "ab"[v]]] = {"H": ext.y, "crown_r": ext.x, "parts": [{"mesh": mesh, "material": mat, "use_colors": false}]}
	return out


static func material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.9
	m.backlight_enabled = true
	m.backlight = Color(0.12, 0.14, 0.06)
	return m


## the kit's colour helpers (55-biome-xanadu-trees.js): bright (linear scale), shade (towards white or near-black), vary
static func bright(c: Color, k: float) -> Color:
	var l := c.srgb_to_linear()
	return Color(minf(1.0, l.r * k), minf(1.0, l.g * k), minf(1.0, l.b * k)).linear_to_srgb()


static func shade(c: Color, f: float) -> Color:
	return c.lerp(Color.WHITE, f) if f >= 0.0 else c.lerp(Color8(0x12, 0x0f, 0x0a), -f)


static func vary(c: Color, r: _Rng, dh: float, ds: float, dl: float) -> Color:
	return Color.from_hsv(fposmod(c.h + r.rr(-dh, dh), 1.0), clampf(c.s + r.rr(-ds, ds), 0.0, 1.0), clampf(c.v + r.rr(-dl, dl), 0.03, 0.97))


## a primitive's triangles into the tool, transformed, in one colour (the winding kept: a transform with a positive determinant)
static func put(st: SurfaceTool, arr: Array, xf: Transform3D, col: Color) -> void:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var nb := xf.basis.inverse().transposed()
	st.set_color(col)
	for k in I:
		st.set_normal((nb * N[k]).normalized())
		st.add_vertex(xf * V[k])


static func sphere(seg: int, rings: int) -> Array:
	var key := seg * 100 + rings
	if not _sphere.has(key):
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = seg
		s.rings = rings
		_sphere[key] = s.get_mesh_arrays()
	return _sphere[key]


static func rod(seg: int) -> Array:
	if not _cyl.has(seg):
		var c := CylinderMesh.new()
		c.top_radius = 0.0
		c.bottom_radius = 1.0
		c.height = 1.0
		c.radial_segments = seg
		c.rings = 1
		c.cap_top = false
		c.cap_bottom = false
		_cyl[seg] = c.get_mesh_arrays()
	return _cyl[seg]


## a seeded draw (KRand), with the kit's rr / ri / pick
class _Rng:
	var h: int
	func _init(seed: int) -> void:
		h = seed
	func next() -> float:
		h = KRand.mix32(h + 0x9e3779b9)
		return KRand.unit(h)
	func rr(a: float, b: float) -> float:
		return a + (b - a) * next()
	func ri(a: int, b: int) -> int:
		return a + int(next() * (b - a + 1)) % (b - a + 1)
	func pick(a: Array) -> Variant:
		return a[int(next() * a.size()) % a.size()]


static func _build(kind: String, st: SurfaceTool, r: _Rng) -> Vector2:
	match kind:
		"xa_lavender":
			return b_lavender(st, r)
		"xa_broom":
			return b_broom(st, r)
		"xa_cistus":
			return b_cistus(st, r)
	return b_rosemary(st, r)


## a mound: the kit's `lobe`, an ellipsoid half sunk (R across, h high, its centre `y0`)
static func lobe(st: SurfaceTool, R: float, h: float, y0: float, col: Color, yaw: float) -> void:
	put(st, sphere(10, 6), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(R, h, R)), Vector3(0.0, y0, 0.0)), col)

## a flower: the kit's `bloom`, a flattened disc of petals with a heart
static func bloom(st: SurfaceTool, p: Vector3, r: float, col: Color, heart: Color, tilt: Vector2, yaw: float) -> void:
	var b := Basis.from_euler(Vector3(tilt.x, yaw, tilt.y))
	put(st, sphere(6, 3), Transform3D(b.scaled(Vector3(r, r * 0.28, r)), p), col)
	put(st, sphere(5, 2), Transform3D(b.scaled(Vector3(r * 0.32, r * 0.32, r * 0.32)), p + b.y * r * 0.18), heart)

## a tuft: the kit's `clubmoss` (upright rods fanned from one foot), h high, w across
static func tuft(st: SurfaceTool, r: _Rng, foot: Vector3, h: float, w: float, cols: Array, n: int) -> void:
	for k in range(n):
		var a := TAU * (k + r.rr(-0.3, 0.3)) / n
		var lean := r.rr(0.15, 0.55) * (w / maxf(h, 0.1)) * 0.5
		var hh := h * r.rr(0.7, 1.05)
		var b := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, lean)
		var rad := r.rr(0.025, 0.04) * (1.0 + h * 0.3)
		put(st, rod(5), Transform3D(b.scaled(Vector3(rad, hh, rad)), foot + b.y * hh * 0.5), vary(Color(str(r.pick(cols))), r, 0.02, 0.05, 0.05))

static func b_lavender(st: SurfaceTool, r: _Rng) -> Vector2:
	var R := r.rr(0.5, 0.9)
	lobe(st, R, R * 0.7, -0.1, bright(vary(Color("8a9a80"), r, 0.02, 0.06, 0.05), 0.9), r.rr(0.0, TAU))
	var c := bright(vary(Color(str(r.pick(["8a5ad8", "9a6ae0", "7a4ac8", "a888e8"]))), r, 0.02, 0.06, 0.05), 1.15)
	var stem := bright(Color("6a7a58"), 0.9)
	for k in range(r.ri(8, 14)):
		var a := r.rr(0.0, TAU)
		var d := R * r.rr(0.0, 0.8)
		var hh := r.rr(0.45, 0.7)
		var foot := Vector3(cos(a) * d, R * 0.45 - 0.1 - 0.25 * (d / R) * (d / R) * R, sin(a) * d)
		var b := Basis.from_euler(Vector3(r.rr(-0.25, 0.25), r.rr(0.0, TAU), r.rr(-0.25, 0.25)))
		put(st, rod(4), Transform3D(b.scaled(Vector3(0.012, hh * 0.55, 0.012)), foot + b.y * hh * 0.27), stem)
		put(st, sphere(5, 3), Transform3D(b.scaled(Vector3(0.05, hh * 0.24, 0.05)), foot + b.y * hh * 0.74), c)
	return Vector2(R + 0.1, R * 0.6 + 0.7)

static func b_broom(st: SurfaceTool, r: _Rng) -> Vector2:
	var h := r.rr(0.8, 1.5)
	tuft(st, r, Vector3(0.0, -0.05, 0.0), h, h * 1.6, ["4a7a30", "5a8a34"], 11)
	tuft(st, r, Vector3(r.rr(-0.3, 0.3), -0.05, r.rr(-0.3, 0.3)), h * 0.8, h * 1.3, ["4a7a30"], 8)
	var c := bright(Color(str(r.pick(["f8d020", "f0c018", "ffe040"]))), 1.15)
	for k in range(r.ri(10, 18)):
		var p := Vector3(r.rr(-0.6, 0.6) * h * 0.7, h * r.rr(0.4, 1.0), r.rr(-0.6, 0.6) * h * 0.7)
		bloom(st, p, r.rr(0.07, 0.12), c, bright(c, 0.85), Vector2(r.rr(-0.5, 0.5), r.rr(-0.5, 0.5)), r.rr(0.0, TAU))
	return Vector2(h * 0.8, h)

static func b_cistus(st: SurfaceTool, r: _Rng) -> Vector2:
	var R := r.rr(0.7, 1.3)
	var hc := vary(Color(str(r.pick(["5a7a40", "6a8a48"]))), r, 0.02, 0.06, 0.05)
	lobe(st, R, R * 0.75, -0.15, shade(hc, -0.15), r.rr(0.0, TAU))
	# the leaf card's lighter top (the kit's card at R * .5): a second, smaller lobe of the bright leaves
	lobe(st, R * 0.78, R * 0.5, R * 0.18, bright(hc, 1.2), r.rr(0.0, TAU))
	var c := bright(Color(str(r.pick(["f080c0", "ffb0d8", "fff4f8", "e868b0"]))), 1.1)
	for k in range(r.ri(5, 10)):
		var a := r.rr(0.0, TAU)
		var d := R * r.rr(0.2, 0.85)
		var y := -0.15 + R * 0.75 * sqrt(maxf(0.0, 1.0 - (d / R) * (d / R))) + 0.02
		bloom(st, Vector3(cos(a) * d, y, sin(a) * d), r.rr(0.18, 0.3), c, bright(Color("ffe860"), 1.05), Vector2(r.rr(-0.3, 0.3), r.rr(-0.3, 0.3)), r.rr(0.0, TAU))
	return Vector2(R, R * 0.75)

static func b_rosemary(st: SurfaceTool, r: _Rng) -> Vector2:
	var h := r.rr(0.6, 1.1)
	for k in range(3):
		tuft(st, r, Vector3(r.rr(-0.4, 0.4), -0.05, r.rr(-0.4, 0.4)), h * r.rr(0.8, 1.1), h * 1.8, ["3e5a3a", "4a6a44", "5a7a50"], 9)
	var c := bright(Color("a0b0f0"), 1.1)
	for k in range(6):
		bloom(st, Vector3(r.rr(-0.5, 0.5), h * r.rr(0.6, 1.0), r.rr(-0.5, 0.5)), r.rr(0.05, 0.08), c, c, Vector2(r.rr(-0.5, 0.5), 0.0), r.rr(0.0, TAU))
	return Vector2(h * 0.9, h)

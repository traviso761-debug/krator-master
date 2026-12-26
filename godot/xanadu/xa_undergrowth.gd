extends RefCounted
## THE LOW PLANTS OF THE OPEN XANADU, out of real leaves (2026-12-26). What the lattice sets in every 5 m cell round the eye (ov_flora.gd UG_R: ferns, moss,
## cobra lilies, tussocks, the dry hills' lavender, broom, rock rose and rosemary, Opal Valley's own floor) came as the web pages drew it: a mat of ovals gone
## black for a fern's foot, a smooth sphere for a rock rose, a striped stone for the garrigue. Opal's were worse off: a stalk, its cup and its flower are three
## items there, set on one another and coloured by the page as it plants them; here each was strewn by itself, and white.
##
## Each kind is grown here again, in the same place and of the same size, from pictures of the plants themselves (undergrowth/leaves.res,
## godot/tools/bake_undergrowth_leaves.py): fronds that arch from a crown, tussocks of three crossed cards, mounds of sprigs, hummocks of moss. A cluster is one
## mesh and one material (it was three to five), in two builds: past FAR the coarse one, a sixth of the corners, the same plants in the same places.
##
## The lattice lays them on the slope (xa_flora.gd _lay): the feet follow the ground and the plants stand upright. They stood level, and on a hillside half
## of a six-metre cluster hung in the air.
##
## With --soils; --old-clusters: the page's. [G data] but for the material: the meshes are made on the library's worker.

const LEAVES := "res://xanadu/undergrowth/leaves.res"
const PLACES := "res://xanadu/undergrowth/leaves.json"
const SHADER := preload("res://shaders/undergrowth.gdshader")
# (what brings a dry grass's picture, which leans to orange, to straw, a sedge's to green, and so on: the pictures' own light and dark stay)
const STRAW := Color(0.74, 1.02, 0.90)
const SEDGE := Color(0.56, 1.10, 1.05)
const RANK := Color(0.72, 0.96, 0.62)
const OATS := Color(0.84, 1.06, 1.20)
const ROSEMARY := Color(0.60, 0.98, 1.40)
const FAR := 85.0                   # m: past it the coarse build. The lattice is laid again every 50 m of way (XMOVE), so one is never seen nearer than 35
const SALT := 90217

## what is grown again, and in how many shapes
const KINDS := {
	"xa_fern": 3, "xa_giantfern": 2, "xa_moss": 3, "xa_cobra": 3, "xa_meadow": 4, "xa_blood": 3, "xa_garrigue": 4, "xa_box": 2, "xa_reed": 3,
	"xa_lavender": 3, "xa_broom": 2, "xa_cistus": 3, "xa_rosemary": 2,
	"opcushion": 2, "opfern": 3, "opchalice": 2, "opstalk": 2, "optuss": 3, "opglacierlichen": 2, "opicebell": 2, "opsedge": 2, "ophorsetail": 2,
	"opmistbegonia": 2, "opsundew": 2, "opreed": 2, "oppeacockmoss": 2, "opfirebract": 2, "opaditfungus": 2, "opheath": 2, "opcurtain": 2, "opginger": 2,
	"ophyalitebract": 2, "opnacrecap": 2, "opirislily": 2, "opprismribbon": 2,
}

static var _places := {}            # a piece's name -> [u, v, w, h, wide over tall, where across it its foot is]
static var _mat: ShaderMaterial = null


static func wanted() -> bool:
	var a := OS.get_cmdline_user_args()
	return a.has("--soils") and not a.has("--old-clusters") and FileAccess.file_exists(LEAVES)


static func places() -> Dictionary:
	if _places.is_empty():
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
		if doc is Dictionary:
			_places = doc["pieces"]
	return _places


## every kind's shapes, near and coarse: {"protos": key -> prototype (without its material), "by": species -> keys}. On a worker
static func grow(only: Array = []) -> Dictionary:
	places()
	var P := {}
	var B := {}
	for sp: String in (KINDS.keys() if only.is_empty() else only):
		var keys: Array = []
		for k: int in int(KINDS[sp]):
			var key := "ug|%s|n%d" % [sp, k]
			for coarse: bool in [false, true]:
				var s := Sheet.new()
				s.places = _places
				s.coarse = coarse
				s.rng.seed = hash([SALT, sp, k])
				_plant(s, sp, k)
				var m := s.mesh()
				var ab := m.get_aabb()
				P[key + ("|far" if coarse else "")] = {"H": ab.end.y, "crown_r": 0.5 * maxf(ab.size.x, ab.size.z),
					"parts": [{"mesh": m, "material": null, "use_colors": false, "grown": true}]}
			keys.append(key)
		B[sp] = keys
	return {"protos": P, "by": B}


## the grown kinds in place of the library's, for the species it has: on the main thread, after its dressers. Returns what was taken
static func adopt(protos: Dictionary, by_species: Dictionary, grown: Dictionary) -> Dictionary:
	var m := material()
	var n := 0
	var corners := 0
	var kinds := 0
	for sp: String in (grown["by"] as Dictionary).keys():
		if not by_species.has(sp):
			continue
		var rec: Dictionary = by_species[sp]
		kinds += 1
		for old: String in rec["ug"]:
			protos.erase(old)
		for key: String in grown["by"][sp]:
			for k: String in [key, key + "|far"]:
				var pr: Dictionary = grown["protos"][k]
				(pr["parts"] as Array)[0]["material"] = m
				protos[k] = pr
				n += 1
				corners += (pr["parts"][0]["mesh"] as ArrayMesh).surface_get_array_len(0)
		rec["ug"] = grown["by"][sp]
		if rec.has("ug_scale"):
			rec["ug_scale"] = 1.0      # (Opal's items came in their own units; these are in metres)
	return {"kinds": kinds, "protos": n, "corners": corners}


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		var img: Image = load(LEAVES)
		if img != null:
			_mat.set_shader_parameter("leaves", ImageTexture.create_from_image(img))
	return _mat


## ---------------------------------------------------------------- the kinds
## metres, at the lattice's size 1 (it lays them at .5 to 1.4); a tone is a factor on the picture's own colour
static func _plant(s: Sheet, sp: String, k: int) -> void:
	match sp:
		"xa_fern":
			for p: Vector3 in s.spots(4, 2.0, 1.1):
				s.fern(p, s.r(0.75, 1.15), 9, "bracken" if k == 2 else "frond", Color(0.66, 0.70, 0.62))
			for p: Vector3 in s.spots(4, 2.5, 0.8):
				s.fern(p, s.r(0.32, 0.55), 6, "frond", Color(0.80, 0.80, 0.62))
		"xa_giantfern":
			for p: Vector3 in s.spots(2, 1.5, 2.2):
				s.fern(p, s.r(2.0, 2.7), 10, "frond", Color(0.55, 0.62, 0.55))
			for p: Vector3 in s.spots(4, 3.2, 1.2):
				s.fern(p, s.r(0.6, 1.1), 7, "frond", Color(0.70, 0.74, 0.60))
		"xa_moss":
			for p: Vector3 in s.spots(6, 1.6, 0.55):
				s.hummock(p, s.r(0.32, 0.75), s.r(0.10, 0.24), "moss", Color(0.66, 0.74, 0.60))
			for p: Vector3 in s.spots(3, 1.4, 0.7):
				s.tuft(p, s.r(0.30, 0.46), ["garden0", "garden1", "garden2", "garden3"], 2, 0.10, Color(0.86, 0.90, 0.82), 0.3)
			for p: Vector3 in s.spots(5, 1.7, 0.4):
				s.tuft(p, s.r(0.14, 0.26), ["club0", "club1", "club2"], 3, 0.25, Color(0.70, 0.78, 0.62), 0.3)
		"xa_cobra":
			for p: Vector3 in s.spots(3, 0.9, 0.55):
				for q: Vector3 in s.spots(7, 0.24, 0.06):
					s.tuft(p + q, s.r(0.26, 0.68), ["cobra0", "cobra1", "cobra2", "cobra3"], 1, 0.10, Color(0.86, 0.88, 0.80), 0.25)
				s.tuft(p, s.r(0.20, 0.30), ["sedge0", "sedge1"], 3, 0.35, SEDGE, 0.5)
		"xa_meadow":
			for p: Vector3 in s.spots(3 + k % 2, 1.6, 0.8):
				if k < 2:
					s.tussock(p, s.r(0.42, 0.72), ["dry0", "dry1", "dry2"], STRAW)
				else:
					s.tussock(p, s.r(0.42, 0.72), ["rank0", "rank1", "rank2"], RANK)
			for p: Vector3 in s.spots(3, 1.8, 0.5):
				s.tussock(p, s.r(0.26, 0.40), ["sedge0", "sedge1"], SEDGE)
			if k == 3:
				for p: Vector3 in s.spots(2, 1.4, 0.6):
					s.tuft(p, s.r(0.40, 0.55), ["stipa0", "stipa1"], 3, 0.18, Color(0.80, 0.80, 0.76), 1.0)
		"xa_blood":
			for p: Vector3 in s.spots(3, 0.75, 0.55):
				s.tussock(p, s.r(0.70, 1.10), ["themeda"], OATS)
			for p: Vector3 in s.spots(2, 1.0, 0.5):
				s.tussock(p, s.r(0.30, 0.45), ["dry0", "sedge0"], STRAW)
		"xa_garrigue":
			for p: Vector3 in s.spots(2, 1.1, 0.8):
				s.mound(p, s.r(0.22, 0.38), s.r(0.22, 0.34), ["sage0", "sage2", "sage0", "sage1"], 16, 0.34, Color(0.80, 0.82, 0.78))
			for p: Vector3 in s.spots(2, 1.3, 0.7):
				s.tuft(p, s.r(0.28, 0.44), ["heath0", "heath1", "heath2"], 3, 0.12, Color(0.95, 0.92, 0.90), 0.25)
			for p: Vector3 in s.spots(3, 1.4, 0.6):
				s.tussock(p, s.r(0.28, 0.48), ["dry0", "dry1", "dry2"], STRAW)
			if k % 2 == 1:
				for p: Vector3 in s.spots(3, 1.2, 0.5):
					s.tuft(p, s.r(0.10, 0.18), ["lichen0", "lichen1", "lichen2"], 2, 0.10, Color(0.70, 0.72, 0.64), 0.1)
		"xa_box":
			var R := s.r(0.55, 0.75)
			s.mound(Vector3.ZERO, R, R * 1.05, ["leaf0", "leaf1", "leaf0", "needle0"], 110, 0.26, Color(0.72, 0.82, 0.66), 0.5, true)
			for p: Vector3 in s.spots(2, 1.5, 1.3):
				if p.length() > 0.8:
					s.mound(p, s.r(0.30, 0.42), s.r(0.30, 0.42), ["leaf0", "leaf1"], 46, 0.22, Color(0.76, 0.86, 0.68), 0.5, true)
		"xa_reed":
			for p: Vector3 in s.spots(5, 0.8, 0.35):
				s.tuft(p, s.r(1.1, 1.8), ["reed0", "reed2", "reed1"], 3, 0.10, Color(0.80, 0.90, 0.74), 0.8)
		"xa_lavender":
			for p: Vector3 in s.spots(3, 0.95, 0.75):
				s.mound(p, s.r(0.20, 0.30), s.r(0.14, 0.20), ["sage0", "sage2"], 10, 0.26, Color(0.74, 0.78, 0.76))
				for q: Vector3 in s.spots(5, 0.24, 0.12):
					s.tuft(p + q, s.r(0.38, 0.58), ["lavender"], 1, 0.42, Color(1.02, 0.96, 1.10), 0.7)
		"xa_broom":
			for p: Vector3 in s.spots(2, 0.9, 1.0):
				s.mound(p, s.r(0.34, 0.50), s.r(0.60, 0.95), ["broom0", "broom1", "broom2", "needle0"], 30, 0.46, Color(0.86, 0.86, 0.78), 1.2)
		"xa_cistus":
			for p: Vector3 in s.spots(2, 0.95, 1.0):
				s.mound(p, s.r(0.34, 0.52), s.r(0.30, 0.48), ["cistus0", "sage0", "leaf0"] if k != 1 else ["cistus1", "sage2", "leaf1"], 30, 0.33, Color(0.84, 0.86, 0.80), 0.5, true)
		"xa_rosemary":
			for p: Vector3 in s.spots(2, 0.8, 0.8):
				s.mound(p, s.r(0.26, 0.40), s.r(0.34, 0.52), ["needle0", "needle1"], 40, 0.30, ROSEMARY, 1.0)
		# Opal Valley (biomes/opalvalley/src/50-biome-opal-species.js says what each is)
		"opcushion":      # hard rosettes on the moraines, their leaves cased in silica: frost white, violet and ice blue
			for p: Vector3 in s.spots(5, 0.9, 0.34):
				s.mound(p, s.r(0.12, 0.26), s.r(0.08, 0.16), ["lichen0", "lichen1", "lichen2"], 12, 0.17, Color(0.62, 0.70, 0.84))
			for p: Vector3 in s.spots(3, 0.9, 0.3):
				s.tuft(p, s.r(0.12, 0.20), ["star0", "star1"], 2, 0.15, Color(0.78, 0.82, 0.94), 0.4)
		"opfern":         # fronds that go from blue-green to violet, in the falls' mist
			for p: Vector3 in s.spots(3, 0.95, 0.7):
				s.fern(p, s.r(0.38, 0.72), 9, ["prism0", "prism1", "prism2"][s.rng.randi() % 3], Color(0.62, 0.92, 0.82))
			for p: Vector3 in s.spots(2, 1.0, 0.6):
				s.fern(p, s.r(0.35, 0.6), 7, "frond", Color(0.40, 0.72, 0.95))
		"opchalice":      # water-catchers on the warm sinter
			for p: Vector3 in s.spots(4, 0.85, 0.5):
				s.tuft(p, s.r(0.24, 0.46), ["cup0", "cup1", "cup2"], 2, 0.02, Color(0.92, 0.90, 0.92), 0.05)
			if k == 1:
				s.spire(s.spots(1, 0.4, 0.1)[0], s.r(0.9, 1.3), "bracts", Color(0.80, 0.78, 0.80), 0.15)
		"opstalk":        # what stands on a stalk there: pale bracts in tiers over a coral foot
			for p: Vector3 in s.spots(2, 0.6, 0.6):
				s.spire(p, s.r(0.55, 1.05), "bracts", Color(0.80, 0.78, 0.80), 0.15)
			for p: Vector3 in s.spots(3, 0.8, 0.4):
				s.rosette(p, s.r(0.20, 0.34), "nacre", 0.16, Color(0.90, 0.94, 0.96))
		"optuss":         # bunch grass, tawny
			for p: Vector3 in s.spots(3, 0.9, 0.6):
				s.tussock(p, s.r(0.34, 0.62), ["rank0", "rank1", "rank2"] if k == 1 else ["dry0", "dry1", "dry2"], RANK if k == 1 else STRAW)
		"opglacierlichen":
			for p: Vector3 in s.spots(5, 0.7, 0.3):
				s.rosette(p, s.r(0.14, 0.30), ["crust0", "crust1"][s.rng.randi() % 2], 0.10, Color(0.72, 0.80, 0.90))
			for p: Vector3 in s.spots(3, 0.7, 0.3):
				s.tuft(p, s.r(0.10, 0.20), ["lichen0", "lichen2"], 2, 0.1, Color(0.66, 0.74, 0.84), 0.1)
		"opicebell":      # frost blue bells along the meltwater
			for p: Vector3 in s.spots(4, 0.7, 0.35):
				s.tuft(p, s.r(0.34, 0.66), ["lantern0", "lantern1"], 2, 0.03, Color(0.80, 0.86, 0.98), 0.35)
		"opsedge":
			for p: Vector3 in s.spots(4, 0.9, 0.5):
				s.tussock(p, s.r(0.40, 0.72), ["rank1", "sedge0", "sedge1"], Color(0.62, 0.80, 0.78))
		"ophorsetail":    # jointed culms, green-grey
			for p: Vector3 in s.spots(6, 0.8, 0.3):
				s.tuft(p, s.r(0.36, 0.80), ["rush0", "rush1"], 2, 0.05, Color(0.72, 0.84, 0.82), 0.4)
		"opmistbegonia":  # broad silver-teal rosettes
			for p: Vector3 in s.spots(3, 0.8, 0.6):
				s.rosette(p, s.r(0.36, 0.56), "nacre", 0.22, Color(0.92, 1.02, 1.0))
			for p: Vector3 in s.spots(2, 0.7, 0.5):
				s.tuft(p, s.r(0.22, 0.32), ["leaf0", "leaf1"], 2, 0.2, Color(0.62, 0.92, 0.95), 0.3)
		"opsundew":       # crimson and amber, beaded
			for p: Vector3 in s.spots(5, 0.7, 0.26):
				s.tuft(p, s.r(0.13, 0.26), ["sundew"], 2, 0.08, Color(0.90, 0.72, 0.62), 0.1)
			for p: Vector3 in s.spots(2, 0.7, 0.4):
				s.hummock(p, s.r(0.18, 0.32), 0.07, "moss", Color(0.60, 0.70, 0.62))
		"opreed":         # pale plumes in the lakes' margins
			for p: Vector3 in s.spots(4, 0.7, 0.35):
				s.tuft(p, s.r(1.0, 1.6), ["reed0", "reed2"], 2, 0.10, Color(0.86, 0.94, 0.84), 0.8)
			for p: Vector3 in s.spots(3, 0.7, 0.35):
				s.tuft(p, s.r(1.0, 1.5), ["stipa0", "stipa1"], 2, 0.16, Color(0.78, 0.78, 0.78), 1.0)
		"oppeacockmoss":  # blue-emerald hummocks
			for p: Vector3 in s.spots(5, 0.9, 0.4):
				s.hummock(p, s.r(0.20, 0.46), s.r(0.10, 0.20), ["crust0", "crust1"][s.rng.randi() % 2], Color(0.13, 0.42, 0.62))
			for p: Vector3 in s.spots(3, 0.9, 0.4):
				s.tuft(p, s.r(0.12, 0.22), ["club0", "club2"], 2, 0.2, Color(0.46, 0.80, 0.92), 0.3)
		"opfirebract":    # copper and teal, on the canyon's rims
			for p: Vector3 in s.spots(3, 0.6, 0.4):
				s.tuft(p, s.r(0.28, 0.50), ["trumpet", "spiky"], 2, 0.05, Color(0.96, 0.86, 0.78), 0.1)
		"opaditfungus":
			for p: Vector3 in s.spots(3, 0.6, 0.36):
				s.tuft(p, s.r(0.18, 0.34), ["lobed"], 2, 0.06, Color(0.92, 0.94, 1.0), 0.05)
		"opheath":        # milky lavender heather
			for p: Vector3 in s.spots(4, 0.8, 0.45):
				s.tuft(p, s.r(0.24, 0.42), ["heath0", "heath1", "heath2"], 3, 0.12, Color(1.02, 0.96, 1.20), 0.25)
		"opcurtain":      # a liverwort's aprons on wet ledges
			for p: Vector3 in s.spots(4, 0.8, 0.4):
				s.hummock(p, s.r(0.22, 0.44), s.r(0.06, 0.13), "moss", Color(0.42, 0.80, 1.60))
			for p: Vector3 in s.spots(3, 0.8, 0.3):
				s.hummock(p, s.r(0.14, 0.26), s.r(0.04, 0.08), "crust1", Color(0.24, 0.50, 0.44))
		"opginger":       # crimson and jade spikes where the valley meets the Rift
			for p: Vector3 in s.spots(3, 0.65, 0.45):
				s.tuft(p, s.r(0.62, 1.10), ["plume0", "plume1", "plume2"], 2, 0.04, Color(0.92, 0.52, 0.50), 0.4)
		"ophyalitebract":
			for p: Vector3 in s.spots(3, 0.6, 0.4):
				s.tuft(p, s.r(0.22, 0.42), ["spiky"], 2, 0.05, Color(0.78, 0.88, 1.05), 0.05)
		"opnacrecap":
			for p: Vector3 in s.spots(4, 0.6, 0.36):
				s.tuft(p, s.r(0.16, 0.30), ["lobed", "trumpet"], 2, 0.05, Color(0.90, 0.96, 1.0), 0.05)
		"opirislily":     # one opal bloom over its leaves
			for p: Vector3 in s.spots(2, 0.4, 0.4):
				s.rosette(p + Vector3(0.0, s.r(0.16, 0.30), 0.0), s.r(0.14, 0.20), "lily", 0.30, Color(0.74, 0.74, 0.78), p)
				s.rosette(p, s.r(0.22, 0.34), "nacre", 0.20, Color(0.80, 0.90, 0.90))
		"opprismribbon":
			for p: Vector3 in s.spots(3, 0.6, 0.4):
				s.tuft(p, s.r(0.40, 0.70), ["stipa0", "stipa1", "rush0"], 2, 0.15, Color(0.60, 0.86, 0.84), 1.0)


## ---------------------------------------------------------------- one cluster's mesh
## a point is given with its plant's foot: the shader sinks a far plant into it, and sways it from there
class Sheet:
	const TONE := 0.4      # (a mesh's colour is held to 1; the shader gives back the rest: undergrowth.gdshader TONE)
	var places := {}
	var coarse := false
	var rng := RandomNumberGenerator.new()
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var T := PackedVector2Array()
	var O := PackedVector2Array()
	var C := PackedColorArray()
	var F := PackedFloat32Array()
	var I := PackedInt32Array()

	func r(a: float, b: float) -> float:
		return rng.randf_range(a, b)

	## a plant's own numbers: it takes one from the cluster's, so the coarse build, which leaves cards out, sets the same plants in the same places
	func own_rng(sd := -1) -> RandomNumberGenerator:
		var g := RandomNumberGenerator.new()
		g.seed = rng.randi() if sd < 0 else sd
		return g

	## n places within `wide` metres of the middle, no two nearer than `gap`
	func spots(n: int, wide: float, gap: float) -> Array:
		var out: Array = []
		for _t in n * 14:
			if out.size() == n:
				break
			var a := rng.randf() * TAU
			var p := Vector3(cos(a), 0.0, sin(a)) * (wide * sqrt(rng.randf()))
			var free := true
			for q: Vector3 in out:
				free = free and p.distance_to(q) >= gap
			if free:
				out.append(p)
		if out.is_empty():
			out.append(Vector3.ZERO)
		return out

	func put(p: Vector3, n: Vector3, uv: Vector2, open: float, c: Color, foot: Vector3, sway: float) -> void:
		V.append(p)
		N.append(n)
		T.append(uv)
		O.append(Vector2(open, 0.0))
		C.append(Color(c.r * TONE, c.g * TONE, c.b * TONE))
		F.append_array(PackedFloat32Array([foot.x, foot.y, foot.z, sway]))

	## the last rows * cols points joined, row by row
	func weave(cols: int, rows: int) -> void:
		var a := V.size() - cols * rows
		for j in rows - 1:
			for i in cols - 1:
				var q := a + j * cols + i
				I.append_array([q, q + cols, q + 1, q + 1, q + cols, q + cols + 1])

	func shade(tone: Color, k: float) -> Color:
		return Color(tone.r * k, tone.g * k, tone.b * k)

	func own(g: RandomNumberGenerator, tone: Color, f: float) -> Color:
		var k := g.randf_range(1.0 - f, 1.0 + f)
		var w := g.randf_range(-0.5 * f, 0.5 * f)
		return Color(tone.r * k * (1.0 + w), tone.g * k, tone.b * k * (1.0 - w))

	## a fern: fronds round a crown, the inner ones steep and the outer ones arching down to the ground
	func fern(at: Vector3, long: float, fronds: int, piece: String, tone: Color) -> void:
		var g := own_rng()
		var turn := g.randf() * TAU
		var foot := at + Vector3(0.0, -0.04, 0.0)
		for q in fronds:
			var u := (q + 0.5) / fronds
			var yaw := turn + q * 2.39996 + g.randf_range(-0.25, 0.25)
			var L := long * lerpf(0.80, 1.10, g.randf()) * (0.72 if u < 0.2 else 1.0)
			var rise := lerpf(1.36, 0.72, u) + g.randf_range(-0.10, 0.10)
			var droop := g.randf_range(1.00, 1.55)
			var c := own(g, tone, 0.16)
			if g.randf() < 0.10:      # an old one
				c = Color(tone.r * 1.35, tone.g * 0.86, tone.b * 0.7)
			var roll := g.randf_range(-0.35, 0.35)
			var flip := g.randf() < 0.5
			if coarse and q % 2 == 1:
				continue
			frond(foot, yaw, L, rise, droop, piece, c, roll, flip)

	func frond(foot: Vector3, yaw: float, L: float, rise: float, droop: float, piece: String, tone: Color, roll: float, flip: bool) -> void:
		var e: Array = places[piece]
		var segs := 2 if coarse else 5
		var cols := 2 if coarse else 3
		var d := Vector3(cos(yaw), 0.0, sin(yaw))
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		var half := 0.5 * L * float(e[4]) * (1.5 if coarse else 1.0)
		var p := foot
		for i in segs + 1:
			var t := float(i) / segs
			if i > 0:
				var am := rise - droop * pow(t - 0.5 / segs, 1.2)
				p += (d * cos(am) + Vector3.UP * sin(am)) * (L / segs)
			var a := rise - droop * pow(t, 1.2)
			var along := d * cos(a) + Vector3.UP * sin(a)
			var across := side.rotated(along, roll * t)
			var up := along.cross(across)
			if up.y < 0.0 or (absf(up.y) < 0.02 and up.dot(d) > 0.0):
				up = -up
			for c in cols:
				var s := float(c) / (cols - 1) * 2.0 - 1.0
				var q := p + across * (s * half) - up * (absf(s) * half * 0.22)
				put(q, (up + across * (s * 0.45) + Vector3.UP * 0.55).normalized(), Vector2(float(e[0]) + float(e[2]) * (0.5 + 0.5 * (-s if flip else s)), float(e[1]) + float(e[3]) * (1.0 - t)),
					lerpf(0.42, 1.0, minf(t * 1.6, 1.0)), shade(tone, lerpf(0.42, 1.08, minf(t * 1.5, 1.0))), foot, t * t * L * 0.7)
		weave(cols, segs + 1)

	## upright cards through one foot, each leaning out its own way
	func tuft(at: Vector3, h: float, pieces: Array, cards: int, lean: float, tone: Color, sway: float, sd := -1) -> void:
		var g := own_rng(sd)
		var turn := g.randf() * TAU
		var foot := at + Vector3(0.0, -0.02 - 0.03 * h, 0.0)
		var rows := 1 if coarse else 2
		for c in cards:
			var e: Array = places[pieces[g.randi() % pieces.size()]]
			var a := turn + PI * c / cards + g.randf_range(-0.22, 0.22)
			var flip := g.randf() < 0.5
			var way := 1.0 if (c % 2 == 0) == flip else -1.0
			var H := h * g.randf_range(0.84, 1.10)
			var k := own(g, tone, 0.12)
			if coarse and c == 2:
				continue
			var ax := Vector3(cos(a), 0.0, sin(a))
			var out := Vector3(-sin(a), 0.0, cos(a)) * way
			var W := H * float(e[4])
			var fx := 1.0 - float(e[5]) if flip else float(e[5])
			for i in rows + 1:
				var t := float(i) / rows
				var mid := foot + Vector3.UP * (H * t * (1.0 - 0.25 * lean * t)) + out * (H * (lean * t * t + (0.05 if cards > 2 else 0.0)))
				for s in 2:
					put(mid + ax * ((s - fx) * W), (Vector3.UP * 0.85 + out * 0.50 + ax * ((s - 0.5) * 0.9)).normalized(),
						Vector2(float(e[0]) + float(e[2]) * (1.0 - s if flip else float(s)), float(e[1]) + float(e[3]) * (1.0 - t)),
						lerpf(0.45, 1.0, minf(t * 1.7, 1.0)), shade(k, lerpf(0.48, 1.06, minf(t * 1.6, 1.0))), foot, t * t * H * sway)
			weave(2, rows + 1)

	## a stalk with its bracts in tiers: they climb from it, shorter toward the top, a third of a tier higher from one card to the next (drawn level and one
	## over the other, as the picture has them, they were the rungs of a ladder)
	func spire(at: Vector3, h: float, piece: String, tone: Color, sway: float) -> void:
		var g := own_rng()
		var turn := g.randf() * TAU
		var foot := at + Vector3(0.0, -0.02, 0.0)
		var e: Array = places[piece]
		var rows := 1 if coarse else 3
		var lean := g.randf_range(0.02, 0.10)
		var way := Vector3(cos(turn), 0.0, sin(turn))
		for c in 3:
			var a := turn + PI * c / 3.0 + g.randf_range(-0.12, 0.12)
			var flip := g.randf() < 0.5
			var k := own(g, tone, 0.10)
			if coarse and c == 2:
				continue
			var ax := Vector3(cos(a), 0.0, sin(a))
			var out := Vector3(-sin(a), 0.0, cos(a))
			for i in rows + 1:
				var t := float(i) / rows
				var mid := foot + Vector3.UP * (h * (t + 0.035 * c * minf(t * 3.0, 1.0))) + way * (h * lean * t * t)
				var half := h * float(e[4]) * lerpf(0.36, 0.17, t)
				for s in 3:
					var x := float(s) - 1.0
					put(mid + ax * (x * half) + Vector3.UP * (absf(x) * half * 0.80 * smoothstep(0.0, 0.3, t)), (Vector3.UP * 0.8 + out * 0.35 + ax * (x * 0.6)).normalized(),
						Vector2(float(e[0]) + float(e[2]) * lerpf(float(e[5]), 1.0 if (x > 0.0) != flip else 0.0, absf(x)), float(e[1]) + float(e[3]) * (1.0 - t)),
						lerpf(0.5, 1.0, minf(t * 1.7, 1.0)) * (0.8 if s == 1 else 1.0), shade(k, lerpf(0.55, 1.04, minf(t * 1.6, 1.0))), foot, t * t * h * sway)
			weave(3, rows + 1)

	## a bunch of grass: crossed cards, and lower ones round them that lean well out
	func tussock(at: Vector3, h: float, pieces: Array, tone: Color) -> void:
		var g := own_rng()
		tuft(at, h, pieces, 3, 0.10, tone, 0.9, g.randi())
		var a := g.randf() * TAU
		for q in 3:
			var o := Vector3(cos(a + q * TAU / 3.0), 0.0, sin(a + q * TAU / 3.0)) * (h * 0.16)
			var l := h * g.randf_range(0.55, 0.74)
			var sd := g.randi()
			if not coarse or q == 0:
				tuft(at + o, l, pieces, 1, 0.55, tone, 0.9, sd)

	## a mound of sprigs that point up and out of it, darker the deeper they stand
	## heart: a dark dome of moss inside, where the shrub is too dense to see through
	func mound(at: Vector3, R: float, H: float, pieces: Array, sprigs: int, size: float, tone: Color, upright := 0.5, heart := false) -> void:
		if heart:
			hummock(at, R * 0.80, H * 0.72, "moss", Color(0.20, 0.24, 0.22))
		var g := own_rng()
		var turn := g.randf() * TAU
		var foot := at + Vector3(0.0, -0.04, 0.0)
		var step := (4 if sprigs > 80 else 3) if coarse else 1
		for q in sprigs:
			var fy := 1.0 - (q + 0.5) / sprigs * 1.02
			var fr := sqrt(maxf(1.0 - fy * fy, 0.0))
			var fa := turn + q * 2.39996 + g.randf_range(-0.3, 0.3)
			var d := Vector3(cos(fa) * fr, fy, sin(fa) * fr)
			var any := Vector3(g.randf_range(-1, 1), g.randf_range(-1, 1), g.randf_range(-1, 1))
			var sz := size * g.randf_range(0.80, 1.20) * (1.55 if coarse else 1.0)
			var e: Array = places[pieces[g.randi() % pieces.size()]]
			var flip := g.randf() < 0.5
			var k := own(g, tone, 0.16)
			if q % step != 0:
				continue
			# (the lowest stand nearly straight up out of the ground at the rim, so the mound is closed down to its foot)
			var low := 1.0 - smoothstep(0.0, 0.5, d.y)
			# (one in four stands within the others, in their shade: seen between them, and no light through the mound)
			var within := q % 4 == 3
			var top := at + Vector3(d.x * R, d.y * H, d.z * R) * (0.70 if within else 1.0)
			var ay := (d * lerpf(1.0, 0.35, low) + Vector3.UP * (upright + 0.55 * low) + any * 0.22).normalized()
			var ax := ay.cross(any).normalized()
			if ax.length_squared() < 0.5:
				ax = ay.cross(Vector3.RIGHT).normalized()
			var base := top - ay * (sz * 0.62)
			base.y = maxf(base.y, at.y - 0.05)
			var face := ax.cross(ay)
			var n := (d * 1.0 + Vector3.UP * 0.35 + face * (0.45 * signf(face.dot(d) + 1.0e-4))).normalized()
			var deep := lerpf(0.55, 1.0, clampf(d.y * 1.3, 0.0, 1.0)) * (0.62 if within else 1.0)
			var W := sz * float(e[4])
			var fx := 1.0 - float(e[5]) if flip else float(e[5])
			for i in 2:
				for s in 2:
					put(base + ay * (sz * i) + ax * ((s - lerpf(fx, 0.5, 0.5)) * W), n, Vector2(float(e[0]) + float(e[2]) * (1.0 - s if flip else float(s)), float(e[1]) + float(e[3]) * (1.0 - i)),
						deep * lerpf(0.45, 1.0, i), shade(k, deep * lerpf(0.40, 1.10, i)), foot, 0.12 * i * sz * (1.0 + top.y))
			weave(2, 2)

	## a hummock: a low dome with the picture laid on it from above
	func hummock(at: Vector3, R: float, H: float, piece: String, tone: Color) -> void:
		var e: Array = places[piece]
		var g := own_rng()
		var turn := g.randf() * TAU
		var k := own(g, tone, 0.14)
		var rough := g.randf() * 40.0
		var rings := 1 if coarse else 3
		var spokes := 6 if coarse else 9
		var foot := at
		for j in rings + 1:
			var t := float(j) / rings
			for i in spokes + 1:
				var a := TAU * float(i % spokes) / spokes
				var u := Vector2(cos(a), sin(a)) * t
				var bump := 0.16 * sin(rough + a * 3.0) * t + 0.10 * sin(rough * 1.7 + a * 5.0) * t
				var y := H * (1.0 - t * t) * (1.0 + bump) - 0.03 * t - 0.02
				var o := u.rotated(turn) * R * (1.0 + 0.5 * bump)
				put(at + Vector3(o.x, y, o.y), Vector3(o.x / R * 2.0 * H / R, 1.0, o.y / R * 2.0 * H / R).normalized(),
					Vector2(float(e[0]) + float(e[2]) * (0.5 + 0.5 * u.x), float(e[1]) + float(e[3]) * (0.5 + 0.5 * u.y)), lerpf(1.0, 0.6, t * t), shade(k, lerpf(1.06, 0.62, t * t)), foot, 0.0)
		weave(spokes + 1, rings + 1)

	## a rosette seen from above, its rim lifted
	func rosette(at: Vector3, R: float, piece: String, cup: float, tone: Color, root := Vector3.INF) -> void:
		var e: Array = places[piece]
		var g := own_rng()
		var turn := g.randf() * TAU
		var tilt := Vector3(g.randf_range(-0.25, 0.25), 1.0, g.randf_range(-0.25, 0.25)).normalized()
		var ax := tilt.cross(Vector3(cos(turn), 0.0, sin(turn))).normalized()
		var ay := ax.cross(tilt)
		var k := own(g, tone, 0.12)
		var foot := at if root == Vector3.INF else root
		for j in 3:
			for i in 3:
				var u := Vector2(i - 1.0, j - 1.0)
				var lift := cup * R * (absf(u.x) + absf(u.y)) * 0.75
				put(at + ax * (u.x * R) + ay * (u.y * R) + tilt * (0.02 + lift), (tilt - (ax * u.x + ay * u.y) * cup).normalized(),
					Vector2(float(e[0]) + float(e[2]) * (0.5 + 0.5 * u.x), float(e[1]) + float(e[3]) * (0.5 + 0.5 * u.y)), 0.85, shade(k, 0.95), foot, 0.02)
		weave(3, 3)

	func mesh() -> ArrayMesh:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_TEX_UV] = T
		arr[Mesh.ARRAY_TEX_UV2] = O
		arr[Mesh.ARRAY_COLOR] = C
		arr[Mesh.ARRAY_CUSTOM0] = F
		arr[Mesh.ARRAY_INDEX] = I
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		return m

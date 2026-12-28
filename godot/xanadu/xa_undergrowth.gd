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
	# the garden's (xa_oriental_flora.gd), the alpine mats, the Vale's, God's Hearth's, and the high passes', which join the library late (LATE)
	"xa_chalicebloom": 3, "xa_rainbowfern": 3, "xa_jewelbells": 3, "xa_frostcushion": 3, "xa_saltcoral": 3, "xa_dwarfwillow": 2,
	"ov_prismfern": 3, "ov_nacrelily": 2, "ov_hyalitecushion": 2, "ov_poppy": 2, "ov_snowlotus": 2,
	"gh_shadecap": 2, "gh_brimstone_lily": 2, "gh_caldera_cushion": 2,
	"snow_lotus_rosette": 2, "himalayan_blue_poppy": 2, "geyserite_beadcap": 2,
	# and the Rift's crown barrel, which its stations lend to the west's open country (rift/rf_alien_flora.gd)
	"rf_crown_barrel": 3,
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
		if not by_species.has(sp) or by_species[sp]["ug"] == grown["by"][sp]:      # (not in the library yet, or taken before)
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
		# the garden's: chalices, bells, rainbow ferns and salt coral, as the owner's pictures of them have it (xa_oriental_flora.gd says which)
		"xa_chalicebloom":      # fluted organ chalices, turquoise over teal with copper seams, their lips crimson; sword leaves, a lily or two
			var n := 3 + k % 2
			var turn := s.rng.randf() * TAU
			for q in n:
				var a := turn + TAU * q / n + s.r(-0.25, 0.25)
				s.chalice(Vector3(cos(a), 0.0, sin(a)) * s.r(0.05, 0.16), a, s.r(0.08, 0.26), s.r(0.05, 0.35), s.r(0.75, 1.42) * (1.0 if q else 0.9))
			s.fern(Vector3.ZERO, 0.86, 8, "strap", Color(0.30, 0.60, 1.00), Vector2(1.25, 0.55), Vector2(0.9, 1.5))
			for q in 2 + k % 2:
				var a := turn + 1.0 + TAU * q / (2 + k % 2) + s.r(-0.3, 0.3)
				var p := Vector3(cos(a), 0.0, sin(a)) * s.r(0.55, 0.78)
				var h := s.r(0.32, 0.48)
				s.stem(p * 0.7, p + Vector3.UP * (h + 0.02), 0.012, 0.009, Color(0.22, 0.46, 0.30))
				s.rosette(p + Vector3.UP * h, s.r(0.18, 0.26), "lily", 0.40, Color(0.76, 0.76, 0.82), p * 0.7)
		"xa_rainbowfern":       # jade at the foot, peacock blue, amber at the tips
			s.fern(Vector3(s.r(-0.2, 0.2), 0.0, s.r(-0.2, 0.2)), s.r(1.15, 1.45), 10, "rainbow", Color(0.92, 0.94, 0.88))
			var a := s.rng.randf() * TAU
			s.fern(Vector3(cos(a), 0.0, sin(a)) * 0.85, s.r(0.80, 1.05), 8, "rainbow", Color(0.86, 0.94, 0.90))
			for p: Vector3 in s.spots(2, 1.1, 0.8):
				s.fern(p, s.r(0.40, 0.62), 6, "frond", Color(0.44, 0.62, 0.56))
		"xa_jewelbells":        # bells over their stalks, amethyst with a violet rim, every third lime with a gold one, and young ones closed like clubs
			var q := k
			for p: Vector3 in s.spots(5, 0.95, 0.42):
				q += 1
				s.bell(p, s.r(0.55, 1.12), s.r(0.17, 0.26), q % 3 == 0)
			for p: Vector3 in s.spots(4, 1.0, 0.26):
				s.club(p, s.r(0.24, 0.52), Color(0.62, 0.30, 1.00))
			for p: Vector3 in s.spots(3, 1.0, 0.5):
				s.tuft(p, s.r(0.16, 0.30), ["garden0", "garden1", "club1"], 2, 0.2, Color(0.52, 0.70, 0.60), 0.3)
		"xa_frostcushion":      # three cushions grown into one, jade, starred all over with flowers, rose or cyan; silver leaves round them
			for q in 3:
				var a := q * TAU / 3.0 + s.r(-0.4, 0.4)
				var p := Vector3(cos(a), 0.0, sin(a)) * (0.10 if q == 0 else s.r(0.50, 0.70))
				var R: float = [0.60, 0.46, 0.40][q]
				var H := R * s.r(0.46, 0.60)
				s.hummock(p, R, H, "moss", Color(0.34, 0.56, 0.62))
				s.mound(p, R * 0.96, H, ["club1", "club0", "heath1"], 26 if q == 0 else 18, 0.13, Color(0.42, 0.72, 0.66), 0.4)
				s.stars(p, R * 0.98, H * 1.06, ["daisy0", "daisy1"][(q + k) % 2], 13 if q == 0 else 8, 0.075, Color(0.84, 0.84, 0.84))
			for q in 6:
				var a := q * TAU / 6.0 + s.r(-0.4, 0.4)
				s.tuft(Vector3(cos(a), 0.0, sin(a)) * s.r(0.84, 1.0), s.r(0.13, 0.22), ["sage0", "sage1", "sage2"], 2, 0.25, Color(0.74, 0.84, 0.80), 0.3)
		"xa_saltcoral":         # samphire gone coral, gold and violet at the tips; brine pearls on stalks
			for p: Vector3 in s.spots(7, 0.85, 0.34):
				s.tuft(p, s.r(0.46, 0.80), ["coral0", "coral1", "coral0", "coral2"], 2, 0.10, Color(0.80, 0.80, 0.80), 0.25)
			for p: Vector3 in s.spots(5, 0.85, 0.24):
				s.pearl(p, s.r(0.22, 0.50), s.r(0.035, 0.055), Color(0.86, 0.60, 0.26) if s.rng.randf() < 0.6 else Color(0.62, 0.42, 0.86))
		"xa_dwarfwillow":       # a creeping mat of silver leaves, its catkins standing out of it
			for p: Vector3 in s.spots(4, 0.75, 0.5):
				s.mound(p, s.r(0.34, 0.55), s.r(0.12, 0.20), ["willow0", "willow1", "willow1", "willow1"], 22, 0.25, Color(0.52, 0.62, 0.50), 0.9)
		"rf_crown_barrel":      # a colony of cushions grown into one, violet-black under silver hair, pink flowers round each; a night rosette or two by them
			# (it was a smooth egg with a picture of lichen on it, its flowers and its rosette sunk into it: a black stone from ten metres off)
			var n := 3 + k % 2
			for q in n:
				var a := q * TAU / n + s.r(-0.4, 0.4)
				var p := Vector3(cos(a), 0.0, sin(a)) * (0.12 if q == 0 else s.r(0.52, 0.74))
				var R: float = [0.62, 0.46, 0.38, 0.30][q] * s.r(0.92, 1.10)
				var H := R * s.r(0.62, 0.78)
				s.hummock(p, R * 0.88, H * 0.80, "crust1", Color(0.17, 0.10, 0.27))
				s.mound(p, R, H, ["lichen0", "lichen1", "lichen2", "heath1"], 46 if q == 0 else 26, 0.17, Color(0.44, 0.38, 0.68), 0.25)
				if s.coarse:
					s.own_rng()          # (its turn at the cluster's numbers, so that what comes after stands where the near one has it)
				else:
					s.mound(p, R * 1.02, H * 1.05, ["lichen1", "lichen0"], 10 if q == 0 else 6, 0.13, Color(0.84, 0.88, 1.16), 0.25)
				s.stars(p, R * 1.06, H * 1.04, "daisy0", 12 if q == 0 else 6, 0.045, Color(1.05, 0.80, 0.98), true)
			for q in 1 + k % 2:
				var a := s.rng.randf() * TAU
				var p := Vector3(cos(a), 0.0, sin(a)) * s.r(0.94, 1.08)
				var wide := s.r(0.30, 0.42)
				s.rosette(p + Vector3.UP * 0.03, wide, "spiky", 0.30, Color(0.21, 0.15, 0.40), p)
				if s.coarse:
					s.own_rng()
				else:
					s.rosette(p + Vector3.UP * 0.07, wide * 0.66, "spiky", 0.75, Color(0.33, 0.19, 0.46), p)
		"ov_prismfern":
			s.fern(Vector3.ZERO, s.r(0.85, 1.12), 11, ["prism0", "prism1", "prism2"][k % 3], Color(0.72, 0.96, 0.90))
			for p: Vector3 in s.spots(2, 0.9, 0.7):
				s.fern(p, s.r(0.34, 0.52), 6, "prism1", Color(0.66, 0.92, 0.88))
		"ov_nacrelily":         # cups of mother of pearl, a lily in the mouth of each
			for q in 4:
				var a := TAU * q / 4.0 + s.r(-0.3, 0.3)
				var p := Vector3(cos(a), 0.0, sin(a)) * s.r(0.16, 0.34)
				var h: float = 0.74 * float([1.0, 0.78, 0.72, 0.64][q])
				var top := s.cup(p, a, s.r(0.10, 0.26), h, h * 0.34)
				s.rosette(top, h * 0.27, "lily", 0.55, Color(0.74, 0.72, 0.80), p)
			s.fern(Vector3.ZERO, 0.62, 7, "blade1", Color(0.50, 0.74, 0.76), Vector2(0.8, 0.35), Vector2(0.5, 1.0))
		"ov_hyalitecushion":    # hyalite-cased mounds, ice blue, an opal bell nodding over each
			for q in 3:
				var a := TAU * q / 3.0 + s.r(-0.4, 0.4)
				var p := Vector3(cos(a), 0.0, sin(a)) * s.r(0.24, 0.40)
				s.mound(p, s.r(0.26, 0.38), s.r(0.15, 0.22), ["lichen0", "lichen1", "star0"], 24, 0.18, Color(0.62, 0.74, 0.90), 0.6, true)
				s.tuft(p, s.r(0.38, 0.52), ["bell0", "bell1", "bell2"], 1, 0.06, Color(1.25, 0.86, 0.96), 0.5)
			s.fern(Vector3.ZERO, 0.50, 7, "blade0", Color(0.62, 0.74, 0.78), Vector2(0.7, 0.3), Vector2(0.4, 0.9))
		"ov_poppy", "himalayan_blue_poppy":      # sky-blue poppies over a cushion
			for p: Vector3 in s.spots(4 if sp == "ov_poppy" else 5, 0.80, 0.42):
				s.tuft(p, s.r(0.34, 0.56), ["poppy0"], 2, 0.10, Color(0.94, 0.98, 0.96), 0.45)
			for p: Vector3 in s.spots(3, 0.85, 0.4):
				s.hummock(p, s.r(0.20, 0.36), s.r(0.06, 0.11), "moss", Color(0.44, 0.56, 0.50))
		"ov_snowlotus", "snow_lotus_rosette":    # woolly snow lotuses in the lee of the stones
			var big := 1.25 if sp == "ov_snowlotus" else 1.0
			for p: Vector3 in s.spots(4, 0.70 * big, 0.42 * big):
				s.tuft(p, s.r(0.24, 0.40) * big, ["snow0", "snow1", "snow2", "snow3"], 2, 0.03, Color(0.86, 0.88, 0.88), 0.1)
		"geyserite_beadcap":    # beads of silica on a warm brown crust
			for p: Vector3 in s.spots(4, 0.62, 0.4):
				s.hummock(p, s.r(0.26, 0.44), s.r(0.05, 0.10), "crust0", Color(0.66, 0.46, 0.30))
			for p: Vector3 in s.spots(10, 0.70, 0.13):
				s.cap(p, s.r(0.10, 0.27), s.r(0.05, 0.11), Color(0.94, 0.90, 0.82), 0)
		"gh_shadecap":          # porcelain parasols by the hot springs, celadon at the rim
			for q in 3:
				var a := TAU * q / 3.0 + s.r(-0.4, 0.4)
				var h: float = [1.0, 0.72, 0.52][q] * s.r(0.95, 1.18)
				s.cap(Vector3(cos(a), 0.0, sin(a)) * s.r(0.12, 0.42), h, h * s.r(0.30, 0.38), Color(1.02, 0.99, 0.88), 9)
			for p: Vector3 in s.spots(3, 0.6, 0.4):
				s.tuft(p, s.r(0.12, 0.22), ["club0", "club2", "garden2"], 2, 0.2, Color(0.50, 0.58, 0.48), 0.3)
		"gh_brimstone_lily":    # flame flowers low on the warm ground, torch reeds over them
			for p: Vector3 in s.spots(3, 0.62, 0.5):
				var R := s.r(0.19, 0.30)
				s.rosette(p + Vector3.UP * 0.10, R, "ember", 0.42, Color(0.72, 0.62, 0.55), p)
				s.rosette(p + Vector3.UP * 0.13, R * 0.62, "ember", 0.95, Color(0.86, 0.74, 0.60), p)
				s.fern(p, R * 1.5, 6, "strap", Color(0.70, 0.62, 0.60), Vector2(0.75, 0.25), Vector2(0.4, 1.0))
			for p: Vector3 in s.spots(3, 0.70, 0.36):
				s.tuft(p, s.r(0.60, 1.02), ["brim0", "brim1", "brim2"], 2, 0.04, Color(0.86, 0.80, 0.74), 0.35)
		"gh_caldera_cushion":   # olive turf, highland flowers and edelweiss on it
			for p: Vector3 in s.spots(4, 0.55, 0.34):
				s.mound(p, s.r(0.20, 0.32), s.r(0.10, 0.16), ["club0", "club1", "needle1"], 20, 0.17, Color(0.86, 0.80, 0.56), 0.7, true)
			for p: Vector3 in s.spots(4, 0.62, 0.3):
				s.tuft(p, s.r(0.24, 0.42), ["cistus1", "cistus0", "sunny"], 2, 0.10, Color(0.90, 0.88, 0.84), 0.45)
			for p: Vector3 in s.spots(3, 0.62, 0.25):
				s.tuft(p, s.r(0.14, 0.22), ["star0", "star1"], 2, 0.10, Color(0.80, 0.82, 0.80), 0.4)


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

	func put(p: Vector3, n: Vector3, uv: Vector2, open: float, c: Color, foot: Vector3, sway: float, solid := 0.0) -> void:
		V.append(p)
		N.append(n)
		T.append(uv)
		O.append(Vector2(open, solid))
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

	## a fern: fronds round a crown, the inner ones steep and the outer ones arching down to the ground (up: how steep the innermost and the outermost
	## rise, arch: how much one bends over, radians; a rosette of sword leaves is a flatter fern)
	func fern(at: Vector3, long: float, fronds: int, piece: String, tone: Color, up := Vector2(1.36, 0.72), arch := Vector2(1.00, 1.55)) -> void:
		var g := own_rng()
		var turn := g.randf() * TAU
		var foot := at + Vector3(0.0, -0.04, 0.0)
		for q in fronds:
			var u := (q + 0.5) / fronds
			var yaw := turn + q * 2.39996 + g.randf_range(-0.25, 0.25)
			var L := long * lerpf(0.80, 1.10, g.randf()) * (0.72 if u < 0.2 else 1.0)
			var rise := lerpf(up.x, up.y, u) + g.randf_range(-0.10, 0.10)
			var droop := g.randf_range(arch.x, arch.y)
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

	## flowers seen from above lying on a cushion (`mound`, `hummock`), each looking the way the cushion does there. rim: in a ring low round it
	func stars(at: Vector3, R: float, H: float, piece: String, n: int, size: float, tone: Color, rim := false) -> void:
		var e: Array = places[piece]
		var g := own_rng()
		var turn := g.randf() * TAU
		for q in n:
			var fy := sqrt(1.0 - (q + 0.6) / (n + 1.5))
			var fa := turn + q * 2.39996 + g.randf_range(-0.35, 0.35)
			if rim:
				fy = g.randf_range(0.34, 0.62)
				fa = turn + TAU * q / n + g.randf_range(-0.22, 0.22)
			var fr := sqrt(maxf(1.0 - fy * fy, 0.0))
			var d := Vector3(cos(fa) * fr, fy, sin(fa) * fr)
			var up := (Vector3(d.x / R, d.y / H, d.z / R).normalized() + Vector3(g.randf_range(-0.3, 0.3), 0.25, g.randf_range(-0.3, 0.3))).normalized()
			var ax := up.cross(Vector3(cos(fa * 3.0), 0.1, sin(fa * 3.0))).normalized()
			var ay := ax.cross(up)
			var r := size * g.randf_range(0.75, 1.25) * (1.25 if coarse else 1.0)
			var k := own(g, tone, 0.12)
			var o := at + Vector3(d.x * R, d.y * H, d.z * R) + up * 0.02
			if coarse and q % 2 == 1:
				continue
			for i in 2:
				for s in 2:
					var u := Vector2(s * 2.0 - 1.0, i * 2.0 - 1.0)
					put(o + ax * (u.x * r) + ay * (u.y * r), (up + (ax * u.x + ay * u.y) * 0.25).normalized(), Vector2(float(e[0]) + float(e[2]) * (0.5 + 0.5 * u.x), float(e[1]) + float(e[3]) * (0.5 + 0.5 * u.y)),
						1.0, k, at, 0.02)
			weave(2, 2)

	## A ROUND BODY: rings along a spine that leaves `at` leaning `lean` the way `yaw` looks and bends over by `bend` more to its end. profile: rows of [metres
	## along the spine, radius, tone, how open to the sky, and for a wavy lip the metres its flutes hang and stand by]; it is walked with the outside on its
	## left, so one that turns back down goes into a throat. The piece goes round it there and back (no seam) and once along it. lobes: so many flutes, `deep`
	## of the radius where it is widest. Its corners say they are of a solid (UV2.y): the shader leaves them whole when seen on their edge. Returns the spine's end
	func turned(at: Vector3, yaw: float, lean: float, bend: float, profile: Array, piece: String, lobes := 0, deep := 0.0, foot := Vector3.INF, sway := 0.0) -> Vector3:
		var e: Array = places[piece]
		var root := at if foot == Vector3.INF else foot
		var rows: Array = profile
		if coarse:      # (half its rings; where a lip folds over both of the fold's stay, or it is lit as if it hung)
			var lip := 0
			for i in profile.size():
				lip = i if float(profile[i][1]) > float(profile[lip][1]) else lip
			var folds := lip + 2 < profile.size() and float(profile[mini(lip + 2, profile.size() - 1)][0]) < float(profile[lip][0])
			rows = []
			for i in profile.size():
				if i == 0 or i == profile.size() - 1 or (i % 2 == 0 and profile.size() > 4) or (folds and (i == lip or i == lip + 1)):
					rows.append(profile[i])
		var long := 0.0
		var wide := 0.0
		var way := PackedFloat32Array([0.0])
		for i in rows.size():
			long = maxf(long, float(rows[i][0]))
			wide = maxf(wide, float(rows[i][1]))
			if i > 0:
				way.append(way[i - 1] + Vector2(float(rows[i][0]) - float(rows[i - 1][0]), float(rows[i][1]) - float(rows[i - 1][1])).length())
		var all := maxf(way[way.size() - 1], 1.0e-4)
		var waves := false
		for row: Array in rows:
			waves = waves or row.size() > 4
		var sides := (6 if wide > 0.05 else 3) if coarse else ((5 if waves else 3) * lobes if lobes >= 5 else (12 if wide > 0.12 else (8 if wide > 0.03 else 5)))
		var d := Vector3(cos(yaw), 0.0, sin(yaw))
		var across := Vector3(-sin(yaw), 0.0, cos(yaw))
		var end := at
		for i in rows.size():
			var h: float = rows[i][0]
			var rad: float = rows[i][1]
			var am := lean + bend * h / maxf(long, 1.0e-4)
			var o := at + (d * (long / bend * (cos(lean) - cos(am))) + Vector3.UP * (long / bend * (sin(am) - sin(lean))) if absf(bend) > 0.01 else d * (h * sin(am)) + Vector3.UP * (h * cos(am)))
			var along := d * sin(am) + Vector3.UP * cos(am)
			var out := d * cos(am) - Vector3.UP * sin(am)
			if h >= long - 1.0e-4:
				end = o
			var p0: Array = rows[maxi(i - 1, 0)]
			var p1: Array = rows[mini(i + 1, rows.size() - 1)]
			var dh := float(p1[0]) - float(p0[0])
			var dr := float(p1[1]) - float(p0[1])
			var c: Color = rows[i][2]
			for q in sides + 1:
				var a := -TAU * float(q % sides) / sides      # (this way round the faces look outward)
				var ray := out * cos(a) + across * sin(a)
				var f := 1.0
				var up := 0.0
				if lobes > 0 and not coarse:
					f += deep * cos(a * lobes) * (rad / wide) * (rad / wide)
					up = -float(rows[i][4]) * cos(a * lobes) if (rows[i] as Array).size() > 4 else 0.0
				var n := (ray * dh - along * dr).normalized()
				if n.length_squared() < 0.5:
					n = along
				var u := 1.0 - absf(2.0 * q / sides - 1.0)
				put(o + ray * (rad * f) + along * up, n, Vector2(float(e[0]) + float(e[2]) * lerpf(0.05, 0.95, u), float(e[1]) + float(e[3]) * lerpf(0.95, 0.05, way[i] / all)), float(rows[i][3]), c, root,
					pow(maxf(o.y - root.y, 0.0), 1.5) * sway, 1.0)
		weave(sides + 1, rows.size())
		return end

	## a stalk from one place to another
	func stem(a: Vector3, b: Vector3, r0: float, r1: float, tone: Color) -> void:
		var v := b - a
		var flat := Vector2(v.x, v.z).length()
		var L := v.length()
		turned(a - v.normalized() * 0.03, atan2(v.z, v.x), atan2(flat, v.y), 0.0, [[0.0, r0, shade(tone, 0.55), 0.5], [L * 0.5, 0.5 * (r0 + r1), shade(tone, 0.9), 0.9], [L + 0.03, r1, tone, 1.0]],
			"skin.wax", 0, 0.0, a, 0.10)

	## a horn that flares into a wavy lip rolled over outward, dark in its throat
	func chalice(at: Vector3, yaw: float, lean: float, bend: float, h: float) -> void:
		var g := own_rng()
		var w := h * g.randf_range(0.155, 0.195)
		var wave := w * g.randf_range(0.10, 0.20)
		var teal := own(g, Color(0.62, 1.22, 1.34), 0.12)
		var lip := own(g, Color(1.00, 0.11, 0.30), 0.12)
		var skin := Color(0.13, 0.37, 0.41)
		var from := at + Vector3(0.0, -0.03, 0.0)
		turned(from, yaw, lean, bend * 0.90, [[0.0, w * 0.32, shade(teal, 0.45), 0.4], [h * 0.20, w * 0.28, shade(teal, 0.80), 0.75], [h * 0.48, w * 0.42, teal, 0.95],
			[h * 0.74, w * 0.61, shade(teal, 1.05), 1.0], [h * 0.90, w * 0.83, teal, 0.95]], "skin.pleat", 0, 0.0, at, 0.10)
		# (the lip and the throat are one more body from under the flare on, so the horn's colour goes over into the lip's within it)
		turned(from, yaw, lean, bend, [[h * 0.88, w * 0.79, skin, 0.95], [h * 0.95, w * 0.98, skin.lerp(lip, 0.6), 1.0, wave * 0.3], [h * 0.99, w * 1.40, shade(lip, 1.05), 1.0, wave],
			[h, w * 1.35, shade(lip, 1.15), 1.0, wave], [h * 0.98, w * 1.04, shade(lip, 0.92), 0.85, wave * 0.5], [h * 0.90, w * 0.74, Color(0.70, 0.24, 0.13), 0.5], [h * 0.66, w * 0.44, Color(0.10, 0.03, 0.04), 0.1]],
			"skin.wax", 5, 0.12, at, 0.10)

	## a cup of mother of pearl, open wide: teal at its foot, rose at its lip. Returns the middle of its mouth
	func cup(at: Vector3, yaw: float, lean: float, h: float, w: float) -> Vector3:
		var g := own_rng()
		var p := own(g, Color(0.56, 0.68, 0.76), 0.08)
		var wave := w * g.randf_range(0.08, 0.14)
		var end := turned(at + Vector3(0.0, -0.03, 0.0), yaw, lean, 0.05, [[0.0, w * 0.30, Color(0.08, 0.24, 0.24), 0.4], [h * 0.18, w * 0.27, Color(0.18, 0.42, 0.44), 0.7], [h * 0.50, w * 0.47, p.lerp(Color(0.34, 0.60, 0.68), 0.3), 0.95],
			[h * 0.70, w * 0.68, p, 1.0], [h * 0.86, w * 0.92, p.lerp(Color(0.74, 0.44, 0.54), 0.5), 1.0, wave * 0.5], [h * 0.99, w * 1.22, Color(0.76, 0.34, 0.46), 1.0, wave], [h, w * 1.16, Color(0.78, 0.38, 0.50), 1.0, wave],
			[h * 0.92, w * 0.86, Color(0.58, 0.40, 0.50), 0.75, wave * 0.3], [h * 0.62, w * 0.44, Color(0.13, 0.18, 0.20), 0.2]], "skin.nacre", 5, 0.07, at, 0.08)
		return end - Vector3.UP * (h * 0.12)

	## a cap on its stalk, wider than it is deep, gills under it. pleats: so many, drawn into its rim
	func cap(at: Vector3, h: float, R: float, tone: Color, pleats: int) -> void:
		var g := own_rng()
		var yaw := g.randf() * TAU
		var lean := g.randf_range(0.02, 0.16)
		var c := own(g, tone, 0.08)
		var rim := Color(c.r * 0.62, c.g * 0.90, c.b * 0.76)
		var deep := R * 0.62
		if not coarse or R > 0.12:
			turned(at + Vector3(0.0, -0.03, 0.0), yaw, lean, 0.0, [[0.0, R * 0.17, Color(0.24, 0.32, 0.20), 0.4], [h * 0.45, R * 0.10, Color(0.46, 0.60, 0.42), 0.8], [h - deep * 0.55, R * 0.13, Color(0.44, 0.48, 0.38), 0.35]],
				"skin.wax", 0, 0.0, at, 0.05)
		if not coarse:      # (gills are seen from below, near by)
			turned(at + Vector3(0.0, -0.03, 0.0), yaw, lean, 0.0, [[h - deep * 0.52, R * 0.10, Color(0.20, 0.17, 0.14), 0.15], [h - deep * 0.80, R * 0.62, Color(0.42, 0.37, 0.31), 0.4], [h - deep, R * 0.97, shade(rim, 0.8), 0.7]],
				"skin.gill", pleats, 0.05, at, 0.05)
		turned(at + Vector3(0.0, -0.03, 0.0), yaw, lean, 0.0, [[h - deep, R * 0.97, rim, 0.8], [h - deep * 0.90, R, rim.lerp(c, 0.4), 0.9], [h - deep * 0.62, R * 0.84, c, 1.0], [h - deep * 0.30, R * 0.55, shade(c, 1.04), 1.0],
			[h - deep * 0.08, R * 0.24, shade(c, 1.02), 1.0], [h, 0.002, shade(c, 0.92), 1.0]], "skin.wax", pleats, 0.05, at, 0.05)

	## a bell that hangs down round its stalk's end, longer than it is wide, its rim fluted
	func bell(at: Vector3, h: float, R: float, lime: bool) -> void:
		var g := own_rng()
		var yaw := g.randf() * TAU
		var lean := g.randf_range(0.03, 0.18)
		var deep := R * g.randf_range(1.35, 1.65)
		var c := own(g, Color(0.46, 0.92, 0.12) if lime else Color(1.45, 0.92, 1.70), 0.10)
		var rim := Color(1.00, 0.62, 0.12) if lime else Color(0.60, 0.26, 1.05)
		var skin := "skin.wax" if lime else "skin.violet"
		var from := at + Vector3(0.0, -0.03, 0.0)
		turned(from, yaw, lean, 0.0, [[0.0, R * 0.13, Color(0.10, 0.30, 0.16), 0.4], [h * 0.4, R * 0.085, Color(0.18, 0.52, 0.30), 0.85], [h - deep * 0.3, R * 0.09, Color(0.16, 0.34, 0.24), 0.3]], "skin.wax", 0, 0.0, at, 0.08)
		if not coarse:
			turned(from, yaw, lean, 0.0, [[h - deep * 0.30, R * 0.12, Color(0.10, 0.03, 0.08), 0.1], [h - deep * 0.72, R * 0.66, Color(0.34, 0.16, 0.30), 0.35], [h - deep, R, shade(rim, 0.8), 0.8]], "skin.gill", 6, 0.09, at, 0.08)
		turned(from, yaw, lean, 0.0, [[h - deep * 1.0, R, rim, 0.8], [h - deep * 0.92, R * 0.92, rim, 0.9], [h - deep * 0.72, R * 0.74, rim.lerp(c, 0.8) if lime else shade(c, 0.95), 1.0],
			[h - deep * 0.34, R * 0.58, c, 1.0], [h - deep * 0.09, R * 0.34, shade(c, 1.05), 1.0], [h, 0.002, c, 1.0]], skin, 6, 0.09, at, 0.08)

	## a young one, closed
	func club(at: Vector3, h: float, tone: Color) -> void:
		var g := own_rng()
		var c := own(g, tone, 0.15)
		var w := h * 0.075
		turned(at + Vector3(0.0, -0.03, 0.0), g.randf() * TAU, g.randf_range(0.0, 0.16), 0.12, [[0.0, w * 0.55, Color(0.08, 0.26, 0.14), 0.4], [h * 0.50, w * 0.42, Color(0.16, 0.46, 0.28), 0.9],
			[h * 0.78, w * 1.05, c, 1.0], [h * 0.95, w * 0.80, shade(c, 1.1), 1.0], [h, 0.001, shade(c, 1.1), 1.0]], "skin.wax", 0, 0.0, at, 0.10)

	## a drop of brine on a stalk
	func pearl(at: Vector3, h: float, rad: float, tone: Color) -> void:
		var g := own_rng()
		var yaw := g.randf() * TAU
		var lean := g.randf_range(0.0, 0.25)
		var from := at + Vector3(0.0, -0.03, 0.0)
		turned(from, yaw, lean, 0.0, [[0.0, 0.010, Color(0.12, 0.26, 0.16), 0.5], [h - rad, 0.006, Color(0.36, 0.40, 0.26), 0.9]], "skin.wax", 0, 0.0, at, 0.12)
		turned(from, yaw, lean, 0.0, [[h - 2.0 * rad, rad * 0.05, shade(tone, 0.6), 0.6], [h - 1.7 * rad, rad * 0.71, shade(tone, 0.8), 0.8], [h - rad, rad, tone, 1.0], [h - 0.3 * rad, rad * 0.71, shade(tone, 1.1), 1.0], [h, rad * 0.05, shade(tone, 1.1), 1.0]],
			"skin.nacre", 0, 0.0, at, 0.12)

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

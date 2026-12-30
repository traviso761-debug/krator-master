extends RefCounted
## THE CATALOGUE'S FURNITURE IN THE CITADEL'S OWN STUFFS (2026-12-24). A piece of kits/catalog comes as a few surfaces, a family each (cloth, lacquer, wood...),
## its colours on its corners. Here each colour of each surface is found again among cd_mats.gd's HUES and becomes the house's own silk, lacquer or
## marble of that hue, one mesh a piece; a zone may exchange hues ({"cr": "gr"}: its reds are green here) or a whole family ({"cloth": "da.mg"}).
## A surface with a picture of its own keeps it.
const COL := "catalog-props"
const CLOTHS := ["da", "vt", "sk"]
const PLAIN := {"metal": "iron", "iron": "iron", "gold": "gilt", "brass": "brass", "bronze": "bron", "bronzePatina": "verd", "jade": "neph", "glass": "glass", "glow": "g.oil", "water": "wa.pool", "paper": "parch",
	"bone": "alab", "horn": "maho", "nacre": "ammo", "terracotta": "terr", "tallow": "food.white", "wicker": "mu.oc", "reed": "mu.oc", "bamboo": "mu.oc", "thatch": "mu.oc", "rope": "mu.cm", "roof": "rf.tq",
	"plant": "food.green", "leafy": "food.green", "skin": "vt.br", "hide": "vt.br", "fur": "vt.cm"}
const DYED := {"lacquer": "lq", "stone": "mb", "ceramic": "gz", "tile": "gz", "plaster": "pt", "wool": "rp", "felt": "rp", "linen": "mu"}
const FOODS := {"food.saff": "e08a08", "food.pome": "a01a1c", "food.green": "3a6a18", "food.bread": "d8a058", "food.white": "f4ead8", "food.date": "4a1e0c", "food.pear": "aab43a", "food.plum": "3a1244"}

class Part:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var u := PackedVector2Array()
	var mat: Material = null


var mats: Object = null
var loader: KratorVehiclesLoader = null
var missing: Array = []
var _made := {}
var _hue := {}


## what stands where the catalogue has a picture painted: its own are flat signs, a hand's breadth across, and were left out: every such panel was a blank white board until
## 2026-12-26. A plate of bronze where nothing else is said
const PANEL := {"br_court_quetzal_council_throne": "carvw", "coyote_court_runnerbird_throne_bench": "carvw", "guari_court_bench_throne": "st.#8f8878", "iziz_vassal_governor_throne": "da.#4a1712",
	"tabisti_court_ahedman_throne_divan": "tl.#16324a", "yuni_court_hyperboloid_throne": "zel.b", "xanadu_court_empty_seat": "da.#1a2130", "xanadu_court_milk_altar": "cal", "xanadu_court_dulcimer_shrine": "da.#33100f",
	"xanadu_assay_weighing_table": "pp.#b9ab87", "xanadu_common_apothecary_chest": "pp.#b9ab87", "xanadu_common_scroll_rack": "pp.#b9ab87", "xanadu_common_tablet_rack": "pp.#b9ab87", "xanadu_court_card_cabinet": "pp.#b9ab87",
	"xanadu_guild_goldsmith_display_case": "da.#33100f", "xanadu_order_lily_hospital_bed": "mu.#b9b09a", "xanadu_common_penstock_valve": "food.egg", "xanadu_court_moonglass_screen": "silv"}


func _init(p_mats: Object) -> void:
	mats = p_mats


## the pieces the zones ask for, read once
func fetch(keys: Array) -> void:
	if keys.is_empty():
		return
	loader = KratorVehiclesLoader.new("res://data/vehicles")
	loader.load_textures = false
	for k: String in keys:
		loader.only_protos["%s:%s" % [COL, _id(k)]] = true
	if not loader.ensure_collection(COL):
		loader = null
		missing = ["the catalogue's models (git lfs pull --include=godot/data/vehicles/catalog-props*)"]


static func _id(k: String) -> String:
	return k if k.contains("#") else k + "#0"


func meta(key: String) -> Dictionary:
	if loader == null:
		return {}
	var P: Dictionary = loader.protos.get("%s:%s" % [COL, _id(key)], {})
	return P.get("meta", {})


## the keys of cd_mats a piece will wear (to load them before they are asked for)
func wears(key: String, pal: Dictionary) -> Array:
	var out: Array = []
	for g: String in _groups(key, pal):
		if not g.begins_with("own:"):
			out.append(g)
	return out


## [[mesh, does it cast a shadow]...]: the piece, dressed
func mesh(key: String, pal: Dictionary) -> Array:
	var id := key + str(pal)
	if _made.has(id):
		return _made[id]
	var out: Array = []
	var gs := _groups(key, pal)
	for casts: bool in [true, false]:
		var am := ArrayMesh.new()
		for g: String in gs:
			var q: Part = gs[g]
			if bool(mats.call("casts", g) if not g.begins_with("own:") else true) != casts:
				continue
			var a: Array = []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = q.v
			a[Mesh.ARRAY_NORMAL] = q.n
			a[Mesh.ARRAY_TEX_UV] = q.u
			var st := SurfaceTool.new()
			st.create_from_arrays(a)
			st.index()
			st.generate_tangents()
			am = st.commit(am)
			am.surface_set_material(am.get_surface_count() - 1, q.mat if q.mat != null else mats.call("mat", g))
		if am.get_surface_count() > 0:
			out.append([am, casts])
	_made[id] = out
	return out


func _groups(key: String, pal: Dictionary) -> Dictionary:
	var gid := "g:" + key + str(pal)
	if _made.has(gid):
		return _made[gid]
	var out := {}
	if loader == null:
		return out
	var P: Dictionary = loader.protos.get("%s:%s" % [COL, _id(key)], {})
	if P.is_empty():
		if not missing.has(key):
			missing.append(key)
		return out
	var cloths := {}
	for s: Dictionary in P["surfaces"]:
		var a: Array = s["arrays"]
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var C: PackedColorArray = a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var I: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var m := I.size() if not I.is_empty() else V.size()
		var fam := str(s["fam"])
		if s["glass"]:
			fam = "glass"
		elif s["emissive"]:
			fam = "glow"
		var by := {}
		for t in range(0, m, 3):
			var i0 := I[t] if not I.is_empty() else t
			var i1 := I[t + 1] if not I.is_empty() else t + 1
			var i2 := I[t + 2] if not I.is_empty() else t + 2
			var c := C[i0].to_rgba32() if not C.is_empty() else 0
			if not by.has(c):
				var g: String = str(PANEL.get(key.get_slice("#", 0), "bron")) if s["gen_tex"] != null else _key(key, fam, C[i0] if not C.is_empty() else Color(0.5, 0.5, 0.5), pal, cloths)
				if not out.has(g):
					out[g] = Part.new()
				by[c] = out[g]
			var q: Part = by[c]
			for i: int in [i0, i1, i2]:
				q.v.append(V[i])
				q.n.append(N[i])
				q.u.append(U[i] if not U.is_empty() and s["gen_tex"] == null else Vector2(V[i].x + V[i].z, -V[i].y))
	_made[gid] = out
	return out


func _key(piece: String, fam: String, c: Color, pal: Dictionary, cloths: Dictionary) -> String:
	if pal.has(fam):
		return str(pal[fam])
	if fam == "food":
		return _nearest(c, FOODS, "f")
	if PLAIN.has(fam):
		return PLAIN[fam]
	var h := _nearest(c, preload("res://citadel/cd_mats.gd").HUES, "h")
	h = str(pal.get(h, h))
	match fam:
		"cloth":
			if piece.contains("carpet") or piece.contains("rug"):
				return "rp." + h
			if not cloths.has(h):
				cloths[h] = CLOTHS[cloths.size() % CLOTHS.size()]
			return "%s.%s" % [cloths[h], h]
		"wood":
			if h in ["br", "ma", "oc", "bk", "sl", "gy", "cm", "ro", "dg", "pl"]:
				return str(pal.get("wood_", "maho" if h != "oc" and h != "cm" else "beam"))
			return "wd." + h
		"stone":
			if h in ["wh", "cm", "ic"]:
				return "cal"
			if h == "bk":
				return "blk"
	return "%s.%s" % [DYED.get(fam, "pt"), h]


## the nearest of a table of colours: by hue first, for a pale red is still a red
func _nearest(c: Color, table: Dictionary, tag: String) -> String:
	var id := tag + c.to_html(false)
	if _hue.has(id):
		return _hue[id]
	var s := c.linear_to_srgb()
	var best := ""
	var least := INF
	for k: String in table:
		var q := Color.html(table[k])
		var dh := absf(wrapf(s.h - q.h, -0.5, 0.5)) * 2.0 * minf(s.s, q.s)
		var d := dh * dh * 6.0 + pow(s.s - q.s, 2.0) * 0.7 + pow(s.v - q.v, 2.0) * 1.1
		if d < least:
			least = d
			best = k
	_hue[id] = best
	return best

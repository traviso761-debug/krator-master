extends "res://esper/es_town.gd"
## An isle demo town (Kautoa, Valapo; settlements/isle-demo) for its Godot-native scene (godot/isle_town.gd): Esper's town
## builder (esper/es_town.gd) on the town's laid plan, godot/data/<town>/laid.json, which
## settlements/isle-demo/tools/export-godot-town.js writes from the city page's own plan (ISLE.city on the owner's site
## file). Every lot is the page's: its kit pack, key, variant, place and turn. What differs from Esper:
##   the packs      the Islanders kit first, then the Iziz Vernacular (Izanitown's lots), the Beast Riders' and Mav's
##                  Refuge's (Ridertown's rookeries, stables and shrines); a variant a pack lacks drawn as the piece's #0
##                  (godot-worldbuilding pitfalls 36)
##   the wall       Kautoa's coral wall is the kit's own pieces (ie-wall, ie-watchtower, ie-gate) laid as lots
##                  (`wall_pieces`), not Esper's drawn adobe runs
##   the footing    a lot stands at the page's own y (core/city's stance: its base at the highest ground under it, +0.05),
##                  and where it stands on the slope (its drop over 0.35 m) on a footing of coral rag down to the lowest
##                  ground, 0.6 m into it, 0.92 of its footprint (src/60-isle-draw.js's footings): drawn and collided
##   the streets    the plan's ways as ground strips, the avenues and main streets paved in coral stone, the rest earth

const PACKS := ["islanders", "iziz-vernacular", "beast-riders", "mavs-refuge"]

var town_id := "kautoa"
var _pack_protos := {}      # pack -> {key#v: true}


const IsWards := preload("res://isles/is_wards.gd")
const IsModHouses := preload("res://isles/is_mod_houses.gd")
## the plan the town is built on: "wards" (isles/is_wards.gd, the Pacific re-plan, the owner's proposal step K2) or "js"
## (the JS export as laid); Kautoa takes the wards unless --plan=js
var plan_kind := ""
var js_lot_ids := {}                 # the JS plan's lots (id -> [x, z, ry]), kept when the ward plan replaces it (isles/is_sim_wards.gd)
var wards_stats := {}
var wards_audit := {}


func _init() -> void:
	data_dir = "res://data/kautoa/"
	laid_file = "laid.json"
	default_kit = "islanders"
	preload_camel_protos = false
	kit_order = PACKS.duplicate()


func load_data() -> bool:
	if not super.load_data():
		return false
	stats["variants_to_0"] = 0
	stats["lots_unpacked"] = 0
	for k: String in PACKS:
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/kits/%s.glb.json" % k))
		_pack_protos[k] = ((doc as Dictionary).get("prototypes", {}) as Dictionary) if doc is Dictionary else {}
	if not laid.has("centre"):
		var c := Vector2.ZERO
		var lots: Array = laid.get("lots", [])
		for L_v: Variant in lots:
			c += Vector2(float((L_v as Dictionary)["x"]), float((L_v as Dictionary)["z"]))
		c /= maxf(1.0, float(lots.size()))
		laid["centre"] = [c.x, c.y]
	for arr_key: String in ["lots", "wall_pieces"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
			var L: Dictionary = L_v
			var P: Dictionary = _pack_protos.get(str(L.get("kit", default_kit)), {})
			var kv := "%s#%d" % [str(L["key"]), int(L.get("v", 0))]
			if P.has(kv):
				continue
			if P.has(str(L["key"]) + "#0"):
				L["v"] = 0
				stats["variants_to_0"] += 1
			else:
				stats["lots_unpacked"] += 1
	_add_venue_lots()
	return true


## the systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 rows for Kautoa and Valapo; MONASTERY-NETWORK-SCOPE.md
## HM-12), laid here so the page's export keeps them: civic lots, which the ward plan keeps as they stand (isles/is_wards.gd
## KEEP_CLS) and plans its compounds round. Each on ground the plan leaves free (2026-12-15 probe on Kautoa's ward plan and
## Valapo's laid plan: no lot, way, green, wall or berth within 2 m); y is set on the ground at build (_seat_venues). The
## sim makes each a place of the page's kind (isles/is_sim_layer.gd _add_venue_places): the legation an embassy residence
## like the page's envoys' compounds, the court a hall, the chapterhouse a temple, the bonded warehouse and the smuggler's
## cellar stores. Stand-ins: the Iziz legation is the Dalab-built Izizian embassy (no Iziz legation piece), the cove cellar
## the Ring Sea pirates' smuggler vault; the Royal Kava Court is the palace kit's council pavilion, the HM-12 scriptorium the
## Sumba great uma (the scope's islanders spire-roofed house), Valapo's bonded warehouse the West harbour godown.
## Kautoa's are laid on the ward plan only: the JS plan (--plan=js) has no free ground for them.
const VENUES := {
	"kautoa": [
		{"id": "Kautoa.venue.legation", "kit": "dalab", "key": "dalab_embassy_iziz", "venue": "foreign_legation", "kind": "residence", "name": "Izizian Legation", "x": 854.0, "z": 1036.0, "ry": 0.6, "w": 34.0, "d": 32.0, "h": 15.0},
		{"id": "Kautoa.venue.court", "kit": "islanders", "key": "ip-pavilion", "venue": "magistrate_court", "kind": "hall", "name": "Royal Kava Court", "x": 420.0, "z": 1330.0, "ry": 0.6, "w": 11.0, "d": 14.0, "h": 17.0},
		{"id": "Kautoa.venue.chapter", "kit": "islanders", "key": "ie-house-great", "venue": "order_chapterhouse", "kind": "temple", "name": "HM-12 Order Chapterhouse (Sumba spire scriptorium)", "x": 316.0, "z": 814.0, "ry": 0.6, "w": 19.0, "d": 20.0, "h": 23.0},
		{"id": "Kautoa.venue.smuggler", "kit": "ringsea-pirates", "key": "pir-smuggler-vault", "venue": "smuggler_cellar", "kind": "warehouse", "name": "PF-01 Hooked-Sun Cove Cellar", "x": 1774.0, "z": 1060.0, "ry": 0.0, "w": 16.8, "d": 14.8, "h": 10.2},
	],
	"valapo": [
		{"id": "Valapo.venue.bonded", "kit": "islanders", "key": "iw-godown", "venue": "bonded_warehouse", "kind": "warehouse", "name": "Bonded Sea-Trade Warehouse", "x": 82.0, "z": -1734.0, "ry": -0.87, "w": 18.0, "d": 24.0, "h": 15.5},
	],
}


func _add_venue_lots() -> void:
	if town_id == "kautoa" and OS.get_cmdline_user_args().has("--plan=js"):
		return
	var lots: Array = laid.get("lots", [])
	var have := {}
	for L_v: Variant in lots:
		have[str((L_v as Dictionary)["id"])] = true
	for V_v: Variant in (VENUES.get(town_id, []) as Array):
		var V: Dictionary = (V_v as Dictionary).duplicate()
		if have.has(str(V["id"])):
			continue
		V["v"] = 0
		V["cls"] = "civic"
		V["role"] = str(V["venue"]).replace("_", " ")
		V["district"] = "venue"
		V["wealth"] = 1
		lots.append(V)
	laid["lots"] = lots


## each venue's base at the highest ground under it + 0.05 (the page's stance; the footing reaches down past the lowest)
func _seat_venues() -> void:
	if ground == null:
		return
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("venue", "")) == "" or L.get("y") != null:
			continue
		var ry: float = float(L["ry"])
		var hi := -INF
		for iu in range(3):
			for iv in range(3):
				var u: float = (iu * 0.5 - 0.5) * float(L["w"])
				var v: float = (iv * 0.5 - 0.5) * float(L["d"])
				hi = maxf(hi, _gy(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry)))
		L["y"] = snappedf(hi + 0.05, 0.01)
	_lots_cache = []


## every building's solid footprint box, kept so the walk-in pass (isles/is_walk_in.gd) can switch it off near the walker
## and put the piece's own boxes in its place: [{L, cs, pid}]
var walk_lots: Array = []


func _lot_colliders(L: Dictionary, _add_box: Callable, body: StaticBody3D) -> int:
	if L.has("wall") or str(L["key"]) in ["ie-wall", "ie-watchtower", "ie-gate"]:
		return 0
	if str(L.get("kit", "")) == "ismod":
		# a modular house: a solid box of its drawn size (the capture is the kit's closed shell: no door to walk in at)
		var pm: Dictionary = ((city.protos as Dictionary).get("ismod:%s#%d" % [str(L["key"]), int(L.get("v", 0))], {}) as Dictionary).get("meta", {})
		var bm := BoxShape3D.new()
		var hh := float(pm.get("h", 6.0))
		bm.size = Vector3(float(pm.get("w", float(L["w"]))) * 0.9, hh, float(pm.get("d", float(L["d"]))) * 0.9)
		var cm := CollisionShape3D.new()
		cm.shape = bm
		cm.transform = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + hh * 0.5, float(L["z"])))
		body.add_child(cm)
		return 1
	var fb := str(L.get("kit", default_kit))
	var parsed := KratorKits.parse_key(str(L["key"]), fb)
	var pid := str(parsed["qkey"]) + "#" + str(int(L.get("v", 0)))
	if city != null and not (city.protos as Dictionary).has(pid):
		pid = str(parsed["qkey"]) + "#0"
	var dims: Dictionary = _kit_dims(fb, str(L["key"]))
	var w: float = float(dims.get("w", 8.0))
	var d: float = float(dims.get("d", 8.0))
	var h: float = float(dims.get("h", 6.0))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(w * 0.92, h, d * 0.92)
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + h * 0.5, float(L["z"])))
	body.add_child(cs)
	walk_lots.append({"L": L, "cs": cs, "pid": pid})
	return 1


## the modular houses' prototypes go into the instancer with the kits' (isles/is_mod_houses.gd)
func _strip_kit_folk() -> void:
	super._strip_kit_folk()
	var r := IsModHouses.inject(self)
	stats["ismod_protos"] = int(r.get("protos", 0))
	stats["ismod_tris"] = int(r.get("tris", 0))
	stats["ismod_missing"] = (r.get("missing", []) as Array).size()


func _is_shore(L: Dictionary) -> bool:
	return bool(L.get("shore", false)) or L.has("harbour")


func _plan_lots() -> Array:
	if not _lots_cache.is_empty():
		return _lots_cache
	var out: Array = []
	for arr_key: String in ["lots", "wall_pieces"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
			var L: Dictionary = (L_v as Dictionary).duplicate()
			if not L.has("y"):
				L["y"] = _foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
			out.append(L)
	_lots_cache = out
	return out


func build_all(town_root: Node3D, wall_root: Node3D, flora_root: Node3D, water_root: Node3D) -> void:
	if plan_kind == "":
		plan_kind = "wards" if town_id == "kautoa" and not OS.get_cmdline_user_args().has("--plan=js") else "js"
	_seat_venues()
	if plan_kind == "wards":
		var t1 := Time.get_ticks_msec()
		var W := IsWards.new()
		for L_v: Variant in (laid.get("lots", []) as Array):
			var Lj: Dictionary = L_v
			js_lot_ids[str(Lj["id"])] = [float(Lj["x"]), float(Lj["z"]), float(Lj.get("ry", 0.0))]
		laid = W.plan(laid, Callable(ground, "height_at"))
		_lots_cache = []
		wards_stats = W.stats
		wards_audit = W.audit(laid)
		stats["ms_wards"] = Time.get_ticks_msec() - t1
		stats["wards_compounds"] = int(W.stats.get("compounds", 0))
	stats["plan"] = plan_kind
	_cut_into_slope()
	super.build_all(town_root, wall_root, flora_root, water_root)
	var t0 := Time.get_ticks_msec()
	build_footings(town_root)
	stats["ms_footings"] = Time.get_ticks_msec() - t0


## building back into the slope (the owner, 2026-12-13: "earthen ones and building back into the slope a bit are
## acceptable"): a lot on a slope is set down by half its drop, at most CUT_MAX, so its uphill side is dug in and its
## footing is lower; never below the ground in front of its door (the porch and its steps stay clear), never on the shore,
## the harbour or a wall. The page's drop is lowered with it.
const CUT_MAX := 1.0

func _cut_into_slope() -> void:
	var n := 0
	var cut_sum := 0.0
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if L.get("y") == null or bool(L.get("shore", false)) or L.has("harbour") or str(L.get("cls", "")) == "wall":
			continue
		var x: float = float(L["x"])
		var z: float = float(L["z"])
		var ry: float = float(L.get("ry", 0.0))
		var w: float = float(L.get("w", 0.0))
		var d: float = float(L.get("d", 0.0))
		if w <= 0.0 or d <= 0.0:
			continue
		var lo := INF
		for iu in range(3):
			for iv in range(3):
				var u: float = (iu * 0.5 - 0.5) * w
				var v: float = (iv * 0.5 - 0.5) * d
				lo = minf(lo, _gy(x + u * cos(ry) + v * sin(ry), z - u * sin(ry) + v * cos(ry)))
		var y: float = float(L["y"])
		var cut := minf(CUT_MAX, 0.5 * (y - lo))
		if cut <= 0.1:
			continue
		var front := _gy(x + sin(ry) * (d * 0.5 + 0.8), z + cos(ry) * (d * 0.5 + 0.8))
		var y2 := minf(y, maxf(y - cut, front - 0.1))
		if y - y2 <= 0.1:
			continue
		L["y"] = y2
		if L.get("drop") != null:
			L["drop"] = maxf(0.0, float(L["drop"]) - (y - y2))
		n += 1
		cut_sum += y - y2
	_lots_cache = []
	stats["cut_lots"] = n
	stats["cut_mean"] = snappedf(cut_sum / maxf(1.0, float(n)), 0.01)


## the footings on the slope (src/60-isle-draw.js's footings, made earthen): a terrace of rammed earth under each lot whose
## drop is over 0.35 m, its top 0.92 of the footprint at the base (y + 0.05), down drop + 0.6, its sides battered out
## like a dug bank (0.45 of its height, at most 1.6 m); one mesh a 120 m cell, and a box collider each (the top's footprint)
func build_footings(town_root: Node3D) -> void:
	var mat := lib_mat("earth.banco.eroded", 1.8, Vector3(0.74, 0.66, 0.56), 1.0)   # dug earth, the warm banco darkened to the ground's brown (earth.rammed is grey, meant to be tinted)
	var cells := {}
	var body := StaticBody3D.new()
	body.name = "FootingCollision"
	town_root.add_child(body)
	var n := 0
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var x: float = float(L["x"])
		var z: float = float(L["z"])
		var ry: float = float(L["ry"])
		# the page's drop, or the drop to the lowest of a 3 x 3 lattice under the footprint on this ground, whichever is
		# more (a landmark's page stance is on its own levelled platform: the palace's 102 x 122 m reaches lower ground)
		var drop: float = float(L.get("drop", 0.0)) if L.get("drop") != null else 0.0
		if not bool(L.get("shore", false)) and not L.has("harbour") and str(L.get("cls", "")) != "wall":
			var lo := INF
			for iu in range(3):
				for iv in range(3):
					var u: float = (iu * 0.5 - 0.5) * float(L["w"])
					var v: float = (iv * 0.5 - 0.5) * float(L["d"])
					lo = minf(lo, _gy(x + u * cos(ry) + v * sin(ry), z - u * sin(ry) + v * cos(ry)))
			drop = maxf(drop, float(L["y"]) - lo)
		L["foot_drop"] = drop
		if drop <= 0.35:
			continue
		var hw: float = float(L["w"]) * 0.46
		var hd: float = float(L["d"]) * 0.46
		var top: float = float(L["y"]) + 0.05
		var bot: float = top - drop - 0.6
		var k := Vector2i(int(floor(x / CHUNK_M)), int(floor(z / CHUNK_M)))
		if not cells.has(k):
			cells[k] = MeshBuild.new()
		var mb: MeshBuild = cells[k]
		_bank(mb, x, z, ry, hw, hd, top, bot, minf(1.6, (top - bot) * 0.45))
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(hw * 2.0, top - bot, hd * 2.0)
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(x, (top + bot) * 0.5, z))
		body.add_child(cs)
		n += 1
	for k2: Vector2i in cells.keys():
		_mi(town_root, "Footings_%d_%d" % [k2.x, k2.y], (cells[k2] as MeshBuild).mesh(mat), true)
	stats["footings"] = n


## a battered earthen terrace: a top of hw x hd at `top`, its four sides sloping out by `bat` down to `bot`
static func _bank(mb: MeshBuild, x: float, z: float, ry: float, hw: float, hd: float, top: float, bot: float, bat: float) -> void:
	var bx := Vector3(cos(ry), 0.0, -sin(ry))
	var bz := Vector3(sin(ry), 0.0, cos(ry))
	var c := Vector3(x, 0.0, z)
	var t := [c + bx * hw + bz * hd, c - bx * hw + bz * hd, c - bx * hw - bz * hd, c + bx * hw - bz * hd]
	var b := [c + bx * (hw + bat) + bz * (hd + bat), c - bx * (hw + bat) + bz * (hd + bat), c - bx * (hw + bat) - bz * (hd + bat), c + bx * (hw + bat) - bz * (hd + bat)]
	for i in 4:
		t[i].y = top
		b[i].y = bot
	mb.quad(t[0], t[1], t[2], t[3], Vector3.UP)
	for i in 4:
		var j := (i + 1) % 4
		var mid: Vector3 = (t[i] + t[j]) * 0.5 - c
		var out := Vector3(mid.x, 0.0, mid.z).normalized()
		var n := (out * (top - bot) + Vector3.UP * bat).normalized()
		mb.quad(t[i], t[j], b[j], b[i], n)


## the lot whose footprint holds (x, z), widened by pad metres; {} if none
func lot_at(x: float, z: float, pad := 0.0) -> Dictionary:
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var dx: float = x - float(L["x"])
		var dz: float = z - float(L["z"])
		var ry: float = float(L["ry"])
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		if absf(u) <= float(L["w"]) * 0.5 + pad and absf(v) <= float(L["d"]) * 0.5 + pad:
			return L
	return {}


func build_streets(town_root: Node3D) -> void:
	var earth := lib_mat("earth.floor.packed", 2.4)
	var paved := lib_mat("paving.flagstone", 3.2, Vector3(1.08, 1.04, 0.94), 0.35)
	var mb := MeshBuild.new()
	var pb := MeshBuild.new()
	var lift := {"avenue": 0.09, "main": 0.075, "side": 0.06, "alley": 0.05, "spur": 0.05}
	var wi := 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var cls := str(w.get("cls", "side"))
		var pts: Array = w["pts"]
		if bool(w.get("closed", false)) and pts.size() > 2:
			pts = pts.duplicate()
			pts.append(pts[0])
		_strip(pb if cls in ["avenue", "main"] else mb, pts, float(w.get("w", 5.0)), float(lift.get(cls, 0.06)) + 0.0015 * (wi % 7))
		wi += 1
		stats["street_strips"] += 1
	_mi(town_root, "Streets", mb.mesh(earth), false)
	_mi(town_root, "PavedStreets", pb.mesh(paved), false)

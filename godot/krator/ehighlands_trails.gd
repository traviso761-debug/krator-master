extends "res://guari/gu_apacheta.gd"
## The Eastern Highlands' trails, highways and apachetas in the open world, streamed round the eye
## (biomes/ehighlands/tools/bake_region_trails.py -> godot/data/ehighlands-ground/trails.json: the network's links walked again
## over the region's own ground, an apacheta on every crest a trail tops). Guari's own trail builder (guari/gu_apacheta.gd: the
## trodden path a stride wide faded at its edges, the travellers' cairns stone by stone) draws them; here only the 400 m
## pieces and the cairns within reach of the eye are built, and let go behind it. The highways are the Ancient roads: wider,
## paler, their tread of fitted stone. The MR-0 megaliths and Eye-Stones stand at their own places (krator/kmegalith.gd).

const KMegalith := preload("res://krator/kmegalith.gd")
const KBuild := preload("res://krator/kbuild.gd")
const DATA := "res://data/ehighlands-ground/trails.json"
const PIECE_R := 2600.0              # a path piece is built within this of the eye
const PIECE_R_EXT := 3600.0
const PIECE_DROP := 4600.0

static func effective_piece_r() -> float:
	return PIECE_R if OS.get_cmdline_user_args().has("--old-tree-lod") else PIECE_R_EXT
const CAIRN_R := 2600.0
const MEGA_R := 9000.0

var off := Vector2.ZERO
var pieces: Array = []               # [{trail index, k0, k1, centre Vector2, node}]
var cairn_recs: Array = []           # [{rec, centre, node}]
var mega_recs: Array = []            # [{rec, centre, node}]
var _mega_mats := {}
var _last := Vector2(INF, INF)
var _kind_w := {"trail": 0.9, "road": 1.6, "highway": 3.4}
var _cur_kind := "trail"
const TRAIL_BIN_M := 64.0
var _bins := {}                      # Vector2i(64 m cell) -> [[ax, az, bx, bz, half width]] the trail segments crossing it (trail_near)


func build(_scene: Node3D, p_ground: RefCounted) -> void:
	var t0 := Time.get_ticks_msec()
	ground = p_ground
	off = p_ground.get("off")
	if not FileAccess.file_exists(DATA):
		push_warning("ehighlands_trails: %s missing (python biomes/ehighlands/tools/bake_region_trails.py)" % DATA)
		return
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	_make_materials()
	for T_v: Variant in (doc.get("trails", []) as Array):
		var T: Dictionary = T_v
		var P: Array = []
		for p_v: Variant in (T["pts"] as Array):
			var p: Array = p_v
			P.append([float(p[0]) - off.x, float(p[1]) - off.y])
		var TT := {"id": str(T["id"]), "kind": str(T.get("kind", "trail")), "pts": P, "name": str(T.get("name", ""))}
		var ti := trails.size()
		trails.append(TT)
		var k0 := 0
		while k0 < P.size() - 1:
			var k1 := mini(k0 + PATH_PIECE, P.size() - 1)
			var a: Array = P[k0]
			var b: Array = P[k1]
			pieces.append({"t": ti, "k0": k0, "k1": k1, "c": Vector2((float(a[0]) + float(b[0])) * 0.5, (float(a[1]) + float(b[1])) * 0.5), "node": null})
			k0 = k1
	for C_v: Variant in (doc.get("apachetas", []) as Array):
		var C: Dictionary = (C_v as Dictionary).duplicate()
		C["x"] = float(C["x"]) - off.x
		C["z"] = float(C["z"]) - off.y
		# the trail's heading at the cairn (it stands to the trail's left)
		for TT2: Dictionary in trails:
			if str(TT2["id"]) == str(C.get("trail", "")):
				var P2: Array = TT2["pts"]
				var k := clampi(int(C.get("k", 0)), 1, P2.size() - 2)
				var pa: Array = P2[k - 1]
				var pb: Array = P2[k + 1]
				C["heading"] = atan2(-(float(pb[1]) - float(pa[1])), float(pb[0]) - float(pa[0]))
				break
		cairn_recs.append({"rec": C, "c": Vector2(float(C["x"]), float(C["z"])), "node": null})
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	KMegalith.build_materials(repo_root, _mega_mats)
	for M_v: Variant in (doc.get("megaliths", []) as Array) + (doc.get("eye_stones", []) as Array):
		var Mr: Dictionary = M_v
		mega_recs.append({"rec": Mr, "c": Vector2(float(Mr["x"]) - off.x, float(Mr["z"]) - off.y), "node": null,
			"eye": str(Mr.get("id", "")).begins_with("eye") or not Mr.has("formation")})
	_bin_trails()
	stats["trails"] = trails.size()
	stats["pieces_total"] = pieces.size()
	stats["cairns_total"] = cairn_recs.size()
	stats["megaliths_total"] = mega_recs.size()
	stats["build_ms"] = Time.get_ticks_msec() - t0


func _bin_trails() -> void:
	_bins = {}
	for TT: Dictionary in trails:
		var hw: float = _kind_w.get(str(TT["kind"]), 0.9)
		var P: Array = TT["pts"]
		for k in range(1, P.size()):
			var a: Array = P[k - 1]
			var b: Array = P[k]
			var s := [float(a[0]), float(a[1]), float(b[0]), float(b[1]), hw]
			for j in range(floori(minf(s[1], s[3]) / TRAIL_BIN_M), floori(maxf(s[1], s[3]) / TRAIL_BIN_M) + 1):
				for i in range(floori(minf(s[0], s[2]) / TRAIL_BIN_M), floori(maxf(s[0], s[2]) / TRAIL_BIN_M) + 1):
					var key := Vector2i(i, j)
					if not _bins.has(key):
						_bins[key] = []
					(_bins[key] as Array).append(s)


## (the distance from (x, z) to the nearest trail's edge, 0), or (INF, 0) with none in its 64 m cell or the next: what the rock
## scatter keeps off (krator/rocks/krock_scatter.gd, ctx trail_near). Safe on a worker: it reads the bins built once in build()
func trail_near(x: float, z: float) -> Vector2:
	var q := Vector2(x, z)
	var best := INF
	var ci := floori(x / TRAIL_BIN_M)
	var cj := floori(z / TRAIL_BIN_M)
	for j in range(cj - 1, cj + 2):
		for i in range(ci - 1, ci + 2):
			var L: Variant = _bins.get(Vector2i(i, j))
			if L == null:
				continue
			for s: Array in (L as Array):
				var a := Vector2(s[0], s[1])
				var ab := Vector2(s[2], s[3]) - a
				var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
				best = minf(best, q.distance_to(a + ab * t) - float(s[4]))
	return Vector2(maxf(best, 0.0) if best < INF else INF, 0.0)

## the pieces, the cairns and the stones within reach of the eye built (a few a frame), the far ones let go
func update(cam: Vector3) -> void:
	var cp := Vector2(cam.x, cam.z)
	if cp.distance_to(_last) < 60.0:
		return
	_last = cp
	var built := 0
	var pr := effective_piece_r()
	for P_v: Variant in pieces:
		var P: Dictionary = P_v
		var d := cp.distance_to(P["c"])
		if P["node"] == null and d < pr and built < 3:
			P["node"] = _piece(trails[int(P["t"])], int(P["k0"]), int(P["k1"]))
			built += 1
		elif P["node"] != null and d > PIECE_DROP:
			(P["node"] as Node).queue_free()
			P["node"] = null
	for C_v: Variant in cairn_recs:
		var C: Dictionary = C_v
		var dc := cp.distance_to(C["c"])
		if C["node"] == null and dc < CAIRN_R and built < 4:
			var before := get_child_count()
			_cairn(C["rec"])
			if get_child_count() > before:
				C["node"] = get_child(get_child_count() - 1)
			built += 1
		elif C["node"] != null and dc > CAIRN_R + 1000.0:
			(C["node"] as Node).queue_free()
			C["node"] = null
	for M_v: Variant in mega_recs:
		var Mg: Dictionary = M_v
		var dm := cp.distance_to(Mg["c"])
		if Mg["node"] == null and dm < MEGA_R and built < 4:
			Mg["node"] = _megalith(Mg)
			built += 1
		elif Mg["node"] != null and dm > MEGA_R + 3000.0:
			(Mg["node"] as Node).queue_free()
			Mg["node"] = null
	if built >= 3:
		_last = Vector2(INF, INF)       # more to build: again next frame
	var n_p := 0
	for P2_v: Variant in pieces:
		if (P2_v as Dictionary)["node"] != null:
			n_p += 1
	stats["pieces_built"] = n_p


## one 400 m piece of a trail: guari/gu_apacheta.gd's _path for its samples, its width and tread by the link's kind
func _piece(T: Dictionary, k0: int, k1: int) -> MeshInstance3D:
	var P: Array = T["pts"]
	var kind := str(T["kind"])
	var W: float = _kind_w.get(kind, PATH_W)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_c := Vector3.ZERO
	var tread := Color(0.74, 0.66, 0.54) if kind == "trail" else (Color(0.70, 0.62, 0.50) if kind == "road" else Color(0.66, 0.64, 0.60))
	var edge_a := 0.62 if kind == "trail" else (0.75 if kind == "road" else 0.92)
	for k in range(k0, k1 + 1):
		var a: Array = P[maxi(k - 1, 0)]
		var b: Array = P[mini(k + 1, P.size() - 1)]
		var dir := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).normalized()
		var side := Vector3(-dir.y, 0.0, dir.x)
		var w := W * (0.85 + 0.3 * KRand.unit(KRand.cell(SEED, String(T["id"]).hash() & 0xffff, k)))
		var x := float((P[k] as Array)[0])
		var z := float((P[k] as Array)[1])
		var c := Vector3(x, float(ground.call("height_at", x, z)) + 0.06, z)
		var l := c + side * w
		var r := c - side * w
		l.y = float(ground.call("height_at", l.x, l.z)) + 0.06
		r.y = float(ground.call("height_at", r.x, r.z)) + 0.06
		if k > k0:
			_tread_quad(st, prev_l, prev_c, c, l, 0.0, edge_a, tread)
			_tread_quad(st, prev_c, prev_r, r, c, edge_a, 0.0, tread)
		prev_l = l
		prev_r = r
		prev_c = c
	var mi := MeshInstance3D.new()
	mi.name = "%s_%d" % [String(T["id"]).replace(".", "_"), k0]
	mi.mesh = st.commit()
	mi.material_override = path_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = maxf(PATH_SEEN, effective_piece_r() + 400.0)
	mi.set_meta("krator", {"kit": "ehighlands-trails", "id": str(T["id"]), "label": "%s (%s)" % [str(T.get("name", T["id"])), kind.capitalize()]})
	add_child(mi)
	stats["path_pieces"] = int(stats["path_pieces"]) + 1
	return mi


func _tread_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, al: float, ar: float, col: Color) -> void:
	var ca := Color(col.r, col.g, col.b, al)
	var cb := Color(col.r, col.g, col.b, ar)
	st.set_normal(Vector3.UP)
	for v: Array in [[a, ca], [b, cb], [c, cb], [a, ca], [c, cb], [d, ca]]:
		st.set_color(v[1])
		st.add_vertex(v[0])


## an MR-0 megalith group or an Eye-Stone at its place (krator/kmegalith.gd, as the regional network draws them)
func _megalith(Mg: Dictionary) -> Node3D:
	var m: Dictionary = Mg["rec"]
	var c: Vector2 = Mg["c"]
	var holder := Node3D.new()
	holder.name = "Megalith_" + str(m.get("id", "mg"))
	add_child(holder)
	var B := KBuild.new()
	var cb := Callable(ground, "height_at")
	if bool(Mg["eye"]):
		var rec_e := {"x": c.x, "z": c.y, "glow": str(m.get("glow", "cyan")), "yaw": deg_to_rad(float(m.get("az_deg", 66.0))),
			"scale": 1.45, "design_seed": KRand.hash_ints(6131, [str(m.get("id", "")).hash()])}
		KMegalith.draw_eye_stone(rec_e, _mega_mats, cb, B, Vector3.ZERO)
	else:
		var form := str(m.get("formation", "solo"))
		if form.begins_with("circle"):
			form = "circle"
		var rec := {"x": c.x, "z": c.y, "formation": form, "sil": str(m.get("sil", "wafer_caged")), "state": str(m.get("state", "intact")),
			"glow": str(m.get("glow", "cyan")), "cycle": str(m.get("cycle", "lunar (double)")), "revered": bool(m.get("revered", false)),
			"yaw": deg_to_rad(float(m.get("az_deg", 66.0))), "scale": 1.65, "spacing": 24.0, "radius": 28.0 if form == "circle" else 18.0,
			"count": 7 if str(m.get("id", "")).contains("umapampa") else 5,
			"design_seed": KRand.hash_ints(4409, [str(m.get("id", "")).hash()])}
		KMegalith.draw_into(rec, _mega_mats, holder, cb, B, Vector3.ZERO)
	if not B.parts.is_empty():
		B.commit(holder, _mega_mats, "MR0_" + str(m.get("id", "")))
	stats["megaliths_built"] = int(stats.get("megaliths_built", 0)) + 1
	return holder

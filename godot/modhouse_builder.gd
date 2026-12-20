extends Node3D
## THE PLAYER SETTLEMENT BUILDER, a first working scene (core/modhouse/PROPOSALS.md P8 on P7): a player's camp, and Yuni's
## modular houses built in it from their draw-list packs (krator/modhouse/kmod_draw.gd), every change an op in the save's
## log (krator/modhouse/kmod_builder.gd, the twin of openworld/outposts/src/20-outposts-houses.js).
##
##   click the ground        plan a house of the chosen wealth there (Q / E turn it first; 1 2 3 choose poor, middle, rich)
##   click a house           select it, and the slot under the cursor (a window, a door, the roofline...)
##   Tab / Shift+Tab         the next / previous part the rules allow in that slot (a storey's windows change together)
##   R                       pick another house of the same wealth (while planned)
##   W                       the next wall wash
##   G                       deliver every good still owed; K the crew works a day (8 h each); F finish (only with the
##                           whole bill delivered and the work done); Delete remove
##   B                       pieces mode (and back): the Building and Placement Kit's hand (krator/outposts/kpk_outpost.gd):
##                           its catalogue at the bottom, a green or red ghost under the cursor, R turn, 1-6 its modes,
##                           Ctrl+Z undo; every piece an op in the camp's log, paid in kg from the camp's store; docks
##                           only on the camp's pond, the rest only on land, nothing on a house's lot or past the claim
##   M                       furniture mode in the selected built house (and back):
##     PageUp / PageDown       the storey (the house is cut away above it)
##     [ / ]                   the previous / next piece of the catalog (Yuni and generic); Q / E turn it
##     P                       place a piece from the camp's store, or build it in place (goods, then crafters' labour)
##     click a floor           set the piece down there (a surface piece on the piece under it; a wall piece snaps its back
##                             to the nearest wall); click a piece to select it
##     G / K / F               deliver its goods / the crew works 2 h / finish it; Delete take it up (or give it up)
##   right drag / wheel / arrow keys   the camera
## A planned house stands ghosted; once goods are delivered it is building, and finished it is built. The HUD (English, a
## HUD only) shows the house, its slot, its bill and what is owed, and why an op was refused.
##   godot --path godot res://modhouse_builder.tscn [-- --shot=<png>] [-- --shot-furniture=<png>] [-- --shot-pieces=<png>] [-- --demo]
##                           (--demo, or the Gallery's Objects card: the --shot-pieces camp laid out, left open to build on; F2 the Gallery)
##                           (--shot builds a scripted street, saves, quits; --shot-furniture furnishes a house, cut away)
## The crew: three of the camp's people with their construction (houses) and crafting (furniture) skills; in the game
## these are the party members' progress records (KModFurniture.skill_of).

const CAMP := "ps-camp"
var B := KModBuilder.new(20261214)
var packs: Dictionary
var wealth := "middle"
var turn := 0.0
var menu_i := {"poor": 0, "middle": 0, "rich": 0}
var nodes := {}            # house id -> Node3D
var sel := ""
var sel_slot := ""
var msg := ""
var cam: Camera3D
var pivot := Vector3(0, 3, 0)
var yaw := 0.6
var pitch := -0.55
var dist := 70.0
var hud: Label
var shot := ""
var shot_furn := ""
var frames := 0
var F := KModFurniture.new(B)
var mode := "houses"       # or "furniture"
var level := 0
var piece_i := 0
var piece_keys: Array = []
var build_mode := false    # false: place from the store; true: build in place
var fsel := ""
var fnodes := {}           # furniture id -> Node3D
var K: KPkOutpost           # the camp's pieces (the Building and Placement Kit's hand)
var pk: PKBuildSystem3D
var pk_hud: PKBuildHUD
var shot_pieces := ""
var demo := false           # --demo or the Gallery's card (pieces_demo): the scripted camp, left open
## the camp's store of building goods, kg (the game's is bounded by its drawn containers: CARGO.md)
var camp_store := {"timber": 30000, "marble": 160000, "iron": 400, "clay": 8000}
const POND_Z := -42.0      # the camp's pond: z below this, inside the claim
const CREW := [{"by": "pc-ana", "construction": 45.0, "crafting": 60.0}, {"by": "pc-bo", "construction": 30.0, "crafting": 20.0},
	{"by": "pc-cy", "construction": 70.0, "crafting": 35.0}]
const STORE := {"kind": "store", "id": "st-camp"}


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot = a.substr(7)
		if a.begins_with("--shot-furniture="):
			shot_furn = a.substr(17)
			shot = shot_furn
		if a.begins_with("--shot-pieces="):
			shot_pieces = a.substr(14)
			shot = shot_pieces
		if a == "--demo":
			demo = true
	if bool(KratorGalleryNav.pending_entry.get("pieces_demo", false)):
		demo = true
	packs = KModDraw.load_kit("yuni")
	for k: String in KModFurniture.pieces():
		piece_keys.append(k)
	piece_keys.sort()
	# the camp's store holds one of every piece (the game asks its real stores and inventories)
	F.has = func(from: Dictionary, _key: String, _by: String) -> bool: return String(from["kind"]) == "store" and String(from["id"]) == "st-camp"
	_stage()
	B.apply({"op": "ADD", "id": CAMP, "rec": {"id": CAMP, "state": "active", "place": {"x": 0.0, "z": 0.0, "r": 60.0}}})
	_pieces_setup()
	if shot_pieces != "" or demo:
		_scripted_pieces()
	elif shot_furn != "":
		_scripted_furniture()
	elif shot != "":
		_scripted()
	_hud()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.72, 0.79, 0.86)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.56, 0.53, 0.48)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 38, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(260, 260)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.66, 0.53, 0.37)
	g.material_override = gm
	add_child(g)
	# the claim's edge, a ring of stakes
	var stake := StandardMaterial3D.new()
	stake.albedo_color = Color(0.36, 0.26, 0.17)
	for i in 48:
		var a := TAU * float(i) / 48.0
		var s := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.15, 1.0, 0.15)
		s.mesh = bm
		s.material_override = stake
		s.position = Vector3(cos(a) * 60.0, 0.5, sin(a) * 60.0)
		add_child(s)
	# the ground's collision (layer 1: the kit aims at it) and the camp's pond
	var gb := StaticBody3D.new()
	gb.collision_layer = 1
	var gs := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(260, 1, 260)
	gs.shape = gbox
	gs.position.y = -0.5
	gb.add_child(gs)
	add_child(gb)
	var pond := MeshInstance3D.new()
	var pq := PlaneMesh.new()
	pq.size = Vector2(150, 40)
	pond.mesh = pq
	pond.position = Vector3(0, 0.03, POND_Z - 20.0)
	var wsm := ShaderMaterial.new()
	wsm.shader = load("res://shaders/water_still.gdshader")
	wsm.set_shader_parameter("colour", Vector3(0.03, 0.09, 0.1))
	wsm.set_shader_parameter("roughness", 0.05)
	pond.material_override = wsm
	add_child(pond)
	cam = Camera3D.new()
	cam.fov = 50
	add_child(cam)
	_place_cam()


func _place_cam() -> void:
	var off := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)) * dist
	cam.position = pivot + off
	cam.look_at_from_position(cam.position, pivot)


func _hud() -> void:
	if hud == null:
		hud = Label.new()
		hud.position = Vector2(12, 92)   # below the kit's mode bar (pieces mode)
		hud.add_theme_color_override("font_color", Color(0.08, 0.06, 0.05))
		var cl := CanvasLayer.new()
		add_child(cl)
		cl.add_child(hud)
	var t := "Wealth: %s (1 2 3)   turn %d deg (Q E)   houses: %d\n" % [wealth, int(rad_to_deg(turn)), B.list(CAMP).size()]
	if sel != "":
		var H: Dictionary = B.houses.get(sel, {})
		t += "%s  %s  %s  stage: %s\n" % [sel, H.get("menu", ""), H.get("wealth", ""), H.get("stage", "")]
		t += "slot: %s  (Tab: next part)\n" % (sel_slot if sel_slot != "" else "-")
		t += "bill: %s\nowed: %s\n" % [_kg(B.bill(sel)), _kg(B.owed(sel))]
	if mode == "pieces":
		t += "PIECES (B back)   store: %s   pieces: %d\n" % [_kg(K.store), KPkOutpost.fold(B.oplog, CAMP).size()]
	if mode == "furniture":
		t += "FURNITURE (M back)   storey %d (PgUp PgDn)   piece: %s (%s; [ ])   %s (P)\n" % [level, _piece(), String(KModFurniture.piece(_piece()).get("anchor", "")),
			"build in place" if build_mode else "place from the camp store"]
		if fsel != "":
			var X := F.get_rec(fsel)
			t += "%s  %s  %s  room %s\n" % [fsel, X.get("piece", ""), X.get("stage", ""), X.get("room", "")]
			var pg := F.progress(fsel)
			if not pg.is_empty():
				t += "owed: %s   work %.1f of %.1f h (crafting)\n" % [_kg(F.owed(fsel)), float(pg["work"]), float(pg["need"])]
	elif sel != "" and not B.progress(sel).is_empty():
		var hp := B.progress(sel)
		t += "work %.0f of %.0f h (construction; K: the crew works a day)\n" % [float(hp["work"]), float(hp["need"])]
	if msg != "":
		t += msg
	hud.text = t


static func _kg(d: Dictionary) -> String:
	var ks := d.keys()
	ks.sort()
	var parts: Array = []
	for k: String in ks:
		parts.append("%s %d kg" % [k, int(round(float(d[k])))])
	return ", ".join(parts) if not parts.is_empty() else "nothing"


func _redraw(id: String) -> void:
	if nodes.has(id):
		(nodes[id] as Node3D).queue_free()
		nodes.erase(id)
	if not B.houses.has(id):
		return
	var opts := {}
	if mode == "furniture" and id == sel:
		opts["cut_y"] = _floor_y(id, level) + 1.3
	var n := B.draw(self, id, opts)
	nodes[id] = n
	if String(B.houses[id]["stage"]) == "planned":
		for c: Node in n.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).transparency = 0.55


func _do(op: Dictionary) -> bool:
	var r := F.apply(op)
	if r["ok"] and String(op.get("id", "")).begins_with("pf-"):
		_redraw_furniture()
	msg = "" if r["ok"] else "refused: " + String(r["why"])
	if r["ok"] and op.has("id") and String(op["id"]).begins_with("ph-"):
		_redraw(String(op["id"]))
	_hud()
	return bool(r["ok"])


func _piece() -> String:
	return String(piece_keys[piece_i % piece_keys.size()]) if not piece_keys.is_empty() else ""


## the house's rooms as it stands
func _rooms(id: String) -> Array:
	var H: Dictionary = B.houses.get(id, {})
	if H.is_empty():
		return []
	return KModFurniture._interior_of(KModBuilder.pack(String(H["kit"]), String(H["menu"])), H["edits"])["rooms"]


func _floor_y(id: String, lv: int) -> float:
	for r: Dictionary in _rooms(id):
		if int(r["level"]) == lv:
			return float(r["y"])
	return 0.0


func _levels(id: String) -> int:
	var n := 0
	for r: Dictionary in _rooms(id):
		n = maxi(n, int(r["level"]) + 1)
	return n


func _crew(skill: String) -> Array:
	var out: Array = []
	for c: Dictionary in CREW:
		out.append({"by": c["by"], "skill": c[skill]})
	return out


func _redraw_furniture() -> void:
	for k: String in fnodes:
		(fnodes[k] as Node3D).queue_free()
	fnodes.clear()
	if mode != "furniture" or sel == "" or not nodes.has(sel):
		return
	# the storey's floors, light, so its rooms read in the cutaway (the ground storey stands on the dark plinth)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.78, 0.69, 0.55)
	for r: Dictionary in _rooms(sel):
		if int(r["level"]) != level:
			continue
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for q: Variant in r["poly"]:
			lo = lo.min(KModFurniture._v2(q))
			hi = hi.max(KModFurniture._v2(q))
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(hi.x - lo.x, 0.01, hi.y - lo.y)
		mi.mesh = bm
		mi.material_override = fm
		mi.position = Vector3((lo.x + hi.x) * 0.5, float(r["y"]) + 0.005, (lo.y + hi.y) * 0.5)
		(nodes[sel] as Node3D).add_child(mi)
		fnodes["floor:" + String(r["id"])] = mi
	for X: Dictionary in F.list(sel):
		if int(X["level"]) > level:
			continue
		var n := F.draw(self, nodes[sel], String(X["id"]))
		if n:
			fnodes[String(X["id"])] = n


func _furniture_mode(on: bool) -> void:
	if on and (sel == "" or String(B.houses.get(sel, {}).get("stage", "")) != "built"):
		msg = "select a built house first (G deliver, K work, F finish)"
		return
	mode = "furniture" if on else "houses"
	level = 0
	fsel = ""
	if sel != "":
		_redraw(sel)
	_redraw_furniture()


## a click in furniture mode: a piece under the ray selects it; else the storey's floor there takes the chosen piece
func _click_furniture(from: Vector3, dir: Vector3) -> void:
	var n: Node3D = nodes[sel]
	var inv := n.global_transform.affine_inverse()
	var lf: Vector3 = inv * from
	var ld: Vector3 = (inv.basis * dir).normalized()
	var best := ""
	var bd := INF
	for X: Dictionary in F.list(sel):
		if not fnodes.has(String(X["id"])):
			continue
		var fn: Node3D = fnodes[String(X["id"])]
		var pc := KModFurniture.piece(String(X["piece"]))
		var b: Array = pc["bounds"]
		var fi := fn.transform.affine_inverse()
		var hit: Variant = AABB(Vector3(b[0], 0, b[2]), Vector3(float(b[3]) - float(b[0]), float(pc["h"]), float(b[5]) - float(b[2]))).intersects_ray(fi * lf, (fi.basis * ld).normalized())
		if hit is Vector3 and (fi * lf).distance_to(hit) < bd:
			bd = (fi * lf).distance_to(hit)
			best = String(X["id"])
	var y := _floor_y(sel, level)
	if absf(ld.y) < 1e-4:
		return
	var t := (y - lf.y) / ld.y
	var p := lf + ld * t
	var key := _piece()
	var pc2 := KModFurniture.piece(key)
	var on: Variant = null
	if String(pc2.get("anchor", "")) == "surface":
		on = best if best != "" else null
		if best != "":
			var ob: Node3D = fnodes[best]
			var top := float(KModFurniture.piece(String(F.get_rec(best)["piece"]))["h"])
			var t2 := (y + top - lf.y) / ld.y
			p = lf + ld * t2
			var _o := ob
	elif best != "" and t > 0.0 and bd < (lf.distance_to(p)):
		fsel = best
		msg = ""
		_hud()
		return
	var at := {"x": snappedf(p.x, 0.01), "z": snappedf(p.z, 0.01), "ry": turn}
	if String(pc2.get("anchor", "")) == "wall":
		at = _snap_wall(pc2, at)
	var id := F.new_id(sel, at, 3)
	var op := {"op": "FURN_BUILD" if build_mode else "FURN_PLACE", "id": id, "house": sel, "piece": key, "level": level, "at": at, "by": "pc-ana", "day": 3}
	if not build_mode:
		op["from"] = STORE
	if on != null:
		op["on"] = on
	if _do(op):
		fsel = id


## a wall piece's back to the nearest wall of the storey's room under it, facing in
func _snap_wall(pc: Dictionary, at: Dictionary) -> Dictionary:
	var c := Vector2(float(at["x"]), float(at["z"]))
	var best := {}
	var bd := INF
	for r: Dictionary in _rooms(sel):
		if int(r["level"]) != level or not KModFurniture.in_poly(c, r["poly"], 0.02):
			continue
		var poly: Array = r["poly"]
		var mid := Vector2.ZERO
		for q: Variant in poly:
			mid += KModFurniture._v2(q)
		mid /= float(poly.size())
		for e in poly.size():
			var A := KModFurniture._v2(poly[e])
			var Bv := KModFurniture._v2(poly[(e + 1) % poly.size()])
			var d := KModFurniture._seg_dist(c, A, Bv)
			if d < bd:
				var u := (Bv - A).normalized()
				var nrm := Vector2(-u.y, u.x)
				if nrm.dot(mid - A) < 0.0:
					nrm = -nrm
				var foot := A + u * clampf((c - A).dot(u), 0.0, (Bv - A).length())
				# the piece's +z (Basis(UP, ry) turns local +z to (sin ry, cos ry)) faces into the room
				var ry := atan2(nrm.x, nrm.y)
				var back := -float(pc["bounds"][2]) + 0.001
				bd = d
				best = {"x": snappedf(foot.x + nrm.x * back, 0.001), "z": snappedf(foot.y + nrm.y * back, 0.001), "ry": ry}
	return best if not best.is_empty() else at


func _menu_id(w: String) -> String:
	var m := KModDraw.menu(packs, w)
	return m[int(menu_i[w]) % m.size()]


func _plan(at: Vector3) -> void:
	var a := {"x": at.x, "z": at.z, "ry": turn}
	var id := B.new_id(CAMP, a, 1)
	var lot: Dictionary = KModBuilder.pack("yuni", _menu_id(wealth))["lot"]
	var why := K.clear_of(KModBuilder.footprint({"at": a, "lot": lot}), pk.builder) if K != null else ""
	if why != "":
		msg = "refused: " + why
		_hud()
		return
	if _do({"op": "HOUSE_ADD", "id": id, "outpost": CAMP, "kit": "yuni", "menu": _menu_id(wealth), "at": a, "day": 1}):
		sel = id
		sel_slot = ""
		menu_i[wealth] = int(menu_i[wealth]) + 1


## the slot's allowed parts in order (its current one included), for Tab
func _cycle(dir: int) -> void:
	if sel == "" or sel_slot == "":
		return
	var H: Dictionary = B.houses[sel]
	var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
	var group := ""
	for g: String in (P.get("groups", {}) as Dictionary):
		if (P["groups"][g] as Array).has(sel_slot):
			group = g
	var id := group if group != "" else sel_slot
	var opts: Array = ((P["alts"] as Dictionary).get(id, {}) as Dictionary).keys()
	var cur := String(KModDraw.apply(P, H["edits"])["slots"].get(sel_slot, ""))
	if not opts.has(cur):
		opts.append(cur)
	opts.sort()
	if opts.size() < 2:
		msg = "nothing else is allowed in " + sel_slot
		_hud()
		return
	var next := String(opts[(opts.find(cur) + dir + opts.size()) % opts.size()])
	var e := {"group": group, "part": next} if group != "" else {"slot": sel_slot, "part": next}
	_do({"op": "HOUSE_EDIT", "id": sel, "edit": e, "day": 1})


func _wash() -> void:
	if sel == "":
		return
	var H: Dictionary = B.houses[sel]
	var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
	var vals: Array = []
	var sa: Dictionary = (P.get("styleAlts", {}) as Dictionary).get("wall", {})
	for v: String in sa:
		if not (sa[v] as Dictionary).get("whole", false):
			vals.append(v)
	vals.append(String(P["style"]["wall"]))
	vals.sort()
	var cur := String(P["style"]["wall"])
	for e: Dictionary in H["edits"]:
		if e.has("style") and String(e["style"]) == "wall":
			cur = String(e["value"])
	_do({"op": "HOUSE_EDIT", "id": sel, "edit": {"style": "wall", "value": vals[(vals.find(cur) + 1) % vals.size()]}, "day": 1})


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = maxf(12.0, dist * 0.9)
			_place_cam()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = minf(220.0, dist * 1.1)
			_place_cam()
		elif mb.button_index == MOUSE_BUTTON_LEFT and mode != "pieces":
			_click(mb.position)
	elif ev is InputEventMouseMotion and (ev as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT:
		var mm := ev as InputEventMouseMotion
		yaw -= mm.relative.x * 0.006
		pitch = clampf(pitch - mm.relative.y * 0.006, -1.45, -0.08)
		_place_cam()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
			return
		if k == KEY_B and mode != "furniture":
			_pieces_mode(mode != "pieces")
			_hud()
			return
		if mode == "pieces":
			return
		if k == KEY_M:
			_furniture_mode(mode != "furniture")
			_hud()
			return
		if mode == "furniture":
			_furniture_key(k)
			_hud()
			return
		match k:
			KEY_1: wealth = "poor"
			KEY_2: wealth = "middle"
			KEY_3: wealth = "rich"
			KEY_Q: turn -= PI / 8.0
			KEY_E: turn += PI / 8.0
			KEY_TAB: _cycle(-1 if (ev as InputEventKey).shift_pressed else 1)
			KEY_W: _wash()
			KEY_R:
				if sel != "":
					var w := String(B.houses[sel]["wealth"])
					menu_i[w] = int(menu_i[w]) + 1
					_do({"op": "HOUSE_REROLL", "id": sel, "menu": _menu_id(w), "day": 1})
			KEY_G:
				if sel != "":
					var o := B.owed(sel)
					if not o.is_empty():
						_do({"op": "HOUSE_DELIVER", "id": sel, "goods": o, "day": 2})
			KEY_K:
				if sel != "":
					_do({"op": "HOUSE_WORK", "id": sel, "crew": _crew("construction"), "hours": 8, "day": 2})
			KEY_F:
				if sel != "":
					_do({"op": "HOUSE_FINISH", "id": sel, "day": 2})
			KEY_DELETE:
				if sel != "":
					_do({"op": "HOUSE_REMOVE", "id": sel, "day": 2})
					sel = ""
		_hud()


func _furniture_key(k: int) -> void:
	match k:
		KEY_PAGEUP:
			level = mini(level + 1, _levels(sel) - 1)
			_redraw(sel)
			_redraw_furniture()
		KEY_PAGEDOWN:
			level = maxi(level - 1, 0)
			_redraw(sel)
			_redraw_furniture()
		KEY_BRACKETRIGHT: piece_i += 1
		KEY_BRACKETLEFT: piece_i = (piece_i - 1 + piece_keys.size()) % piece_keys.size()
		KEY_Q: turn -= PI / 8.0
		KEY_E: turn += PI / 8.0
		KEY_P: build_mode = not build_mode
		KEY_G:
			if fsel != "" and not F.owed(fsel).is_empty():
				_do({"op": "FURN_DELIVER", "id": fsel, "goods": F.owed(fsel), "day": 3})
		KEY_K:
			if fsel != "":
				_do({"op": "FURN_WORK", "id": fsel, "crew": _crew("crafting"), "hours": 2, "day": 3})
		KEY_F:
			if fsel != "":
				_do({"op": "FURN_FINISH", "id": fsel, "day": 3})
		KEY_DELETE:
			if fsel != "":
				var X := F.get_rec(fsel)
				if String(X.get("stage", "")) in ["placed", "built"]:
					_do({"op": "FURN_TAKE", "id": fsel, "by": "pc-ana", "to": STORE, "day": 3})
				else:
					_do({"op": "FURN_REMOVE", "id": fsel, "day": 3})
				if F.get_rec(fsel).is_empty():
					fsel = ""
					_redraw_furniture()


func _process(dt: float) -> void:
	var v := Vector3.ZERO
	if Input.is_key_pressed(KEY_LEFT): v.x -= 1
	if Input.is_key_pressed(KEY_RIGHT): v.x += 1
	if Input.is_key_pressed(KEY_UP): v.z -= 1
	if Input.is_key_pressed(KEY_DOWN): v.z += 1
	if v != Vector3.ZERO:
		pivot += Basis(Vector3.UP, yaw) * v * dt * dist * 0.6
		_place_cam()
	if shot != "":
		frames += 1
		if frames == 20:
			get_viewport().get_texture().get_image().save_png(shot)
			print("modhouse_builder: wrote ", shot)
			get_tree().quit()


func _click(sp: Vector2) -> void:
	var from := cam.project_ray_origin(sp)
	var dir := cam.project_ray_normal(sp)
	if mode == "furniture":
		_click_furniture(from, dir)
		return
	# a house first: its slot under the ray, in its own frame
	var best := ""
	var bd := INF
	for id: String in nodes:
		var n: Node3D = nodes[id]
		var inv := n.global_transform.affine_inverse()
		var H: Dictionary = B.houses[id]
		var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
		var lf: Vector3 = inv * from
		var ld: Vector3 = (inv.basis * dir).normalized()
		var lot := AABB(Vector3(-float(H["lot"]["w"]) * 0.5, 0, -float(H["lot"]["d"]) * 0.5), Vector3(float(H["lot"]["w"]), 20, float(H["lot"]["d"])))
		var hit: Variant = lot.intersects_ray(lf, ld)
		if hit is Vector3 and lf.distance_to(hit) < bd:
			bd = lf.distance_to(hit)
			best = id
			sel_slot = KModDraw.pick(P, H["edits"], lf, ld)
	if best != "":
		sel = best
		msg = ""
		_hud()
		return
	if absf(dir.y) > 1e-4:
		var t := -from.y / dir.y
		if t > 0.0:
			_plan(from + dir * t)


## --shot: a small street, planned, edited, delivered and finished, for a screenshot
func _scripted() -> void:
	var spots := [[-30.0, 0.0, "poor"], [-14.0, 0.0, "middle"], [4.0, 0.0, "middle"], [26.0, 0.0, "rich"], [-8.0, -26.0, "rich"], [22.0, -26.0, "poor"]]
	for s: Array in spots:
		wealth = s[2]
		_plan(Vector3(s[0], 0, s[1]))
		var H: Dictionary = B.houses.get(sel, {})
		if H.is_empty():
			continue
		var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
		for id: String in (P["alts"] as Dictionary):
			if id.begins_with("windows."):
				_do({"op": "HOUSE_EDIT", "id": sel, "edit": {"group": id, "part": (P["alts"][id] as Dictionary).keys()[0]}, "day": 1})
				break
		if s[0] < 20.0:
			_do({"op": "HOUSE_DELIVER", "id": sel, "goods": B.owed(sel), "day": 2})
			var need := float(B.progress(sel)["need"])
			for d in 60:
				if float(B.progress(sel)["work"]) >= need:
					break
				_do({"op": "HOUSE_WORK", "id": sel, "crew": _crew("construction"), "hours": 8 * 6, "day": 2 + d})
			_do({"op": "HOUSE_FINISH", "id": sel, "day": 62})
	pivot = Vector3(0, 2, -8)
	dist = 85.0
	_place_cam()


## --shot-furniture: a middle house built by the crew, each ground-storey room furnished (pieces placed from the store,
## a chest built in place by the crew), each spot found with the placer's own preview (KModFurniture.fit), cut away
func _scripted_furniture() -> void:
	wealth = "middle"
	menu_i["middle"] = 2
	_plan(Vector3(0, 0, 0))
	_do({"op": "HOUSE_DELIVER", "id": sel, "goods": B.owed(sel), "day": 2})
	while float(B.progress(sel)["work"]) < float(B.progress(sel)["need"]):
		if not _do({"op": "HOUSE_WORK", "id": sel, "crew": _crew("construction"), "hours": 48, "day": 2}):
			break
	_do({"op": "HOUSE_FINISH", "id": sel, "day": 60})
	_furniture_mode(true)
	var plan := {"hall": ["yuni_common_kilim", "yuni_court_mosaic_divan", "yuni_common_low_table", "yuni_common_bowl", "yuni_sahelian_calabash_rack", "yuni_poor_clay_pots"],
		"living": ["yuni_common_kilim", "yuni_common_floor_seating", "yuni_common_low_table", "yuni_common_jug_cups", "yuni_common_wall_shelves"],
		"kitchen": ["yuni_common_cooking_hearth", "yuni_common_water_jars", "yuni_common_storage_chest", "yuni_poor_food_pot", "yuni_common_grain_sacks"]}
	for r: Dictionary in _rooms(sel):
		if int(r["level"]) != 0 or not plan.has(String(r["id"])):
			continue
		var last := ""
		for key: String in plan[String(r["id"])]:
			var id := _fit_somewhere(r, key, last, key == "yuni_common_storage_chest")
			if id != "" and String(KModFurniture.piece(key)["anchor"]) == "floor" and float(KModFurniture.piece(key)["h"]) > 0.3:
				last = id
	level = 0
	_redraw(sel)
	_redraw_furniture()
	pivot = Vector3(0, 1, 0)
	dist = 15.0
	yaw = 0.45
	pitch = -1.0
	_place_cam()
	_hud()


## the first spot in the room (a 0.2 m grid, four turns) where the piece fits; a surface piece on `on`; built when asked
func _fit_somewhere(r: Dictionary, key: String, on: String, build: bool) -> String:
	var pc := KModFurniture.piece(key)
	var xs: Array = []
	var zs: Array = []
	for q: Array in r["poly"]:
		xs.append(float(q[0]))
		zs.append(float(q[1]))
	level = int(r["level"])
	var cands: Array = []
	if String(pc["anchor"]) == "surface":
		if on == "":
			return ""
		var o: Dictionary = F.get_rec(on)
		cands.append({"x": float(o["at"]["x"]) + 0.12, "z": float(o["at"]["z"]) + 0.1, "ry": 0.0})
	else:
		var x := float(xs.min()) + 0.3
		while x < float(xs.max()):
			var z := float(zs.min()) + 0.3
			while z < float(zs.max()):
				for k in 4:
					var at := {"x": snappedf(x, 0.01), "z": snappedf(z, 0.01), "ry": PI * 0.5 * k}
					cands.append(_snap_wall(pc, at) if String(pc["anchor"]) == "wall" else at)
				z += 0.2
			x += 0.2
	for at: Dictionary in cands:
		var rec := {"house": sel, "piece": key, "level": level, "at": at}
		if String(pc["anchor"]) == "surface":
			rec["on"] = on
		if F.fit(rec) != "":
			continue
		var id := F.new_id(sel, at, 61)
		var op := {"op": "FURN_BUILD" if build else "FURN_PLACE", "id": id, "house": sel, "piece": key, "level": level, "at": at, "by": "pc-ana", "day": 61}
		if not build:
			op["from"] = STORE
		if rec.has("on"):
			op["on"] = on
		if not _do(op):
			return ""
		if build:
			_do({"op": "FURN_DELIVER", "id": id, "goods": F.owed(id), "day": 61})
			while String(F.get_rec(id)["stage"]) != "built" and _do({"op": "FURN_WORK", "id": id, "crew": _crew("crafting"), "hours": 2, "day": 61}):
				if _do({"op": "FURN_FINISH", "id": id, "day": 61}):
					break
		return id
	print("modhouse_builder: no spot for ", key, " in ", r["id"])
	return ""


## ---------------------------------------------------------------- pieces: the Building and Placement Kit's hand
func _pieces_setup() -> void:
	K = KPkOutpost.new(B, CAMP, camp_store)
	K.water_at = func(_x: float, z: float) -> bool: return z < POND_Z
	pk = PKBuildSystem3D.new()
	pk.catalog = K.catalog()
	pk.camera = cam
	pk.terrain_mask = 1
	pk.input_enabled = false
	add_child(pk)
	K.attach(pk.builder)
	pk.set_cost_handler(pk.builder.cost_handler)
	pk.builder.surface_snap = 0.25
	var cl := CanvasLayer.new()
	add_child(cl)
	pk_hud = PKBuildHUD.new()
	cl.add_child(pk_hud)
	pk_hud.bind(pk)
	pk_hud.visible = false


func _pieces_mode(on: bool) -> void:
	mode = "pieces" if on else "houses"
	pk.input_enabled = on
	pk_hud.visible = on
	if not on:
		pk.cancel()
	msg = ""


func _piece_at(key: String, at: Vector3, angle := 0.0) -> void:
	var bl := pk.catalog.get_buildable(StringName(key))
	if bl == null:
		print("modhouse_builder: no piece ", key, " (its set is absent)")
		return
	var r := pk.builder.place_at(bl, at, angle)
	if not r.ok:
		print("modhouse_builder: %s at %s refused: %s" % [key, at, r.reason])


## --shot-pieces: two houses built, then the kit's hand: a fenced yard with crates and a wagon, a stone quay on the pond
## with a wooden pier out from it, a crane and a pergola on the shore; a crate's ghost under the cursor; the camera on it
func _scripted_pieces() -> void:
	for s: Array in [[-16.0, 2.0, "middle"], [14.0, 6.0, "rich"]]:
		wealth = s[2]
		_plan(Vector3(s[0], 0, s[1]))
		if sel == "":
			continue
		_do({"op": "HOUSE_DELIVER", "id": sel, "goods": B.owed(sel), "day": 2})
		for d in 60:
			if float(B.progress(sel)["work"]) >= float(B.progress(sel)["need"]):
				break
			_do({"op": "HOUSE_WORK", "id": sel, "crew": _crew("construction"), "hours": 48, "day": 2 + d})
		_do({"op": "HOUSE_FINISH", "id": sel, "day": 62})
	var fence := pk.catalog.get_buildable(&"medieval/Prop_WoodenFence_Single")
	if fence != null:
		# a step on the 0.25 m snap (surface_snap), so neighbours never round into each other
		var fl := ceilf((fence.size.x + 0.1) / 0.25) * 0.25 - 0.1
		for i in 6:
			_piece_at("medieval/Prop_WoodenFence_Single", Vector3(-34.0 + (fl + 0.1) * (i + 0.5), 0, 20.0))
			_piece_at("medieval/Prop_WoodenFence_Single", Vector3(-34.0 + (fl + 0.1) * (i + 0.5), 0, 32.0))
		for i in 3:
			_piece_at("medieval/Prop_WoodenFence_Single", Vector3(-34.6, 0, 20.0 + (fl + 0.1) * (i + 0.5) + 0.6), 90.0)
	for c: Array in [[-28.0, 24.0, 10.0], [-26.6, 24.2, 35.0], [-27.4, 25.6, 0.0], [-20.0, 28.0, 60.0]]:
		_piece_at("medieval/Prop_Crate", Vector3(c[0], 0, c[1]), c[2])
	_piece_at("medieval/Prop_Wagon", Vector3(-22.0, 0, 24.0), 105.0)
	if pk.catalog.get_buildable(&"egypt-harbour/Dock_Stone_Plain_4X2") != null:
		# the licensed Egypt harbour: a stone quay, a wooden pier out from it, a crane and a pergola on the shore
		for i in 5:
			_piece_at("egypt-harbour/Dock_Stone_Plain_4X2", Vector3(-8.0 + 4.0 * i, 0, -43.6))
		for i in 3:
			_piece_at("egypt-harbour/Dock_Wooden_Walkway", Vector3(0.0, 0, -46.3 - 3.05 * i), 90.0)
		_piece_at("egypt-harbour/Dock_Wood_Pier_End", Vector3(0.0, 0, -57.2), 90.0)
		_piece_at("egypt-harbour/Crane", Vector3(7.0, 0, -38.5), 180.0)
		_piece_at("egypt-harbour/Pergola", Vector3(-7.0, 0, -37.5))
	else:
		# a public checkout: the CC0 Wooden Docks' deck boards out from the shore, bollards at its root
		var fd := pk.catalog.get_buildable(&"docks/Floor_Dock")
		if fd != null:
			var step := ceilf((fd.size.z + 0.05) / 0.25) * 0.25
			for i in 2:
				_piece_at("docks/Floor_Dock", Vector3(0.0, 0, POND_Z - 1.6 - step * (i + 0.5)))
			_piece_at("docks/Floor_Dock_End", Vector3(0.0, 0, POND_Z - 1.6 - step * 2.5))
		for x: float in [-3.0, 3.0]:
			_piece_at("docks/Dock_Bollard_1", Vector3(x, 0, POND_Z + 1.2))
	# a market corner: Aurelia Rome's stalls, amphorae and a bench and the tavern's barrels with the submodule, else the
	# Wooden Docks' tables, benches and barrels
	if pk.catalog.get_buildable(&"rome/ROM_Market_StallFruit_4x2") != null:
		_piece_at("rome/ROM_Market_StallFruit_4x2", Vector3(20.0, 0, -22.0))
		_piece_at("rome/ROM_Market_StallPottery_4x2", Vector3(28.0, 0, -22.0))
		_piece_at("rome/ROM_Prop_AmphoraRack_2x1", Vector3(24.0, 0, -15.5))
		_piece_at("rome/ROM_Street_Bench_2x1", Vector3(17.0, 0, -15.0), 90.0)
		for b: Array in [[33.0, -24.0], [34.4, -22.6], [32.6, -21.4]]:
			_piece_at("tavern/trn_Barrel", Vector3(b[0], 0, b[1]))
	else:
		for b: Array in [[20.0, -20.0], [27.0, -20.0]]:
			_piece_at("docks/Props_Table_Round", Vector3(b[0], 0, b[1]))
			_piece_at("docks/Props_Bench", Vector3(b[0], 0, b[1] + 2.2))
		for b: Array in [[33.0, -24.0], [34.4, -22.6], [32.6, -21.4]]:
			_piece_at("docks/Props_Barrel", Vector3(b[0], 0, b[1]))
	print("modhouse_builder: pieces ", KPkOutpost.fold(B.oplog, CAMP).size(), " store ", K.store)
	_pieces_mode(true)
	pk.select_buildable(&"medieval/Prop_Crate")
	pk.aim_at_point(Vector3(-12.0, 0, -30.0))
	pivot = Vector3(-12, 2, -10) if not demo else Vector3(2, 2, -12)
	dist = 68.0 if not demo else 78.0
	yaw = 0.35
	pitch = -0.62
	_place_cam()

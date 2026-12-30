extends Node3D
## The party in the Xanadu sphere (milestone X3, sub-session 06): the Party Yard's party (krator/party: KParty,
## KPartyCombat, KPartyLaw, KCaptives, the party HUD) stood at a town of the sphere, walking its ground and its roads,
## and fighting what the sim rolls on the road (xs_world_sim.gd, xs_encounters.gd), on Esper's pattern (es_fight.gd:
## the sim rolls, a fight near the player is fought for real, its outcome goes back to the sim).
##
##   var xp := XsParty.new(); sphere.add_child(xp); xp.setup(sphere, world_sim, towns)
##   xp.spawn_at(town_row)          the starting party at a town of the town table (xs_towns.gd's rows; 01's later)
##   xp.travel_to(town_row)         set out along the sphere's roads (meta.routes), waypoint by waypoint
##   xp.step(dt)                    every frame, in dev mode and game mode alike (the world does not stop)
##   xp.handle_input(ev)            the host passes input here in game mode (krator/game_mode.gd)
##   xp.state()                     where everyone is in the world, what they carry, the fight: for the game-mode test
##
## THE FRAME (a stand-in for 01's floating origin): the sphere is over 1,000 km across, and a figure drawn 470 km from
## Godot's zero shakes (float32). The party lives in `frame`, a node at `origin` (the world x, z it was stood at, y 0),
## and in game mode the sphere's root is drawn at -origin, so the party and its camera sit near zero. Positions inside
## the party are frame-local; world = origin + local. When the leader is REBASE_M from the origin and the party is idle
## (no fight, no haul), the frame moves to the leader (rebase). 01's `world_stream` floating origin replaces this: it
## calls `rebase(world_x, world_z)` on its own shifts, and nothing else here changes.
##
## The fallen: the fight owns them while it runs; once it is over KCaptives' keeper does (carried, searched by the law,
## out cold ones waking), and the dead are KCorpses records (xs_world_sim.gd: a town's bearers bury its own and the
## strangers; the pit for an enemy's; on the open road the party may bury them, B).

const KParty := preload("res://krator/party/kparty.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const KPartyLaw := preload("res://krator/party/kparty_law.gd")
const KCrime := preload("res://krator/crime.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const XsTowns := preload("res://xsphere/xs_towns.gd")
const KMember := preload("res://krator/party/kparty_member.gd")
const KNews := preload("res://krator/news.gd")

const REBASE_M := 3000.0          # the leader this far from the frame's origin, the party idle: the frame moves to her
const WAYPOINT_M := 350.0         # a road walked as legs this long
const ARRIVE_M := 14.0            # the leader this near a waypoint: on to the next
const FOE_AHEAD_M := 26.0         # a band met on the road stands this far ahead of the party
const FIGHT_TIMEOUT_S := 180.0    # a fight nobody wins in this long is called as it stands
const FLED_M := 70.0              # every standing foe this far off: the band has broken off
const SETTLE_S := 2.5
const DRY_C := 250.0              # metres of land from the shore (coast_c) for a party to be stood on

## the starting party: the player (their own character, as Esper's), a Golden Tears guildsman of Xanadu (Samyu, a
## recruitable hero), and a caravan guard of Xanadu's people rolled from peoples.json
const COMPANIONS := ["pc_samyu"]
const GUARD_SEED := 61017

var sphere: Node3D = null
var sim: Node = null
var towns: Array = []
var frame: Node3D = null
var origin := Vector3.ZERO
var party: Node3D = null
var combat: Node = null
var law: Node = null
var captives: Node = null
var hud: CanvasLayer = null
var cam: Camera3D = null
var spawned := false
var home: Dictionary = {}         # the town row the party was stood at
var drawn := false                # the sphere's root drawn at -origin (game mode)

var march: Array = []             # world Vector2 waypoints still to walk
var march_to: Dictionary = {}     # the town row the march is for
var march_held := false           # after a fight the party waits on the road (to search, carry, bury) until N
var fight: Dictionary = {}        # the encounter being fought ({} none)
var fight_t := 0.0
var _settle := 0.0
var _fled_t := 0.0
var _threw := false
var _last_hour := -1
var log: Array = []
var _cam_yaw := 0.6
var _cam_pitch := -0.42
var _cam_dist := 10.0
var _focus := Vector3.ZERO
var _orbiting := false
var _press_at := Vector2(-1.0, -1.0)
var world_lbl: Label = null
var _lbl_t := 0.0
var _fallen_bodies: Dictionary = {}    # member node -> corpse id (the dead of a fight, kept by the keeper as figures)
# travel (D12, the owner 2026-12-03): no teleport; the game clock sped up (krator/game_clock.gd), and rides
var clock: KGameClock = null      # the scene's shared clock control: its events drop the speed back (arrival, an encounter)
var ride: XsRide = null           # the transport the party may hitch (the lake ferry: xsphere/xs_ride.gd), or null
var riding: Dictionary = {}       # {phase: "to_quay" | "waiting" | "aboard", from, to, quay: Vector2}; {} not riding
var ship: Node3D = null           # the ride's vessel, drawn in the party's frame near it
var ship_hull: Node3D = null      # its hull (RideCars): its pivots stepped as it is posed (the drive, the garlands, the gangway)
var _hull_t := -1.0
var _ship_t := Transform3D.IDENTITY
var _ship_called := ""            # the stop the ship last stood at, for its arrival's notice
## THE ONLY TELEPORT (D12: "there is no instant teleport travel except maybe a high level relic"): off, and not built
var relic_teleport_on := false
# riding beasts (the owner, 2026-12-05): yaks and horses, hired at a town's stable or bought; ridden on the road and in a
# fight (krator/party/kmount.gd). See "riding" below
var mounts: Array = []            # KMount: the beasts with the party (ridden or led)
var stabled: Array = []           # [{species, town, since_day}]: the party's own beasts left at a town's stable
var hire_book: Array = []         # [{species, town, from_day, to_day, back_at, state: "out" | "back" | "lost"}]: owed, unpriced
## the party's purse (no currency yet: trade units; and Dagod's Tokens, which Dalab's representatives give for favours and
## quests, the owner 2026-12-05). Nothing fills it yet; a beast bought takes from it
var purse := {"units": 0.0, "dagod_tokens": 0}
var _own_spawner: Node = null

signal said(text: String)
signal fight_begun(enc: Dictionary)
signal fight_ended(row: Dictionary)


func setup(p_sphere: Node3D, p_sim: Node, p_towns: Array) -> void:
	name = "XsParty"
	sphere = p_sphere
	sim = p_sim
	towns = p_towns
	frame = Node3D.new()
	frame.name = "PartyFrame"
	sphere.add_child(frame)
	cam = Camera3D.new()
	cam.name = "PartyCamera"
	cam.fov = 58.0
	cam.near = 0.1
	cam.far = 60000.0
	frame.add_child(cam)
	hud = PartyHud.new()
	hud.name = "XsPartyHud"
	add_child(hud)
	# the world's line in game mode: the day and the hour, where the party is, and the latest the sim has to tell
	world_lbl = Label.new()
	world_lbl.name = "WorldLine"
	world_lbl.position = Vector2(14.0, 58.0)
	world_lbl.add_theme_font_size_override("font_size", 15)
	world_lbl.add_theme_color_override("font_color", Color(0.97, 0.94, 0.86))
	world_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	world_lbl.add_theme_constant_override("outline_size", 5)
	world_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(world_lbl)
	# run or walk (D12: the party runs by default; the button walks the whole party, R the selected)
	walk_btn = Button.new()
	walk_btn.name = "WalkButton"
	walk_btn.text = "Walk"
	walk_btn.tooltip_text = "The whole party walks, or runs again (R: the selected only)"
	walk_btn.focus_mode = Control.FOCUS_NONE
	walk_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	walk_btn.offset_left = -84.0
	walk_btn.offset_right = -14.0
	walk_btn.offset_top = 50.0
	walk_btn.offset_bottom = 80.0
	walk_btn.pressed.connect(func() -> void: toggle_walk(true))
	hud.add_child(walk_btn)


func _say(t: String) -> void:
	log.append(t)
	if log.size() > 16:
		log.pop_front()
	if party != null and t != "":
		var spoke := false
		var mems: Variant = party.get("members")
		if mems is Array:
			for m_v: Variant in (mems as Array):
				var mn := m_v as Node3D
				if mn != null and is_instance_valid(mn):
					var wname: String = str(mn.get("who")).strip_edges()
					if wname != "" and t.begins_with(wname + " ") and mn.has_method("say"):
						mn.call("say", t)
						spoke = true
						break
		if not spoke and party.has_method("say_leader") and not t.begins_with("The party "):
			party.call("say_leader", t)
	if hud != null and party != null:
		hud.call("say", t)
	said.emit(t)


# ------------------------------------------------------------------------------------------------------- the frame
## the world (the sphere's x, z) of a frame-local point, and back
func world_of(local: Vector3) -> Vector3:
	return local + origin


func local_of(world: Vector3) -> Vector3:
	return world - origin


## the drawn ground under a frame-local x, z (the sphere's triangles, not its bilinear field: feet on what is drawn)
func ground_local(x: float, z: float) -> float:
	if str(riding.get("phase", "")) == "aboard" and ship != null:
		return _ship_t.origin.y + float(XsRide.DECK["y"])        # (aboard: the deck is the ground)
	return float(sphere.call("drawn_height_at", x + origin.x, z + origin.z))


## the sphere's root drawn at -origin (game mode: the party near zero), or at zero (dev mode: the fly camera's frame)
func draw_near(on: bool) -> void:
	drawn = on
	sphere.position = Vector3(-origin.x, 0.0, -origin.z) if on else Vector3.ZERO


## move the frame to world (x, z): everything in it shifted by the difference, nobody moved in the world. -> done
## THE ORIGIN INTERFACE (one floating origin: 01's drives the world, this frame is the coarse sphere's stand-in).
## `follow_origin(src, shift)` hands the origin to `src`, an object with `origin: Vector2` (its scene frame, metres),
## `rebase_to(x, z)` and the signal `rebased(delta)` (01's krator/xa_region_ground.gd); `shift` is src's scene-frame zero
## in this party's world frame (the coarse sphere's: (-432000, -536000) m from 01's, HANDOFF-06). Once it follows, a
## rebase of the party's own (march, idle, ride, alight) asks src, and src's rebase moves the party's nodes; the frame
## node stays at zero (src moves the world under its anchor instead).
var _origin_src: Object = null
var _origin_shift := Vector2.ZERO


func follow_origin(src: Object, shift: Vector2) -> void:
	_origin_src = src
	_origin_shift = shift
	src.connect("rebased", func(_d: Vector3) -> void: _follow_origin())
	_follow_origin()


func _follow_origin() -> void:
	var o: Vector2 = (_origin_src.get("origin") as Vector2) + _origin_shift
	_shift_to(o.x, o.y)


func rebase(wx: float, wz: float) -> bool:
	if party == null or not fight.is_empty() or not (party.get("hauls") as Array).is_empty():
		return false
	if _origin_src != null:
		_origin_src.call("rebase_to", wx - _origin_shift.x, wz - _origin_shift.y)   # (its rebased signal moves us)
		return true
	return _shift_to(wx, wz)


func _shift_to(wx: float, wz: float) -> bool:
	if party == null:
		return false
	var d := Vector3(wx - origin.x, 0.0, wz - origin.z)
	if d.length() < 0.001:
		return true
	origin += d
	frame.position = origin if _origin_src == null else Vector3.ZERO
	for c: Node in party.get_children():
		if c is Node3D:
			(c as Node3D).position -= d
	for id: String in party.get("things") as Dictionary:
		var t: Dictionary = (party.get("things") as Dictionary)[id]
		if t.has("pos"):
			t["pos"] = (t["pos"] as Vector3) - d
	for m_v: Variant in party.get("members") as Array:
		var m: Node3D = m_v
		var p: Array = m.get("path")
		for i in range(p.size()):
			p[i] = (p[i] as Vector3) - d
	_focus -= d
	cam.position -= d
	if drawn:
		draw_near(true)
	return true


# ------------------------------------------------------------------------------------------------------- the party
## a point on dry land near world (x, z): the pin itself if it is, else the nearest on rings out from it
func dry_near(w: Vector2) -> Vector2:
	if float(sphere.call("coast_c_at", w.x, w.y)) > DRY_C:
		return w
	for ring in range(1, 40):
		var r := float(ring) * 250.0
		for k in range(16):
			var a := TAU * float(k) / 16.0
			var p := w + Vector2(cos(a), sin(a)) * r
			if float(sphere.call("coast_c_at", p.x, p.y)) > DRY_C:
				return p
	return w


func _presets() -> Array:
	var by_id := {}
	for p_v: Variant in PlayerAvatar.make_recruitable_pc_presets():
		by_id[str((p_v as Dictionary).get("id", ""))] = p_v
	var out: Array = []
	var me: Dictionary = PlayerAvatar.get_active_preset()
	out.append(me if not me.is_empty() else PlayerAvatar.roll_random_preset(GUARD_SEED + 1, "xanadu", "female", "xs_traveller"))
	for id: String in COMPANIONS:
		if by_id.has(id):
			out.append(by_id[id])
	out.append(PlayerAvatar.roll_random_preset(GUARD_SEED, "xanadu", "female", "xs_caravan_guard", "", "idle"))
	return out


## the starting party stood at a town (a town-table row): the frame there, the members just outside its pin on dry
## ground, each with bandages, rations and water (the Party Yard's kit)
func spawn_at(row: Dictionary) -> void:
	if spawned:
		return
	home = row
	var at := dry_near(row["pin"] as Vector2)
	origin = Vector3(at.x, 0.0, at.y)
	frame.position = origin
	if _origin_src != null:                 # (01's origin: asked to come here; it snaps, so the zero is within 32 m)
		_origin_src.call("rebase_to", at.x - _origin_shift.x, at.y - _origin_shift.y)
		var o: Vector2 = (_origin_src.get("origin") as Vector2) + _origin_shift
		origin = Vector3(o.x, 0.0, o.y)
		frame.position = Vector3.ZERO
	party = KParty.new()
	party.name = "Party"
	party.set_meta("stepped_by_host", true)
	party.set("ground_y", Callable(self, "ground_local"))
	frame.add_child(party)
	KCombatUses.ensure_items()            # (before the kit is handed out: an item not yet known does not stack)
	var i := 0
	for pr_v: Variant in _presets():
		var off := Vector3(-1.6 + 1.6 * float(i), 0.0, 1.5 * float(i % 2))
		var m: Node3D = party.call("add_member", pr_v, off, PI)
		if m != null and m.get("inv") != null:
			var inv: RefCounted = m.get("inv")
			inv.call("add", "bandage", 3)
			inv.call("add", "ration", 3)
			inv.call("add", "waterskin", 1)
		i += 1
	combat = KPartyCombat.new()
	combat.name = "Combat"
	add_child(combat)
	combat.call("setup", party, DisplayServer.get_name() != "headless")
	combat.connect("said", _say)
	combat.connect("fight_over", _on_fight_over)
	hud.set("party", party)
	hud.call("set_combat", combat)
	law = KPartyLaw.new()
	law.name = "Law"
	add_child(law)
	law.call("setup", party, combat, KCrime.new(20261203, {"arrest": {"reach": 60.0}}))
	law.connect("said", _say)
	captives = KCaptives.new()
	captives.name = "Captives"
	add_child(captives)
	captives.call("setup", party, combat, law)
	captives.connect("said", _say)
	spawned = true
	_last_hour = int(sim.call("hour"))
	var lead: Node3D = party.call("leader")
	_focus = lead.position + Vector3(0.0, 1.0, 0.0) if lead != null else Vector3.ZERO
	_say("The party stands outside %s" % str(row["name"]))


func leader_world() -> Vector3:
	var lead: Node3D = party.call("leader") if party != null else null
	return world_of(lead.position) if lead != null else origin


# ------------------------------------------------------------------------------------------------------- travel
## the waypoints (world Vector2) from `from` to the town `row` along the sphere's roads: the routes (meta.routes) as
## one graph, joined where their points meet (JOIN_M), entered at the nearest point on any road and left at the
## nearest to the town, the shortest way between (Dijkstra); walked in legs of WAYPOINT_M. Off the roads, a straight line
const JOIN_M := 3000.0


func road_to(from: Vector2, row: Dictionary) -> Array:
	var dest := dry_near(row["pin"] as Vector2)
	var g := _road_graph()
	var pts: Array = g["pts"]
	var adj: Array = g["adj"]
	var segs: Array = g["segs"]
	var line: Array = [from]
	if not segs.is_empty():
		var ia := _join(pts, adj, segs, from)
		var ib := _join(pts, adj, segs, dest)
		var path := _shortest(pts, adj, ia, ib)
		for i: int in path:
			line.append(pts[i])
	line.append(dest)
	var out: Array = []
	for i in range(line.size() - 1):
		var p0: Vector2 = line[i]
		var p1: Vector2 = line[i + 1]
		var n := maxi(1, int(ceil(p0.distance_to(p1) / WAYPOINT_M)))
		for k in range(1, n + 1):
			out.append(p0.lerp(p1, float(k) / float(n)))
	return out


func _road_graph() -> Dictionary:
	var pts: Array = []
	var adj: Array = []
	var segs: Array = []
	for r_v: Variant in (sphere.get("meta") as Dictionary).get("routes", []) as Array:
		var prev := -1
		for p_v: Variant in (r_v as Dictionary)["pts"] as Array:
			var w: Vector2 = sphere.call("px_to_world", float((p_v as Array)[0]), float((p_v as Array)[1]))
			var at := -1
			for i in range(pts.size()):
				if (pts[i] as Vector2).distance_to(w) < JOIN_M:
					at = i
					break
			if at < 0:
				pts.append(w)
				adj.append([])
				at = pts.size() - 1
			if prev >= 0 and prev != at:
				(adj[prev] as Array).append(at)
				(adj[at] as Array).append(prev)
				segs.append([prev, at])
			prev = at
	return {"pts": pts, "adj": adj, "segs": segs}


## a point joined to the graph at its nearest place on any segment (a new node there, linked to the segment's ends)
static func _join(pts: Array, adj: Array, segs: Array, q: Vector2) -> int:
	var best_d := INF
	var best_s: Array = []
	var best_p := q
	for s_v: Variant in segs:
		var sg: Array = s_v
		var a: Vector2 = pts[int(sg[0])]
		var b: Vector2 = pts[int(sg[1])]
		var ab := b - a
		var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var p := a + ab * t
		if p.distance_to(q) < best_d:
			best_d = p.distance_to(q)
			best_s = sg
			best_p = p
	pts.append(best_p)
	adj.append([int(best_s[0]), int(best_s[1])])
	(adj[int(best_s[0])] as Array).append(pts.size() - 1)
	(adj[int(best_s[1])] as Array).append(pts.size() - 1)
	return pts.size() - 1


static func _shortest(pts: Array, adj: Array, a: int, b: int) -> Array:
	var dist := {a: 0.0}
	var prev := {}
	var open := [a]
	while not open.is_empty():
		var bi := 0
		for i in range(open.size()):
			if float(dist[open[i]]) < float(dist[open[bi]]):
				bi = i
		var u: int = open[bi]
		open.remove_at(bi)
		if u == b:
			break
		for v_v: Variant in adj[u] as Array:
			var v := int(v_v)
			var nd := float(dist[u]) + (pts[u] as Vector2).distance_to(pts[v])
			if not dist.has(v) or nd < float(dist[v]):
				dist[v] = nd
				prev[v] = u
				if not open.has(v):
					open.append(v)
	if not dist.has(b):
		return []
	var path: Array = [b]
	while path[0] != a:
		path.push_front(prev[path[0]])
	return path


## where on a polyline a point comes nearest: {i (segment), t, p, d, s (metres along)}
static func _project(pts: Array, q: Vector2) -> Dictionary:
	var best := {"d": INF}
	var s := 0.0
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ab := b - a
		var t := clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
		var p := a + ab * t
		var d := p.distance_to(q)
		if d < float(best["d"]):
			best = {"i": i, "t": t, "p": p, "d": d, "s": s + ab.length() * t}
		s += ab.length()
	return best


func travel_to(row: Dictionary) -> int:
	if party == null:
		return 0
	var lw := leader_world()
	march = road_to(Vector2(lw.x, lw.z), row)
	march_to = row
	march_held = false
	_say("The party sets out for %s (%.0f km by the road)" % [str(row["name"]), _march_len() / 1000.0])
	_next_leg()
	return march.size()


## THE MAP'S ORDERS (M: xsphere/xs_region_map.gd): the party sent to a town by the road, or to a spot. Each returns what to tell
func _why_not() -> String:
	if party == null or not spawned:
		return "There is no party yet"
	if not fight.is_empty():
		return "Not while the party is fighting"
	if not riding.is_empty():
		return "Not while the party is taking the ferry (G to leave it)"
	return ""


func send_to(row: Dictionary) -> String:
	var no := _why_not()
	if no != "":
		return no
	travel_to(row)
	return "To %s, %.0f km by the road" % [str(row["name"]), _march_len() / 1000.0]


## to a point of the world: straight there when that is dry land all the way and the road is no shorter way round, else by the
## road, leaving it at the nearest place to the point. Never onto the water
const ROUND_K := 2.0


func travel_to_point(w: Vector2) -> String:
	var no := _why_not()
	if no != "":
		return no
	if float(sphere.call("coast_c_at", w.x, w.y)) <= 0.0:
		return "That is water: the party goes on foot"
	var lw := leader_world()
	var from := Vector2(lw.x, lw.z)
	var by_road := road_to(from, {"pin": w})
	var road_m := 0.0
	var p := from
	for q: Vector2 in by_road:
		road_m += p.distance_to(q)
		p = q
	var straight := from.distance_to(w)
	if dry_between(from, w) and road_m > straight * ROUND_K:
		by_road = []
		var n := maxi(1, int(ceil(straight / WAYPOINT_M)))
		for i in range(1, n + 1):
			by_road.append(from.lerp(w, float(i) / float(n)))
	march = by_road
	march_to = {"id": "", "name": "the marked place", "pin": w}
	march_held = false
	_next_leg()
	var t := "To the marked place, %.1f km" % (_march_len() / 1000.0)
	_say(t)
	return t


## dry land all along the straight line between two points
func dry_between(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, int(ceil(a.distance_to(b) / 500.0)))
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / float(n))
		if float(sphere.call("coast_c_at", q.x, q.y)) <= 0.0:
			return false
	return true


## on along the road after a fight
func go_on() -> void:
	march_held = false
	if not march.is_empty():
		_say("The party goes on toward %s" % str(march_to.get("name", "")))
		_next_leg()


func _march_len() -> float:
	var lw := leader_world()
	var p := Vector2(lw.x, lw.z)
	var s := 0.0
	for w_v: Variant in march:
		s += p.distance_to(w_v as Vector2)
		p = w_v
	return s


func _next_leg() -> void:
	if march.is_empty():
		return
	var w: Vector2 = march[0]
	var l := local_of(Vector3(w.x, 0.0, w.y))
	party.call("select_all")
	party.call("order_move", Vector3(l.x, ground_local(l.x, l.z), l.z), party.get("members"))


func _step_march() -> void:
	if march.is_empty() or not fight.is_empty() or march_held:
		return
	var lw := leader_world()
	var w: Vector2 = march[0]
	if Vector2(lw.x, lw.z).distance_to(w) > ARRIVE_M:
		var lead: Node3D = party.call("leader")
		if lead != null and not bool(lead.get("moving")) and not bool(lead.get("manual")):
			_next_leg()                          # (stopped short: a fight, an order of the player's; go on)
		return
	march.pop_front()
	if march.is_empty():
		_say("The party is at %s" % str(march_to.get("name", "the end of the road")))
		march_to = {}
		_event("arrived")
		return
	if Vector2(lw.x, lw.z).distance_to(Vector2(origin.x, origin.z)) > REBASE_M:
		rebase(lw.x, lw.z)
	_next_leg()


## every member stood round frame-local (x, z), keeping their places to each other
func _set_party_at(c: Vector2) -> void:
	var ms: Array = party.get("members")
	if ms.is_empty():
		return
	var l0 := (ms[0] as Node3D).position
	for m_v: Variant in ms:
		var m: Node3D = m_v
		var o := m.position - l0
		m.call("stop")
		m.call("place", Vector3(c.x + o.x, 0.0, c.y + o.z), float(m.get("yaw")))


# ------------------------------------------------------------------------------------------------------- the frame step
## THE PARTY'S PACE (KGamePace, D12; the owner, 2026-12-04: "Yes run by default"): a member on the move runs, in a town
## too, at KGamePace.overland_mps(its athletics, its burden) (travel.run_ms); walking is the player's toggle (R: the
## selected, or the whole party from the HUD's Walk button) at travel.walk_ms; past its load limit it trudges
## (travel.trudge_ms) whatever the toggle says. In a fight the combat code's own speeds apply; aboard, pulling a cart or
## sneaking a member keeps its own pace. Through the member's pace factor: KPartyMember's and KPartyCombat's numbers stand.
## `overland` off: every member at its own pace (the switch)
var overland := true
var walk_all := false                       # the HUD's Walk button: the whole party walks
var _walking := {}                          # members the player set to walk (R)
var _paced := {}
var walk_btn: Button = null


## metres a world second the member moves at now (its toggle, its load, its athletics), or -1: its own pace
func travel_mps(m: Node3D) -> float:
	if not overland or not fight.is_empty() or str(riding.get("phase", "")) == "aboard" \
			or bool(m.get("pull_clip")) or bool(m.get("sneaking")):
		return -1.0
	var mk: Variant = m.get("mount")
	if mk != null:
		# (ridden: the beast's walk or run, travel.mount; her pack is on the beast's back, not her legs)
		return float((mk as RefCounted).call("speed", not (walk_all or _walking.has(m))))
	var burden := float((m.get("inv") as RefCounted).call("burden"))
	if burden > 1.0:
		return KGamePace.TRUDGE_MPS
	if walk_all or _walking.has(m):
		return KGamePace.WALK_MPS
	return KGamePace.overland_mps(float(m.get("athletics")), burden)


## the party for the encounter rule (xs_danger.gd): its size, its stealth (STUB 0: a party's hidden_k when sneaking
## comes with the stealth pass) and its speed in GROUND km a game hour (the leader's pace on the march; 0 standing):
## xs_world_sim.danger_fn turns it into world km by its `compress` ratio
func encounter_ctx() -> Dictionary:
	if party == null:
		return {}
	var ms: Array = party.get("members")
	var kmh := 0.0
	if not march.is_empty() and not ms.is_empty():
		var v := travel_mps(party.call("leader") as Node3D)
		kmh = maxf(v, 0.0) * (3600.0 / (KGamePace.game_min_per_s() * 60.0)) / 1000.0
	return {"party": ms.size(), "hidden": 0.0, "kmh": kmh}

func is_walking(m: Node3D) -> bool:
	return walk_all or _walking.has(m)


## R: the selected walk (or run again); the HUD button and `all`: the whole party
func toggle_walk(all: bool = false) -> void:
	if all:
		walk_all = not walk_all
		_walking.clear()
		_say("The party %s" % ("walks" if walk_all else "runs"))
	else:
		var sel: Array = party.get("selected") if party.get("selected") is Array else []
		if sel.is_empty():
			sel = party.get("members")
		var to_walk := false
		for m_v: Variant in sel:
			to_walk = to_walk or not is_walking(m_v as Node3D)
		if walk_all and not to_walk:
			walk_all = false
			for m_v: Variant in party.get("members") as Array:
				if not sel.has(m_v):
					_walking[m_v] = true
		for m_v: Variant in sel:
			if to_walk:
				_walking[m_v] = true
			else:
				_walking.erase(m_v)
		_say("%s %s" % ["They walk" if to_walk else "They run", "(R)"])
	if walk_btn != null:
		walk_btn.text = "Run" if walk_all else "Walk"


func _pace_party() -> void:
	for m_v: Variant in party.get("members") as Array:
		var m: Node3D = m_v
		var v := travel_mps(m)
		if v > 0.0:
			var base: float = KMember.RUN if bool(m.get("_run")) else KMember.WALK
			var own: float = base * float((m.get("inv") as RefCounted).call("speed")) * float(m.call("gait"))
			if m.get("mount") != null:
				own = float((m.get("mount") as RefCounted).call("speed", bool(m.get("_run")) and not bool(m.get("sneaking"))))
			m.set("pace", v / maxf(own, 0.01))
			_paced[m] = true
		elif _paced.has(m):                   # (only a pace this set is given back: a cart's and a fight's are theirs)
			m.set("pace", 1.0)
			_paced.erase(m)

# ------------------------------------------------------------------------------------------------------ needs on the way
## NEEDS THROUGH TRAVEL (the coordinator, 2026-12-04; the registry's travel.labour, the Sim master): time passing
## raises each member's needs (KCombatNeeds.advance) at its gait's labour: running travel.labour.run, walking (or
## sneaking) .walk, trudging (past its load limit, or pulling a cart) .trudge, aboard a ride .ride (XsRide.needs_ctx),
## standing IDLE at labour 0. The hours are GAME hours (the clock: KGamePace.game_min_per_s; the needs' rates are a
## game hour's, as camp(8) is a night). In a fight the combat's own time runs: none here. Only the needs: wounds,
## stamina and poise are KPartyCombat.pass_hours' (not called on the way). `travel_needs` off: no needs on the way.
## The meters: an enlisted member's on its KCombatStats; one not enlisted (none before its first fight: enlisting
## outside one hands its pace to its stance) keeps them on a stand-in here, handed over when it is enlisted
var travel_needs := true
var _needs_st := {}                         # member -> a KCombatStats holding its meters until it is enlisted


## the KCombatStats a member's needs are on: its enlisted stats (the stand-in's meters handed over the first time), or
## the stand-in
func needs_stats(m: Node3D) -> KCombatStats:
	var f: Dictionary = (combat.get("by_member") as Dictionary).get(m, {}) if combat != null else {}
	if not f.is_empty():
		var st := f["stats"] as KCombatStats
		if _needs_st.has(m):
			st.needs = ((_needs_st[m] as KCombatStats).needs as Dictionary).duplicate()
			_needs_st.erase(m)
		return st
	if not _needs_st.has(m):
		_needs_st[m] = KCombatStats.new("human", 100.0)
	return _needs_st[m]


## the gait a member's needs go by now: "ride", "trudge", "walk", "run", or "idle" (standing)
func gait_of(m: Node3D) -> String:
	if str(riding.get("phase", "")) == "aboard":
		return "ride"
	if not bool(m.get("moving")):
		return "idle"
	if m.get("mount") != null:
		return "mount"
	if float((m.get("inv") as RefCounted).call("burden")) > 1.0 or bool(m.get("pull_clip")):
		return "trudge"
	if is_walking(m) or bool(m.get("sneaking")):
		return "walk"
	return "run"


## the KCombatNeeds.advance ctx for a gait (its labour from the registry)
func needs_ctx_of(gait: String, m: Node3D = null) -> Dictionary:
	var c := XsRide.needs_ctx() if gait == "ride" else {"act": "IDLE" if gait == "idle" else "ROAD", "labour": float(KGamePace.LABOUR.get(gait, MOUNT_LABOUR if gait == "mount" else 0.0))}
	if combat != null:
		c["temp_c"] = float(combat.get("ambient_c"))
		if m != null:
			c["insul"] = float(combat.call("insulation", m))
	return c


## `dt` world seconds pass for the party's needs, each member at its gait
func _step_needs(dt: float) -> void:
	if not travel_needs or combat == null or not fight.is_empty() or dt <= 0.0:
		return
	var hours := dt * KGamePace.game_min_per_s() / 60.0
	for m_v: Variant in party.get("members") as Array:
		var f: Dictionary = (combat.get("by_member") as Dictionary).get(m_v, {})
		if bool(f.get("dead", false)):
			continue
		var st := needs_stats(m_v as Node3D)
		if st.status.is_machine:
			continue
		KCombatNeeds.advance(st, hours, needs_ctx_of(gait_of(m_v as Node3D), m_v as Node3D))


func step(dt: float) -> void:
	if not spawned:
		return
	var vel := Vector3.ZERO
	_pace_party()
	party.call("step", dt, vel)
	_step_mounts(dt)
	combat.call("step", dt)
	law.call("step", dt)
	captives.call("step", dt)
	_step_march()
	_step_ride()
	_step_fight(dt)
	_step_needs(dt)
	var h := int(sim.call("hour"))
	if h != _last_hour:
		_last_hour = h
		if fight.is_empty():
			_roll_here(h)
	_step_bodies()
	var lw := leader_world()
	if fight.is_empty() and march.is_empty() and riding.is_empty() and (party.get("hauls") as Array).is_empty() \
			and Vector2(lw.x, lw.z).distance_to(Vector2(origin.x, origin.z)) > REBASE_M:
		rebase(lw.x, lw.z)
	elif str(riding.get("phase", "")) == "aboard" and fight.is_empty() and _ship_t.origin.length() > REBASE_M:
		var sw := world_of(_ship_t.origin)
		rebase(sw.x, sw.z)
		_place_ship()
		_stand_on_deck()


## once a frame (real time, whatever the clock's speed): the camera and the world's line
func view(dt: float) -> void:
	if not spawned:
		return
	_place_cam(1.0 - exp(-dt * 6.0))
	_lbl_t -= dt
	if _lbl_t <= 0.0:
		_lbl_t = 0.25
		_world_line()


## something of note: the clock's speed drops back (to normal, or paused: the player's option; krator/game_clock.gd)
func _event(why: String) -> void:
	if clock != null:
		clock.event(why)


func _world_line() -> void:
	if world_lbl == null:
		return
	var cm := float(sim.get("clock_min"))
	var lw := leader_world()
	var near: Dictionary = XsTowns.nearest(towns, Vector2(lw.x, lw.z))
	var where := "%.1f km from %s" % [float(near["d"]) / 1000.0, str((near["row"] as Dictionary).get("name", "?"))]
	var lines: Array = ["Day %d, %02d:%02d  ·  %s" % [int(sim.get("day")) + 1, int(fposmod(cm / 60.0, 24.0)), int(fposmod(cm, 60.0)), where]]
	if clock != null:
		lines[0] += "  ·  " + ("paused (Space)" if clock.is_paused() else "%sx (= faster, - slower)" % str(snappedf(clock.scale(), 0.1)).trim_suffix(".0"))
	if not riding.is_empty():
		var to_n := str(ride.stop(str(riding["to"])).get("name", "?")) if ride != null else "?"
		match str(riding["phase"]):
			"to_quay":
				lines.append("To the quay for %s (G: stay ashore)" % str(ride.S.get("name", "the ship")))
			"waiting":
				lines.append("Waiting at the quay for %s, in %s (bound for %s; G: stay ashore)" % [str(ride.S.get("name", "the ship")),
					_hm(ride.next_call(str(riding["from"]), _ride_t()) - _ride_t()), to_n])
			"aboard":
				lines.append("Aboard %s, bound for %s (G: off at the next stop)" % [str(ride.S.get("name", "the ship")), to_n])
	elif ride != null and march_to.is_empty() and fight.is_empty():
		var here := _quay_here()
		if not here.is_empty():
			lines.append("G: take %s from %s" % [str(ride.S.get("name", "the ship")), str(here["name"])])
	if not march_to.is_empty() and riding.is_empty():
		lines.append(("Halted on the road to %s, %.0f km to go  (N: go on  B: bury the dead)" if march_held else
			"On the road to %s: %.0f km to go  (B: bury the dead)") % [str(march_to["name"]), _march_len() / 1000.0])
	else:
		lines.append("N: set out for the nearest town  ·  F9: dev mode")
	if not fight.is_empty():
		lines.append("Fighting %s (%d of them)" % [str(fight["label"]), int(fight["n"])])
	if not mounts.is_empty():
		var rid := mounts.filter(func(k: KMount) -> bool: return k.is_ridden()).size()
		lines.append("%d beast%s, %d ridden  (Shift+M: mount or dismount)" % [mounts.size(), "" if mounts.size() == 1 else "s", rid])
	if fight.is_empty() and not stable_here().is_empty():
		lines.append("H: the stable here (hire or buy a horse or a yak)")
	var ledger: Array = sim.get("ledger")
	if not ledger.is_empty():
		lines.append("News: " + str((ledger[-1] as Dictionary)["text"]))
	world_lbl.text = "\n".join(lines)


func _roll_here(h: int) -> void:
	var lw := leader_world()
	# (aboard, the ship's risk: what the water holds, not the road's bands)
	var medium := "water" if str(riding.get("phase", "")) == "aboard" else "road"
	var enc: Dictionary = (sim.get("encounters") as RefCounted).call("roll", Vector2(lw.x, lw.z), h, medium)
	if not enc.is_empty():
		begin_fight(enc)


# ------------------------------------------------------------------------------------------------------- the fight
## the preset of one of a band: a stranger of the band's people in one of its outfits (godot_native_peoples' tiers)
static func band_preset(enc: Dictionary, k: int) -> Dictionary:
	var seed_v := int(KNews.h32("%s:%d" % [str(enc["id"]), k]) & 0x7fffffff)
	var p: Dictionary = PlayerAvatar.roll_random_preset(seed_v, "xanadu", str(enc.get("gender", "male")), "%s_%d" % [str(enc["band"]), k + 1])
	var tiers: Array = enc.get("tiers", [])
	if not tiers.is_empty():
		p["culture"] = str(enc.get("people", "bandits"))
		p["preset_kind"] = "pc"
		p["tier"] = str(tiers[k % tiers.size()])
		p["name"] = "%s %d" % [str(enc.get("label", "Bandit")).trim_suffix("s"), k + 1]
		p = PlayerAvatar.sanitize_preset(p)
	return p


## a rolled encounter met: the band stood ahead of the party on the road, each sent at one of the party; the fight in
## the place's own air (the sphere's temperature there, the dust in a dust storm). -> the band's nodes
func begin_fight(enc: Dictionary) -> Array:
	if not fight.is_empty() or party == null:
		return []
	var ms: Array = party.get("members")
	var lead: Node3D = party.call("leader")
	if lead == null:
		return []
	march_hold()
	_event("encounter")
	for m_v: Variant in ms:
		combat.call("ready_member", m_v)
		needs_stats(m_v as Node3D)               # (the way's meters onto its fighting stats)
	for k_v: Variant in mounts:
		combat.call("enlist_mount", k_v)         # (the beasts are struck and fall; their riders fight from the saddle)
	fight = enc
	fight_t = 0.0
	_settle = 0.0
	_fled_t = 0.0
	_threw = false
	enc["state"] = "fighting"
	var lw := leader_world()
	enc["at"] = Vector2(lw.x, lw.z)
	var fwd := Vector3(-sin(float(lead.get("yaw")) + PI), 0.0, -cos(float(lead.get("yaw")) + PI))
	if not march.is_empty():
		var w: Vector2 = march[0]
		var d := Vector3(w.x - lw.x, 0.0, w.y - lw.z)
		if d.length() > 1.0:
			fwd = d.normalized()
	var side := Vector3(fwd.z, 0.0, -fwd.x)
	var out: Array = []
	var aboard := str(riding.get("phase", "")) == "aboard"
	for k in range(int(enc["n"])):
		var at := lead.position + fwd * FOE_AHEAD_M + side * (float(k) - float(int(enc["n"]) - 1) * 0.5) * 2.0
		if aboard:
			# (aboard: they come over the bow, onto the deck's fore end)
			at = _ship_t * Vector3((float(k % 3) - 1.0) * 0.7, float(XsRide.DECK["y"]), float(XsRide.DECK["z"]) - 0.4 - 0.7 * float(k / 3))
		var foe: Node3D = combat.call("add_foe", band_preset(enc, k), at, atan2(-fwd.x, -fwd.z), float(enc["skill"]), str(enc["id"]))
		if foe == null:
			continue
		var st: Dictionary = enc.get("stats", {})
		if not st.is_empty():
			var f: Dictionary = combat.call("fighter", foe)
			if not f.is_empty():
				var ks := f["stats"] as KCombatStats
				for key: String in st:
					if ks.get(key) != null:
						ks.set(key, float(st[key]))
		foe.set_meta("band", str(enc["band"]))
		foe.set_meta("people", str(enc.get("people", "bandits")))
		out.append(foe)
		combat.call("order_attack", [foe], ms[k % ms.size()])
	_air(enc)
	_say("%d %s on the road ahead!" % [out.size(), str(enc["label"])])
	fight_begun.emit(enc)
	return out


func march_hold() -> void:
	for m_v: Variant in party.get("members") as Array:
		(m_v as Node3D).call("stop")


## the fight's air: the sphere's own climate where it is fought (its temperature raster, °C; the dust of a dust storm)
func _air(enc: Dictionary) -> void:
	var hz := combat.get("hazards") as KHazardSet
	if hz == null:
		return
	var at: Vector2 = enc["at"]
	var t_c := float(sphere.call("temp_c_at", at.x, at.y))
	var s := sphere
	hz.provide("temperature", func(_p: Vector3, _t: float) -> float: return t_c)
	hz.provide("dust", func(_p: Vector3, _t: float) -> float: return 40.0 if str(s.get("current_weather")) == "dust" else 0.2)


func _step_fight(dt: float) -> void:
	if fight.is_empty():
		return
	fight_t += dt
	var ours: Array = combat.call("standing", "party")
	var theirs: Array = combat.call("standing", "foe")
	# a Tin-Skull's wax pot (behind the switch `wax_fire`, a proposed mechanic): once a fight, a standing mimic within a
	# throw of one of the party flings it, an incendiary that leaves the ground burning (KHazard's incendiary load)
	if bool(sim.get("wax_fire")) and not _threw and fight_t > 5.0 and not ours.is_empty():
		for t_v: Variant in theirs:
			var t: Node3D = t_v
			if str((t.get("preset") as Dictionary).get("tier", "")).contains("tin_skull"):
				var tgt: Node3D = ours[0]
				var d := tgt.position - t.position
				if d.length() < 18.0:
					_threw = true
					if t.has_method("play_once"): t.call("play_once", "ual_throw", 1.33)
					var at := tgt.position - d.normalized() * 2.5
					at.y = ground_local(at.x, at.z)
					combat.call("incendiary", at)
					_say("%s throws a pot of burning wax" % str(t.get("who")))
					break
	var far := not theirs.is_empty()
	for t_v2: Variant in theirs:
		for o_v: Variant in ours:
			if ((t_v2 as Node3D).position - (o_v as Node3D).position).length() < FLED_M:
				far = false
	_fled_t = _fled_t + dt if far else 0.0
	if ours.is_empty() or theirs.is_empty() or fight_t > FIGHT_TIMEOUT_S or _fled_t > 4.0:
		_settle += dt
		if _settle >= SETTLE_S:
			_finish(ours, theirs)
	else:
		_settle = 0.0


func _on_fight_over(_winner: String) -> void:
	pass                                     # (_step_fight settles it: the last to fall is let fall first)


## the fight wound up: the band's fallen and the party's to the keeper (KCaptives already holds them: kept as they lie)
## and the dead to KCorpses; those of the band still standing go off; the outcome to the sim
func _finish(ours: Array, theirs: Array) -> void:
	var enc := fight
	var foes_dead := 0
	var foes_down := 0
	var party_down := 0
	for f_v: Variant in (combat.get("fighters") as Array).duplicate():
		var f: Dictionary = f_v
		var m: Node3D = f["member"]
		var out := (f["ai"] as KCombatAI).out
		if not out:
			continue
		var is_foe := (combat.get("foes") as Array).has(m)
		if is_foe and str(m.get_meta("band", "")) != str(enc["band"]):
			continue
		var dead := not bool(captives.call("is_out_cold", m))
		if is_foe:
			foes_down += 1
		else:
			party_down += 1
		if dead and not _fallen_bodies.has(m):
			foes_dead += 1 if is_foe else 0
			var cid: String = sim.call("add_dead", str(m.get("who")), "enemy" if is_foe else "friend", world_of(m.position), float(m.get("yaw")),
				str(enc["id"]) if is_foe else str(m.get("pid")))
			_fallen_bodies[m] = cid
	# those of the band still on their feet go off the road: out of the fight, and gone
	for t_v: Variant in theirs:
		var t: Node3D = t_v
		combat.call("discharge", t)
		t.visible = false
		t.queue_free()
	var outcome := "beaten_off"
	if ours.is_empty() and not theirs.is_empty():
		outcome = "overrun"
	elif not theirs.is_empty():
		outcome = "broke_off" if _fled_t > 4.0 or theirs.size() < ours.size() else "overrun"
	_mounts_after_fight()
	var row: Dictionary = sim.call("result", enc, outcome, foes_down, party_down, foes_dead)
	_say(str(row["text"]))
	fight = {}
	fight_ended.emit(row)
	# the party waits where it fought (the fallen to search, carry or bury) until it is told to go on (N)
	march_held = not march.is_empty()


## a body whose record is borne off, buried or gone is no longer drawn where it fell
func _step_bodies() -> void:
	for m_v: Variant in _fallen_bodies.keys():
		var m: Node3D = m_v
		if not is_instance_valid(m):
			_fallen_bodies.erase(m_v)
			continue
		var r: Dictionary = (sim.get("corpses") as RefCounted).call("get_rec", str(_fallen_bodies[m_v]))
		if not r.is_empty() and str(r["state"]) not in ["lying"] and m.visible:
			m.visible = false
			var tid := str(captives.call("body_thing", m))
			if tid != "":
				party.call("remove_thing", tid)


## B: the party buries the dead lying within reach of the leader (its own hands)
func bury_here() -> int:
	var lw := leader_world()
	var n: int = sim.call("bury_near", Vector2(lw.x, lw.z), 12.0)
	if n > 0:
		_say("The party buries %d dead by the road" % n)
	return n


# ------------------------------------------------------------------------------------------------------- the camera
func _place_cam(k: float) -> void:
	var lead: Node3D = party.call("leader")
	if lead == null:
		return
	if bool(party.get("first_person")):
		cam.global_position = party.call("eye")
		return
	_focus = _focus.lerp(lead.position + Vector3(0.0, 1.1, 0.0), k)
	var dir := Vector3(sin(_cam_yaw) * cos(_cam_pitch), -sin(_cam_pitch), cos(_cam_yaw) * cos(_cam_pitch))
	var p := _focus + dir * _cam_dist
	p.y = maxf(p.y, ground_local(p.x, p.z) + 0.6)
	cam.position = p
	cam.look_at(frame.to_global(_focus), Vector3.UP)


## a frame for a picture: the camera at (yaw, pitch, distance) round the party, set at once
func frame_shot(yaw: float, pitch: float, dist: float) -> void:
	_cam_yaw = yaw
	_cam_pitch = pitch
	_cam_dist = dist
	_place_cam(1.0)


func _ray(at: Vector2) -> Array:
	return [cam.project_ray_origin(at) - frame.global_position, cam.project_ray_normal(at)]


# ------------------------------------------------------------------------------------------------------- input (game mode)
func handle_input(ev: InputEvent) -> bool:
	if not spawned:
		return false
	var mm := ev as InputEventMouseMotion
	if mm != null:
		if _orbiting:
			_cam_yaw -= mm.relative.x * 0.006
			_cam_pitch = clampf(_cam_pitch - mm.relative.y * 0.005, -1.45, -0.08)
		else:
			var r := _ray(mm.position)
			var tip := str(combat.call("hover", r[0], r[1]))
			if tip == "":
				tip = str(party.call("hover", r[0], r[1]))
			hud.call("set_hover", tip, mm.position)
		return true
	var mb := ev as InputEventMouseButton
	if mb != null:
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_orbiting = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cam_dist = maxf(3.0, _cam_dist * 0.9)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cam_dist = minf(220.0, _cam_dist * 1.1)
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			var r2 := _ray(mb.position)
			var right := mb.button_index == MOUSE_BUTTON_RIGHT
			if not bool(combat.call("click", r2[0], r2[1], right, mb.shift_pressed)):
				var on: Dictionary = party.call("click", r2[0], r2[1], right, mb.shift_pressed, mb.ctrl_pressed)
				if right and str(on.get("kind", "")) == "ground":
					march.clear()                # (the player's own order ends the march)
					combat.call("note_move", party.get("selected"))
		return true
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return false
	match k.keycode:
		KEY_I:
			hud.call("toggle_inventory")
		KEY_E:
			hud.call("toggle_equipment")
		KEY_TAB:
			var ms: Array = party.get("members")
			party.call("select_index", (ms.find(party.call("leader")) + 1) % maxi(1, ms.size()))
		KEY_B:
			bury_here()
		KEY_G:
			if riding.is_empty():
				ride_board()
			elif str(riding["phase"]) == "aboard":
				ride_off_next()
			else:
				ride_cancel()
		KEY_N:
			if march_held:
				go_on()
				return true
			# set out for the next town along the roads from here (the nearest the party is not already at)
			var lw := leader_world()
			var here := XsTowns.at(towns, Vector2(lw.x, lw.z))
			var best: Dictionary = {}
			var bd := INF
			for r_v: Variant in towns:
				var r: Dictionary = r_v
				if not here.is_empty() and str(r["id"]) == str(here["id"]):
					continue
				var d := (r["pin"] as Vector2).distance_to(Vector2(lw.x, lw.z))
				if d < bd and str(r["kind"]) in ["city", "town", "arcology", "fort"]:
					bd = d
					best = r
			if not best.is_empty():
				travel_to(best)
		KEY_R:
			toggle_walk(false)
			return true
		KEY_M:
			if not k.shift_pressed:
				return false                   # (M is the region map's: krator/region_map.gd)
			toggle_mount()
		KEY_H:
			toggle_stable()
		KEY_ESCAPE:
			hud.call("close_all")
		_:
			if k.keycode >= KEY_1 and k.keycode <= KEY_9:
				party.call("select_index", int(k.keycode - KEY_1), k.shift_pressed)
			else:
				return false
	return true


# ------------------------------------------------------------------------------------------------------- rides
## the transport the party may hitch (null: none in this scene); its vessel is drawn in the party's frame
func use_ride(r: XsRide) -> void:
	ride = r
	if ship != null:
		ship.queue_free()
		ship = null
	if r == null:
		return
	var body := AnimatableBody3D.new()
	body.name = "Ferry"
	body.sync_to_physics = false
	frame.add_child(body)
	var hull: Node3D = null
	if DisplayServer.get_name() != "headless":
		hull = RideCars.attach_watercraft_hull(body, str(r.S["cars"][0].get("hull", XsRide.HULL)), false)
	if hull == null:
		var stand := MeshInstance3D.new()     # (headless, or no hull pack: a plain deck the size of the barge's)
		var bm := BoxMesh.new()
		bm.size = Vector3(float(XsRide.DECK["x"]) * 2.0, 0.5, float(XsRide.DECK["z"]) * 2.0)
		stand.mesh = bm
		stand.position.y = float(XsRide.DECK["y"]) - 0.25
		body.add_child(stand)
	ship = body
	ship_hull = hull
	_hull_t = -1.0
	_seat_rowers(body, str(r.S["cars"][0].get("hull", XsRide.HULL)))
	_place_ship()


## the ferry's oarsmen (the owner, 2026-12-04: "give it some oarmen"; the props session 35eb82627): a Xanadu stranger
## on each of its spec's "rowers" seats (the body's frame, the hull's), playing `row`, held at the hull's row clock
## every frame (_place_ship: XaLongtailFerry.row_clip_time) so the hands keep to the oars; at a stop the oars rest
const ROWER_DIR := "res://data/characters"
const ROWER_CAST := [["mpfb_male", 31], ["mpfb_male", 44], ["mpfb_female", 52]]
var ship_rowers: Array = []


func _seat_rowers(body: Node3D, hull_id: String) -> void:
	ship_rowers = []
	var spec: Dictionary = RideCars.WATERCRAFT_SPECS.get(hull_id, {})
	var seats: Array = spec.get("rowers", [])
	if seats.is_empty():
		return
	var people: Dictionary = {}
	var pj: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROWER_DIR + "/peoples.json"))
	if pj is Dictionary:
		for p_v: Variant in (pj as Dictionary).get("peoples", []):
			if str((p_v as Dictionary).get("id", "")) == "xanadu":
				people = p_v
	for k in seats.size():
		var r: Dictionary = seats[k]
		var c: Array = ROWER_CAST[k % ROWER_CAST.size()]
		var fig := KCharFigure.new()
		fig.name = "Rower_%d" % k
		fig.load_body(ROWER_DIR, str(c[0]))
		body.add_child(fig)
		fig.position = r["seat"]
		fig.rotation.y = float(r["yaw"])
		if not people.is_empty():
			fig.apply(KChar.stranger(int(c[1]), fig.kit, people))
		fig.play(str(r.get("clip", "row")))
		ship_rowers.append(fig)


## the ride's clock: seconds of the world's time (the sim's world_s: what the ship, like the walkers, moves in)
func _ride_t() -> float:
	return float(sim.get("world_s"))


func _place_ship() -> void:
	if ship == null or ride == null:
		return
	var P := ride.pose(_ride_t())
	var at := local_of(Vector3(float(P["x"]), float(P["y"]), float(P["z"])))
	_ship_t = Transform3D(Basis(Vector3.UP, float(P["yaw"])), at)
	ship.transform = _ship_t
	ship.visible = drawn and at.length() < 30000.0
	# the hull's own motion (RideCars.set_time does this for its cars; here the body is posed by hand): the drive and
	# the propeller under way, the garlands' sway, the gangway out at a stop and stowed when the ship moves
	if ship_hull != null and is_instance_valid(ship_hull):
		var t := _ride_t()
		RideCars._step_watercraft_hull(ship_hull, t, 0.0 if _hull_t < 0.0 else maxf(t - _hull_t, 0.0), ride.dwell_at(t).is_empty())
		_hull_t = t
		for fig_v: Variant in ship_rowers:
			if is_instance_valid(fig_v) and (fig_v as KCharFigure).player != null:
				(fig_v as KCharFigure).player.seek(RideCars.XaLongtailFerry.row_clip_time(ship_hull), true)


## the quay of the town the party is in, or {}: a stop of the ride's within its town's mount radius (or 3 km of its pier)
func _quay_here() -> Dictionary:
	if ride == null or party == null:
		return {}
	var lw := leader_world()
	var p := Vector2(lw.x, lw.z)
	for s_v: Variant in ride.stops:
		var st: Dictionary = s_v
		var row: Dictionary = st["row"]
		if p.distance_to(row["pin"] as Vector2) <= maxf(float(row.get("mount_r", 0.0)), 3000.0) or p.distance_to(st["pier"] as Vector2) <= 3000.0:
			return st
	return {}


## G at a town with a quay: down to the quay, to wait for the ship, bound for `to` (a stop's town row; {}: its next
## stop). -> {ok, why}; refused where no ship calls (D12: a ride is boarded only where a transport exists)
func ride_board(to: Dictionary = {}) -> Dictionary:
	if party == null:
		return {"ok": false, "why": "no party"}
	if ride == null:
		_say("No ship or other transport calls here")
		return {"ok": false, "why": "no transport in this world"}
	if not fight.is_empty() or not riding.is_empty():
		return {"ok": false, "why": "busy"}
	var q := _quay_here()
	if q.is_empty():
		_say("No ship calls here")
		return {"ok": false, "why": "no quay here"}
	if not mounts.is_empty():
		# (a STAND-IN rule: the lake ferry takes people, not beasts; the party's own may be stabled here and fetched later)
		_say("The ferry takes no beasts: give back the hired and stable your own first (H)")
		return {"ok": false, "why": "beasts with the party"}
	var to_id := ""
	if not to.is_empty():
		to_id = ride.stop_of(to)
		if to_id == "" or to_id == str(q["id"]):
			_say("%s does not call at %s" % [str(ride.S["name"]).capitalize(), str(to.get("name", "?"))])
			return {"ok": false, "why": "not a stop"}
	else:
		var i := ride.stops.find(q)
		to_id = str((ride.stops[(i + 1) % ride.stops.size()] as Dictionary)["id"])
	var shore := dry_near(q["pier"] as Vector2)
	riding = {"phase": "to_quay", "from": str(q["id"]), "to": to_id, "quay": shore}
	march = [shore]
	march_to = {"id": "quay:" + str(q["id"]), "name": "the quay at " + str(q["name"]), "pin": shore}
	march_held = false
	_next_leg()
	_say("The party goes down to the quay at %s, for %s" % [str(q["name"]), str(ride.stop(to_id).get("name", "?"))])
	return {"ok": true, "from": str(q["id"]), "to": to_id}


## aboard: get off at the ship's next stop instead
func ride_off_next() -> void:
	if str(riding.get("phase", "")) != "aboard":
		return
	var best := INF
	for s_v: Variant in ride.stops:
		var id := str((s_v as Dictionary)["id"])
		var d := ride.dwell_at(_ride_t())
		var t0 := ride.next_call(id, _ride_t() + (1.0 if str(d.get("stop", "")) == id else 0.0))
		if str(d.get("stop", "")) == id:
			continue
		if t0 < best:
			best = t0
			riding["to"] = id
	_say("The party will get off at %s" % str(ride.stop(str(riding["to"])).get("name", "?")))


func ride_cancel() -> void:
	if str(riding.get("phase", "")) in ["to_quay", "waiting"]:
		riding = {}
		march.clear()
		march_to = {}
		_say("The party stays ashore")


func _step_ride() -> void:
	if ride == null:
		return
	var prev := _ship_t
	_place_ship()
	var t := _ride_t()
	var d := ride.dwell_at(t)
	var docked := str(d.get("stop", "")) if bool(d.get("open", false)) else ""
	if riding.is_empty():
		_ship_called = docked
		return
	match str(riding["phase"]):
		"to_quay":
			if march.is_empty() and march_to.is_empty():
				riding["phase"] = "waiting"
				_say("At the quay: the ship stands in %s from now" % _hm(ride.next_call(str(riding["from"]), t) - t))
		"waiting":
			if docked == str(riding["from"]):
				_board()
		"aboard":
			if not fight.is_empty():
				_carry(prev)
			else:
				_stand_on_deck()
			if docked == str(riding["to"]) and fight.is_empty():
				_alight()
			elif docked != "" and docked != _ship_called and fight.is_empty():
				_say("%s stands at %s" % [str(ride.S["name"]).capitalize(), str(ride.stop(docked).get("name", "?"))])
	_ship_called = docked


func _board() -> void:
	riding["phase"] = "aboard"
	march.clear()
	march_to = {}
	_stand_on_deck()
	_say("The party goes aboard %s at %s, for %s" % [str(ride.S["name"]), str(ride.stop(str(riding["from"])).get("name", "?")),
		str(ride.stop(str(riding["to"])).get("name", "?"))])
	_event("aboard")


## everyone on the deck's standing places (the ride source's car `stand`, in the ship's frame), facing ahead
func _stand_on_deck() -> void:
	var places: Array = (ride.S["cars"][0] as Dictionary)["stand"]
	var ms: Array = party.get("members")
	for i in ms.size():
		var m: Node3D = ms[i]
		var p: Array = places[i % places.size()]
		var at := _ship_t * Vector3(float(p[0]), float(p[1]), float(p[2]))
		if m.position.distance_to(at) > 0.05:
			m.call("stop")
			m.call("place", at, _ship_t.basis.get_euler().y)


## a fight aboard: everyone on the deck carried with the ship as it moves (the deck a moving floor), kept on the deck
func _carry(prev: Transform3D) -> void:
	var delta := _ship_t * prev.affine_inverse()
	var inv := _ship_t.affine_inverse()
	var nodes: Array = (party.get("members") as Array).duplicate()
	nodes.append_array(combat.call("standing", "foe") as Array)
	for n_v: Variant in nodes:
		var n: Node3D = n_v
		if not is_instance_valid(n):
			continue
		var l := inv * (delta * n.position)
		l.x = clampf(l.x, -float(XsRide.DECK["x"]), float(XsRide.DECK["x"]))
		l.z = clampf(l.z, -float(XsRide.DECK["z"]), float(XsRide.DECK["z"]))
		l.y = float(XsRide.DECK["y"])
		n.position = _ship_t * l


func _alight() -> void:
	var st := ride.stop(str(riding["to"]))
	var shore := dry_near(st["pier"] as Vector2)
	riding = {}
	rebase(shore.x, shore.y)
	var sl := local_of(Vector3(shore.x, 0.0, shore.y))   # (not zero: an origin that snaps, 01's, lands near it)
	_set_party_at(Vector2(sl.x, sl.z))
	for m_v: Variant in party.get("members") as Array:
		var m: Node3D = m_v
		m.position.y = ground_local(m.position.x, m.position.z)
	_say("The party goes ashore at %s" % str(st["name"]))
	_event("ashore")


## world seconds, said as the game's hours and minutes (KGamePace's rate)
static func _hm(world_sec: float) -> String:
	var sec := world_sec * KGamePace.game_min_per_s() * 60.0
	if sec == INF or sec < 0.0:
		return "?"
	return "%dh %02dm" % [int(sec / 3600.0), int(fposmod(sec / 60.0, 60.0))]


## THE ONLY TELEPORT (the owner, D12: "there is no instant teleport travel except maybe a high level relic"): a named
## entry point that only an item may call (a relic record of 04's, `relic_teleport: true`), off by default
## (`relic_teleport_on`) and NOT BUILT: when 04 makes the relic and the Sim master sets its cost, it goes here.
func relic_teleport(item: Dictionary, _to: Dictionary) -> Dictionary:
	if not relic_teleport_on:
		return {"ok": false, "why": "off"}
	if not bool(item.get("relic_teleport", false)):
		return {"ok": false, "why": "not a relic"}
	return {"ok": false, "why": "not built (04's relic, the Sim master's cost)"}


# ------------------------------------------------------------------------------------------------------- society (hooks)
## The party's place in society (06-PARTY-COMBAT-MODES.md step 5): NAMED HOOKS ONLY. Each goes through 04's records
## (mercenaries, bounties, trade, talk, petitions as data on the shared sim), not a side system here; until 04 hands
## them over each says so and does nothing. A host wires a key or a talk line to them; 04 fills them in.
func hire(_who: String, _town: Dictionary) -> Dictionary:
	return _not_yet("hire")


func take_bounty(_bounty_id: String) -> Dictionary:
	return _not_yet("take_bounty")


func trade(_town: Dictionary, _goods: Dictionary) -> Dictionary:
	return _not_yet("trade")


func talk(_who: String) -> Dictionary:
	return _not_yet("talk")


func petition(_town: Dictionary, _what: String) -> Dictionary:
	return _not_yet("petition")


func _not_yet(hook: String) -> Dictionary:
	_say("(%s: not yet, it waits on sub-session 04's records)" % hook)
	return {"ok": false, "why": "04"}


# ------------------------------------------------------------------------------------------------------- riding
## RIDING (the owner, 2026-12-05): a yak or a horse (there are no riding spiders or flyers in Xanadu), HIRED at a town's
## stable (no money changes hands yet: the days are kept in hire_book, for the Sim master to price) or BOUGHT with the
## purse (trade units, or Dagod's Tokens: items.mounts, STAND-INS). M: the selected (or the leader) up into the saddle of a
## beast with the party that is near, or down from it. H at a town with a stable: the stable (hire, buy, give back the
## hired, stable the party's own or fetch them again). A rider goes at the beast's pace (travel.mount, KMount) with her
## needs at travel.labour.mount, and FIGHTS FROM THE SADDLE (KPartyCombat, "riding beasts"). A beast that is not ridden is
## led behind the one it belongs to. The lake ferry takes no beasts (a STAND-IN rule)
const MOUNT_LABOUR := 0.15                 # STAND-IN for travel.labour.mount: the rider's labour (half a walk's)
const STABLE_KINDS := ["city", "town", "fort", "arcology"]
const MOUNT_SPECIES := ["horse", "yak"]
const MOUNT_REACH_M := 8.0                 # a beast this near is mounted (Shift+M); farther, she is told to come to it
## items.mounts: a beast's price (STAND-INS, the Sim master's: a horse a dear thing, a yak less)
static var MOUNT_PRICE: Dictionary = KGamePace.read("items.mounts", {
	"horse": {"units": 6000.0, "dagod_tokens": 3}, "yak": {"units": 4000.0, "dagod_tokens": 2}})
var stable_panel: PanelContainer = null
var _mount_n := 0


func mount_price(species: String) -> Dictionary:
	return MOUNT_PRICE.get(species, {}) as Dictionary


func _spawner() -> Object:
	var s: Variant = sphere.get("caravans") if sphere != null else null
	if s != null and is_instance_valid(s):
		return s
	if _own_spawner == null:
		_own_spawner = KratorCaravanSpawner.new()
		_own_spawner.name = "MountSpawner"
		add_child(_own_spawner)
	return _own_spawner


func _today() -> int:
	var d: Variant = sim.get("day") if sim != null else null
	return int(d) if d != null else 0


## the town whose stable the party is at (within its mount radius; a city, town, fort or arcology), or {}
func stable_here() -> Dictionary:
	if party == null:
		return {}
	var lw := leader_world()
	var row := XsTowns.at(towns, Vector2(lw.x, lw.z))
	return row if not row.is_empty() and str(row.get("kind", "")) in STABLE_KINDS else {}


func _beast_of(m: Node3D) -> KMount:
	for k_v: Variant in mounts:
		if (k_v as KMount).keeper == m:
			return k_v
	return null


## who a new beast goes to: `who`, else the first of the selected (then of the party) with no beast of her own
func _taker(who: Node3D) -> Node3D:
	if who != null:
		return who
	var cands: Array = (party.get("selected") as Array).duplicate() if party.get("selected") is Array else []
	cands.append_array(party.get("members") as Array)
	for m_v: Variant in cands:
		if _beast_of(m_v as Node3D) == null:
			return m_v
	return party.call("leader")


func _new_mount(species: String, who: Node3D, town: String, hired: bool) -> KMount:
	var k := KMount.make(_spawner(), species, Callable(self, "ground_local"), party)
	if k == null:
		_say("The stable has no %s to give" % species)
		return null
	# a Sultanate stable's horse comes saddled and bridled (godot/tools/build_rift_war_fauna_tack.py)
	if species == "horse" and k.creature.rig != null:
		KratorCaravanSpawner.apply_slot_visibility(k.creature.rig, ["Slot_Tack_XanaduRiding"])
	_mount_n += 1
	k.id = "mount.%d" % _mount_n
	k.hired = hired
	k.from_town = town
	k.since_day = _today()
	k.keeper = who
	var yaw := float(who.get("yaw"))
	var at := who.position + Vector3(cos(yaw), 0.0, -sin(yaw)) * 1.6
	k.creature.position = Vector3(at.x, ground_local(at.x, at.z), at.z)
	k.creature.yaw = yaw
	mounts.append(k)
	if combat != null and not fight.is_empty():
		combat.call("enlist_mount", k)
	return k


## hire a beast at this town's stable for `who` (else the first without one), who rides it at once. -> {ok, why, id}
func hire_mount(species: String, who: Node3D = null) -> Dictionary:
	var row := stable_here()
	if row.is_empty():
		_say("There is no stable here")
		return {"ok": false, "why": "no stable here"}
	if not species in MOUNT_SPECIES:
		return {"ok": false, "why": "no such beast"}
	if not fight.is_empty():
		return {"ok": false, "why": "busy"}
	var m := _taker(who)
	var k := _new_mount(species, m, str(row["id"]), true)
	if k == null:
		return {"ok": false, "why": "no beast"}
	hire_book.append({"id": k.id, "species": species, "town": str(row["id"]), "from_day": _today(), "to_day": -1, "back_at": "", "state": "out"})
	k.ride(m)
	_say("%s hires a %s at %s's stable and mounts it (owed by the day, unpriced yet)" % [str(m.get("who")), species, str(row["name"])])
	return {"ok": true, "why": "", "id": k.id}


## buy a beast at this town's stable with the purse: `pay` "units" or "dagod_tokens". -> {ok, why, id}
func buy_mount(species: String, pay: String = "units", who: Node3D = null) -> Dictionary:
	var row := stable_here()
	if row.is_empty():
		_say("There is no stable here")
		return {"ok": false, "why": "no stable here"}
	if not species in MOUNT_SPECIES or not pay in ["units", "dagod_tokens"]:
		return {"ok": false, "why": "no such beast or coin"}
	if not fight.is_empty():
		return {"ok": false, "why": "busy"}
	var price := float((MOUNT_PRICE.get(species, {}) as Dictionary).get(pay, INF))
	var coin := "Dagod's Tokens" if pay == "dagod_tokens" else "units"
	if float(purse.get(pay, 0.0)) + 1e-6 < price:
		_say("A %s costs %.0f %s; the party has %.0f" % [species, price, coin, float(purse.get(pay, 0.0))])
		return {"ok": false, "why": "not enough", "price": price}
	var m := _taker(who)
	var k := _new_mount(species, m, str(row["id"]), false)
	if k == null:
		return {"ok": false, "why": "no beast"}
	purse[pay] = float(purse[pay]) - price if pay == "units" else int(purse[pay]) - int(price)
	k.ride(m)
	_say("%s buys a %s at %s for %.0f %s" % [str(m.get("who")), species, str(row["name"]), price, coin])
	return {"ok": true, "why": "", "id": k.id, "price": price}


## the beast taken off: down from it if ridden, gone from the party and the scene
func _drop(k: KMount) -> void:
	if k.is_ridden():
		k.dismount()
	mounts.erase(k)
	if combat != null and (combat.get("by_member") as Dictionary).has(k.creature):
		combat.call("discharge", k.creature)
	k.creature.queue_free()


## give the hired beasts back at this stable (any town's): their days closed in the hire book. -> how many
func give_back() -> int:
	var row := stable_here()
	if row.is_empty() or not fight.is_empty():
		_say("There is no stable here")
		return 0
	var n := 0
	for k_v: Variant in mounts.duplicate():
		var k := k_v as KMount
		if not k.hired:
			continue
		for b_v: Variant in hire_book:
			var b: Dictionary = b_v
			if str(b["id"]) == k.id and str(b["state"]) == "out":
				b["to_day"] = _today()
				b["back_at"] = str(row["id"])
				b["state"] = "back"
		_drop(k)
		n += 1
	if n > 0:
		_say("%d hired beast%s given back at %s" % [n, "" if n == 1 else "s", str(row["name"])])
	return n


## the party's own beasts left at this stable (to be fetched here again). -> how many
func stable_own() -> int:
	var row := stable_here()
	if row.is_empty() or not fight.is_empty():
		_say("There is no stable here")
		return 0
	var n := 0
	for k_v: Variant in mounts.duplicate():
		var k := k_v as KMount
		if k.hired:
			continue
		stabled.append({"species": k.species, "town": str(row["id"]), "since_day": _today()})
		_drop(k)
		n += 1
	if n > 0:
		_say("%d of the party's beasts stabled at %s" % [n, str(row["name"])])
	return n


## the party's own beasts stabled at this town, brought out (led, not ridden). -> how many
func fetch_stabled() -> int:
	var row := stable_here()
	if row.is_empty() or not fight.is_empty():
		return 0
	var n := 0
	for s_v: Variant in stabled.duplicate():
		var s: Dictionary = s_v
		if str(s["town"]) != str(row["id"]):
			continue
		if _new_mount(str(s["species"]), _taker(null), str(row["id"]), false) != null:
			stabled.erase(s_v)
			n += 1
	if n > 0:
		_say("%d of the party's beasts fetched from %s's stable" % [n, str(row["name"])])
	return n


## Shift+M: each of `who` (the selected, else the leader) up into the saddle of a near beast (her own first, else one no one
## rides), or down from the one she rides. -> how many changed
func toggle_mount(who: Array = []) -> int:
	if party == null:
		return 0
	var sel := who
	if sel.is_empty():
		sel = (party.get("selected") as Array).duplicate() if party.get("selected") is Array else []
	if sel.is_empty():
		sel = [party.call("leader")]
	var n := 0
	for m_v: Variant in sel:
		var m := m_v as Node3D
		if m == null:
			continue
		var on: Variant = m.get("mount")
		if on != null:
			(on as KMount).dismount()
			n += 1
			continue
		var best: KMount = null
		for k_v: Variant in mounts:
			var k := k_v as KMount
			if k.is_ridden() or bool(k.state()["down"]):
				continue
			if k.keeper == m:
				best = k
				break
			if best == null:
				best = k
		if best == null:
			_say("%s has no beast to ride (H at a town's stable)" % str(m.get("who")))
			continue
		var d := Vector2(best.creature.position.x - m.position.x, best.creature.position.z - m.position.z).length()
		if d > MOUNT_REACH_M:
			_say("The %s is %.0f m off: %s must go to it first" % [best.species, d, str(m.get("who"))])
			continue
		best.keeper = m
		best.ride(m)
		n += 1
	return n


func _step_mounts(dt: float) -> void:
	for k_v: Variant in mounts:
		(k_v as KMount).follow(dt)


## after a fight: a beast that fell dead is lost (a hired one so marked in the book: owed); the living let go by the
## fight, led or ridden on as before
func _mounts_after_fight() -> void:
	for k_v: Variant in mounts.duplicate():
		var k := k_v as KMount
		var f: Dictionary = (combat.get("by_member") as Dictionary).get(k.creature, {})
		if f.is_empty():
			continue
		if (f["ai"] as KCombatAI).out:
			if k.is_ridden():
				k.dismount()
			mounts.erase(k)
			for b_v: Variant in hire_book:
				var b: Dictionary = b_v
				if str(b["id"]) == k.id and str(b["state"]) == "out":
					b["to_day"] = _today()
					b["state"] = "lost"
			_say("The %s was killed%s" % [k.species, " (a hired beast: owed to its stable)" if k.hired else ""])
		else:
			combat.call("discharge", k.creature)
			k.creature.brain = null              # (out of the fight: KMount steps it again)


## H: the stable's choices (a town with a stable), or closed
func toggle_stable() -> void:
	if stable_panel != null:
		stable_panel.queue_free()
		stable_panel = null
		return
	var row := stable_here()
	if row.is_empty():
		_say("There is no stable here (a city, town, fort or arcology has one)")
		return
	stable_panel = PanelContainer.new()
	stable_panel.name = "Stable"
	stable_panel.position = Vector2(24.0, 140.0)
	var box := VBoxContainer.new()
	stable_panel.add_child(box)
	var head := Label.new()
	head.text = "%s's stable  (purse: %.0f units, %d Dagod's Tokens)" % [str(row["name"]), float(purse["units"]), int(purse["dagod_tokens"])]
	box.add_child(head)
	var add := func(text: String, fn: Callable) -> void:
		var b := Button.new()
		b.text = text
		b.pressed.connect(func() -> void:
			fn.call()
			toggle_stable()
			toggle_stable())
		box.add_child(b)
	for sp: String in MOUNT_SPECIES:
		add.call("Hire a %s (owed by the day)" % sp, func() -> void: hire_mount(sp))
		var pr: Dictionary = MOUNT_PRICE.get(sp, {})
		add.call("Buy a %s for %.0f units" % [sp, float(pr.get("units", 0.0))], func() -> void: buy_mount(sp, "units"))
		add.call("Buy a %s for %d Dagod's Tokens" % [sp, int(pr.get("dagod_tokens", 0))], func() -> void: buy_mount(sp, "dagod_tokens"))
	if mounts.any(func(k: KMount) -> bool: return k.hired):
		add.call("Give back the hired beasts", func() -> void: give_back())
	if mounts.any(func(k: KMount) -> bool: return not k.hired):
		add.call("Stable the party's own beasts here", func() -> void: stable_own())
	if stabled.any(func(s: Dictionary) -> bool: return str(s["town"]) == str(row["id"])):
		add.call("Fetch the party's beasts stabled here", func() -> void: fetch_stabled())
	var close := Button.new()
	close.text = "Close (H)"
	close.pressed.connect(toggle_stable)
	box.add_child(close)
	hud.add_child(stable_panel)


# ------------------------------------------------------------------------------------------------------- state
## the party in the world now (world positions, not frame-local: a rebase changes nothing here)
func state() -> Dictionary:
	if not spawned:
		return {"spawned": false}
	var ms: Array = []
	for m_v: Variant in party.get("members") as Array:
		var m: Node3D = m_v
		var inv: RefCounted = m.get("inv")
		ms.append({"id": str(m.get("pid")), "at": world_of(m.position), "yaw": float(m.get("yaw")), "act": str(m.get("activity")),
			"inv": inv.call("to_dict") if inv != null else {}})
	var mw: Array = []
	for w_v: Variant in march:
		mw.append(w_v)
	return {"spawned": true, "members": ms, "march": mw, "held": march_held, "fight": str(fight.get("id", "")),
		"riding": {"phase": str(riding.get("phase", "")), "from": str(riding.get("from", "")), "to": str(riding.get("to", ""))},
		"party": (combat.call("standing", "party") as Array).size(), "foe": (combat.call("standing", "foe") as Array).size(),
		"mounts": mounts.map(func(k: KMount) -> Dictionary: return k.state()), "stabled": stabled.duplicate(true),
		"hire_book": hire_book.duplicate(true), "purse": purse.duplicate()}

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


func _say(t: String) -> void:
	log.append(t)
	if log.size() > 16:
		log.pop_front()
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
	return float(sphere.call("drawn_height_at", x + origin.x, z + origin.z))


## the sphere's root drawn at -origin (game mode: the party near zero), or at zero (dev mode: the fly camera's frame)
func draw_near(on: bool) -> void:
	drawn = on
	sphere.position = Vector3(-origin.x, 0.0, -origin.z) if on else Vector3.ZERO


## move the frame to world (x, z): everything in it shifted by the difference, nobody moved in the world. -> done
func rebase(wx: float, wz: float) -> bool:
	if party == null or not fight.is_empty() or not (party.get("hauls") as Array).is_empty():
		return false
	var d := Vector3(wx - origin.x, 0.0, wz - origin.z)
	if d.length() < 0.001:
		return true
	origin += d
	frame.position = origin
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
	party = KParty.new()
	party.name = "Party"
	party.set_meta("stepped_by_host", true)
	party.set("ground_y", Callable(self, "ground_local"))
	frame.add_child(party)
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
	KCombatUses.ensure_items()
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
		return
	if Vector2(lw.x, lw.z).distance_to(Vector2(origin.x, origin.z)) > REBASE_M:
		rebase(lw.x, lw.z)
	_next_leg()


## DEMO AND TEST ONLY (not a game rule: the fast-travel rule is the owner's to set, HANDOFF-06): the party carried
## `metres` along its march as if walked, the sim's clock moved on by the walk's time, each game hour on the way rolled
## for an encounter; it stops where one is met (or at the march's end). -> {walked, hours, enc}
func march_skip(metres: float, pace_mps: float = 1.35) -> Dictionary:
	var walked := 0.0
	var hours := 0
	march_held = false
	while walked < metres and not march.is_empty() and fight.is_empty():
		var lw := leader_world()
		var w: Vector2 = march[0]
		var leg := Vector2(lw.x, lw.z).distance_to(w)
		walked += leg
		sim.set("clock_min", float(sim.get("clock_min")) + leg / pace_mps / 60.0)
		march.pop_front()
		rebase(w.x, w.y)
		_set_party_at(Vector2.ZERO)
		var h := int(sim.call("hour"))
		while _last_hour < h and fight.is_empty():
			_last_hour += 1
			hours += 1
			_roll_here(_last_hour)
	if fight.is_empty():
		_next_leg()
	return {"walked": walked, "hours": hours, "enc": fight}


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
func step(dt: float) -> void:
	if not spawned:
		return
	var vel := Vector3.ZERO
	party.call("step", dt, vel)
	combat.call("step", dt)
	law.call("step", dt)
	captives.call("step", dt)
	_step_march()
	_step_fight(dt)
	var h := int(sim.call("hour"))
	if h != _last_hour:
		_last_hour = h
		if fight.is_empty():
			_roll_here(h)
	_step_bodies()
	var lw := leader_world()
	if fight.is_empty() and march.is_empty() and (party.get("hauls") as Array).is_empty() \
			and Vector2(lw.x, lw.z).distance_to(Vector2(origin.x, origin.z)) > REBASE_M:
		rebase(lw.x, lw.z)
	_place_cam(1.0 - exp(-dt * 6.0))
	_lbl_t -= dt
	if _lbl_t <= 0.0:
		_lbl_t = 0.5
		_world_line()


func _world_line() -> void:
	if world_lbl == null:
		return
	var cm := float(sim.get("clock_min"))
	var lw := leader_world()
	var near: Dictionary = XsTowns.nearest(towns, Vector2(lw.x, lw.z))
	var where := "%.1f km from %s" % [float(near["d"]) / 1000.0, str((near["row"] as Dictionary).get("name", "?"))]
	var lines: Array = ["Day %d, %02d:%02d  ·  %s" % [int(sim.get("day")) + 1, int(fposmod(cm / 60.0, 24.0)), int(fposmod(cm, 60.0)), where]]
	if not march_to.is_empty():
		lines.append(("Halted on the road to %s, %.0f km to go  (N: go on  B: bury the dead)" if march_held else
			"On the road to %s: %.0f km to go  (B: bury the dead)") % [str(march_to["name"]), _march_len() / 1000.0])
	else:
		lines.append("N: set out for the nearest town  ·  F9: dev mode")
	if not fight.is_empty():
		lines.append("Fighting %s (%d of them)" % [str(fight["label"]), int(fight["n"])])
	var ledger: Array = sim.get("ledger")
	if not ledger.is_empty():
		lines.append("News: " + str((ledger[-1] as Dictionary)["text"]))
	world_lbl.text = "\n".join(lines)


func _roll_here(h: int) -> void:
	var lw := leader_world()
	var enc: Dictionary = (sim.get("encounters") as RefCounted).call("roll", Vector2(lw.x, lw.z), h)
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
	for k in range(int(enc["n"])):
		var at := lead.position + fwd * FOE_AHEAD_M + side * (float(k) - float(int(enc["n"]) - 1) * 0.5) * 2.0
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
		KEY_ESCAPE:
			hud.call("close_all")
		_:
			if k.keycode >= KEY_1 and k.keycode <= KEY_9:
				party.call("select_index", int(k.keycode - KEY_1), k.shift_pressed)
			else:
				return false
	return true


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
		"party": (combat.call("standing", "party") as Array).size(), "foe": (combat.call("standing", "foe") as Array).size()}

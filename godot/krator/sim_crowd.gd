# KratorSimCrowd: Reusable, high-performance simulation-driven cultural NPC crowd manager for
# Godot-native settlements (`skywatch.tscn`) and 1:1 streamed open-world regions (`walk.tscn`).
#
# === 2-Line Integration API ===
# 1) In `godot/skywatch.gd` (inside `_setup_world()` after `people_root` is created):
#      var sim_crowd := KratorSimCrowd.make_skywatch(Callable(self, "height_at"))
#      people_root.add_child(sim_crowd)
#
# 2) In `godot/walk.gd` (inside `_load_case()` after `W` is added to the scene):
#      var sim_crowd := KratorSimCrowd.make_oidong(W.stream)
#      W.stream.add_child(sim_crowd)
#
# (Also callable without global class cache refresh via `preload("res://krator/sim_crowd.gd").make_skywatch(...)`.
#  Optional explicit clock/camera sync if not relying on automatic `_process` discovery:
#  `sim_crowd.step_crowd(dt, hour_24, clock_rate, cam_world_or_region_pos)`)
class_name KratorSimCrowd
extends Node3D

const CHAR_DIR := "res://data/characters"
const BODIES := ["mpfb_male", "mpfb_female"]

const CULL_DIST := 98.0
const ANIM_FULL_DIST := 65.0
const CLOTH_HERO_DIST := 22.0
const FAR_POSE_INTERVAL := 0.35
const MID_POSE_INTERVAL := 0.045

const OBSERVE_CLIPS := [
	"idle_5", "idle_13", "ual_talk", "talk_open", "agree", "ual_arms_folded",
]
const FIRE_WARM_CLIPS := [
	"ual_talk", "talk_open", "ual_arms_folded", "idle_6", "agree", "stretch",
]
const MONK_CONTEMPLATE_CLIPS := [
	"idle_5", "ual_arms_folded", "ual_talk", "agree", "nod", "idle_13",
]
const TALK_STEP_CLIPS := [
	"ual_talk", "talk_open", "agree",
]
## What a waypoint's "act" says (or, where it names none, the spec's "role_act"): an activity of activities.json, in either case
## ("EAT", "idle", "market"), whose clips and props _pick_activity_clip takes; or one of these words, which the table has not got,
## each a small pool of standing gestures. A word that neither has is the table's fallback, IDLE
const ACT_POOLS := {
	"observe": OBSERVE_CLIPS,
	"fire": FIRE_WARM_CLIPS,
	"monk": MONK_CONTEMPLATE_CLIPS,
}
## Clips that need more than open ground although clips.json names no piece for them. These sit at a chair's height, ...
const SEAT_CLIPS := ["dozing", "gourd_pyrography"]
## ... and these need a rail, a mount, a potter's wheel, an oar bench, a couch, a palm or the water
const NOT_STANDING_FREE := [
	"lean_rail", "ual_drive", "camel_ride", "lux_turn_celadon_wheel", "bireme_chained_oar_stroke", "banquet_recline_toast",
	"climb_date_palm_harvest", "cflit_trench_breaststroke_glide",
]
## Walks with no speed of their own, or next to none, in the body's clip list: they are for a figure that is moved along, and one
## who stands would tread the ground
const WALKS := [
	"walk_carry", "walk_bucket", "walk_sack", "walk_yoke", "walk_lead", "walk_formal", "pull_handcart", "carry_body_shoulder",
	"ual_carry", "push", "ual_push", "spear_walk", "bow_walk", "walk_shoot", "walk_shoot_high", "sprint",
]
## The table's IDLE lists every idle there is, and these of them are a fighter's stance all through: a brawler's, a wrestler's crouch, a
## deep squat, a boxer's guard, a sparrer's turns. One who stands idle takes one of the others. Where another activity names one
## (idle_5 in thought, idle_13 in mourning) it is done, and a hero whose own it is has it too (signature_clip)
const STANCES := ["idle_5", "idle_8", "idle_10", "idle_13", "idle_14"]
## Clips that throw the arms up over the head: nobody does one with a load in the hand (a stretch, with a full sack at arm's length)
const ARMS_UP := [
	"stretch", "cheer", "cheer_hands_up", "cheer_rally", "cflit_semaphore_wave", "invoke_arms_raised", "voth_solstice_heart_offering",
	"xp_rift_cast", "islander_conch_pu_blast",
]

# Shared per-body data cache so spawning 30+ KCharFigures parses kit.json & anims.glb only ONCE per sex!
static var _peoples_by_id: Dictionary = {}
static var _activities_table: Dictionary = {}
static var _clip_places: Dictionary = {}    # clip -> {need, pieces, hands}: what it asks of the place it is played at (_clip_need), and the hands it needs
static var _body_templates: Dictionary = {} # body_id -> Dictionary
static var _shared_mx := Mutex.new()       # the three above, filled by a worker too (prewarm). Never held while a body is read

var mode := "skywatch"                      # "skywatch" | "oidong"
var external_sim_driven: bool = false:      # a town's sim drives the crowd (step_external_pool) and says what its people hold
	set(v):
		external_sim_driven = v
		for e in npcs:
			_hold_for_activity(e, null)     # (what an activity of the crowd's own schedule put in a hand goes back first)
var ground_fn: Callable = Callable()
var stream: KratorWorldStream = null

var npcs: Array[Dictionary] = []
var palanquin_parties: Array[Dictionary] = []
var _deposited_props_root: Node3D = null
var spawn_specs: Array[Dictionary] = []
var _spawn_cursor: int = 0
var children_left_out: int = 0             # children (a spec with an `age`) a grown figure stands in for: this checkout has not got their clothes
var cloth_hero_dist: float = 7.5            # external pool: full cloth for a figure this near and in front (0 = never; Esper's perf gate)
var far_mesh_dist: float = 0.0             # external pool: past this a figure is drawn as its far mesh (krator/character/kchar_far.gd: one decimated, vertex-coloured mesh for its eleven); 0 = never, as before
var mid_mesh_dist: float = 0.0             # external pool: past this (and nearer than far_mesh_dist) a figure's worn pieces are their middle meshes (krator/character/kchar_mid.gd: about half the triangles on the same vertices, materials and skin); 0 = never, as before
var cull_dist: float = CULL_DIST            # external pool: a figure this far is not drawn (98 m; a host with far meshes can afford more)
var far_build_ms: float = 4.0               # the far meshes built in a frame stop once this long has gone on them (build_far_meshes() builds them all)
var far_share_dist: float = 0.0            # external pool: past this a far mesh takes its pose from a skeleton shared by every far figure of its body playing the same looping clip (FAR_PHASES of them a clip, so a crowd is not in step): it has no animation of its own to run; 0 = never
const FAR_PHASES := 6
var _far_poses := {}                        # "body|clip|phase" (a child's body: "body~y9"; sat on the ground: "clip~low") -> {holder, sk, player, hips, rest, d, used, hips_k, pace, seat, lift, rate, own, poise, treads} or {} (a clip that plays once: not shared)
## external pool, for one who sits on the ground it stands on, not on a bench or a chair: its host sets the entry's
## "on_ground" and gives it a sitting idle_clip ("sit_crosslegged"; in "ual_sit_talk", a chair's, its legs are crossed as in
## that), and "ground_up", the ground's way up there, if it slopes. It sits down on it, and gets up again as "on_ground" goes
## or it moves, in DOWN_S seconds (KCharFigure.sit_down; as long as down on a chair, KSeats.DOWN_S: with the knees laid out on the
## ground, KCharGround, they went 3 m a second on the way there in 0.9); without the flag a sitting clip has it a chair's height over it
const DOWN_S := 1.3
## external pool, for one who walks on a stair or a slope: its host sets the entry's "climbs" each frame (what is under it:
## KCharFigure.climbs; {} on the level), its "world_pos" on the stair's own line, and "exact_y"
## external pool, opt-in per town (off: Skywatch's, Oidong's and every other crowd unchanged): a host that sets this puts
## a held prop's id in an entry's "carry" ("" for empty hands) each frame, and the crowd puts that prop in the hand its
## props.json record names (the left by default) while it is set, and gives the figure back its own hold when it is cleared
## (the goods a carrier walks with: Esper's bag, es_sim_layer.gd)
var carry_props: bool = false
## external pool, opt-in per town: its item catalogue. Then the goods that somebody carries are drawn on him, in his arms, on his shoulder or on his back,
## and he goes and stands with them (krator/character/kchar_load.gd): an entry's "load" is the good ("" for nothing), "load_kg" how much of it he has,
## "load_culture" whose marks it bears, and "load_of" who he is, if the town draws others by the same entry
var loads_from: KratorItemCatalog = null
## and if somebody who stands is to set his load down there: whether something can stand in a place by him, func(at, size, e) -> `at` put on the floor, or
## null if there is no room for it. `at`: a Transform3D in the crowd's space, as high as his feet; `size`: how large it is there, metres
var loads_down := Callable()
## external pool: a host that knows what its people are at writes it in an entry's "doing" each frame, in a waypoint's words:
## {"act": an activity of activities.json or a word of ACT_POOLS, "trade", "role", "furniture"}, or {} for nothing and on the way
## (doing_of() reads it off a town's table). While they stand, and the host names no clip of its own (its "idle_clip" is "idle"),
## they play that activity, its props in their hands (_take_up). Such people must keep their bodies: keep_bodies()
## will_do: every "doing" the host may write. Once the crowd is dressed their props are read from disk, one a frame: read when
## first taken in hand, a big one (a Xanadu tea tray) holds the game up for a third of a second
var will_do: Array = []
var _props_ahead: Array = []
var near_ik_max: int = -1                  # external pool: the most figures a frame given the near pose (hands on their props, coats leaning with the air: 0.03 to 0.05 ms each, a step without it 0.01 standing and 0.03 walking); -1 = every figure within 18 m, as before
var light_layers: int = 1                  # the light layers the figures are drawn on (KCharFigure.render_layers), set before they are spawned: a host whose lamps reach only some gives them its own
var cloth_max: int = -1                    # external pool: the most figures a frame given full cloth, the nearest first (whoever talks is not counted; 2 to 7 ms each); -1 = every one within cloth_hero_dist, as before
var _cloth_on := {}                        # (which of `npcs` they are, chosen at the end of the frame before)
var _cloth_near := PackedVector2Array()    # (how far off, which)
var _far_spent_us: int = 0
var _far_frame: int = 0
var _steps: int = 0                         # taken so far: a figure built since the last one is new to everyone (an entry's "born")
var spawn_batch_per_frame: int = 1          # Amortizes initial mesh bind setup smoothly (1 NPC/frame); call flush_spawns() for immediate build
var _talk_hitbox_rids: Array[RID] = []

var current_hour: float = 15.2
var current_rate: float = 1.0
var _last_hour: float = -999.0
var _manual_step_this_frame: bool = false
var _sim_clock_sec: float = 0.0

# Longsong Monastery transform (`godot/data/world-oidong-highrift/index.json` -> `sq80bzd7ep.monastery`)
const LS_AT := Vector3(-154240.0, 2072.211, -25540.0)
const LS_RY := -0.49964413


# ---------------------------------------------------------------------------
# Public Factory Constructors
# ---------------------------------------------------------------------------

static func make_skywatch(p_ground_fn: Callable = Callable(), immediate: bool = false) -> KratorSimCrowd:
	var crowd := KratorSimCrowd.new()
	crowd.name = "SkywatchSimCrowd"
	crowd.mode = "skywatch"
	crowd.ground_fn = p_ground_fn
	crowd.spawn_specs = _build_skywatch_specs()
	if immediate:
		crowd.flush_spawns()
	return crowd


static func make_oidong(p_stream: KratorWorldStream, immediate: bool = false) -> KratorSimCrowd:
	var crowd := KratorSimCrowd.new()
	crowd.name = "OidongSimCrowd"
	crowd.mode = "oidong"
	crowd.stream = p_stream
	crowd.spawn_specs = _build_oidong_specs()
	if p_stream != null and not p_stream.rebased.is_connected(crowd.on_rebased):
		p_stream.rebased.connect(crowd.on_rebased)
	if immediate:
		crowd.flush_spawns()
	return crowd


static func has_character_pieces() -> bool:
	return DirAccess.dir_exists_absolute(CHAR_DIR + "/pieces/mpfb_male") and DirAccess.dir_exists_absolute(CHAR_DIR + "/pieces/mpfb_female")


## whether the clothes of one tier of a people are on this machine: the pieces are baked where they are wanted, and a body asked to wear what is not
## there ends in a script error. A town that draws its people's walks of life by lot asks here first (sanctum/sn_sim_layer.gd `worn_tier`)
static func has_tier_pieces(people_id: String, tier_id: String, body_id: String) -> bool:
	_ensure_peoples()
	var outs: Dictionary = (_peoples_by_id.get(people_id, {}) as Dictionary).get("outfits", {})
	var o: Variant = (outs.get(body_id.trim_prefix("mpfb_"), {}) as Dictionary).get(tier_id)
	if not o is Dictionary:
		return false
	for slot: String in ["head", "torso", "gloves", "legs", "feet", "back"]:
		var id: Variant = (o as Dictionary).get(slot)
		if id != null and not FileAccess.file_exists("%s/pieces/%s/%s.glb" % [CHAR_DIR, body_id, id]):
			return false
	return true


# ---------------------------------------------------------------------------
# Lifecycle & Per-Frame Simulation / Distance-Culled Animation
# ---------------------------------------------------------------------------

func _ready() -> void:
	_ensure_peoples()
	var host := _find_host_controller()
	if host != null:
		current_hour = _read_host_hour(host)
		current_rate = _read_host_rate(host)
		_last_hour = current_hour
	# Spawn all priority/talkable named NPCs + initial nearby pair immediately on Frame 0
	var prio_n := 0
	for sp in spawn_specs:
		if bool(sp.get("priority", false)):
			prio_n += 1
		else:
			break
	spawn_batch_per_frame = 2
	_spawn_next_batch(maxi(4, prio_n + 2))


func flush_spawns() -> void:
	_ensure_peoples()
	_spawn_next_batch(spawn_specs.size())


func active_npc_count() -> int:
	return npcs.size()


func visible_npc_count() -> int:
	var n := 0
	for e in npcs:
		var actor := e.get("actor") as Node3D
		if actor != null and actor.visible:
			n += 1
	return n


func on_rebased(_delta: Vector3 = Vector3.ZERO) -> void:
	if mode != "oidong" or stream == null:
		return
	for e in npcs:
		var actor := e.get("actor") as Node3D
		if actor != null and actor.visible:
			var rp: Vector3 = e["reg_pos"]
			actor.position = stream.local(rp.x, rp.y, rp.z)
	for pp in palanquin_parties:
		var root_n := pp.get("root") as Node3D
		if root_n != null and root_n.visible:
			var rp_p: Vector3 = pp["reg_pos"]
			root_n.position = stream.local(rp_p.x, rp_p.y, rp_p.z)


func _process(dt: float) -> void:
	if _spawn_cursor < spawn_specs.size():
		_spawn_next_batch(spawn_batch_per_frame)
	elif not will_do.is_empty():
		_props_ahead = _props_of(will_do)
		will_do = []
	elif not _props_ahead.is_empty():
		KCharFigure.prop_scene(_props_ahead.pop_back())
	if external_sim_driven:
		return
	if _manual_step_this_frame:
		_manual_step_this_frame = false
		return
	var host := _find_host_controller()
	var hr := _read_host_hour(host) if host != null else current_hour
	var rt := _read_host_rate(host) if host != null else current_rate
	var cam_pos := _read_cam_pos(host)
	step_crowd(dt, hr, rt, cam_pos)


## WHO EACH FIGURE OF A POOL STANDS FOR (2026-12-28). A town has more people than figures, and gives the figures to those near the
## eye. The nearest used to get figure 0, the next figure 1, each refresh anew, and each figure wore its own clothes whoever it stood
## for: when one walked past another the two changed bodies. Now
##   deal(held, cands, slots)  whoever has a figure keeps it for as long as he is among `cands` ([[distance, id]...], nearest first); a free
##                             one goes to the nearest without; with none free, one nearer by DEAL_M than the farthest who has one takes that
##   stand_for(slots, look)    each figure dressed as the person it was given to (`look` (id) -> a spec, krator/sim/town/kperson.gd;
##                             {} leaves the figure as it is). Those not dressed yet are left out of what it returns, for step_external_pool
const DEAL_M := 12.0
func deal(held: Dictionary, cands: Array, slots: Array) -> Dictionary:
	var dist := {}
	for q: Array in cands:
		dist[str(q[1])] = float(q[0])
	var out := {}
	var has := {}
	var free: Array = []
	for s: int in slots:
		var id := str(held.get(s, ""))
		if id != "" and dist.has(id) and not has.has(id):
			out[s] = id
			has[id] = true
		else:
			free.append(s)
	var far: Array = []                  # those who have one, the farthest last; made when the free ones are gone
	for q: Array in cands:
		var id := str(q[1])
		if has.has(id):
			continue
		var s := -1
		if not free.is_empty():
			s = _figure_for(id, free)
			free.erase(s)
		else:
			if far.is_empty():
				for t: int in out:
					if not _busy_figure(t):
						far.append([dist[out[t]], t])
				far.sort()
			if far.is_empty() or float((far[-1] as Array)[0]) < float(q[0]) + DEAL_M:
				break
			s = int((far.pop_back() as Array)[1])
			has.erase(out[s])
		out[s] = id
		has[id] = true
	return out


## the free figure still dressed as this person, else the one longest without anybody
func _figure_for(id: String, free: Array) -> int:
	var best := int(free[0])
	var top := INF
	for s: int in free:
		if s >= npcs.size():
			continue
		if str(npcs[s].get("who", "")) == id:
			return s
		var t := float(npcs[s].get("who_at", -1.0))
		if t < top:
			top = t
			best = s
	return best


## the walk of life somebody goes dressed as where his town does not say it: one of `tiers`, always the same for the text that names him, of those
## made for his sex (a tier without a cut for it would put him on another body), and of those whose clothes are on this machine if there are any
static func tier_by_lot(key: String, people_id: String, body_id: String, tiers: Array) -> String:
	var fit: Array = tiers.filter(func(t: String) -> bool: return resolve_tier_body(people_id, t, body_id) == body_id)
	if fit.is_empty():
		return ""
	var n := absi(key.hash()) / 7
	var mine := str(fit[n % fit.size()])
	if has_tier_pieces(people_id, mine, body_id):
		return mine
	var here: Array = fit.filter(func(t: String) -> bool: return has_tier_pieces(people_id, t, body_id))
	return mine if here.is_empty() else str(here[n % here.size()])


func _busy_figure(s: int) -> bool:
	return s < npcs.size() and (bool(npcs[s].get("talking", false)) or bool(npcs[s].get("fight", false)))


var _wear_task := -1            # reads the clothes of those waiting (prewarm, on a worker)
var _wear_read := {}            # id -> true: read
var dressed_n := 0              # figures dressed as somebody so far (a test reads it)
func stand_for(slots: Dictionary, look: Callable, most := 1) -> Dictionary:
	var out := {}
	var wait: Array = []
	for s: int in slots:
		if s >= npcs.size():
			continue
		var id := str(slots[s])
		if str(npcs[s].get("who", "")) == id or bool(npcs[s].get("fight", false)):
			out[s] = id
			npcs[s]["who_at"] = _sim_clock_sec
		else:
			wait.append(s)
	if _wear_task >= 0:
		if not KWorkers.pump(_wear_task):
			return out
		KWorkers.join(_wear_task)
		_wear_task = -1
	if wait.is_empty():
		_wear_read.clear()
		return out
	var here := DisplayServer.get_name() == "headless"     # (no worker makes a mesh there)
	var to_read: Array = []
	for s: int in wait:
		var id := str(slots[s])
		var spec: Dictionary = look.call(id)
		if spec.is_empty():
			npcs[s]["who"] = id
			out[s] = id
		elif here or _wear_read.has(id):
			if most > 0:
				most -= 1
				dress_as(s, id, spec)
				out[s] = id
		else:
			_wear_read[id] = true
			to_read.append(spec)
	if not to_read.is_empty():
		_wear_task = KWorkers.track(WorkerThreadPool.add_task(prewarm.bind(to_read), false, "clothes of those near"), "clothes of those near")
	return out


## figure `s` made to look like one person, on the figure's own bones when the body is the same
func dress_as(s: int, id: String, spec: Dictionary) -> void:
	var e: Dictionary = npcs[s]
	var fig: Variant = e["fig"]
	if not (fig is KCharFigure):
		e["who"] = id
		return
	# its stand-ins off and gone: they are the last one's clothes
	if bool(e.get("far_on", false)):
		_far_swap(e, fig, 0.0, true)
	if bool(e.get("mid_on", false)):
		KCharMid.swap(fig, false)
		e["mid_on"] = false
	var far := e.get("far_mesh") as MeshInstance3D
	if far != null:
		far.get_parent().remove_child(far)
		far.queue_free()
	for k: String in ["far_mesh", "far_hid", "far_none", "seat_k", "last_snap_xz", "last_snap_y", "far_yaw"]:
		e.erase(k)
	var body := _body_of(spec, s)
	if body != str(e["body"]):
		var holder := e["actor"] as Node3D
		holder.remove_child(fig)
		(fig as Node).queue_free()
		fig = create_cached_figure(body)
		if light_layers != 1:
			(fig as KCharFigure).render_layers = light_layers
		holder.add_child(fig)
		(fig as Node).set_process(false)
		e["fig"] = fig
		e["body"] = body
		e["carry_shown"] = ""
		e.erase("carry_base")
	var kfig := fig as KCharFigure
	var rec := _record_of(spec, s, kfig.kit)
	kfig.apply(rec)
	kfig.drop_unworn()
	kfig.set_process(false)
	# what the last one had in hand goes with him: a load, an activity's prop. A spec with a "hold" of its own says what this one has
	if spec.has("hold") or String(e.get("last_hold_sig", "")) != "":
		kfig.hold({})
		_equip_valid_hold(kfig, spec.get("hold", {}))
	elif String(e.get("carry_shown", "")) != "":
		kfig.hold(e.get("carry_base", {}))
	e["last_hold_sig"] = ""
	e["carry_shown"] = ""
	e["lock_hold"] = false
	e.erase("carry_base")
	var sd := int(spec.get("seed", 0))
	var P: Dictionary = _peoples_by_id.get(str(spec.get("people", "")), {})
	var tier := str(spec.get("tier", ""))
	var tier_s := String((P.get("tier_labels", {}) as Dictionary).get(tier, tier.replace("_", " ").capitalize()))
	e["who"] = id
	e["who_at"] = _sim_clock_sec
	e["people"] = str(spec.get("people", ""))
	e["tier"] = tier
	e["seed"] = sd
	e["age"] = rec.get("age")
	e["label"] = tier_s
	e["tier_label"] = "%s %s" % [String(P.get("name", "")), tier_s] if String(P.get("name", "")) != "" else tier_s
	e["talk_name"] = str(spec.get("talk_name", tier_s))
	e["talk_role"] = tier_s
	e["cadence_jitter"] = 0.92 + 0.16 * fmod(float(sd) * 0.271, 1.0)
	(e["actor"] as Node3D).set_meta("krator_piece_record", {"id": (e["actor"] as Node3D).name, "name": str(e["talk_name"]), "key": tier, "family": String(P.get("name", "")),
		"culture": e["people"]})
	kfig.play(_resolve_anim(kfig, "idle"))            # (never a frame with its arms out)
	e["playing_clip"] = "idle"
	kfig.cloth = false
	kfig._process(0.12 + fmod(float(sd) * 0.09, 0.55))
	dressed_n += 1


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _wear_task >= 0:
		KWorkers.join(_wear_task)
		_wear_task = -1


## the host says of each entry where it stands (`world_pos`, `yaw`), what it does (`idle_clip`, `moving`) and, of one who sits, how high the seat
## is over the floor there (`seat_h`, from KSeats.frame; taken off again when it gets up)
func step_external_pool(dt: float, cam_pos: Vector3, bound_slots: Dictionary) -> void:
	var clamped_dt: float = clampf(dt, 0.0, 0.1)
	_sim_clock_sec += clamped_dt
	_steps += 1
	_far_spent_us = 0
	_far_frame += 1
	var ik_left: int = near_ik_max if near_ik_max >= 0 else 1 << 30
	var cam_fwd := Vector3.ZERO
	var cam3d: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	var cam3d_pos := Vector3.ZERO
	if cam3d != null:
		cam_fwd = -cam3d.global_transform.basis.z
		cam3d_pos = cam3d.global_position

	var onto := global_transform

	for i: int in range(npcs.size()):
		var e: Dictionary = npcs[i]
		var actor := e["actor"] as Node3D
		var fig = e["fig"]
		if actor == null or fig == null:
			continue
		var is_talking: bool = bool(e.get("talking", false))
		# All active Sim Citizens (including 0=`Phil`, 1=`Ambro`, 2=`Ustad Chotu`, plus nearby pool slots `3..`) are driven by `bound_slots`!
		if not bound_slots.has(i) and not is_talking:
			if actor.visible:
				actor.visible = false
			continue

		# one in a fight (e["fight"], krator/combat/kfight_body.gd) is placed and posed by the fight for as long as it
		# lasts: here it is only kept in sight, on its own live meshes
		if bool(e.get("fight", false)):
			if not actor.visible:
				actor.visible = true
			if far_mesh_dist > 0.0 and bool(e.get("far_on", false)):
				_far_swap(e, fig, 0.0, true)
				e["far_d"] = 0.0
			if loads_from != null:              # (he lets go of what he carries)
				KCharLoad.sync(e, loads_from)
			put_round(e)
			e["doing_shown"] = {"act": "fight"}      # (it puts a weapon in their hands: what they do is taken up afresh after it)
			e["last_hold_sig"] = ""
			continue

		_take_up(e, fig)
		if not is_talking and not bool(e["moving"]):
			_count_rest(e, clamped_dt)

		# a far mesh past 60 m is looked at every third frame, each on its own (its place and pose a twentieth of a second
		# stale at most at sixty frames a second: under a hand's width at a walk)
		if far_mesh_dist > 0.0 and not is_talking and bool(e.get("far_on", false)) and float(e.get("far_d", 0.0)) > 60.0 and (_far_frame + i) % 3 != 0:
			e["pose_acc"] = float(e["pose_acc"]) + clamped_dt
			continue

		# the jaw moves while a figure talks (KCharFigure._talk_jaw; timed dialogue lines drive fig.say() and shut when done)
		var want_fig_talk: bool = is_talking and not bool(e.get("talk_timed", false))
		if fig is KCharFigure and (fig as KCharFigure).talking != want_fig_talk:
			(fig as KCharFigure).talking = want_fig_talk
		if is_talking:
			e["moving"] = false
			var tf_yaw: float = float(e.get("talk_face_yaw", e["yaw"]))
			e["yaw"] = lerp_angle(float(e["yaw"]), tf_yaw, clampf(clamped_dt * 6.5, 0.0, 1.0))

		if loads_from != null:
			KCharLoad.sync(e, loads_from)
		var pos_ref: Vector3 = e["world_pos"]
		var cam_dist: float = pos_ref.distance_to(cam_pos)
		var is_prio: bool = bool(e.get("priority", false))
		var low: bool = bool(e.get("on_ground", false)) and not is_talking and not bool(e["moving"]) and fig is KCharFigure
		var was_low: bool = bool(e.get("low", false))
		if fig is KCharFigure:
			# (the stair or slope a town says it walks on, e["climbs"]; one who has stopped there stands on its tread)
			var climbs: Dictionary = e.get("climbs", {})
			(fig as KCharFigure).climbs = climbs if bool(e["moving"]) or not climbs.has("up") else climbs.merged({"up": 0}, true)
			if not climbs.is_empty():
				_far_unshare(e)                 # (its steps there are its own, however far off it is: _far_pose)
		var does: bool = String(e["doing_clip"]) != "" and String(e["idle_clip"]) == "idle" and not is_talking and not bool(e["moving"])
		var own_clip: String = String(TALK_STEP_CLIPS[posmod(int(e.get("talk_step_idx", 0)), TALK_STEP_CLIPS.size())]) if is_talking else gait_of(e, String(e.get("move_clip", "walk")) if bool(e["moving"]) else String(e["doing_clip"] if does else e["idle_clip"]), pos_ref)
		var want_clip := own_clip
		var carried: KCharLoad = e.get("carries")
		if carried != null:                      # (he has his hands full, and if he talks he does it without them)
			want_clip = gait_of(e, carried.clip, pos_ref)
		if fig is KCharFigure:
			(fig as KCharFigure).seat_h = float(e.get("seat_h", NAN))
		if cam_dist >= (maxf(115.0, cull_dist) if is_prio else cull_dist) and not is_talking:
			put_round(e)
			if String(e["playing_clip"]) != want_clip or was_low != low:
				_put_on(e, fig, want_clip, low, false, does and String(e["activity"]) != "" and carried == null, _ahead(e))
			actor.position = pos_ref
			e.erase("way")
			actor.rotation.y = float(e["yaw"])
			actor.visible = false
			continue

		if not bool(e.get("exact_y", false)) and cam_dist < 48.0:
			var last_sxz: Vector2 = e.get("last_snap_xz", Vector2(1e9, 1e9))
			if Vector2(pos_ref.x, pos_ref.z).distance_squared_to(last_sxz) >= 0.09:
				pos_ref.y = _resolve_elevation(pos_ref, false, pos_ref.y)
				e["last_snap_xz"] = Vector2(pos_ref.x, pos_ref.z)
				e["last_snap_y"] = pos_ref.y
			else:
				pos_ref.y = float(e.get("last_snap_y", pos_ref.y))

		var yaw_now: float = float(e["talk_face_yaw"]) if is_talking and e.has("talk_face_yaw") else float(e["yaw"])
		var late: Array = e.get("kept", [])
		if carried != null:
			var unseen := not actor.visible or actor.position.distance_to(pos_ref) > (KCharTurn.LATE if e.has("kept") or e.has("turn") else KCharTurn.AT_ONCE)
			var is_at := carried.rest(e, pos_ref, clamped_dt, loads_down, npcs, cam_dist, unseen)
			if is_at == KCharLoad.DOWN:
				want_clip = own_clip
			elif is_at != KCharLoad.ON_HIM:      # (he turns to where it is to stand, or stands, and bends his knees)
				if not carried.down:
					late = []
					pos_ref = e["kept"][0]
					want_clip = "idle"
				if is_at == KCharLoad.BENT:
					want_clip = carried.low
				yaw_now = carried.faces(pos_ref)
		if not late.is_empty():
			late.append(pos_ref)
			e.erase("kept")
		# (who is to sit on the ground comes to stand on his place first, his face the way that he will sit there)
		var to_stand: String = "idle" if low and not was_low else want_clip
		# (one built since the last step has been at it all along, and is seen in the middle of it: it does not set off, nor come to stand)
		var turn: KCharTurn = null if int(e["born"]) >= _steps else \
			turn_person(e, pos_ref, yaw_now, clamped_dt * (3.0 if bool(e.get("far_on", false)) and float(e.get("far_d", 0.0)) > 60.0 else 1.0), to_stand, late)
		if turn != null:
			pos_ref = turn.at
			yaw_now = turn.yaw
			want_clip = turn.clip(to_stand)
			low = false
		elif is_talking:                         # (who does not go round step by step comes round to whoever speaks to him as he can)
			yaw_now = float(e["yaw"])
		_foot_ik_near(e, fig, pos_ref, cam_dist)

		# a far figure already on a shared pose, its clip unchanged: its place and nothing else (no pose of its own to run)
		if far_share_dist > 0.0 and not is_talking and String(e.get("far_pose_clip", "")) == want_clip and was_low == low \
				and cam_dist > far_share_dist * 0.92:
			var on_pose: Dictionary = e["far_pose_ref"]
			if not actor.visible:
				actor.visible = true
			pos_ref.y += (fig as KCharFigure).seat_up(want_clip)       # (the pose is every seat's, so here all of the figure goes up or down with it)
			if float(e.get("far_yaw", INF)) != yaw_now:
				actor.rotation.y = yaw_now
				e["far_yaw"] = yaw_now
				if low:
					_lean(e, fig)
			elif low and (fig as KCharFigure).ground_up != e.get("ground_up", Vector3.UP):
				_lean(e, fig)
			# (whoever on this pose is looked at first in a frame sets its pace: in a town all who go in one clip go about as fast)
			if int(on_pose["used"]) != _far_frame:
				if turn == null:
					on_pose["rate"] = _tread(on_pose, _way(actor, pos_ref), maxf(float(e["pose_acc"]) + clamped_dt, 0.001), float(on_pose["own"]) * actor.scale.z)
				on_pose["used"] = _far_frame
			if actor.position != pos_ref:
				actor.position = pos_ref
				e["still"] = 0.0
			elif bool(e["moving"]):
				e["still"] = float(e.get("still", RESTS)) + float(e["pose_acc"]) + clamped_dt
			if carried != null:
				carried.put(e, on_pose["sk"])
			e["pose_acc"] = 0.0
			e["far_d"] = cam_dist
			continue

		var changes: bool = String(e["playing_clip"]) != want_clip or was_low != low
		var moved_far: bool = actor.position.distance_squared_to(pos_ref) > 0.04
		# (on a shared pose nobody sees its own; and down to the ground, or up from it, it goes from where it was, if that is where it is)
		var shares: bool = String(e.get("far_pose_key", "")) != ""
		var seen: bool = changes and not shares and _seen(e, pos_ref) and not (moved_far and (low or was_low))
		var alone: bool = changes and not shares and not seen         # (into the clip's own pose at once: _long_step, once it stands there)
		if not actor.visible:
			actor.visible = true
		if far_mesh_dist > 0.0:
			_far_swap(e, fig, cam_dist, is_talking)
			e["far_d"] = cam_dist
		if mid_mesh_dist > 0.0 and fig is KCharFigure and not bool(e.get("far_on", false)):
			var mid_on: bool = bool(e.get("mid_on", false))
			var mid_want: bool = not is_talking and cam_dist > mid_mesh_dist * (0.9 if mid_on else 1.0)
			# a piece's middle mesh is made once, the first time anyone wears it at this range, inside the frame's build budget
			if mid_want != mid_on and (not mid_want or float(_far_spent_us) / 1000.0 < far_build_ms):
				var t_mid := Time.get_ticks_usec()
				KCharMid.swap(fig, mid_want)
				_far_spent_us += Time.get_ticks_usec() - t_mid
				e["mid_on"] = mid_want
		var in_front: bool = true
		if cam3d != null and cam_dist > 7.5:
			in_front = (onto * pos_ref - cam3d_pos).normalized().dot(cam_fwd) > -0.22
		if turn != null:
			turn.looked_at(in_front, cam_dist)
		# (its next clip before it is moved: it goes down on the ground, and gets up, from where and how it was)
		if changes:
			_put_on(e, fig, want_clip, low, seen, does and String(e["activity"]) != "" and want_clip == own_clip, 0.0 if alone else _ahead(e))
		if actor.rotation.y != yaw_now:
			actor.rotation.y = yaw_now
		move_person(e, pos_ref)
		if fig is KCharFigure or fig.has_method("set_shadow_casting"):
			var sh_m := float(e.get("shadow_m", 28.0))
			fig.set_shadow_casting(cam_dist <= sh_m)
		if carried != null:
			carried.shade(cam_dist <= float(e.get("shadow_m", 28.0)))
		if moved_far:
			actor.force_update_transform()
			var hb_n := actor.get_node_or_null("TalkHitbox") as Node3D
			if hb_n != null:
				hb_n.force_update_transform()

		if low:
			(fig as KCharFigure).ground_up = e.get("ground_up", Vector3.UP)
		if alone:
			_long_step(fig, _ahead(e), is_talking or (in_front and _in_cloth(i, fig, cam_dist)))
			# (whoever is posed only so often from here on, on a phase of their own: not a whole crowd in one frame)
			if bool(e.get("far_on", false)) or not in_front or cam_dist >= 38.0:
				_own_phase(e, 0.2 if bool(e.get("far_on", false)) else 0.1)
			else:
				e["way"] = Vector2.ZERO
			if carried != null:
				carried.put(e)
			continue

		if bool(e.get("far_on", false)) and not is_talking:
			# a far mesh's pose: thirty a second to 38 m, ten to 60 m, five beyond (three behind the camera), each figure
			# on its own phase so the crowd's updates are spread over the frames
			fig.cloth = false
			if far_share_dist > 0.0:
				var shared: bool = String(e.get("far_pose_key", "")) != ""
				var pose: Dictionary = _far_pose(e, fig, want_clip, low) if cam_dist > far_share_dist * (0.92 if shared else 1.0) else {}
				if not pose.is_empty():
					if String(e.get("far_pose_key", "")) != String(pose["key"]):
						var fm := e["far_mesh"] as MeshInstance3D
						fm.skeleton = fm.get_path_to(pose["sk"] as Node)
						e["far_pose_key"] = pose["key"]
						e["far_pose_ref"] = pose
						# (one who sits on the ground is not on its soles, whose thickness lifts its skeleton)
						fm.position.y = (float(pose["lift"]) - fig.skeleton.position.y) / fig.size if low else 0.0
						_lean(e, fig)
					e["far_pose_clip"] = want_clip
					e["far_yaw"] = INF
					e["pose_acc"] = 0.0
					e.erase("way")
					actor.position.y = pos_ref.y + (fig as KCharFigure).seat_up(want_clip)
					pose["used"] = _far_frame
					continue
				if shared:
					_far_unshare(e)
			var far_step: float = (0.033 if cam_dist < 38.0 else (0.10 if cam_dist < 60.0 else 0.20)) if in_front else 0.32
			var far_acc: float = float(e["pose_acc"]) + clamped_dt
			if far_acc >= far_step:
				step_person(e, far_acc, false, false)
				far_acc = 0.0
			e["pose_acc"] = far_acc
			continue

		if is_talking or (in_front and _in_cloth(i, fig, cam_dist)):
			fig.cloth = true
			step_person(e, clamped_dt, true)
		elif in_front and cam_dist < 18.0:
			fig.cloth = false
			ik_left -= 1
			step_person(e, clamped_dt, false, ik_left >= 0 or bool(e.get("near_pose", false)))
		elif in_front and cam_dist < 38.0:
			fig.cloth = false
			step_person(e, clamped_dt, false, false)
		else:
			fig.cloth = false
			var cadence_step: float = 0.10 if in_front else 0.32
			var acc: float = float(e["pose_acc"]) + clamped_dt
			if acc >= cadence_step:
				step_person(e, acc, false, false)
				acc = 0.0
			e["pose_acc"] = acc
	if far_share_dist > 0.0:
		_far_poses_step(clamped_dt)
	if cloth_max >= 0:
		_cloth_near.sort()
		_cloth_on.clear()
		for q: Vector2 in _cloth_near.slice(0, cloth_max):
			_cloth_on[int(q.y)] = true
		_cloth_near.clear()


## whether this one's clothes hang this frame. (With a cap: the nearest. Whoever has it counts as a step nearer than he is, or two who stand side by side would take turns)
func _in_cloth(i: int, fig: Variant, d: float) -> bool:
	if d >= cloth_hero_dist:
		return false
	if cloth_max < 0:
		return true
	_cloth_near.append(Vector2(d * (0.88 if bool(fig.cloth) else 1.0), float(i)))
	return _cloth_on.has(i)


## a clip put on one of the pool, sat on the ground in it (`low`: DOWN_S) or not, begun `ahead` seconds in. `seen`: out of the pose it is
## in, through the whole of a fade; or at once, for it is another person than before, or nobody saw it (change_clip, for the others).
## `active`: an activity's (_begin_clip)
func _put_on(e: Dictionary, fig: Variant, clip: String, low: bool, seen: bool, active: bool, ahead: float) -> void:
	var fade := NAN
	if not seen:
		fade = KCharFigure.CUT
	elif low or bool(e.get("low", false)):
		fade = DOWN_S
	elif e.has("fade") and fig is KCharFigure:
		fade = float(e["fade"])                 # (its host's: into a bed, and up out of it)
	_put_in(e, clip, fade, ahead, active, low)
	e["low"] = low


## one on a far mesh that shares its pose sits along the slope as those on their own do (KCharFigure._sit)
func _lean(e: Dictionary, fig: KCharFigure) -> void:
	fig.ground_up = e.get("ground_up", Vector3.UP)
	fig.lean_on(fig.ground_up if bool(e.get("low", false)) else Vector3.UP)


## external pool: what a town has a citizen do who is where they were going, off its table: a "doing" for each act, and for WORK by
## the person's role, the place's key or its kind, whichever the table names first. {} for what it does not name: they stand
static func doing_of(c: Dictionary, place: Dictionary, table: Dictionary) -> Dictionary:
	for word: Variant in ([c.get("role"), place.get("key"), place.get("kind")] if String(c["act"]) == "WORK" else [c["act"]]):
		if table.has(word):
			return table[word]
	return {}


## external pool: who has which body, slot -> id. `near`: those who may be drawn, nearest first, as [distance, id]; `slots`: the
## bodies there are for them, in order; `had`: the last answer. The nearest are drawn, and whoever has a body keeps it, so that
## nobody's face, clothes and work pass to a neighbour because somebody else has come nearer
static func keep_bodies(had: Dictionary, near: Array, slots: Array) -> Dictionary:
	var drawn := {}
	for n: Array in near:
		if drawn.size() == slots.size():
			break
		drawn[str(n[1])] = true
	var out := {}
	var free: Array = []
	for s: int in slots:
		if drawn.erase(str(had.get(s, ""))):
			out[s] = str(had[s])
		else:
			free.append(s)
	for id: String in drawn:                    # (in the order they were put in: the nearest first)
		out[free.pop_front()] = id
	return out


## external pool: takes up what the host has a person doing ("doing"), and carrying (carry_props), when either changes. A load keeps its
## hand whatever they do, and the activity has the other: a guard's spear beside a basket, but no cup, and no digging with both hands
func _take_up(e: Dictionary, fig: Variant) -> void:
	var doing: Dictionary = e["doing"]
	var load_changed: bool = carry_props and String(e.get("carry", "")) != String(e.get("carry_shown", ""))
	if e.has("carries"):                        # (goods that are drawn on them, loads_from, take both hands: what they do is taken up after that)
		if (e["doing_shown"] as Dictionary).get("act") != "load":
			_hold_for_activity(e, null)
			e["doing_shown"] = {"act": "load"}
			e["activity"] = ""
			e["doing_clip"] = ""
		return
	if not load_changed and doing == e["doing_shown"]:
		return
	_far_unshare(e)                             # (a figure with a prop in its hand keeps its own pose: _far_pose)
	if load_changed:
		_hold_for_activity(e, null)
		_sync_carry(e, fig)
	e["doing_shown"] = doing.duplicate()
	e["activity"] = ""
	e["doing_clip"] = ""
	if doing.is_empty():
		_hold_for_activity(e, null)
	else:
		e["doing_clip"] = _pick_idle_clip(e, doing)


func step_skywatch(hour_24: float, clock_rate: float, cam_world_pos: Vector3, dt: float) -> void:
	_manual_step_this_frame = true
	step_crowd(dt, hour_24, clock_rate, cam_world_pos)


func step_oidong(hour_24: float, rate: float, cam_region_pos: Vector3, dt: float) -> void:
	_manual_step_this_frame = true
	step_crowd(dt, hour_24, rate, cam_region_pos)


func step_crowd(dt: float, hour_24: float, clock_rate: float, cam_pos: Vector3) -> void:
	var clamped_dt := clampf(dt, 0.0, 0.1)
	current_hour = fposmod(hour_24, 24.0)
	current_rate = clock_rate

	var jumped := false
	if _last_hour < -100.0:
		jumped = true
	else:
		var hdiff := absf(current_hour - _last_hour)
		hdiff = minf(hdiff, 24.0 - hdiff)
		if hdiff > 0.75:
			jumped = true
	_last_hour = current_hour

	# Real-time natural walk pace when clock_rate <= 4.0 (including Skywatch's default Hold clock_rate == 0.0);
	# scales briskly when fast-forwarding the simulation clock above 4x.
	var sim_scale := 1.0
	if clock_rate > 4.0:
		sim_scale = clampf(1.0 + 0.65 * log(clock_rate / 4.0 + 1.0), 1.0, 4.5)
	var step_dt := clamped_dt * sim_scale
	_sim_clock_sec += step_dt
	_steps += 1

	var cam_fwd := Vector3.ZERO
	if get_viewport() != null and get_viewport().get_camera_3d() != null:
		cam_fwd = -get_viewport().get_camera_3d().global_transform.basis.z

	for i in npcs.size():
		var e: Dictionary = npcs[i]
		var actor := e["actor"] as Node3D
		var fig = e["fig"]
		if actor == null or fig == null:
			continue

		var is_talking := bool(e.get("talking", false))
		var want_sched := _select_schedule_key(e, current_hour)
		if want_sched != String(e["active_sched"]):
			e["active_sched"] = want_sched
			if not is_talking:
				refresh_npc_talk_lines(e)
			var route_new: Array = e["schedules"][want_sched]
			if route_new.size() > 0:
				var next_idx := 0 if bool(e.get("exact_start", false)) else (int(e["seed"]) % route_new.size())
				e["wp_idx"] = next_idx
				var cur_p: Vector3 = e["reg_pos"] if mode == "oidong" else e["world_pos"]
				var dst_p: Vector3 = (route_new[next_idx] as Dictionary)["pos"]
				var far_shift := Vector2(cur_p.x - dst_p.x, cur_p.z - dst_p.z).length() > 14.0 or absf(cur_p.y - dst_p.y) > 2.0
				if (jumped or far_shift) and not is_talking:
					_snap_npc_to_route(e, route_new)
				else:
					e["dwell"] = 0.0

		elif jumped and not is_talking:
			var route_cur: Array = e["schedules"][want_sched]
			if route_cur.size() > 0:
				_snap_npc_to_route(e, route_cur)

		# the jaw moves while a figure talks (KCharFigure._talk_jaw; timed dialogue lines drive fig.say() and shut when done)
		var want_fig_talk_i: bool = is_talking and not bool(e.get("talk_timed", false))
		if fig is KCharFigure and (fig as KCharFigure).talking != want_fig_talk_i:
			(fig as KCharFigure).talking = want_fig_talk_i
		if is_talking:
			e["moving"] = false
			var tf_yaw := float(e.get("talk_face_yaw", e["yaw"]))
			e["yaw"] = lerp_angle(float(e["yaw"]), tf_yaw, clampf(clamped_dt * 6.5, 0.0, 1.0))
			if mode == "oidong":
				var rp_t: Vector3 = e["reg_pos"]
				rp_t.y = _resolve_elevation(rp_t, true)
				e["reg_pos"] = rp_t
		else:
			_advance_npc_motion(e, step_dt)

		var pos_ref: Vector3 = e["reg_pos"] if mode == "oidong" else e["world_pos"]
		var cam_dist := pos_ref.distance_to(cam_pos)
		if cam_dist >= CULL_DIST and not is_talking:
			actor.visible = false
			continue
		if mode == "oidong" and stream != null:
			pos_ref = stream.local(pos_ref.x, pos_ref.y, pos_ref.z)

		# Ensure clip matches current talking/moving/dwelling state (steps through natural conversational gestures!)
		var talk_clip_s := String(TALK_STEP_CLIPS[posmod(int(e.get("talk_step_idx", 0)), TALK_STEP_CLIPS.size())])
		var want_clip: String = talk_clip_s if is_talking else gait_of(e, String(e.get("move_clip", "walk")) if bool(e["moving"]) else String(e["idle_clip"]), pos_ref)
		var standing: bool = not is_talking and not bool(e["moving"])
		if standing:
			_count_rest(e, step_dt)
		var yaw_now := float(e["yaw"])
		var turn: KCharTurn = null if int(e["born"]) >= _steps else \
			turn_person(e, pos_ref, float(e.get("talk_face_yaw", yaw_now)) if is_talking else yaw_now, clamped_dt if is_talking else step_dt, want_clip)
		if turn != null:
			pos_ref = turn.at
			yaw_now = turn.yaw
			want_clip = turn.clip(want_clip)
		_foot_ik_near(e, fig, pos_ref, cam_dist)
		var changes: bool = String(e["playing_clip"]) != want_clip
		var seen: bool = changes and _seen(e, pos_ref)
		actor.visible = true
		if fig.has_method("set_shadow_casting"):
			fig.set_shadow_casting(cam_dist <= 32.0)
		actor.rotation.y = yaw_now
		move_person(e, pos_ref)

		var in_front := true
		if cam_fwd.length_squared() > 0.01 and cam_dist > 7.5:
			var to_npc := (actor.global_position - get_viewport().get_camera_3d().global_position).normalized()
			in_front = to_npc.dot(cam_fwd) > -0.22

		if turn != null:
			turn.looked_at(in_front, cam_dist)

		if changes and not change_clip(e, want_clip, seen, is_talking or (cam_dist < 10.5 and in_front), standing and String(e["activity"]) != ""):
			e["pose_acc"] = 0.0
			continue

		if is_talking or (cam_dist < 10.5 and in_front):
			fig.cloth = true
			step_person(e, clamped_dt if is_talking else step_dt, true)
		elif in_front and cam_dist < 34.0:
			fig.cloth = false
			step_person(e, step_dt, false)
		elif in_front and cam_dist < ANIM_FULL_DIST:
			fig.cloth = false
			var acc := float(e["pose_acc"]) + step_dt
			if acc >= 0.065:
				step_person(e, acc, false)
				acc = 0.0
			e["pose_acc"] = acc
		else:
			fig.cloth = false
			var far_acc := float(e["pose_acc"]) + step_dt
			if far_acc >= 0.45:
				step_person(e, far_acc, false)
				far_acc = 0.0
			e["pose_acc"] = far_acc

	if not palanquin_parties.is_empty():
		_step_palanquin_parties(step_dt, cam_pos)


## the rest of it, once the figure is in the clip (`clip`: as the figure has it). When one that plays once is over a figure stands about, or talks,
## as it did before (GOES_ON_WITH), and one who did it sitting sits on. It never goes back to the walk it came in, which would be on the spot, nor to
## the seat, the bed, the prayers or the anvil that it got up from for it (or somebody else did, whose figure it is now), nor to an activity's
## work (`active`): those leave "idle" behind them. (In a seat of seat_person's it is that one's to say.) An activity's clip that plays once
## (a bite, a sip) is to start again after a rest of 2 to 5 s
static func _begin_clip(e: Dictionary, fig: Variant, want_clip: String, clip: String, active: bool) -> void:
	e["playing_clip"] = want_clip
	e["again"] = 0.0
	if not fig is KCharFigure:
		return
	var kfig := fig as KCharFigure
	var stays: bool = e.has("seat") or kfig.looping == clip or KSeats.THEN.has(clip) or kfig.looping.begins_with("idle") or kfig.looping in GOES_ON_WITH \
			or KCharTurn.sits(kfig.looping) and KCharTurn.sits(clip)
	if active or bool(e.get("moving", false)) or not stays:
		kfig.looping = "idle"
	if active and kfig.player.has_animation(clip) and kfig.player.get_animation(clip).loop_mode == Animation.LOOP_NONE:
		e["again"] = kfig.player.get_animation(clip).length + 2.0 + 3.0 * fmod(float(e["seed"]) * 0.137, 1.0)


## how far into it, in seconds, a person's clip begins (and _ahead(e) further). People sit on the ground in company, and sit down to it
## together, and a crew is given its bodies at one moment: each takes the clip up at a point of their own, or all who are in the same one would
## lift a hand, or swing a pick, as one. (Out of their seed two neighbours come close now and then: a town that seats a whole ring of people gives
## each of them a `moment` of their own, 0 to 1: skyroost/sk_town.gd _spread.) Who has walked up to a work starts at its beginning
static func _moment(e: Dictionary, fig: Variant, clip: String, active: bool) -> float:
	if not fig is KCharFigure or not (fig as KCharFigure).player.has_animation(clip):
		return 0.0
	var anim := (fig as KCharFigure).player.get_animation(clip)
	if (fig as KCharFigure)._on_floor(clip):
		return anim.length * float(e.get("moment", fposmod(float(e["seed"]) * 0.6180339887, 1.0)))
	if active and anim.loop_mode != Animation.LOOP_NONE and String(e["playing_clip"]) != String(e.get("move_clip", "walk")):
		return anim.length * fmod(float(e["seed"]) * 0.618, 1.0)
	return 0.0


## counts down to that start: the clip is then forgotten, and so started afresh by the step
static func _count_rest(e: Dictionary, dt: float) -> void:
	if float(e["again"]) > 0.0:
		e["again"] = float(e["again"]) - dt * float(e["cadence_jitter"])
		if float(e["again"]) <= 0.0:
			e["playing_clip"] = ""


# ---------------------------------------------------------------------------
# Feet that hold the ground (krator/character/kchar_stride.gd)
# ---------------------------------------------------------------------------
# Somebody who goes takes his clip by the ground he is really moved over, whoever moves him and however fast the clock runs: so many
# metres since his last pose, so much of a stride. Not every town moves its people in every frame. In a frame without a move his legs wait
# with his body, and take all that ground with the next one: a stride begun is not walked out on the spot under somebody who hops along.
# An entry `e` (its "actor", "fig", "moving", "playing_clip", "cadence_jitter") keeps the ground covered in "way", the seconds since he was
# last moved in "still", the speed he goes at in "pace", his KCharStride in "legs", what his clip covers in "own" and how fast he walks with
# a load rather than shuffles in "walks_from".

## his node, already turned the way he goes, put at `to`, and the ground he goes over counted
static func move_person(e: Dictionary, to: Vector3) -> void:
	var actor: Node3D = e["actor"]
	if actor.position == to:                 # (one standing where he stood is not moved again: a set transform goes down to every mesh under him)
		return
	e["way"] = (e.get("way", Vector2.ZERO) as Vector2) + _way(actor, to)
	actor.position = to


# from where a node is to `to`, metres over the ground: x, along the way it faces, which is all that legs can take a body over (a step aside
# into another lane, or a place that moves along one axis at a time, 600 km out, is no stride); y, all in all
static func _way(node: Node3D, to: Vector3) -> Vector2:
	var by := to - node.position
	var ahead := node.basis.z
	return Vector2((by.x * ahead.x + by.z * ahead.z) / Vector2(ahead.x, ahead.z).length(), Vector2(by.x, by.z).length())


## somebody whom his town has at `to`, facing `yaw`, in `clip`, `dt` seconds after he was last drawn. -> null: he is drawn there; or, if he was
## turned faster than people turn, or sets off in that clip, or comes to stand in it, how he does that step by step (krator/character/kchar_turn.gd):
## he is drawn at its `at`, facing its `yaw`, in its clip(). `late`: he had something to do first, and this way his town has had him go without him
static func turn_person(e: Dictionary, to: Vector3, yaw: float, dt: float, clip: String, late := []) -> KCharTurn:
	var turn: KCharTurn = e.get("turn")
	if turn == null:
		var turned := absf(angle_difference((e["actor"] as Node3D).rotation.y, yaw)) > maxf(KCharTurn.LEAST, KCharTurn.NOTICED * dt)
		if not turned and e["playing_clip"] == clip:
			return null
		var legs: KCharStride = _legs_of(e) if e["fig"] is KCharFigure else null
		if not turned and not KCharTurn.on_or_off(e, clip, legs):
			return null
		turn = KCharTurn.begin(e, to, yaw, dt, legs, late)
		if turn == null:
			return null
		e["turn"] = turn
		late = []
	if turn.go(e, to, yaw, dt, late):
		return turn
	e.erase("turn")
	return null


## somebody who goes step by step is not to any more: from now on he is where he is put, facing as he is told
static func put_round(e: Dictionary) -> void:
	if e.has("turn"):
		(e["turn"] as KCharTurn).done()
		e.erase("turn")


## the clip he takes for the one asked for, with his town having him at `to`: on his way with a load (walk_carry) a shuffle or a walk, by how fast he
## goes; and where he stands, what somebody at that work stands in, if it is a walk (krator/character/kchar_stand.gd)
static func gait_of(e: Dictionary, clip: String, to := Vector3.INF) -> String:
	var goes := bool(e.get("moving", false))
	if not goes or float(e.get("still", RESTS)) >= RESTS:
		var fig: Variant = e.get("fig")
		var stands: String = KCharStand.of(clip, fig.player) if fig != null else clip
		if stands != clip:
			if not goes:
				return stands
			var at: Vector3 = (e["actor"] as Node3D).position
			if absf(to.x - at.x) + absf(to.z - at.z) < 1e-4 and not e.has("turn"):
				# (told to go, but not moved: the town's clock is held; or he has still to set off, and goes on with his work as long)
				var works_in := KCharStand.of(String(e.get("idle_clip", "idle")), fig.player)
				return works_in if e["playing_clip"] == works_in else stands
	var walk: String = KCharLaden.WALK_WITH.get(clip, "")
	if walk == "":
		return clip
	var speed: float = e.get("pace", 0.0)
	if speed <= 0.0:                         # (not yet seen to go anywhere)
		speed = GOES_AT
	var from: float = e.get("walks_from", 0.0)
	if from == 0.0:
		from = _legs_of(e).walks_from(walk) if e["fig"] is KCharFigure else INF
		e["walks_from"] = from
	return walk if speed >= from * (KCharStride.KEEP if e["playing_clip"] == walk else 1.0) else clip


## his figure stepped by `dt` seconds, `whole` (KCharFigure._process: cloth and posture) or as one of a crowd (step_crowd_lod): over the ground at
## the rate that holds his feet to it, and where he stands at a cadence of his own
static func step_person(e: Dictionary, dt: float, whole: bool, near_ik := true) -> void:
	var fig: Variant = e["fig"]
	var way: Vector2 = e.get("way", Vector2.ZERO)
	var rate := -1.0
	if way.y != 0.0:
		e["way"] = Vector2.ZERO
	if dt > 0.0 and (way.y > 0.0 or float(e.get("still", RESTS)) < RESTS):
		var own: float = e.get("own", -1.0)
		if own < 0.0:
			own = _own_pace(e, fig)
			e["own"] = own
		rate = _tread(e, way, dt, own * (e["actor"] as Node3D).scale.z)
		if fig is KCharFigure and not (fig as KCharFigure).climbs.is_empty():
			rate = -1.0                          # (on a stair his feet go by its steps: krator/character/kchar_climb.gd)
	elif not bool(e.get("moving", false)):
		e["pace"] = 0.0
	if e.has("turn"):
		rate = (e["turn"] as KCharTurn).rate(e, rate)
	if rate >= 0.0:
		fig.player.speed_scale = rate
	else:
		dt *= float(e.get("cadence_jitter", 1.0))
	if whole:
		fig._process(dt)
	else:
		fig.step_crowd_lod(dt, near_ik)
	if rate >= 0.0:
		fig.player.speed_scale = 1.0
	if e.has("carries"):
		(e["carries"] as KCharLoad).put(e)


## the figure of somebody who is in the seat `id` of `seats` (krator/kseats.gd), each frame, `dt` seconds on: drawn last in front of the seat, or on
## its last steps there (his town has him sit from the moment that its place for him is there: krator/character/kchar_turn.gd), it comes to stand
## with its back to it, and sits down; drawn anywhere else (it is his only now, or the hour was set), it is sat already. By a clock of its own: the
## town's may be held or hurried meanwhile. The host erases the entry's "seat" and "seat_h" when he is in none
static func seat_person(e: Dictionary, seats: RefCounted, id: String, purpose: String, dt: float) -> void:
	var actor: Node3D = e["actor"]
	var stand: Vector3 = seats.call("stand_spot", id)
	var faces: float = seats.call("facing", id)
	var s: Dictionary = e.get("seat", {})
	if s.get("id") != id:
		var walked_up := actor.position.distance_to(stand) < (KCharTurn.LOST if e.has("turn") else SIT_FROM_M)
		s = {"id": id, "comes": 0.0 if walked_up else INF, "t": 0.0 if walked_up else INF, "pos": actor.position, "yaw": actor.rotation.y}
		e["seat"] = s
	if s["comes"] < COMES_S:
		s["pos"] = actor.position
		s["yaw"] = actor.rotation.y
		if e.has("turn") or Vector2(actor.position.x - stand.x, actor.position.z - stand.z).length() > 0.01 or absf(angle_difference(actor.rotation.y, faces)) > 0.01:
			s["comes"] += dt
			e["world_pos"] = stand
			e["yaw"] = faces
			e["idle_clip"] = STANDS_BY
			e.erase("seat_h")
			return
		s["comes"] = INF
	var f: Dictionary = seats.call("frame", id, purpose, s["t"], KSeats.legs_of(e["fig"]) if e["fig"] is KCharFigure else 1.0)
	var turned := smoothstep(0.0, SIT_TURN_S, s["t"])
	s["t"] += dt
	e["world_pos"] = (s["pos"] as Vector3).lerp(f["pos"], turned)
	e["yaw"] = lerp_angle(s["yaw"], f["yaw"], turned)
	e["idle_clip"] = f["clip"]
	e["seat_h"] = f["seat_h"]
	if e["fig"] is KCharFigure:                # (the clip that sits down plays once: what he goes on in when it is done)
		e["fig"].looping = seats.call("clip_at", id, purpose)


# how fast a clip that covers `own` metres a second is to play for as long as `secs` seconds, so that it takes somebody over the `way` he has
# come in them; -1 for one who stands, or whose clip goes nowhere: that has a time of its own. At a walker's speeds a clip that is slow in
# itself is not raced to keep up; past a brisk walk it is the clock that hurries, and the legs with it. `of`, an entry or a pose that many
# share, keeps "still", "pace" and "put"
static func _tread(of: Dictionary, way: Vector2, secs: float, own: float) -> float:
	var still: float = of.get("still", RESTS)
	if way.y <= 0.0:
		of["still"] = still + secs
		return 0.0 if own > 0.1 and still < RESTS else -1.0
	var over := secs + (still if still < RESTS else 0.0)      # (one who stood set off only now)
	var pace: float = of.get("pace", 0.0)
	of["still"] = 0.0
	# (one who is put somewhere else has not walked there; but who goes as far again right after is on his way, and it is the clock that hurries)
	of["put"] = way.y > KCharTurn.AT_ONCE and way.y / over > 4.0 * maxf(pace, BRISK) and not bool(of.get("put", false))
	if of["put"]:
		return 0.0 if own > 0.1 else -1.0
	of["pace"] = lerpf(pace, way.y / over, minf(over / RESTS, 1.0)) if pace > 0.0 else way.y / over
	if own <= 0.1:
		return -1.0
	var speed := way.x / over
	return clampf(speed / own, 0.0, minf(RACES, KCharStride.SHUFFLE * maxf(1.0, speed / BRISK))) * over / secs


# how fast his clip goes over the ground at its plain pace, metres a second; 0 for one who stands, sits or works and is carried along
static func _own_pace(e: Dictionary, fig: Variant) -> float:
	if fig is KCharFigure:
		return _legs_of(e)._own(fig._clip)[0] if bool(e.get("moving", false)) or _legs_of(e).goes(fig._clip) else 0.0
	return fig.own_pace() if fig is HeroGlbFigure else 0.0


static func _legs_of(e: Dictionary) -> KCharStride:
	var legs: KCharStride = e.get("legs")
	if legs == null or legs.fig != e["fig"]:
		legs = KCharStride.new(e["fig"])
		e["legs"] = legs
	return legs


# ---------------------------------------------------------------------------
# Waypoint Schedule Stepping & Elevation Resolution
# ---------------------------------------------------------------------------

func _select_schedule_key(e: Dictionary, hr: float) -> String:
	var kind := String(e.get("schedule_kind", "citadel"))
	var schedules: Dictionary = e["schedules"]
	if kind == "citadel":
		# Skywatch 6-moon night observations & Sacred Hearth fire gathering: 19:00 .. 05:30
		if (hr < 5.5 or hr >= 19.0) and schedules.has("night"):
			return "night"
		return "day"
	elif kind == "town":
		# Karavan-Peṭ Bazaar & Caravanserai day market: 07:00 .. 18:30; Chai Tavern & lanterns at night
		if (hr >= 7.0 and hr < 18.5) and schedules.has("day"):
			return "day"
		return "night" if schedules.has("night") else "day"
	elif kind == "monastery":
		if hr < 6.0 or hr >= 19.5:
			return "night" if schedules.has("night") else "day"
		elif hr >= 12.0 and hr < 14.5 and schedules.has("midday"):
			return "midday"
		return "day"
	return "day"


func _snap_npc_to_route(e: Dictionary, route: Array) -> void:
	var n := route.size()
	if n == 0:
		return
	var sd := int(e["seed"])
	var exact := bool(e.get("exact_start", false))
	var idx0 := 0 if exact else (sd % n)
	var wp0: Dictionary = route[idx0]
	var p0: Vector3 = wp0["pos"]
	var pos := p0
	var yaw := float(wp0.get("face_yaw", 0.0))
	var moving := false
	var dwell := float(wp0.get("dwell", 4.0)) * (1.0 if exact else (0.4 + fmod(sd * 0.173, 0.6)))
	if exact:
		if n >= 2 and float(wp0.get("dwell", 0.0)) <= 0.05:
			var wp1_ex: Dictionary = route[1]
			var p1_ex: Vector3 = wp1_ex["pos"]
			var d_ex := p1_ex - p0
			if Vector2(d_ex.x, d_ex.z).length_squared() > 1e-4:
				yaw = atan2(d_ex.x, d_ex.z)
			e["wp_idx"] = 1
			moving = true
			dwell = 0.0
		else:
			e["wp_idx"] = 0
			moving = false
			if wp0.has("look_at"):
				var lk_ex: Vector3 = wp0["look_at"]
				var dl_ex := lk_ex - pos
				if Vector2(dl_ex.x, dl_ex.z).length_squared() > 1e-4:
					yaw = atan2(dl_ex.x, dl_ex.z)
	elif n >= 2 and (sd % 3 != 0):
		var idx1 := (idx0 + 1) % n
		var wp1: Dictionary = route[idx1]
		var p1: Vector3 = wp1["pos"]
		var u := 0.18 + 0.64 * fmod(sd * 0.291, 1.0)
		pos = p0.lerp(p1, u)
		var d := p1 - p0
		if Vector2(d.x, d.z).length_squared() > 1e-4:
			yaw = atan2(d.x, d.z)
		e["wp_idx"] = idx1
		moving = true
		dwell = 0.0
	else:
		e["wp_idx"] = idx0
		moving = false
		if wp0.has("look_at"):
			var lk: Vector3 = wp0["look_at"]
			var dl := lk - pos
			if Vector2(dl.x, dl.z).length_squared() > 1e-4:
				yaw = atan2(dl.x, dl.z)

	pos = _sanitize_oidong_pos(pos)
	pos.y = _resolve_elevation(pos, bool(wp0.get("snap_ground", true)))
	if mode == "oidong":
		e["reg_pos"] = pos
	else:
		e["world_pos"] = pos
	e["yaw"] = yaw
	e["moving"] = moving
	e["dwell"] = dwell
	e["idle_clip"] = _pick_idle_clip(e, wp0)
	if not moving:
		_apply_waypoint_handoff(e, wp0)


func _advance_npc_motion(e: Dictionary, dt: float) -> void:
	if dt <= 0.0:
		return
	var sched_key := String(e["active_sched"])
	var route: Array = e["schedules"].get(sched_key, [])
	if route.is_empty():
		e["moving"] = false
		return

	var pos: Vector3 = e["reg_pos"] if mode == "oidong" else e["world_pos"]
	var idx := clampi(int(e["wp_idx"]), 0, route.size() - 1)
	var wp: Dictionary = route[idx]

	if not bool(e["moving"]):
		# Re-sample surface once if physics colliders finished building after initial spawn
		if not bool(e.get("floor_settled", false)) and is_inside_tree() and get_world_3d() != null:
			pos.y = _resolve_elevation(pos, bool(wp.get("snap_ground", true)))
			e["floor_settled"] = true
			if mode == "oidong":
				e["reg_pos"] = pos
			else:
				e["world_pos"] = pos
		var rem := float(e["dwell"]) - dt
		if rem > 0.0:
			e["dwell"] = rem
			if wp.has("look_at"):
				var lk: Vector3 = wp["look_at"]
				var dl := lk - pos
				if Vector2(dl.x, dl.z).length_squared() > 1e-4:
					var want_yaw := atan2(dl.x, dl.z)
					e["yaw"] = lerp_angle(float(e["yaw"]), want_yaw, clampf(dt * 4.5, 0.0, 1.0))
			return
		if route.size() <= 1:
			e["dwell"] = float(wp.get("dwell", 6.0))
			e["idle_clip"] = _pick_idle_clip(e, wp)
			return
		idx = (idx + 1) % route.size()
		e["wp_idx"] = idx
		e["moving"] = true
		wp = route[idx]

	var target: Vector3 = wp["pos"]
	var to_t := Vector3(target.x - pos.x, 0.0, target.z - pos.z)
	var dist_xz := to_t.length()
	var walk_spd := float(e["walk_speed"])
	var step_len := walk_spd * dt

	if dist_xz <= maxf(0.18, step_len):
		var prev_y_hit := pos.y
		pos.x = target.x
		pos.z = target.z
		pos = _sanitize_oidong_pos(pos)
		pos.y = _resolve_elevation(Vector3(pos.x, target.y, pos.z), bool(wp.get("snap_ground", true)), prev_y_hit)
		var dwell_s := float(wp.get("dwell", 0.0))
		if dwell_s > 0.05 or route.size() == 1:
			e["moving"] = false
			e["dwell"] = dwell_s * (0.82 + 0.36 * fmod(float(e["seed"]) * 0.19 + _sim_clock_sec * 0.07, 1.0))
			e["idle_clip"] = _pick_idle_clip(e, wp)
			_apply_waypoint_handoff(e, wp)
			if wp.has("look_at"):
				var lk2: Vector3 = wp["look_at"]
				var dl2 := lk2 - pos
				if Vector2(dl2.x, dl2.z).length_squared() > 1e-4:
					e["yaw"] = atan2(dl2.x, dl2.z)
			elif wp.has("face_yaw"):
				e["yaw"] = float(wp["face_yaw"])
		else:
			e["wp_idx"] = (idx + 1) % route.size()
	else:
		var prev_pos_xz := Vector2(pos.x, pos.z)
		var dir_xz := to_t / dist_xz
		pos.x += dir_xz.x * step_len
		pos.z += dir_xz.z * step_len
		pos = _sanitize_oidong_pos(pos)
		# Smoothly interpolate waypoint deck elevation for stairs/bridges/ramps when snap_ground is false
		var prev_idx := (idx - 1 + route.size()) % route.size()
		var prev_wp: Dictionary = route[prev_idx]
		var p_prev: Vector3 = prev_wp["pos"]
		var seg_total := Vector2(target.x - p_prev.x, target.z - p_prev.z).length()
		var seg_u := clampf(1.0 - (dist_xz - step_len) / maxf(0.25, seg_total), 0.0, 1.0)
		var interp_y := lerpf(p_prev.y, target.y, seg_u)
		var use_ground := bool(wp.get("snap_ground", true)) and bool(prev_wp.get("snap_ground", true))
		var last_sxz: Vector2 = e.get("last_snap_xz", Vector2(1e9, 1e9))
		if Vector2(pos.x, pos.z).distance_squared_to(last_sxz) >= 0.0225:
			pos.y = _resolve_elevation(Vector3(pos.x, interp_y, pos.z), use_ground, pos.y)
			e["last_snap_xz"] = Vector2(pos.x, pos.z)
			e["last_snap_y"] = pos.y
		else:
			pos.y = float(e.get("last_snap_y", interp_y))
		var eff_mv := Vector2(pos.x, pos.z) - prev_pos_xz
		var want_w_yaw := atan2(eff_mv.x, eff_mv.y) if eff_mv.length_squared() > 1e-6 else atan2(dir_xz.x, dir_xz.z)
		e["yaw"] = lerp_angle(float(e["yaw"]), want_w_yaw, clampf(dt * 8.0, 0.0, 1.0))

	if mode == "oidong":
		e["reg_pos"] = pos
	else:
		e["world_pos"] = pos


func _bridge_deck_y_at(x: float, z: float) -> float:
	if stream == null:
		return NAN
	var best_y := NAN
	var groups: Array = [stream.places_open.values(), stream.chunks.values()]
	for grp in groups:
		for w_raw in grp:
			var w := w_raw as Node3D
			if w == null:
				continue
			var d_mi := w.get_node_or_null("Buckets/BridgeDeck") as MeshInstance3D
			if d_mi == null or d_mi.mesh == null:
				continue
			var p_loc := stream.local(x, 0.0, z) - w.position - d_mi.position
			var ab := d_mi.get_aabb()
			if p_loc.x < ab.position.x - 0.25 or p_loc.x > ab.end.x + 0.25 or p_loc.z < ab.position.z - 0.25 or p_loc.z > ab.end.z + 0.25:
				continue
			var faces := d_mi.mesh.get_faces()
			var nf := faces.size()
			var i := 0
			while i + 2 < nf:
				var a := faces[i]
				var b := faces[i + 1]
				var c := faces[i + 2]
				i += 3
				if p_loc.x < minf(a.x, minf(b.x, c.x)) - 0.04 or p_loc.x > maxf(a.x, maxf(b.x, c.x)) + 0.04:
					continue
				if p_loc.z < minf(a.z, minf(b.z, c.z)) - 0.04 or p_loc.z > maxf(a.z, maxf(b.z, c.z)) + 0.04:
					continue
				var nrm := (b - a).cross(c - a)
				if absf(nrm.y) < 1e-4:
					continue
				var v0 := Vector2(c.x - a.x, c.z - a.z)
				var v1 := Vector2(b.x - a.x, b.z - a.z)
				var v2 := Vector2(p_loc.x - a.x, p_loc.z - a.z)
				var d00 := v0.dot(v0)
				var d01 := v0.dot(v1)
				var d11 := v1.dot(v1)
				var denom := d00 * d11 - d01 * d01
				if absf(denom) < 1e-6:
					continue
				var u := (d11 * v2.dot(v0) - d01 * v2.dot(v1)) / denom
				var v := (d00 * v2.dot(v1) - d01 * v2.dot(v0)) / denom
				if u >= -0.02 and v >= -0.02 and (u + v) <= 1.02:
					var hit_loc_y := a.y + u * (c.y - a.y) + v * (b.y - a.y) + w.position.y + d_mi.position.y
					var reg_a: Array = stream.region(Vector3(0.0, hit_loc_y, 0.0))
					var hit_ry := float(reg_a[1])
					if is_nan(best_y) or hit_ry > best_y:
						best_y = hit_ry
	return best_y


static func _ls_local_xz(rx: float, rz: float) -> Vector2:
	var c := cos(LS_RY)
	var s := sin(LS_RY)
	var dx := rx - LS_AT.x
	var dz := rz - LS_AT.z
	return Vector2(dx * c - dz * s, dx * s + dz * c)


func _sanitize_oidong_pos(p: Vector3) -> Vector3:
	if mode != "oidong":
		return p
	var clean_xz := deflect_longsong_obstacles(p.x, p.z)
	return Vector3(clean_xz.x, p.y, clean_xz.y)


# Keeps Longsong Monastery NPCs strictly clear of the two Chapterhouse reflecting pools (`P.COURT.pools`),
# the two carved glyph walls (`P.COURT.arcs` at `r = 21 m`), and the courtyard chorten plinths (`P.CHORTENS`).
static func deflect_longsong_obstacles(rx: float, rz: float) -> Vector2:
	var lp := _ls_local_xz(rx, rz)
	if absf(lp.x) > 90.0 or lp.y < -225.0 or lp.y > 10.0:
		return Vector2(rx, rz)
	var changed := false
	# 1. Twin circular reflecting pools (`(±11, -176)`, radius `6.5 m` + stone coping -> `7.65 m` keep-out)
	for px: float in [-11.0, 11.0]:
		var dv := Vector2(lp.x - px, lp.y - (-176.0))
		var d := dv.length()
		if d < 7.65:
			var dir := (dv / d) if d > 1e-4 else Vector2(-signf(px), 0.0)
			lp.x = px + dir.x * 7.65
			lp.y = -176.0 + dir.y * 7.65
			changed = true
	# 2. Twin curved carved-glyph forecourt walls (`center (0, -176)`, `r = 21 m`, `arcs: [[2.0, 4.28], [-1.14, 1.14]]`)
	var cv := Vector2(lp.x, lp.y - (-176.0))
	var cr := cv.length()
	if absf(cr - 21.0) < 1.65 and cr > 1e-3:
		var ang := atan2(cv.y, cv.x)
		var in_east := (ang >= -1.14 and ang <= 1.14)
		var u_w := ang
		while u_w < 2.0:
			u_w += TAU
		while u_w > 2.0 + TAU:
			u_w -= TAU
		var in_west := (u_w <= 4.28)
		if in_east or in_west:
			var target_r := 19.30 if cr < 21.0 else 22.70
			cv = (cv / cr) * target_r
			lp.x = cv.x
			lp.y = -176.0 + cv.y
			changed = true
	# 3. Ward chorten plinths (`(±26, -185, s=1)`, `(±20, -17, s=1.4)`, `(42, -135, s=2.2)`)
	for ch_spec: Array in [[-26.0, -185.0, 4.9], [26.0, -185.0, 4.9], [-20.0, -17.0, 6.2], [20.0, -17.0, 6.2], [42.0, -135.0, 9.5]]:
		var cx := float(ch_spec[0])
		var cz := float(ch_spec[1])
		var rk := float(ch_spec[2])
		var cdv := Vector2(lp.x - cx, lp.y - cz)
		var cd := cdv.length()
		if cd < rk:
			var cdir := (cdv / cd) if cd > 1e-4 else Vector2(0.0, 1.0)
			lp.x = cx + cdir.x * rk
			lp.y = cz + cdir.y * rk
			changed = true
	if not changed:
		return Vector2(rx, rz)
	var reg3 := _ls_reg(lp.x, 0.0, lp.y)
	return Vector2(reg3.x, reg3.z)


# ---- foot placement for the figures near the viewer (KCharFigure.foot_ik, krator/character/kchar_foot_ik.gd): on for a
# figure within FOOT_IK_NEAR that stands on the host's ground (ground_fn), off on a deck, a stair of a building or a
# bridge (the ground under those is not what the feet stand on) and in the oidong mode (a floating origin: the figure's
# world is not the ground's frame). --no-crowd-foot-ik turns it off
const FOOT_IK_NEAR := 12.0
const FOOT_IK_ON_GROUND := 0.30          # m: the root this close to the ground counts as standing on it
const FOOT_IK_EXACT := 0.03              # m: the same where the host says how high it stands ("exact_y"): else it is on a floor of the town's
static var foot_ik_on := not OS.get_cmdline_user_args().has("--no-crowd-foot-ik")


func _foot_ground(p: Vector3) -> float:
	if not ground_fn.is_valid():
		return NAN
	var h: Variant = ground_fn.call(p.x, p.z)
	return float(h) if (h is float or h is int) else NAN


## the same for the feet of one of the crowd: the ground's rise and fall round it, at the height it stands at. A town's paving
## lies a hand over its bare ground: by that ground everybody on the paving stood in it
func _foot_ground_of(p: Vector3, e: Dictionary) -> float:
	return _foot_ground(p) - float(e["ground_y"]) + (e["fig"] as Node3D).global_position.y


func _foot_ik_near(e: Dictionary, fig: Variant, pos: Vector3, cam_dist: float) -> void:
	if not (fig is KCharFigure):
		return
	var f := fig as KCharFigure
	var want := false
	if foot_ik_on and cam_dist <= FOOT_IK_NEAR and mode != "oidong" and ground_fn.is_valid():
		var h := _foot_ground(pos)
		want = is_finite(h) and absf(h - pos.y) <= (FOOT_IK_EXACT if bool(e.get("exact_y", false)) else FOOT_IK_ON_GROUND) and f.climbs.is_empty()
		e["ground_y"] = h
	if want and not f.foot_ground.is_valid():
		f.foot_ground = _foot_ground_of.bind(e)
	f.foot_ik = want


func _resolve_elevation(pos_hint: Vector3, snap_to_ground: bool, prev_y := NAN) -> float:
	if mode == "oidong" and stream != null:
		var by := _bridge_deck_y_at(pos_hint.x, pos_hint.z)
		if is_finite(by):
			return by
	var base_y := pos_hint.y
	var gh_oid := NAN
	if mode == "oidong" and stream != null:
		gh_oid = stream.height_at(pos_hint.x, pos_hint.z)
	if snap_to_ground:
		if mode == "oidong":
			if is_finite(gh_oid):
				base_y = gh_oid
		elif ground_fn.is_valid():
			var h_var: Variant = ground_fn.call(pos_hint.x, pos_hint.z)
			if h_var is float or h_var is int:
				var h := float(h_var)
				if is_finite(h):
					base_y = h
	# Probe active 3D StaticBody3D surfaces (plinths, stairs, courtyard platforms, thresholds) from knee/waist height
	# so NPCs NEVER snap up onto low `2.2 m` covered gallery roofs, doorway lintels, or overhead aqueducts!
	if is_inside_tree() and get_world_3d() != null:
		var sp := get_world_3d().direct_space_state
		if mode == "oidong" and stream != null:
			var probe_ref_y := pos_hint.y if (not snap_to_ground or (is_finite(gh_oid) and pos_hint.y > gh_oid + 0.35 and pos_hint.y < gh_oid + 14.0)) else base_y
			if is_finite(prev_y):
				probe_ref_y = minf(probe_ref_y, prev_y + 0.72)
			var top_g := stream.to_global(stream.local(pos_hint.x, probe_ref_y + 0.72, pos_hint.z))
			var bot_y := minf(probe_ref_y - 6.50, (gh_oid - 2.0) if is_finite(gh_oid) else (probe_ref_y - 6.50))
			var bot_g := stream.to_global(stream.local(pos_hint.x, bot_y, pos_hint.z))
			var q := PhysicsRayQueryParameters3D.create(top_g, bot_g)
			q.exclude = _talk_hitbox_rids
			q.hit_back_faces = false
			var hit := sp.intersect_ray(q)
			if not hit.is_empty() and (hit["normal"] as Vector3).y > 0.52:
				var lp_hit := stream.to_local(hit["position"] as Vector3)
				var hit_ry := float(stream.region(lp_hit)[1])
				if is_finite(hit_ry):
					return hit_ry
			elif is_finite(gh_oid):
				return gh_oid
		elif mode == "skywatch":
			var top_sw := Vector3(pos_hint.x, base_y + 1.15, pos_hint.z)
			var bot_sw := Vector3(pos_hint.x, base_y - 4.20, pos_hint.z)
			var q_sw := PhysicsRayQueryParameters3D.create(top_sw, bot_sw)
			q_sw.exclude = _talk_hitbox_rids
			q_sw.hit_back_faces = false
			var hit_sw := sp.intersect_ray(q_sw)
			if not hit_sw.is_empty() and (hit_sw["normal"] as Vector3).y > 0.50:
				return (hit_sw["position"] as Vector3).y
	return base_y


## an outlaw leader's own idle (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.2): the tier's outfit names it as
## `signature_clip` (godot_native_garments/outlaw_signature_clips.py); "" for every other figure
static func signature_clip(e: Dictionary) -> String:
	_ensure_peoples()
	var outs: Variant = (_peoples_by_id.get(String(e.get("people", "")), {}) as Dictionary).get("outfits")
	if not outs is Dictionary:
		return ""
	var od := outs as Dictionary
	var sx := String(e.get("body", "mpfb_male")).trim_prefix("mpfb_")
	var tid := String(e.get("tier", ""))
	var o: Variant = (od.get(sx, {}) as Dictionary).get(tid) if od.get(sx) is Dictionary else null
	if not (o is Dictionary) and sx == "giant" and od.get("male") is Dictionary:
		o = (od["male"] as Dictionary).get(tid)
	return String((o as Dictionary).get("signature_clip", "")) if o is Dictionary else ""


static func resolve_tier_body(people_id: String, tier_id: String, fallback_body: String = "mpfb_male") -> String:
	if tier_id == "":
		return fallback_body
	_ensure_peoples()
	var outs: Variant = (_peoples_by_id.get(people_id, {}) as Dictionary).get("outfits")
	if not (outs is Dictionary):
		return fallback_body
	var od := outs as Dictionary
	var fb_sx := fallback_body.trim_prefix("mpfb_")
	if od.get(fb_sx) is Dictionary and (od[fb_sx] as Dictionary).get(tier_id) is Dictionary:
		var o_fb: Dictionary = (od[fb_sx] as Dictionary)[tier_id]
		return String(o_fb.get("body", fallback_body))
	for sx in ["giant", "male", "female"]:
		if od.get(sx) is Dictionary and (od[sx] as Dictionary).get(tier_id) is Dictionary:
			var o_sx: Dictionary = (od[sx] as Dictionary)[tier_id]
			return String(o_sx.get("body", "mpfb_" + sx))
	return fallback_body


func _pick_idle_clip(e: Dictionary, wp: Dictionary) -> String:
	e["activity"] = ""
	var clip := String(wp.get("clip", ""))
	var act := String(wp.get("act", e.get("role_act", "idle")))
	# a leader standing idle plays their own idle, not the crowd's
	if clip == "" and act.to_lower() == "idle":
		clip = signature_clip(e)
	if clip == "" and not ACT_POOLS.has(act):
		e["activity"] = act.to_upper()
		return _pick_activity_clip(e, wp)
	_hold_for_activity(e, null)
	if clip != "":
		return clip
	var pool: Array = ACT_POOLS[act]
	var idx := int(abs(int(e["seed"]) * 13 + int(_sim_clock_sec * 0.25))) % pool.size()
	return String(pool[idx])


## The clip of e["activity"] for a person at this waypoint, its props put in their hands. The table's overrides count as in
## KChar.activity: the waypoint's "furniture", then its "trade" and "role" (or the spec's trade and tier), then the people.
## One clip for as long as they stay: it goes by the person and the stop, never by the clock, which would change it, and the prop
## with it, at every dwell; at their next stop the same person may do another of the activity's clips. Of the nearest override's
## clips they take one that can be done on open ground (a chair's is sat on the ground there: KCharGround.of_chair); failing that one
## that is done standing at a piece (a smith hammers, with no anvil there); never one that sits or lies on a piece that is not there,
## and never a walk, which would tread the ground where they stand. With none of those they look to the next override, and at last
## (a patrol, a herder: all their clips are walks) stand as the table's idle do, the props still in hand. A sleeper's hands are empty
## unless the table says otherwise
func _pick_activity_clip(e: Dictionary, wp: Dictionary) -> String:
	var furniture := String(wp.get("furniture", ""))
	var at := KChar.activity_layers(_activities_table, String(e["activity"]), {
		"people": String(e.get("people", "")),
		"role": String(wp.get("role", e.get("tier", ""))),
		"trade": String(wp.get("trade", e.get("trade", ""))),
		"furniture": furniture,
	})
	var clip := _fitting_clip(e, at, furniture)
	var prop: Variant = _activity_prop(at)
	if e.get("fig") != null and e["fig"].has_method("hold_for"):
		# (a drink or a food goes to the hand the clip lifts, whichever the table names; a sip or a bite it names none for has the clip's own)
		var lifted: Dictionary = e["fig"].call("hold_for", clip, prop if prop is Dictionary else {})
		if prop is Dictionary or not lifted.is_empty():
			prop = lifted
	_hold_for_activity(e, {} if prop == null and clip.begins_with("sleep") else prop)
	return clip


## the props of the nearest override that names any, null when none does ({}: the table's null, work done with empty hands)
static func _activity_prop(at: Dictionary) -> Variant:
	for lay: Dictionary in at["layers"]:
		if lay.has("prop"):
			return lay["prop"] if lay["prop"] is Dictionary else {}
	return null


## the files of the props that these "doing"s would put in this crowd's hands, those in the checkout, each once
func _props_of(doings: Array) -> Array:
	var out := {}
	var asked := {}
	for e: Dictionary in npcs:
		var who: Array = [e["people"], e["tier"], e["trade"]]
		if asked.has(who):
			continue
		asked[who] = true
		for d: Dictionary in doings:
			var act := String(d.get("act", "idle"))
			if ACT_POOLS.has(act):
				continue
			var prop: Variant = _activity_prop(KChar.activity_layers(_activities_table, act.to_upper(), {"people": String(e["people"]),
				"role": String(d.get("role", e["tier"])), "trade": String(d.get("trade", e["trade"])), "furniture": String(d.get("furniture", ""))}))
			for side: String in ["R", "L"]:
				var id: Variant = (prop as Dictionary).get(side) if prop is Dictionary else null
				if _prop_here(id):
					out["%s/pieces/props/%s.glb" % [CHAR_DIR, String(id)]] = true
	return out.keys()


static func _prop_here(id: Variant) -> bool:
	return id != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [CHAR_DIR, String(id)])


static func _fitting_clip(e: Dictionary, at: Dictionary, furniture: String) -> String:
	var player: AnimationPlayer = e["fig"].get("player") as AnimationPlayer if e.get("fig") != null else null
	var sd := KChar.KRand.hash_ints(int(e.get("seed", 1)), [int(e.get("wp_idx", 0))])
	var loaded := String(e.get("carry_hand", ""))
	var on_seat := KSeats.kind_of(furniture) == "seat"
	var idle: bool = String(at["act"]) == "IDLE"
	var layers: Array = at["layers"]
	for i in layers.size():
		var listed: Array = (layers[i] as Dictionary).get("clips", [])
		if idle:
			listed = listed.filter(func(c: String) -> bool: return not STANCES.has(c))
		var its_own: bool = i == 0 and bool(at["by_furniture"])      # (the furniture's own clips are done at it)
		for most: int in ([2] if its_own else [0, 1]):
			var fit := []
			for c: String in listed:
				if on_seat and not its_own and KCharGround.sits(c):
					c = "ual_sit"                # (nobody sits on the ground where a bench stands)
				elif not its_own and _clip_need(c, furniture) == 2:
					c = KCharGround.of_chair(c)
				if c != "" and _clip_need(c, furniture) <= most and (player == null or player.has_animation(c)) and not (_clip_places.get(c, {}).get("hands", []) as Array).has(loaded):
					fit.append(c)
			if not fit.is_empty():
				return KChar.act_pick(fit, String(at["act"]), sd)
	return "idle" if idle else _fitting_clip(e, KChar.activity_layers(_activities_table, "IDLE"), "")


## What a clip asks of the place it is played at: 0 open ground, 1 a piece to stand at (an anvil, a bench), 2 a piece to sit or lie
## on, 3 that the figure is moved along (a walk). clips.json names the pieces it was keyed at, 0 at one that the furniture is (one seat
## does for another: a chair's clip on a bench)
static func _clip_need(clip: String, furniture: String = "") -> int:
	if _clip_places.is_empty():
		for c: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/clips.json"))["clips"]:
			var place := {"need": 0, "pieces": [], "hands": []}
			if c.has("two_hands") or (c.get("fist", []) as Array).size() == 2:      # (both at a tool or a rope)
				place["hands"] = ["R", "L"]
			elif c.has("face"):                                                     # (one goes to the mouth)
				place["hands"] = [c["face"]["hand"]]
			for s: Dictionary in c.get("scene", []):
				if float(s["at"][1]) >= 0.0:         # (below: a sleeper's bed, sunk so that its top is the ground)
					place["pieces"].append(String(s["key"]))
					place["need"] = maxi(place["need"], 2 if absf(float(s["at"][2])) < 0.3 else 1)
			_clip_places[String(c["key"])] = place
		for c: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/mpfb_male/skeleton.json"))["clips"]:
			var place: Dictionary = _clip_places.get_or_add(String(c["name"]), {"need": 0, "pieces": []})
			var v = c.get("root_speed")              # (m/s, on the clips cut from a walk)
			if WALKS.has(c["name"]) or (v is Array and Vector2(v[0], v[2]).length() >= 0.5):
				_clip_places[String(c["name"])] = {"need": 3, "pieces": []}
			elif String(c.get("group", "")) == "move":       # (a crouch, a jump)
				place["need"] = maxi(place["need"], 1)
		for c: String in SEAT_CLIPS:
			_clip_places[c] = {"need": 2, "pieces": ["seat"]}
		for c: String in NOT_STANDING_FREE:
			_clip_places[c] = {"need": 2, "pieces": []}
		for c: String in ARMS_UP:
			_clip_places.get_or_add(c, {"need": 0, "pieces": []})["hands"] = ["R", "L"]
		for c: String in KCharGround.FLOOR:     # (they do what a chair's clip does, with the same hands)
			_clip_places[c] = {"need": 0, "pieces": [], "hands": (_clip_places.get(KCharGround.FLOOR[c]["from"], {}) as Dictionary).get("hands", [])}
	var pl: Dictionary = _clip_places.get(clip, {})
	for key: String in pl.get("pieces", []):
		if furniture != "" and (key == furniture or key.ends_with("_" + furniture) or (KSeats.kind_of(furniture) == "seat" and KSeats.kind_of(key) == "seat")):
			return 0
	return int(pl.get("need", 0))


## An activity's props in a person's hands: {} empties them, null (it says nothing of them) leaves them their own hold. That is
## kept while the activity's props are out, and given back after it, or when none of the props' files is in this checkout. Beside
## a load (carry_props) all this is for the other hand alone
static func _hold_for_activity(e: Dictionary, prop: Variant) -> void:
	var fig = e.get("fig")
	if fig == null or not fig.has_method("hold"):
		return
	if String(e.get("carry_hand", "")) != "":
		var other := "R" if String(e["carry_hand"]) == "L" else "L"
		var its: Variant = (e["carry_base"] as Dictionary).get(other)
		if prop is Dictionary and ((prop as Dictionary).is_empty() or _prop_here((prop as Dictionary).get(other))):
			its = (prop as Dictionary).get(other)
		fig.call("hold", {String(e["carry_hand"]): e["carry_shown"], other: its})
		return
	var here := false
	if prop is Dictionary:
		here = (prop as Dictionary).is_empty() or _prop_here((prop as Dictionary).get("R")) or _prop_here((prop as Dictionary).get("L"))
	if not here:
		if e.has("own_hold"):
			fig.call("hold", e["own_hold"])
			e.erase("own_hold")
			e["last_hold_sig"] = ""
		return
	if not e.has("own_hold"):
		e["own_hold"] = _held_now(fig)
	if (prop as Dictionary).is_empty():
		fig.call("hold", {})
		e["last_hold_sig"] = ""
	else:
		_equip_valid_hold(fig, prop, e)


## a figure's hold as hold() takes it (a second pair of arms has hands too)
static func _held_now(fig: Variant) -> Dictionary:
	var out := {}
	var cur = fig.get("held")
	if cur is Dictionary:
		for side: String in cur:
			if cur[side] != null and (side != "both" or bool(cur[side])):
				out[side] = cur[side]
	return out


## carry_props: the figure holds e["carry"] (a prop id; "" or absent: empty-handed) in the hand its record names, its own
## hold kept in the other hand; on clearing it gets back the hold it had before it took the load. Only a change is acted on
static func _sync_carry(e: Dictionary, fig: Variant) -> void:
	var want_id := String(e.get("carry", ""))
	if want_id == String(e.get("carry_shown", "")) or fig == null or not fig.has_method("hold"):
		return
	if want_id != "" and not _prop_here(want_id):
		want_id = ""                            # (a prop that is not in this checkout: the hands stay as they are)
	if not e.has("carry_base"):
		e["carry_base"] = _held_now(fig)
	var hold_d: Dictionary = (e["carry_base"] as Dictionary).duplicate()
	e["carry_hand"] = ""
	if want_id != "":
		var rec_v = (fig.get("props") as Dictionary).get(want_id, {}) if fig.get("props") is Dictionary else {}
		var hand := String((rec_v as Dictionary).get("hand", "L")) if rec_v is Dictionary else "L"
		if hand != "R":
			hand = "L"
		hold_d[hand] = want_id
		hold_d.erase("both")                    # (a two-handed spear is shifted to one hand while the other carries)
		e["carry_hand"] = hand
	fig.call("hold", hold_d)
	e["carry_shown"] = String(e.get("carry", ""))
	e["last_hold_sig"] = ""
	if want_id == "":
		e.erase("carry_base")


static func _equip_valid_hold(fig: Variant, hold_spec: Dictionary, entry: Dictionary = {}) -> void:
	if fig == null or not fig.has_method("hold") or hold_spec.is_empty():
		return
	var clean_hold := {}
	for side in ["R", "L"]:
		var pid = hold_spec.get(side)
		if pid != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [CHAR_DIR, String(pid)]):
			clean_hold[side] = pid
	if hold_spec.has("both"):
		clean_hold["both"] = bool(hold_spec["both"])
	elif clean_hold.get("R") != null and clean_hold.get("L") == null and String(clean_hold["R"]).contains("spear"):
		clean_hold["both"] = true
	if clean_hold.is_empty():
		return
	var sig := JSON.stringify(clean_hold)
	if not entry.is_empty() and String(entry.get("last_hold_sig", "")) == sig:
		return
	if not entry.is_empty():
		entry["last_hold_sig"] = sig
	fig.call("hold", clean_hold)


func _apply_waypoint_handoff(e: Dictionary, wp: Dictionary) -> void:
	var fig = e.get("fig")
	if fig == null:
		return
	if bool(wp.get("pickup_slots", false)) and fig.has_method("reset_prop_slots"):
		var p_side := String(wp.get("slot_side", "R"))
		fig.call("reset_prop_slots", p_side)
	if wp.has("deposit_slot") and fig.has_method("detach_prop_slot"):
		var d_side := String(wp.get("slot_side", "R"))
		var d_slot := String(wp["deposit_slot"])
		var item_id := String(fig.call("detach_prop_slot", d_side, d_slot))
		if item_id != "":
			var anchor: Node3D = wp.get("deposit_anchor", null) as Node3D
			if anchor == null:
				if _deposited_props_root == null:
					_deposited_props_root = Node3D.new()
					_deposited_props_root.name = "DepositedProps"
					add_child(_deposited_props_root)
				anchor = Node3D.new()
				var dp: Vector3 = wp.get("deposit_pos", wp.get("pos", Vector3.ZERO))
				anchor.position = stream.local(dp.x, dp.y, dp.z) if (mode == "oidong" and stream != null) else dp
				_deposited_props_root.add_child(anchor)
			var spawned: Node3D = preload("res://krator/item_catalog.gd").shared().instantiate_item_prop(item_id, 1.0)
			if anchor.get_child_count() >= 6:
				anchor.get_child(0).free()
			anchor.add_child(spawned)


class HeroGlbFigure extends Node3D:
	var skeleton: Skeleton3D = null
	var _head: int = -1
	var player: AnimationPlayer = null
	var cloth: bool = false
	var portrait_head_lift: float = 0.065
	const MIX := 0.22                    # seconds one clip takes to give way to the next,
	var _mixes: float = 0.0              # what is left of them,
	var _legs: Array = []                # and the legs that are kept out of the floor meanwhile (KCharOwnClips)

	static func make_from_glb(glb_path: String, body_scale: float = 1.045) -> HeroGlbFigure:
		var h := HeroGlbFigure.new()
		h.name = "HeroGlbFigure"
		var sc := KCharFigure._scene(glb_path)
		sc.scale = Vector3.ONE * body_scale
		h.add_child(sc)

		var sks := sc.find_children("*", "Skeleton3D", true, false)
		if not sks.is_empty():
			h.skeleton = sks[0] as Skeleton3D
			for bi in h.skeleton.get_bone_count():
				var bn := h.skeleton.get_bone_name(bi)
				if bn == "Head" or bn.ends_with("_Head") or bn.ends_with(":Head"):
					h._head = bi
					break

		for mi_node in sc.find_children("*", "MeshInstance3D", true, false):
			var mi := mi_node as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
			for si in mi.mesh.get_surface_count():
				var m0 := mi.mesh.surface_get_material(si)
				if m0 is StandardMaterial3D:
					var sm := (m0 as StandardMaterial3D).duplicate() as StandardMaterial3D
					sm.cull_mode = BaseMaterial3D.CULL_DISABLED
					sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					mi.set_surface_override_material(si, sm)

		var aps := sc.find_children("*", "AnimationPlayer", true, false)
		if not aps.is_empty():
			h.player = aps[0] as AnimationPlayer
			h.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			for lb_name in h.player.get_animation_library_list():
				var lb := h.player.get_animation_library(lb_name)
				for an_name in lb.get_animation_list():
					var anim := lb.get_animation(an_name)
					if anim != null:
						anim.loop_mode = Animation.LOOP_LINEAR
			if h.skeleton != null:
				KCharOwnClips.put_right(h.player, h.skeleton)
				h._legs = KCharOwnClips.legs_of(h.skeleton)

		h.set_process(false)
		return h

	## as KCharFigure's: begun `from` seconds in, the one before fading out in `fade` seconds (CUT: at once)
	func play(clip_name: String, from := 0.0, fade := MIX) -> void:
		if player == null or not player.has_animation(clip_name):
			return
		if player.current_animation != clip_name or not player.is_playing():
			_mixes = maxf(fade, 0.0) if player.is_playing() else 0.0
			player.play_section(clip_name, fposmod(from, maxf(player.get_animation(clip_name).length, 0.001)), -1.0, maxf(fade, 0.0))
			player.reset_section()           # (it loops through its beginning)

	func _process(dt: float) -> void:
		if player != null:
			player.advance(dt)
			if _mixes > 0.0:
				_mixes -= dt
				KCharOwnClips.out_of_floor(skeleton, _legs)

	func step_crowd_lod(dt: float, _near_ik: bool = true) -> void:
		_process(dt)

	## how fast the clip it is in goes over the ground at its plain pace, metres a second, measured once (KCharStride)
	var _own := {}
	func own_pace() -> float:
		var clip := String(player.current_animation)
		if not _own.has(clip):
			_own[clip] = KCharStride.of_rig(skeleton, player.get_animation(clip)) * (global_transform.affine_inverse() * skeleton.global_transform).basis.get_scale().z if clip != "" and skeleton != null else 0.0
		return _own[clip]


# ---- one clip into another ----

## somebody `e` put into `clip`. -> whether he is to be stepped by the frame's time now, like anyone else. One that was `seen` in
## another clip is: he goes from that into this one through the whole of its fade (_put_in), which a step of _ahead() seconds took
## most of, or all, in one frame. Any other has had that long step here, and the clip's own pose by it, its cloth settled: it has
## just been built (no T-pose), or nobody has seen the pose it was in. `full`: near enough for its every pass. `active`: an
## activity's (_begin_clip)
static func change_clip(e: Dictionary, clip: String, seen := true, full := false, active := false) -> bool:
	var p: AnimationPlayer = e["fig"].player
	if seen and p != null and p.is_animation_active():
		_put_in(e, clip, NAN, _ahead(e), active)
		return true
	_put_in(e, clip, KCharFigure.CUT, 0.0, active)
	_long_step(e["fig"], _ahead(e), full)
	e["way"] = Vector2.ZERO                    # (it has not come any way in that time: step_person)
	return false


## his figure in `clip` from now on, begun `ahead` seconds in: people who change together are not to move in step. `fade`: the
## seconds that takes; NAN: as many as his hips need for the way (nobody gets up, or goes down on his knees, faster than people do);
## KCharFigure.CUT: none, for nobody saw what he did before. `low`: sat down on the ground. From one gait into another he goes on in the
## middle of his stride (KCharStride.change), and who goes round, or sets off, step by step begins with the step he takes first
## (KCharTurn.starts)
static func _put_in(e: Dictionary, clip: String, fade: float, ahead: float, active := false, low := false) -> void:
	var fig: Variant = e["fig"]
	var goes := bool(e.get("moving", false))
	var res := _resolve_anim(fig, clip, goes)
	var turn: KCharTurn = e.get("turn")
	var goes_on: bool = goes and not low and fade != KCharFigure.CUT and fig is KCharFigure and fig._clip in KCharStride.GAITS and res in KCharStride.GAITS
	if goes_on:
		_legs_of(e).change(res)
	else:
		var from := turn.starts(res) if turn != null else NAN
		if is_nan(from):                             # (down on a seat, or up from it: from the start, where the feet are as they were)
			from = 0.0 if KSeats.THEN.has(res) else _moment(e, fig, res, active) + ahead
		if low:
			(fig as KCharFigure).sit_down(res, maxf(fade, 0.0), from)
		elif not is_nan(fade) or not fig is KCharFigure:
			fig.play(res, from, HeroGlbFigure.MIX if is_nan(fade) else fade)
		else:
			var kfig := fig as KCharFigure
			var speed := BENDS if KCharLaden.bends(res) or KCharLaden.bends(kfig._clip) else RISES
			var secs := KCharFigure.POSTURE_FADE
			for k in 2:                              # (to where they are in that clip by then: many a work has him go down on his knees by itself)
				secs = clampf(absf(kfig.hips_in(res, from + secs) - kfig.hips_now()) / speed, KCharFigure.POSTURE_FADE, RISES_IN)
			fig.play(res, from, secs)
	e["own"] = -1.0
	if turn != null:
		turn.changed(goes_on, 0.0 if is_nan(fade) else fade)
	_begin_clip(e, fig, clip, res, active)


static func _long_step(fig: Variant, dt: float, full: bool) -> void:
	fig.cloth = full
	if full:
		fig._process(dt)
	else:
		fig.step_crowd_lod(dt, true)


static func _ahead(e: Dictionary) -> float:
	return 0.05 + fmod(float(e["seed"]) * 0.037, 0.35)


## whether a figure about to be shown at `to` has been in sight there till now: not one built since the last step
func _seen(e: Dictionary, to: Vector3) -> bool:
	return int(e["born"]) < _steps and seen_at(e["actor"], to)


## (nor hidden, nor someone else's a moment ago, who stood elsewhere: a pool's figure goes from one person to the next within
## a frame)
static func seen_at(actor: Node3D, to: Vector3) -> bool:
	return actor.visible and actor.position.distance_squared_to(to) < 4.0


## the clip his figure has for the one asked for; and if it has none, one for somebody who `goes`, or who stands
static func _resolve_anim(fig: Variant, clip_name: String, goes := true) -> String:
	var p: AnimationPlayer = fig.get("player") as AnimationPlayer if "player" in fig else null
	if p != null:
		if p.has_animation(clip_name):
			return clip_name
		if fig is HeroGlbFigure:
			match clip_name:
				"ual_talk":
					if p.has_animation("idle_2"):
						return "idle_2"
				"talk_open":
					if p.has_animation("idle_3"):
						return "idle_3"
				"agree", "nod":
					if p.has_animation("idle_4"):
						return "idle_4"
				"ual_arms_folded", "idle_3", "idle_5", "idle_6":
					if p.has_animation("idle"):
						return "idle"
		for fb in ["walk", "ual_talk", "idle", "idle_2"] if goes else ["idle", "ual_talk", "idle_2"]:
			if p.has_animation(fb):
				return fb
	return "idle"


# ---------------------------------------------------------------------------
# Fast Cached KCharFigure Spawner (Zero-Lag Shared Kit + AnimationLibrary)
# ---------------------------------------------------------------------------

const KWorkers := preload("res://krator/kworkers.gd")
const KCharNativeKits = preload("res://krator/character/kchar_native_kits.gd")
const KCharGround = preload("res://krator/character/kchar_ground.gd")
const KSeats = preload("res://krator/kseats.gd")
const KCharFar = preload("res://krator/character/kchar_far.gd")
const KCharMid = preload("res://krator/character/kchar_mid.gd")
const KCharOwnClips = preload("res://krator/character/kchar_own_clips.gd")
const KCharLaden = preload("res://krator/character/kchar_laden.gd")
const KCharStand = preload("res://krator/character/kchar_stand.gd")
const KCharPosture = preload("res://krator/character/kchar_posture.gd")
const KCharStride = preload("res://krator/character/kchar_stride.gd")
const KCharTurn = preload("res://krator/character/kchar_turn.gd")
const KCharLoad = preload("res://krator/character/kchar_load.gd")
const GOES_AT := 1.4                        # metres a second: how fast somebody is taken to go until he has been seen to
const BRISK := 1.5                          # past this it is the clock that is hurried on,
const RACES := 8.0                          # and no clip plays faster than so many times its pace
const RISES := 0.5                          # metres a second: how fast somebody comes up from his knees or a seat, and goes down on them,
const RISES_IN := 0.9                       # and the seconds it takes him at the most;
const BENDS := 0.8                          # and how fast he bends his knees for a load, and comes up with it
const RESTS := 0.3                          # seconds in one place after which somebody is taken to stand there, not to wait for his next move
const SIT_FROM_M := 0.5                     # as near to the spot in front of a seat as a figure that has walked up to it was last drawn;
const COMES_S := 4.0                        # seconds it has to come to stand there, its back to the seat: after that it sits down as it is,
const STANDS_BY := "ual_talk"               # (and what it stands there in: KSeats.DOWN_CLIP begins with the feet where they are in this one)
const GOES_ON_WITH := ["ual_talk", "talk_open", "argue", "ual_arms_folded", "stretch"]   # (and every idle) what one goes back to after a thing done once
const SIT_TURN_S := 0.35                    # and is turned round in so many as it does

static func _ensure_peoples() -> void:
	_shared_mx.lock()
	_read_peoples()
	_shared_mx.unlock()


static func _read_peoples() -> void:
	if _activities_table.is_empty():
		var apath := CHAR_DIR + "/activities.json"
		if FileAccess.file_exists(apath):
			var aj = JSON.parse_string(FileAccess.get_file_as_string(apath))
			if aj is Dictionary:
				_activities_table = aj
	if not _peoples_by_id.is_empty():
		return
	var ppath := CHAR_DIR + "/peoples.json"
	if FileAccess.file_exists(ppath):
		var pj = JSON.parse_string(FileAccess.get_file_as_string(ppath))
		if pj is Dictionary:
			for p in pj.get("peoples", []):
				if p is Dictionary and p.has("id"):
					_peoples_by_id[String(p["id"])] = p
	KCharNativeKits.merge_peoples_map(CHAR_DIR, _peoples_by_id)


static func _get_body_template(body_id: String) -> Dictionary:
	_shared_mx.lock()
	var have: Variant = _body_templates.get(body_id)
	_shared_mx.unlock()
	if have != null:
		return have
	var tpl := _read_body_template(body_id)
	KChar.items_in(tpl["kit"], "hair")       # (its wardrobe's index, made before anyone shares it)
	_shared_mx.lock()
	if not _body_templates.has(body_id):
		_body_templates[body_id] = tpl
	tpl = _body_templates[body_id]
	_shared_mx.unlock()
	return tpl


## what the people of `specs` will need, read and built ahead: each body, and every piece they wear (KCharFigure's crowd cache).
## For a worker, before the crowd is added: the pieces of Erehwon City's sixty held the main thread 2.6 s and their two bodies 5 s
## (2026-12-28). A piece not made here is made when its figure is, as before. Headless makes nothing (the dummy renderer takes no
## lock: krator/kworkers.gd), unless `force` (a test, with nothing else running)
static func prewarm(specs: Array, force := false) -> void:
	if not has_character_pieces() or (DisplayServer.get_name() == "headless" and not force):
		return
	_ensure_peoples()
	var done := {}
	for i in specs.size():
		if KWorkers.hurried() and not force:
			return
		var spec: Dictionary = specs[i]
		if spec.has("hero_glb") or str(spec.get("tier", "")) == "phil":
			continue
		var tpl := _get_body_template(_body_of(spec, i))
		var kit: Dictionary = tpl["kit"]
		var rec := _record_of(spec, i, kit)
		var kid := KChar.crowd_child(tpl["skel"], kit, rec) if String(kit.get("style", "")) == "mpfb" else {}
		for part: Dictionary in KChar.parts(rec, kit):
			var glb := "%s/pieces/%s.glb" % [CHAR_DIR, part["key"]]
			var gk := glb if kid.is_empty() else ("%s|y%d" % [glb, int(kid["step"])])
			if not done.has(gk) and not (KWorkers.hurried() and not force):
				done[gk] = true
				if kid.is_empty():
					KCharFigure._build(glb, true)
				else:
					KCharFigure._build_child(glb, kid, KChar.child_targets(kit))


## the body and the record of spec number `n` of a crowd, as _instantiate_npc dresses it
static func _body_of(spec: Dictionary, n: int) -> String:
	return resolve_tier_body(String(spec.get("people", "jimjam")), String(spec.get("tier", "")), String(spec.get("body", BODIES[n % 2])))


static func _record_of(spec: Dictionary, n: int, kit: Dictionary) -> Dictionary:
	var sd := int(spec.get("seed", 100 + n * 37))
	var people_id := String(spec.get("people", "jimjam"))
	var rec: Dictionary
	# a spec with an age under grown (KChar.ADULT) is a child of its people (KChar.child, CHILDREN.md); its tier is ignored
	if spec.get("age") != null and float(spec["age"]) < KChar.ADULT:
		rec = build_child_record(sd, kit, people_id, float(spec["age"]))
	else:
		rec = build_cultural_record(sd, kit, people_id, String(spec.get("tier", "")), spec.get("region", null))
	if spec.has("years") and spec.get("age") == null:          # one person's own (krator/sim/town/kperson.gd): his height, his years in face and hair
		rec["scale"] = float(rec.get("scale", 1.0) if rec.get("scale") != null else 1.0) * float(spec.get("tall", 1.0))
		var yr := float(spec["years"])
		if not (rec.get("morph") is Dictionary):
			rec["morph"] = {}
		(rec["morph"] as Dictionary)["age"] = snappedf(clampf(remap(yr, 20.0, 82.0, KChar.AGE[0], KChar.AGE[1]), KChar.AGE[0], KChar.AGE[1]), 0.01)
		if yr > 45.0 and rec.get("hair_color") != null:
			rec["hair_color"] = KChar._mix(String(rec["hair_color"]), "#b8b4ae", clampf((yr - 45.0) / 25.0, 0.0, 1.0) * (0.6 + 0.4 * fmod(float(sd) * 0.137, 1.0)))
	_prune_unbaked_kit_pieces(kit, CHAR_DIR, rec)
	return rec


static func _read_body_template(body_id: String) -> Dictionary:
	var skel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/skeleton.json" % [CHAR_DIR, body_id]))
	var kit: Dictionary = KCharNativeKits.merge_kit(CHAR_DIR, body_id, JSON.parse_string(FileAccess.get_file_as_string("%s/%s/kit.json" % [CHAR_DIR, body_id])))

	var props_map := {}
	if FileAccess.file_exists(CHAR_DIR + "/props.json"):
		for p in JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/props.json"))["props"]:
			props_map[p["id"]] = p
	KCharNativeKits.merge_props_map(CHAR_DIR, props_map)

	var clip_data_map := {}
	var faces_map := {}
	var all_faces_map := {}
	var look_map := {}
	if FileAccess.file_exists(CHAR_DIR + "/clips.json"):
		var cj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/clips.json"))
		for c in cj.get("clips", []):
			clip_data_map[c["key"]] = c
		KCharFigure.clip_pack_data(CHAR_DIR, clip_data_map)
		KCharLaden.records(clip_data_map)
		KCharStand.records(clip_data_map, clip_data_map)
		all_faces_map = cj.get("faces", {})
		faces_map = all_faces_map.get(kit.get("body", ""), all_faces_map.get("mpfb_male", {}))
		look_map = cj.get("look", {})

	var fur_map := {}
	if FileAccess.file_exists(CHAR_DIR + "/fur.json"):
		fur_map = JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/fur.json"))

	var morph0 := KChar.morph_joints(skel, kit, KChar.morph_weights({}, kit))

	var tpl := {
		"skel": skel,
		"kit": kit,
		"props": props_map,
		"clip_data": clip_data_map,
		"faces": faces_map,
		"all_faces": all_faces_map,
		"look": look_map,
		"fur": fur_map,
		"morph0": morph0,
	}.merged(KCharPosture.of_body(CHAR_DIR, kit.get("body", ""), clip_data_map))
	return tpl


static func create_cached_figure(body_id: String) -> KCharFigure:
	var tpl := _get_body_template(body_id)
	var fig := KCharFigure.new()
	fig.crowd_lite = true
	fig._shadow_casting = false
	fig.set_process(false)
	fig.dir = CHAR_DIR
	fig.body = body_id
	fig.skel = tpl["skel"]
	fig.kit = tpl["kit"]
	fig.skeleton = Skeleton3D.new()
	fig.skeleton.name = "Skeleton3D"
	fig.add_child(fig.skeleton)
	var J: Array = fig.skel["joints"]
	for i in J.size():
		fig.skeleton.add_bone(J[i]["name"])
	for i in J.size():
		fig.skeleton.set_bone_parent(i, int(J[i]["parent"]))
		fig.skeleton.set_bone_rest(i, Transform3D(Basis(KChar._q(J[i]["r"])), KChar._v(J[i]["t"])))
	fig.skeleton.reset_bone_poses()
	fig._hips = fig.skeleton.find_bone("Hips")
	fig._head = fig.skeleton.find_bone("Head")
	fig.player = AnimationPlayer.new()
	fig.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	fig.add_child(fig.player)
	fig.size = float(fig.kit.get("scale", 1.0))
	fig.cadence = 1.0 / sqrt(fig.size)
	fig.skeleton.scale = Vector3.ONE * fig.size
	fig.player.add_animation_library("", fig.clip_library(tpl["clip_data"]))
	fig.morph = (tpl["morph0"] as Dictionary).duplicate(true)
	fig._low_setup()
	fig.props = tpl["props"]
	fig.clip_data = tpl["clip_data"]
	fig.faces = tpl["faces"]
	fig.all_faces = tpl["all_faces"]
	fig.look = tpl["look"]
	fig.fur = tpl["fur"]
	fig.posture = tpl["posture"]
	fig.posture_frame = tpl["posture_frame"]
	fig.posture_clip_frames = tpl["posture_clip_frames"]
	fig.posture_clips = tpl["posture_clips"]
	fig.set_process(false)
	return fig


## a child of a people (KChar.child): age in years (< 0: drawn from the people's children block, 3 to 12)
static func build_child_record(seed_val: int, kit: Dictionary, people_id: String, age := -1.0) -> Dictionary:
	_ensure_peoples()
	var people: Dictionary = _peoples_by_id.get(people_id, {})
	return KChar.child(seed_val, kit, people if not people.is_empty() else null, age)


## a child's record, or a child's entry in `npcs` (their age, in years; a grown one's has none)
static func is_child(of: Dictionary) -> bool:
	return of.get("age") != null and float(of["age"]) < KChar.ADULT


static func build_cultural_record(seed_val: int, kit: Dictionary, people_id: String, tier_override: String = "", region_override: Variant = null) -> Dictionary:
	_ensure_peoples()
	var people: Dictionary = _peoples_by_id.get(people_id, {})
	var reg_arg: Variant = null
	if region_override is Array and not (region_override as Array).is_empty():
		reg_arg = region_override
	elif region_override is String and String(region_override) != "":
		reg_arg = String(region_override)
	var body_id := String(kit.get("body", "mpfb_male"))
	var sex := body_id.trim_prefix("mpfb_")
	var outfits_all: Dictionary = people.get("outfits", {}) if people.get("outfits") is Dictionary else {}
	var outfits_sex: Dictionary = outfits_all.get(sex, {}) if outfits_all.get(sex) is Dictionary else {}
	if sex == "giant" and tier_override != "" and not outfits_sex.has(tier_override) and outfits_all.get("male") is Dictionary:
		if (outfits_all["male"] as Dictionary).has(tier_override):
			outfits_sex = outfits_all["male"]
	var outfit: Dictionary = outfits_sex.get(tier_override, {}) if (tier_override != "" and outfits_sex.get(tier_override) is Dictionary) else {}
	var has_incarnations: bool = outfit.get("incarnation_seeds") is Array and not (outfit["incarnation_seeds"] as Array).is_empty()
	var is_fixed_leader: bool = (not outfit.is_empty()) and (not has_incarnations) and (
		bool(outfit.get("fixed_face", false))
		or outfit.has("face_seed")
		or outfit.has("hero_face")
		or tier_override.begins_with("hero_")
		or tier_override.begins_with("boss_")
		or tier_override.begins_with("hl_")
		or tier_override.begins_with("herolite_")
		or (outfit.get("ancestry") is Dictionary and outfit.get("morph") is Dictionary)
	)
	var draw_seed := seed_val
	if is_fixed_leader:
		draw_seed = int(outfit["face_seed"]) if outfit.has("face_seed") else KChar.act_salt("%s:%s:%s" % [people_id, tier_override, sex])
	# an outlaw band's tier bodied from its home people (`body_from`, KChar.home_people) or a fixed leader: drawn as that tier
	# alone, so the body comes from the home people too and not from whichever tier the draw would have picked
	var draw_people: Dictionary = people
	if not outfit.is_empty() and (outfit.get("body_from") != null or is_fixed_leader):
		draw_people = people.duplicate(false)
		draw_people["tiers"] = [[tier_override, 1.0]]
	var rec := KChar.stranger(draw_seed, kit, draw_people if not draw_people.is_empty() else null, 0.48, reg_arg)

	if not outfit.is_empty():
		rec["tier"] = tier_override
		for slot in ["head", "torso", "gloves", "legs", "feet", "back", "implant"]:
			var want = outfit.get(slot)
			var valid := false
			if want != null:
				for it in KChar.items_of(kit, want, slot):
					if KChar.fits(it, rec, kit):
						valid = true
						break
			rec["armour"][slot] = want if valid else null
		if is_fixed_leader:
			if not outfit.has("hair") and not KChar.replaces_head(rec, kit):
				var style_src: Dictionary = people
				if outfit.get("body_from") != null:
					var hp_st := KChar.home_people(outfit["body_from"], KChar.KRand.Stream.new(draw_seed))
					if not hp_st.is_empty():
						style_src = hp_st
				var st_map: Dictionary = style_src.get("styles", {}) if style_src.get("styles") is Dictionary else {}
				var st_list: Variant = st_map.get(sex)
				if not (st_list is Array) and sex == "giant":
					st_list = st_map.get("male")
				if st_list is Array and not (st_list as Array).is_empty():
					var valid_hairs: Array = []
					for st_id_v: Variant in (st_list as Array):
						var st_id := String(st_id_v)
						for it_h in KChar.items_of(kit, st_id, "hair"):
							if KChar.fits(it_h, rec, kit):
								valid_hairs.append(st_id)
								break
					if not valid_hairs.is_empty():
						rec["hair"] = valid_hairs[posmod(draw_seed, valid_hairs.size())]
			if outfit.get("skin") is Array and not (outfit["skin"] as Array).is_empty():
				rec["skin"] = String((outfit["skin"] as Array)[0])
			elif outfit.get("skin") is String and String(outfit["skin"]) != "":
				rec["skin"] = String(outfit["skin"])
			if outfit.get("hair_colors") is Array and not (outfit["hair_colors"] as Array).is_empty():
				rec["hair_color"] = String((outfit["hair_colors"] as Array)[0])
			elif outfit.get("hair_color") is String and String(outfit["hair_color"]) != "":
				rec["hair_color"] = String(outfit["hair_color"])
			if outfit.get("eye_colors") is Array and not (outfit["eye_colors"] as Array).is_empty():
				rec["eye_color"] = String((outfit["eye_colors"] as Array)[0])
			elif outfit.get("eyes") is Array and not (outfit["eyes"] as Array).is_empty():
				rec["eye_color"] = String((outfit["eyes"] as Array)[0])
			elif outfit.get("eye_color") is String and String(outfit["eye_color"]) != "":
				rec["eye_color"] = String(outfit["eye_color"])
			if outfit.get("ancestry") is Dictionary:
				var anc := {}
				var o_anc: Dictionary = outfit["ancestry"]
				for ak_v: Variant in o_anc.keys():
					var av: Variant = o_anc[ak_v]
					if av is Array and (av as Array).size() >= 2:
						anc[String(ak_v)] = 0.5 * (float((av as Array)[0]) + float((av as Array)[1]))
					elif av is float or av is int:
						anc[String(ak_v)] = float(av)
				rec["ancestry"] = anc
			if outfit.has("skin_metallic"):
				rec["skin_metallic"] = float(outfit["skin_metallic"])
			if outfit.get("morph") is Dictionary:
				var m_fixed := {
					"age": 0.0,
					"muscle": 0.0,
					"weight": 0.0,
					"height": 0.0,
					"proportions": 0.0,
					"cupsize": 0.0,
					"firmness": 0.0,
				}
				var o_morph: Dictionary = outfit["morph"]
				for mk_v: Variant in o_morph.keys():
					var mk := "proportions" if String(mk_v) == "proportion" else String(mk_v)
					var mv_raw: Variant = o_morph[mk_v]
					if mv_raw is Array and (mv_raw as Array).size() >= 2:
						m_fixed[mk] = 0.5 * (float((mv_raw as Array)[0]) + float((mv_raw as Array)[1]))
					elif mv_raw is float or mv_raw is int:
						m_fixed[mk] = float(mv_raw)
				rec["morph"] = m_fixed
		if outfit.has("beard"):
			rec["beard"] = outfit.get("beard")
		if outfit.has("hair"):
			rec["hair"] = outfit.get("hair")
		if outfit.get("hold") is Dictionary:
			rec["hold"] = (outfit["hold"] as Dictionary).duplicate(true)

	# Ensure natural variety in height, build, and age across the crowd (never overriding a fixed leader's face/body)
	if not (rec.get("morph") is Dictionary):
		rec["morph"] = {}
	var mv: Dictionary = rec["morph"]
	if not is_fixed_leader:
		if not mv.has("height"):
			mv["height"] = snappedf(-0.32 + 0.68 * fmod(absf(sin(float(seed_val) * 12.9898)) * 43758.5453, 1.0), 0.01)
		if not mv.has("weight"):
			mv["weight"] = snappedf(-0.26 + 0.54 * fmod(absf(sin(float(seed_val + 17) * 78.233)) * 24634.6345, 1.0), 0.01)
	if tier_override == "lu_tze_melon_monk":
		mv["age"] = 0.68
		mv["height"] = -0.18
		rec["hair"] = null
		rec["beard"] = null
	elif tier_override == "phil":
		rec["ancestry"] = null
		rec["morph"] = {}
		rec["armour"]["head"] = null
		rec["hair"] = "hair_ea_03_long_parted_flowing_waves"
		rec["beard"] = "Goatee"
		rec["hair_color"] = "#221813"
		rec["skin"] = "#d4a382"
		rec["eye_color"] = "#4c5a4f"

	# Monastic orders shave or trim beards cleanly unless elder
	if people_id == "historians" or tier_override in ["visiting_monk_scholar", "skywatch_visiting_scholar", "novice", "monk", "chronomonk"]:
		if float(mv.get("age", 0.0)) < 0.45:
			rec["beard"] = null
	# Avoid rare legacy beard pieces lacking morph targets; keep clean verified beards
	if (sex == "male" or sex == "giant") and rec.get("beard") != null:
		var bid := String(rec["beard"])
		if bid.begins_with("beard_s") or (not (is_fixed_leader and outfit.has("beard")) and not FileAccess.file_exists("%s/pieces/%s/%s.gshapes.bin" % [CHAR_DIR, body_id, bid])):
			rec["beard"] = null

	return rec


## the far mesh in place of a figure's own meshes past far_mesh_dist (back at 92 % of it, so a figure on the line does not flicker)
func _far_swap(e: Dictionary, fig: Variant, cam_dist: float, near_forced: bool) -> void:
	var is_far: bool = bool(e.get("far_on", false))
	var want: bool = not near_forced and cam_dist > far_mesh_dist * (0.92 if is_far else 1.0)
	if want == is_far:
		return
	if want:
		var far := e.get("far_mesh") as MeshInstance3D
		if far == null:
			if bool(e.get("far_none", false)) or not (fig is KCharFigure) or float(_far_spent_us) / 1000.0 >= far_build_ms:
				return
			var t0 := Time.get_ticks_usec()
			far = KCharFar.build(fig)
			_far_spent_us += Time.get_ticks_usec() - t0
			if far == null:
				e["far_none"] = true
				return
			e["far_mesh"] = far
		var hid: Array = []
		var live: Dictionary = fig.get("_live")
		for id: String in live:
			var mi := live[id] as MeshInstance3D
			if mi != null and mi.visible:
				mi.visible = false
				# off the skeleton too: a hidden mesh still takes every pose (its skin's two hundred binds, each update)
				mi.skeleton = NodePath("")
				hid.append(mi)
		e["far_hid"] = hid
		far.visible = true
		_own_phase(e, 0.2)
	else:
		_far_unshare(e)
		for mi_v: Variant in (e.get("far_hid", []) as Array):
			if is_instance_valid(mi_v):
				(mi_v as MeshInstance3D).skeleton = NodePath("..")
				(mi_v as MeshInstance3D).visible = true
		(e["far_mesh"] as MeshInstance3D).visible = false
	e["far_on"] = want


## the shared pose for a far figure's clip, or {} when it keeps its own (a clip that plays once, a figure holding a prop on
## its own hands, a far mesh with a bind past the body's own joints). Crowd figures of one body are one skeleton (crowd_lite
## takes no morph) and so are its children of one year (KChar.crowd_child: only their scale differs, which is their own
## figure's), so one posed copy serves them all; a figure's phase of the clip is a hash of its seed
func _far_pose(e: Dictionary, fig: Variant, clip: String, low := false) -> Dictionary:
	if not (fig is KCharFigure):
		return {}
	var far := e.get("far_mesh") as MeshInstance3D
	if far == null:
		return {}
	var base_n: int = (fig.skel["joints"] as Array).size()
	if int(far.get_meta("max_bone", 1 << 20)) >= base_n or fig.held["R"] != null or fig.held["L"] != null or not fig.climbs.is_empty():
		return {}
	var key := "%s|%s%s|%d" % [String(fig.body) + ("~y%d" % fig.crowd_year if fig.crowd_year > 0 else ""), clip, "~low" if low else "", posmod(int(e["seed"]), FAR_PHASES)]
	if _far_poses.has(key):
		return _far_poses[key]
	var res := _resolve_anim(fig, clip, bool(e.get("moving", false)))
	var src: AnimationPlayer = fig.player
	var pose := {}
	if src.has_animation(res) and src.get_animation(res).loop_mode != Animation.LOOP_NONE:
		var holder := Node3D.new()
		holder.name = key.validate_node_name()
		var sk := Skeleton3D.new()
		sk.name = "Skeleton3D"
		holder.add_child(sk)
		var own: Skeleton3D = fig.skeleton
		for i in base_n:
			sk.add_bone(own.get_bone_name(i))
		for i in base_n:
			sk.set_bone_parent(i, own.get_bone_parent(i))
			sk.set_bone_rest(i, own.get_bone_rest(i))
		sk.reset_bone_poses()
		var hips: int = fig._hips
		for i in base_n:
			if i != hips:
				sk.set_bone_pose_position(i, fig.morph["t"][i])
		var pl := AnimationPlayer.new()
		pl.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		holder.add_child(pl)
		pl.add_animation_library("", src.get_animation_library(""))
		add_child(holder)
		holder.visible = false
		pl.play(res)
		pl.seek(float(posmod(int(e["seed"]), FAR_PHASES)) / float(FAR_PHASES) * src.get_animation(res).length, true)
		pose = {"key": key, "holder": holder, "sk": sk, "player": pl, "hips": hips, "rest": KChar._v(fig.skel["joints"][hips]["t"]),
			"d": fig.morph["d"][hips], "used": _far_frame, "hips_k": fig.hips_scale(res), "pace": fig.cadence if fig.crowd_year > 0 else 1.0,
			"seat": (fig as KCharFigure).ground_seat(res) if low else null, "lift": fig.skeleton.position.y,
			"rate": -1.0, "own": _own_pace(e, fig) / fig.cadence, "poise": fig.poise_on(sk, res), "treads": fig._treads(res)}
	_far_poses[key] = pose
	return pose


func _far_unshare(e: Dictionary) -> void:
	if String(e.get("far_pose_key", "")) == "":
		return
	e["far_pose_key"] = ""
	e["far_pose_clip"] = ""
	var fm := e.get("far_mesh") as MeshInstance3D
	if fm != null:
		fm.skeleton = NodePath("..")
		fm.position.y = 0.0
	e["pose_acc"] = 1.0          # its own pose is stale: taken again on its next look
	e["way"] = Vector2(0.0, -INF)              # (how far he went meanwhile was not counted)


# somebody's poses begun at a time of their own, so that those of a crowd who are posed only so often (every `most` seconds) are spread over
# the frames. That is not the time since the last pose, so the ground covered until the next one says nothing of the speed
static func _own_phase(e: Dictionary, most: float) -> void:
	e["pose_acc"] = fmod(float(e["seed"]) * 0.6180339887, 1.0) * most
	e["way"] = Vector2(0.0, -INF)


## the shared poses in use moved on (once a frame, whatever the number of figures on each)
func _far_poses_step(dt: float) -> void:
	for key: String in _far_poses:
		var pose: Dictionary = _far_poses[key]
		if pose.is_empty() or int(pose["used"]) < _far_frame - 3:
			continue
		var sk: Skeleton3D = pose["sk"]
		var hips := int(pose["hips"])
		var rest: Vector3 = pose["rest"]
		sk.set_bone_pose_position(hips, rest)
		(pose["player"] as AnimationPlayer).advance(dt * (float(pose["rate"]) if float(pose["rate"]) >= 0.0 else float(pose["pace"])))
		# (a child's hips move by its legs and its clips run quicker, as on its own skeleton: KCharFigure hips_scale, cadence)
		sk.set_bone_pose_position(hips, rest + (sk.get_bone_pose_position(hips) - rest) * float(pose["hips_k"]) + (pose["d"] as Vector3))
		if pose["poise"] != null:
			var poise: KCharPosture = pose["poise"]
			poise.stand(poise.hold(pose["treads"]))
		if pose["seat"] != null:
			pose["seat"].put_on(sk, hips, 1.0)
			pose["seat"].put_legs(sk, hips)


## every spawned figure's far mesh built now (a host's loading screen, a test), not spread over the frames they are first wanted in
func build_far_meshes() -> int:
	var n := 0
	for e: Dictionary in npcs:
		var fig: Variant = e.get("fig")
		if e.get("far_mesh") == null and not bool(e.get("far_none", false)) and fig is KCharFigure:
			var far := KCharFar.build(fig)
			if far == null:
				e["far_none"] = true
			else:
				e["far_mesh"] = far
				n += 1
	return n


func _spawn_next_batch(max_count: int) -> void:
	if not has_character_pieces():
		_spawn_cursor = spawn_specs.size()
		return
	var spawned := 0
	while _spawn_cursor < spawn_specs.size() and spawned < max_count:
		var spec: Dictionary = spawn_specs[_spawn_cursor]
		_spawn_cursor += 1
		_instantiate_npc(spec)
		spawned += 1


## whether this checkout can draw this child: the body, and what it wears on trunk and legs, each with the shape it has at
## the age (the pieces are not in git)
static func _child_here(kfig: KCharFigure, rec: Dictionary) -> bool:
	var glbs := ["%s/pieces/%s/base.glb" % [kfig.dir, kfig.body]]
	for sl: String in ["torso", "legs"]:
		var it: Variant = KChar.item(rec, kfig.kit, sl)
		if not it is Dictionary:
			if sl == "torso" and (rec["armour"] as Dictionary).get("torso") == null:
				continue                    # (his people's own outfit for a boy is a kilt and nothing over it: Voth's, the Chichani's)
			return false
		glbs.append("%s/%s" % [kfig.dir, (it as Dictionary)["glb"]])
	var knots: Array = kfig.kit.get("morph", {}).get("child", [])
	return not knots.is_empty() and glbs.all(func(g: String) -> bool: return KCharFigure.has_shape(g, int(knots[0][1])))


## the pieces a record names that this checkout has not got (they are git-ignored) taken off it; a child's needs its shapes file
## too, or it would hang on the child at a grown body's size. True when a top or a bottom went
static func _prune_unbaked_pieces(kfig: KCharFigure, rec: Dictionary) -> bool:
	return _prune_unbaked_kit_pieces(kfig.kit, kfig.dir, rec)


static func _prune_unbaked_kit_pieces(kit: Dictionary, base_dir: String, rec: Dictionary) -> bool:
	var child := not KChar.youth(rec, kit).is_empty()
	var bared := false
	for sl: String in KChar.SLOTS:
		var it: Variant = KChar.item(rec, kit, sl)
		if it is Dictionary:
			var glb_rel: String = String((it as Dictionary).get("glb", ""))
			var glb := "%s/%s" % [base_dir, glb_rel]
			if glb_rel != "" and not (FileAccess.file_exists(glb) and (not child or FileAccess.file_exists(glb.trim_suffix(".glb") + ".gshapes.bin"))):
				if sl == "hair" or sl == "beard":
					rec[sl] = null
				elif rec.get("armour") is Dictionary:
					(rec["armour"] as Dictionary)[sl] = null
					bared = bared or sl == "torso" or sl == "legs"
	if rec.get("mods") is Array and not (rec["mods"] as Array).is_empty():
		var bad_mods := {}
		for m_v: Variant in KChar.mods(rec, kit):
			if m_v is Dictionary:
				var m_glb: String = String((m_v as Dictionary).get("glb", ""))
				if m_glb != "" and not FileAccess.file_exists("%s/%s" % [base_dir, m_glb]):
					bad_mods[String((m_v as Dictionary).get("id", ""))] = true
		if not bad_mods.is_empty():
			var kept: Array = []
			for mid: Variant in (rec["mods"] as Array):
				if not bad_mods.has(String(mid)):
					kept.append(mid)
			rec["mods"] = kept
	return bared


func _instantiate_npc(spec: Dictionary) -> Dictionary:
	var sd := int(spec.get("seed", 100 + npcs.size() * 37))
	var people_id := String(spec.get("people", "jimjam"))
	var tier_id := String(spec.get("tier", ""))
	var body_id := _body_of(spec, npcs.size())

	var holder := Node3D.new()
	holder.name = String(spec.get("id", "NPC_%02d" % npcs.size())).validate_node_name()
	add_child(holder)

	var hero_glb := String(spec.get("hero_glb", ""))
	if hero_glb == "" and tier_id == "phil":
		hero_glb = CHAR_DIR + "/heroes/phil.glb"

	var fig = null
	var rec: Dictionary = {}
	var tall := 1.0          # a child's height over a grown body's
	if hero_glb != "" and FileAccess.file_exists(hero_glb):
		fig = HeroGlbFigure.make_from_glb(hero_glb, float(spec.get("hero_scale", 1.045)))
		holder.add_child(fig)
		fig.set_process(false)
	else:
		var kfig := create_cached_figure(body_id)
		if light_layers != 1:
			kfig.render_layers = light_layers
		holder.add_child(kfig)
		kfig.set_process(false)
		# a spec with an age under grown (KChar.ADULT) is a child of its people (KChar.child, CHILDREN.md); its tier is ignored
		var child := is_child(spec)
		if child:
			rec = build_child_record(sd, kfig.kit, people_id, float(spec["age"]))
			# no child is drawn undressed or misshapen: where the pieces for one are missing a grown figure of the tier stands in
			if not _child_here(kfig, rec):
				children_left_out += 1
				child = false
				rec = build_cultural_record(sd, kfig.kit, people_id, tier_id, spec.get("region", null))
		else:
			rec = build_cultural_record(sd, kfig.kit, people_id, tier_id, spec.get("region", null))
		if spec.get("dye2") is Dictionary:         # (the host's own colours for an outfit many of its people are in: KCharFigure._garment)
			rec["dye2"] = spec["dye2"]
		var bared := _prune_unbaked_pieces(kfig, rec)
		kfig.apply(rec)
		kfig.set_process(false)
		if child:
			tall = kfig.stature()
			if bared:          # a child is drawn dressed or not at all
				kfig.visible = false
				push_warning("KratorSimCrowd: the child %s is not drawn: this checkout has not got its clothes" % holder.name)
		fig = kfig

	# Equip optional cultural hand prop (book, scroll, lantern, cup, spear, etc.)
	var hold_spec: Dictionary = {}
	if spec.get("hold") is Dictionary:
		hold_spec = (spec["hold"] as Dictionary).duplicate(true)
	elif rec.get("hold") is Dictionary and bool(spec.get("allow_outfit_weapons", false)):
		hold_spec = (rec["hold"] as Dictionary).duplicate(true)
	if not hold_spec.is_empty() and fig.has_method("hold"):
		var clean_hold := {}
		for side in ["R", "L"]:
			var pid = hold_spec.get(side)
			if pid != null and FileAccess.file_exists("%s/pieces/props/%s.glb" % [CHAR_DIR, String(pid)]):
				clean_hold[side] = pid
		if hold_spec.has("both"):
			clean_hold["both"] = bool(hold_spec["both"])
		elif clean_hold.get("R") != null and clean_hold.get("L") == null and String(clean_hold["R"]).contains("spear"):
			clean_hold["both"] = true
		if not clean_hold.is_empty():
			fig.call("hold", clean_hold)

	# Expose inspector metadata so hovering NPCs in Skywatch / Oidong Inspector shows rich cultural tags
	var p_label := String(_peoples_by_id.get(people_id, {}).get("name", people_id))
	var t_labels: Dictionary = _peoples_by_id.get(people_id, {}).get("tier_labels", {})
	var role_title := String(spec.get("label", t_labels.get(tier_id, tier_id.capitalize())))
	holder.set_meta("krator_piece_record", {
		"id": holder.name,
		"name": role_title,
		"key": tier_id if tier_id != "" else people_id,
		"family": p_label,
		"culture": people_id,
	})

	var d_meta := _lookup_dialogue_spec(holder.name)
	var talk_base_arr: Array = spec.get("talk_lines", d_meta.get("lines", [])) as Array
	var talk_variants: Dictionary = {}
	for sk_v: String in ["day", "midday", "night"]:
		var k_spec: String = "talk_lines_" + sk_v
		if spec.get(k_spec) is Array and not (spec[k_spec] as Array).is_empty():
			talk_variants[sk_v] = spec[k_spec]
		elif d_meta.get(sk_v) is Array and not (d_meta[sk_v] as Array).is_empty():
			talk_variants[sk_v] = d_meta[sk_v]
	var talk_name_s := String(spec.get("talk_name", d_meta.get("talk_name", "")))
	var combat_preset_s := String(spec.get("combat_preset", d_meta.get("combat_preset", "")))

	var schedules: Dictionary = spec["schedules"]
	var init_sched := _select_schedule_key(spec, current_hour)
	if not schedules.has(init_sched):
		init_sched = String(schedules.keys()[0])

	var init_talk_lines: Array = talk_variants.get(init_sched, talk_variants.get("day", talk_base_arr)) as Array
	if init_talk_lines.is_empty():
		init_talk_lines = talk_base_arr

	if mode == "skywatch" or not init_talk_lines.is_empty() or not talk_variants.is_empty():
		var hit_sb := StaticBody3D.new()
		hit_sb.name = "TalkHitbox"
		hit_sb.set_meta("krator_talk_npc", holder.name)
		hit_sb.set_meta("krator_piece_record", holder.get_meta("krator_piece_record"))
		var hit_cs := CollisionShape3D.new()
		var hit_cap := CapsuleShape3D.new()
		hit_cap.radius = 0.34
		hit_cap.height = 1.84 * tall
		hit_cs.shape = hit_cap
		hit_cs.position = Vector3(0.0, 0.92 * tall, 0.0)
		hit_sb.add_child(hit_cs)
		holder.add_child(hit_sb)
		_talk_hitbox_rids.append(hit_sb.get_rid())

	var tier_label_s := String(t_labels.get(tier_id, tier_id.replace("_", " ").capitalize()))
	var talk_role_s := String(spec.get("talk_role", spec.get("role", d_meta.get("talk_role", role_title))))
	var entry := {
		"id": holder.name,
		"label": role_title,
		"tier_label": "%s %s" % [p_label, tier_label_s] if p_label != "" else tier_label_s,
		"people": people_id,
		"tier": tier_id,
		"body": body_id,
		"seed": sd,
		"age": rec.get("age"),
		"actor": holder,
		"fig": fig,
		"priority": bool(spec.get("priority", false)),
		"exact_start": bool(spec.get("exact_start", false)),
		"talk_name": talk_name_s if talk_name_s != "" else role_title,
		"talk_role": talk_role_s,
		"talk_base_lines": talk_base_arr,
		"talk_variants": talk_variants,
		"talk_lines": init_talk_lines,
		"combat_preset": combat_preset_s,
		"talking": false,
		"talk_step_idx": 0,
		"talk_face_yaw": 0.0,
		"schedule_kind": String(spec.get("schedule_kind", "citadel")),
		"role_act": String(spec.get("role_act", "idle")),
		"trade": String(spec.get("trade", "")),
		"activity": "",
		"doing": {},
		"doing_shown": {},
		"doing_clip": "",
		"schedules": schedules,
		"active_sched": init_sched,
		"wp_idx": 0,
		"world_pos": Vector3.ZERO,
		"reg_pos": Vector3.ZERO,
		"yaw": 0.0,
		"moving": false,
		"dwell": 1.0,
		"walk_speed": float(spec.get("walk_speed", 1.24 + 0.28 * fmod(float(sd) * 0.137, 1.0))),
		"cadence_jitter": 0.92 + 0.16 * fmod(float(sd) * 0.271, 1.0),
		"idle_clip": "idle",
		"playing_clip": "",
		"again": 0.0,
		"pose_acc": fmod(float(sd) * 0.07, MID_POSE_INTERVAL),
		"born": _steps + 1,          # the step it is first seen in
	}
	_snap_npc_to_route(entry, schedules[init_sched])
	if String(entry["role_act"]) == "idle" and String(entry["activity"]) == "" and signature_clip(entry) != "":
		entry["idle_clip"] = signature_clip(entry)

	# Settle initial pose immediately so character NEVER renders a single frame in T-pose!
	var c0 := "walk" if bool(entry["moving"]) else KCharStand.of(String(entry["idle_clip"]), fig.player)
	change_clip(entry, c0, false, false, not bool(entry["moving"]) and String(entry["activity"]) != "")
	fig.cloth = false
	fig._process(0.12 + fmod(float(sd) * 0.09, 0.55))

	var p_init: Vector3 = entry["reg_pos"] if mode == "oidong" else entry["world_pos"]
	holder.position = stream.local(p_init.x, p_init.y, p_init.z) if (mode == "oidong" and stream != null) else p_init
	holder.rotation.y = float(entry["yaw"])

	npcs.append(entry)
	return entry


# ---------------------------------------------------------------------------
# 4-Bearer Xanadu Palanquin Party Formation (`res://data/vehicles/xanadu_palanquin.glb`)
# ---------------------------------------------------------------------------

func spawn_palanquin_party(route_pts: Array, noble_spec: Dictionary = {}) -> Dictionary:
	_ensure_peoples()
	var pal_path := "res://data/vehicles/xanadu_palanquin.glb"
	var root := Node3D.new()
	root.name = String(noble_spec.get("id", "XanaduPalanquin_%02d" % palanquin_parties.size())).validate_node_name()
	add_child(root)

	var pal_node: Node3D = null
	var pal_anim: AnimationPlayer = null
	var grip_offsets := {
		"FL": Vector3(-0.46, 0.0, 1.45),
		"FR": Vector3(0.46, 0.0, 1.45),
		"RL": Vector3(-0.46, 0.0, -1.45),
		"RR": Vector3(0.46, 0.0, -1.45),
	}
	if FileAccess.file_exists(pal_path):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(ProjectSettings.globalize_path(pal_path), st) == OK:
			pal_node = doc.generate_scene(st) as Node3D
	if pal_node != null:
		root.add_child(pal_node)
		var aps := pal_node.find_children("*", "AnimationPlayer", true, false)
		if not aps.is_empty():
			pal_anim = aps[0] as AnimationPlayer
			pal_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			for lb_name in pal_anim.get_animation_library_list():
				var lb := pal_anim.get_animation_library(lb_name)
				for an_name in lb.get_animation_list():
					var anim := lb.get_animation(an_name)
					if anim != null:
						anim.loop_mode = Animation.LOOP_LINEAR
			if pal_anim.has_animation("carry_sway"):
				pal_anim.play("carry_sway")
				pal_anim.advance(0.0)
		for gk: String in ["FL", "FR", "RL", "RR"]:
			var gn := pal_node.find_child("BearerGrip_" + gk, true, false) as Node3D
			if gn != null:
				var lp := gn.position
				var cur_p: Node = gn.get_parent()
				while cur_p != null and cur_p != pal_node:
					if cur_p is Node3D:
						lp = (cur_p as Node3D).transform * lp
					cur_p = cur_p.get_parent()
				grip_offsets[gk] = Vector3(lp.x, 0.0, lp.z)

	var porters: Array = []
	var base_seed := int(noble_spec.get("seed", 7700 + palanquin_parties.size() * 41))
	var porter_people := String(noble_spec.get("porter_people", "xanadu"))
	var porter_tier := String(noble_spec.get("porter_tier", ""))
	if has_character_pieces():
		var idx_g := 0
		for gk: String in ["FL", "FR", "RL", "RR"]:
			var pfig := create_cached_figure("mpfb_male")
			pfig.name = "Porter_" + gk
			pfig.position = grip_offsets[gk]
			root.add_child(pfig)
			var prec := build_cultural_record(base_seed + idx_g * 13, pfig.kit, porter_people, porter_tier)
			pfig.apply(prec)
			var init_c := _resolve_anim(pfig, "walk_carry")
			pfig.play(init_c)
			pfig.cloth = false
			pfig.step_crowd_lod(0.1 * float(idx_g + 1))
			porters.append({"key": gk, "fig": pfig, "actor": root, "playing_clip": init_c, "seed": idx_g})
			idx_g += 1

		if bool(noble_spec.get("spawn_rider", true)):
			var nbody := String(noble_spec.get("body", "mpfb_female" if (base_seed % 2 == 1) else "mpfb_male"))
			var nfig := create_cached_figure(nbody)
			nfig.name = "NobleRider"
			nfig.position = Vector3(0.0, float(noble_spec.get("seat_y", 0.52)), 0.0)
			root.add_child(nfig)
			var nrec := build_cultural_record(base_seed + 99, nfig.kit, String(noble_spec.get("people", "xanadu")), String(noble_spec.get("tier", "vizier")))
			nfig.apply(nrec)
			var sc := _resolve_anim(nfig, "sit")
			nfig.play(sc)
			nfig.cloth = false
			nfig.step_crowd_lod(0.15)
			porters.append({"key": "RIDER", "fig": nfig, "actor": root, "playing_clip": sc, "seed": 4, "rider": true})

	var pts: Array[Vector3] = []
	for p_v in route_pts:
		if p_v is Vector3:
			pts.append(p_v)
	if pts.is_empty():
		pts.append(Vector3.ZERO)

	var p0: Vector3 = pts[0]
	var party := {
		"id": root.name,
		"root": root,
		"pal_node": pal_node,
		"pal_anim": pal_anim,
		"porters": porters,
		"route": pts,
		"wp_idx": 1 if pts.size() >= 2 else 0,
		"world_pos": p0,
		"reg_pos": p0,
		"yaw": 0.0,
		"speed": float(noble_spec.get("speed", 1.15)),
		"moving": pts.size() >= 2,
	}
	root.position = stream.local(p0.x, p0.y, p0.z) if (mode == "oidong" and stream != null) else p0
	palanquin_parties.append(party)
	return party


func _step_palanquin_parties(dt: float, cam_pos: Vector3) -> void:
	for pp: Dictionary in palanquin_parties:
		var root_n := pp.get("root") as Node3D
		if root_n == null:
			continue
		var pts: Array = pp.get("route", [])
		var pos: Vector3 = pp["reg_pos"] if mode == "oidong" else pp["world_pos"]
		var moving := pts.size() >= 2
		if moving and dt > 0.0:
			var idx := clampi(int(pp["wp_idx"]), 0, pts.size() - 1)
			var tgt: Vector3 = pts[idx]
			var to_t := Vector3(tgt.x - pos.x, 0.0, tgt.z - pos.z)
			var dist := to_t.length()
			var step_l := float(pp["speed"]) * dt
			if dist <= maxf(0.20, step_l):
				pos.x = tgt.x
				pos.z = tgt.z
				pp["wp_idx"] = (idx + 1) % pts.size()
			else:
				var dir_xz := to_t / dist
				pos.x += dir_xz.x * step_l
				pos.z += dir_xz.z * step_l
				pp["yaw"] = lerp_angle(float(pp["yaw"]), atan2(dir_xz.x, dir_xz.z), clampf(dt * 5.0, 0.0, 1.0))
			pos = _sanitize_oidong_pos(pos)
			pos.y = _resolve_elevation(pos, true, pos.y)
			if mode == "oidong":
				pp["reg_pos"] = pos
			else:
				pp["world_pos"] = pos

		var cam_d := pos.distance_to(cam_pos)
		if cam_d >= CULL_DIST:
			root_n.visible = false
			continue
		root_n.visible = true
		var to: Vector3 = stream.local(pos.x, pos.y, pos.z) if (mode == "oidong" and stream != null) else pos
		root_n.rotation.y = float(pp["yaw"])
		var went := _way(root_n, to)
		root_n.position = to
		var pa := pp.get("pal_anim") as AnimationPlayer
		if pa != null and moving:
			pa.advance(dt)
		for pe: Dictionary in pp.get("porters", []):
			var pfig = pe.get("fig")
			if pfig == null:
				continue
			var is_rider := bool(pe.get("rider", false))
			pe["moving"] = moving and not is_rider
			var want_c := "sit" if is_rider else (gait_of(pe, "walk_carry") if moving else "idle")
			if String(pe["playing_clip"]) != want_c:
				change_clip(pe, want_c)
			if not is_rider:
				pe["way"] = went
			step_person(pe, dt, false)


# ---------------------------------------------------------------------------
# Host Scene Auto-Discovery (`skywatch.gd` & `walk.gd`)
# ---------------------------------------------------------------------------

func _find_host_controller() -> Node:
	var n: Node = get_parent()
	while n != null:
		if ("sky" in n and "clock_rate" in n) or ("minute" in n and "rate" in n):
			return n
		n = n.get_parent()
	return get_tree().current_scene if get_tree() != null else null


func _read_host_hour(host: Node) -> float:
	if host == null:
		return current_hour
	if "sky" in host and host.get("sky") != null:
		var sk: Object = host.get("sky")
		if "hour" in sk:
			return float(sk.get("hour"))
	if "minute" in host:
		return fposmod(float(host.get("minute")) / 60.0, 24.0)
	var atm := get_node_or_null("/root/Atmos")
	if atm != null and "hour" in atm:
		return float(atm.get("hour"))
	return current_hour


func _read_host_rate(host: Node) -> float:
	if host == null:
		return current_rate
	if "clock_rate" in host:
		return float(host.get("clock_rate"))
	if "rate" in host:
		return float(host.get("rate"))
	return current_rate


func _read_cam_pos(host: Node) -> Vector3:
	if mode == "oidong":
		if host != null and "W" in host and host.get("W") != null:
			var w_node: Object = host.get("W")
			if w_node.has_method("cam_region"):
				return w_node.call("cam_region") as Vector3
		if get_viewport() != null and get_viewport().get_camera_3d() != null and stream != null:
			var c3 := get_viewport().get_camera_3d()
			var r_arr := stream.region(stream.to_local(c3.global_position))
			return Vector3(float(r_arr[0]), float(r_arr[1]), float(r_arr[2]))
		return LS_AT
	if get_viewport() != null and get_viewport().get_camera_3d() != null:
		return get_viewport().get_camera_3d().global_position
	if host != null and "cam" in host and host.get("cam") is Camera3D:
		return (host.get("cam") as Camera3D).global_position
	return Vector3.ZERO


# ---------------------------------------------------------------------------
# Waypoint Helper Builders
# ---------------------------------------------------------------------------

## a waypoint. act: an activity of activities.json ("EAT", "idle") or one of ACT_POOLS' words; "" for the spec's own "role_act", which
## is "idle" unless it says otherwise. A clip named here comes before either. A caller may add "furniture" (what they are at there:
## "anvil", "bench", "well"), "trade" and "role", the keys of the table's overrides
static func _wp(pos: Vector3, dwell: float = 4.5, act: String = "", snap_ground: bool = false, look_at_v: Variant = null, clip: String = "") -> Dictionary:
	var d := {
		"pos": pos,
		"dwell": dwell,
		"snap_ground": snap_ground,
	}
	if act != "":
		d["act"] = act
	if look_at_v is Vector3:
		d["look_at"] = look_at_v
	if clip != "":
		d["clip"] = clip
	return d


static func _ls_reg(lx: float, ly: float, lz: float) -> Vector3:
	var c := cos(LS_RY)
	var s := sin(LS_RY)
	return Vector3(
		LS_AT.x + lx * c + lz * s,
		LS_AT.y + ly,
		LS_AT.z - lx * s + lz * c
	)


# ---------------------------------------------------------------------------
# 1. SKYWATCH CULTURAL CROWD SCHEDULE DEFINITIONS (15 Citadel + 17 Caravan Town)
# ---------------------------------------------------------------------------

static func _build_skywatch_specs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hearth_center := Vector3(0.0, 5.2, 91.0)
	var lunar_tel := Vector3(44.5, 29.2, -14.0)
	var app_tel := Vector3(51.5, 29.2, 22.0)
	var giant_sky := Vector3(95.0, 62.0, -35.0)

	# --- Priority Named Interactive NPCs (`[E]` or Double-Click) ---
	var phil_sw_wp := [_wp(Vector3(2.2, 4.64, 95.8), 9999.0, "idle", false, Vector3(-2.6, 4.66, 102.5), "idle_11")]
	out.append({
		"id": "sw_phil_spawn",
		"label": "Phil · Izani Corsair",
		"talk_name": "Phil",
		"people": "izani",
		"tier": "phil",
		"body": "mpfb_male",
		"seed": 4001,
		"priority": true,
		"exact_start": true,
		"role_act": "idle_11",
		"schedule_kind": "citadel",
		"talk_lines": [
			"I don't put much trust in astrology, except  when Four-Day and Thirteen is full, I always seem to meet shady dames... None of these priests here mentioned THAT in their almanac...",
		],
		"schedules": {
			"night": phil_sw_wp,
			"day": phil_sw_wp,
		},
	})

	# Ambro — Jamṭōkku High Astronomer-Priest (performs priestly duties across the Mesa Priory by day; greets travelers by the Sacred Hearth on special astrological nights!)
	var priest_summit_wp := [_wp(Vector3(-1.85, 4.64, 99.85), 9999.0, "observe", false, Vector3(-2.6, 4.66, 102.5), "idle_5")]
	out.append({
		"id": "sw_priest_summit",
		"label": "Ambro · Astronomer-Priest",
		"talk_name": "Ambro",
		"people": "jimjam",
		"tier": "astronomer_priest",
		"body": "mpfb_male",
		"seed": 4002,
		"priority": true,
		"exact_start": true,
		"hold": {"R": "scroll"},
		"role_act": "observe",
		"schedule_kind": "citadel",
		"talk_lines": [
			"Peace of the Six Spheres upon you, traveler! I am Ambro, Astronomer-Priest of Skywatch.",
		],
		"schedules": {
			"night": priest_summit_wp,
			"day": priest_summit_wp,
		},
	})

	# Chai Barista behind the polished marble & brass samovar counter inside `sw_chai_tavern` (`Transform3D(Basis(UP, PI*0.5), (-26.5, 2.8, 214.0)) * (-4.76, 0.63, -7.20)`)
	var chai_barista_wp := [_wp(Vector3(-33.70, 3.43, 218.76), 9999.0, "market", false, Vector3(-33.70, 3.43, 215.50), "idle")]
	out.append({
		"id": "sw_chai_barista",
		"label": "Ustad Chotu · Chai-Wallah",
		"talk_name": "Ustad Chotu · Chai-Wallah",
		"people": "jimjam",
		"tier": "cempu_townsfolk",
		"body": "mpfb_male",
		"seed": 4003,
		"priority": true,
		"exact_start": true,
		"hold": {"L": "cup"},
		"role_act": "market",
		"schedule_kind": "town",
		"talk_lines": [
			"Step up to the brass samovars, traveler—fresh masala chai steeped with crushed cardamom, ginger, and high-pasture cream!",
		],
		"schedules": {
			"night": chai_barista_wp,
			"day": chai_barista_wp,
		},
	})

	# --- A. Citadel / Observatory / Grand Stairs / Sacred Hearth Fire Cast (15 NPCs, M/F parity) ---
	var citadel_defs := [
		# 1-4: Sacred Hearth Fire & Grand Stairs Foot -> Day: Ephemeris Library / Cloister / Sanctuary
		{
			"id": "sw_astro_royal_1", "label": "Royal Eye Senior Astrologer",
			"people": "jimjam", "tier": "skywatch_royal_eye", "body": "mpfb_female", "seed": 4101,
			"hold": {"R": "scroll"}, "role_act": "observe",
			"night": [
				_wp(Vector3(-4.6, 4.62, 93.8), 7.5, "fire", false, hearth_center),
				_wp(Vector3(-1.8, 4.62, 85.0), 5.0, "observe", false, Vector3(0.0, 28.0, 50.0)),
				_wp(Vector3(0.0, 16.3, 67.5), 6.0, "observe", false, giant_sky),
				_wp(Vector3(-1.8, 4.62, 85.0), 0.0, "observe", false),
			],
			"day": [
				_wp(Vector3(-24.2, 28.08, -20.6), 6.5, "observe", false, Vector3(-29.5, 29.5, -27.5)),
				_wp(Vector3(-28.6, 28.18, -26.2), 8.0, "observe", false, Vector3(-31.0, 29.5, -29.0)),
				_wp(Vector3(-24.2, 28.08, -20.6), 0.0, "observe", false),
				_wp(Vector3(-16.0, 28.06, -8.0), 4.0, "idle", false, Vector3(0.0, 38.0, 0.0)),
			],
		},
		{
			"id": "sw_monk_visit_1", "label": "Visiting Longsong Monk-Astronomer",
			"people": "jimjam", "tier": "visiting_monk_scholar", "body": "mpfb_male", "seed": 4102,
			"hold": {"L": "book"}, "role_act": "monk",
			"night": [
				_wp(Vector3(4.8, 4.62, 93.4), 8.0, "fire", false, hearth_center),
				_wp(Vector3(5.6, 4.62, 88.2), 6.5, "fire", false, hearth_center),
				_wp(Vector3(2.2, 4.62, 84.8), 4.5, "observe", false, Vector3(0.0, 28.0, 50.5)),
			],
			"day": [
				_wp(Vector3(-33.2, 28.08, 8.0), 6.0, "monk", false, Vector3(-40.5, 29.5, 8.0)),
				_wp(Vector3(-24.8, 28.08, -19.2), 7.0, "monk", false, Vector3(-29.5, 29.5, -27.5)),
				_wp(Vector3(-12.0, 28.06, 12.0), 5.0, "monk", false, Vector3(0.0, 36.0, 0.0)),
			],
		},
		{
			"id": "sw_ephem_1", "label": "Synodical Ephemerist",
			"people": "jimjam", "tier": "skywatch_ephemerist", "body": "mpfb_male", "seed": 4103,
			"hold": {"L": "lantern"}, "role_act": "observe",
			"night": [
				_wp(Vector3(-5.8, 4.62, 89.2), 7.0, "fire", false, hearth_center),
				_wp(Vector3(-1.8, 4.62, 96.6), 6.0, "fire", false, hearth_center),
				_wp(Vector3(3.4, 4.62, 96.4), 6.5, "fire", false, hearth_center),
			],
			"day": [
				_wp(Vector3(-39.2, 28.18, 9.6), 8.0, "observe", false, Vector3(-42.0, 29.2, 9.6)),
				_wp(Vector3(-26.0, 28.06, 8.0), 5.0, "idle", false, Vector3(0.0, 34.0, 8.0)),
				_wp(Vector3(-22.5, 28.08, -18.5), 6.5, "observe", false, Vector3(-29.5, 29.5, -27.5)),
			],
		},
		{
			"id": "sw_priest_1", "label": "Jamtōkku Six-Moons Priestess",
			"people": "jimjam", "tier": "astronomer_priest", "body": "mpfb_female", "seed": 4104,
			"role_act": "observe",
			"night": [
				_wp(Vector3(1.6, 4.62, 85.4), 6.5, "fire", false, hearth_center),
				_wp(Vector3(5.4, 4.62, 91.5), 7.5, "fire", false, hearth_center),
				_wp(Vector3(0.0, 4.60, 100.5), 5.0, "idle", false, Vector3(0.0, 4.6, 118.0)),
			],
			"day": [
				_wp(Vector3(24.0, 28.08, -20.4), 6.5, "observe", false, Vector3(30.5, 29.5, -26.5)),
				_wp(Vector3(29.2, 28.18, -25.6), 8.5, "observe", false, Vector3(32.5, 29.5, -28.0)),
				_wp(Vector3(16.0, 28.06, -10.0), 4.5, "idle", false, Vector3(0.0, 36.0, 0.0)),
			],
		},
		# 5-7: Grand Stairs Landing & South Mesa Torana Overlook -> Day: Cloisters & Forecourt
		{
			"id": "sw_helio_1", "label": "Solar & Syzygy Heliographer",
			"people": "jimjam", "tier": "skywatch_heliographer", "body": "mpfb_female", "seed": 4105,
			"hold": {"R": "scroll"}, "role_act": "observe",
			"night": [
				_wp(Vector3(-1.8, 28.05, 48.6), 7.0, "observe", false, Vector3(20.0, 42.0, 95.0)),
				_wp(Vector3(0.0, 28.05, 50.2), 0.0, "observe", false),
				_wp(Vector3(0.0, 20.2, 61.8), 5.5, "observe", false, giant_sky),
				_wp(Vector3(0.0, 28.05, 50.2), 0.0, "observe", false),
				_wp(Vector3(2.2, 28.05, 47.4), 6.5, "observe", false, giant_sky),
			],
			"day": [
				_wp(Vector3(-24.0, 28.06, 42.0), 7.0, "observe", false, Vector3(-26.0, 34.0, 44.0)),
				_wp(Vector3(0.0, 28.05, 46.5), 5.5, "idle", false, Vector3(0.0, 14.0, 91.0)),
				_wp(Vector3(24.0, 28.06, 42.0), 7.0, "observe", false, Vector3(26.0, 34.0, 44.0)),
				_wp(Vector3(0.0, 28.05, 46.5), 0.0, "idle", false),
			],
		},
		{
			"id": "sw_monk_visit_2", "label": "Order of Historians Star-Chronicler",
			"people": "historians", "tier": "skywatch_visiting_scholar", "body": "mpfb_female", "seed": 4106,
			"hold": {"L": "book"}, "role_act": "monk",
			"night": [
				_wp(Vector3(2.8, 28.05, 48.0), 8.0, "monk", false, Vector3(-2.4, 28.05, 48.2)),
				_wp(Vector3(14.0, 28.06, 38.0), 6.5, "observe", false, giant_sky),
				_wp(Vector3(0.0, 28.06, 32.0), 5.0, "monk", false, Vector3(0.0, 42.0, 0.0)),
			],
			"day": [
				_wp(Vector3(-27.2, 28.18, -24.8), 8.5, "monk", false, Vector3(-31.0, 29.5, -28.5)),
				_wp(Vector3(-18.0, 28.06, -14.0), 5.0, "monk", false, Vector3(24.0, 28.1, -20.0)),
				_wp(Vector3(0.0, 28.06, -29.5), 0.0, "monk", false),
				_wp(Vector3(23.5, 28.08, -19.5), 6.5, "monk", false, Vector3(30.5, 29.5, -26.5)),
				_wp(Vector3(0.0, 28.06, -29.5), 0.0, "monk", false),
			],
		},
		{
			"id": "sw_priest_2", "label": "Astronomer-Priest of the New Fire",
			"people": "jimjam", "tier": "astronomer_priest", "body": "mpfb_male", "seed": 4107,
			"role_act": "observe",
			"night": [
				_wp(Vector3(-12.5, 28.06, 39.0), 6.5, "observe", false, giant_sky),
				_wp(Vector3(-1.8, 28.05, 48.8), 6.0, "observe", false, Vector3(0.0, 12.0, 91.0)),
				_wp(Vector3(0.0, 28.03, 50.5), 0.0, "observe", false),
				_wp(Vector3(0.0, 11.2, 74.8), 5.5, "observe", false, hearth_center),
				_wp(Vector3(0.0, 28.03, 50.5), 0.0, "observe", false),
				_wp(Vector3(-1.8, 28.05, 48.8), 0.0, "observe", false),
			],
			"day": [
				_wp(Vector3(-3.6, 4.62, 94.5), 7.0, "fire", false, hearth_center),
				_wp(Vector3(3.8, 4.62, 87.5), 6.5, "idle", false, Vector3(0.0, 20.0, 60.0)),
				_wp(Vector3(0.0, 4.56, 122.0), 5.5, "idle", false, Vector3(0.0, 4.5, 160.0)),
			],
		},
		# 8-11: East Mesa Walk-Up Telescopes & Wind-Astrolabe Terrace -> Day: Library, Sanctuary & Visitor Cloister
		{
			"id": "sw_astro_royal_2", "label": "Master of the Six-Moons Refractor",
			"people": "jimjam", "tier": "skywatch_royal_eye", "body": "mpfb_male", "seed": 4108,
			"hold": {"R": "scroll"}, "role_act": "observe",
			"night": [
				_wp(Vector3(41.8, 28.05, -14.2), 9.0, "observe", false, lunar_tel),
				_wp(Vector3(44.2, 28.05, -17.6), 6.5, "observe", false, giant_sky),
				_wp(Vector3(36.5, 28.05, -8.5), 5.0, "observe", false, lunar_tel),
			],
			"day": [
				_wp(Vector3(-30.5, 28.18, -28.2), 9.0, "observe", false, Vector3(-29.5, 29.5, -31.0)),
				_wp(Vector3(-22.8, 28.08, -19.8), 5.5, "observe", false, Vector3(0.0, 38.0, 0.0)),
				_wp(Vector3(-34.0, 28.08, 6.5), 6.5, "idle", false, Vector3(-40.5, 29.0, 8.0)),
			],
		},
		{
			"id": "sw_ephem_2", "label": "Lunar Synod Ephemerist",
			"people": "jimjam", "tier": "skywatch_ephemerist", "body": "mpfb_female", "seed": 4109,
			"hold": {"L": "book"}, "role_act": "observe",
			"night": [
				_wp(Vector3(40.6, 28.05, -12.4), 8.0, "observe", false, lunar_tel),
				_wp(Vector3(48.6, 28.05, 20.8), 8.5, "observe", false, app_tel),
				_wp(Vector3(43.0, 28.05, 4.0), 5.0, "observe", false, giant_sky),
			],
			"day": [
				_wp(Vector3(33.2, 28.08, 8.0), 6.5, "idle", false, Vector3(40.5, 29.0, 8.0)),
				_wp(Vector3(39.0, 28.18, 9.2), 7.5, "idle", false, Vector3(42.0, 29.0, 6.0)),
				_wp(Vector3(24.5, 28.08, -19.0), 6.5, "observe", false, Vector3(30.5, 29.5, -26.5)),
			],
		},
		{
			"id": "sw_helio_2", "label": "Apprentice Terrace Heliographer",
			"people": "jimjam", "tier": "skywatch_heliographer", "body": "mpfb_male", "seed": 4110,
			"role_act": "observe",
			"night": [
				_wp(Vector3(48.8, 28.05, 22.8), 8.5, "observe", false, app_tel),
				_wp(Vector3(53.2, 28.05, 24.2), 6.5, "observe", false, giant_sky),
				_wp(Vector3(38.0, 28.05, 16.0), 5.5, "observe", false, app_tel),
			],
			"day": [
				_wp(Vector3(41.5, 28.05, -14.0), 7.0, "observe", false, lunar_tel),
				_wp(Vector3(26.0, 28.06, -4.0), 5.0, "idle", false, Vector3(0.0, 38.0, 0.0)),
				_wp(Vector3(33.8, 28.08, 9.5), 6.5, "idle", false, Vector3(40.5, 29.0, 8.0)),
			],
		},
		{
			"id": "sw_monk_visit_3", "label": "Visiting Historian Almanac-Scribe",
			"people": "jimjam", "tier": "visiting_monk_scholar", "body": "mpfb_female", "seed": 4111,
			"hold": {"R": "scroll"}, "role_act": "monk",
			"night": [
				_wp(Vector3(39.5, 28.05, -15.6), 7.5, "monk", false, lunar_tel),
				_wp(Vector3(28.5, 28.05, -16.5), 6.0, "monk", false, Vector3(30.5, 29.5, -26.5)),
				_wp(Vector3(28.5, 28.04, 0.0), 0.0, "monk", false),
				_wp(Vector3(22.0, 31.26, 0.0), 6.5, "observe", false, giant_sky),
				_wp(Vector3(28.5, 28.04, 0.0), 0.0, "monk", false),
				_wp(Vector3(28.5, 28.05, -16.5), 0.0, "monk", false),
			],
			"day": [
				_wp(Vector3(-25.5, 28.18, -23.5), 8.0, "monk", false, Vector3(-29.5, 29.5, -27.5)),
				_wp(Vector3(0.0, 28.06, -29.5), 5.5, "monk", false, Vector3(0.0, 35.0, -20.0)),
				_wp(Vector3(25.2, 28.08, -21.2), 7.0, "monk", false, Vector3(30.5, 29.5, -26.5)),
				_wp(Vector3(0.0, 28.06, -29.5), 0.0, "monk", false),
			],
		},
		# 12-15: Meridian Court, Orrery Rotunda & Raja's Eye Summit Observatory Terrace
		{
			"id": "sw_ephem_3", "label": "Meridian Court Ephemerist",
			"people": "jimjam", "tier": "skywatch_ephemerist", "body": "mpfb_male", "seed": 4112,
			"hold": {"R": "scroll"}, "role_act": "observe",
			"night": [
				_wp(Vector3(20.8, 31.26, 8.5), 7.5, "observe", false, giant_sky),
				_wp(Vector3(0.0, 31.26, 21.8), 6.5, "observe", false, Vector3(0.0, 16.0, 91.0)),
				_wp(Vector3(-20.8, 31.26, 8.5), 7.0, "observe", false, Vector3(-40.5, 32.0, 8.0)),
				_wp(Vector3(0.0, 31.26, 21.8), 0.0, "observe", false),
			],
			"day": [
				_wp(Vector3(0.0, 31.28, 13.5), 7.5, "observe", false, Vector3(0.0, 38.0, 0.0)),
				_wp(Vector3(11.5, 31.28, 8.0), 6.5, "observe", false, Vector3(0.0, 38.0, 0.0)),
				_wp(Vector3(0.0, 31.26, 21.8), 5.5, "idle", false, Vector3(0.0, 28.0, 48.0)),
			],
		},
		{
			"id": "sw_priest_3", "label": "Orrery Sanctuary Cantor",
			"people": "jimjam", "tier": "astronomer_priest", "body": "mpfb_female", "seed": 4113,
			"role_act": "observe",
			"night": [
				_wp(Vector3(16.8, 53.02, -9.8), 8.0, "observe", false, giant_sky),
				_wp(Vector3(19.2, 53.02, 4.2), 7.0, "observe", false, giant_sky),
				_wp(Vector3(8.5, 53.02, 17.5), 6.5, "observe", false, Vector3(0.0, 30.0, 91.0)),
				_wp(Vector3(19.2, 53.02, 4.2), 0.0, "observe", false),
			],
			"day": [
				_wp(Vector3(31.2, 28.18, -27.2), 8.5, "observe", false, Vector3(33.5, 29.5, -29.0)),
				_wp(Vector3(24.0, 28.08, -19.5), 6.0, "idle", false, Vector3(0.0, 28.5, -18.0)),
				_wp(Vector3(28.5, 28.05, -6.0), 7.0, "observe", false, Vector3(0.0, 38.0, 0.0)),
				_wp(Vector3(24.0, 28.08, -19.5), 0.0, "idle", false),
			],
		},
		{
			"id": "sw_astro_royal_3", "label": "Keeper of the Raja's Eye",
			"people": "jimjam", "tier": "skywatch_royal_eye", "body": "mpfb_female", "seed": 4114,
			"hold": {"L": "book"}, "role_act": "observe",
			"night": [
				_wp(Vector3(0.0, 77.18, 4.8), 9.0, "observe", false, Vector3(0.0, 80.0, 0.0)),
				_wp(Vector3(4.8, 77.18, 2.2), 7.5, "observe", false, Vector3(0.0, 80.0, 0.0)),
				_wp(Vector3(-4.8, 77.18, 2.2), 8.0, "observe", false, Vector3(0.0, 80.0, 0.0)),
			],
			"day": [
				_wp(Vector3(-3.2, 77.18, 3.4), 8.0, "observe", false, Vector3(0.0, 80.0, 0.0)),
				_wp(Vector3(3.2, 77.18, 3.4), 7.5, "observe", false, Vector3(0.0, 80.0, 0.0)),
				_wp(Vector3(0.0, 77.18, 5.2), 6.0, "observe", false, Vector3(0.0, 80.0, 0.0)),
			],
		},
		{
			"id": "sw_helio_3", "label": "Summit Meridian Heliographer",
			"people": "jimjam", "tier": "skywatch_heliographer", "body": "mpfb_male", "seed": 4115,
			"hold": {"R": "scroll"}, "role_act": "observe",
			"night": [
				_wp(Vector3(9.6, 77.14, -9.4), 8.0, "observe", false, giant_sky),
				_wp(Vector3(13.4, 77.14, 2.2), 7.5, "observe", false, giant_sky),
				_wp(Vector3(9.6, 77.14, 9.4), 6.5, "observe", false, Vector3(0.0, 50.0, 95.0)),
				_wp(Vector3(13.4, 77.14, 2.2), 0.0, "observe", false),
			],
			"day": [
				_wp(Vector3(-18.2, 53.02, 8.0), 7.0, "observe", false, Vector3(-60.0, 55.0, 20.0)),
				_wp(Vector3(0.0, 53.02, 19.2), 6.5, "observe", false, Vector3(0.0, 32.0, 180.0)),
				_wp(Vector3(18.2, 53.02, 8.0), 7.0, "observe", false, giant_sky),
				_wp(Vector3(0.0, 53.02, 19.2), 0.0, "observe", false),
			],
		},
	]

	for cd in citadel_defs:
		out.append({
			"id": cd["id"],
			"label": cd["label"],
			"people": cd["people"],
			"tier": cd["tier"],
			"body": cd["body"],
			"seed": cd["seed"],
			"hold": cd.get("hold", {}),
			"role_act": cd["role_act"],
			"schedule_kind": "citadel",
			"schedules": {
				"night": cd["night"],
				"day": cd["day"],
			},
		})

	# --- B. Karavan-Peṭ Caravan Town Cast (17 NPCs: Bazaar Avenue, Stalls, Caravanserai & Chai Tavern) ---
	var y_tw := 2.80
	var tavern_door := Vector3(-18.5, y_tw + 1.2, 214.0)
	var serai_center := Vector3(46.5, y_tw + 1.2, 234.0)

	var town_defs := [
		{
			"id": "sw_town_weaver_1", "label": "Jimjam Kalamkari & Dome-Velvet Weaver",
			"people": "jimjam", "tier": "lotus_weaver", "body": "mpfb_female", "seed": 4201,
			"day": [
				_wp(Vector3(-6.4, y_tw, 191.0), 6.5, "market", true, Vector3(-8.8, y_tw + 1.2, 190.0)),
				_wp(Vector3(-3.2, y_tw, 206.0), 5.0, "market", true, Vector3(-8.8, y_tw + 1.2, 206.0)),
				_wp(Vector3(-2.4, y_tw, 224.0), 4.0, "idle", true, Vector3(2.4, y_tw + 1.2, 224.0)),
			],
			"night": [
				_wp(Vector3(-15.6, y_tw, 212.2), 8.0, "fire", true, tavern_door),
				_wp(Vector3(-14.2, y_tw, 215.8), 7.0, "idle", true, Vector3(-16.2, y_tw + 1.2, 214.0)),
			],
		},
		{
			"id": "sw_town_weaver_2", "label": "Lotus-Silk Factor",
			"people": "jimjam", "tier": "lotus_weaver", "body": "mpfb_male", "seed": 4202,
			"day": [
				_wp(Vector3(6.2, y_tw, 192.5), 6.0, "market", true, Vector3(8.8, y_tw + 1.2, 192.0)),
				_wp(Vector3(3.0, y_tw, 216.5), 5.5, "market", true, Vector3(8.8, y_tw + 1.2, 217.0)),
				_wp(Vector3(14.5, y_tw, 233.5), 6.0, "market", true, serai_center),
			],
			"night": [
				_wp(Vector3(-5.2, y_tw, 188.8), 7.5, "idle", true, Vector3(-6.4, y_tw + 2.0, 188.0)),
				_wp(Vector3(-4.8, y_tw, 207.4), 6.5, "idle", true, Vector3(6.4, y_tw + 2.0, 208.0)),
			],
		},
		{
			"id": "sw_town_weaver_3", "label": "Brocade & Banner Weaver",
			"people": "jimjam", "tier": "lotus_weaver", "body": "mpfb_female", "seed": 4203,
			"day": [
				_wp(Vector3(43.5, y_tw, 230.5), 7.0, "market", true, serai_center),
				_wp(Vector3(48.5, y_tw, 236.5), 6.5, "market", true, serai_center),
				_wp(Vector3(18.0, y_tw, 234.0), 4.5, "idle", true, Vector3(0.0, y_tw + 1.2, 234.0)),
			],
			"night": [
				_wp(Vector3(44.2, y_tw, 232.0), 8.5, "fire", true, serai_center),
				_wp(Vector3(48.0, y_tw, 235.5), 7.5, "idle", true, serai_center),
			],
		},
		{
			"id": "sw_town_spice_1", "label": "Saffron & Star-Anise Factor",
			"people": "jimjam", "tier": "spice_merchant", "body": "mpfb_male", "seed": 4204,
			"day": [
				_wp(Vector3(-6.5, y_tw, 184.5), 7.0, "market", true, Vector3(-16.0, y_tw + 1.2, 184.5)),
				_wp(Vector3(-2.6, y_tw, 198.0), 4.5, "market", true, Vector3(6.2, y_tw + 1.2, 198.0)),
				_wp(Vector3(2.4, y_tw, 214.0), 5.0, "market", true, tavern_door),
			],
			"night": [
				_wp(Vector3(-16.8, y_tw, 215.4), 8.5, "fire", true, tavern_door),
				_wp(Vector3(-14.6, y_tw, 211.6), 7.0, "idle", true, tavern_door),
			],
		},
		{
			"id": "sw_town_spice_2", "label": "High-Pass Cardamom Merchant",
			"people": "jimjam", "tier": "spice_merchant", "body": "mpfb_female", "seed": 4205,
			"day": [
				_wp(Vector3(44.0, y_tw, 237.5), 7.5, "market", true, serai_center),
				_wp(Vector3(50.2, y_tw, 233.0), 6.5, "market", true, serai_center),
				_wp(Vector3(45.5, y_tw, 229.0), 6.0, "market", true, serai_center),
			],
			"night": [
				_wp(Vector3(45.2, y_tw, 236.2), 8.0, "fire", true, serai_center),
				_wp(Vector3(49.2, y_tw, 232.4), 7.5, "idle", true, serai_center),
			],
		},
		{
			"id": "sw_town_spice_3", "label": "Goldroot & Resin Purveyor",
			"people": "jimjam", "tier": "spice_merchant", "body": "mpfb_male", "seed": 4206,
			"day": [
				_wp(Vector3(-6.4, y_tw, 174.5), 6.5, "market", true, Vector3(-8.8, y_tw + 1.2, 174.0)),
				_wp(Vector3(5.8, y_tw, 173.0), 6.0, "market", true, Vector3(8.8, y_tw + 1.2, 172.0)),
				_wp(Vector3(0.8, y_tw, 188.0), 4.5, "idle", true, Vector3(0.0, 15.0, 91.0)),
			],
			"night": [
				_wp(Vector3(5.2, y_tw, 208.6), 7.5, "idle", true, Vector3(6.4, y_tw + 2.0, 208.0)),
				_wp(Vector3(-5.0, y_tw, 227.4), 7.0, "idle", true, Vector3(-6.4, y_tw + 2.0, 228.0)),
			],
		},
		{
			"id": "sw_town_gardener_1", "label": "Terrace Herb & Lotus Gardener",
			"people": "jimjam", "tier": "lotus_gardener", "body": "mpfb_female", "seed": 4207,
			"day": [
				_wp(Vector3(-6.2, y_tw, 232.5), 6.0, "market", true, Vector3(-8.8, y_tw + 1.2, 232.0)),
				_wp(Vector3(-3.4, y_tw, 250.0), 6.5, "market", true, Vector3(-8.8, y_tw + 1.2, 250.0)),
				_wp(Vector3(-1.8, y_tw, 268.0), 5.0, "market", true, Vector3(-8.8, y_tw + 1.2, 270.0)),
			],
			"night": [
				_wp(Vector3(-15.0, y_tw, 217.2), 8.0, "fire", true, tavern_door),
				_wp(Vector3(-17.4, y_tw, 213.0), 7.5, "idle", true, tavern_door),
			],
		},
		{
			"id": "sw_town_gardener_2", "label": "Spring-Basin Orchard Grower",
			"people": "jimjam", "tier": "lotus_gardener", "body": "mpfb_male", "seed": 4208,
			"day": [
				_wp(Vector3(6.2, y_tw, 255.5), 6.5, "market", true, Vector3(8.8, y_tw + 1.2, 256.0)),
				_wp(Vector3(3.6, y_tw, 271.5), 6.0, "market", true, Vector3(8.8, y_tw + 1.2, 272.0)),
				_wp(Vector3(1.5, y_tw, 284.0), 4.5, "idle", true, Vector3(0.0, y_tw + 2.0, 294.0)),
			],
			"night": [
				_wp(Vector3(5.2, y_tw, 248.6), 7.5, "idle", true, Vector3(6.4, y_tw + 2.0, 248.0)),
				_wp(Vector3(-5.2, y_tw, 267.2), 7.0, "idle", true, Vector3(-6.4, y_tw + 2.0, 268.0)),
			],
		},
		{
			"id": "sw_town_cempu_1", "label": "Cempu Upland Chai-Seller",
			"people": "jimjam", "tier": "cempu_townsfolk", "body": "mpfb_male", "seed": 4209,
			"hold": {"L": "cup"},
			"day": [
				_wp(Vector3(-14.2, y_tw, 214.0), 7.0, "market", true, Vector3(0.0, y_tw + 1.2, 214.0)),
				_wp(Vector3(-4.5, y_tw, 218.0), 5.5, "market", true, Vector3(4.0, y_tw + 1.2, 218.0)),
				_wp(Vector3(-5.8, y_tw, 206.5), 5.5, "market", true, Vector3(-8.8, y_tw + 1.2, 206.0)),
			],
			"night": [
				_wp(Vector3(-17.8, y_tw, 214.4), 9.0, "fire", true, Vector3(-14.5, y_tw + 1.2, 214.0)),
				_wp(Vector3(-15.4, y_tw, 210.8), 7.0, "fire", true, tavern_door),
			],
		},
		{
			"id": "sw_town_cempu_2", "label": "Karavan-Pet Upland Townsman",
			"people": "jimjam", "tier": "cempu_townsfolk", "body": "mpfb_female", "seed": 4210,
			"day": [
				_wp(Vector3(2.2, y_tw, 176.0), 4.5, "idle", true, Vector3(0.0, 20.0, 91.0)),
				_wp(Vector3(1.8, y_tw, 210.0), 5.0, "market", true, Vector3(8.8, y_tw + 1.2, 206.0)),
				_wp(Vector3(-2.0, y_tw, 244.0), 5.5, "market", true, Vector3(-8.8, y_tw + 1.2, 250.0)),
				_wp(Vector3(2.4, y_tw, 278.0), 4.5, "idle", true, Vector3(0.0, y_tw + 4.0, 294.0)),
			],
			"night": [
				_wp(Vector3(-13.8, y_tw, 213.6), 8.0, "fire", true, tavern_door),
				_wp(Vector3(-5.4, y_tw, 228.5), 6.5, "idle", true, Vector3(-6.4, y_tw + 2.0, 228.0)),
			],
		},
		{
			"id": "sw_town_cempu_3", "label": "Cempu Muleteer & Guide",
			"people": "jimjam", "tier": "cempu_townsfolk", "body": "mpfb_male", "seed": 4211,
			"hold": {"L": "lantern"},
			"day": [
				_wp(Vector3(50.8, y_tw, 228.5), 6.5, "market", true, serai_center),
				_wp(Vector3(42.2, y_tw, 234.5), 6.0, "market", true, serai_center),
				_wp(Vector3(8.5, y_tw, 234.0), 5.0, "idle", true, Vector3(-6.0, y_tw + 1.2, 234.0)),
			],
			"night": [
				_wp(Vector3(42.8, y_tw, 234.0), 8.0, "fire", true, serai_center),
				_wp(Vector3(16.5, y_tw, 234.0), 6.5, "idle", true, Vector3(0.0, y_tw + 1.2, 234.0)),
			],
		},
		{
			"id": "sw_town_xanadu_1", "label": "Xanadu Silk & Tea Caravan Factor",
			"people": "xanadu", "tier": "guild", "body": "mpfb_male", "seed": 4212,
			"day": [
				_wp(Vector3(46.0, y_tw, 238.5), 7.5, "market", true, serai_center),
				_wp(Vector3(43.2, y_tw, 231.5), 7.0, "market", true, serai_center),
				_wp(Vector3(4.2, y_tw, 233.5), 5.0, "market", true, Vector3(-8.8, y_tw + 1.2, 232.0)),
			],
			"night": [
				_wp(Vector3(46.8, y_tw, 237.2), 8.5, "fire", true, serai_center),
				_wp(Vector3(44.5, y_tw, 230.2), 7.5, "fire", true, serai_center),
			],
		},
		{
			"id": "sw_town_xanadu_2", "label": "Qiblai Jade & Porcelain Merchant",
			"people": "xanadu", "tier": "rich", "body": "mpfb_female", "seed": 4213,
			"day": [
				_wp(Vector3(5.8, y_tw, 196.5), 6.5, "market", true, Vector3(19.5, y_tw + 1.5, 196.5)),
				_wp(Vector3(-4.2, y_tw, 196.0), 6.0, "market", true, Vector3(-19.0, y_tw + 1.5, 196.0)),
				_wp(Vector3(44.8, y_tw, 234.0), 7.0, "market", true, serai_center),
			],
			"night": [
				_wp(Vector3(-16.2, y_tw, 211.4), 8.5, "fire", true, tavern_door),
				_wp(Vector3(-14.4, y_tw, 216.6), 7.5, "fire", true, tavern_door),
			],
		},
		{
			"id": "sw_town_xanadu_3", "label": "Qiblai Caravan Drover",
			"people": "xanadu", "tier": "town", "body": "mpfb_male", "seed": 4214,
			"day": [
				_wp(Vector3(-1.6, y_tw, 282.0), 5.0, "idle", true, Vector3(0.0, y_tw + 1.5, 250.0)),
				_wp(Vector3(2.8, y_tw, 258.0), 5.5, "market", true, Vector3(8.8, y_tw + 1.2, 256.0)),
				_wp(Vector3(48.2, y_tw, 239.0), 6.5, "market", true, serai_center),
			],
			"night": [
				_wp(Vector3(49.5, y_tw, 236.8), 8.0, "fire", true, serai_center),
				_wp(Vector3(5.4, y_tw, 268.0), 6.5, "idle", true, Vector3(-6.4, y_tw + 2.0, 268.0)),
			],
		},
		{
			"id": "sw_town_monk_1", "label": "Visiting Monk-Pilgrim in Karavan-Pet",
			"people": "jimjam", "tier": "visiting_monk_scholar", "body": "mpfb_female", "seed": 4215,
			"hold": {"R": "book"}, "role_act": "monk",
			"day": [
				_wp(Vector3(-2.2, y_tw, 174.0), 5.5, "monk", true, Vector3(0.0, 28.0, 50.0)),
				_wp(Vector3(-5.6, y_tw, 213.5), 6.0, "market", true, tavern_door),
				_wp(Vector3(0.0, 4.56, 142.0), 5.0, "monk", false, Vector3(0.0, 28.0, 50.0)),
			],
			"night": [
				_wp(Vector3(-15.2, y_tw, 214.8), 8.5, "fire", true, tavern_door),
				_wp(Vector3(-5.2, y_tw, 208.2), 6.5, "monk", true, Vector3(6.4, y_tw + 2.0, 208.0)),
			],
		},
		{
			"id": "sw_town_guard_1", "label": "South Royal Highway Gate Guard",
			"people": "jimjam", "tier": "skywatch_guard", "body": "mpfb_male", "seed": 4216,
			"allow_outfit_weapons": true,
			"day": [
				_wp(Vector3(-3.8, y_tw, 326.0), 8.0, "idle", true, Vector3(0.0, y_tw + 1.5, 344.0)),
				_wp(Vector3(0.0, y_tw, 344.0), 6.0, "idle", true, Vector3(0.0, y_tw + 1.5, 368.0)),
				_wp(Vector3(3.8, y_tw, 326.0), 7.5, "idle", true, Vector3(0.0, y_tw + 1.5, 290.0)),
			],
			"night": [
				_wp(Vector3(-4.2, y_tw, 326.5), 9.0, "idle", true, Vector3(-6.6, y_tw + 2.0, 326.0)),
				_wp(Vector3(4.2, y_tw, 306.5), 8.0, "idle", true, Vector3(-6.6, y_tw + 2.0, 306.0)),
			],
		},
		{
			"id": "sw_farm_grower_w", "label": "Goldroot & Frostoat Terrace Farmer",
			"people": "jimjam", "tier": "lotus_gardener", "body": "mpfb_male", "seed": 4218,
			"day": [
				_wp(Vector3(-126.0, 2.2, 276.0), 6.0, "market", true, Vector3(-132.0, 3.2, 254.0)),
				_wp(Vector3(-152.0, 2.2, 276.0), 5.5, "idle", true, Vector3(-176.0, 3.2, 300.0)),
				_wp(Vector3(-86.0, y_tw, 276.0), 5.0, "market", true, Vector3(-56.0, y_tw + 1.2, 276.0)),
			],
			"night": [
				_wp(Vector3(-130.0, 2.2, 266.0), 9.0, "idle", true, Vector3(-132.0, 3.2, 254.0)),
				_wp(Vector3(-136.0, 2.2, 266.0), 8.0, "idle", true, Vector3(-132.0, 3.2, 254.0)),
			],
		},
		{
			"id": "sw_farm_grower_e", "label": "East Orchard & Snowpotato Grower",
			"people": "jimjam", "tier": "lotus_gardener", "body": "mpfb_female", "seed": 4219,
			"day": [
				_wp(Vector3(126.0, 2.0, 276.0), 6.5, "market", true, Vector3(132.0, 3.0, 254.0)),
				_wp(Vector3(152.0, 2.0, 276.0), 5.5, "idle", true, Vector3(174.0, 3.0, 300.0)),
				_wp(Vector3(86.0, y_tw, 276.0), 5.0, "market", true, Vector3(56.0, y_tw + 1.2, 276.0)),
			],
			"night": [
				_wp(Vector3(130.0, 2.0, 266.0), 9.0, "idle", true, Vector3(132.0, 3.0, 254.0)),
				_wp(Vector3(136.0, 2.0, 266.0), 8.0, "idle", true, Vector3(132.0, 3.0, 254.0)),
			],
		},
		{
			"id": "sw_highway_factor", "label": "Royal Jimjam Pass Convoy Factor",
			"people": "jimjam", "tier": "spice_merchant", "body": "mpfb_male", "seed": 4220,
			"day": [
				_wp(Vector3(-2.4, y_tw, 308.0), 6.0, "market", true, Vector3(-18.0, y_tw + 1.5, 308.0)),
				_wp(Vector3(0.0, y_tw, 344.0), 4.5, "idle", true, Vector3(8.0, 2.5, 380.0)),
				_wp(Vector3(8.5, 1.5, 376.0), 6.5, "market", true, Vector3(-18.0, 2.5, 376.0)),
			],
			"night": [
				_wp(Vector3(-12.5, y_tw, 308.0), 8.5, "fire", true, Vector3(-18.0, y_tw + 1.5, 308.0)),
				_wp(Vector3(2.8, y_tw, 304.0), 7.5, "idle", true, Vector3(18.0, y_tw + 1.5, 304.0)),
			],
		},
		{
			"id": "sw_town_guard_2", "label": "Royal Pass Bazaar Patrol",
			"people": "jimjam", "tier": "skywatch_guard", "body": "mpfb_female", "seed": 4217,
			"allow_outfit_weapons": true,
			"day": [
				_wp(Vector3(4.0, y_tw, 173.0), 7.0, "idle", true, Vector3(0.0, y_tw + 1.5, 220.0)),
				_wp(Vector3(4.2, y_tw, 204.0), 5.5, "idle", true, Vector3(-4.0, y_tw + 1.5, 204.0)),
				_wp(Vector3(12.5, y_tw, 234.0), 6.5, "idle", true, serai_center),
			],
			"night": [
				_wp(Vector3(-5.0, y_tw, 188.2), 8.0, "idle", true, Vector3(-6.4, y_tw + 2.0, 188.0)),
				_wp(Vector3(5.0, y_tw, 228.2), 8.0, "idle", true, Vector3(-6.4, y_tw + 2.0, 228.0)),
			],
		},
	]

	for td in town_defs:
		out.append({
			"id": td["id"],
			"label": td["label"],
			"people": td["people"],
			"tier": td["tier"],
			"body": td["body"],
			"seed": td["seed"],
			"hold": td.get("hold", {}),
			"allow_outfit_weapons": bool(td.get("allow_outfit_weapons", false)),
			"role_act": td.get("role_act", "market"),
			"schedule_kind": "town",
			"schedules": {
				"day": td["day"],
				"night": td["night"],
			},
		})

	# Extra culturally dressed close-embodiment pool slots (curated across Caravaneers, Sasquatch, Jimjam, Xanadu & Historians — zero box placeholders!)
	var extra_pool_tiers: Array = [
		["cempu_townsfolk", "mpfb_male", "jimjam"],
		["cempu_townsfolk", "mpfb_female", "jimjam"],
		["lotus_gardener", "mpfb_male", "jimjam"],
		["lotus_weaver", "mpfb_female", "jimjam"],
		["spice_merchant", "mpfb_male", "jimjam"],
		["skywatch_guard", "mpfb_male", "jimjam"],
		["town", "mpfb_female", "xanadu"],
		["serai_soda_factor", "mpfb_male", "northern_pass_caravaneers"],
		["royal_subsidy_purser", "mpfb_male", "northern_pass_caravaneers"],
		["roketstad_optics_factor", "mpfb_female", "northern_pass_caravaneers"],
		["cempu_yak_teamster", "mpfb_male", "northern_pass_caravaneers"],
		["ardent_silk_guard", "mpfb_male", "northern_pass_caravaneers"],
		["silent_moot_broker", "mpfb_female", "northern_pass_caravaneers"],
		["bone_larch_elder", "mpfb_male", "sasquatch"],
		["tandoor_baker", "mpfb_female", "jimjam"],
		["chai_wallah", "mpfb_male", "jimjam"],
	]
	for epi: int in range(extra_pool_tiers.size()):
		var ep: Array = extra_pool_tiers[epi] as Array
		var def_wp := [_wp(Vector3(0.0, y_tw, 240.0 + float(epi) * 3.0), 8.0, "market", true)]
		out.append({
			"id": "sw_sim_pool_%d" % epi,
			"label": "Skywatch Villager",
			"people": str(ep[2]),
			"tier": str(ep[0]),
			"body": str(ep[1]),
			"seed": 4400 + epi * 19,
			"allow_outfit_weapons": str(ep[0]) == "skywatch_guard",
			"role_act": "market",
			"schedule_kind": "town",
			"schedules": {"day": def_wp, "night": def_wp},
		})

	return out


# ---------------------------------------------------------------------------
# 2. OIDONG / LONGSONG MONASTERY CROWD SCHEDULE DEFINITIONS (24 NPCs)
# ---------------------------------------------------------------------------

static func _build_oidong_specs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []

	# Precompute exact Longsong Monastery courtyard & landmark region coordinates
	var bridge_n := Vector3(-154059.3, 2063.5, -25886.6)   # North bridge approach on river road
	var bridge_mid := Vector3(-154084.4, 2063.8, -25826.6) # Center of stone river bridge (`BridgeDeck` snaps exact Y)
	var bridge_s := _ls_reg(0.0, -3.5, -262.0)     # South bridge head (~ -154114, 2068.7, -25770)
	var great_gate := _ls_reg(0.0, -7.2, -202.0)   # Mirror / Great Gate (~ -154143, 2065.0, -25717)

	var chap_court_c := _ls_reg(0.0, -6.8, -174.0)     # Chapterhouse Court central axis between twin pools
	var chap_court_w := _ls_reg(-3.0, -6.7, -165.0)    # Central paved walk (west edge, clear of x=-11 pool)
	var chap_court_e := _ls_reg(3.0, -6.9, -184.5)     # Central paved walk (east edge, clear of x=+11 pool)
	var chap_gap_s := _ls_reg(0.0, -6.3, -153.0)       # South opening past the curved carved-glyph walls (r=21)
	var chap_east_walk := _ls_reg(25.0, -6.5, -162.0)  # Outer east walkway rounding the curved wall to Tea Rotunda
	var chap_west_walk := _ls_reg(-25.0, -6.5, -162.0) # Outer west walkway rounding the curved wall to Vow Stele
	var tea_rotunda := _ls_reg(34.0, -6.6, -180.0)     # Eight-post Tea Rotunda (`P.COURT.rotunda`)
	var tea_porch := _ls_reg(28.4, -6.7, -176.5)       # Tea Rotunda west step (9.4 m clear of (26,-185) chorten)
	var vow_stele := _ls_reg(-34.0, -6.6, -180.0)      # Stele of the Order's Vow (`P.COURT.stele`)
	var vow_stele_view := _ls_reg(-30.0, -6.6, -178.5) # Viewing flagstones before Vow Stele

	var ave_1 := _ls_reg(-2.4, -6.2, -148.0)       # Prayer-wheel avenue lower (`z_reg ~ -25671`)
	var ave_2 := _ls_reg(2.4, -5.0, -118.0)        # Prayer-wheel avenue mid (`z_reg ~ -25642`)
	var ave_3 := _ls_reg(-2.2, -3.6, -86.0)        # Prayer-wheel avenue upper (`z_reg ~ -25617`)
	var ave_top := _ls_reg(0.0, -2.2, -56.0)       # Foot of White Palace grand stair (`z_reg ~ -25589`)

	var asm_court_s := _ls_reg(0.0, 40.05, 62.5)   # Great Assembly Hall porch (Debate Court)
	var asm_court_w := _ls_reg(-9.5, 40.05, 48.0)  # Debate Court west flagstones
	var asm_court_e := _ls_reg(9.5, 40.05, 48.0)   # Debate Court east flagstones
	var asm_court_n := _ls_reg(0.0, 40.05, 38.5)   # Debate Court north colonnade
	var wp_tea_hall := _ls_reg(24.0, 44.55, 25.5)  # White Palace upper Tea Gallery

	var hours_door := _ls_reg(-71.0, 67.05, 108.5) # Hall of Hours forecourt (`lr.hours`)
	var hours_terrace := _ls_reg(-65.5, 67.05, 98.0)
	var hours_inner := _ls_reg(-71.0, 67.05, 116.5)

	# --- Priority Named Interactive NPCs (`[E]` or Double-Click) ---
	# 1. Lu-Tze ~10 yards (`9.2 m`) in front of Oidong spawn `(-154000.2, 2075.0, -26337.9)` walking into Longsong Monastery!
	var lutze_route := [
		_wp(Vector3(-154000.1, 2074.6, -26328.7), 0.0, "monk", true),
		_wp(Vector3(-153999.6, 2074.1, -26318.8), 2.8, "monk", true, Vector3(-153994.8, 2075.5, -26319.5)),
		_wp(Vector3(-154000.0, 2073.4, -26297.1), 0.0, "monk", true),
		_wp(Vector3(-154000.0, 2070.3, -26217.1), 0.0, "monk", true),
		_wp(Vector3(-154000.0, 2067.7, -26157.1), 0.0, "monk", true),
		_wp(Vector3(-154000.0, 2065.1, -26097.1), 0.0, "monk", true),
		_wp(Vector3(-154007.5, 2062.3, -26037.7), 0.0, "monk", true),
		_wp(Vector3(-154023.4, 2060.2, -25979.9), 0.0, "monk", true),
		_wp(Vector3(-154029.8, 2061.8, -25960.9), 0.0, "monk", true),
		_wp(Vector3(-154059.3, 2063.5, -25886.6), 0.0, "monk", true),
		_wp(Vector3(-154084.4, 2063.8, -25826.6), 0.0, "monk", true),
		_wp(bridge_s, 0.0, "monk", true),
		_wp(great_gate, 0.0, "monk", true),
		_wp(chap_court_c, 4.5, "monk", true, vow_stele),
		_wp(chap_gap_s, 0.0, "monk", true),
		_wp(chap_west_walk, 0.0, "monk", true),
		_wp(vow_stele_view, 6.0, "monk", true, vow_stele),
		_wp(chap_west_walk, 0.0, "monk", true),
		_wp(chap_gap_s, 0.0, "monk", true),
		_wp(chap_east_walk, 0.0, "monk", true),
		_wp(tea_porch, 5.5, "idle", true, tea_rotunda),
		_wp(chap_east_walk, 0.0, "monk", true),
		_wp(ave_1, 4.0, "monk", true, _ls_reg(-8.0, -5.5, -148.0)),
		_wp(ave_2, 4.0, "monk", true, _ls_reg(8.0, -4.5, -118.0)),
		_wp(ave_3, 4.0, "monk", true, ave_top),
		_wp(ave_top, 7.5, "observe", true, _ls_reg(0.0, 42.0, 40.0)),
	]
	out.append({
		"id": "oid_lu_tze",
		"label": "Lu-Tze · History Monk",
		"talk_name": "Lu-Tze",
		"people": "historians",
		"tier": "lu_tze_melon_monk",
		"body": "mpfb_male",
		"seed": 5001,
		"priority": true,
		"exact_start": true,
		"walk_speed": 1.38,
		"hold": {"R": "scroll"},
		"role_act": "monk",
		"schedule_kind": "monastery",
		"talk_lines": [
			"Another pilgrim to Longsong? Can't talk now, I have to deliver a report to the Abbot himself",
		],
		"schedules": {
			"day": lutze_route,
			"midday": lutze_route,
			"night": lutze_route,
		},
	})

	# 2. Phil in idle pose just inside Longsong Monastery's Great Gate (`z_page = -187.5`, clear of the open gate leaf!)
	var phil_ls_pos := _ls_reg(4.6, -7.4, -187.5)
	var phil_ls_look := _ls_reg(-0.6, -7.4, -193.5)
	var phil_ls_wp := [_wp(phil_ls_pos, 9999.0, "idle", true, phil_ls_look, "idle_11")]
	out.append({
		"id": "ls_phil_gate",
		"label": "Phil · Izani Corsair",
		"talk_name": "Phil",
		"people": "izani",
		"tier": "phil",
		"body": "mpfb_male",
		"seed": 5002,
		"priority": true,
		"exact_start": true,
		"role_act": "idle_11",
		"schedule_kind": "monastery",
		"talk_lines": [
			"I've met some monks who know how to party, but these guys sure ain't it. Man... can't even buy a drink in this place.",
			"One time I got blotto with this Vothic Priest, next thing I know I was tied up in a slaver's hold half-way to Zey-danin... can't trust these prayin' types.",
		],
		"schedules": {
			"day": phil_ls_wp,
			"midday": phil_ls_wp,
			"night": phil_ls_wp,
		},
	})

	# --- Group A (3 NPCs): Oidong Default Spawn & Valley Approach Road / Roadside Shrine (`~(-153995..-154008, -26325..-26260)`) ---
	var spawn_road_defs := [
		{
			"id": "oid_spawn_monk_1", "label": "Order Courier Monk on the Valley Road",
			"people": "historians", "tier": "oidong_courier", "body": "mpfb_male", "seed": 5101,
			"hold": {"R": "scroll"}, "role_act": "monk",
			"day": [
				_wp(Vector3(-153998.5, 2074.4, -26322.0), 4.5, "monk", true, Vector3(-154000.0, 2075.0, -26280.0)),
				_wp(Vector3(-153999.2, 2073.2, -26286.0), 3.5, "monk", true, Vector3(-154002.0, 2072.0, -26240.0)),
				_wp(Vector3(-154000.5, 2071.4, -26245.0), 5.0, "monk", true, bridge_n),
				_wp(Vector3(-154002.0, 2073.5, -26295.0), 4.0, "monk", true, Vector3(-154000.0, 2075.0, -26330.0)),
			],
		},
		{
			"id": "oid_spawn_pilgrim_1", "label": "Xanadu Highland Pilgrim at Roadside Shrine",
			"people": "xanadu", "tier": "town", "body": "mpfb_female", "seed": 5102,
			"role_act": "monk",
			"day": [
				_wp(Vector3(-154004.2, 2074.2, -26314.0), 7.5, "monk", true, Vector3(-154008.5, 2075.5, -26312.0)),
				_wp(Vector3(-154001.6, 2073.0, -26276.0), 5.0, "idle", true, Vector3(-154000.0, 2072.0, -26230.0)),
				_wp(Vector3(-154005.8, 2073.8, -26298.0), 6.5, "monk", true, Vector3(-153998.5, 2074.4, -26318.0)),
			],
		},
		{
			"id": "oid_spawn_scholar_1", "label": "Visiting Monk Scholar Approaching Longsong",
			"people": "jimjam", "tier": "visiting_monk_scholar", "body": "mpfb_female", "seed": 5103,
			"hold": {"L": "book"}, "role_act": "monk",
			"day": [
				_wp(Vector3(-153996.8, 2073.9, -26304.0), 5.5, "monk", true, Vector3(-154004.2, 2074.2, -26314.0)),
				_wp(Vector3(-153999.0, 2072.2, -26262.0), 4.5, "monk", true, bridge_n),
				_wp(Vector3(-154000.8, 2069.5, -26195.0), 5.0, "monk", true, bridge_n),
			],
		},
	]
	for sd_r in spawn_road_defs:
		out.append({
			"id": sd_r["id"], "label": sd_r["label"],
			"people": sd_r["people"], "tier": sd_r["tier"], "body": sd_r["body"], "seed": sd_r["seed"],
			"hold": sd_r.get("hold", {}), "role_act": sd_r["role_act"],
			"schedule_kind": "monastery",
			"schedules": {"day": sd_r["day"], "midday": sd_r["day"], "night": sd_r["day"]},
		})

	# --- Group B (9 NPCs): Stone River Bridge & Prayer-Wheel Avenue (`z_reg ~ -25860..-25580`) ---
	var bridge_ave_defs := [
		{
			"id": "ls_bridge_monk_1", "label": "Longsong Bridge Novice",
			"people": "historians", "tier": "novice", "body": "mpfb_male", "seed": 5201,
			"route": [
				_wp(Vector3(-154045.0, 2061.5, -25920.0), 4.0, "monk", true, bridge_n),
				_wp(bridge_n, 5.0, "monk", true, bridge_mid),
				_wp(bridge_mid, 6.0, "observe", true, _ls_reg(-80.0, 0.0, -310.0)),
				_wp(bridge_s, 4.5, "monk", true, great_gate),
			],
		},
		{
			"id": "ls_bridge_pilgrim_1", "label": "Xanadu Merchant-Pilgrim on the Bridge",
			"people": "xanadu", "tier": "guild", "body": "mpfb_female", "seed": 5202,
			"route": [
				_wp(bridge_mid + Vector3(-1.4, 0.0, 2.5), 6.5, "idle", true, _ls_reg(0.0, 42.0, 50.0)),
				_wp(bridge_s, 4.0, "idle", true, great_gate),
				_wp(great_gate, 5.5, "monk", true, chap_court_c),
			],
		},
		{
			"id": "ls_gate_warden_1", "label": "Mirror Gate Warden of the Order",
			"people": "historians", "tier": "warden", "body": "mpfb_male", "seed": 5203,
			"allow_outfit_weapons": true,
			"route": [
				_wp(great_gate + Vector3(-3.2, 0.0, -3.0), 9.0, "idle", true, bridge_s),
				_wp(great_gate + Vector3(3.2, 0.0, -3.0), 9.0, "idle", true, bridge_s),
			],
		},
		{
			"id": "ls_ave_monk_1", "label": "Prayer-Wheel Avenue History Monk",
			"people": "historians", "tier": "monk", "body": "mpfb_female", "seed": 5204,
			"route": [
				_wp(chap_court_c, 5.0, "monk", true, ave_1),
				_wp(ave_1, 5.5, "monk", true, _ls_reg(-8.0, -5.5, -148.0)),
				_wp(ave_2, 5.5, "monk", true, _ls_reg(8.0, -4.5, -118.0)),
				_wp(ave_3, 6.0, "monk", true, ave_top),
			],
		},
		{
			"id": "ls_ave_monk_2", "label": "Kora Prayer-Wheel Listener",
			"people": "historians", "tier": "listener", "body": "mpfb_male", "seed": 5205,
			"hold": {"R": "scroll"},
			"route": [
				_wp(ave_top, 6.5, "monk", true, _ls_reg(0.0, 40.0, 40.0)),
				_wp(ave_3 + Vector3(2.8, 0.0, 0.0), 5.0, "monk", true, ave_2),
				_wp(ave_1 + Vector3(2.8, 0.0, 0.0), 5.5, "monk", true, chap_court_c),
			],
		},
		{
			"id": "ls_ave_pilgrim_2", "label": "Highland Villager Turning Prayer Wheels",
			"people": "xanadu", "tier": "town", "body": "mpfb_male", "seed": 5206,
			"route": [
				_wp(great_gate + Vector3(1.5, 0.0, 5.0), 4.5, "monk", true, chap_court_c),
				_wp(ave_1, 6.0, "monk", true, ave_2),
				_wp(ave_2, 6.0, "monk", true, ave_3),
			],
		},
		{
			"id": "ls_ave_pilgrim_3", "label": "Qiblai Floral Envoy on the Avenue",
			"people": "xanadu", "tier": "rich", "body": "mpfb_female", "seed": 5207,
			"route": [
				_wp(ave_2 + Vector3(-2.5, 0.0, -4.0), 6.0, "idle", true, _ls_reg(0.0, 45.0, 50.0)),
				_wp(ave_top + Vector3(-2.4, 0.0, -3.0), 7.0, "observe", true, _ls_reg(0.0, 45.0, 50.0)),
				_wp(ave_3, 5.0, "idle", true, chap_court_c),
			],
		},
		{
			"id": "ls_ave_scholar_2", "label": "Visiting Skywatch Monk-Scholar",
			"people": "historians", "tier": "skywatch_visiting_scholar", "body": "mpfb_male", "seed": 5208,
			"hold": {"L": "book"},
			"route": [
				_wp(chap_court_w, 6.5, "monk", true, vow_stele),
				_wp(chap_gap_s, 0.0, "monk", true),
				_wp(chap_west_walk, 0.0, "monk", true),
				_wp(vow_stele_view, 8.0, "observe", true, vow_stele),
				_wp(chap_west_walk, 0.0, "monk", true),
				_wp(ave_1, 5.0, "monk", true, ave_top),
				_wp(chap_gap_s, 0.0, "monk", true),
			],
		},
		{
			"id": "ls_ave_cartographer", "label": "Order Cartographer on the Bridge Walk",
			"people": "historians", "tier": "cartographer", "body": "mpfb_female", "seed": 5209,
			"hold": {"R": "scroll"},
			"route": [
				_wp(bridge_s + Vector3(2.2, 0.0, -4.0), 6.5, "observe", true, bridge_mid),
				_wp(great_gate + Vector3(-1.5, 0.0, 6.0), 5.5, "monk", true, chap_court_c),
				_wp(chap_court_c, 0.0, "monk", true),
				_wp(chap_gap_s, 0.0, "monk", true),
				_wp(chap_east_walk, 0.0, "monk", true),
				_wp(tea_porch, 7.0, "idle", true, tea_rotunda),
				_wp(chap_east_walk, 0.0, "monk", true),
				_wp(chap_gap_s, 0.0, "monk", true),
				_wp(chap_court_c, 0.0, "monk", true),
				_wp(great_gate, 0.0, "monk", true),
			],
		},
	]
	for bd in bridge_ave_defs:
		var night_r: Array = [
			_wp(chap_court_c + Vector3(float((int(bd["seed"]) % 3) - 1) * 1.8, 0.0, 0.0), 8.0, "monk", true, ave_1),
			_wp(ave_1, 7.5, "monk", true, chap_court_c),
		]
		out.append({
			"id": bd["id"], "label": bd["label"],
			"people": bd["people"], "tier": bd["tier"], "body": bd["body"], "seed": bd["seed"],
			"hold": bd.get("hold", {}),
			"allow_outfit_weapons": bool(bd.get("allow_outfit_weapons", false)),
			"role_act": "monk",
			"schedule_kind": "monastery",
			"schedules": {"day": bd["route"], "midday": bd["route"], "night": night_r},
		})

	# --- Group C (12 NPCs): Hour-of-Day Simulation Schedules across Great Assembly Hall Courtyard,
	#     Chapterhouse Court, Tea Rotunda, and Hall of Hours! ---
	var monastery_defs := [
		{
			"id": "ls_monk_elder_1", "label": "Senior Elder Chronicler",
			"people": "historians", "tier": "elder", "body": "mpfb_male", "seed": 5301,
			"hold": {"L": "book"},
			"day": [_wp(asm_court_s, 8.0, "monk", false, asm_court_n), _wp(asm_court_w, 7.0, "monk", false, asm_court_e)],
			"midday": [_wp(asm_court_w + Vector3(2.0, 0.0, 4.0), 9.0, "idle", false, asm_court_e), _wp(asm_court_n, 6.5, "monk", false, asm_court_s)],
			"night": [_wp(asm_court_s + Vector3(-3.0, 0.0, -2.5), 8.5, "observe", false, asm_court_n), _wp(asm_court_w, 7.5, "observe", false, asm_court_e)],
		},
		{
			"id": "ls_monk_abbot_1", "label": "Abbot-Chronicler of the Debate Court",
			"people": "historians", "tier": "abbot_chronicler", "body": "mpfb_female", "seed": 5302,
			"day": [_wp(asm_court_e, 8.5, "monk", false, asm_court_w), _wp(asm_court_n, 7.0, "monk", false, asm_court_s)],
			"midday": [_wp(asm_court_n + Vector3(3.5, 0.0, 2.5), 9.0, "idle", false, asm_court_s), _wp(asm_court_e, 6.5, "monk", false, asm_court_w)],
			"night": [_wp(asm_court_s + Vector3(3.0, 0.0, -3.0), 9.0, "monk", false, asm_court_n), _wp(asm_court_e, 7.5, "monk", false, asm_court_s)],
		},
		{
			"id": "ls_monk_chrono_1", "label": "Chrono-Monk Master of Hours",
			"people": "historians", "tier": "chronomonk", "body": "mpfb_male", "seed": 5303,
			"day": [_wp(hours_terrace, 7.5, "monk", false, hours_door), _wp(hours_door, 8.0, "observe", false, hours_inner)],
			"midday": [_wp(hours_door + Vector3(-1.8, 0.0, -2.0), 7.5, "monk", false, hours_inner), _wp(hours_terrace + Vector3(1.5, 0.0, 1.5), 6.5, "monk", false, hours_door)],
			"night": [_wp(hours_inner, 9.5, "observe", false, hours_door), _wp(hours_terrace, 8.0, "observe", false, hours_inner)],
		},
		{
			"id": "ls_monk_chrono_2", "label": "Chrono-Monk Sister of the Bell",
			"people": "historians", "tier": "chronomonk", "body": "mpfb_female", "seed": 5304,
			"day": [_wp(hours_door + Vector3(2.4, 0.0, -2.5), 7.0, "monk", false, hours_inner), _wp(hours_terrace + Vector3(2.0, 0.0, 2.0), 6.5, "monk", false, hours_door)],
			"midday": [_wp(hours_terrace + Vector3(-1.5, 0.0, 2.5), 8.5, "idle", false, hours_door), _wp(hours_door, 6.5, "idle", false, hours_inner)],
			"night": [_wp(hours_door + Vector3(2.4, 0.0, -2.5), 8.5, "observe", false, hours_inner), _wp(hours_terrace + Vector3(2.0, 0.0, 2.0), 7.5, "monk", false, hours_door)],
		},
		{
			"id": "ls_monk_astro_1", "label": "Longsong Astronomer-Monk",
			"people": "historians", "tier": "astronomer_monk", "body": "mpfb_male", "seed": 5305,
			"hold": {"R": "scroll"},
			"day": [_wp(hours_terrace + Vector3(-2.2, 0.0, -2.0), 8.0, "observe", false, hours_door), _wp(hours_inner + Vector3(1.8, 0.0, -1.5), 8.0, "observe", false, hours_door)],
			"midday": [_wp(hours_door + Vector3(-2.0, 0.0, -1.5), 7.0, "monk", false, hours_inner), _wp(hours_terrace, 8.5, "observe", false, hours_door)],
			"night": [_wp(hours_terrace, 9.5, "observe", false, _ls_reg(40.0, 110.0, 80.0)), _wp(hours_door, 8.0, "observe", false, hours_inner)],
		},
		{
			"id": "ls_monk_tea_1", "label": "Tea Rotunda Lay Brother",
			"people": "historians", "tier": "servant", "body": "mpfb_male", "seed": 5306,
			"hold": {"L": "cup"},
			"day": [_wp(tea_rotunda + Vector3(-1.8, 0.0, -1.5), 8.0, "idle", true, tea_porch), _wp(tea_porch, 6.5, "market", true, tea_rotunda)],
			"midday": [_wp(tea_rotunda, 9.0, "market", true, tea_porch), _wp(chap_east_walk, 6.0, "idle", true, tea_rotunda)],
			"night": [_wp(tea_rotunda + Vector3(1.2, 0.0, 1.2), 9.0, "fire", true, tea_porch), _wp(tea_porch, 7.5, "idle", true, tea_rotunda)],
		},
		{
			"id": "ls_monk_tea_2", "label": "Viridian Guest Tea-Monk",
			"people": "xanadu", "tier": "monk_viridian", "body": "mpfb_female", "seed": 5307,
			"hold": {"L": "cup"},
			"day": [_wp(tea_rotunda + Vector3(1.8, 0.0, 1.4), 8.5, "idle", true, tea_rotunda), _wp(chap_east_walk, 7.0, "monk", true, ave_1)],
			"midday": [_wp(tea_rotunda + Vector3(-1.5, 0.0, 2.0), 9.0, "idle", true, tea_rotunda), _wp(tea_porch, 7.0, "monk", true, tea_rotunda)],
			"night": [_wp(chap_east_walk, 8.0, "monk", true, chap_gap_s), _wp(tea_porch, 8.0, "fire", true, tea_rotunda)],
		},
		{
			"id": "ls_monk_novice_1", "label": "Debate Court Novice",
			"people": "historians", "tier": "novice", "body": "mpfb_female", "seed": 5308,
			"day": [_wp(asm_court_s + Vector3(-4.2, 0.0, -5.0), 6.5, "monk", false, asm_court_e), _wp(asm_court_e + Vector3(-3.0, 0.0, 3.0), 6.5, "monk", false, asm_court_w)],
			"midday": [_wp(asm_court_n + Vector3(4.5, 0.0, 2.0), 7.5, "idle", false, asm_court_s), _wp(asm_court_w + Vector3(3.0, 0.0, 2.0), 8.0, "idle", false, asm_court_n)],
			"night": [_wp(asm_court_w + Vector3(2.0, 0.0, -2.0), 8.5, "monk", false, asm_court_s), _wp(asm_court_s, 7.5, "monk", false, asm_court_n)],
		},
		{
			"id": "ls_monk_novice_2", "label": "Chapterhouse Novice Scribe",
			"people": "historians", "tier": "novice", "body": "mpfb_male", "seed": 5309,
			"hold": {"L": "book"},
			"day": [_wp(chap_court_w, 7.0, "monk", true, chap_court_e), _wp(chap_court_c, 6.0, "monk", true, ave_1)],
			"midday": [_wp(tea_porch, 8.0, "idle", true, tea_rotunda), _wp(chap_east_walk, 6.5, "monk", true, chap_gap_s)],
			"night": [_wp(chap_court_w, 8.5, "monk", true, chap_court_c), _wp(ave_1, 7.0, "monk", true, chap_court_c)],
		},
		{
			"id": "ls_monk_printer_1", "label": "Woodblock Printer-Monk",
			"people": "historians", "tier": "printer_artisan", "body": "mpfb_female", "seed": 5310,
			"day": [_wp(vow_stele_view, 7.5, "idle", true, vow_stele), _wp(chap_west_walk, 0.0, "monk", true), _wp(chap_gap_s, 0.0, "monk", true), _wp(ave_1 + Vector3(-3.0, 0.0, -4.0), 6.0, "monk", true, chap_court_c), _wp(chap_gap_s, 0.0, "monk", true), _wp(chap_west_walk, 0.0, "monk", true)],
			"midday": [_wp(tea_porch, 8.5, "idle", true, tea_rotunda), _wp(chap_east_walk, 6.5, "idle", true, ave_1)],
			"night": [_wp(chap_east_walk, 8.5, "monk", true, tea_rotunda), _wp(tea_porch, 7.5, "fire", true, tea_rotunda)],
		},
		{
			"id": "ls_monk_keeper_1", "label": "Keeper of the Sealed Register",
			"people": "historians", "tier": "keeper", "body": "mpfb_male", "seed": 5311,
			"hold": {"L": "lantern"},
			"day": [_wp(asm_court_n + Vector3(0.0, 0.0, 4.0), 7.5, "monk", false, asm_court_s), _wp(asm_court_w + Vector3(3.0, 0.0, -3.0), 7.0, "monk", false, asm_court_e)],
			"midday": [_wp(asm_court_s + Vector3(3.5, 0.0, -4.0), 8.0, "monk", false, asm_court_n), _wp(asm_court_e, 7.0, "monk", false, asm_court_w)],
			"night": [_wp(asm_court_n + Vector3(-3.0, 0.0, 3.0), 9.0, "observe", false, asm_court_s), _wp(asm_court_s, 8.0, "monk", false, asm_court_n)],
		},
		{
			"id": "ls_monk_sweeper_1", "label": "Brother Sweeper of the Avenue",
			"people": "historians", "tier": "monk", "body": "mpfb_male", "seed": 5312,
			"day": [_wp(ave_1 + Vector3(-2.6, 0.0, 0.0), 7.0, "monk", true, ave_2), _wp(ave_2 + Vector3(-2.6, 0.0, 0.0), 7.0, "monk", true, ave_3), _wp(ave_3 + Vector3(-2.6, 0.0, 0.0), 7.0, "monk", true, ave_top)],
			"midday": [_wp(tea_rotunda + Vector3(0.0, 0.0, -2.0), 9.5, "idle", true, tea_porch), _wp(chap_east_walk, 0.0, "monk", true), _wp(chap_gap_s, 0.0, "monk", true), _wp(chap_court_c, 6.5, "monk", true, ave_1), _wp(chap_gap_s, 0.0, "monk", true), _wp(chap_east_walk, 0.0, "monk", true)],
			"night": [_wp(tea_porch, 9.0, "fire", true, tea_rotunda), _wp(chap_east_walk, 0.0, "monk", true), _wp(chap_gap_s, 0.0, "monk", true), _wp(chap_court_c, 7.5, "monk", true, great_gate), _wp(chap_gap_s, 0.0, "monk", true), _wp(chap_east_walk, 0.0, "monk", true)],
		},
	]
	for md in monastery_defs:
		out.append({
			"id": md["id"], "label": md["label"],
			"people": md["people"], "tier": md["tier"], "body": md["body"], "seed": md["seed"],
			"hold": md.get("hold", {}),
			"role_act": "monk",
			"schedule_kind": "monastery",
			"schedules": {"day": md["day"], "midday": md["midday"], "night": md["night"]},
		})

	return out


# ---------------------------------------------------------------------------
# 3. SEQUENTIAL & TIME-OF-DAY REACTIVE NPC DIALOGUE TABLE (`KratorNpcTalk`)
# ---------------------------------------------------------------------------

func refresh_npc_talk_lines(e: Dictionary) -> void:
	if e.is_empty() or external_sim_driven:
		return
	var sched := _select_schedule_key(e, current_hour)
	e["active_sched"] = sched
	var variants: Dictionary = e.get("talk_variants", {}) if e.get("talk_variants") is Dictionary else {}
	var base_arr: Array = e.get("talk_base_lines", []) if e.get("talk_base_lines") is Array else []
	if variants.has(sched) and (variants[sched] as Array).size() > 0:
		e["talk_lines"] = variants[sched]
	elif sched == "midday" and variants.has("day") and (variants["day"] as Array).size() > 0:
		e["talk_lines"] = variants["day"]
	elif not base_arr.is_empty():
		e["talk_lines"] = base_arr


static var _dialogue_db_cache: Dictionary = {}


static func _lookup_dialogue_spec(npc_id: String) -> Dictionary:
	if _dialogue_db_cache.is_empty():
		_dialogue_db_cache = _build_dialogue_db()
	return _dialogue_db_cache.get(npc_id, {}) as Dictionary


static func _build_dialogue_db() -> Dictionary:
	return {
		# Ambro — Summit & Sacred Hearth Astronomer-Priest
		"sw_priest_summit": {
			"talk_name": "Ambro",
			"day": [
				"I am Ambro, Astronomer-Priest of Skywatch. Even under full daylight, our summit brass holds the meridian true across three thousand eight hundred meters of thin air.",
				"Return to the Sacred Hearth on auspicious nights of the Count when the six Moons climb clear of the ridge—I will gladly explain their spheres!",
			],
			"night": [
				"Peace of the Six Spheres upon you, traveler! I am Ambro—tonight the moons of Krator weave an auspicious figure above our Mesa.",
			],
		},

		# --- 1A. Skywatch Citadel, Observatory, Grand Stairs & Sacred Hearth (`15 NPCs`) ---
		"sw_astro_royal_1": {
			"talk_name": "Senior Astrologer Vasanti",
			"day": [
				"By daylight we cross-check last night's transit timings against the Ephemeris Library's three-century Jamtōkku block-seals.",
				"A fraction of an arcsecond looks harmless on paper until a sea-captain steers by it six months later.",
				"Come find me by the Sacred Hearth after sundown when Vīkku and Thartīn clear Giant's limb.",
			],
			"night": [
				"Hold your lantern low before you climb—one stray glare spoils an hour of dark-adapted sight on the upper deck.",
				"Tonight Vīkku and Thartīn cross the limb of Giant within four minutes of the old Jamtōkku tables.",
				"Three hundred years of brass and glass, and the moons still keep us honest.",
			],
		},
		"sw_monk_visit_1": {
			"talk_name": "Brother Jamyang · Visiting Monk",
			"day": [
				"At Longsong we measure time by what must be slowed; up here at three thousand eight hundred meters, you measure it by six moons racing at once.",
				"My abbot sent me to reconcile your Thartīn eclipse ledger against our Hall of Hours chronicle in the Ephemeris Scriptorium.",
			],
			"night": [
				"Warm your hands at the Sacred Hearth first—ink freezes right in the nib above the second stair landing!",
				"At Longsong we measure time by what must be held still; under Skywatch's night sky, six moons turn the heavens like a clockwork loom.",
				"My abbot sent me to match your Thartīn eclipse tables to our Hall of Hours chronicle.",
			],
		},
		"sw_ephem_1": {
			"talk_name": "Ephemerist Madhava",
			"day": [
				"Do not trust yesterday's almanac for Dē—twelve hours round Giant means she rises twice before a mule caravan clears the pass.",
				"All afternoon in the Scholars' Cloister we reduce parallax tables so the evening watch starts clean.",
			],
			"night": [
				"Do not trust yesterday's almanac for Dē—twelve hours round Giant means she rises twice before a mule caravan clears the pass.",
				"See the shuttered red glass on my lamp? Enough glow to read a vernier scale by the fire, never enough to blind a refractor.",
			],
		},
		"sw_priest_1": {
			"talk_name": "Priestess Chandrika",
			"day": [
				"Inside the Six-Moons Sanctuary our bronze oil lamps mirror the day's orbital longitudes even when clouds veil the ridge.",
				"Look up before you bow—calculation is our liturgy here.",
			],
			"night": [
				"The Sacred Hearth has not gone cold since the first plumb-line was dropped from the mesa crown.",
				"When Kampaniyan hangs sixty degrees behind in the Trojan hollow, we chant the birth-hour names over the coals.",
				"Look up before you bow—calculation is our liturgy here.",
			],
		},
		"sw_helio_1": {
			"talk_name": "Heliographer Nila",
			"day": [
				"By day I project the sun's disc onto smoked mica to chart flare-groups before they disturb the upper air.",
				"From this south torana parapet you stand above a full negative horizon—every star and storm sets below our feet.",
			],
			"night": [
				"By day I trace sunspots on smoked mica; by night I watch Giant's shadow swallow Tū-Dē like a snuffed wick.",
				"From this torana parapet you have a full negative horizon—even the low stars set below our sandals.",
			],
		},
		"sw_monk_visit_2": {
			"talk_name": "Sister Choden · Star-Chronicler",
			"lines": [
				"Your Jamtōkku block-seals record a double transit of Rastu and Sindar in the very week our Order sealed the Seventh Door.",
				"History without ephemerides is rumor; stars do not flatter kings.",
			],
		},
		"sw_priest_2": {
			"talk_name": "Priest Devaraj",
			"day": [
				"Even at midday someone tends the Sacred Hearth coals so climbers coming up from Karavan-Pet find living fire.",
				"Count the risers on the Grand Canyon Stairway if your breath gives out—one step for each day of the half-year.",
			],
			"night": [
				"Count the risers on the Grand Canyon Stairway if your breath gives out—one step for each day of the half-year.",
				"At syzygy, when five moons pull together, even the artesian basins under the rock arch surge an inch higher.",
			],
		},
		"sw_astro_royal_2": {
			"talk_name": "Master Vaidyanath",
			"day": [
				"Afternoons belong to camel-hair brushes and lens tissue—mountain dust is the sworn enemy of crown flint.",
				"Come back to the East Terrace after twilight and I'll let you sight Dē's sulfur plumes through the Lunar Refractor yourself.",
			],
			"night": [
				"Step right up to the Lunar Refractor eyepiece—press your brow to the brass cup and let your eye settle.",
				"You can make out the volcanic plumes on Dē and the vitriol cloud-bands on Fōr-Dē with the naked doublet tonight.",
				"Just don't lean on the counterweight arm; I spent all dusk zeroing the right-ascension worm gear.",
			],
		},
		"sw_ephem_2": {
			"talk_name": "Ephemerist Rohini",
			"lines": [
				"Seven helical minarets ring the mesa spur, each locked to an extreme azimuth—solstices, lunar standstills, and Giant's pole.",
				"Toggle the celestial sightline beams if you want to see the Priory's geometry laid bare across the sky.",
			],
		},
		"sw_helio_2": {
			"talk_name": "Apprentice Suryan",
			"day": [
				"I'm checking the wind-astrolabe bearings before the evening katabatic gusts roll down off the summit.",
				"Once twilight deepens, Vēlu climbs clear of the glare—brightest world in the system.",
			],
			"night": [
				"The Master lets me tend the Apprentice Refractor whenever Vēlu climbs clear of the twilight haze.",
				"Through the hundred-and-twenty-millimeter lens, her pale cloud-shroud shines like polished sea-shell.",
			],
		},
		"sw_monk_visit_3": {
			"talk_name": "Sister Dechen · Almanac-Scribe",
			"lines": [
				"I came up with the Qiblai tea train expecting quiet cloisters, and found forty astronomers arguing over a third of an arcsecond.",
				"Honestly, it feels just like the Debate Court back home in Oidong—only colder.",
			],
		},
		"sw_ephem_3": {
			"talk_name": "Ephemerist Karthik",
			"lines": [
				"Listen through the rotunda flagstones—you can hear the escapement teeth driving the Grand Mechanical Orrery below us.",
				"Every brass arm inside turns in live lockstep with the real moons overhead.",
			],
		},
		"sw_priest_3": {
			"talk_name": "Cantor Savitri",
			"lines": [
				"Seven sister worlds round our sun: scorched Āshu, twin Rastu and Sindar, bright Vēlu, banded Kraun, cyan Furostu, and tilted Vandiraru.",
				"We sing their mean motions so novices never drop a decimal when copying the tables.",
			],
		},
		"sw_astro_royal_3": {
			"talk_name": "Keeper Meenakshi · Raja's Eye",
			"day": [
				"Even with the dome shuttered against noon glare, we balance the twenty-two-meter tube to a thumb's touch.",
				"Flint and crown blanks were hauled up the pass in yak-felt cradles and ground for eleven seasons on this summit.",
				"Return at nightfall and look through the Raja's Eye—nothing in Krator sees farther.",
			],
			"night": [
				"Twenty-two meters of focal length in a single counterpoised tube—the Raja's Eye resolves the Great Red Storm on Kraun and the ice ring of Furostu.",
				"Flint and crown blanks hauled up the pass in yak-felt cradles, ground for eleven seasons on this very summit.",
				"Take a look through the ocular; nothing in Krator sees farther.",
			],
		},
		"sw_helio_3": {
			"talk_name": "Heliographer Keshav",
			"day": [
				"Wind never really stops on the high catwalk, yet the basalt pier anchored into the spire core doesn't tremor a hair's breadth.",
				"From up here you can trace the whole caravan road winding out of Karavan-Pet.",
			],
			"night": [
				"Wind never really stops on the crown catwalk, yet the basalt pier under the dome doesn't tremor a hair's breadth.",
				"Look down toward Karavan-Pet—their hooded bazaar lanterns look like a fallen constellation of their own.",
			],
		},

		# --- 1B. Skywatch Karavan-Peṭ Caravan Town (`18 NPCs`) ---
		"sw_chai_barista": {
			"talk_name": "Ustad Chotu · Chai-Wallah",
			"day": [
				"Step right up to the samovars, traveler—fresh masala chai steeped with crushed cardamom, star-anise, and high-pasture cream!",
				"Grab one of the carved booths once your cup's full; we moved the timber columns back to the bay piers so even a loaded muleteer can stretch out.",
			],
			"night": [
				"Both brass samovars stay roaring till the dawn watch comes down off the Spire!",
				"Take a clay cup of ginger-saffron chai between your palms—nothing thaws mountain frost faster.",
			],
		},
		"sw_town_weaver_1": {
			"talk_name": "Padma · Kalamkari Weaver",
			"day": [
				"Black dome-velvet for the telescope shutters, madder-and-indigo kalamkari for the warm cloisters!",
				"Astronomers complain about stray starlight, so we weave the baffle cloth tight enough to hold water.",
			],
			"night": [
				"Loom's tied off till sunrise—my fingers stiffen once the mountain frost settles into the bazaar.",
				"Come warm yourself by the Chai Tavern loggia; the weavers always claim the windward bench.",
			],
		},
		"sw_town_weaver_2": {
			"talk_name": "Ananth · Lotus-Silk Factor",
			"lines": [
				"Three bales of lotus-stem silk bound for Xanadu, traded straight for optical fluorite and fine sheet-brass.",
				"Feel the selvedge—cool in the low valleys, warm enough for a night watch on the mesa.",
			],
		},
		"sw_town_weaver_3": {
			"talk_name": "Lakshmi · Banner Weaver",
			"lines": [
				"Every New Fire festival the Priory hangs fresh six-moon banners from the seven helical minarets.",
				"Mountain ultraviolet bleaches cheap dye in a month; only crushed cochineal and lapis hold fast up here.",
			],
		},
		"sw_town_spice_1": {
			"talk_name": "Tariq · Saffron Factor",
			"day": [
				"Saffron from the high terraces, star-anise from the eastern lowlands—smell that before the pass wind steals it!",
				"Half my stock goes straight into the Chai Tavern's copper cauldrons once sundown hits.",
			],
			"night": [
				"Told you half my saffron ends up in the tavern kettle—taste that broth and tell me I'm wrong!",
				"Nothing beats trading invoices by brazier-light while the moons silver the spire.",
			],
		},
		"sw_town_spice_2": {
			"talk_name": "Kaveri · Cardamom Merchant",
			"lines": [
				"Green cardamom pods keep a traveler's lungs clear above three thousand meters.",
				"Chew two before you tackle the Grand Canyon Stairway—you'll thank me at the top landing.",
			],
		},
		"sw_town_spice_3": {
			"talk_name": "Govind · Resin Purveyor",
			"lines": [
				"Clear pine pitch and optical balsam for cementing lens doublets, plus goldroot for aching knees.",
				"Whether you're grinding glass or driving pack-mules, Karavan-Pet has your cure.",
			],
		},
		"sw_town_gardener_1": {
			"talk_name": "Tulasi · Lotus Gardener",
			"lines": [
				"People marvel that frost-lotus blooms this high—the secret is the warm artesian spring feeding the plunge pools.",
				"Even when rime coats the bazaar roofs, the upper basins steam at dawn.",
			],
		},
		"sw_town_gardener_2": {
			"talk_name": "Balan · Basin Orchardist",
			"lines": [
				"Cedar windbreaks and sheltered rock niches let us coax cherry blossoms out of sheer mountain stone.",
				"Just mind the stepped channels when you walk—every drop from the waterfall feeds the town.",
			],
		},
		"sw_town_cempu_1": {
			"talk_name": "Rajan · Upland Chai-Seller",
			"day": [
				"Fresh morning kettle—yak butter, crushed ginger, black leaf, and a pinch of green cardamom!",
				"Take a cup for the road before the noon caravan clogs Mirkettu-Mārkettu.",
			],
			"night": [
				"Boiling night-watch masala chai—step in close to the tavern coals before your eyelashes frost over!",
				"Astrologers, History Monks, Qiblai drovers: nobody stays proud once the pass wind hits their toes.",
			],
		},
		"sw_town_cempu_2": {
			"talk_name": "Devaki · Karavan-Pet Townsfolk",
			"lines": [
				"Born under the shadow of the Spire, and I still stop in the street when all six moons clear the ridge together.",
				"If you're looking for lodging, the Caravanserai courtyard on the east side still has dry stalls.",
			],
		},
		"sw_town_cempu_3": {
			"talk_name": "Murugan · Pass Muleteer",
			"lines": [
				"Twelve switchbacks down to the timberline, and my lead jenny knows every loose flagstone in the dark.",
				"Never travel the high ridge on a moonless eclipse unless your lantern wick is trimmed.",
			],
		},
		"sw_town_xanadu_1": {
			"talk_name": "Factor Shen · Xanadu Guild",
			"lines": [
				"Brick tea from the Oidong terraces and raw silk from Xanadu—forty-two days on the hoof to reach Mirkettu-Mārkettu.",
				"Our sea-factors buy the Priory's syzygy tables in bulk; accurate tide forecasts save whole merchant fleets.",
			],
		},
		"sw_town_xanadu_2": {
			"talk_name": "Lady Meilin · Qiblai Merchant",
			"day": [
				"Inspecting celadon glazes under high-altitude sunlight is unforgiving—every hairline crazing shows at once.",
				"Fortunately the Priory's optics guild pays handsomely for flawless porcelain insulator rings.",
			],
			"night": [
				"In Qiblai our south avenue hums with electric lamps all night, yet here they hood the whole bazaar so priests can court faint planets.",
				"Strange custom—though I confess, I had never truly seen the Milky Band until tonight.",
			],
		},
		"sw_town_xanadu_3": {
			"talk_name": "Drover Bao · Qiblai Train",
			"lines": [
				"Unloaded six crates of celadon bowls without a single chip, and my boots aren't leaving this courtyard till thaw.",
				"If a History Monk offers to spar with you for warmth, decline—those folks hit like falling masonry.",
			],
		},
		"sw_town_monk_1": {
			"talk_name": "Sister Nyima · Monk-Pilgrim",
			"lines": [
				"I paused in the bazaar for fresh gall-ink before presenting my letter at the Priory gate.",
				"Two great houses on two high rocks—Longsong keeps what has been, Skywatch charts what must come round again.",
			],
		},
		"sw_town_guard_1": {
			"talk_name": "Havildar Vikram · Gate Watch",
			"day": [
				"Outer Gate's open to all peaceful trade—keep pack-trains to the right of the center drain!",
				"Declare any mirrors, signal flares, or unhooded arc-lamps at the guardhouse.",
			],
			"night": [
				"Night watch is set: Observatory decree forbids unhooded beams aimed above the mesa rim after dusk.",
				"Keep your flame shielded and the Chai Tavern will pour you warm enough.",
			],
		},
		"sw_town_guard_2": {
			"talk_name": "Naik Sunita · Bazaar Patrol",
			"lines": [
				"Keep the center flagstones clear for loaded mules, friend, and settle loud bargains inside the Caravanserai arch.",
				"Quiet streets below make for clear sightings above.",
			],
		},

		# --- 2A. Oidong Valley Approach Road & Roadside Shrine (`3 NPCs`) ---
		"oid_spawn_monk_1": {
			"talk_name": "Courier Brother Sonam",
			"lines": [
				"Follow the valley road south along the gorge—when you hear the Bīruk al-Ghaym roaring under stone arches, you've reached Longsong's bridge.",
				"I carry dispatches from Strongbow's canyon gate; the Abbot-Chronicler reads the valley's news before the morning bell.",
			],
		},
		"oid_spawn_pilgrim_1": {
			"talk_name": "Yulan · Highland Pilgrim",
			"lines": [
				"Leave a dry pebble or a sprig of frost-oat on the wayside cairn for safe footing across the cataract.",
				"They say inside the monastery's upper garden, water drops hang still in mid-air as a lesson in patience.",
			],
		},
		"oid_spawn_scholar_1": {
			"talk_name": "Sister Kalpana · Visiting Scholar",
			"lines": [
				"All the way from Skywatch's high spire to the History Monks' rock—my knees know every meter of the High Rift.",
				"See how Longsong builds in dressed granite and white limewash alone? Built to outlast the ages.",
			],
		},

		# --- 2B. Stone River Bridge, Great Gate & Prayer-Wheel Avenue (`9 NPCs`) ---
		"ls_bridge_monk_1": {
			"talk_name": "Novice Tashi",
			"day": [
				"Five hundred and fifty cubic meters a second rushing beneath this arch—the Bīruk al-Ghaym never sleeps.",
				"My master told me to listen to the river until I can hear each drop separately. I've been here since Tuesday.",
			],
			"night": [
				"Even in the dark you can feel the river drumming up through the Chapterhouse flagstones.",
				"Just two more cups of tea at the Rotunda and I swear I'll hear those individual drops tomorrow.",
			],
		},
		"ls_bridge_pilgrim_1": {
			"talk_name": "Merchant-Pilgrim Lin",
			"lines": [
				"Look up at the Red Palace crowning the White above the cliff—no wonder caravans spot it half a day up-valley.",
				"We bring woad and yak-butter for the house's lamps, and carry home the Order's printed almanacs.",
			],
		},
		"ls_gate_warden_1": {
			"talk_name": "Warden Kelsang · Mirror Gate",
			"lines": [
				"Pass in peace through the Great Gate: the Chapterhouse Court, Tea Rotunda, and Debate Court stand open to travelers.",
				"Beyond the Red Palace's lower stair lies the Closed Ward—one door, one warden, and no unsealed footstep.",
			],
		},
		"ls_ave_monk_1": {
			"talk_name": "Sister Yangchen · History Monk",
			"lines": [
				"Walk the kora clockwise and set the brass cylinders spinning with your right palm.",
				"Each wheel holds ten thousand woodblock strips—half prayers for the living, half containment tallies so nothing forgotten slips free.",
			],
		},
		"ls_ave_monk_2": {
			"talk_name": "Listener Phuntsok",
			"lines": [
				"A Listener's task is to oil the spindles and note if any prayer wheel turns against the hand.",
				"If one ever rings backward, do not touch it—walk straight to a Keeper.",
			],
		},
		"ls_ave_pilgrim_2": {
			"talk_name": "Dawa · Shar Hamlet Farmer",
			"lines": [
				"Our hamlet of Shar works the east frost-oat and emmer strips just outside the monastery wall.",
				"Whenever a brass prayer wheel squeaks, my grandmother swears an old century is clearing its throat.",
			],
		},
		"ls_ave_pilgrim_3": {
			"talk_name": "Envoy Qiao · Qiblai",
			"lines": [
				"The mosaic bands and carved glyph lintels on these gate pylons are unlike anything in the coastal cities.",
				"Even the electric lamps along the avenue dim respectfully beside the butter-lamp shrines.",
			],
		},
		"ls_ave_scholar_2": {
			"talk_name": "Brother Norbu · Monk-Scholar",
			"lines": [
				"Read the Stele of the Order's Vow beside the twin reflecting pools: 'To record without ornament; to hold what cannot yet be unmade.'",
				"Eight spokes round an hourglass—every house of our Order answers to that single mark.",
			],
		},
		"ls_ave_cartographer": {
			"talk_name": "Cartographer Sister Yeshe",
			"lines": [
				"Gravel bars shift every eighty-four-day year; if we don't resurvey the valley road each spring, our own maps turn to fable.",
				"The Tea Rotunda across the court keeps a hot salted kettle if the gorge mist chilled your hands.",
			],
		},

		# --- 2C. Great Assembly Debate Court, Chapterhouse Court, Tea Rotunda & Hall of Hours (`12 NPCs`) ---
		"ls_monk_elder_1": {
			"talk_name": "Elder Chronicler Gyatso",
			"day": [
				"Six hundred monks in this house, and no two agree on the footnotes to the Third Cataclysm.",
				"When a young brother claps his palms in the Debate Court, he must cite chapter, leaf, and witness—or yield the stone.",
			],
			"midday": [
				"Even fierce doctrinal disputes pause when the midday tea-bell echoes off the Chapterhouse pools.",
				"A dry throat never won an argument over primary sources.",
			],
			"night": [
				"At night the Hall of Hours grows quiet enough to hear the great pendulum counting seconds over the sleeping valley.",
				"Every hour we save up here buys peace for the villages along the Bīruk al-Ghaym.",
			],
		},
		"ls_monk_abbot_1": {
			"talk_name": "Abbot-Chronicler Palden",
			"day": [
				"Welcome to the Debate Court, traveler. Up here in the light we sift memory into ink; sixty-two meters beneath our sandals, the Procrastinator turns to keep worse things still.",
				"Speak plainly and walk lightly—time is thin in old places.",
			],
			"night": [
				"Butter lamps in the windows, stars above the terracotta cones, and the three keepers walking the wheel far below.",
				"Rest easy within these walls, traveler—the Order keeps the watch.",
			],
		},
		"ls_monk_chrono_1": {
			"talk_name": "Master Dorje · Chrono-Monk",
			"combat_preset": "monk_vs_monk",
			"day": [
				"Between one heartbeat and the next there is room enough to step aside, parry, and pour a cup of tea.",
				"At drill in the ward, novices strike at where I stood instead of where the second is taking me.",
				"Care to test your poise and timing window? Step into the Kenshi+ sparring ring with us! [Press K]",
			],
			"night": [
				"Night watch at the Hall of Hours sharpens the ear—you learn to parry a blow by the whisper of a sleeve.",
				"In Keepwell's discipline, poise is breath: guard it well and even a master's kick glances off.",
				"Whenever you're ready for a Monk vs Monk bout on the brass ring, say the word! [Press K]",
			],
		},
		"ls_monk_chrono_2": {
			"talk_name": "Sister Dolma · Chrono-Monk",
			"combat_preset": "monk_vs_monk",
			"day": [
				"Hear the Eastern Watch bell? Its bronze carries the cadence from the Debate Court down to the farthest yak pasture.",
				"Watch my shoulders, not my sleeves—a clean timed deflection costs zero poise and opens an instant riposte.",
				"Ready for a friendly Order duel in the Kenshi+ combat ring? [Press K]",
			],
			"midday": [
				"Midday tea in the Rotunda is half our training—loosens the tendons after morning roundhouse drills!",
				"Finish your bowl and come test your guard against ours in the sparring ring. [Press K]",
			],
			"night": [
				"Under lantern-light the impatient fighter telegraphs every lunge a fifth of a second early.",
				"Step onto the monastic sparring ring if you'd like to put that 220-millisecond parry window to the test! [Press K]",
			],
		},
		"ls_monk_astro_1": {
			"talk_name": "Astronomer-Monk Rinchen",
			"day": [
				"The great dial on the Hall of Hours faces straight down the Oidong Valley so every farmer in Nub and Shar can read the season.",
				"Four seasons of three weeks each—eighty-four days from frost-ploughing back to winter stubble.",
			],
			"night": [
				"Skywatch has higher air, I'll grant them, but our roof observatory still catches Thartīn clearing the canyon rim to the second.",
				"Every star-sighting anchors the Order's calendar against drift beneath the rock.",
			],
		},
		"ls_monk_tea_1": {
			"talk_name": "Lay Brother Pemba · Tea Rotunda",
			"day": [
				"Sit under the eight posts and rest your pack—monastery tea is free to pilgrim, factor, and warden alike.",
				"Upper-terrace leaf churned with highland yak butter and rock salt; one bowl puts the climb right back in your legs.",
			],
			"night": [
				"We keep the Tea Rotunda brazier banked till the last night-watch monk comes off the avenue.",
				"Take a warm bowl between your palms—valley mist bites deep after moonrise.",
			],
		},
		"ls_monk_tea_2": {
			"talk_name": "Sister Mingzhu · Viridian Tea-Monk",
			"lines": [
				"In our Viridian houses we steep clear green leaf in silence; Longsong's brothers salt-churn theirs until it could float a horseshoe.",
				"Still—watching the Chapterhouse reflecting pools steam at dusk, I've grown rather fond of it.",
			],
		},
		"ls_monk_novice_1": {
			"talk_name": "Novice Chime",
			"lines": [
				"Don't distract me—Elder Gyatso challenged my dating of the Iziz Vassal Treaties and my rebuttal is due in three bells!",
				"Wait… was Pylon chartered before or after the river shifted?",
			],
		},
		"ls_monk_novice_2": {
			"talk_name": "Novice Scribe Karma",
			"lines": [
				"My fingers are stained blue to the knuckles from grinding woad for the Order's margin seals.",
				"Three more clean folios without an ink-blot and the Printer-Monk says I may graduate from copying grain tallies.",
			],
		},
		"ls_monk_printer_1": {
			"talk_name": "Printer-Monk Sister Lhamo",
			"lines": [
				"Chalice-grass and willow-bark paper from our own mill leat, pressed onto seasoned pearwood blocks.",
				"Stone steles anchor truth to one courtyard; a printed sheet carries it across every pass in Krator.",
			],
		},
		"ls_monk_keeper_1": {
			"talk_name": "Keeper Wangchuk · Sealed Register",
			"day": [
				"Four words govern the lower ledger: STILL, SLOWED, HELD, and UNWRITTEN.",
				"Even when sunlight warms the Debate Court, sixty-two meters below us the lamps burn without ever knowing noon.",
			],
			"night": [
				"Four words govern the lower ledger: STILL, SLOWED, HELD, and UNWRITTEN.",
				"Seven lead seals stand closed around the great wheel below at a ten-thousandth of our time… and the eighth niche waits blank and open.",
				"Pray it has no reason to learn your name.",
			],
		},
		"ls_monk_sweeper_1": {
			"talk_name": "Brother Dondrup · Court Sweeper",
			"lines": [
				"Mind the broom, friend—folks rush past a sweeper all day and never notice who hears every debate in the court.",
				"Rule One of the sweeping trade: never act incautiously around an old monk with a worn broom!",
				"Cherry petals in the Held Garden are easy work, mind you; they haven't hit the flagstones since last autumn.",
			],
		},
	}


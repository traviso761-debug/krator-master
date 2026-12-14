class_name KMount
extends RefCounted
## A riding beast of the party's (the owner, 2026-12-05: riding in the Xanadu sphere, a yak or a horse; hired at a town's
## stable or bought; a fight is fought from the saddle). The beast is a fauna rig of krator/caravan_spawner.gd made a
## fighter (KCombatCreature.fauna), so it can be struck in a fight and fall. The RIDER stays the mover: a party member
## walks the roads and the fight as before (KPartyMember, KCombatAI), at the beast's pace; the beast is drawn under her
## each frame, her figure raised to its saddle, sat (the `sit` clip), its legs held there whatever she plays above the
## waist (KCharFigure.seat_legs). Unridden, the beast is led: it follows the one it belongs to.
##
##   var k := KMount.make(spawner, "horse", ground_y, party)   # spawner: a KratorCaravanSpawner; party: its parent
##   k.ride(member)      up into the saddle            k.dismount()   down beside it (it is led after)
##   k.follow(dt)        each frame, after the party has stepped (it places the beast under its rider, or behind its keeper)
##   k.speed(run)        metres a world second, walking or running: the registry's travel.mount (the Sim master's)

const RIDER_SEAT := 0.48                  # the `sit` clip's seat over the figure's feet (Esper's camel riders: band_people.gd)
const LEAD_BACK := 2.4                    # a led beast keeps this far behind its keeper
const LEAD_SIDE := 0.9                    # ... and this far to its side

## per beast: the saddle's top over the ground and along the body (metres, + forward of the rig's origin), its girth (how
## far from the rider a foe on foot stands off: about half its width and length's mean), its clips' own speeds (m/s)
## and its gaits. The saddles are measured on the rigs (fauna_rigged.glb: the horse 2.04 m to the poll, the yak 1.44 m to
## the hump); the gaits are STAND-INS, the Sim master's to set (travel.mount)
const SPECIES := {
	"horse": {"name": "horse", "saddle_y": 1.36, "saddle_z": -0.05, "girth": 0.9,
		"clip_mps": {"walk": 1.8, "trot": 3.6, "run": 7.0}},
	"yak": {"name": "yak", "saddle_y": 1.22, "saddle_z": -0.10, "girth": 1.0,
		"clip_mps": {"walk": 1.35, "trot": 2.6, "run": 4.8}},
	"br_ridge_raptor": {"name": "ridge raptor", "saddle_y": 1.44, "saddle_z": 0.36, "girth": 1.05,
		"clip_mps": {"walk": 2.6, "trot": 4.8, "run": 8.4}},
	"br_staghorn_beetle": {"name": "staghorn beetle", "saddle_y": 1.32, "saddle_z": 0.14, "girth": 1.15,
		"clip_mps": {"walk": 1.5, "trot": 2.8, "run": 4.6}},
	"br_threehorn_tricorn": {"name": "threehorn tricorn", "saddle_y": 1.60, "saddle_z": 0.18, "girth": 1.35,
		"clip_mps": {"walk": 1.55, "trot": 3.0, "run": 5.4}},
	"br_loyalist_land_crab": {"name": "loyalist land crab", "saddle_y": 1.18, "saddle_z": 0.0, "girth": 1.10,
		"clip_mps": {"walk": 1.3, "trot": 2.4, "run": 4.0}},
	"br_quetzalcoatlus": {"name": "quetzalcoatlus", "flying": true, "saddle_y": 1.68, "saddle_z": -0.18, "girth": 1.35,
		"clip_mps": {"walk": 8.0, "trot": 13.0, "run": 19.0, "fly_soar": 15.0, "fly_flap": 11.0}},
	"br_wingclaw_archaeopteryx": {"name": "wingclaw archaeopteryx", "flying": true, "saddle_y": 1.72, "saddle_z": -0.10, "girth": 1.25,
		"clip_mps": {"walk": 7.5, "trot": 12.0, "run": 17.5, "fly_soar": 14.0, "fly_flap": 10.5}},
	"br_nightwing_bat": {"name": "nightwing bat", "flying": true, "saddle_y": 1.15, "saddle_z": 0.05, "girth": 1.05,
		"clip_mps": {"walk": 7.0, "trot": 11.5, "run": 16.5, "fly_soar": 13.5, "fly_flap": 10.0}},
	"br_giant_dragonfly": {"name": "giant dragonfly", "flying": true, "saddle_y": 1.12, "saddle_z": 0.15, "girth": 1.10,
		"clip_mps": {"walk": 7.5, "trot": 12.5, "run": 18.0, "fly_soar": 14.5, "fly_flap": 11.0}},
	## the East Abyss's riding lizard (kits/eastern-abyssal/PLAN-IFRILEN.md IF6: the Ifrilen's mount, bought or stolen): the
	## saddle is the rig's Socket_Rider (abyss_outlands_fauna_rigged.glb: 1.07 m up, 0.02 m forward); the walk is the rig's
	## stride (caravan_spawner.gd 1.85 m/s), the trot and run STAND-INS
	"abyss_riding_lizard": {"name": "riding lizard", "saddle_y": 1.07, "saddle_z": 0.02, "girth": 0.95,
		"clip_mps": {"walk": 1.85, "trot": 3.6, "run": 6.6}},
}
## travel.mount: a beast's walk and run (m/s) overland; `fight_ms` its pace in a fight (a canter, not a flat gallop)
static var GAIT: Dictionary = KGamePace.read("travel.mount", {
	"horse": {"walk_ms": 1.8, "run_ms": 4.0, "fight_ms": 6.0},
	"yak": {"walk_ms": 1.3, "run_ms": 2.6, "fight_ms": 4.0},
	"br_ridge_raptor": {"walk_ms": 2.6, "run_ms": 5.6, "fight_ms": 7.2},
	"br_staghorn_beetle": {"walk_ms": 1.5, "run_ms": 3.2, "fight_ms": 4.4},
	"br_threehorn_tricorn": {"walk_ms": 1.55, "run_ms": 3.6, "fight_ms": 5.0},
	"br_loyalist_land_crab": {"walk_ms": 1.3, "run_ms": 2.7, "fight_ms": 3.8},
	"br_quetzalcoatlus": {"walk_ms": 8.5, "run_ms": 18.5, "fight_ms": 14.0},
	"br_wingclaw_archaeopteryx": {"walk_ms": 8.0, "run_ms": 17.0, "fight_ms": 13.0},
	"br_nightwing_bat": {"walk_ms": 7.5, "run_ms": 16.5, "fight_ms": 12.5},
	"br_giant_dragonfly": {"walk_ms": 8.2, "run_ms": 17.5, "fight_ms": 13.5},
	"abyss_riding_lizard": {"walk_ms": 1.6, "run_ms": 4.4, "fight_ms": 6.0},
})

var species := ""
var spec: Dictionary = {}
var creature: KCombatCreature = null      # the beast: its rig, its walking parts, its fighting record
var rider: Node3D = null                  # the member in the saddle, or null
var keeper: Node3D = null                 # the member it belongs to: it is led behind her when no one rides it
var hired := false                        # hired at a stable (given back there), else the party's own
var from_town := ""                       # the stable it came from
var since_day := 0                        # the game day it was hired or bought
var id := ""
var fly_alt := 0.0                        # airborne altitude (m above ground_y) for flying mounts
var _fly_climb := 0.0
var _fly_bank := 0.0
var _prev_yaw := NAN
var _last := Vector3.INF
var _v := 0.0


static func make(spawner: Object, p_species: String, ground: Callable, parent: Node3D) -> KMount:
	if not SPECIES.has(p_species) or spawner == null:
		return null
	var c := KCombatCreature.fauna(spawner, p_species, ground)
	if c == null:
		return null
	var k := KMount.new()
	k.species = p_species
	k.spec = SPECIES[p_species]
	k.creature = c
	c.slaved = true                       # (placed under its rider or behind its keeper here, not walked by itself)
	c.manual = true                       # (in a fight it is ridden: its own head neither walks it nor strikes with it)
	c.set("girth", float(k.spec["girth"]))
	c.who = str(k.spec["name"]).capitalize()
	parent.add_child(c)
	return k


static func gait(p_species: String) -> Dictionary:
	return GAIT.get(p_species, {}) as Dictionary


## metres a world second it carries its rider: running (the party's default) or walking (R)
func speed(run: bool) -> float:
	var g := gait(species)
	return float(g.get("run_ms" if run else "walk_ms", 2.0))


func fight_speed() -> float:
	return float(gait(species).get("fight_ms", speed(true)))


func is_ridden() -> bool:
	return rider != null and is_instance_valid(rider)


func is_flying_mount() -> bool:
	return bool(spec.get("flying", false))


func adjust_flight_alt(delta_y: float, dt: float = 0.016) -> void:
	if not is_flying_mount():
		return
	var prev_a := fly_alt
	fly_alt = clampf(fly_alt + delta_y, 0.0, 260.0)
	if dt > 1e-4:
		_fly_climb = (fly_alt - prev_a) / dt


## up into the saddle: the beast stood under her, her figure raised and sat, its legs held astride
func ride(m: Node3D) -> bool:
	if m == null or is_ridden() or m.get("mount") != null:
		return false
	rider = m
	if keeper == null:
		keeper = m
	m.set("mount", self)
	m.set("girth", float(spec["girth"]))
	var fig := m.get("fig") as KCharFigure
	if fig != null:
		fig.position.y = float(spec["saddle_y"]) - RIDER_SEAT
		if fig.player != null and fig.player.has_animation("sit"):
			fig.play("sit")
		fig.seat_legs("sit")
	_place_under(m)
	return true


## down from the saddle, beside the beast (on its left); `thrown`: she lands as she falls (a fight's), not stood
func dismount(thrown: bool = false) -> Node3D:
	if not is_ridden():
		rider = null
		return null
	var m := rider
	rider = null
	fly_alt = 0.0
	_fly_climb = 0.0
	_fly_bank = 0.0
	m.set("mount", null)
	m.set("girth", 0.0)
	var fig := m.get("fig") as KCharFigure
	if fig != null:
		fig.position.y = 0.0
		fig.seat_legs("")
		if not thrown and fig.player != null and fig.player.has_animation("idle"):
			fig.play("idle")
	if creature != null and creature.ground_y.is_valid():
		creature.position.y = float(creature.ground_y.call(creature.position.x, creature.position.z))
	if not thrown:
		var yaw := creature.yaw
		var left := Vector3(cos(yaw), 0.0, -sin(yaw))
		m.call("stop")
		m.call("place", creature.position + left * 1.35, yaw)
	return m


func _place_under(m: Node3D) -> void:
	var yaw := float(m.get("yaw"))
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	if is_flying_mount() and fly_alt > 0.02 and creature.ground_y.is_valid():
		m.position.y = float(creature.ground_y.call(m.position.x, m.position.z)) + fly_alt
	creature.position = m.position - fwd * float(spec["saddle_z"])
	creature.yaw = yaw
	creature.rotation = Vector3(0.0, yaw, _fly_bank)


## one frame: under its rider (her pace its gait), or led behind its keeper; then its clip by how fast it goes
func follow(dt: float) -> void:
	if creature == null or not is_instance_valid(creature):
		return
	if creature.brain != null and not is_instance_valid(creature.brain):
		creature.brain = null                 # (let go by a fight)
	if creature.brain != null and creature.brain.stats != null and (creature.brain.stats.is_incapacitated() or creature.brain.stats.knocked_out()):
		return                                # (fallen in a fight: the fight lays it)
	var is_fly := is_flying_mount()
	if is_ridden():
		if is_fly and bool(rider.get("moving")) and fly_alt < 4.5:
			# Automatically lift into low skim flight when ordered to move so flyer steeds glide cleanly!
			fly_alt = minf(4.5, fly_alt + dt * 6.5)
			_fly_climb = 6.5
		_place_under(rider)
		creature.moving = bool(rider.get("moving")) or (is_fly and fly_alt > 0.25)
	elif keeper != null and is_instance_valid(keeper):
		fly_alt = maxf(0.0, fly_alt - dt * 10.0)
		var ky := float(keeper.get("yaw"))
		var back := Vector3(-sin(ky), 0.0, -cos(ky))
		var side := Vector3(cos(ky), 0.0, -sin(ky))
		var want := keeper.position + back * (LEAD_BACK * (1.5 if is_fly else 1.0)) + side * LEAD_SIDE
		var to := Vector3(want.x - creature.position.x, 0.0, want.z - creature.position.z)
		var d := to.length()
		var mps := maxf(speed(true), float(keeper.call("speed_now")) if keeper.has_method("speed_now") else 0.0) * 1.15
		if d > 0.45:
			var step := minf(d, mps * dt)
			creature.position += to / d * step
			creature.yaw = lerp_angle(creature.yaw, atan2(to.x, to.z), clampf(dt * 5.0, 0.0, 1.0))
			creature.moving = step > 0.01
		else:
			creature.moving = false
		if d > 60.0:
			creature.position = want              # (left far behind: a rebase, a ride; it is brought up)
		if creature.ground_y.is_valid():
			creature.position.y = float(creature.ground_y.call(creature.position.x, creature.position.z))
	# its gait by its speed over the ground: walk, trot, run (or fly_flap / fly_soar for flyers)
	var p := creature.position
	if dt > 0.0 and _last.x != INF:
		var v := Vector2(p.x - _last.x, p.z - _last.z).length() / dt
		_v = lerpf(_v, v, clampf(dt * 6.0, 0.0, 1.0)) if v < 60.0 else _v
	_last = p
	var cm: Dictionary = spec["clip_mps"]
	var clip := "walk"
	if is_fly and (fly_alt > 0.25 or creature.moving):
		var climbing: bool = _fly_climb > 0.8
		if (climbing or _v < 5.5) and creature.ap.has_animation("fly_flap"):
			clip = "fly_flap"
		elif creature.ap.has_animation("fly_soar"):
			clip = "fly_soar"
		elif creature.ap.has_animation("fly_flap"):
			clip = "fly_flap"
	else:
		if _v > (float(cm["trot"]) + float(cm["run"])) * 0.5 and creature.ap.has_animation("run"):
			clip = "run"
		elif _v > (float(cm["walk"]) + float(cm["trot"])) * 0.5 and creature.ap.has_animation("trot"):
			clip = "trot"
	creature.move_clip = clip
	creature.stride = float(cm.get(clip, 1.6))
	creature.set("_run", false)
	creature.pace = maxf(_v, 3.0 if (is_fly and fly_alt > 0.25) else 0.3) / KCombatCreature.WALK
	if creature.brain == null:
		creature.step(dt)                    # (in a fight KPartyCombat steps it, as one of its bodies)
	# Re-apply airborne altitude & smooth banking roll AFTER `creature.step(dt)` (which grounds `position.y`)!
	if is_fly and is_ridden() and fly_alt > 0.02:
		var yaw_now := float(rider.get("yaw"))
		if dt > 1e-4 and not is_nan(_prev_yaw):
			var dyaw := wrapf(yaw_now - _prev_yaw, -PI, PI) / dt
			_fly_bank = lerpf(_fly_bank, clampf(-dyaw * 0.22, -0.40, 0.40), clampf(dt * 6.0, 0.0, 1.0))
		_prev_yaw = yaw_now
		var pitch_f := clampf(-_fly_climb * 0.022, -0.26, 0.22)
		_place_under(rider)
		creature.rotation = Vector3(pitch_f, yaw_now, _fly_bank)
		_fly_climb = lerpf(_fly_climb, 0.0, clampf(dt * 5.0, 0.0, 1.0))
	else:
		_prev_yaw = creature.yaw
		_fly_bank = lerpf(_fly_bank, 0.0, clampf(dt * 6.0, 0.0, 1.0))


## the speed it is going now (m/s over the ground)
func ground_speed() -> float:
	return _v


func state() -> Dictionary:
	return {"id": id, "species": species, "hired": hired, "from": from_town, "since_day": since_day,
		"rider": str(rider.get("who")) if is_ridden() else "", "keeper": str(keeper.get("who")) if keeper != null and is_instance_valid(keeper) else "",
		"pos": creature.position if creature != null else Vector3.ZERO,
		"down": creature != null and creature.brain != null and is_instance_valid(creature.brain) and creature.brain.stats != null and creature.brain.stats.is_incapacitated()}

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
}
## travel.mount: a beast's walk and run (m/s) overland; `fight_ms` its pace in a fight (a canter, not a flat gallop)
static var GAIT: Dictionary = KGamePace.read("travel.mount", {
	"horse": {"walk_ms": 1.8, "run_ms": 4.0, "fight_ms": 6.0},
	"yak": {"walk_ms": 1.3, "run_ms": 2.6, "fight_ms": 4.0},
	"br_ridge_raptor": {"walk_ms": 2.6, "run_ms": 5.6, "fight_ms": 7.2},
	"br_staghorn_beetle": {"walk_ms": 1.5, "run_ms": 3.2, "fight_ms": 4.4},
	"br_threehorn_tricorn": {"walk_ms": 1.55, "run_ms": 3.6, "fight_ms": 5.0},
	"br_loyalist_land_crab": {"walk_ms": 1.3, "run_ms": 2.7, "fight_ms": 3.8},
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
	m.set("mount", null)
	m.set("girth", 0.0)
	var fig := m.get("fig") as KCharFigure
	if fig != null:
		fig.position.y = 0.0
		fig.seat_legs("")
		if not thrown and fig.player != null and fig.player.has_animation("idle"):
			fig.play("idle")
	if not thrown:
		var yaw := creature.yaw
		var left := Vector3(cos(yaw), 0.0, -sin(yaw))
		m.call("stop")
		m.call("place", creature.position + left * 1.1, yaw)
	return m


func _place_under(m: Node3D) -> void:
	var yaw := float(m.get("yaw"))
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	creature.position = m.position - fwd * float(spec["saddle_z"])
	creature.yaw = yaw
	creature.rotation = Vector3(0.0, yaw, 0.0)


## one frame: under its rider (her pace its gait), or led behind its keeper; then its clip by how fast it goes
func follow(dt: float) -> void:
	if creature == null or not is_instance_valid(creature):
		return
	if creature.brain != null and not is_instance_valid(creature.brain):
		creature.brain = null                 # (let go by a fight)
	if creature.brain != null and creature.brain.stats != null and (creature.brain.stats.is_incapacitated() or creature.brain.stats.knocked_out()):
		return                                # (fallen in a fight: the fight lays it)
	if is_ridden():
		_place_under(rider)
		creature.moving = bool(rider.get("moving"))
	elif keeper != null and is_instance_valid(keeper):
		var ky := float(keeper.get("yaw"))
		var back := Vector3(-sin(ky), 0.0, -cos(ky))
		var side := Vector3(cos(ky), 0.0, -sin(ky))
		var want := keeper.position + back * LEAD_BACK + side * LEAD_SIDE
		var to := Vector3(want.x - creature.position.x, 0.0, want.z - creature.position.z)
		var d := to.length()
		var mps := maxf(speed(true), float(keeper.call("speed_now")) if keeper.has_method("speed_now") else 0.0) * 1.15
		if d > 0.35:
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
	# its gait by its speed over the ground: walk, trot, run, each clip played at the speed it was made for
	var p := creature.position
	if dt > 0.0 and _last.x != INF:
		var v := Vector2(p.x - _last.x, p.z - _last.z).length() / dt
		_v = lerpf(_v, v, clampf(dt * 6.0, 0.0, 1.0)) if v < 40.0 else _v
	_last = p
	var cm: Dictionary = spec["clip_mps"]
	var clip := "walk"
	if _v > (float(cm["trot"]) + float(cm["run"])) * 0.5 and creature.ap.has_animation("run"):
		clip = "run"
	elif _v > (float(cm["walk"]) + float(cm["trot"])) * 0.5 and creature.ap.has_animation("trot"):
		clip = "trot"
	creature.move_clip = clip
	creature.stride = float(cm.get(clip, 1.6))
	creature.set("_run", false)
	creature.pace = maxf(_v, 0.3) / KCombatCreature.WALK
	if creature.brain == null:
		creature.step(dt)                    # (in a fight KPartyCombat steps it, as one of its bodies)


## the speed it is going now (m/s over the ground)
func ground_speed() -> float:
	return _v


func state() -> Dictionary:
	return {"id": id, "species": species, "hired": hired, "from": from_town, "since_day": since_day,
		"rider": str(rider.get("who")) if is_ridden() else "", "keeper": str(keeper.get("who")) if keeper != null and is_instance_valid(keeper) else "",
		"pos": creature.position if creature != null else Vector3.ZERO,
		"down": creature != null and creature.brain != null and is_instance_valid(creature.brain) and creature.brain.stats != null and creature.brain.stats.is_incapacitated()}

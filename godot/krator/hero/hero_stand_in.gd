extends Node3D
# The hero in the place of the walker's own figure, in any of Krator's worlds; or that figure itself, moving as he does.
# Asked for on the command line: --hero-pc (or KRATOR_HERO_PC=1) for him, --hero-gait (or KRATOR_HERO_GAIT=1) for the preset's own
# figure with his strides and his feet; without either nothing here is loaded. WalkerAvatarRig (player_avatar.gd) makes one and calls
# it with what it would have shown the figure. The land is whatever the walker's colliders say: feet are put down by rays.
#   var h := HeroStandIn.new(); rig.add_child(h); h.setup(walker) -> false if he cannot be built
#   h.setup(walker, null, record)        # him on that character's build, his clothes refitted to it (hero_fit.gd)
#   h.setup(walker, figure)              # that figure, by hero_gait.gd; false if it is not built like a man
#   h.sync(dt, foot, velocity, yaw)      # foot: the walker's own foot point, in the world; yaw 0 is +z
# The hero has one set of clothes and his own hair: a preset's wardrobe is not his. Riding, the old figure takes over.

const HERO := "res://krator/hero/hero_char.gd"
const GAIT := "res://krator/hero/hero_gait.gd"
const NearLift := preload("res://krator/near_lift.gd")
const Motion := preload("res://krator/hero/hero_motion.gd")
const FASTEST := 7.0                       # metres a second his legs can account for (longer ones more): beyond it he slides, as a figure must
const OVER := 0.55                         # a ray starts so far above his feet and ends so far below
const UNDER := 0.80

var hero: Node3D
var rays := 0                              # cast in the last frame
var _body: CollisionObject3D
var _ask := PhysicsRayQueryParameters3D.new()
var _foot := Vector3.INF
var _turn := Motion.Spring.new()
var _y := Motion.Spring.new()
var _went := 0.0                           # how fast the walker really goes: against a wall, not at all
var _last := Vector2.INF
var _hit_y := 0.0
var _hit_n := Vector3.UP


func setup(walker: Node, figure: Node3D = null, record := {}) -> bool:
	name = "Hero"
	top_level = true                         # he keeps his own place and facing: springs, not the walker's
	_body = walker as CollisionObject3D
	if _body != null:
		_ask.exclude = [_body.get_rid()]
	hero = (load(HERO if figure == null else GAIT) as GDScript).new()
	add_child(hero)
	if not (hero.call("build", {"land": false, "body": record}) if figure == null else hero.call("wear", figure)):
		hero.queue_free()
		hero = null
		return false
	hero.wind = Vector3(1.4, 0.0, 0.6)
	hero.stand(_height, _normal)
	return true


func _cast(x: float, z: float) -> void:
	var k := Vector2(x, z)
	if k == _last:
		return
	_last = k
	_hit_y = _foot.y
	_hit_n = Vector3.UP
	if not is_inside_tree() or get_world_3d() == null or get_world_3d().direct_space_state == null:
		return
	_ask.from = Vector3(x, _foot.y + OVER, z)
	_ask.to = Vector3(x, _foot.y - UNDER, z)
	rays += 1
	var h := get_world_3d().direct_space_state.intersect_ray(_ask)
	if not h.is_empty() and (h["normal"] as Vector3).y > 0.35:
		_hit_y = (h["position"] as Vector3).y
		_hit_n = h["normal"]


func _height(x: float, z: float) -> float:
	_cast(x, z)
	return _hit_y + NearLift.at(x, z)


func _normal(x: float, z: float) -> Vector3:
	_cast(x, z)
	return _hit_n


func sync(dt: float, foot: Vector3, velocity: Vector3, yaw: float) -> void:
	velocity.y = 0.0
	rays = 0
	_last = Vector2.INF
	var first := not _foot.is_finite()
	var jump := Vector3.ZERO if first else foot - _foot - velocity * dt
	if dt > 0.0 and not first and jump.length() <= 2.5:
		var now := Vector2(foot.x - _foot.x, foot.z - _foot.z).length() / dt
		_went = maxf(now, lerpf(_went, now, 1.0 - exp(-dt / 0.12)))
		velocity = velocity.limit_length(_went * 1.02)
	_foot = foot
	if first:
		_turn.x = yaw
		_y.x = _height(foot.x, foot.z)
		hero.motion.settle()
	elif jump.length() > 2.5:                # the world was moved under him (floating origin), or he was put elsewhere: his feet come along
		hero.motion.shift(jump / hero.metre)
		_y.x += jump.y
	if dt > 0.0:
		var pace := velocity.length()
		_turn.x = wrapf(_turn.x, -PI, PI)
		_turn.to(_turn.x + wrapf(yaw - _turn.x, -PI, PI), lerpf(2.4, 1.7, clampf(pace / 6.0, 0.0, 1.0)), 0.95, dt)
		_turn.v = clampf(_turn.v, -9.0, 9.0)
		_y.to(_height(foot.x, foot.z), 5.0, 1.0, dt)
		_y.x = clampf(_y.x, foot.y - UNDER, foot.y + OVER)
	var fastest: float = FASTEST * maxf(1.0, hero.metre)
	hero.motion.grip = velocity.length() <= fastest + 0.5
	global_transform = Transform3D(Basis.IDENTITY, Vector3(foot.x, _y.x, foot.z))
	hero.drive(minf(dt, 0.05), velocity.limit_length(fastest), _turn.x)

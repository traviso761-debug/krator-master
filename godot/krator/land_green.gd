extends RefCounted
## THE LAND'S OWN GREEN AS ONE GOES (shaders/lib/land_green.gdshaderinc): the leaves of the open world's trees and bushes go part of the way to the
## green of the grass round the eye (the owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with the darker
## foreground green"). It is the mean over some three hundred metres, so a border between two biomes passes in as many steps, and it is
## eased, so none of them shows. How far a biome's leaves go is its row's `woods.green` (data/xanadu-sphere/terrain_rules.json; krator/biome_lie.gd
## LEAF where it names none). Only where the ground is drawn by the biomes' rules (--soils); --no-land-green: each leaf as its kit coloured it

const STEP := 30.0                    # metres the eye goes before it is asked for again
const APART := 150.0                  # and between the nine places it is the mean of
const EASE := 1.5                     # seconds

var lie: RefCounted = null
var goal := Vector4.ZERO
var now := Vector4.ZERO
var _at := Vector2(INF, INF)


## null where there are no rules to ask, or it is not wanted
static func make(p_lie: RefCounted) -> RefCounted:
	if p_lie == null or OS.get_cmdline_user_args().has("--no-land-green"):
		return null
	var o: RefCounted = (load("res://krator/land_green.gd") as GDScript).new()
	o.set("lie", p_lie)
	return o


## each frame: x, z the eye in the scene's frame
func step(x: float, z: float, dt: float) -> void:
	var d := Vector2(x, z).distance_to(_at)
	if d > STEP:
		_at = Vector2(x, z)
		var c := Color(0.0, 0.0, 0.0, 0.0)
		for i in 9:
			c += lie.call("leaf_green", x + APART * float(i % 3 - 1), z + APART * float(i / 3 - 1))
		goal = Vector4(c.r, c.g, c.b, c.a) / 9.0
	if now == goal:
		return
	now = goal if d > 20.0 * STEP else now.lerp(goal, 1.0 - exp(-dt / EASE))      # (set down somewhere else: at once)
	if now.distance_to(goal) < 2.0e-4:
		now = goal
	RenderingServer.global_shader_parameter_set("land_green", now)


# with the scene it goes: every other one keeps its leaves as they are
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and now != Vector4.ZERO:
		RenderingServer.global_shader_parameter_set("land_green", Vector4.ZERO)

class_name KSeasonDriver
extends Node
## The leaf seasons' caller (docs/FEATURE-GAP-2026-12-21.md, "biome rules": KSeason.set_globals had none). A node a host
## adds once; as the game's days pass it sets the leaf shader's two globals (season_dry, season_flush:
## shaders/lib/season.gdshaderinc) from the calendar through tests/clock/kseason.gd.
##   const KSeasonDriver := preload("res://krator/kseason_driver.gd")
##   KSeasonDriver.attach(self)                    the calendar is the host's `sky` or `sky_node` (KratorSky: its day and hour)
##   KSeasonDriver.attach(self, session.game_day)  or a Callable, an Object with day and hour, a {day, hour} (KSeason.calendar_of)
##   KSeasonDriver.attach(self, null, {"latitude": -12.0, "wetIn": "summer"})   the season's options (KSeason.season's `o`)
## No calendar (no sky, a null source): the season is neutral, both globals 0, the look every scene had before this.
## It writes only when the numbers change, every `every` seconds: a season moves by the day, not the frame.

const KSeason := preload("res://tests/clock/kseason.gd")
const SELF_PATH := "res://krator/kseason_driver.gd"
const NODE_NAME := "KSeasonDriver"

var source: Variant = null       # the calendar (KSeason.calendar_of); null: the parent's `sky`
var opts: Dictionary = {}
var every := 0.5
var now := {"dry": 0.0, "flush": 0.0, "calendar": false}
var writes := 0
var _acc := 1e9
var _set := false


static func attach(host: Node, src: Variant = null, o: Dictionary = {}) -> Node:
	var d := host.get_node_or_null(NODE_NAME)
	if d == null:
		d = (load(SELF_PATH) as GDScript).new()
		d.name = NODE_NAME
		host.add_child(d)
	d.set("source", src)
	d.set("opts", o)
	d.set("_acc", 1e9)
	return d


## the calendar in force: `source`, else the parent's `sky` where it has one
func calendar() -> Variant:
	if source != null:
		return source
	var p := get_parent()
	if p == null:
		return null
	for key in ["sky", "sky_node"]:   # an esper.gd host's sky; walk.gd's sky_node
		if key in p and p.get(key) != null:
			return p.get(key)
	return null


func _process(delta: float) -> void:
	_acc += delta
	if _acc < every:
		return
	_acc = 0.0
	step()


## one look at the calendar (the tests call it); writes the globals when they moved
func step() -> Dictionary:
	var v: Dictionary = KSeason.values(calendar(), opts)
	if not _set or absf(float(v["dry"]) - float(now["dry"])) > 1e-4 or absf(float(v["flush"]) - float(now["flush"])) > 1e-4:
		RenderingServer.global_shader_parameter_set("season_dry", float(v["dry"]))
		RenderingServer.global_shader_parameter_set("season_flush", float(v["flush"]))
		writes += 1
		_set = true
	now = v
	return now


func _exit_tree() -> void:
	# the scene gone: the next one starts neutral
	if _set:
		RenderingServer.global_shader_parameter_set("season_dry", 0.0)
		RenderingServer.global_shader_parameter_set("season_flush", 0.0)
		_set = false

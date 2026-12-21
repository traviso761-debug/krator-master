class_name KLampGlow
extends Node3D
## Every street lamp lights what stands near it (asset-pack study M3; the World Menagerie's lamp map, rewritten): one map
## of a town, each lamp painted as a soft disc, read by the buildings (shaders/library_body), the ground (esper/es_ground),
## the trees' bark and the leaves (shaders/lib/lampglow.gdshaderinc) at night. Real OmniLights stay with a few lamps
## near the player (each town's add_lamp_lights); this lights the rest.
##
##   KLampGlow.attach(town_node, heads)    # heads: the lamp heads, Vector3 in town_node's frame
##
## The node sits under the town node at its origin, so the map is in the town's frame; while it is the nearest town with
## a map to the camera it owns the globals (one map at a time: lamp_map, lamp_grid, lamp_xf, lamp_on), and it updates
## lamp_xf as the open world moves its origin. lamp_on follows the sky's night (Atmos's night curve at the sky's hour).

const CELL := 1.0           # m a texel
const MAX_N := 2048         # texels a side at most (the cell grows past it)
const RADIUS := 14.0        # m: a lamp's disc
const PEAK := 1.0           # the glow under a lamp
const STRENGTH := 0.55      # the glow at full night (into EMISSION, times the surface's albedo and the flame's colour)
const COLOUR := Color(1.0, 0.74, 0.42)   # linear: an oil flame's warm white
const FADE_ABOVE := 5.0     # m above the lamp heads where the glow has gone
const INTERVAL := 0.25

static var _all: Array = []
static var _owner: KLampGlow = null

var tex: ImageTexture = null
var grid := Vector4.ZERO
var heads := 0
var _t := 0.0
var _night := -1.0
var _sky: Node = null


## the sky's night (0 day, 1 night): the Atmos autoload's curve at the hour of the scene's sky (the nearest ancestor with a
## `sky`), or its own hour; 19:00 to 06:00 without Atmos. (RenderingServer.global_shader_parameter_get, atm_night's own
## value, is not readable from a script while the game runs.)
func _night_now() -> float:
	var atmos := get_node_or_null("/root/Atmos")
	if _sky == null:
		var n: Node = get_parent()
		while n != null and _sky == null:
			var sk: Variant = n.get("sky")
			if sk is Node:
				_sky = sk
			n = n.get_parent()
	var h := 12.0
	if _sky != null and _sky.get("hour") != null:
		h = float(_sky.get("hour"))
	elif atmos != null and atmos.get("hour") != null:
		h = float(atmos.get("hour"))
	if atmos != null:
		return clampf(float(atmos.call("night", h)), 0.0, 1.0)
	return 1.0 if h >= 19.0 or h < 6.0 else 0.0


## a lamp map for the town (heads in its frame); null when there are no lamps
static func attach(town_node: Node3D, lamp_heads: Array) -> KLampGlow:
	# KRATOR_LAMPGLOW=0 draws the town without its map (the before of a shot pair, the base of a frame-cost run)
	if lamp_heads.is_empty() or OS.get_environment("KRATOR_LAMPGLOW") == "0":
		return null
	var g: KLampGlow = load("res://krator/lamp_glow.gd").new()
	g.name = "LampGlowMap"
	g.paint(lamp_heads)
	town_node.add_child(g)
	return g


## the map: R the summed glow of every lamp's disc, G the glow times its head's height (so G / R is the height of the
## lamps lighting a texel)
func sample(x: float, z: float) -> Vector2:
	if tex == null:
		return Vector2.ZERO
	var ix := int((x - grid.x) / grid.z)
	var iz := int((z - grid.y) / grid.z)
	if ix < 0 or iz < 0 or ix >= int(grid.w) or iz >= int(grid.w):
		return Vector2.ZERO
	var c := tex.get_image().get_pixel(ix, iz)
	return Vector2(c.r, c.g)


func paint(lamp_heads: Array) -> void:
	heads = lamp_heads.size()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for h: Vector3 in lamp_heads:
		lo = lo.min(Vector2(h.x, h.z))
		hi = hi.max(Vector2(h.x, h.z))
	lo -= Vector2(RADIUS + 2.0, RADIUS + 2.0)
	hi += Vector2(RADIUS + 2.0, RADIUS + 2.0)
	var span := maxf(hi.x - lo.x, hi.y - lo.y)
	var cell := maxf(CELL, span / float(MAX_N))
	var n := int(ceil(span / cell))
	var data := PackedFloat32Array()
	data.resize(n * n * 2)
	var rc := int(ceil(RADIUS / cell))
	for h: Vector3 in lamp_heads:
		var cx := int((h.x - lo.x) / cell)
		var cz := int((h.z - lo.y) / cell)
		for iz in range(maxi(0, cz - rc), mini(n, cz + rc + 1)):
			for ix in range(maxi(0, cx - rc), mini(n, cx + rc + 1)):
				var wx := lo.x + (float(ix) + 0.5) * cell
				var wz := lo.y + (float(iz) + 0.5) * cell
				var r := Vector2(wx - h.x, wz - h.z).length() / RADIUS
				if r >= 1.0:
					continue
				# soft: full under the lamp, falling like a lamp's light on the ground (an inverse square kept finite) to 0
				var k := PEAK * pow(1.0 - r * r, 2.0) / (1.0 + 6.0 * r * r)
				var o := (iz * n + ix) * 2
				data[o] += k
				data[o + 1] += k * h.y
	var img := Image.create_from_data(n, n, false, Image.FORMAT_RGF, data.to_byte_array())
	tex = ImageTexture.create_from_image(img)
	grid = Vector4(lo.x, lo.y, cell, float(n))


func _enter_tree() -> void:
	if not _all.has(self):
		_all.append(self)


func _exit_tree() -> void:
	_all.erase(self)
	if _owner == self:
		_owner = null
		RenderingServer.global_shader_parameter_set("lamp_on", 0.0)


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = INTERVAL
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	# the nearest town with a map owns the globals
	if cam != null and _all.size() > 1:
		var best: KLampGlow = null
		var bd := INF
		for g_v: Variant in _all:
			var g: KLampGlow = g_v
			if not is_instance_valid(g) or not g.is_visible_in_tree():
				continue
			var c := g.global_transform * Vector3(g.grid.x + g.grid.z * g.grid.w * 0.5, 0.0, g.grid.y + g.grid.z * g.grid.w * 0.5)
			var d := c.distance_to(cam.global_position)
			if d < bd:
				bd = d
				best = g
		if best != self:
			return
	if _owner != self:
		_owner = self
		RenderingServer.global_shader_parameter_set("lamp_map", tex)
		RenderingServer.global_shader_parameter_set("lamp_grid", grid)
		RenderingServer.global_shader_parameter_set("lamp_col", Vector4(COLOUR.r, COLOUR.g, COLOUR.b, FADE_ABOVE))
	var xf := global_transform
	var turn := atan2(xf.basis.x.z, xf.basis.x.x)
	# Basis(UP, a) carries +x to (cos a, 0, -sin a): the shader turns a scene point back by -a
	RenderingServer.global_shader_parameter_set("lamp_xf", Vector4(xf.origin.x, xf.origin.y, xf.origin.z, -turn))
	var night := _night_now()
	if absf(night - _night) > 0.002:
		_night = night
		RenderingServer.global_shader_parameter_set("lamp_on", STRENGTH * smoothstep(0.15, 0.85, night))

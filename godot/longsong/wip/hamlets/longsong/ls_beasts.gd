extends RefCounted
## THE BEASTS of the valley, of its yards and of the house's: the project's own rigged ones (krator/caravan_spawner.gd over data/vehicles/fauna_rigged.glb), put where a builder wants
## one, standing or on its way as the hour has it. Without that file (an LFS pointer) there are none, and nothing else goes wrong.
##
##   Beasts.stand(z, "yak", Vector3(x, y, zz), 40.0, {"tack": ["Slot_Tack_Oidong"], "clip": "graze"})        one that stays: 40 = the azimuth it looks to
##   Beasts.herd(z, "goat", 14, [[6.5, [V(4, 9), V(30, 40), V(90, 60)]], [17.2, [V(90, 60), V(30, 40), V(4, 9)]]], {"on": func(x, zz) -> float: return g.at(x, zz)})
##       a herd's day: at each of these hours it sets out along that line, one behind the other, and stays about the end of it until the next
##   o: "size" 1.0, "tack" [...], "clip" what it does when it stands ("idle_graze", "graze", "idle", "couched_idle", "alert"), "bells" true, "apart" metres, "pace" m/s, "solid" true
## KINDS below: half its breadth, its height, its length, metres. Nobody is drawn beyond FAR, and nobody moves a leg beyond NEAR.

const Spawner := preload("res://krator/caravan_spawner.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const P := preload("res://longsong/ls_parts.gd")

const KINDS := {"yak": [0.46, 1.62, 2.30], "mule": [0.30, 1.50, 1.95], "donkey": [0.26, 1.18, 1.55], "water-buffalo": [0.44, 1.50, 2.30], "horse": [0.32, 1.65, 2.20], "hill_pony": [0.30, 1.35, 1.85],
	"goat": [0.18, 0.80, 1.05], "sheep": [0.24, 0.78, 1.10], "herding_dog": [0.14, 0.62, 0.95], "llama": [0.24, 1.55, 1.35], "vicuna": [0.18, 1.20, 1.15], "viscacha": [0.10, 0.26, 0.42]}
const FAR := 150.0
const NEAR := 42.0


static func have() -> bool:
	var f := FileAccess.open("res://data/vehicles/fauna_rigged.glb", FileAccess.READ)
	return f != null and f.get_length() > 4096


static func _make(z: Node3D, kind: String, o: Dictionary) -> Dictionary:
	if not KINDS.has(kind) or not have():
		return {}
	var s: Node = z.get_node_or_null("Beasts")
	if s == null:
		s = Spawner.make()
		s.name = "Beasts"
		z.add_child(s)
	var b: Dictionary = s.call("spawn_fauna", kind, o.get("tack", []))
	if b.is_empty():
		return {}
	var root := b["root"] as Node3D
	var size: float = o.get("size", 1.0)
	root.scale = Vector3.ONE * size
	var all: Array = root.find_children("*", "GeometryInstance3D", true, false)
	for q: GeometryInstance3D in all:
		q.layers = z.call("layers")
		q.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	b["meshes"] = all
	b["casts"] = true
	if o.get("solid", true):
		var d: Array = KINDS[kind]
		var body := AnimatableBody3D.new()
		body.sync_to_physics = false
		body.name = "Person_" + kind      # (what lives is no wall for the flood)
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = Vector3(float(d[0]) * 2.0, float(d[1]) * 0.86, float(d[2]) * 0.86)
		c.shape = x
		c.position = Vector3(0, float(d[1]) * 0.45, 0)
		body.add_child(c)
		root.add_child(body)
	z.add_child(root)
	return b


## its legs, while somebody is near enough to see them; and no shadow of it from far off
static func _live(z: Node3D, b: Dictionary, speed: float, dt: float) -> void:
	var root := b["root"] as Node3D
	var eye: Vector3 = (z.get("host") as Object).call("eye_feet")
	var d := (z.global_transform * root.position).distance_to(eye)
	root.visible = d < FAR
	var casts := d < 45.0
	if casts != bool(b["casts"]):
		b["casts"] = casts
		for q: GeometryInstance3D in (b["meshes"] as Array):
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if d < NEAR:
		(z.get_node("Beasts") as Object).call("_advance_beast_anim", b, speed, dt)


static func stand(z: Node3D, kind: String, at: Vector3, az: float, o := {}) -> Node3D:
	var b := _make(z, kind, o)
	if b.is_empty():
		return null
	var root := b["root"] as Node3D
	root.position = at
	root.rotation.y = P.face(az)
	if o.has("clip"):
		b["idle_clip"] = o["clip"]
	var sp := z.get_node("Beasts")
	sp.call("_advance_beast_anim", b, 0.0, fposmod(at.x * 0.67 + at.z * 1.13, 4.0))      # (each at its own moment)
	z.call("tick", func(dt: float) -> void: _live(z, b, 0.0, dt))
	return root


## day: rows [hour it sets out, [points of the way]], in the order of the hours
static func herd(z: Node3D, kind: String, n: int, day: Array, o := {}) -> Array:
	var out: Array = []
	var host: Object = z.get("host")
	var on: Callable = o.get("on", Callable())
	var d: Array = KINDS.get(kind, [0.3, 1.0, 1.5])
	var apart: float = o.get("apart", float(d[2]) * 1.35)
	var pace: float = float(o.get("pace", 1.15)) / 1.43 * KGamePace.town_m_per_min()
	var ways: Array = []      # by row, by beast: its own line
	var goes: Array = []
	for i in n:
		var b := _make(z, kind, o.merged({"size": float(o.get("size", 1.0)) * (0.92 + 0.16 * fposmod(i * 0.618 + 0.3, 1.0))}, true))
		if b.is_empty():
			return []
		if o.has("clip"):
			b["idle_clip"] = o["clip"]
		out.append(b)
	var rest := func(p: Vector2, i: int) -> Vector2:      # where the i-th stands about a place
		var r := apart * 0.72 * sqrt(i + 0.35)
		return p + Vector2.from_angle(i * 2.39996 + p.x) * r
	for j in day.size():
		var line: Array = day[j][1]
		var from: Array = day[posmod(j - 1, day.size())][1]
		var w: Array = []
		for i in n:
			var pts := PackedVector2Array([rest.call(from[-1], i)])
			var side := (fposmod(i * 0.618, 1.0) - 0.5) * float(d[0]) * 3.4
			for q in line.size():
				var a: Vector2 = line[maxi(0, q - 1)]
				var e: Vector2 = line[mini(line.size() - 1, q + 1)]
				pts.append((line[q] as Vector2) + (e - a).normalized().orthogonal() * side)
			pts.append(rest.call(line[-1], i))
			w.append(pts)
		ways.append(w)
	for i in n:
		goes.append([INF, 0.0])      # (its bearing; and whether it goes)
	var bells: bool = o.get("bells", false)
	var ring := [3.0]
	z.call("tick", func(dt: float) -> void:
		var hour: float = host.get("sim_hour")
		var j := day.size() - 1
		for q in day.size():
			if hour >= float(day[q][0]):
				j = q
		var gone := fposmod(hour - float(day[j][0]), 24.0) * 60.0 * pace
		for i in n:
			var pts: PackedVector2Array = ways[j][i]
			var s := gone - i * apart
			var at := pts[0]
			var dir := Vector2.ZERO
			if s > 0.0:
				at = pts[-1]
				for q in pts.size() - 1:
					var len_ := pts[q].distance_to(pts[q + 1])
					if s <= len_:
						at = pts[q].lerp(pts[q + 1], s / maxf(len_, 0.001))
						dir = pts[q + 1] - pts[q]
						break
					s -= len_
			var root := (out[i] as Dictionary)["root"] as Node3D
			var y: float = on.call(at.x, at.y) if on.is_valid() else float(o.get("y", 0.0))
			var to := Vector3(at.x, y, at.y)
			var jump := root.position.distance_to(to) > 3.0
			root.position = to
			if dir.length() > 0.01:
				var yaw := atan2(dir.x, dir.y)
				root.rotation.y = yaw if jump or is_inf(goes[i][0]) else lerp_angle(root.rotation.y, yaw, 1.0 - exp(-3.0 * dt))
				goes[i][0] = yaw
			elif is_inf(goes[i][0]):
				root.rotation.y = i * 2.1
				goes[i][0] = root.rotation.y
			_live(z, out[i], float(o.get("pace", 1.15)) if dir.length() > 0.01 else 0.0, dt)
		if bells and not out.is_empty():
			ring[0] -= dt
			if ring[0] < 0.0:
				ring[0] = randf_range(2.0, 9.0)
				var root := (out[randi() % n] as Dictionary)["root"] as Node3D
				if root.visible:
					host.call("sound", "bell", z.global_transform * root.position + Vector3(0, float(d[1]) * 0.6, 0), 0.10))
	return out

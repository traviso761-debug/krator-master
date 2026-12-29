extends RefCounted
## THE SANCTUM'S LIGHT (2026-12-23): each zone's bounced light (a VoxelGI baked on the first visit, kept in user://sanctum), and the
## eye's setting, the fog and the hour as one walks from zone to zone. The method, for any large interior:
##   1. each zone owns a VoxelGI box in its own axes, `interior` where no sky is seen;
##   2. the bake sees STAND-INS: every surface wears its set's mean colour (sn_mats.gi), a lamp glass or a lit screen its glow, since
##      VoxelGI reads a StandardMaterial3D only and would take a shader's surface for bright white; parts drawn by MultiMesh are
##      baked as real meshes for the moment of the bake;
##   3. the result is written beside a hash of the geometry and the colours, so a changed room bakes again and an unchanged one loads.

const DIR := "user://sanctum/"
const VERSION := 5

## WHAT A LAMP STANDS IN. A volume keeps its light in 8 bits, up to `range`; more than that is cut off channel by channel, and what is left is white. The brass of a
## butter lamp a hand's breadth from its own flame gets a hundred times as much, and a polished floor shows the volume: beside every small warm lamp lay an ice-blue
## pool that no lamp had made. So: small pieces of which any lamp is this near (metres) are left out of the bake. 0, as in the Sanctum: none are
static var clear_of := 0.0
## WHO SHINES FOR THE OTHERS. `choose` lets some lamps of a room bounce for all of them, those that lie most central. One of those can be a wick among great lamps: it then shone for
## thirty-six of its own kind, and burnt the wall it stood by. true: of each lot the strongest one does it. false, as in the Sanctum, whose rooms were tuned to it: the most central one
static var strongest := false


static func _lamps_at(z: Node3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	if clear_of > 0.0:
		for l: Light3D in (z.get("lamps") as Array):
			if not l.is_class("AreaLight3D"):
				out.append(l.position)
	return out


static func _burnt(at: PackedVector3Array, b: AABB) -> bool:
	if b.size.x > 0.8 or b.size.y > 0.8 or b.size.z > 0.8:
		return false
	for p: Vector3 in at:
		if p.distance_squared_to(p.clamp(b.position, b.end)) < clear_of * clear_of:
			return true
	return false


static func key_of(z: Node3D, g: Dictionary, n: int) -> String:
	var h := hash(str(g) + str(VERSION))
	if clear_of > 0.0:
		h = hash([h, clear_of])
		for p: Vector3 in _lamps_at(z):
			h = hash([h, p.snappedf(0.02)])
	for c: Node in z.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh is ArrayMesh:
			var am: ArrayMesh = (c as MeshInstance3D).mesh
			h = hash([h, str(c.get_meta("key", "")), am.get_aabb().size.snappedf(0.01), c.get_meta("laid", am.surface_get_array_len(0)) if am.get_surface_count() > 0 else 0])
			h = hash([h, _face(z, str(c.get_meta("key", "")))])
		elif c is MultiMeshInstance3D:
			h = hash([h, (c as MultiMeshInstance3D).multimesh.instance_count, (c as MultiMeshInstance3D).get_aabb().size.snappedf(0.01)])
	for b: Array in (z.get("bake_only") as Array):
		h = hash([h, str(b)])
	return "%s%s-%08x" % [z.get("id"), "" if n == 0 else "-%d" % (n + 1), h & 0xffffffff]


static func _face(z: Node3D, key: String) -> String:
	if key == "":
		return ""
	var m: StandardMaterial3D = (z.get("mats") as Object).call("gi", key)
	return "%s %s %.3f" % [m.albedo_color.to_html(false), m.emission.to_html(false) if m.emission_enabled else "-", m.emission_energy_multiplier]


## WHICH LAMPS BOUNCE. The engine takes 32 lamps into a volume and no more (4.7.2, measured): the room's own, the sun, and whatever reaches
## in from next door through the volume's box in WORLD axes, which for a room standing askew is twice the room. Which 32 is a matter of the
## order they were set up in. So a hall with seventy lamps bounced one lot of them when one started there and another when one walked in, and
## the small gallery beside the great well bounced the well's lamps and stayed dark. Therefore each zone chooses: `MOST` of its lamps, or as
## many as its spec says ("bounces"), spread over the room, and each of them carries the light of those it stands for, so that none is lost.
## `over()` counts the places taken; the walk test wants none over 32, with every zone and its neighbours lit
const MOST := 20
const PLACES := 32


## how much light a lamp gives a room, roughly: its light at an ordinary distance, times the surface that gets it. A lamp that stands for the
## sun counts as more than any other
static func strength(l: Light3D) -> float:
	var e: float = float(l.get_meta("e", l.light_energy)) * l.light_indirect_energy * l.light_color.srgb_to_linear().get_luminance()
	if l is OmniLight3D:
		return e * 4.0 * PI * pow(minf(5.0, (l as OmniLight3D).omni_range * 0.5), 2.0 - (l as OmniLight3D).omni_attenuation)
	if l is SpotLight3D:
		var s := l as SpotLight3D
		return SUN if s.spot_attenuation == 0.0 else e * TAU * (1.0 - cos(deg_to_rad(s.spot_angle))) * pow(minf(5.0, s.spot_range * 0.5), 2.0 - s.spot_attenuation)
	if l.is_class("AreaLight3D"):
		var a: Vector2 = l.get("area_size")
		return e * a.x * a.y * PI
	return 0.0

const SUN := 1e6


## how far one lamp is from standing for another: the metres between them, and ten more for one of another sort or one that shines elsewhere
static func _apart(a: Light3D, b: Light3D) -> float:
	var d := a.position.distance_to(b.position)
	if a.get_class() != b.get_class():
		return d + 10.0
	return d if a is OmniLight3D else d + 10.0 * (1.0 - a.basis.z.dot(b.basis.z))


static func _boxes(z: Node3D) -> Array:
	var out: Array = []
	for g: Dictionary in [z.get("gi_spec")] + (z.get("gi_more") as Array):
		if not g.is_empty():
			out.append(z.global_transform * Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"]) * AABB(-(g["s"] as Vector3) * 0.5, g["s"]))
	return out


static func choose(z: Node3D) -> void:
	var boxes := _boxes(z)
	if boxes.is_empty() or not KFxSwitch.on("sn_sorted"):
		return
	var l: Array[Light3D] = []
	var w := PackedFloat32Array()
	var on := PackedByteArray()
	var left := int((z.get("spec") as Dictionary).get("bounces", MOST))
	for q: Light3D in (z.get("lamps") as Array):
		if q.light_bake_mode == Light3D.BAKE_DISABLED:
			continue
		q.set_meta("bounces", q.light_indirect_energy)      # (its own share, before it shines for others: tools/bounces.gd)
		q.light_bake_mode = Light3D.BAKE_DISABLED
		var b := q.global_transform * q.get_aabb()
		if not boxes.any(func(x: AABB) -> bool: return x.intersects(b)):
			continue
		var s := strength(q)
		if s == SUN:      # (the sun stands for itself)
			q.light_bake_mode = Light3D.BAKE_STATIC
			left -= 1
		elif s > 0.0:
			l.append(q)
			w.append(s)
			on.append(0)
	var n := l.size()
	var d := PackedFloat32Array()
	for i in n:
		for j in n:
			d.append(_apart(l[i], l[j]))
	# one after the other, the lamp that brings most light nearer to one that stands for it
	var near := PackedFloat32Array()
	near.resize(n)
	near.fill(20.0)
	for step in mini(left, n):
		var best := -1
		var most := -1.0
		for i in n:
			if on[i] == 0:
				var gain := 0.0
				for j in n:
					var x := minf(near[j], d[i * n + j])
					gain += w[j] * (near[j] * near[j] - x * x)
				if gain > most:
					most = gain
					best = i
		on[best] = 1
		for j in n:
			near[j] = minf(near[j], d[best * n + j])
	var sum := PackedFloat32Array()
	sum.resize(n)
	var who := PackedInt32Array()
	for i in n:
		who.append(i)
	for j in n:
		var to := j if on[j] == 1 else -1
		if to < 0:
			for i in n:
				if on[i] == 1 and (to < 0 or d[i * n + j] < d[to * n + j]):
					to = i
		if to >= 0:
			sum[to] += w[j]
			if strongest and w[j] > w[who[to]]:
				who[to] = j
	for i in n:
		if on[i] == 1:
			var q := l[who[i]]
			q.light_bake_mode = Light3D.BAKE_STATIC
			q.light_indirect_energy *= sum[i] / w[who[i]]


## the places taken in every zone's volume while one stands in `here` (a zone's name) and sees what one sees from there: [[zone, places]...]
static func places(zones: Dictionary, here: String) -> Array:
	var seen: Array = [here]
	for q: String in ((zones[here] as Node3D).get("spec") as Dictionary).get("sees", []):
		if zones.has(q):
			seen.append(q)
	var out: Array = []
	for id: String in seen:
		for box: AABB in _boxes(zones[id]):
			var n := 0
			for q: String in seen:
				for l: Light3D in ((zones[q] as Node3D).get("lamps") as Array):
					if l.light_bake_mode != Light3D.BAKE_DISABLED and box.intersects(l.global_transform * l.get_aabb()):
						n += 1
			out.append([id, n])
	return out


## HOW LARGE A BOX REALLY IS (4.7.2, read out of the engine's own shader and measured). It cuts a box into cubes: 2^n of them along its longest side, and along each of the others
## as many as that, or a half, a quarter, an eighth ... of them, the fewest that will still hold it. What that is more than was asked for lies beyond the far corner (+x, +y, +z in the
## box's own axes): one of 21 by 5.3 by 21 m, drawn round a storey, is 10.5 m high and lies on all of the next storey too. So write a box as large as it will be.
## tools/cut_rooms.gd says of each what it is, and what it reaches into
static func true_box(s: Vector3) -> Vector3:
	var long := maxf(s.x, maxf(s.y, s.z))
	var out := s
	for i in 3:
		var a := long
		while a * 0.5 >= s[i] - 0.0001 and s[i] > 0.0:
			a *= 0.5
		out[i] = a
	return out


## a box of `z` in the world, as the engine has it
static func true_bounds(z: Node3D, g: Dictionary) -> AABB:
	return z.global_transform * Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"]) * AABB(-(g["s"] as Vector3) * 0.5, true_box(g["s"]))


## the zone's VoxelGI (or two), from the store or baked now (0.5 to 2 s). Returns what happened: "" (none asked), "kept", "baked". Without a renderer
## (a test run with --headless) there is nothing to bake with: the engine hands back an empty volume, and one put into the store under this
## room's name would be taken for good by the next run that can draw, which then has no bounced light at all and does not say so. So none is baked there,
## and an empty one that lies in the store counts as none
static func bake(z: Node3D, force := false) -> String:
	if RenderingServer.get_rendering_device() == null:
		return ""
	var how := "" if (z.get("gi_spec") as Dictionary).is_empty() else _box(z, z.get("gi_spec"), 0, force)
	var more: Array = z.get("gi_more")      # (also where nobody said which is the first)
	for i in more.size():
		how = _box(z, more[i], i + 1, force)
	return how


static func _empty(d: VoxelGIData) -> bool:
	return d.get_octree_cells().is_empty()


static func _box(z: Node3D, g: Dictionary, n: int, force: bool) -> String:
	var nm := "GI" if n == 0 else "GI%d" % (n + 1)
	var v: VoxelGI = z.get_node_or_null(nm)
	if v == null:
		v = VoxelGI.new()
		v.name = nm
		v.transform = Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"])
		v.size = g["s"]
		v.subdiv = g["sub"]
		z.add_child(v)
		if n == 0:
			z.set("gi", v)
	var p := DIR + key_of(z, g, n) + ".res"
	var how := "kept"
	if not force and FileAccess.file_exists(p):
		v.data = ResourceLoader.load(p, "VoxelGIData", ResourceLoader.CACHE_MODE_IGNORE)
		if v.data != null and _empty(v.data):
			v.data = null
	if v.data == null:
		how = "baked"
		var hid: Array = []
		var tmp: Array = []
		var mats: Object = z.get("mats")
		var was := z.visible
		z.visible = true
		var out: Array = g.get("without", [])
		var lit := _lamps_at(z)
		for c: Node in z.get_children():
			if c is MeshInstance3D and out.has(str(c.get_meta("key", ""))):
				(c as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED      # (it gives none; it still gets its own)
		for c: Node in z.get_children():
			if c is MeshInstance3D and c.has_meta("key") and (c as MeshInstance3D).gi_mode == GeometryInstance3D.GI_MODE_STATIC:
				(c as MeshInstance3D).material_override = mats.call("gi", str(c.get_meta("key")))
				hid.append(c)
			elif c is MultiMeshInstance3D and (c as MultiMeshInstance3D).gi_mode == GeometryInstance3D.GI_MODE_STATIC:
				var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
				for i in mm.instance_count:
					var at := (c as Node3D).transform * mm.get_instance_transform(i)
					if clear_of > 0.0 and _burnt(lit, at * mm.mesh.get_aabb()):
						continue
					var mi := MeshInstance3D.new()
					mi.mesh = mm.mesh
					mi.transform = at
					for s in mm.mesh.get_surface_count():
						var m := mm.mesh.surface_get_material(s)
						mi.set_surface_override_material(s, mats.call("gi", m.resource_name) if m != null and m.resource_name != "" else mats.call("gi", str(c.get_meta("key", ""))))
					z.add_child(mi)
					tmp.append(mi)
		for b: Array in (z.get("bake_only") as Array):
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = b[1]
			mi.mesh = bm
			mi.transform = b[0]
			mi.material_override = mats.call("gi", str(b[2]))
			z.add_child(mi)
			tmp.append(mi)
		# "once": the engine asks every visible MultiMesh for its copies by itself, whatever its gi_mode says, and takes its shader for white (4.7.2): beside its stand-in every
		# repeated part stood in the volume a second time, chalk white, and also those that `_burnt` had left out. So they are hidden while it bakes. Only where a room asks for it:
		# the others were lit with that white in them
		var once: Array = []
		if g.get("once", false):
			once = z.find_children("*", "MultiMeshInstance3D", true, false).filter(func(c: Node) -> bool: return (c as Node3D).visible)
		for c: Node in once:
			(c as Node3D).visible = false
		v.bake(z, false)
		for c: Node in once:
			(c as Node3D).visible = true
		for c: Node in hid:
			(c as MeshInstance3D).material_override = null
		for c: Node in tmp:
			z.remove_child(c)
			c.free()
		z.visible = was
		if v.data != null and not _empty(v.data):
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
			ResourceSaver.save(v.data, p, ResourceSaver.FLAG_COMPRESS)
	if v.data != null:
		v.data.interior = g["interior"]
		v.data.energy = g["energy"]
		v.data.propagation = g["prop"]
		v.data.bias = g["bias"]
		v.data.normal_bias = g["nbias"]
		v.data.dynamic_range = g["range"]
		v.data.use_two_bounces = true
	return how

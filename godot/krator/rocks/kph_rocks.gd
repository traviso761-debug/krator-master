extends RefCounted
## Poly Haven's scanned rocks (CC0; godot/assets/third-party/polyhaven-rocks, LICENSES.md there). Public, so every checkout
## has them: the stations that need a real cliff, boulder or stone draw these (the owner's licensed rock packs stay with the
## open-world scatter, krator/rocks/README.md). The folder has a .gdignore: the glTFs are read at run time, never imported.
##
##   KPHRocks.parts(asset)            [{mesh, xform, aabb}] the asset's meshes as the file places them (aabb in the part's space)
##   KPHRocks.place(parent, asset, part, xf, look, collide)  one part as a MeshInstance3D at xf, seated as the caller says;
##                                    look = {"tint": Color, "snow": 0..1, "dust": 0..1} on the scan's own maps
##   KPHRocks.ASSETS                  what each asset is, its size at scale 1 (metres) and the use it suits
##
## Most scans stand on their origin; base() says where a part's lowest point is, for a caller seating it on the ground.

const DIR := "res://assets/third-party/polyhaven-rocks"
const SHADER := preload("res://krator/rocks/kph_rock.gdshader")

const ASSETS := {
	"namaqualand_cliff_02": {"size": [20.2, 7.2, 6.6], "use": "cliff"},
	"mountainside": {"size": [10.2, 10.5, 5.3], "use": "cliff"},
	"rock_face_01": {"size": [5.0, 3.6, 3.8], "use": "face"},
	"boulder_01": {"size": [1.3, 1.0, 1.8], "use": "boulder"},
	"namaqualand_boulder_02": {"size": [2.5, 0.9, 1.2], "use": "boulder"},
	"namaqualand_rocks_01": {"size": [0.23, 0.15, 0.22], "use": "stone"},
	"rock_moss_set_01": {"size": [2.2, 1.5, 3.4], "use": "mossy"},
}

static var _parts := {}
static var _mats := {}
static var _shapes := {}


static func present(asset: String) -> bool:
	return FileAccess.file_exists(_path(asset))


static func _path(asset: String) -> String:
	return ProjectSettings.globalize_path(DIR + "/" + asset + "/" + asset + ".gltf")


static func parts(asset: String) -> Array:
	if _parts.has(asset):
		return _parts[asset]
	var out: Array = []
	if present(asset):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(_path(asset), st) == OK:
			var scene := doc.generate_scene(st)
			if scene != null:
				_collect(scene, Transform3D.IDENTITY, out)
				scene.free()
	_parts[asset] = out
	return out


static func _collect(n: Node, xf: Transform3D, out: Array) -> void:
	var here := xf
	if n is Node3D:
		here = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var m: Mesh = _with_lods((n as MeshInstance3D).mesh)
		# the part keeps its own translation out: its origin is its own base, the caller places it
		out.append({"mesh": m, "xform": Transform3D(here.basis, Vector3.ZERO), "aabb": m.get_aabb(), "name": n.name})
	for c in n.get_children():
		_collect(c, here, out)


## the scan with its LODs generated (a boulder is 50-70 thousand vertices: the renderer drops to a coarse one by screen size)
static func _with_lods(m: Mesh) -> Mesh:
	var im := ImporterMesh.new()
	for si in m.get_surface_count():
		im.add_surface(m.surface_get_primitive_type(si), m.surface_get_arrays(si), [], {}, m.surface_get_material(si))
	im.generate_lods(25.0, 60.0, [])
	var out := im.get_mesh()
	return out if out != null and out.get_surface_count() > 0 else m


static func part_count(asset: String) -> int:
	return parts(asset).size()


## the material for an asset and a look, made once: the scan's maps on kph_rock.gdshader
static func material(asset: String, look: Dictionary) -> Material:
	var tint: Color = look.get("tint", Color(1, 1, 1))
	var snow := float(look.get("snow", 0.0))
	var dust := float(look.get("dust", 0.0))
	var key := "%s|%s|%.2f|%.2f" % [asset, tint.to_html(), snow, dust]
	if _mats.has(key):
		return _mats[key]
	var sm := ShaderMaterial.new()
	sm.shader = SHADER
	var src: StandardMaterial3D = null
	for p: Dictionary in parts(asset):
		var mm: Mesh = p["mesh"]
		var m0 := mm.surface_get_material(0)
		if m0 is StandardMaterial3D:
			src = m0
			break
	if src != null:
		sm.set_shader_parameter("albedo_tex", src.albedo_texture)
		sm.set_shader_parameter("normal_tex", src.normal_texture)
		sm.set_shader_parameter("has_normal", src.normal_texture != null)
		# ARM (occlusion, roughness, metal) where the scan packs it; a plain roughness map otherwise
		var rt := src.roughness_texture
		sm.set_shader_parameter("rough_tex", rt)
		sm.set_shader_parameter("has_rough", rt != null)
		sm.set_shader_parameter("rough_channel", 1 if src.roughness_texture_channel == BaseMaterial3D.TEXTURE_CHANNEL_GREEN else 0)
		sm.set_shader_parameter("ao_tex", src.ao_texture)
		sm.set_shader_parameter("has_ao", src.ao_texture != null)
	sm.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	sm.set_shader_parameter("snow", snow)
	sm.set_shader_parameter("dust", dust)
	_mats[key] = sm
	return sm


## one part of an asset at xf (scale in xf's basis); collide adds a body (its convex hull, volumetric: godot/CLAUDE.md rule 3)
static func place(parent: Node3D, asset: String, part: int, xf: Transform3D, look := {}, collide := true, name := "") -> MeshInstance3D:
	var P := parts(asset)
	if P.is_empty():
		return null
	var p: Dictionary = P[posmod(part, P.size())]
	var mi := MeshInstance3D.new()
	mi.name = name if name != "" else "Rock_" + asset
	mi.mesh = p["mesh"]
	mi.transform = xf * (p["xform"] as Transform3D)
	mi.material_override = material(asset, look)
	parent.add_child(mi)
	if collide:
		var sk := asset + "#" + str(posmod(part, P.size()))
		if not _shapes.has(sk):
			_shapes[sk] = (p["mesh"] as Mesh).create_convex_shape(true, true)
		var body := StaticBody3D.new()
		body.name = "Body"
		var cs := CollisionShape3D.new()
		cs.shape = _shapes[sk]
		body.add_child(cs)
		mi.add_child(body)
	return mi


## a part's footprint half-extents on the ground (x, z) under a yaw and a scale, for keeping clear of rooms
static func half_extents(asset: String, part: int, yaw: float, s: float) -> Vector2:
	var P := parts(asset)
	if P.is_empty():
		var sz: Array = (ASSETS.get(asset, {}) as Dictionary).get("size", [1, 1, 1])
		return Vector2(float(sz[0]), float(sz[2])) * 0.5 * s
	var p: Dictionary = P[posmod(part, P.size())]
	var ab: AABB = (p["xform"] as Transform3D) * (p["aabb"] as AABB)
	var hx := maxf(absf(ab.position.x), absf(ab.end.x))
	var hz := maxf(absf(ab.position.z), absf(ab.end.z))
	var c := absf(cos(yaw))
	var sn := absf(sin(yaw))
	return Vector2(c * hx + sn * hz, sn * hx + c * hz) * s


## a part's height at scale 1 (its bounds' height)
static func height(asset: String, part := 0) -> float:
	var P := parts(asset)
	if P.is_empty():
		return float(((ASSETS.get(asset, {}) as Dictionary).get("size", [1, 1, 1]) as Array)[1])
	var p: Dictionary = P[posmod(part, P.size())]
	return ((p["xform"] as Transform3D) * (p["aabb"] as AABB)).size.y


## where a part's lowest point sits against its origin at scale 1 (below zero for a scan centred on its origin)
static func base(asset: String, part := 0) -> float:
	var P := parts(asset)
	if P.is_empty():
		return 0.0
	var p: Dictionary = P[posmod(part, P.size())]
	return ((p["xform"] as Transform3D) * (p["aabb"] as AABB)).position.y

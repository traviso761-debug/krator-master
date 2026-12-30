extends Node
## Pictures of items for the inventory and equipment screens, and the item's model for the world.
##   const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
##   var thumbs := KItemThumbs.new(); add_child(thumbs)
##   rect.texture = thumbs.texture(id)      (at once: a plain tile of the item's kind; the picture replaces it in place
##                                           a few frames later, so nothing has to be bound again)
## Each picture is the item's own model (KItems' `glb`, or for an item with no model file one KItemModels draws in
## GDScript) drawn once in a small viewport of its own and kept, in memory and under user://item_thumbs. With no renderer
## (a headless test) the tiles stay. An item with no model of its own (a host's trade good, a field supply) has its
## picture baked in the repo (data/items/thumbs/<id>.png, by the Prop Viewer from a stand-in: krator/items/kitem_gaps.gd),
## shown first, with a renderer or without.

const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const SIZE := 112
const CACHE_DIR := "user://item_thumbs"
const MODEL_ROOT := "res://data/characters/"
## pictures baked into the repo (the Prop Viewer's --bake-gaps: the items with no model of their own), shown first
const BAKED_DIR := "res://data/items/thumbs"

signal drawn(id: String, img: Image)

static var _templates: Dictionary = {}       # item id -> Node3D (kept out of the tree), or null when it has no model

var _tex: Dictionary = {}                    # item id -> ImageTexture
var _queue: Array[String] = []
var _vp: SubViewport
var _cam: Camera3D
var _holder: Node3D
var _busy := ""
var _wait := 0
var rendered := 0
var can_render := true
## where the model to draw comes from (id -> Node3D): model() unless a caller (the Prop Viewer's bake) says otherwise
var models_from := Callable()


## the item's baked picture (data/items/thumbs/<id>.png): there for an item with no model of its own
static func baked_path(id: String) -> String:
	return "%s/%s.png" % [BAKED_DIR, id.validate_filename()]


static func has_baked(id: String) -> bool:
	return FileAccess.file_exists(baked_path(id))


static func model_path(id: String) -> String:
	var glb := str(KItems.get_item(id).get("glb", ""))
	if glb == "":
		return ""
	return glb if glb.begins_with("res://") else MODEL_ROOT + glb


## lets go of the models kept so far (a scene that goes calls this: what a script keeps would outlive the renderer at exit). They are made again when asked for
static func forget() -> void:
	for id: String in _templates:
		if _templates[id] is Node3D:
			(_templates[id] as Node3D).free()
	_templates.clear()


## the item has a model to draw: a glb, or one KItemModels builds
static func has_model(id: String) -> bool:
	return model_path(id) != "" or KItemModels.has(id)


## the item's model, a fresh copy in metres as its file has it (null when it has none here). An item with no glb that
## KItemModels draws takes that one
static func model(id: String) -> Node3D:
	if not _templates.has(id):
		var path := model_path(id)
		var node: Node3D = null
		if path != "" and FileAccess.file_exists(path):
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			preload("res://krator/glb_mips.gd").want(st)
			if doc.append_from_file(path, st) == OK:
				node = doc.generate_scene(st) as Node3D
		elif path == "" and KItemModels.has(id):
			node = KItemModels.build(id)
		_templates[id] = node
	var tpl: Node3D = _templates[id]
	return (tpl.duplicate() as Node3D) if tpl != null else null


## the box of every mesh under a node, in the node's own space
static func bounds(root: Node3D) -> AABB:
	var out := AABB()
	var first := true
	var stack: Array = [[root, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var top: Array = stack.pop_back()
		var n: Node = top[0]
		var xf: Transform3D = top[1]
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var bb: AABB = xf * (n as MeshInstance3D).mesh.get_aabb()
			out = bb if first else out.merge(bb)
			first = false
		for c in n.get_children():
			if c is Node3D:
				stack.append([c, xf * (c as Node3D).transform])
	return out


func _ready() -> void:
	can_render = DisplayServer.get_name() != "headless"
	if not can_render:
		return
	DirAccess.make_dir_recursive_absolute(CACHE_DIR)
	_vp = SubViewport.new()
	_vp.size = Vector2i(SIZE, SIZE)
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.84, 0.80)
	env.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = env
	_vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, 32.0, 0.0)
	sun.light_energy = 1.25
	_vp.add_child(sun)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_vp.add_child(_cam)
	_holder = Node3D.new()
	_vp.add_child(_holder)


## a plain tile in the colour of the item's kind, until its picture is drawn
static func tile(id: String) -> Image:
	var col := KItems.color(id)
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(col.r * 0.45, col.g * 0.45, col.b * 0.45, 1.0))
	img.fill_rect(Rect2i(SIZE / 4, SIZE / 4, SIZE / 2, SIZE / 2), Color(col.r, col.g, col.b, 1.0))
	return img


func texture(id: String) -> Texture2D:
	if id == "":
		return null
	if _tex.has(id):
		return _tex[id]
	var cached := "%s/%s.png" % [CACHE_DIR, id.validate_filename()]
	var img: Image = null
	# a baked picture first (data/ is .gdignore'd: read as a file), with a renderer or without
	if has_baked(id):
		img = Image.load_from_file(ProjectSettings.globalize_path(baked_path(id)))
		if img != null and img.get_width() == SIZE:
			var bt := ImageTexture.create_from_image(img)
			_tex[id] = bt
			return bt
		img = null
	if can_render and FileAccess.file_exists(cached):
		img = Image.load_from_file(cached)
	var have := img != null and img.get_width() == SIZE
	if not have:
		img = tile(id)
	var t := ImageTexture.create_from_image(img)
	_tex[id] = t
	if can_render and not have and has_model(id):
		_queue.append(id)
	return t


## draw the item's picture now, cached or baked or not (the Prop Viewer's bake); drawn(id, img) says when it is done
func draw(id: String) -> void:
	if not _tex.has(id):
		_tex[id] = ImageTexture.create_from_image(tile(id))
	if can_render and not _queue.has(id) and _busy != id:
		_queue.append(id)


func pending() -> int:
	return _queue.size() + (1 if _busy != "" else 0)


func _process(_dt: float) -> void:
	if not can_render:
		return
	if _busy != "":
		_wait -= 1
		if _wait > 0:
			return
		var img := _vp.get_texture().get_image()
		if img != null and not img.is_empty():
			img.convert(Image.FORMAT_RGBA8)
			(_tex[_busy] as ImageTexture).update(img)
			img.save_png("%s/%s.png" % [CACHE_DIR, _busy.validate_filename()])
			rendered += 1
			drawn.emit(_busy, img)
		for c in _holder.get_children():
			c.queue_free()
		_busy = ""
		return
	if _queue.is_empty():
		return
	var id: String = _queue.pop_front()
	var m: Node3D = models_from.call(id) if models_from.is_valid() else model(id)
	if m == null:
		return
	_holder.add_child(m)
	var bb := bounds(m)
	var ext := bb.size
	var longest := maxf(ext.x, maxf(ext.y, ext.z))
	if longest < 1e-4:
		m.queue_free()
		return
	# a long thin thing (a sword, a spear) lies corner to corner; anything else is seen a little from the side and above
	var thin := longest > 3.2 * (ext.x + ext.y + ext.z - longest) * 0.5
	var dir := Vector3(0.0, 0.0, 1.0)
	if thin:
		# look along its thinnest axis, with its long axis turned to the diagonal
		var long_axis := Vector3.RIGHT if ext.x >= ext.y and ext.x >= ext.z else (Vector3.UP if ext.y >= ext.z else Vector3.BACK)
		var thin_axis := Vector3.BACK if ext.z <= ext.x and ext.z <= ext.y else (Vector3.RIGHT if ext.x <= ext.y else Vector3.UP)
		if thin_axis == long_axis:
			thin_axis = Vector3.BACK if long_axis != Vector3.BACK else Vector3.RIGHT
		dir = thin_axis
		var up := long_axis.rotated(dir, deg_to_rad(-42.0))
		_cam.look_at_from_position(bb.get_center() + dir * (longest * 2.0 + 1.0), bb.get_center(), up)
		_cam.size = longest * 0.86
	else:
		dir = Vector3(0.45, 0.35, 1.0).normalized()
		_cam.look_at_from_position(bb.get_center() + dir * (longest * 2.0 + 1.0), bb.get_center(), Vector3.UP)
		_cam.size = longest * 1.18
	_cam.near = 0.01
	_cam.far = longest * 4.0 + 4.0
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_busy = id
	_wait = 3

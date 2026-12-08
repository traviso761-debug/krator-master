extends "res://erehwon_vale/ev_flora.gd"
## THE XANADU SPHERE'S PLANTS on the open world's ground (xanadu_open.gd; 01-FLORA-AIR-PLAN.md P2). The Vale's placer
## (erehwon_vale/ev_flora.gd: the Xanadu library's 38 species, the kit's zones and its pass table) on the Oidong valley's
## lattices (oidong/ov_flora.gd: trees in 12 m cells to 1.5 km, the floor's clusters in 5 m cells to 190 m, on a worker),
## carried onto the streamed ground:
##   - THE SCENE'S FRAME. The node hangs under xanadu_open's SceneAnchor (at -origin), so its own coordinates are the scene
##     frame's: the lattices are keyed by scene metres and a rebase moves no plant. The region (krator/xa_region_ground.gd)
##     answers height_at, lake_at, wet_at and clim_at in the same frame; the camera is carried into it here.
##   - THE KEEP-OUTS. Each place's footprint (the drawn index's towns: [x, z, ground, radius], the bake's FOOT_R) is the
##     town's own (its gardens and orchards come with its kit), the trails' tread and a margin stay clear, as do the
##     rivers' channels (the wet field, as the Vale's).

const TRAIL_CLEAR := 5.0            # metres either side of a trail's line kept clear of trees and clusters
const TRAIL_BIN := 4.0
const TOWN_K := 0.92                # the footprint's reach (its edge grows into the country)
const CORE_K := 0.45                # the share of it kept clear: the town's core. Between core and edge its gardens and orchards
                                    # (the kit's XPLANT trees) stand among the country's: no bare 2 km disc round Erehwon
const GARDEN := 0.45                # the chance a planted cell of the ring is a garden tree
const SHADOW_R := 80.0              # the hero trees that cast shadows: those within this of the lattice's centre, in quadrants
                                    # round it (the sun's cascades reach 160 m and cull a quadrant behind the eye). The whole
                                    # 260 m hero ring in one shadowed node cost the meadow 10 ms once the crowns were whole
const XHERO_R := 110.0             # past this a hero tree draws as its mid prototype (ov_flora's 260 m cost the meadow ~2 ms
                                    # of leaves once the crowns were whole; the Oidong scenes keep theirs)
const XMOVE := 50.0                 # the eye's move that recomputes the lattice (ov_flora's 220 m left the shadowed heroes behind)

var region: RefCounted = null
var towns_r: Array = []             # [x, z, core r, footprint r] in the scene frame
var trail_bins := {}                # Vector2i (TRAIL_BIN cells, scene frame) -> true


## the scene, the region (scene-frame ground) and the camera (local frame)
func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> bool:
	scene = p_scene
	ground = p_ground
	region = p_ground
	cam = p_cam
	var m: Dictionary = ground.get("meta")
	floor_m = LAKE
	kit = "xanadu"
	snow_m = float((m.get("climate", {}) as Dictionary).get("snowline_permanent_m", 99999.0))
	_keep_outs()
	# THE LIBRARY ON A WORKER (2.7 s warm from the cook's cache, 12 s cold: krator/cook.gd), so the scene opens at once and the
	# plants stand when it is read. The read needs the main thread's frames (a join from the main thread deadlocks it), so it
	# fills a helper of this script, never this node: nothing joins it, and a scene closed mid-read leaves only the helper
	if not FileAccess.file_exists(_lib_dir() + "protos.json") and not FileAccess.file_exists(_lib_dir() + "flora/protos.json"):
		push_warning("flora: no library at %s" % _lib_dir())
		return false
	var h: Node3D = (get_script() as GDScript).new()
	h.set("kit", kit)
	_lib_helper = h
	_lib_task = WorkerThreadPool.add_task(func() -> void:
		var t0 := Time.get_ticks_msec()
		h.set("lib_ok", h.call("_load_lib"))
		if bool(h.get("lib_ok")) and OS.get_environment("KRATOR_XA_PASS") != "0" and not OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("soft"):
			h.call("_soften_lib")
		h.set("lib_ms", Time.get_ticks_msec() - t0))
	return true


var lib_ok := false                 # the library read
var lib_ms := -1
var _lib_task := -1
var _lib_helper: Node3D = null


## the helper's read done: its prototypes are this node's, and the first lattice is asked for
func _adopt_lib() -> void:
	WorkerThreadPool.wait_for_task_completion(_lib_task)
	_lib_task = -1
	lib_ok = bool(_lib_helper.get("lib_ok"))
	lib_ms = int(_lib_helper.get("lib_ms"))
	protos = _lib_helper.get("protos")
	by_species = _lib_helper.get("by_species")
	soft_stats = _lib_helper.get("soft_stats")
	if not soft_stats.is_empty():
		print("xa_flora: softened %d solid meshes (%d vertices) in %d ms" % [soft_stats["meshes"], soft_stats["vertices"], soft_stats["ms"]])
	_lib_helper.free()
	_lib_helper = null
	# KRATOR_XA_PASS=0 draws the library as it came (the look pass's before shots)
	if lib_ok and OS.get_environment("KRATOR_XA_PASS") != "0":
		_dress_lib()
	# a lattice asked for while the library read was placed from no species: dropped, and the eye's asked for again
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_centre = Vector2(INF, INF)
	if lib_ok:
		_request(_eye())
	else:
		push_warning("flora: the library at %s did not load" % _lib_dir())


const CROWN_N := 0.25               # how far a crown's cards turn toward the crown's outward normal (foliage.gdshader crown_c.w)
const CROWN_SHADE := 0.35           # the depth of a crown's inner shade (crown_b.w: on the ambient light only, AO)
const CROWN_GLOW := 0.55            # a crown's leaves' translucency (foliage.gdshader back_light; 0.30 by default)
const PETAL_GLOW := 0.75            # a flower card's: a petal is thinner than a leaf
var dressed := {}                   # what _dress_lib did: {"crowns": parts given a crown}


## THE LOOK PASS ON THE LIBRARY (2026-12-08): each prototype's leaves are one whole crown, so the card's own normal and the
## clump AO (both made for a single clump) light it as a flat sheet. Each leaf part gets its own copy of its material with
## the crown's box from its mesh: shaded as a mass, darker low and deep inside. Other scenes on the library keep theirs
const SOFT_COS := 0.57              # cos 55 deg: faces meeting at less than this share their normal at the seam
var soft_stats := {}


## THE SOFTENED EDGES (the owner's bevelling, 2026-12-08): the kit's solids (the topiary's and the moss's mounds, the parasol
## pines' dishes, rocks, rods) come flat-shaded, each facet its own normal, and read as low-poly. On the library's worker
## (after _load_lib, before any lattice) every solid part's vertices that share a place average the normals of the faces
## meeting there within 55 degrees: the mounds round, a real crease (a dish's rim, a rock's break) stays. Leaves are left
func _soften_lib() -> void:
	var t0 := Time.get_ticks_msec()
	var done := {}
	var nv := 0
	var nm := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			# the kit's solids are on the library surface; leaves and bark tubes (smooth already, their seams the UV's) are left
			if mesh == null or (sm != null and (sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK)):
				continue
			if done.has(mesh):
				pt["mesh"] = done[mesh]
				continue
			var out := ArrayMesh.new()
			var changed := false
			for s in mesh.get_surface_count():
				var arr := mesh.surface_get_arrays(s)
				if mesh.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES and arr[Mesh.ARRAY_NORMAL] is PackedVector3Array:
					var k := _soft_normals(arr)
					if k > 0:
						changed = true
						nv += k
				out.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arr, [], _surface_lods(mesh, s))
				out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(s))
			var use: ArrayMesh = out if changed else mesh
			done[mesh] = use
			pt["mesh"] = use
			if changed:
				nm += 1
	soft_stats = {"meshes": nm, "vertices": nv, "ms": Time.get_ticks_msec() - t0}


## a surface's LOD index lists as add_surface_from_arrays takes them ({edge length: indices}). A mesh rebuilt from its arrays
## alone loses the LODs the import made: the softened library drew 6.2M primitives at the meadow stop for 4.0M (47.6 fps).
## Only the normals change, so the old lists index the same vertices
static func _surface_lods(mesh: ArrayMesh, s: int) -> Dictionary:
	var out := {}
	var sd: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), s)
	var lods: Array = sd.get("lods", [])
	var ic := int(sd.get("index_count", 0))
	var ib: PackedByteArray = sd.get("index_data", PackedByteArray())
	if lods.is_empty() or ic <= 0 or ib.is_empty():
		return out
	var wide := ib.size() >= ic * 4     # 32-bit indices past 65535 vertices, else 16-bit
	for l_v: Variant in lods:
		var l: Dictionary = l_v
		var b: PackedByteArray = l.get("index_data", PackedByteArray())
		var idx := PackedInt32Array()
		if wide:
			idx = b.to_int32_array()
		else:
			idx.resize(b.size() / 2)
			for i in idx.size():
				idx[i] = b.decode_u16(i * 2)
		out[float(l.get("edge_length", 0.0))] = idx
	return out


## the normals of the vertices that share a place averaged over the faces that meet there within SOFT_COS; returns how many moved
static func _soft_normals(arr: Array) -> int:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var at := {}
	for i in V.size():
		var key := Vector3i(roundi(V[i].x * 2000.0), roundi(V[i].y * 2000.0), roundi(V[i].z * 2000.0))
		if not at.has(key):
			at[key] = PackedInt32Array([i])
		else:
			# a packed array is a value: append to a local and store it back (a cast would append to a copy)
			var g: PackedInt32Array = at[key]
			g.append(i)
			at[key] = g
	var N2 := N.duplicate()
	var moved := 0
	for g_v: Variant in at.values():
		var g: PackedInt32Array = g_v
		if g.size() < 2:
			continue
		for i in g:
			var s := Vector3.ZERO
			for j in g:
				if N[i].dot(N[j]) >= SOFT_COS:
					s += N[j]
			if s.length_squared() > 1e-8:
				var n := s.normalized()
				if n.dot(N[i]) < 0.9999:
					moved += 1
				N2[i] = n
	arr[Mesh.ARRAY_NORMAL] = N2
	# a tangent made for the facet's normal is turned square to the new one (its handedness kept)
	if moved > 0 and arr[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (arr[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == V.size() * 4:
		var T: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
		for i in V.size():
			var t := Vector3(T[i * 4], T[i * 4 + 1], T[i * 4 + 2])
			var t2 := t - N2[i] * N2[i].dot(t)
			if t2.length_squared() > 1e-10:
				t2 = t2.normalized()
				T[i * 4] = t2.x
				T[i * 4 + 1] = t2.y
				T[i * 4 + 2] = t2.z
		arr[Mesh.ARRAY_TANGENT] = T
	return moved


## Each step can be left out for a before/after pair: KRATOR_XA_SKIP=<step>[,<step>] (vcol, crown)
func _dress_lib() -> void:
	var skip := OS.get_environment("KRATOR_XA_SKIP").split(",", false)
	var want := OS.get_environment("KRATOR_XA_WANT").split(",", false)   # steps off by default (glow: CROWN_GLOW read muddy)
	var n := 0
	var nv := 0
	var lin := {}                   # a material -> its copy that reads the vertex colours as linear
	var petal := {}                 # a flower material -> its copy with a petal's translucency
	var np := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			var sm := pt.get("material") as ShaderMaterial
			var mesh := pt.get("mesh") as Mesh
			# THE VERTEX COLOURS ARE LINEAR. world_import marks every vertex-coloured leaf and bark material srgb_vcol (a
			# GLTFDocument import converts COLOR_0 to sRGB), but this library's colours arrive as the kit wrote them, linear
			# (the oak's leaf 0x5a9a3a reads (0.17, 0.28, 0.02), its linear value with the kit's variation; decoded again it
			# drew (0.02, 0.06, 0.00): the near-black crowns of every shot before 2026-12-08). Bark the same. The ground's
			# clusters (ug|) are packed apart and do carry sRGB bytes (the blood lily's 248, 114, 40): they keep the decode
			if sm != null and not skip.has("vcol") and not pkey.begins_with("ug|") and (sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK) and bool(sm.get_shader_parameter("srgb_vcol")):
				if not lin.has(sm):
					var ml := sm.duplicate() as ShaderMaterial
					ml.set_shader_parameter("srgb_vcol", false)
					lin[sm] = ml
					nv += 1
				sm = lin[sm]
				pt["material"] = sm
			if skip.has("crown"):
				continue
			if sm == null or mesh == null or sm.shader != KratorBiome.FOLIAGE or bool(sm.get_shader_parameter("use_an")):
				continue
			var bb := mesh.get_aabb()
			# a crown, not a ground card or a sprig: taller than a man and wider than a bush
			if bb.size.y < 2.5 or maxf(bb.size.x, bb.size.z) < 2.5:
				continue
			# THE FLOWERS ARE NOT A CROWN (2026-12-08, the owner: "trumpet tree flowers need quality pass"). A tree's bloom
			# cards (the lotus trumpet's rim of lotuses, the bloom, orchid, star, swirl and ruffle cards: the kit's irid
			# flower materials) are merged per tree into one part whose box is the tree's, so the crown pass turned every
			# petal to face out of the tree and shaded the low ones as a crown's deep inside: the rim's flowers went flat and
			# dull. They keep their own card normal and take a petal's translucency instead. The flora export carries no irid
			# or aN flag (every leaf record reads false: a gap for its exporter) and the same sway for all; a flower is told by
			# its cut, alphaTest .4 (the leaves' default is .42). In a tree-sized part (the test above) that is a bloom card or a hanging
			# strand (beads, hair), and neither belongs to the crown's mass
			if absf(float(sm.get_shader_parameter("alpha_test")) - 0.4) < 0.004:
				if not skip.has("petal"):
					if not petal.has(sm):
						var mp := sm.duplicate() as ShaderMaterial
						mp.set_shader_parameter("back_light", PETAL_GLOW)
						petal[sm] = mp
					pt["material"] = petal[sm]
					np += 1
				continue
			var m2 := sm.duplicate() as ShaderMaterial
			var c := bb.get_center()
			m2.set_shader_parameter("crown_c", Vector4(c.x, c.y, c.z, CROWN_N))
			m2.set_shader_parameter("crown_b", Vector4(bb.position.y, bb.end.y, 0.5 * maxf(bb.size.x, bb.size.z), CROWN_SHADE))
			# the sun through the leaves seen from under the crown (foliage.gdshader BACKLIGHT, gated to the faces turned from it)
			if want.has("glow"):
				m2.set_shader_parameter("back_light", CROWN_GLOW)
			pt["material"] = m2
			n += 1
	dressed["crowns"] = n
	dressed["linear_vcol"] = nv
	dressed["petals"] = np
	print("xa_flora: the look pass dressed %d crown parts, %d flower parts, %d materials read linear" % [n, np, nv])


## still reading the library: a caller waits by letting frames pass (xanadu_open holds its shot batch), never by joining it
func loading() -> bool:
	return _lib_task != -1


## the plants round the eye are not standing yet: the library reading, a lattice computing, or the eye moved off the last one
func stale() -> bool:
	return loading() or _task != -1 or (lib_ok and (_centre.x == INF or _eye().distance_to(_centre) > XMOVE))


## no lattice while the library reads (it would place from no species and stand as the eye's: the first shot of a batch drew
## no plants, wind1 garden-walk-rain)
func _request(centre: Vector2) -> void:
	if loading():
		return
	super._request(centre)


func settle() -> void:
	if loading():
		return
	super.settle()


## the camera in the scene frame (x, z)
func _eye() -> Vector2:
	var s: Vector3 = region.call("local_to_scene", cam.global_position)
	return Vector2(s.x, s.z)


func _keep_outs() -> void:
	var idx: Dictionary = region.get("idx")
	var tw: Dictionary = idx.get("towns", {})
	for id: String in tw.keys():
		var v: Array = tw[id]
		var s: Vector2 = region.call("sphere_to_scene", float(v[0]), float(v[1]))
		var r := float(v[3]) if v.size() > 3 else 500.0
		towns_r.append([s.x, s.y, r * TOWN_K * CORE_K, r * TOWN_K])
	for tr_v: Variant in (idx.get("trails", []) as Array):
		var pts: Array = (tr_v as Dictionary)["pts"]
		for k in range(pts.size() - 1):
			var a: Vector2 = region.call("sphere_to_scene", float((pts[k] as Array)[0]), float((pts[k] as Array)[1]))
			var b: Vector2 = region.call("sphere_to_scene", float((pts[k + 1] as Array)[0]), float((pts[k + 1] as Array)[1]))
			var n := maxi(1, int(a.distance_to(b) / (TRAIL_BIN * 0.5)))
			for f in range(n + 1):
				var p := a.lerp(b, float(f) / n)
				trail_bins[Vector2i(floori(p.x / TRAIL_BIN), floori(p.y / TRAIL_BIN))] = true


## in a town's core, or on a trail (its tread and TRAIL_CLEAR either side)
func _in_house(x: float, z: float, pad: float) -> bool:
	for t_v: Variant in towns_r:
		var t: Array = t_v
		var dx := x - float(t[0])
		var dz := z - float(t[1])
		var r := float(t[2]) + pad
		if dx * dx + dz * dz < r * r:
			return true
	var c := Vector2i(floori(x / TRAIL_BIN), floori(z / TRAIL_BIN))
	var reach := int(ceil((TRAIL_CLEAR + pad) / TRAIL_BIN))
	for dj in range(-reach, reach + 1):
		for di in range(-reach, reach + 1):
			if trail_bins.has(c + Vector2i(di, dj)):
				return true
	return false


## THE SPHERE'S HILLS. The Vale's zones are its station's: the vale stops at `up` 0.22 (some 570 m over the lake on the flat)
## and the dry zone wants dry air, so the rim's moist hillsides between them grew nothing (look2: bare hills round every town).
## Here the low country reaches up the hills (the vale to `up` 0.45, fading), and its groves clump into woods (the forest
## where the grove noise is up): meadow with copses, a little dream-like, never a carpet
const HILL_UP := Vector2(0.48, 0.20)     # `up` where the hills' vale is gone, and where it is whole
const HILL_VALE := 0.85
const HILL_WOOD := 0.75


func zones(x: float, z: float, y: float) -> Dictionary:
	var Z: Dictionary = super.zones(x, z, y)
	var hill := _sm(HILL_UP.x, HILL_UP.y, float(Z["up"])) * (1.0 - float(Z["crag"])) * (1.0 - float(Z["dry"]))
	Z["vale"] = maxf(float(Z["vale"]), HILL_VALE * hill)
	Z["forest"] = maxf(float(Z["forest"]), HILL_WOOD * hill * smoothstep(0.35, 0.8, float(Z["grove"])))
	return Z


## in a town's ring (outside its core, inside its footprint)
func _in_ring(x: float, z: float) -> bool:
	for t_v: Variant in towns_r:
		var t: Array = t_v
		var d := Vector2(x - float(t[0]), z - float(t[1])).length()
		if d >= float(t[2]) and d < float(t[3]):
			return true
	return false


## the country's tree, or in a town's ring on gentle ground a garden tree (the kit's orchard, shade and yard trees)
func _tree_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if _in_ring(x, z) and not _in_house(x, z, 0.0) and (ground.call("lake_at", x, z) as Dictionary).is_empty() 			and Vector2(x, z).length() >= CITY_R and _slope(x, z, y) < 0.3:
		var h := KRand.cell(SEED + 77, int(floor(x / 3.0)), int(floor(z / 3.0)))
		if KRand.unit(h) < GARDEN and u < 0.6:
			var kinds: Array = ["orchard", "shade", "tree"]
			var list: Array = XPLANT[kinds[int(KRand.unit(KRand.mix32(h + 1)) * 3.0) % 3]]
			var sp := str(list[int(u2 * list.size()) % list.size()])
			if by_species.has(sp):
				return sp
	return super._tree_species(x, z, y, u, u2)


## THE TILES (P5 perf gate, 2026-12-07). The Vale's placer draws each prototype as one MultiMesh over the lattice's whole
## 3 km disc, so nothing was culled: every tree behind the eye was drawn, the hero ones in every shadow pass (the open meadow
## 43 fps on the RTX lane, 21 ms with the sward off). Here the far ("mid") prototypes, 260 m to 1.5 km, are cut into the four
## quadrants round the lattice's centre, each its own MultiMeshInstance3D with a tight box: the camera's frustum and the
## shadow cascades take only the quadrants they see. The near ones (hero trees to 260 m, the ground's clusters to 190 m) stay
## one node each. Not finer: every node on the foliage and bark shaders takes 16 slots of the instance-uniform buffer (65536),
## and 1 km tiles overflowed it in the meadow (some 3,700 flora nodes; an overflowing node draws nothing). The lattice, its
## hashes and its counts are the Vale's, unchanged
## --flora-untiled: the Vale's one MultiMesh a prototype, for an A/B in the perf gate
var UNTILED := OS.get_cmdline_user_args().has("--flora-untiled")
var tile_pools := {}                # "pkey" (near) or "pkey@q" (far, quadrant q) -> Array of MultiMeshInstance3D (one a part)
var tile_boxes := {}                # the same keys -> AABB of its instances (padded by the prototype's height)


func _tile_pool(tkey: String, pkey: String) -> Array:
	if tile_pools.has(tkey):
		return tile_pools[tkey]
	var nodes := []
	var no_shadow := OS.get_cmdline_user_args().has("--flora-no-shadow")
	var ON := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var OFF := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# shadows: the near heroes' tiles (_compute: "@s<quadrant>") and the ground's boulders and stones. A near hero casts from
	# its mid prototype (the same tree at a third of the cards), drawn shadows-only beside the hero, which casts none: the
	# hero's leaf cards in the sun's cascades were what the meadow's frame could not afford (fill, 2026-12-07)
	var draws := [[pkey, OFF]]
	if pkey.begins_with("ug|oid_boulder") or pkey.begins_with("ug|oid_stones"):
		draws = [[pkey, OFF if no_shadow else ON]]
	elif tkey.contains("@s") and not no_shadow:
		var mid := pkey.left(pkey.length() - 1) + "1"
		draws = [[pkey, OFF], [mid, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY]] if protos.has(mid) else [[pkey, ON]]
	var pi := 0
	for dr: Array in draws:
		for pt_v: Variant in ((protos.get(str(dr[0]), {}) as Dictionary).get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mmi := MultiMeshInstance3D.new()
			mmi.name = ("Flora_%s_%d" % [tkey.replace("|", "_").replace("@", "_").replace(",", "_"), pi]).validate_node_name()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = bool(pt.get("use_colors", false))
			mm.mesh = pt["mesh"]
			mm.instance_count = 0
			mmi.multimesh = mm
			mmi.material_override = pt["material"]
			mmi.cast_shadow = dr[1]
			add_child(mmi)
			nodes.append(mmi)
			pi += 1
	tile_pools[tkey] = nodes
	return nodes


## the Vale's lattice, then (still on the worker) each prototype's buffer split by tile: R["tiles"], tkey -> [pkey, buffer, box]
func _compute(centre: Vector2) -> Dictionary:
	var R: Dictionary = super._compute(centre)
	if UNTILED:
		return R
	var P: Dictionary = R["pools"]
	var T := {}
	for pkey: String in P.keys():
		var buf: PackedFloat32Array = P[pkey]
		var H := float((protos.get(pkey, {}) as Dictionary).get("H", 20.0))
		var reach := H * 1.3 + 4.0
		# the hero prototypes (to HERO_R) and the ground's clusters (to UG_R) stand round the eye: one node each
		var near := pkey.ends_with("|2") or pkey.begins_with("ug|")
		var mid_key := pkey.left(pkey.length() - 1) + "1" if pkey.ends_with("|2") else ""
		if mid_key != "" and not protos.has(mid_key):
			mid_key = ""
		for k in int(buf.size() / 12):
			var x := buf[k * 12 + 3]
			var y := buf[k * 12 + 7]
			var z := buf[k * 12 + 11]
			var tkey := pkey
			var draw := pkey
			var quad := (1 if x >= centre.x else 0) + (2 if z >= centre.y else 0)
			var d := Vector2(x, z).distance_to(centre)
			if not near:
				tkey = "%s@%d" % [pkey, quad]
			elif mid_key != "" and d > XHERO_R:
				draw = mid_key
				tkey = "%s@h%d" % [mid_key, quad]
			elif pkey.ends_with("|2") and d <= SHADOW_R:
				tkey = "%s@s%d" % [pkey, quad]
			if not T.has(tkey):
				T[tkey] = [draw, [], AABB(Vector3(x, y, z), Vector3.ZERO), buf]
			var e: Array = T[tkey]
			# the instance's index (an Array is shared; a packed array taken out of one is a copy, and appending to it
			# filled nothing: every tile drew empty, perf8)
			(e[1] as Array).append(k)
			e[2] = (e[2] as AABB).merge(AABB(Vector3(x - reach, y - 2.0, z - reach), Vector3(2.0 * reach, reach + 2.0, 2.0 * reach)))
	# each tile's buffer filled once from its indices
	for tkey: String in T.keys():
		var e: Array = T[tkey]
		var idx: Array = e[1]
		var src: PackedFloat32Array = e[3]
		var out := PackedFloat32Array()
		out.resize(idx.size() * 12)
		for n in idx.size():
			var k := int(idx[n])
			for q in 12:
				out[n * 12 + q] = src[k * 12 + q]
		T[tkey] = [e[0], out, e[2]]
	R["tiles"] = T
	return R


func _apply(R: Dictionary) -> void:
	if UNTILED:
		super._apply(R)
		return
	_centre = R["centre"]
	var T: Dictionary = R["tiles"]
	# a tile the lattice left is freed, never hidden: a hidden node still holds its 16 slots of the instance-uniform buffer
	for tkey: String in tile_pools.keys():
		if not T.has(tkey):
			for mmi_v: Variant in (tile_pools[tkey] as Array):
				(mmi_v as MultiMeshInstance3D).queue_free()
			tile_pools.erase(tkey)
			tile_boxes.erase(tkey)
	for tkey: String in T.keys():
		var e: Array = T[tkey]
		var buf: PackedFloat32Array = e[1]
		var cnt := int(buf.size() / 12)
		tile_boxes[tkey] = e[2]
		for mmi_v: Variant in _tile_pool(tkey, str(e[0])):
			var mmi := mmi_v as MultiMeshInstance3D
			var mm := mmi.multimesh
			mm.instance_count = cnt
			if mm.use_colors:
				var cb := PackedFloat32Array()
				cb.resize(cnt * 16)
				for k in cnt:
					for q in 12:
						cb[k * 16 + q] = buf[k * 12 + q]
					cb[k * 16 + 12] = 1.0
					cb[k * 16 + 13] = 1.0
					cb[k * 16 + 14] = 1.0
					cb[k * 16 + 15] = 1.0
				mm.buffer = cb
			else:
				mm.buffer = buf
			mmi.position = Vector3.ZERO
			mmi.custom_aabb = e[2]
			mmi.visible = cnt > 0
	counts["trees"] = int((R["n"] as Dictionary)["trees"])
	counts["clusters"] = int((R["n"] as Dictionary)["clusters"])
	counts["planted"] = int((R["n"] as Dictionary).get("planted", 0))
	ready_once = true


func _process(_dt: float) -> void:
	if _lib_task != -1:
		if WorkerThreadPool.is_task_completed(_lib_task):
			_adopt_lib()
		return
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if cam == null or region == null or not lib_ok:
		return
	var c := _eye()
	if _centre.x == INF or c.distance_to(_centre) > XMOVE:
		_request(c)

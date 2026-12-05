extends SceneTree
## The fallen building reads as rubble, its breaks as broken (krator/destruct/PLAN.md, "The heap", "Straight cuts",
## "Broken cores"), headless:
##   <godot> --headless --path godot --script res://tests/destruct/heap_test.gd
## Needs the kit packs in godot/data/kits (highlands-rustic, yuni, tents).
var fails := 0
var passes := 0
var city: KratorMultikitCity = null

const STONE := "highlands-rustic:hl_rus_wynd_house_a#0"   # stone, two storeys, rendered
const MUD := "yuni:poor_mud_house#0"                     # earth walls
const TENT := "tents:tn-ridge-s#0"                       # canvas on poles


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	heap_field()
	city = KratorMultikitCity.new()
	city.load_textures = false
	for pid: String in [STONE, MUD, TENT]:
		city.only_protos[pid] = true
	for kit: String in ["highlands-rustic", "yuni", "tents"]:
		city.ensure_kit(kit)
	for pid: String in [STONE, MUD, TENT]:
		if not city.protos.has(pid):
			ok("the pack holds " + pid, false, "missing: link godot/data/kits")
			_end()
			return
	KDestructParams.on = true
	straight()
	cores()
	shown()
	heap_fall()
	_end()


## the heap's field on its own: what is put in stays in (the slump moves it, loses none), and it lies no steeper than the
## angle of repose. Negative: with no slump the same pile stands steeper than rubble can
func heap_field() -> void:
	var h := KDestructHeap.new(AABB(Vector3(-4.0, 0.0, -4.0), Vector3(8.0, 4.0, 8.0)))
	var put := 0.0
	for k in 12:
		var c := Vector2(-2.0 + 0.35 * k, 1.5 - 0.25 * k)
		var v := 1.5 + 0.2 * k
		h.deposit(c, v, 1.4)
		put += v
	ok("the heap holds what was put in it", absf(h.volume() - put) < put * 0.001, "%.3f of %.3f m3" % [h.volume(), put])
	var steep := _steepest(h)
	ok("it lies no steeper than the angle of repose", steep <= KDestructHeap.REPOSE * 1.02, "steepest %.2f (repose %.2f)" % [steep, KDestructHeap.REPOSE])
	ok("a house's walls make a heap a metre or two high", h.peak() > 0.5 and h.peak() < 3.5, "%.2f m" % h.peak())
	var h2 := KDestructHeap.new(AABB(Vector3(-4.0, 0.0, -4.0), Vector3(8.0, 4.0, 8.0)))
	h2.slump_on = false
	for k2 in 12:
		h2.deposit(Vector2(-2.0 + 0.35 * k2, 1.5 - 0.25 * k2), 1.5 + 0.2 * k2, 1.4)
	ok("without the slump the pile stands steeper than rubble can (negative)", _steepest(h2) > KDestructHeap.REPOSE * 1.2, "steepest %.2f" % _steepest(h2))
	ok("a canvas or timber piece makes no rubble; masonry does", KDestructHeap.volume_of("cloth", 50.0) == 0.0 and KDestructHeap.volume_of("wood", 50.0) == 0.0 and KDestructHeap.volume_of("stone", 2300.0) > 0.99)


static func _steepest(h: KDestructHeap) -> float:
	var m := 0.0
	for j in h.nz:
		for i in h.nx - 1:
			m = maxf(m, absf(h.h[j * h.nx + i + 1] - h.h[j * h.nx + i]) / KDestructHeap.CELL)
	for j2 in h.nz - 1:
		for i2 in h.nx:
			m = maxf(m, absf(h.h[(j2 + 1) * h.nx + i2] - h.h[j2 * h.nx + i2]) / KDestructHeap.CELL)
	return m


## the cut runs straight along the cells' sides: every wall chunk's triangles lie inside its cell and storey band, so a
## hole's rim is a line, not teeth of whole triangles. Negative: the prototype's own triangles (split to the longest edge
## only, as the cut was before) reach across the cells' sides
func straight() -> void:
	for fine: Dictionary in [{}, {"cell": 1.25, "band": 1.5}]:
		# (the open cut: its faces as cut, without the break faces that go back into the wall)
		var cut := KDestructCut.cut(STONE, city.protos[STONE], false, fine)
		var cell := float(cut["cell"])
		var org: Vector2 = cut["org"]
		var band := float(fine.get("band", KDestructCut.BAND))
		var out := 0
		var walls := 0
		for ch: Dictionary in cut["chunks"]:
			if String(ch["phase"]) != "wall":
				continue
			walls += 1
			var kp := String(ch["key"]).split(":")
			var lo := Vector3(org.x + float(kp[1]) * cell, float(kp[3]) * band, org.y + float(kp[2]) * cell)
			var mesh: ArrayMesh = ch["mesh"]
			for s in mesh.get_surface_count():
				for v: Vector3 in (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
					if v.x < lo.x - 0.002 or v.x > lo.x + cell + 0.002 or v.z < lo.z - 0.002 or v.z > lo.z + cell + 0.002 or v.y < lo.y - 0.002 or v.y > lo.y + band + 0.002:
						out += 1
		ok("cut %s: every wall chunk lies inside its cell and band" % ("fine" if not fine.is_empty() else "default"), walls > 0 and out == 0, "%d points out of %d chunks' cells" % [out, walls])
	# (negative) the same prototype's triangles before the cut along the sides: many cross a cell's side
	var across := 0
	for s_v: Variant in city.protos[STONE].get("surfaces", []):
		var s: Dictionary = s_v
		var arr: Array = s.get("arrays", [])
		if arr.is_empty() and s.get("mesh") is Mesh:
			arr = (s["mesh"] as Mesh).surface_get_arrays(int(s.get("surface_index", 0)))
		if arr.is_empty():
			continue
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		for k in range(0, I.size(), 3):
			var a := V[I[k]]
			var b := V[I[k + 1]]
			var c := V[I[k + 2]]
			for ax in [0, 2]:
				var lo2 := floorf(minf(a[ax], minf(b[ax], c[ax])) / KDestructCut.CELL + 1e-4)
				var hi2 := floorf(maxf(a[ax], maxf(b[ax], c[ax])) / KDestructCut.CELL - 1e-4)
				if hi2 > lo2:
					across += 1
					break
	ok("the prototype's own triangles reach across the cells' sides (negative)", across > 50, "%d triangles" % across)


## a break shows the wall's core: the break faces are a surface of their own in a rough core material by what the wall is
## built of (a render's: its backing's), not the face's dressed plaster or stone. Negative: canvas has no core, a tent's
## torn cloth closes in the canvas itself (its poles break to end grain)
func cores() -> void:
	var cut := KDestructCut.cut(STONE, city.protos[STONE])
	var n := 0
	var same := 0
	var by := {}
	for ch: Dictionary in cut["chunks"]:
		var mesh: ArrayMesh = ch["mesh"]
		var cs: Dictionary = ch.get("cores", {})
		for si: int in cs:
			n += 1
			var m := mesh.surface_get_material(si)
			by[String(cs[si])] = true
			if m != KDestructCut.core_mat(String(cs[si])):
				same += 1
			for s2 in mesh.get_surface_count():
				if not cs.has(s2) and mesh.surface_get_material(s2) == m:
					same += 1
	ok("the stone house's breaks show its core, a surface of their own", n > 20 and same == 0, "%d core surfaces, classes %s" % [n, str(by.keys())])
	ok("a render breaks to what is under it: no core is plaster or paint", not by.has("plaster") and not by.has("painted"), str(by.keys()))
	ok("the core is rough and textured where the library is in the checkout", KDestructCut.core_mat("stone") is StandardMaterial3D and (KDestructCut.core_mat("stone") as StandardMaterial3D).roughness >= 0.9)
	var tent := KDestructCut.cut(TENT, city.protos[TENT])
	var tcls := {}
	var tcap := 0
	for ch2: Dictionary in tent["chunks"]:
		for c2: Variant in (ch2.get("cores", {}) as Dictionary).values():
			tcls[String(c2)] = true
		tcap += int(ch2["capped"])
	ok("a tent's canvas has no core: its tears close in the cloth (negative)", tcap > 0 and not tcls.has("cloth") and KDestructCut.core_mat("cloth") == null, "cores %s, %d capped edges" % [str(tcls.keys()), tcap])


## a break face shows only where the wall has broken: a standing chunk draws its faces alone while every chunk beside it
## stands; when one goes, the chunks beside it show their break faces toward it, and none toward the rest; the piece that
## falls shows all of its own. Negative: drawn whole, as the cut holds it, a standing chunk shows its break faces at every
## seam (a single-sheet gable's run 0.4 m into the room)
func shown() -> void:
	var w := KDestructWorld.new()
	root.add_child(w)
	var b := KDestructible.new()
	w.add_child(b)
	b.take(STONE, city.protos[STONE], {"id": "stone"}, null)
	w.buildings.append(b)
	var drawn := 0
	var whole := 0
	for i in b.chunks.size():
		var mi := b.st[i]["node"] as MeshInstance3D
		drawn += _core_tris(mi.mesh, {})
		var cn := mi.get_node_or_null("Caps") as MeshInstance3D
		if cn != null and cn.mesh != null:
			drawn += 1
		whole += _core_tris(b.chunks[i]["mesh"], b.chunks[i].get("cores", {}))
	ok("all standing, no break face is drawn", drawn == 0, "%d" % drawn)
	ok("drawn whole, the standing chunks would show their break faces at every seam (negative)", whole > 1000, "%d triangles" % whole)
	# the upper storey's largest wall chunk goes: its neighbours show their faces toward it
	var gone := -1
	var big := 0.0
	for i2 in b.chunks.size():
		var k2 := String(b.chunks[i2]["key"])
		if k2.begins_with("wall:") and k2.ends_with(":1") and float(b.chunks[i2]["area"]) > big:
			big = float(b.chunks[i2]["area"])
			gone = i2
	if gone < 0:
		ok("the stone house has an upper storey", false)
		w.queue_free()
		return
	var gk := String(b.chunks[gone]["key"])
	b._break(gone, "test", Vector3.ZERO)
	var toward := 0
	var wrong := 0
	for j in b.chunks.size():
		if j == gone or String(b.st[j]["state"]) != "standing":
			continue
		var cn2 := (b.st[j]["node"] as MeshInstance3D).get_node_or_null("Caps") as MeshInstance3D
		var n_here := _core_tris(cn2.mesh, {}) if cn2 != null and cn2.mesh != null else 0
		var parts: Dictionary = b.chunks[j].get("cap_parts", {})
		var expect := 0
		for nb: String in parts:
			if nb.begins_with("~"):
				continue
			if nb == gk or nb == "" or String(b.st[b._by_key.get(nb, 0)]["state"]) != "standing":
				for cc: String in (parts[nb] as Dictionary):
					expect += (parts[nb][cc]["i"] as PackedInt32Array).size() / 3
		if parts.has(gk):
			toward += n_here
		if n_here != expect:
			wrong += 1
	ok("one chunk gone, those beside it show their break faces toward it, and only those", toward > 0 and wrong == 0, "%d triangles toward it, %d chunks wrong" % [toward, wrong])
	var fell := _core_tris((b.st[gone]["node"] as MeshInstance3D).mesh, b.chunks[gone].get("cores", {}))
	ok("the piece that falls shows all its break faces", fell > 0 and (b.st[gone]["node"] as MeshInstance3D).mesh == b.chunks[gone]["mesh"], "%d" % fell)
	# a roof meets the gable at a joint, not a tear: the gable piece that most roof ends are set in goes, and the roof
	# standing over it shows none of their break faces (they would stand as a sheet in the gable's plane, across the hole).
	# Negative: those faces are there, and drawn as tears they would show
	var joint := {}
	for j2 in b.chunks.size():
		for nb2: String in (b.chunks[j2].get("cap_parts", {}) as Dictionary):
			if nb2.begins_with("~wall:"):
				for cc2: String in (b.chunks[j2]["cap_parts"][nb2] as Dictionary):
					joint[nb2.substr(1)] = int(joint.get(nb2.substr(1), 0)) + (b.chunks[j2]["cap_parts"][nb2][cc2]["i"] as PackedInt32Array).size() / 3
	var gable := ""
	for wk: String in joint:
		if gable == "" or int(joint[wk]) > int(joint[gable]):
			gable = wk
	if gable == "":
		ok("the stone house's roof has ends set in its walls", false)
		w.queue_free()
		return
	b._break(int(b._by_key[gable]), "test", Vector3.ZERO)
	var shown_joint := 0
	var as_tears := 0
	for j3 in b.chunks.size():
		if String(b.st[j3]["state"]) != "standing" or not String(b.chunks[j3]["key"]).begins_with("roof:"):
			continue
		var parts3: Dictionary = b.chunks[j3].get("cap_parts", {})
		if not parts3.has("~" + gable):
			continue
		var cn3 := (b.st[j3]["node"] as MeshInstance3D).get_node_or_null("Caps") as MeshInstance3D
		var tear_only := 0
		for nb3: String in parts3:
			if not nb3.begins_with("~") and (nb3 == "" or String(b.st[b._by_key.get(nb3, 0)]["state"]) != "standing"):
				for cc3: String in (parts3[nb3] as Dictionary):
					tear_only += (parts3[nb3][cc3]["i"] as PackedInt32Array).size() / 3
		shown_joint += (_core_tris(cn3.mesh, {}) if cn3 != null and cn3.mesh != null else 0) - tear_only
		var renamed := {}
		for nb4: String in parts3:
			renamed[nb4.trim_prefix("~")] = parts3[nb4]
		var as_tear := KDestructCut.caps_mesh({"cap_parts": renamed}, func(k: String) -> bool: return String(b.st[b._by_key.get(k, 0)]["state"]) == "standing")
		as_tears += _core_tris(as_tear, {}) - tear_only
	ok("the gable piece %s gone, the roof over it shows no break face where it was set in it" % gable, shown_joint == 0, "%d triangles" % shown_joint)
	ok("drawn as tears, the roof's ends would stand across the hole (negative)", as_tears > 50, "%d triangles" % as_tears)
	w.queue_free()


## the triangles of a mesh's core surfaces (cores: surface index -> class; {}: every surface in a core material)
static func _core_tris(m: Mesh, cores: Dictionary) -> int:
	if m == null:
		return 0
	var mats := {}
	for k: String in KDestructCut.CORES:
		mats[KDestructCut.core_mat(k)] = true
	var n := 0
	for s in m.get_surface_count():
		if (not cores.is_empty() and not cores.has(s)) or (cores.is_empty() and not mats.has(m.surface_get_material(s))):
			continue
		n += (m.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return n


## a house that comes down leaves a heap: its masonry's rubble round where it fell, the later pieces lying on it and the
## heap round their feet, walked up a step at a time. Negative: the heap off, the pieces lie on the bare ground, none on
## another's rubble
func heap_fall() -> void:
	var res := {}
	for on: bool in [true, false]:
		var w := KDestructWorld.new()
		root.add_child(w)
		var b := KDestructible.new()
		w.add_child(b)
		b.heap_on = on
		b.take(MUD, city.protos[MUD], {"id": "mud" + str(on), "xf": Transform3D(Basis(), Vector3(0.0, 0.0, 0.0))}, null)
		w.buildings.append(b)
		b.collapse(Vector3(0.0, 0.0, 20.0))
		var t := 0.0
		while (t < 12.0 and not b.is_settled()) or t < 2.0:
			w.step(0.05)
			t += 0.05
		var expect := 0.0
		var lifted := 0
		var landed := 0
		for i: int in b._rest:
			landed += 1
			expect += KDestructHeap.volume_of(String(b.chunks[i]["cls"]), float(b.chunks[i]["mass"]))
			var rb: AABB = b._rest[i]
			var c := rb.get_center()
			if rb.position.y > b.support_base(c.x, c.z) + 0.15:
				lifted += 1
		res[on] = {"vol": b.heap.volume(), "expect": expect, "lifted": lifted, "landed": landed, "peak": b.heap.peak(), "b": b, "w": w}
	var r1: Dictionary = res[true]
	var r0: Dictionary = res[false]
	ok("the mud house's fall leaves a heap holding its masonry's rubble", float(r1["vol"]) > 1.0 and absf(float(r1["vol"]) - float(r1["expect"])) < float(r1["expect"]) * 0.01,
		"%.1f m3 of %.1f, %.2f m high, %d pieces down" % [float(r1["vol"]), float(r1["expect"]), float(r1["peak"]), int(r1["landed"])])
	ok("pieces that fell later lie on the heap, off the ground", int(r1["lifted"]) >= maxi(3, int(r1["landed"]) / 5), "%d of %d" % [int(r1["lifted"]), int(r1["landed"])])
	ok("the heap off, no heap and the pieces lie on the bare ground (negative)", float(r0["vol"]) == 0.0 and int(r0["lifted"]) < int(r1["lifted"]) / 2,
		"%d of %d off the ground" % [int(r0["lifted"]), int(r0["landed"])])
	# walked up: a walker on the heap's slope stands on its top; from the ground, not onto a top higher than a step
	var b1: KDestructible = r1["b"]
	var best := Vector2.ZERO
	var bh := 0.0
	for j in b1.heap.nz:
		for i2 in b1.heap.nx:
			if b1.heap.h[j * b1.heap.nx + i2] > bh:
				bh = b1.heap.h[j * b1.heap.nx + i2]
				best = Vector2(b1.heap.o.x + i2 * KDestructHeap.CELL, b1.heap.o.y + j * KDestructHeap.CELL)
	var top := b1.support_at(best.x, best.y)
	var fy := b1.floor_at(best.x, best.y, top - 0.1)
	ok("a walker on the heap stands on its top", fy != -INF and absf(fy - top) < 0.6 and fy > b1.support_base(best.x, best.y) + 0.2, "%.2f m, its top %.2f" % [fy, top])
	var fg := b1.floor_at(best.x, best.y, b1.support_base(best.x, best.y))
	ok("from the ground a walker does not step onto the heap's top (%.1f m high)" % bh, bh > KRuin.STEP and fg < top - 0.1, "%.2f against %.2f" % [fg, top])
	for on2: bool in res:
		(res[on2]["w"] as Node).queue_free()


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)

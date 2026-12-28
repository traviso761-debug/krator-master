extends RefCounted
## A CAPE as a sheet of cloth (the owner, 2026-12-01: "getting trailing capes to move realistically, without clipping").
## The Godot-native capes (tools/godot_native_garments dorsal_cloth_cape) are a grid of vertices skinned to the hips and
## the spine with no cloth joints: they rode the back as a board. This simulates the grid itself and hands the result to
## the garment's shader as a displacement from the skinned pose, so the mesh, its skin and its material stay as they are:
##   - the cape's vertices are a grid in UV (u across, v down the back); every other column and every row is a particle
##   - each frame the particles' ANIMATED places are worked out as the GPU skins them (the same binds and weights)
##   - Verlet in the skeleton's own space: all of the skeleton's own motion, a share of the figure's motion through the
##     world (WORLD_INERTIA), and all of the air that motion makes: the cloth is blown back by a run and falls when it stops
##   - air on the sheet: a push along each particle's normal by the air's speed onto it (drag: the billow), a ripple down
##     the cloth that grows with the air's speed (flutter), freer at the two edges and the hem
##   - constraints (what shipped games do: tests/character/CAPES.md): the rows near the collar are
##     driven to the animated pose, the length down each column is kept exactly, top to bottom (no stretch), neighbours
##     across and on the diagonal keep their distance (a sheet, not strips), each particle stays within a distance of
##     its animated place that grows toward the hem (MAX DISTANCE) and never goes in behind its animated place along
##     the body's side of it (BACKSTOP: the back and the seat cannot be entered whatever the trunk does), and the
##     thighs', shins' and arms' capsules push it out
##   - the particles' displacements and their normals' change go to two small float textures the shader reads at UV
## Off (a crowd figure, a figure far off): the textures are not read and the cape is the skinned board it was.
const WORLD_INERTIA := 0.30      # of the figure's motion through the world felt as a jolt (the air it makes is felt whole)
const H := 1.0 / 120.0           # the step; at most MAX_STEPS a frame
const MAX_STEPS := 4
const GRAVITY := 9.8
const DAMP := 0.012              # of a particle's velocity lost a step in still air
const DRAG := 0.55               # the air's push along the normal, per (m/s)^2 of air onto the sheet
const SKIN_DRAG := 0.9           # the air's pull along itself, per m/s (cloth is carried by the air a little)
const FLUTTER := 0.22
const DRIVE := [1.0, 1.0, 0.55, 0.22, 0.08, 0.03]      # by row from the collar: how hard the animated pose is held
const MAXD_PER_M := 1.45         # how far from its animated place a particle may be, per metre of cloth above it
const BACKSTOP := 0.004          # metres it may go in behind its animated place
const CAP_PAD := 0.022           # the limbs' capsules for the cloth: their radius and this
const TELEPORT := 0.9            # metres in a frame: the cloth is put back on the figure

var ok := false
var cols := 0
var rows := 0
var mi: MeshInstance3D = null
var mat: ShaderMaterial = null
var fig: Node = null
var sk: Skeleton3D = null
var _vi := PackedInt32Array()            # per particle: its vertex
var _rest := PackedVector3Array()        # per particle: its place in the mesh at rest
var _bone := PackedInt32Array()          # 4 a particle: the skeleton's bones
var _bind: Array = []                    # 4 a particle: the binds (Transform3D)
var _w := PackedFloat32Array()           # 4 a particle
var _slot := PackedInt32Array()          # 4 a particle: which of _mats moves it (-1: no weight)
var _mbone := PackedInt32Array()         # per matrix: the skeleton's bone, and its bind
var _mbind: Array[Transform3D] = []
var _mats: Array[Transform3D] = []       # per bone in use: its pose now, times its bind
var _a := PackedVector3Array()           # animated places
var _an := PackedVector3Array()          # animated normals
var _x := PackedVector3Array()
var _xp := PackedVector3Array()
var _len_v := PackedFloat32Array()       # to the particle above
var _len_h := PackedFloat32Array()       # to the particle to the right
var _len_d := PackedFloat32Array()       # to the particle below right, and below left
var _len_e := PackedFloat32Array()
var _maxd := PackedFloat32Array()        # per row
var _drive := PackedFloat32Array()       # per row
var _edge := PackedFloat32Array()        # per particle: 0 inside, 1 on a free edge or the hem
var _lo := PackedVector3Array()          # per row: the box its particles stand in, for the limbs
var _hi := PackedVector3Array()
var _nsign := 1.0
var _acc := 0.0
var _t := 0.0
var _prev_xf := Transform3D()
var _has_prev := false
var _img_d: Image = null
var _img_n: Image = null
var _tex_d: ImageTexture = null
var _tex_n: ImageTexture = null
var _buf_d := PackedFloat32Array()
var _buf_n := PackedFloat32Array()
var wind := Vector3.ZERO                 # the world's wind, m/s (a host sets it)
var _sway_air := Vector3.ZERO
var _sway_prev := false
var _sway_on := false
var last_ms := 0.0


## a cape piece's sheet, or null when the piece is not one (not a grid in UV)
static func make(p_fig: Node, p_mi: MeshInstance3D) -> RefCounted:
	var c: RefCounted = (load("res://krator/character/kchar_cape.gd") as GDScript).new()
	c.call("_setup", p_fig, p_mi)
	return c if bool(c.get("ok")) else null


func _setup(p_fig: Node, p_mi: MeshInstance3D) -> void:
	fig = p_fig
	mi = p_mi
	sk = fig.get("skeleton")
	if mi == null or mi.mesh == null or mi.skin == null or sk == null or mi.mesh.get_surface_count() < 1:
		return
	mat = mi.get_surface_override_material(0) as ShaderMaterial
	if mat == null:
		return
	var arr := mi.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if arr[Mesh.ARRAY_TEX_UV] == null or arr[Mesh.ARRAY_BONES] == null:
		return
	var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var nv := verts.size()
	var per := bones.size() / maxi(1, nv)
	# the grid: the distinct u and v, a vertex at each crossing
	var us := {}
	var vs := {}
	for i in nv:
		us[snappedf(uvs[i].x, 0.002)] = true
		vs[snappedf(uvs[i].y, 0.002)] = true
	var ul: Array = us.keys()
	var vl: Array = vs.keys()
	ul.sort()
	vl.sort()
	if ul.size() < 5 or vl.size() < 5 or ul.size() > 48 or vl.size() > 48 or ul.size() * vl.size() > nv * 2:
		return
	var at := {}
	for i in nv:
		var key := Vector2i(ul.find(snappedf(uvs[i].x, 0.002)), vl.find(snappedf(uvs[i].y, 0.002)))
		if not at.has(key):
			at[key] = i
	if at.size() < ul.size() * vl.size():
		return
	# one sheet: every vertex joined to every other through the triangles (a pack, a rack, a strongbox or a shield on the
	# back is two parts or more, rigid to one bone, and laid out on a UV grid as a cape is: 23 such were taken for cloth)
	if not _one_part(verts, arr[Mesh.ARRAY_INDEX]):
		return
	# every other column (the first and the last kept), every row
	var pick: Array = []
	var c := 0
	while c < ul.size() - 1:
		pick.append(c)
		c += 2
	pick.append(ul.size() - 1)
	cols = pick.size()
	rows = vl.size()
	var binds_of := {}
	for k in mi.skin.get_bind_count():
		var bn := mi.skin.get_bind_name(k)
		var b := sk.find_bone(bn) if bn != "" else mi.skin.get_bind_bone(k)
		binds_of[k] = [b, mi.skin.get_bind_pose(k)]
	for r in rows:
		for ci in cols:
			var v: int = at[Vector2i(int(pick[ci]), r)]
			_vi.append(v)
			_rest.append(verts[v])
			# the four heaviest weights
			var best: Array = []
			for q in per:
				best.append([wts[v * per + q], bones[v * per + q]])
			best.sort_custom(func(a, b2): return float(a[0]) > float(b2[0]))
			var tot := 0.0
			for q in 4:
				tot += float(best[q][0]) if q < best.size() else 0.0
			for q in 4:
				var wq: float = (float(best[q][0]) / maxf(tot, 1e-6)) if q < best.size() else 0.0
				var pair: Array = binds_of.get(int(best[q][1]) if q < best.size() else 0, [-1, Transform3D()])
				_w.append(wq if int(pair[0]) >= 0 else 0.0)
				_bone.append(int(pair[0]))
				_bind.append(pair[1])
	var n := cols * rows
	var slot_of := {}
	for q in n * 4:
		var b := _bone[q]
		if _w[q] <= 0.0:
			_slot.append(-1)
			continue
		if not slot_of.has(b):
			slot_of[b] = _mbone.size()
			_mbone.append(b)
			_mbind.append(_bind[q])
		_slot.append(int(slot_of[b]))
	_mats.resize(_mbone.size())
	_lo.resize(rows)
	_hi.resize(rows)
	_a.resize(n)
	_an.resize(n)
	_x.resize(n)
	_xp.resize(n)
	_len_v.resize(n)
	_len_h.resize(n)
	_len_d.resize(n)
	_len_e.resize(n)
	_edge.resize(n)
	_maxd.resize(rows)
	_drive.resize(rows)
	var down := 0.0
	for r in rows:
		if r > 0:
			var dsum := 0.0
			for ci in cols:
				dsum += _rest[r * cols + ci].distance_to(_rest[(r - 1) * cols + ci])
			down += dsum / float(cols)
		_maxd[r] = down * MAXD_PER_M
		_drive[r] = float(DRIVE[r]) if r < DRIVE.size() else 0.012
		for ci in cols:
			var i := r * cols + ci
			_len_v[i] = _rest[i].distance_to(_rest[i - cols]) if r > 0 else 0.0
			_len_h[i] = _rest[i].distance_to(_rest[i + 1]) if ci < cols - 1 else 0.0
			_len_d[i] = _rest[i].distance_to(_rest[i + cols + 1]) if (r < rows - 1 and ci < cols - 1) else 0.0
			_len_e[i] = _rest[i].distance_to(_rest[i + cols - 1]) if (r < rows - 1 and ci > 0) else 0.0
			var e_side := 1.0 if (ci == 0 or ci == cols - 1) else (0.45 if (ci == 1 or ci == cols - 2) else 0.0)
			var e_hem := smoothstep(float(rows) * 0.6, float(rows - 1), float(r))
			_edge[i] = maxf(e_side, e_hem) * smoothstep(1.0, 4.0, float(r))
	# which way the sheet's normal is "out": away from the body's axis at rest
	var mid := (rows / 2) * cols + cols / 2
	var nrm := (_rest[mid + 1] - _rest[mid - 1]).cross(_rest[mid + cols] - _rest[mid - cols]).normalized()
	_nsign = 1.0 if nrm.dot(Vector3(_rest[mid].x, 0.0, _rest[mid].z)) >= 0.0 else -1.0
	_buf_d.resize(n * 3)
	_buf_n.resize(n * 3)
	_buf_d.fill(0.0)
	_buf_n.fill(0.0)
	_img_d = Image.create_from_data(cols, rows, false, Image.FORMAT_RGBF, _buf_d.to_byte_array())
	_img_n = Image.create_from_data(cols, rows, false, Image.FORMAT_RGBF, _buf_n.to_byte_array())
	_tex_d = ImageTexture.create_from_image(_img_d)
	_tex_n = ImageTexture.create_from_image(_img_n)
	mat.set_shader_parameter("kcape_d", _tex_d)
	mat.set_shader_parameter("kcape_n", _tex_n)
	mat.set_shader_parameter("kcape_wh", Vector3(float(cols), float(rows), 0.0))
	ok = true


## whether the triangles join every vertex into one part (the same place counted once: a seam's split vertices)
static func _one_part(verts: PackedVector3Array, idx_v: Variant) -> bool:
	if not (idx_v is PackedInt32Array):
		return true
	var idx: PackedInt32Array = idx_v
	var weld := {}
	var wid := PackedInt32Array()
	wid.resize(verts.size())
	for i in verts.size():
		var k := Vector3i((verts[i] * 10000.0).round())
		if not weld.has(k):
			weld[k] = weld.size()
		wid[i] = weld[k]
	var par := PackedInt32Array()
	par.resize(weld.size())
	for i in par.size():
		par[i] = i
	var parts := par.size()
	for t in range(0, idx.size(), 3):
		for e in 2:
			var a := wid[idx[t + e]]
			var b := wid[idx[t + e + 1]]
			while par[a] != a:
				a = par[a]
			while par[b] != b:
				b = par[b]
			if a != b:
				par[b] = a
				parts -= 1
	return parts == 1


## the simulation off: the cape as it is skinned
func off() -> void:
	if ok and is_instance_valid(mi) and mat != null:
		mat.set_shader_parameter("kcape_wh", Vector3(float(cols), float(rows), 0.0))
	_has_prev = false
	_sway_prev = false


## the distance tier: no simulation, the shader leans the sheet with the air (kchar_push_body.gdshaderinc, z 3). A figure
## stepped as a crowd figure calls this in place of `step`: one transform and two uniforms a frame
func sway(dt: float) -> void:
	if not ok or not is_instance_valid(mi):
		return
	var xf := sk.global_transform
	var air := Vector3.ZERO
	if _sway_prev and dt > 1e-5:
		var m := xf.affine_inverse() * _prev_xf
		if m.origin.length() < TELEPORT:
			air = m.origin / dt
	_prev_xf = xf
	_sway_prev = true
	_has_prev = false
	air += xf.basis.inverse() * wind
	_sway_air = _sway_air.lerp(air, 1.0 - exp(-dt * 4.0))
	mat.set_shader_parameter("kcape_air", Vector4(_sway_air.x, _sway_air.y, _sway_air.z, _nsign))
	if not _sway_on:
		_sway_on = true
		mat.set_shader_parameter("kcape_ph", float(mi.get_instance_id() % 628) * 0.01)
	mat.set_shader_parameter("kcape_wh", Vector3(float(cols), float(rows), 3.0))


func _animated() -> void:
	# as the GPU skins it: the sum of (the bone's pose now, times its bind) by weight
	for k in _mbone.size():
		_mats[k] = sk.get_bone_global_pose(_mbone[k]) * _mbind[k]
	var n := cols * rows
	for i in n:
		var p := Vector3.ZERO
		var at := _rest[i]
		for q in range(i * 4, i * 4 + 4):
			var s := _slot[q]
			if s >= 0:
				p += (_mats[s] * at) * _w[q]
		_a[i] = p
	for r in rows:
		for ci in cols:
			var i := r * cols + ci
			var l := _a[i - 1] if ci > 0 else _a[i]
			var rt := _a[i + 1] if ci < cols - 1 else _a[i]
			var u := _a[i - cols] if r > 0 else _a[i]
			var d := _a[i + cols] if r < rows - 1 else _a[i]
			var nn := (rt - l).cross(d - u)
			_an[i] = (nn.normalized() if nn.length_squared() > 1e-12 else Vector3.BACK) * _nsign


## a frame: dt seconds; caps: [{a: Vector3, b: Vector3, r: float}] the limbs in the skeleton's space
func step(dt: float, caps: Array) -> void:
	if not ok or not is_instance_valid(mi):
		return
	var t0 := Time.get_ticks_usec()
	_sway_prev = false
	_animated()
	var n := cols * rows
	var xf := sk.global_transform
	var air := Vector3.ZERO
	if not _has_prev:
		for i in n:
			_x[i] = _a[i]
			_xp[i] = _a[i]
		_has_prev = true
		_acc = 0.0
	else:
		# where a point that stayed still in the world now lies in the skeleton's space
		var m := xf.affine_inverse() * _prev_xf
		if m.origin.length() > TELEPORT:
			for i in n:
				_x[i] = _a[i]
				_xp[i] = _a[i]
		else:
			var mk := Transform3D().interpolate_with(m, WORLD_INERTIA)
			for i in n:
				_x[i] = mk * _x[i]
				_xp[i] = mk * _xp[i]
			if dt > 1e-5:
				air = m.origin / dt        # the air a still world makes on a moving figure, whole
	_prev_xf = xf
	air += xf.basis.inverse() * wind
	var air_sp := air.length()
	_acc = minf(_acc + dt, H * float(MAX_STEPS))
	while _acc >= H:
		_acc -= H
		_t += H
		# forces and the step
		for i in range(cols, n):
			var v := (_x[i] - _xp[i]) * (1.0 - DAMP * (1.0 - 0.5 * _edge[i]))
			var rel := air - v / H
			var nrm := _an[i]
			var on := rel.dot(nrm)
			var acc := Vector3(0.0, -GRAVITY, 0.0) + nrm * (DRAG * on * absf(on)) + rel * SKIN_DRAG
			if air_sp > 0.3:
				var r := i / cols
				var ci := i % cols
				acc += nrm * (FLUTTER * air_sp * air_sp * (0.35 + 0.65 * _edge[i]) * sin(_t * 13.0 - float(r) * 0.85 + float(ci) * 1.3))
			_xp[i] = _x[i]
			_x[i] = _x[i] + v + acc * (H * H)
		for it in 2:
			# across and on the diagonals: a sheet. Each pair is drawn toward its length, half at either end (written out: a great cloak
			# has some 2,200 pairs, and in GDScript the call for each cost more than the sum in it)
			for r in range(1, rows):
				var below := r < rows - 1
				for ci in cols:
					var i := r * cols + ci
					var p := _x[i]
					if ci < cols - 1:
						var j := i + 1
						var q := _x[j]
						var d := q - p
						var l := d.length()
						if l >= 1e-7:
							d *= 0.5 * 0.45 * (l - _len_h[i]) / l
							p += d
							_x[j] = q - d
						if below:
							j = i + cols + 1
							q = _x[j]
							d = q - p
							l = d.length()
							if l >= 1e-7:
								d *= 0.5 * 0.30 * (l - _len_d[i]) / l
								p += d
								_x[j] = q - d
					if below and ci > 0:
						var j2 := i + cols - 1
						var q2 := _x[j2]
						var d2 := q2 - p
						var l2 := d2.length()
						if l2 >= 1e-7:
							d2 *= 0.5 * 0.30 * (l2 - _len_e[i]) / l2
							p += d2
							_x[j2] = q2 - d2
					_x[i] = p
			# the animated pose near the collar, the length down each column (hard, from the top), the two clamps
			for r in rows:
				var dr := _drive[r]
				var md := _maxd[r]
				var lo := Vector3.INF
				var hi := -Vector3.INF
				for ci in cols:
					var i := r * cols + ci
					var p := _x[i]
					if dr >= 1.0:
						_x[i] = _a[i]
						continue
					if dr > 0.0:
						p = p.lerp(_a[i], dr)
					var up := _x[i - cols]
					var dv := p - up
					var dl := dv.length()
					if dl > 1e-6:
						p = up + dv * (_len_v[i] / dl)
					var off_a := p - _a[i]
					var ol := off_a.length()
					if ol > md and ol > 1e-6:
						off_a *= md / ol
						p = _a[i] + off_a
					var inw := off_a.dot(_an[i])
					if inw < -BACKSTOP:
						p -= _an[i] * (inw + BACKSTOP)
					_x[i] = p
					lo = lo.min(p)
					hi = hi.max(p)
				# (a row held to its animated place has no box of its own: always looked at)
				_lo[r] = lo if dr < 1.0 else -Vector3.INF
				_hi[r] = hi if dr < 1.0 else Vector3.INF
			# the limbs. A limb is near a few rows of a long cloak only: a row whose box it does not reach is left at once, and so is a
			# particle outside the limb's own box. The rest is reckoned as before, so nothing moves otherwise than it did
			for cp_v: Variant in caps:
				var cp: Dictionary = cp_v
				var ca: Vector3 = cp["a"]
				var ab: Vector3 = (cp["b"] as Vector3) - ca
				var lsq := maxf(ab.length_squared(), 1e-9)
				var rr := float(cp["r"]) + CAP_PAD
				var r0 := int(cp.get("row0", 2))
				var out_only := bool(cp.get("out", false))
				var along := bool(cp.get("along", false))
				var reach := Vector3.ONE * (rr + 1e-4)
				var c_lo := ca.min(ca + ab) - reach
				var c_hi := ca.max(ca + ab) + reach
				for r in range(r0, rows):
					var lo := _lo[r]
					var hi := _hi[r]
					if lo.y > c_hi.y or hi.y < c_lo.y or lo.x > c_hi.x or hi.x < c_lo.x or lo.z > c_hi.z or hi.z < c_lo.z:
						continue
					for i in range(r * cols, (r + 1) * cols):
						var p := _x[i]
						if p.x < c_lo.x or p.x > c_hi.x or p.z < c_lo.z or p.z > c_hi.z:
							continue
						var q := ca + ab * clampf((p - ca).dot(ab) / lsq, 0.0, 1.0)
						var d := p - q
						var dl := d.length_squared()
						if dl >= rr * rr or dl <= 1e-10:
							continue
						if along:
							# (an arm under a cloak: from wherever in the limb the point is, straight out along the sheet's own normal. An edge
							# the arm only brushes moves a little, one that it crosses is not thrown from its one side to the other)
							var nb := _an[i]
							var m := nb - ab * (nb.dot(ab) / lsq)
							var mm := maxf(m.length_squared(), 0.2)
							var dm := d.dot(m)
							var y := p + nb * ((sqrt(maxf(dm * dm + mm * (rr * rr - dl), 0.0)) - dm) / mm)
							_x[i] = y
							_xp[i] = _xp[i].lerp(y, 0.35)
							_lo[r] = _lo[r].min(y)
							_hi[r] = _hi[r].max(y)
							continue
						# out on the side the animated place is on (never through to the limb's far side)
						# (`out`: a leg behind a cloak that hangs to the heels may be past the animated place: always out from the body)
						var want := _an[i] if out_only else _a[i] - q
						if d.dot(want) < 0.0 and want.length_squared() > 1e-8:
							d = want
						var z := q + d.normalized() * rr
						_x[i] = z
						_xp[i] = _xp[i].lerp(z, 0.35)          # the limb's friction
						_lo[r] = _lo[r].min(z)
						_hi[r] = _hi[r].max(z)
			# the backstop last: nothing done above may leave the cloth in behind its animated place
			for i in range(cols, n):
				var inw2 := (_x[i] - _a[i]).dot(_an[i])
				if inw2 < -BACKSTOP:
					_x[i] -= _an[i] * (inw2 + BACKSTOP)
	# to the shader: the displacement, and the normal's change
	for r in rows:
		for ci in cols:
			var i := r * cols + ci
			var dsp := _x[i] - _a[i]
			_buf_d[i * 3] = dsp.x
			_buf_d[i * 3 + 1] = dsp.y
			_buf_d[i * 3 + 2] = dsp.z
			var l := _x[i - 1] if ci > 0 else _x[i]
			var rt := _x[i + 1] if ci < cols - 1 else _x[i]
			var u := _x[i - cols] if r > 0 else _x[i]
			var d := _x[i + cols] if r < rows - 1 else _x[i]
			var nn := (rt - l).cross(d - u)
			var nd := ((nn.normalized() * _nsign) - _an[i]) if nn.length_squared() > 1e-12 else Vector3.ZERO
			_buf_n[i * 3] = nd.x
			_buf_n[i * 3 + 1] = nd.y
			_buf_n[i * 3 + 2] = nd.z
	_img_d.set_data(cols, rows, false, Image.FORMAT_RGBF, _buf_d.to_byte_array())
	_img_n.set_data(cols, rows, false, Image.FORMAT_RGBF, _buf_n.to_byte_array())
	_tex_d.update(_img_d)
	_tex_n.update(_img_n)
	mat.set_shader_parameter("kcape_wh", Vector3(float(cols), float(rows), 1.0))
	last_ms = float(Time.get_ticks_usec() - t0) / 1000.0


## how far the hem is from its animated place now (a test's number), and the deepest any particle is in behind its own
func report() -> Dictionary:
	var hem := 0.0
	var deep := 0.0
	var n := cols * rows
	for i in n:
		var o := _x[i] - _a[i]
		if i >= n - cols:
			hem = maxf(hem, o.length())
		deep = minf(deep, o.dot(_an[i]))
	return {"hem_m": hem, "deepest_m": deep, "cols": cols, "rows": rows, "ms": last_ms}

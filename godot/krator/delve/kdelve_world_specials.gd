extends RefCounted
## The set pieces of the ten Ancient sites across the crater (core/delve/sites/32-delve-world.js,
## openworld/PLAN-ANCIENT-SITES-10.md): what each site has that the generic drawer (`kdelve_site.gd`) does not. Each piece
## stands on a cell of the record and takes its size from it; nothing here moves a cell, a link, a guardian or a find.
##   as-ward     the White House: a canopy over the entrance, the fallen wing's stubs, surgery tables, isolation glass
##   as-stacks   the Ice Door: the rock over the vault, snow and firn, icicles on the portal, the racks in the halls
##   as-drywell  the Three Mouths: the open silo (empty: its payload is gone, the doc's default), two craters with lids
##   as-candles  the Blue Wicks: fourteen tanks in a bund, three fallen, the pipe racks, the cut pipeline, tar
##   as-pens     the Sea Doors: three wet bays under a sea-stained roof, the quay wall, a submarine in bay two
##   as-nest     the Humming Tree: giant kapoks, the carrier's hull in three pieces in their crowns, the tail aloft
##   as-lockup   the Keeping House: the watch tower's glazed drum, the cells along the rings
##   as-crib     the Iron Cradle: the line's track, gantries and half-built bodies, the presses, the test yard
##   as-larder   the Cold Granary: the rock and snow over the vaults, the seed racks
##   as-rail     the Ladder to Nowhere: the coil-lined cut, the sled, the capacitors, the viaduct climbing toward the muzzle

var waters: Array = []   # [{"pos": Vector3, "size": Vector2}] the host adds the planes


## the ground under a site, as a height offset at site-local (x, z): the Pens' sea basin
static func ground(site_id: String, lx: float, lz: float) -> float:
	if site_id == "as-pens" and lx < 14.0:
		var t := clampf((14.0 - lx) / 10.0, 0.0, 1.0)
		var side := clampf((absf(lz) - 90.0) / 30.0, 0.0, 1.0)
		return -11.0 * t * t * (3.0 - 2.0 * t) * (1.0 - side)
	return 0.0


func prepare(S) -> void:
	var id := str(S.site["id"])
	match id:
		"as-ward", "as-lockup", "as-crib", "as-nest":
			S.wall_key = "white"
		"as-stacks", "as-larder":
			S.wall_key = "concrete"
			S.buried = true
		"as-pens":
			S.wall_key = "seaconc"
			S.skip_cells = {"bay1": true, "bay2": true, "bay3": true, "mouth": true}
		"as-drywell":
			S.wall_key = "concrete"
			S.skip_cells = {"silo3": true, "crater1": true, "crater2": true}
		"as-candles":
			S.wall_key = "concreteR"
			S.skip_cells = {"farm": true, "pipeline": true}
		"as-rail":
			S.wall_key = "concrete"
			S.skip_cells = {"rail": true}
		_:
			S.wall_key = "wall"


## the ground each site stands on, as a patch over the plain (key, radius): snow under the vaults in the outer wall, the
## jungle's litter under the Nest, badland dust round the Candles and the Dry Well, gravel round the works
const GROUND := {"as-stacks": ["snow", 150.0], "as-larder": ["snow", 150.0], "as-nest": ["litter", 140.0], "as-candles": ["badland", 165.0],
	"as-drywell": ["badland", 150.0], "as-crib": ["gravel", 120.0], "as-rail": ["gravel", 110.0], "as-lockup": ["gravel", 90.0]}


# scanned rocks strewn round a site, clear of its cells: [radius range, count, assets, look, min scale, max scale]
const STREW := {
	"as-drywell": [[40.0, 140.0], 75, ["namaqualand_boulder_02", "boulder_01"], {"tint": Color(0.95, 0.8, 0.68), "dust": 0.7}, 2.5, 9.0],
	"as-candles": [[40.0, 150.0], 65, ["namaqualand_boulder_02", "boulder_01"], {"tint": Color(0.9, 0.78, 0.68), "dust": 0.8}, 2.0, 8.0],
	"as-crib": [[60.0, 115.0], 16, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.85, 0.84, 0.82), "dust": 0.3}, 1.0, 2.4],
	"as-rail": [[50.0, 105.0], 14, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.85, 0.84, 0.82), "dust": 0.3}, 1.0, 2.4],
	"as-lockup": [[60.0, 120.0], 12, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.85, 0.84, 0.82), "dust": 0.3}, 1.0, 2.2],
	"as-nest": [[20.0, 120.0], 30, ["rock_moss_set_01"], {"tint": Color(0.9, 0.95, 0.88)}, 0.9, 2.0],
	"as-stacks": [[70.0, 140.0], 16, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.7, 0.7, 0.74), "snow": 0.85}, 1.2, 3.0],
	"as-larder": [[70.0, 140.0], 16, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.7, 0.7, 0.74), "snow": 0.85}, 1.2, 3.0],
	"as-pens": [[60.0, 140.0], 18, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.78, 0.76, 0.72)}, 1.2, 3.0],
	"as-ward": [[70.0, 130.0], 10, ["boulder_01", "namaqualand_boulder_02"], {"tint": Color(0.85, 0.84, 0.8)}, 1.0, 2.2],
}


## true where a point (site-local) is clear of every cell (with a margin) and of the Pens' basin
func _clear_of_cells(S, lx: float, lz: float, r: float) -> bool:
	for c_v: Variant in (S.site["cells"] as Array):
		var c: Dictionary = c_v
		# open ground (a field) takes rocks, away from what lies on it (below); every built cell keeps its margin
		if str(c.get("kind", "")) == "field" and not bool(c.get("inside", false)):
			continue
		var at: Array = c.get("at", [0, 0, 0])
		var sz: Array = c.get("size", [0, 0, 0])
		var m := 8.0 + r
		if absf(lz - float(at[2])) < float(sz[2]) * 0.5 + m and absf(lx - float(at[0])) < float(sz[0]) * 0.5 + m:
			return false
	for r_v: Variant in S.rooms.values():
		var R: Dictionary = r_v
		if absf(S.origin.x + lx - float(R["x"])) < float(R["w"]) * 0.5 + 8.0 + r and absf(S.origin.z + lz - float(R["z"])) < float(R["d"]) * 0.5 + 8.0 + r:
			return false
	var w := Vector2(S.origin.x + lx, S.origin.z + lz)
	# the dressing's records (it is placed after the set pieces), the finds, and the ground a guardian holds in a field
	for d_v: Variant in (S.site.get("dress", []) as Array):
		var da: Array = (d_v as Dictionary).get("at", [0, 0, 0])
		if Vector2(float(da[0]), float(da[2])).distance_to(Vector2(lx, lz)) < 6.0 + r:
			return false
	for f_v: Variant in S.finds:
		var fp: Vector3 = (f_v as Dictionary)["pos"]
		if Vector2(fp.x, fp.z).distance_to(w) < 6.0 + r:
			return false
	for g_v: Variant in (S.site.get("guardians", []) as Array):
		var gc: Dictionary = S.cells.get(str((g_v as Dictionary).get("cell", "")), {})
		if gc.is_empty():
			continue
		var ga: Array = gc.get("at", [0, 0, 0])
		var gs: Array = gc.get("size", [0, 0, 0])
		if Vector2(float(ga[0]), float(ga[2])).distance_to(Vector2(lx, lz)) < minf(float(gs[0]), float(gs[2])) * 0.35 + 8.0 + r:
			return false
	return ground(str(S.site["id"]), lx, lz) > -0.5


func _strew(S, rr: Array, n: int, assets: Array, look: Dictionary, smin: float, smax: float) -> void:
	if not KPH.present(str(assets[0])):
		return
	var sid := str(S.site["id"]) + "-strew"
	var O: Vector3 = S.origin
	var placed := 0
	var tries := 0
	while placed < n and tries < n * 8:
		tries += 1
		var a := _hm(sid, tries * 3) * TAU
		var rad := lerpf(float(rr[0]), float(rr[1]), sqrt(_hm(sid, tries * 3 + 1)))
		var lx := cos(a) * rad
		var lz := sin(a) * rad
		var asset := str(assets[int(_hm(sid, tries * 3 + 2) * float(assets.size())) % assets.size()])
		# rocks come in groups: a big one and its smaller fellows
		var sc := lerpf(smin, smax, pow(_hm(sid, tries * 5 + 7), 1.5))
		var part := int(_hm(sid, tries * 7 + 3) * 6.0)
		var ext := KPH.half_extents(asset, part, a, sc)
		if not _clear_of_cells(S, lx, lz, maxf(ext.x, ext.y)):
			continue
		var y := ground(str(S.site["id"]), lx, lz) - sc * (KPH.base(asset, part) + 0.18 * KPH.height(asset, part))
		var xf := Transform3D(Basis(Vector3.UP, _hm(sid, tries * 11) * TAU).scaled(Vector3(sc, sc, sc)), Vector3(O.x + lx, y, O.z + lz))
		KPH.place(S.root, asset, part, xf, look, sc * KPH.height(asset, part) > 1.2, "Strewn_%d" % placed)
		placed += 1
		# its smaller fellows, broken off it and lying at its foot
		for f in range(int(_hm(sid, tries * 13) * 3.0)):
			var fa := _hm(sid, tries * 17 + f) * TAU
			var fs := sc * (0.3 + 0.3 * _hm(sid, tries * 19 + f))
			var fd := maxf(ext.x, ext.y) + fs * 0.8
			var fx := lx + cos(fa) * fd
			var fz := lz + sin(fa) * fd
			var fe := KPH.half_extents(asset, part + f + 1, fa, fs)
			if not _clear_of_cells(S, fx, fz, maxf(fe.x, fe.y)):
				continue
			var fy := ground(str(S.site["id"]), fx, fz) - fs * (KPH.base(asset, part + f + 1) + 0.18 * KPH.height(asset, part + f + 1))
			var fxf := Transform3D(Basis(Vector3.UP, fa).scaled(Vector3(fs, fs, fs)), Vector3(O.x + fx, fy, O.z + fz))
			KPH.place(S.root, asset, part + f + 1, fxf, look, fs * KPH.height(asset, part + f + 1) > 1.2, "Strewn_%d" % placed)
			placed += 1


func _ground_patch(S, key: String, R: float) -> void:
	var O: Vector3 = S.origin
	var pts: Array = []
	var n := 36
	var sid := str(S.site["id"]) + "-ground"
	# the patch reaches past every cell's corners, so no yard or road slab hangs over its edge onto the grass
	for c_v: Variant in (S.site["cells"] as Array):
		var c: Dictionary = c_v
		var at: Array = c.get("at", [0, 0, 0])
		var sz: Array = c.get("size", [0, 0, 0])
		var reach := Vector2(float(at[0]), float(at[2])).length() + Vector2(float(sz[0]), float(sz[2])).length() * 0.5 + 14.0
		R = clampf(reach / 0.78, R, 185.0)
	for i in range(n):
		var a := TAU * float(i) / float(n)
		var r := R * (0.78 + 0.22 * _h(sid, i))
		pts.append(Vector2(O.x + cos(a) * r, O.z + sin(a) * r))
	S.B.prism(key, pts, 0.0, 0.035, false)


func draw(S, _mats: Dictionary) -> void:
	if GROUND.has(str(S.site["id"])):
		var g: Array = GROUND[str(S.site["id"])]
		_ground_patch(S, str(g[0]), float(g[1]))
	if STREW.has(str(S.site["id"])):
		var w: Array = STREW[str(S.site["id"])]
		_strew(S, w[0], int(w[1]), w[2], w[3], float(w[4]), float(w[5]))
	match str(S.site["id"]):
		"as-ward":
			_ward(S)
		"as-stacks":
			_massif(S, -8.0, 45.0, 32.0, 22.0)
			_firn(S, "firn")
			_icicles(S, "adit")
		"as-drywell":
			_drywell(S)
		"as-candles":
			_candles(S)
		"as-pens":
			_pens(S)
		"as-nest":
			_nest(S)
		"as-lockup":
			_lockup(S)
		"as-crib":
			_crib(S)
		"as-larder":
			_massif(S, -52.0, 56.0, 30.0, 20.0)
			_racks(S, ["vault1", "vault2"], "frame", false)
			_firn(S, "apron")
			_icicles(S, "portal")
		"as-rail":
			_rail(S)


# ------------------------------------------------------------------------------------------------ helpers

const KDelveSite := preload("res://krator/delve/kdelve_site.gd")
const KPH := preload("res://krator/rocks/kph_rocks.gd")


static func _h(s: String, salt: int) -> float:
	return KDelveSite.hash01(s, salt)


## a well-mixed hash (splitmix64): hash01's string hash barely moves between salts 1, 2, 3, so a long run of draws
## from it clumps (the strewn rocks all fell in two heaps). The set pieces drawn before keep _h, so they do not move.
static func _hm(s: String, salt: int) -> float:
	var x: int = hash(s) + salt * -7046029254386353131
	x = (x ^ ((x >> 30) & 0x3FFFFFFFF)) * -4658895280553007687
	x = (x ^ ((x >> 27) & 0x1FFFFFFFFF)) * -7723592293110705685
	x = x ^ ((x >> 31) & 0x1FFFFFFFF)
	return float(x & 0xFFFFFF) / 16777216.0


func _o(S) -> Vector3:
	return S.origin


func _c(S, id: String) -> Dictionary:
	return S.cells.get(id, {})


func _p(S, id: String) -> Vector3:
	return S.cell_at(_c(S, id))


func _s(S, id: String) -> Vector3:
	return S.cell_size(_c(S, id))


## a cylinder lying along x from x0 to x1 at (y, z), radius r
func _tube_x(B, key: String, x0: float, x1: float, y: float, z: float, r: float, n := 12, collide := false) -> void:
	B.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(x0, y, z)))
	B.cone(key, 0.0, 0.0, 0.0, x1 - x0, r, r, n, true, true, collide)
	B.pop()


func _tube_z(B, key: String, z0: float, z1: float, x: float, y: float, r: float, n := 12) -> void:
	B.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, y, z0)))
	B.cone(key, 0.0, 0.0, 0.0, z1 - z0, r, r, n, true, true, false)
	B.pop()


# ------------------------------------------------------------------------------------------------ the sites

func _ward(S) -> void:
	var B = S.B
	var lobby := _p(S, "lobby")
	var ls := _s(S, "lobby")
	var fx := lobby.x + ls.x * 0.5
	# the entrance canopy on four columns over the terrace, before the lobby's door
	B.box("white", Vector3(fx + 5.0, 4.2, lobby.z), Vector3(10.0, 0.4, 12.0))
	for sx: float in [3.0, 9.5]:
		for sz: float in [-5.4, 5.4]:
			B.cone("white", fx + sx, lobby.z + sz, 0.0, 4.0, 0.25, 0.25, 12)
	# the wing that fell: wall stubs on its old footprint, its floor broken
	var wing := _p(S, "wing")
	var ws := _s(S, "wing")
	B.box("floor", Vector3(wing.x, 0.075, wing.z), Vector3(ws.x * 0.8, 0.15, ws.z * 0.8), 0.06, false)
	for i in range(9):
		var a := _h("ward-wing", i)
		var h := 1.0 + 3.0 * _h("ward-wing", 20 + i)
		var along_x := i % 2 == 0
		var x := wing.x + (a - 0.5) * ws.x * 0.8
		var z := wing.z + (_h("ward-wing", 40 + i) - 0.5) * ws.z * 0.8
		B.box("white", Vector3(x, h * 0.5, z), Vector3(4.0, h, 0.5) if along_x else Vector3(0.5, h, 4.0))
		B.box("rubble", Vector3(x + 1.2, 0.35, z + 1.2), Vector3(1.6, 0.7, 1.2), a * TAU, false)
	# the surgery's tables and lamps, the wards' beds (the isolation room's fittings are dress records)
	var su := _p(S, "surgery")
	for k in range(3):
		var tx := su.x - 5.0 + float(k) * 5.0
		B.box("steel", Vector3(tx, 0.9, su.z), Vector3(2.2, 0.12, 0.8))
		B.box("frame", Vector3(tx, 0.45, su.z), Vector3(0.2, 0.8, 0.2), 0.0, false)
		B.cone("white", tx, su.z, 2.7, 3.0, 0.6, 0.35, 12, true, true, false)
	var wa := _p(S, "wards")
	var wsz := _s(S, "wards")
	var nb := int(wsz.x / 3.2)
	for k in range(nb):
		var bx := wa.x - wsz.x * 0.5 + 1.8 + float(k) * 3.2
		for sd: float in [-1.0, 1.0]:
			B.box("steel", Vector3(bx, 0.55, wa.z + sd * (wsz.z * 0.5 - 1.6)), Vector3(0.95, 0.1, 2.0))
			B.box("white", Vector3(bx, 0.68, wa.z + sd * (wsz.z * 0.5 - 1.6)), Vector3(0.9, 0.16, 1.9), 0.0, false)


## the rock over a buried vault, from x0 back to its face at x1 (site frame): seen, not walked (the rooms under it keep their
## roofs and carry the collision). x1 stands at the back of the portal's room, so the portal comes out of the face whole.
func _massif(S, x0: float, x1: float, half_z: float, h: float) -> void:
	var B = S.B
	var O: Vector3 = S.origin
	var cx := O.x + (x0 + x1) * 0.5
	var w0 := x1 - x0
	var sid := str(S.site["id"]) + "-massif"
	# a hidden core, so no gap between the scanned pieces shows sky
	B.frustum("rock", cx - 6.0, O.z, -0.5, h * 0.45, w0 + 6.0, half_z * 2.0 - 4.0, w0 * 0.7, half_z * 1.3, false)
	if not KPH.present("namaqualand_cliff_02"):
		_massif_blocks(S, x0, x1, half_z, h)
		return
	var look := {"tint": Color(0.6, 0.62, 0.68), "snow": 0.85}
	var xmax := O.x + x1 - 1.0         # nothing but the face's own rocks stands proud of the face the portal comes out of
	# the portal's own cell (the one standing out of the face): its width is the gap the face rocks leave
	var gap := 6.0
	for c_v: Variant in (S.site["cells"] as Array):
		var c: Dictionary = c_v
		var at: Array = c["at"]
		if bool(c.get("inside", false)) and float(at[0]) > x1:
			gap = maxf(gap, float((c["size"] as Array)[2]) * 0.5 + 2.0)
	var pieces: Array = []   # [asset, part, x (INF: on the face), z, yaw, scale, y, push]: push is the way it moves to stay out of the rooms
	# the two long flanks: scanned cliffs facing out, stepping along the ridge
	for side in [-1.0, 1.0]:
		var n := int(ceil(w0 / 30.0)) + 1
		for k in range(n):
			var u := (float(k) + 0.5) / float(n)
			var sc := h / 7.2 * (0.95 + 0.3 * _h(sid, 50 + k + int(side * 10.0)))
			var yaw := (0.0 if side > 0.0 else PI) + (_h(sid, 60 + k + int(side * 10.0)) - 0.5) * 0.5
			pieces.append(["namaqualand_cliff_02", 0, O.x + x0 - 6.0 + u * (w0 + 6.0), O.z + side * (half_z - 4.0), yaw, sc, -1.2, Vector2(0.0, side)])
	# the crown: cliffs laid over the whole core, standing on it above the rooms' roofs, so no smooth core shows
	var nx := maxi(2, int(round(w0 / 20.0)))
	var nz := maxi(2, int(round(half_z * 2.0 / 22.0)))
	for a in range(nx):
		for b in range(nz):
			var k := a * nz + b
			var sc := h / 7.2 * (0.7 + 0.25 * _h(sid, 70 + k))
			var cxp := O.x + x0 + (float(a) + 0.5 + (_h(sid, 100 + k) - 0.5) * 0.4) / float(nx) * w0
			var czp := O.z - half_z * 0.75 + (float(b) + 0.5 + (_h(sid, 120 + k) - 0.5) * 0.4) / float(nz) * half_z * 1.5
			# each faces out from the spine (the scan is a face with an open back), so the backs meet in the middle
			var out_z := (float(b) + 0.5) / float(nz) - 0.5
			var cyaw := (0.0 if out_z > 0.0 or (out_z == 0.0 and a % 2 == 0) else PI) + (_h(sid, 90 + k) - 0.5) * 0.7
			pieces.append(["namaqualand_cliff_02", 0, cxp, czp, cyaw, sc, 6.2, Vector2.ZERO, 0.55])
	# the face the portal comes out of: cliffs standing across it either side of the gap, their backs sunk into the face
	for side in [-1.0, 1.0]:
		for k in range(2):
			var sc := h / 7.2 * (0.75 + 0.15 * float(k))
			pieces.append(["namaqualand_cliff_02", 0, INF, O.z + side * (gap + float(k) * half_z * 0.55), PI * 0.5 + side * (0.15 + 0.2 * float(k)), sc, -1.2, Vector2(0.0, side)])
	for i in range(pieces.size()):
		var pc: Array = pieces[i]
		var asset := str(pc[0])
		var yaw := float(pc[4])
		var sc := float(pc[5])
		var ext := KPH.half_extents(asset, int(pc[1]), yaw, sc)
		var px := float(pc[2])
		var pz := float(pc[3])
		if is_inf(px):
			px = O.x + x1 + ext.x * 0.35          # a face rock: its back third in the face
			pz += signf(float(pc[3]) - O.z) * ext.y
		else:
			px = minf(px, xmax - ext.x)
		# none reaches into a room under the rock (it would show inside the hall): moved out the way it faces
		var push: Vector2 = pc[7]
		if push != Vector2.ZERO:
			var guard := 0
			while guard < 60 and _hits_room(S, px, pz, ext):
				px += push.x
				pz += push.y
				guard += 1
		# a crown piece is squashed: the scan's crest stood up like a fin on the skyline
		var sy := sc * (float(pc[8]) if pc.size() > 8 else 1.0)
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, sy, sc)), Vector3(px, float(pc[6]), pz))
		# no body: the vault's halls run under the rock (the massif's blocks never collided either)
		KPH.place(S.root, asset, int(pc[1]), xf, look, false, "Massif_%d" % i)
	# boulders fallen at the foot
	for i in range(8):
		var a := _h(str(S.site["id"]) + "-boulder", i)
		var asset := "boulder_01" if i % 2 == 0 else "namaqualand_boulder_02"
		var bs := 1.6 + 2.2 * _h(str(S.site["id"]) + "-boulder", 10 + i)
		var yaw := a * TAU
		var ext := KPH.half_extents(asset, 0, yaw, bs)
		var bx := minf(O.x + x0 + a * w0, xmax - ext.x)
		var bz := O.z + (half_z + 4.0 + 6.0 * _h(str(S.site["id"]) + "-boulder", 20 + i)) * (1.0 if i % 2 == 0 else -1.0)
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(bs, bs, bs)), Vector3(bx, -0.15 * bs, bz))
		KPH.place(S.root, asset, 0, xf, look, true, "Boulder_%d" % i)


## true where a footprint (centre, half-extents, world) overlaps a room
func _hits_room(S, px: float, pz: float, ext: Vector2) -> bool:
	for R_v: Variant in S.rooms.values():
		var R: Dictionary = R_v
		if absf(px - float(R["x"])) < float(R["w"]) * 0.5 + ext.x + 0.5 and absf(pz - float(R["z"])) < float(R["d"]) * 0.5 + ext.y + 0.5:
			return true
	return false


## the massif from blocks, where the scanned rocks are not in this checkout
func _massif_blocks(S, x0: float, x1: float, half_z: float, h: float) -> void:
	var B = S.B
	var O: Vector3 = S.origin
	var w0 := x1 - x0
	var sid := str(S.site["id"]) + "-massif"
	for k in range(4):
		var u := (float(k) + 0.5) / 4.0
		var kx := O.x + x0 - 4.0 + u * (w0 - 2.0)
		var kz := O.z + (_h(sid, k) - 0.5) * half_z * 0.5
		var kh := h * (0.75 + 0.35 * _h(sid, 10 + k))
		var kw := w0 * (0.34 + 0.12 * _h(sid, 20 + k))
		kx = minf(kx, O.x + x1 - kw * 0.5 - 2.0)
		var kd := half_z * (1.3 + 0.4 * _h(sid, 30 + k))
		B.push(Transform3D(Basis(Vector3.UP, (_h(sid, 40 + k) - 0.5) * 0.6), Vector3(kx, 0.0, kz)))
		B.frustum("rock", 0.0, 0.0, h * 0.3, kh, kw, kd, kw * 0.35, kd * 0.3, false)
		B.pop()


func _firn(S, id: String) -> void:
	var p := _p(S, id)
	var s := _s(S, id)
	S.B.box("snow", Vector3(p.x, 0.06, p.z), Vector3(s.x, 0.12, s.z), 0.0, false)
	for i in range(7):
		var a := _h(str(S.site["id"]) + "-drift", i)
		var dz := (_h(str(S.site["id"]) + "-drift", 9 + i) - 0.5) * s.z
		S.B.frustum("snow", p.x + (a - 0.5) * s.x, p.z + dz, 0.0, 0.5 + a * 0.8, 6.0, 3.0, 3.0, 1.0, false)


func _icicles(S, id: String) -> void:
	var p := _p(S, id)
	var s := _s(S, id)
	var fx := p.x + s.x * 0.5 + 0.3
	var top := p.y + maxf(3.0, s.y) + 0.5
	for i in range(14):
		var z := p.z - s.z * 0.5 + 0.3 + float(i) * (s.z - 0.6) / 13.0
		var L := 0.6 + 1.6 * _h(str(S.site["id"]) + "-ice", i)
		S.B.cone("ice", fx, z, top - L, top, 0.02, 0.16, 6, true, false, false)
	S.B.box("ice", Vector3(fx, top + 0.25, p.z), Vector3(0.7, 0.5, s.z + 0.6), 0.0, false)


func _racks(S, ids: Array, key: String, lit: bool) -> void:
	var B = S.B
	for id_v: Variant in ids:
		var id := str(id_v)
		if not S.rooms.has(id):
			continue
		var p := _p(S, id)
		var s := _s(S, id)
		var rows := int((s.x - 3.0) / 2.6)
		for r in range(rows):
			var rx := p.x - s.x * 0.5 + 2.2 + float(r) * 2.6
			B.box(key, Vector3(rx, 1.15, p.z - 1.2), Vector3(0.8, 2.3, s.z - 6.0))
			B.box("strip_dim" if lit else "crate", Vector3(rx + 0.41, 1.6, p.z - 1.2), Vector3(0.03, 0.06, s.z - 6.4), 0.0, false)
			if not lit:
				for k in range(4):
					B.box("crate", Vector3(rx, 0.5 + float(k) * 0.55, p.z - 1.2), Vector3(0.7, 0.35, s.z - 6.6), 0.0, false)


func _drywell(S) -> void:
	var B = S.B
	var silo := _p(S, "silo3")
	var r := _s(S, "silo3").x * 0.5
	# the silo's collar above grade, its lining, the grating over the empty tube, the lid run back on its rails
	B.shell("concrete", silo.x, silo.z, 0.0, 1.3, r + 1.2, r + 1.0, r, r, 32)
	B.shell("lining", silo.x, silo.z, -0.2, 1.25, r + 0.05, r + 0.05, r - 0.05, r - 0.05, 32, 0.0, 0.0, false)
	B.cone("lining", silo.x, silo.z, -0.3, -0.1, r, r, 32, true, false, false)
	for i in range(9):
		var u := -r + 0.8 + float(i) * (2.0 * r - 1.6) / 8.0
		var half := sqrt(maxf(r * r - u * u, 0.0))
		B.box("frame", Vector3(silo.x + u, 0.15, silo.z), Vector3(0.12, 0.1, half * 2.0), 0.0, false)
	B.box("frame", Vector3(silo.x, 0.15, silo.z), Vector3(2.0 * r - 0.4, 0.1, 0.14), 0.0, false)
	var gs := CylinderShape3D.new()
	gs.radius = r
	gs.height = 0.2
	B.add_shape(gs, Transform3D(Basis.IDENTITY, Vector3(silo.x, 0.1, silo.z)))
	for sd: float in [-1.0, 1.0]:
		B.box("rust", Vector3(silo.x + r + 6.0, 0.25, silo.z + sd * (r - 0.5)), Vector3(r * 2.0 + 12.0, 0.5, 0.5))
	B.cone("concrete", silo.x + r * 2.0 + 3.0, silo.z, 0.5, 1.9, r + 0.8, r + 0.5, 32)
	# the two craters where silos one and two stood: a rim of thrown rubble, a scorched floor, the lid half in the pit
	for cid: String in ["crater1", "crater2"]:
		var c := _p(S, cid)
		var cr := _s(S, cid).x * 0.5
		B.shell("rubble", c.x, c.z, 0.0, 2.2, cr + 1.5, cr - 1.0, cr - 1.0, cr - 2.5, 28, 0.0, 0.0, true, true)
		B.cone("ash", c.x, c.z, 0.0, 0.08, cr - 1.0, cr - 1.0, 28, true, false, false)
		B.push(Transform3D(Basis(Vector3.UP, _h(cid, 1) * TAU) * Basis(Vector3.RIGHT, 0.5), Vector3(c.x + 2.0, 1.2, c.z)))
		B.cone("concrete", 0.0, 0.0, -0.6, 0.6, 5.0, 5.0, 24)
		B.pop()


func _candles(S) -> void:
	var B = S.B
	var f := _p(S, "farm")
	var fs := _s(S, "farm")
	var bund := _p(S, "bund")
	var bs := _s(S, "bund")
	# the bund: a low wall round the farm, open at the road's gate
	var bx0 := bund.x - bs.x * 0.5
	var bx1 := bund.x + bs.x * 0.5
	var bz0 := bund.z - bs.z * 0.5
	var bz1 := bund.z + bs.z * 0.5
	B.wall("concreteR", Vector2(bx0, bz0), Vector2(bx1, bz0), 0.0, 1.6, 0.8)
	B.wall("concreteR", Vector2(bx0, bz1), Vector2(bx1, bz1), 0.0, 1.6, 0.8)
	B.wall("concreteR", Vector2(bx0, bz0), Vector2(bx0, bz1), 0.0, 1.6, 0.8)
	B.wall("concreteR", Vector2(bx1, bz0), Vector2(bx1, bund.z - 2.6), 0.0, 1.6, 0.8)
	B.wall("concreteR", Vector2(bx1, bund.z + 2.6), Vector2(bx1, bz1), 0.0, 1.6, 0.8)
	# fourteen tanks in two rows of seven; three fallen (a ragged ring and a slumped roof), one burnt black
	var R := 5.4
	var Hh := fs.y - 2.0
	var k := 0
	for row: float in [-1.0, 1.0]:
		for i in range(7):
			var tx := f.x - fs.x * 0.5 + 7.0 + float(i) * (fs.x - 14.0) / 6.0
			var tz := f.z + row * fs.z * 0.25
			var u := _h("candles-tank", k)
			var fallen := k in [3, 8, 12]
			var burnt := k == 10
			var key := "tar" if burnt else "tank"
			if fallen:
				for j in range(10):
					var a := TAU * float(j) / 10.0
					var hj := 1.5 + 4.0 * _h("candles-ring" + str(k), j)
					B.push(Transform3D(Basis(Vector3.UP, -a), Vector3(tx + cos(a) * R, 0.0, tz + sin(a) * R)))
					B.box(key, Vector3(0.0, hj * 0.5, 0.0), Vector3(0.12, hj, R * 0.62))
					B.pop()
				B.push(Transform3D(Basis(Vector3.RIGHT, 0.35 * (u - 0.5)), Vector3(tx, 1.2, tz)))
				B.cone("rust", 0.0, 0.0, 0.0, 0.6, R - 0.3, R * 0.4, 20, true, false, false)
				B.pop()
			else:
				B.cone(key, tx, tz, 0.0, Hh, R, R, 24, false, false, true)
				B.cone(key, tx, tz, Hh, Hh + 1.0, R, R * 0.3, 24, true, false, false)
				for band: float in [0.3, 0.6, 0.9]:
					B.shell("frame", tx, tz, Hh * band - 0.08, Hh * band + 0.08, R + 0.06, R + 0.06, R - 0.02, R - 0.02, 24, 0.0, 0.0, false)
				# its stair round the side and the vent on the crown
				for st in range(12):
					var a2 := -0.4 + float(st) * 0.12
					B.box("frame", Vector3(tx + cos(a2) * (R + 0.5), Hh * float(st + 1) / 12.0, tz + sin(a2) * (R + 0.5)), Vector3(0.9, 0.06, 0.4), -a2, false)
				B.cone("steel", tx, tz, Hh + 1.0, Hh + 1.8, 0.35, 0.35, 10, true, false, false)
			k += 1
	# the pipe rack from the farm to the pumphouse, and the manifold along the tank rows
	var ph := _p(S, "pumphouse")
	var zb := f.z - fs.z * 0.5
	for j in range(3):
		_tube_z(B, "steel", ph.z + 6.0, zb + 6.0, ph.x - 2.0 + float(j) * 1.0, 2.6, 0.22)
	var zz := ph.z + 6.0
	while zz < zb + 6.0:
		B.box("frame", Vector3(ph.x - 1.0, 1.3, zz), Vector3(0.18, 2.6, 0.18), 0.0, false)
		B.box("frame", Vector3(ph.x - 1.0, 2.35, zz), Vector3(3.6, 0.14, 0.2), 0.0, false)
		zz += 5.0
	for row2: float in [-1.0, 1.0]:
		_tube_x(B, "steel", f.x - fs.x * 0.5 + 4.0, f.x + fs.x * 0.5 - 4.0, 0.6, f.z + row2 * (fs.z * 0.25 - R - 1.2), 0.3)
	# tar where the burnt tank ran, round the hazard's mark
	for t in range(5):
		var tx2 := _o(S).x + 30.0 + (_h("candles-tar", t) - 0.5) * 18.0
		var tz2 := _o(S).z - 30.0 + (_h("candles-tar", 10 + t) - 0.5) * 14.0
		B.cone("tar", tx2, tz2, 0.0, 0.05, 2.0 + 3.0 * _h("candles-tar", 20 + t), 2.0 + 3.0 * _h("candles-tar", 20 + t), 18, true, false, false)
	# the pipeline away west on its sleepers, cut and dropped at the end
	var pl := _p(S, "pipeline")
	var pls := _s(S, "pipeline")
	var x0 := pl.x + pls.x * 0.5
	var x1 := pl.x - pls.x * 0.5
	_tube_x(B, "steel", x1 + 6.0, x0, 1.1, pl.z, 0.55, 16, true)
	var xs := x1 + 6.0
	while xs < x0:
		B.box("concreteR", Vector3(xs, 0.3, pl.z), Vector3(0.6, 0.6, 2.2))
		xs += 4.0
	B.push(Transform3D(Basis(Vector3.FORWARD, 0.25), Vector3(x1 + 0.5, 0.6, pl.z + 0.6)))
	_tube_x(B, "rust", 0.0, 5.0, 0.0, 0.0, 0.55, 16)
	B.pop()


func _pens(S) -> void:
	var B = S.B
	var O: Vector3 = S.origin
	var quay := _p(S, "quay")
	var qs := _s(S, "quay")
	var qx0 := quay.x - qs.x * 0.5          # the quay's sea edge
	var bx0 := O.x - 54.0
	var sea := -1.6
	var bed := -11.0
	# the quay wall down to the sea bed, the full length of the bunker and beyond
	B.box("seaconc", Vector3(qx0 - 0.6, (bed + 0.5) * 0.5, quay.z), Vector3(1.2, 0.5 - bed, 120.0))
	# the piers between the bays, solid to the roof; the bunker's roof over bays and quay
	var zs: Array = []
	for bid: String in ["bay1", "bay2", "bay3"]:
		zs.append(_p(S, bid).z)
	var bw := _s(S, "bay2").z
	var edges: Array = [float(zs[0]) - bw * 0.5 - 10.0]
	for i in range(zs.size() - 1):
		edges.append((float(zs[i]) + float(zs[i + 1])) * 0.5)
	edges.append(float(zs[zs.size() - 1]) + bw * 0.5 + 10.0)
	for i in range(edges.size()):
		var ez := float(edges[i])
		var pw := 10.0 if (i > 0 and i < edges.size() - 1) else 6.0
		pw = minf(pw, absf(float(zs[0]) - float(zs[1 if zs.size() > 1 else 0])) - bw) if (i > 0 and i < edges.size() - 1) else pw
		B.box("seaconc", Vector3((bx0 + qx0) * 0.5, (bed + 11.0) * 0.5, ez), Vector3(qx0 - bx0, 11.0 - bed, pw))
		B.box("paving", Vector3((bx0 + qx0) * 0.5, 0.55, ez), Vector3(qx0 - bx0, 0.1, pw - 0.4), 0.0, false)
	var zr0 := float(edges[0]) - 3.0
	var zr1 := float(edges[edges.size() - 1]) + 3.0
	B.box("seaconc", Vector3((bx0 + qx0 + qs.x + 1.0) * 0.5, 12.5, (zr0 + zr1) * 0.5), Vector3(qx0 + qs.x + 1.0 - bx0, 3.0, zr1 - zr0))
	# the roof's burster ribs on top, and two bomb scars through it over bay three
	var x := bx0 + 3.0
	while x < qx0 + qs.x:
		B.box("seaconc", Vector3(x, 14.5, (zr0 + zr1) * 0.5), Vector3(1.6, 1.0, zr1 - zr0))
		x += 7.0
	B.box("rubble", Vector3(bx0 + 20.0, 0.0, float(zs[2])), Vector3(5.0, 2.5, 4.0), 0.4, false)
	# the sea doors' tracks over each bay's mouth, one door hanging half down
	for i in range(zs.size()):
		B.box("rust", Vector3(bx0 + 0.6, 10.3, float(zs[i])), Vector3(1.0, 0.8, bw))
		if i == 0:
			B.box("rust", Vector3(bx0 + 0.6, 6.0, float(zs[i])), Vector3(0.4, 7.0, bw - 0.6))
	# the boat in bay two: a long hull listing at her mooring, the sail, the planes
	var bz := float(zs[1])
	B.push(Transform3D(Basis(Vector3.RIGHT, 0.08), Vector3(bx0 + 6.0, sea - 0.9, bz)))
	_tube_x(B, "hull", 6.0, 44.0, 0.0, 0.0, 3.0, 20)
	B.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(6.0, 0.0, 0.0)))
	B.cone("hull", 0.0, 0.0, 0.0, 6.0, 3.0, 0.4, 20, true, false, false)
	B.pop()
	B.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(44.0, 0.0, 0.0)))
	B.cone("hull", 0.0, 0.0, 0.0, 5.0, 3.0, 1.2, 20, true, false, false)
	B.pop()
	B.box("hull", Vector3(30.0, 4.2, 0.0), Vector3(7.0, 3.6, 2.0))
	B.box("hull", Vector3(31.0, 3.6, 0.0), Vector3(0.6, 0.15, 6.0), 0.0, false)
	B.box("hull", Vector3(10.0, 0.0, 0.0), Vector3(1.5, 0.15, 9.0), 0.0, false)
	B.pop()
	# the mooring lines to the pier
	for k in range(3):
		B.box("frame", Vector3(bx0 + 16.0 + float(k) * 12.0, 0.6, bz + bw * 0.25), Vector3(0.05, 0.05, bw * 0.5), 0.0, false)
	waters.append({"pos": Vector3(O.x + 14.0 - 247.0, sea, O.z), "size": Vector2(494.0, 250.0)})


func _nest(S) -> void:
	var B = S.B
	var O: Vector3 = S.origin
	# the giant trees: kapoks a hundred metres tall, buttressed, their crowns the canopy the carrier fell into
	var trees := [Vector2(66, 0), Vector2(40, -24), Vector2(22, 12), Vector2(-6, -24), Vector2(8, 16), Vector2(-30, -10), Vector2(-46, 18), Vector2(-62, -12), Vector2(-78, 10)]
	var ti := 0
	for t_v: Variant in trees:
		var t: Vector2 = t_v
		var tx := O.x + t.x
		var tz := O.z + t.y
		var r0 := 4.0 + _h("nest-tree", ti) * 1.5
		var th := 104.0 + 14.0 * _h("nest-tree", 10 + ti)
		B.cone("bark", tx, tz, -0.5, th, r0, r0 * 0.45, 14)
		for f in range(5):
			var a := TAU * float(f) / 5.0 + float(ti)
			B.push(Transform3D(Basis(Vector3.UP, -a), Vector3(tx, 0.0, tz)))
			B.frustum("bark", r0 + 2.0, 0.0, 0.0, 7.0, 5.0, 0.7, 0.6, 0.5, true)
			B.pop()
		for br in range(4):
			var a3 := TAU * float(br) / 4.0 + 0.7 * float(ti)
			var by := th * (0.62 + 0.08 * float(br))
			var bl := 14.0 + 6.0 * _h("nest-branch", ti * 4 + br)
			B.push(Transform3D(Basis(Vector3.UP, -a3) * Basis(Vector3.BACK, 0.18), Vector3(tx, by, tz)))
			B.box("bark", Vector3(bl * 0.5, 0.0, 0.0), Vector3(bl, 1.6, 1.6))
			B.pop()
			_clump(B, tx + cos(a3) * bl, by + 1.0, tz + sin(a3) * bl, 6.0 + 2.0 * _h("nest-clump", ti * 4 + br))
		for k in range(12):
			var ak := TAU * _h("nest-crown" + str(ti), k)
			var rk := 2.0 + 16.0 * _h("nest-crown" + str(ti), 10 + k)
			_clump(B, tx + cos(ak) * rk, th - 7.0 + 10.0 * _h("nest-crown" + str(ti), 20 + k), tz + sin(ak) * rk, 9.0 + 6.0 * _h("nest-crown" + str(ti), 30 + k))
		ti += 1
	# the understorey: lesser trees round the giants, so the carrier sits in a forest and not a grove
	for u in range(22):
		var ua := TAU * _h("nest-under", u)
		var ur := 30.0 + 70.0 * _h("nest-under", 30 + u)
		var ux := O.x - 10.0 + cos(ua) * ur * 1.3
		var uz := O.z + sin(ua) * ur
		if Vector2(ux - (O.x + 90.0), uz - O.z).length() < 24.0:
			continue
		var uh := 22.0 + 26.0 * _h("nest-under", 60 + u)
		B.cone("bark", ux, uz, -0.3, uh, 1.1, 0.5, 8)
		_clump(B, ux, uh - 3.0, uz, 6.0 + 4.0 * _h("nest-under", 90 + u))
		_clump(B, ux + 3.0, uh - 7.0, uz - 2.0, 4.5)
	# the carrier's hull in three pieces round its compartments (seen from outside; the rooms inside carry the floors)
	var segs := [[Vector3(30, 60, -10), Vector3(34, 11, 20), 0.06], [Vector3(0, 72, -4), Vector3(40, 15, 32), -0.04], [Vector3(-30, 84, 6), Vector3(28, 10, 18), 0.1]]
	for sg_v: Variant in segs:
		var sg: Array = sg_v
		var c: Vector3 = O + (sg[0] as Vector3)
		var sz: Vector3 = sg[1]
		var roll := float(sg[2])
		var hy := sz.y * 0.5
		var hz := sz.z * 0.5
		var oct := [Vector2(-hy - 0.6, -hz * 0.6), Vector2(-hy - 0.6, hz * 0.6), Vector2(-hy * 0.4, hz), Vector2(hy * 0.6, hz), Vector2(hy + 0.6, hz * 0.6),
			Vector2(hy + 0.6, -hz * 0.6), Vector2(hy * 0.6, -hz), Vector2(-hy * 0.4, -hz)]
		B.push(Transform3D(Basis(Vector3.RIGHT, roll) * Basis(Vector3.BACK, -PI * 0.5), Vector3(c.x - sz.x * 0.5, c.y + hy - 0.4, c.z)))
		B.prism("hull", oct, 0.0, sz.x, false)
		B.pop()
		# torn plates at the breaks, a rotor pod on its flank
		for e: float in [-1.0, 1.0]:
			for k in range(4):
				var a4 := TAU * float(k) / 4.0 + 0.4
				B.box("hull", Vector3(c.x + e * (sz.x * 0.5 + 0.8), c.y + hy + cos(a4) * hy * 0.7, c.z + sin(a4) * hz * 0.7), Vector3(2.2, 0.08, 3.0), a4, false)
		B.cone("hull", c.x, c.z + hz + 3.5, c.y + hy - 1.5, c.y + hy + 2.5, 3.2, 3.0, 16, true, true, false)
		B.box("frame", Vector3(c.x, c.y + hy + 0.5, c.z + hz + 1.5), Vector3(1.0, 0.6, 3.0), 0.0, false)
		for bl2 in range(3):
			var ab := TAU * float(bl2) / 3.0 + roll * 10.0
			B.box("frame", Vector3(c.x + cos(ab) * 5.0, c.y + hy + 2.6, c.z + hz + 3.5 + sin(ab) * 5.0), Vector3(10.0, 0.08, 0.6), -ab, false)
	# the tail boom up in the next crown, the stern platform on it
	var st := _p(S, "stern")
	_tube_x(B, "hull", st.x - 18.0, st.x + 16.0, st.y - 1.6, st.z, 1.6, 12)
	B.box("hull", Vector3(st.x - 16.0, st.y + 2.5, st.z), Vector3(4.0, 6.0, 0.5), 0.0, false)


## a clump of leaves: a low dome on a shallow underside, ten-sided
func _clump(B, x: float, y: float, z: float, r: float) -> void:
	B.cone("canopy", x, z, y, y + r * 0.35, r * 0.55, r, 10, false, true, false)
	B.cone("canopy", x, z, y + r * 0.35, y + r * 0.8, r, r * 0.6, 10, false, false, false)
	B.cone("canopy", x, z, y + r * 0.8, y + r * 1.05, r * 0.6, r * 0.1, 10, true, false, false)


func _lockup(S) -> void:
	var B = S.B
	var tw := _p(S, "tower")
	var ts := _s(S, "tower")
	var r := ts.x * 0.5
	var top := ts.y
	# the watch room on the mast: a glazed drum, its roof and lamp, a gallery round it
	B.cone("white", tw.x, tw.z, top, top + 0.4, r + 2.4, r + 2.4, 20)
	B.shell("glass", tw.x, tw.z, top + 0.4, top + 3.2, r + 2.0, r + 2.0, r + 1.94, r + 1.94, 20, 0.0, 0.0, false)
	for k in range(10):
		var a := TAU * float(k) / 10.0
		B.box("frame", Vector3(tw.x + cos(a) * (r + 2.0), top + 1.8, tw.z + sin(a) * (r + 2.0)), Vector3(0.14, 2.8, 0.14), 0.0, false)
	B.cone("white", tw.x, tw.z, top + 3.2, top + 4.4, r + 2.8, 1.0, 20, true, true, false)
	B.cone("strip_lit", tw.x, tw.z, top + 4.4, top + 5.0, 0.5, 0.5, 10, true, false, false)
	B.shell("frame", tw.x, tw.z, top - 0.05, top + 1.1, r + 3.6, r + 3.6, r + 3.5, r + 3.5, 24, 0.0, 0.0, true, false)
	# the cells along each ring, bars to the walk on the yard's side
	for rid: String in ["ring1", "ring2"]:
		if not S.rooms.has(rid):
			continue
		var p := _p(S, rid)
		var s := _s(S, rid)
		var toward := signf(tw.z - p.z)
		var zb := p.z + toward * (s.z * 0.5 - 3.0)
		var zback := p.z - toward * s.z * 0.5
		var n := int(s.x / 3.4)
		for i in range(n + 1):
			var x := p.x - s.x * 0.5 + float(i) * s.x / float(n)
			B.wall("white", Vector2(x, zback), Vector2(x, zb), 0.0, 3.0, 0.2)
		var bx := p.x - s.x * 0.5
		while bx < p.x + s.x * 0.5:
			B.box("frame", Vector3(bx, 1.3, zb), Vector3(0.05, 2.6, 0.05), 0.0, false)
			bx += 0.2
		var bs := BoxShape3D.new()
		bs.size = Vector3(s.x, 2.6, 0.1)
		B.add_shape(bs, Transform3D(Basis.IDENTITY, Vector3(p.x, 1.3, zb)))
		for i in range(n):
			var cx := p.x - s.x * 0.5 + (float(i) + 0.5) * s.x / float(n)
			B.box("steel", Vector3(cx, 0.45, (zback + zb) * 0.5), Vector3(0.8, 0.1, 1.9), 0.0, false)


func _crib(S) -> void:
	var B = S.B
	var ln := _p(S, "line")
	var ls := _s(S, "line")
	# the line: a track down the hall, gantries over it, the bodies half built on their stands
	for sd: float in [-0.8, 0.8]:
		B.box("steel", Vector3(ln.x, 0.2, ln.z + sd), Vector3(ls.x - 4.0, 0.16, 0.2), 0.0, false)
	var n := 5
	for i in range(n):
		var x := ln.x - ls.x * 0.5 + 5.0 + float(i) * (ls.x - 10.0) / float(n - 1)
		for sd2: float in [-1.0, 1.0]:
			B.box("frame", Vector3(x, (ls.y - 1.0) * 0.5, ln.z + sd2 * (ls.z * 0.5 - 1.5)), Vector3(0.4, ls.y - 1.0, 0.4))
		B.box("frame", Vector3(x, ls.y - 1.2, ln.z), Vector3(0.5, 0.5, ls.z - 2.6), 0.0, false)
		# a body: pelvis on the stand, a torso shell open at the back, no head; further down the line, more of it
		var stage := i
		B.box("rust", Vector3(x, 0.6, ln.z), Vector3(1.4, 0.8, 1.4))
		B.box("white", Vector3(x, 1.5, ln.z), Vector3(1.1, 0.5, 0.8), 0.0, false)
		if stage >= 1:
			for sd3: float in [-0.35, 0.35]:
				B.box("white", Vector3(x, 0.9 if stage < 3 else 0.6, ln.z + sd3), Vector3(0.3, 1.2 if stage < 3 else 1.8, 0.3), 0.0, false)
		if stage >= 2:
			B.box("white", Vector3(x, 2.4, ln.z), Vector3(1.4, 1.3, 1.0), 0.0, false)
			B.box("frame", Vector3(x - 0.55, 2.4, ln.z), Vector3(0.1, 1.1, 0.8), 0.0, false)
		if stage >= 3:
			for sd4: float in [-1.0, 1.0]:
				B.box("white", Vector3(x, 2.3, ln.z + sd4 * 0.95), Vector3(0.3, 1.3, 0.3), 0.0, false)
		if stage >= 4:
			B.cone("white", x, ln.z, 3.1, 3.7, 0.45, 0.35, 12, true, true, false)
			B.box("strip_dim", Vector3(x + 0.38, 3.45, ln.z), Vector3(0.05, 0.08, 0.5), 0.0, false)
	# the presses: frames with their heads up, the beds bare
	var pr := _p(S, "presses")
	var ps := _s(S, "presses")
	for i in range(3):
		var x2 := pr.x - ps.x * 0.5 + 6.0 + float(i) * (ps.x - 12.0) / 2.0
		for sd5: float in [-1.0, 1.0]:
			B.box("steel", Vector3(x2 + sd5 * 1.6, 2.7, pr.z), Vector3(0.6, 5.4, 1.2))
		B.box("steel", Vector3(x2, 5.6, pr.z), Vector3(4.2, 0.8, 1.6))
		B.box("rust", Vector3(x2, 3.4 + 0.6 * float(i), pr.z), Vector3(2.4, 0.6, 1.4), 0.0, false)
		B.box("steel", Vector3(x2, 0.5, pr.z), Vector3(3.0, 1.0, 1.8))
	# the test yard: a berm, scorched posts, a target stand
	var ty := _p(S, "testyard")
	var tys := _s(S, "testyard")
	B.frustum("rubble", ty.x - tys.x * 0.5 + 2.0, ty.z, 0.0, 3.0, 4.0, tys.z - 4.0, 1.5, tys.z - 6.0, true)
	for i in range(5):
		var pz := ty.z - tys.z * 0.4 + float(i) * tys.z * 0.2
		B.box("ash", Vector3(ty.x - tys.x * 0.3, 1.0, pz), Vector3(0.3, 2.0, 0.3))


func _rail(S) -> void:
	var B = S.B
	var rl := _p(S, "rail")
	var rs := _s(S, "rail")
	var br := _p(S, "breech")
	var bs := _s(S, "breech")
	var x0 := rl.x + rs.x * 0.5         # the breech end
	var x1 := rl.x - rs.x * 0.5         # the cut's far end, where the viaduct begins
	var z := rl.z
	var W := rs.z
	# the cut: retaining walls, ballast, two rails, the coils round them every six metres
	for sd: float in [-1.0, 1.0]:
		B.box("concrete", Vector3(rl.x, 1.4, z + sd * (W * 0.5 + 0.4)), Vector3(rs.x, 2.8, 0.8))
	B.box("ballast", Vector3(rl.x, 0.12, z), Vector3(rs.x, 0.24, W), 0.0, false)
	for sd2: float in [-0.75, 0.75]:
		B.box("steel", Vector3(rl.x, 0.36, z + sd2), Vector3(rs.x, 0.24, 0.18), 0.0, false)
	var x := x1 + 3.0
	var ci := 0
	while x < x0 - 2.0:
		var broken := _h("rail-coil", ci) < 0.22
		if not broken:
			B.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 1.9, z)))
			B.shell("rust", 0.0, 0.0, -0.35, 0.35, 2.4, 2.4, 2.05, 2.05, 18, 0.0, 0.0, false)
			B.pop()
		else:
			B.box("rust", Vector3(x, 0.4, z + 2.4), Vector3(0.7, 0.6, 2.4), 0.3, false)
		x += 6.0
		ci += 1
	# the sled on the rails by the breech's shutter (the sled yard's hazard runs it)
	var sy := _p(S, "sledyard")
	B.box("steel", Vector3(sy.x - 6.0, 0.9, sy.z), Vector3(8.0, 1.2, 2.6))
	B.box("rust", Vector3(sy.x - 6.0, 1.9, sy.z), Vector3(6.0, 0.8, 2.0))
	for sd3: float in [-0.75, 0.75]:
		B.box("steel", Vector3(sy.x, 0.36, sy.z + sd3), Vector3(_s(S, "sledyard").x, 0.24, 0.18), 0.0, false)
	# the breech's great coils inside the hall
	for k in range(3):
		var cx := br.x - bs.x * 0.3 + float(k) * bs.x * 0.3
		B.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(cx, 3.6, br.z)))
		B.shell("rust", 0.0, 0.0, -0.8, 0.8, 3.4, 3.4, 2.3, 2.3, 24, 0.0, 0.0, false)
		B.pop()
	for sd4: float in [-0.75, 0.75]:
		B.box("steel", Vector3(br.x, 0.36, br.z + sd4), Vector3(bs.x - 1.0, 0.24, 0.18), 0.0, false)
	# the capacitor halls: banks of cans, an arc lamp lit on one
	for hid: String in ["caps1", "caps2"]:
		if not S.rooms.has(hid):
			continue
		var p := _p(S, hid)
		var s := _s(S, hid)
		for i in range(int((s.x - 3.0) / 2.2)):
			for j in range(2):
				var cx2 := p.x - s.x * 0.5 + 2.0 + float(i) * 2.2
				var cz := p.z + (float(j) - 0.5) * (s.z - 5.0)
				B.cone("white", cx2, cz, 0.15, 2.6, 0.75, 0.75, 14)
				B.cone("strip_amber" if (i + j) % 5 == 0 else "frame", cx2, cz, 2.6, 2.9, 0.2, 0.2, 8, true, false, false)
	# the viaduct: the rail climbing on piers toward the muzzle (nine degrees: 9.6 km in 43 km), broken off past the last pier
	var slope := atan2(9637.0 - 2575.0, 43000.0)
	var L := 250.0
	var xv := x1
	var d := 0.0
	while d < L:
		var px := xv - d * cos(slope)
		var py := d * sin(slope)
		if d > 4.0:
			B.box("concrete", Vector3(px, py * 0.5, z), Vector3(3.0, py, 4.0))
			B.box("concrete", Vector3(px, py * 0.5 - 0.0, z), Vector3(5.0, minf(py, 2.0), 6.0))
		d += 20.0
	B.push(Transform3D(Basis(Vector3.FORWARD, -slope), Vector3(xv, 0.0, z)))
	B.box("concrete", Vector3(-L * 0.5, 0.4, 0.0), Vector3(L, 0.8, W + 1.0))
	for sd5: float in [-0.75, 0.75]:
		B.box("steel", Vector3(-L * 0.5, 0.92, sd5), Vector3(L, 0.24, 0.18), 0.0, false)
	for sd6: float in [-1.0, 1.0]:
		B.box("frame", Vector3(-L * 0.5, 1.6, sd6 * (W * 0.5 + 0.4)), Vector3(L, 0.08, 0.08), 0.0, false)
	B.pop()
	# the broken end: a span hanging from the last pier
	var ex := xv - L * cos(slope)
	var ey := L * sin(slope)
	B.push(Transform3D(Basis(Vector3.FORWARD, 1.0), Vector3(ex, ey, z)))
	B.box("concrete", Vector3(-9.0, 0.0, 0.0), Vector3(18.0, 0.8, W + 1.0), 0.0, false)
	B.pop()

extends Node3D
## STRONGBOW ON THE OIDONG SCARP (the owner, 2026-12-10: "Place Strongbow"; the town table's sfgtxw10kr): the full design (the
## strongbow-today page's export, the one the streamed world stands up: wedge tower, Nock deck, drum terraces, mast and stays,
## ringed town), seated on the open world's ground by strongbow/sb_seat.gd. The owner, 2026-12-22, on the simple stand-in that
## strongbow/sb_arcology.gd drew here before ("super deformed compared to the standalone version"): the full design, "69% size",
## the land left as it is.
##   - THIS NODE'S FRAME (kept from the stand-in: the shots' "sb_frame" and the tests read it): y FOOT_Y the drawn foot, -z into
##     the face, z 0 a little out from the drawn face's middle; sb_lip_y the table's height behind the face.
##   - THE DESIGN under it: its own metres about its lip, scaled by design_k (the drawn face over the design's 900 m) at design_z.
##   - ITS PEOPLE'S SIZES (strongbow/sb_human.gd): fewer, full-height storeys; the houses at full size on their plots, those
##     that no longer fit left out; the doors on the way up opened to 2.6 m.
##     The houses themselves are the page's own kit's, whole (strongbow/sb_homes.gd): the export holds the far copies only.
##   - THE HOUSES IN THE HILL: each stands level with the slope running into its back; inside its plot the hill is not drawn, not
##     grown on and not solid (the owner, 2026-12-23: as Kenshi does). region.set_house_mask, let_through, room_at.
##   - THE WORKING PIECES (strongbow/sb_refit.gd): the three lifts, the two halls, the caravan, the derelict line.
##   - THE GROUND: opened for the bay and cleared before the face, filled only under the podium (_lay_bay); the table, the apron
##     and the scarp to either side stay as they are drawn, and the design is fitted to them.
## Mounted when the camera comes within the table's mount_r (the ground read over some frames, the build on a worker), dropped
## past drop_r. The town's people are the open world's sim layer's to bring (02-SETTLEMENTS.md).

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const SbSeat := preload("res://strongbow/sb_seat.gd")
const SbHuman := preload("res://strongbow/sb_human.gd")
const SbRefit := preload("res://strongbow/sb_refit.gd")
const SbHomes := preload("res://strongbow/sb_homes.gd")
const SbRooms := preload("res://strongbow/sb_rooms.gd")
const PlacedStrongbowSim := preload("res://xanadu/xa_placed_strongbow_sim.gd")
const SbiMounted := preload("res://strongbow/inside/sbi_mounted.gd")
const CASE := "res://data/world-oidong-highrift/places/sfgtxw10kr-arcology/world.json"
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := ["StepColliders", "RefitColliders"]
const FACE_OUT := 26.0                # the design's foot line this far out: its face stands just before the drawn one
const ROCK_TINT := Color(0.80, 0.80, 0.84)   # its basalt toward the drawn scarp's, over the ends' taper
const FOOT_Y := 760.0
const TABLE := "res://data/xanadu-sphere/towns.json"
const TABLE_ID := "sfgtxw10kr"

var region: RefCounted = null
var sb_lip_y: Variant = null          # the lip's height in this frame
var arcology: Node3D = null            # the design (KratorWorld.build's root), seated
var refit: Node3D = null               # the lifts, halls, caravan and line on it (sb_refit.gd)
var homes: Node3D = null               # the houses, whole (sb_homes.gd); null without the kit's pack
var rooms: Node3D = null                # the arcology's own storeys (sb_rooms.gd)
var sim: Node3D = null                  # PlacedStrongbowSim (xanadu/xa_placed_strongbow_sim.gd)
var crowd: Node3D = null                # KratorSimCrowd (mode = "strongbow")
var people: Node3D = null               # StrongbowPeople persistent child node
var inside: Node3D = null               # grand interior zones (T3 + Burned Run + Lobby + Terminus; strongbow/inside/sbi_mounted.gd)
var use_inside := not OS.get_cmdline_user_args().has("--legacy-strongbow-rooms")
var _inside_kept := {}                  # persistent flags & delve state across drop/remount
var houses: Array = []                 # the houses standing: plot, floor level (sb_human.gd, design metres)
var design_k := 0.69
var design_z := 0.0
var foot := Vector2.ZERO              # the face's foot, scene frame
var into := Vector2.ZERO              # the way into the face (unit, scene frame)
var foot_h := 0.0
var lip_h := 0.0
var mount_r := 9000.0
var drop_r := 16000.0
var built := false
## driven by the camera (xanadu_open's _process); a headless run builds with build_now
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-strongbow-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var report := {"mounted": 0, "dropped": 0, "build_ms": 0}
var _sim_task := -1
var _dress := -1
var _sim_new: Node3D = null
var _sim_steps: Array = []


## set the frame: the foot (scene frame), the way into the face, the foot's and the lip's drawn heights
func place(rg: RefCounted, foot_xz: Vector2, into_dir: Vector2, foot_y: float, lip_y: float) -> void:
	KratorMultikitCity._ensure_keep_ext()   # on the main thread, before a worker reads the houses' pack
	region = rg
	foot = foot_xz
	into = into_dir.normalized()
	foot_h = foot_y
	lip_h = lip_y
	var zb := Vector3(-into.x, 0.0, -into.y)
	var xb := Vector3.UP.cross(zb)
	transform = Transform3D(Basis(xb, Vector3.UP, zb), Vector3(foot.x, foot_h - FOOT_Y, foot.y))
	_mount_xf = transform
	sb_lip_y = lip_h - (foot_h - FOOT_Y)
	var T: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if T is Dictionary:
		for r_v: Variant in ((T as Dictionary).get("towns", []) as Array):
			if str((r_v as Dictionary).get("id", "")) == TABLE_ID:
				mount_r = float((r_v as Dictionary).get("mount_r", mount_r))
				drop_r = float((r_v as Dictionary).get("drop_r", drop_r))


## THE SITE, from the town table's pin (on the spur's table) and the way down the scarp. The spur's end face is sheer (the drawn
## scarp: 500 m within 25 m) and runs across the cataract's way at a slant, so:
##   - the face is found by walking down from the pin (5 m steps: the lip where the ground first falls over 5 m in 10 m, the foot
##     where it next falls under 3 m in 10 m), twice more 40 m either side, for the face's line; its outward way is square to it;
##   - the builder's frame stands on that line, -z into the face, its z -12 (where its own cliff starts) on the face;
##   - THE BAY (_lay_bay): the drawn ground opened where the design stands. The face's rock (xa_oidong_sites.gd) keeps out of
##     the design's own cliff and stands again over its ends' taper.
## False where no face is found (the scarp off, a changed ground)
const BAY_X := Vector2(-600.0, 600.0)   # the ground before the face, cleared to the floor (this frame's metres)
## the design's own cliff, west and east: from FACE_FROM it goes back into the drawn scarp, all in it by FACE_TO. The spur's end face
## runs straight to the west and turns away 250 m east of the bay
const FACE_FROM := Vector2(600.0, 250.0)
const FACE_TO := Vector2(758.0, 520.0)
const BAY_Z := Vector2(-130.0, 340.0)   # behind the lip's yard to the end of the terrace's slope
const TERRACE_EASE := 120.0             # the terrace under the podium runs out into the hillside over this (as the stand-in's did)
const BURY := 5.5                       # a house may stand this deep in the hill at its back; steeper, it is left out
const LIP_UNDER := 1.5                  # the table is cut this far under the lip's floor where the design builds on it
const BAY_EASE := 100.0
const BAY_GRID := Vector2(-800.0, 700.0)   # the laid ground, x: to the line's west end
## the line's bed is benched into the hillside: level across this far from its middle, eased out by the second
const LINE_BENCH := Vector2(12.0, 26.0)
## and level round its corners, where two legs of different slope meet (as far, eased out by)
const LINE_CORNER := Vector2(14.0, 40.0)
const BAY_CELL := 5.0
var bay: Dictionary = {}
var walk := {}                         # the site walk: lip_s, foot_s (metres along it), lip_h, foot_h, face (its slant to the way down)


static func _walk(rg: RefCounted, from: Vector2, dn: Vector2) -> Dictionary:
	var hs := PackedFloat32Array()
	for k in range(0, 401):
		var q := from + dn * (float(k) * 5.0)
		hs.append(float(rg.call("height_at", q.x, q.y)))
	var k_lip := -1
	for k in range(0, 398):
		if hs[k] - hs[k + 2] > 5.0:
			k_lip = k
			break
	if k_lip < 0:
		return {}
	var k_foot := -1
	for k in range(k_lip + 2, 398):
		if hs[k] - hs[k + 2] < 3.0:
			k_foot = k
			break
	if k_foot < 0 or hs[k_lip] - hs[k_foot] < 200.0:
		return {}
	return {"lip_s": k_lip * 5.0, "foot_s": k_foot * 5.0, "lip_h": hs[k_lip], "foot_h": hs[k_foot]}


## line: the way out from the cliff the table was brought out to (xa_oidong_sites.gd THE LAND), none where it was not
func site(rg: RefCounted, pin: Vector2, down: Vector2, line := Vector2.ZERO) -> bool:
	var dn := down.normalized()
	var tn := Vector2(-dn.y, dn.x)
	var Wa := _walk(rg, pin + tn * 40.0, dn)
	var Wb := _walk(rg, pin - tn * 40.0, dn)
	if Wa.is_empty() or Wb.is_empty() or _walk(rg, pin, dn).is_empty():
		return false
	var fa := pin + tn * 40.0 + dn * (float(Wa["lip_s"]) + float(Wa["foot_s"])) * 0.5
	var fb := pin - tn * 40.0 + dn * (float(Wb["lip_s"]) + float(Wb["foot_s"])) * 0.5
	var fl := (fa - fb).normalized()
	var out := Vector2(-fl.y, fl.x)
	if out.dot(dn) < 0.0:
		out = -out
	var read := out
	out = face_way(read, line)
	# again square to the face, from 200 m back on the table
	var mid := (fa + fb) * 0.5
	var start := mid - out * 200.0
	var W := _walk(rg, start, out)
	if W.is_empty():
		return false
	var face_s := (float(W["lip_s"]) + float(W["foot_s"])) * 0.5
	var o := start + out * (face_s + 12.0)
	place(rg, o, -out, float(W["foot_h"]), float(W["lip_h"]))
	# the plateau's height: the drawn table under the builder's customs hall (before the bay is laid)
	lip_h = height_at(0.0, -250.0) + transform.origin.y
	sb_lip_y = lip_h - (foot_h - FOOT_Y)
	W["face"] = snappedf(rad_to_deg(out.angle_to(dn)), 0.1)
	W["read_off"] = snappedf(rad_to_deg(read.angle_to(out)), 0.01)      # the walks' own reading of the face, degrees off the way taken
	W["table_h"] = lip_h
	design_k = (lip_h - foot_h) / -SbSeat.FLOOR
	design_z = FACE_OUT - 31.876 * design_k
	W["scale"] = design_k
	walk = W
	_lay_bay(rg)
	return true


## the way out from the face. The two walks that read it are 80 m apart and go in steps of 5 m, so one step more or less turns the reading by
## 1.8 degrees, and land baked anew, half a metre off the old, is enough for one: Strongbow then stood 2.65 degrees off the wall that had been
## laid out to its line (the owner, 2026-12-23: "line it up"), and the Great Cataract 72 m out of it. Where there is such a line, it is the face's
const LINE_NEAR := 6.0                  # degrees: farther off than this it is another cliff's
static func face_way(read: Vector2, line: Vector2) -> Vector2:
	return line.normalized() if line != Vector2.ZERO and absf(rad_to_deg(read.angle_to(line))) < LINE_NEAR else read


## a point of this frame in the design's own metres (about its lip), and the design's transform here
func to_design(p: Vector3) -> Vector3:
	return Vector3(p.x, p.y - float(sb_lip_y), p.z - design_z) / design_k


func design_xf() -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3.ONE * design_k), Vector3(0.0, float(sb_lip_y), design_z))


## the ground a point of the footprint wants (this frame's x, z; h the drawn height, scene metres), pure: the bay open to its
## floor; before the face, whatever stands over the floor cut to it; under the podium the floor, filled too, and
## out over TERRACE_EASE into the hillside; on the
## lip, under the yard and the gallery, the table cut below their floor; elsewhere h
static func bay_h(x: float, z: float, h: float, k: float, dz: float, floor_h: float, top_h: float) -> float:
	var u := x / k
	var v := (z - dz) / k
	if absf(u) < SbSeat.BAY_HW + 16.0 and v > SbSeat.BAY_BACK - 16.0 and v < 40.0:
		return floor_h
	if v < -20.0:
		return lerpf(h, minf(h, top_h - LIP_UNDER), SbSeat.lip_w(u, v))
	var side := 1.0 - smoothstep(BAY_X.y, BAY_X.y + BAY_EASE, absf(x))
	var front := 1.0 - smoothstep(BAY_Z.y, BAY_Z.y + BAY_EASE, z)
	var t := minf(h, floor_h)
	var e := clampf(SbSeat.off_flat(u, v, SbSeat.HILL_FOOT) * k / TERRACE_EASE, 0.0, 1.0)
	t = lerpf(floor_h, t, 1.0 - (1.0 - e) * (1.0 - e))
	return lerpf(h, t, side * front)


## the ground t at a point, or near the line the ground at the line's own middle abreast of it
func _line_bed(rg: RefCounted, x: float, z: float, t: float) -> float:
	var p := Vector2(x, z)
	var best := LINE_BENCH.y
	var c := Vector2.ZERO
	for i in SbRefit.LINE.size() - 1:
		var a := _page(SbRefit.LINE[i])
		var b := _page(SbRefit.LINE[i + 1])
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if q.distance_to(p) < best:
			best = q.distance_to(p)
			c = q
	if best >= LINE_BENCH.y:
		return t
	var g := _bay_at(rg, c)
	var near := LINE_CORNER.y
	var corner := Vector2.ZERO
	for i in range(1, SbRefit.LINE.size() - 1):
		var q := _page(SbRefit.LINE[i])
		if q.distance_to(c) < near:
			near = q.distance_to(c)
			corner = q
	if near < LINE_CORNER.y:
		g = lerpf(_bay_at(rg, corner), g, smoothstep(LINE_CORNER.x, LINE_CORNER.y, near))
	return lerpf(g, t, smoothstep(LINE_BENCH.x, LINE_BENCH.y, best))


func _bay_at(rg: RefCounted, c: Vector2) -> float:
	var w := transform * Vector3(c.x, 0.0, c.y)
	return bay_h(c.x, c.y, float(rg.call("height_at", w.x, w.z)), design_k, design_z, foot_h, lip_h)


## a point of the page's plan (x, z) in this frame's
func _page(q: Vector2) -> Vector2:
	return Vector2(q.x * design_k, (q.y + SbHuman.PAGE.z) * design_k + design_z)


func _lay_bay(rg: RefCounted) -> void:
	var gx0 := BAY_GRID.x
	var gz0 := BAY_Z.x
	var nx := int(ceil((BAY_GRID.y - BAY_GRID.x) / BAY_CELL)) + 1
	var nz := int(ceil((BAY_Z.y - BAY_Z.x + BAY_EASE) / BAY_CELL)) + 1
	var ax := Vector2(transform.basis.x.x, transform.basis.x.z)
	var az := Vector2(transform.basis.z.x, transform.basis.z.z)
	_mount_xf = transform
	var sb_ck := ""
	if KBuildCache.enabled():
		sb_ck = KBuildCache.key(["xa_strongbow_bay_v1", foot, ax, az, design_k, design_z, foot_h, lip_h, KBuildCache.args()], ["res://xanadu/xa_strongbow_mount.gd"])
		var cr := KBuildCache.load_entry("xa_strongbow_bay", sb_ck)
		if cr != null and cr.has_meta("d"):
			var cd: Dictionary = cr.get_meta("d")
			var cH: PackedFloat32Array = cd.get("H", PackedFloat32Array())
			var cW: PackedFloat32Array = cd.get("W", PackedFloat32Array())
			if cH.size() == nx * nz and cW.size() == nx * nz:
				bay = rg.call("add_shape", {"c": foot, "ax": ax, "az": az, "gx0": gx0, "gz0": gz0, "cell": BAY_CELL, "nx": nx, "nz": nz,
					"H": cH, "W": cW, "x0": -FACE_FROM.x, "x1": FACE_FROM.y, "z0": -300.0, "z1": 300.0, "margin": 0.0, "id": "strongbow.bay"})
				return
	var H := PackedFloat32Array()
	var Wt := PackedFloat32Array()
	H.resize(nx * nz)
	Wt.resize(nx * nz)
	for j in range(nz):
		for i in range(nx):
			var x := gx0 + float(i) * BAY_CELL
			var z := gz0 + float(j) * BAY_CELL
			var w := transform * Vector3(x, 0.0, z)
			var h := float(rg.call("height_at", w.x, w.z))
			var t := _line_bed(rg, x, z, bay_h(x, z, h, design_k, design_z, foot_h, lip_h))
			H[j * nx + i] = t
			Wt[j * nx + i] = 1.0 if absf(t - h) > 0.01 else 0.0
	# a node beside a changed one carries its own drawn height at full weight, so the change eases to it and no farther
	var W2 := Wt.duplicate()
	for j in range(1, nz - 1):
		for i in range(1, nx - 1):
			var q := j * nx + i
			if Wt[q] == 0.0 and (Wt[q - 1] + Wt[q + 1] + Wt[q - nx] + Wt[q + nx] + Wt[q - nx - 1] + Wt[q - nx + 1] + Wt[q + nx - 1] + Wt[q + nx + 1]) > 0.0:
				W2[q] = 1.0
	for i in range(nx):
		W2[i] = 0.0
		W2[(nz - 1) * nx + i] = 0.0
	for j in range(nz):
		W2[j * nx] = 0.0
		W2[j * nx + nx - 1] = 0.0
	if sb_ck != "":
		var sr := Resource.new()
		sr.set_meta("d", {"H": H, "W": W2})
		KBuildCache.save_entry("xa_strongbow_bay", sb_ck, sr)
	bay = rg.call("add_shape", {"c": foot, "ax": ax, "az": az, "gx0": gx0, "gz0": gz0, "cell": BAY_CELL, "nx": nx, "nz": nz,
		"H": H, "W": W2, "x0": -FACE_FROM.x, "x1": FACE_FROM.y, "z0": -300.0, "z1": 300.0, "margin": 0.0, "id": "strongbow.bay"})


var _mount_xf := Transform3D.IDENTITY

## the open world's ground in the builder's frame: under the town the laid ground itself (its own 5 m grid, on any thread), past it
## the ground read for the worker, or the region's
func height_at(x: float, z: float) -> float:
	if not bay.is_empty():
		var bx := (x - BAY_GRID.x) / BAY_CELL
		var bz := (z - BAY_Z.x) / BAY_CELL
		var bn := int(bay["nx"])
		if bx >= 1.0 and bz >= 1.0 and bx < float(bn - 2) and bz < float(int(bay["nz"]) - 2):
			var H: PackedFloat32Array = bay["H"]
			var b := int(bz) * bn + int(bx)
			var u := bx - floorf(bx)
			return lerpf(lerpf(H[b], H[b + 1], u), lerpf(H[b + bn], H[b + bn + 1], u), bz - floorf(bz)) - _mount_xf.origin.y
	if not _hg.is_empty():
		var fx := (x - HG_X0) / HG_CELL
		var fz := (z - HG_Z0) / HG_CELL
		if fx >= 0.0 and fz >= 0.0 and fx <= float(_hg_n.x - 1) and fz <= float(_hg_n.y - 1):
			var i := mini(int(fx), _hg_n.x - 2)
			var j := mini(int(fz), _hg_n.y - 2)
			var tx := fx - float(i)
			var tz := fz - float(j)
			var k := j * _hg_n.x + i
			return lerpf(lerpf(_hg[k], _hg[k + 1], tx), lerpf(_hg[k + _hg_n.x], _hg[k + _hg_n.x + 1], tx), tz)
	var w := _mount_xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", w.x, w.z)) - _mount_xf.origin.y


## what the town stands on: the ground, or the design's own scree where it lies over it (once built; its houses open in it)
var _land := Callable()
func land_at(x: float, z: float) -> float:
	return float(_land.call(x, z)) if _land.is_valid() else height_at(x, z)


## THE GROUND FOR A WORKER: the design's fit reads the ground some 200,000 times (every vertex of its town, its cliff's ends); on
## a worker it must not touch the region (its level caches are the main thread's), so the ground under the whole design is read
## here first, on the main thread, into a grid it then reads (HG_*: 8 m), HG_BUDGET_MS of it a frame on the camera's approach
const HG_X := Vector2(-784.0, 784.0)
const HG_Z := Vector2(-520.0, 760.0)
const HG_CELL := 8.0
const HG_BUDGET_MS := 4.0
const HG_X0 := HG_X.x
const HG_Z0 := HG_Z.x
var _hg := PackedFloat32Array()
var _hg_n := Vector2i.ZERO
var _hg_part := PackedFloat32Array()


## reads for up to budget_ms (0: all of it); true once the grid is whole
func prefetch_ground(budget_ms := 0.0) -> bool:
	_mount_xf = transform
	if not _hg.is_empty():
		return true
	var n := Vector2i(int((HG_X.y - HG_X.x) / HG_CELL) + 1, int((HG_Z.y - HG_Z.x) / HG_CELL) + 1)
	var t0 := Time.get_ticks_usec()
	for q in range(_hg_part.size(), n.x * n.y):
		var w := transform * Vector3(HG_X0 + float(q % n.x) * HG_CELL, 0.0, HG_Z0 + float(q / n.x) * HG_CELL)
		_hg_part.append(float(region.call("height_at", w.x, w.z)) - transform.origin.y)
		if budget_ms > 0.0 and q % 16 == 15 and Time.get_ticks_usec() - t0 > int(budget_ms * 1000.0):
			return false
	_hg_n = n
	_hg = _hg_part
	_hg_part = PackedFloat32Array()
	return true


## a point of the builder's frame in the scene frame (tests, shots)
func to_scene(p: Vector3) -> Vector3:
	return transform * p


## keep wild forest trees, bushes, undergrowth, and meadow sward off Strongbow's paved lip yard, cliff bay, podium terraces, and line
func _keep_design_rects() -> Array[Rect2]:
	var out: Array[Rect2] = [
		SbSeat.LIP_BOX.grow(16.0),
		Rect2(-SbSeat.BAY_HW - 24.0, SbSeat.BAY_BACK - 24.0, 2.0 * (SbSeat.BAY_HW + 24.0), 110.0),
	]
	for r_v: Variant in (SbSeat.HILL_FOOT.get("flat", []) as Array):
		out.append((r_v as Rect2).grow(28.0))
	return out


func keep_plants(flora: Node) -> void:
	if flora == null or region == null:
		return
	var bins: Dictionary = flora.get("trail_bins") as Dictionary
	var bsz := float(flora.get("TRAIL_BIN")) if flora.get("TRAIL_BIN") != null else 4.0
	var dxf := transform * design_xf()
	var step_d := maxf(2.0, (bsz * 0.65) / maxf(design_k, 0.25))
	for r: Rect2 in _keep_design_rects():
		var nx := maxi(1, ceili(r.size.x / step_d))
		var nz := maxi(1, ceili(r.size.y / step_d))
		for ix in range(nx + 1):
			var ux := r.position.x + r.size.x * float(ix) / float(nx)
			for iz in range(nz + 1):
				var vz := r.position.y + r.size.y * float(iz) / float(nz)
				var sp := dxf * Vector3(ux, 0.0, vz)
				bins[Vector2i(floori(sp.x / bsz), floori(sp.z / bsz))] = true
	for i in range(SbRefit.LINE.size() - 1):
		var a := _page(SbRefit.LINE[i])
		var b := _page(SbRefit.LINE[i + 1])
		var seg_len := a.distance_to(b)
		var ns := maxi(1, ceili(seg_len / 2.5))
		var nrm := (b - a).orthogonal().normalized() if seg_len > 1e-3 else Vector2.RIGHT
		for s in range(ns + 1):
			var mid := a.lerp(b, float(s) / float(ns))
			for off: float in [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]:
				var lp := mid + nrm * off
				var wp := transform * Vector3(lp.x, 0.0, lp.y)
				bins[Vector2i(floori(wp.x / bsz), floori(wp.z / bsz))] = true


func register_grass_keeps(smp: RefCounted) -> void:
	if smp == null or region == null:
		return
	var dxf := transform * design_xf()
	var d_lots: Array = []
	for r: Rect2 in _keep_design_rects():
		var ctr := r.get_center()
		d_lots.append({"x": ctr.x, "z": ctr.y, "w": r.size.x, "d": r.size.y, "ry": 0.0})
	smp.call("register_settlement_paving", dxf, d_lots, [], foot)
	var line_pts: Array = []
	for q: Vector2 in SbRefit.LINE:
		var pq := _page(q)
		line_pts.append([pq.x, pq.y])
	if line_pts.size() >= 2:
		smp.call("register_settlement_paving", transform, [], [{"pts": line_pts, "w": LINE_BENCH.x * 2.0}], foot)


## distance from a world/local camera or walker point to Strongbow's foot (HANDOFF-STRONGBOW-INTERIOR §11.7)
func distance_to(p_global: Vector3) -> float:
	if not is_inside_tree():
		return INF
	return (global_transform * Vector3(0.0, FOOT_Y, 120.0)).distance_to(p_global)


func mount_now() -> void:
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		if _holder != null and not is_inside_tree():
			_holder.add_child(self)
		if inside != null and inside.has_method("attach_to_world"):
			inside.call("attach_to_world", _world_scene())
		_open_hill()
	if not built:
		build_now()
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)
		_sim_now()


func build_now() -> void:
	if built or region == null:
		return
	var t0 := Time.get_ticks_msec()
	prefetch_ground()
	var d := KratorWorld.build(CASE)
	var rep: Dictionary = d.get_meta("report", {})
	if d.get_node_or_null("Buckets") == null or d.get_node("Buckets").get_child_count() == 0:
		push_warning("xa_strongbow_mount: the design's export did not load: %s" % str(rep.get("gaps")))
		d.free()
		return
	d.name = "Design"
	var k := design_k
	var ground := func(x: float, z: float) -> float:
		return (height_at(x * k, z * k + design_z) - float(sb_lip_y)) / k
	var t1 := Time.get_ticks_msec()
	var whole := SbHomes.has_kit()
	report["standins"] = SbHomes.strip(d) if whole else 0
	report["rows"] = SbHuman.rows(d, k)
	# the cliff first: its scree is what the houses nearest it stand on. Where the cliff's end comes down it is deep: no house there
	report["rock"] = SbSeat.fit_rock(d, ground, FACE_FROM / k, FACE_TO / k, ROCK_TINT, SbSeat.HILL_FOOT)
	var land := SbSeat.on_scree(d, ground)
	_land = func(x: float, z: float) -> float:
		return float(sb_lip_y) + float(land.call(x / k, (z - design_z) / k)) * k
	var fits := func(p: Dictionary, q: Dictionary) -> bool:
		var h := SbHuman.plot_ground(p, land)
		return (h.z - h.x) * k < minf(BURY, float(SbHuman.TALL.get(q["key"], 11.0)) * 0.5) and (h.x - SbHuman.plot_ground(p, ground).x) * k < BURY
	report["town"] = SbHuman.town(d, k, fits)
	houses = (report["town"] as Dictionary)["plots"]
	SbHuman.level(houses, land, BURY / k)
	report["stalls"] = SbHuman.stalls(d, k, SbRefit.lobby_rect(k))
	report["doors"] = SbHuman.carve(d, SbRefit.cuts(k) + SbRooms.cuts(k), SbRooms.rounds(k))
	report["cleared"] = SbRefit.clear(d)
	var t1b := Time.get_ticks_msec()
	report["drape"] = SbSeat.drape(d, ground, SbSeat.HILL_FOOT, houses)
	report["blocks"] = SbSeat.seat_blocks(d, land, houses)
	if whole:
		report["scree_cut"] = SbSeat.cut_scree(d, SbHomes.holes(houses, k))
	var t2 := Time.get_ticks_msec()
	d.transform = design_xf()
	arcology = d
	add_child(d)
	report["colliders"] = _collide(d)
	var t3 := Time.get_ticks_msec()
	if whole:
		homes = SbHomes.new()
		homes.name = "Homes"
		add_child(homes)
		homes.call("build", houses, design_xf(), k, false, land_at)
		report["homes"] = homes.get("metrics")
	rooms = SbRooms.new()
	rooms.name = "ArcologyRooms"
	add_child(rooms)
	rooms.call("build", design_xf(), k, homes.get("rooms") if homes != null else null, ["T3"] if use_inside else [])
	report["rooms"] = rooms.get("stats")
	if use_inside:
		inside = SbiMounted.new()
		inside.name = "GrandInterior"
		inside.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, FOOT_Y, 0.0))
		add_child(inside)
		inside.call("configure", k, float(sb_lip_y) - FOOT_Y, design_z, "t3,burned")
		inside.call("build_mounted", _world_scene(), _inside_kept)
		report["inside"] = inside.get("stats")
	var t4 := Time.get_ticks_msec()
	refit = SbRefit.new()
	refit.name = "Refit"
	add_child(refit)
	refit.call("fit", self)
	built = true
	report["mounted"] = int(report["mounted"]) + 1
	report["build_ms"] = Time.get_ticks_msec() - t0
	report["phase_ms"] = {"load": t1 - t0, "people": t1b - t1, "fit": t2 - t1b, "collide": t3 - t2, "homes": t4 - t3, "refit": Time.get_ticks_msec() - t4}
	report["metrics"] = {"items": d.get_node("Items").get_child_count(), "buckets": d.get_node("Buckets").get_child_count(), "scale": snappedf(k, 0.001)}
	(report["metrics"] as Dictionary).merge(refit.get("metrics") as Dictionary, true)
	if is_inside_tree():
		if inside != null and inside.has_method("attach_to_world"):
			inside.call("attach_to_world", _world_scene())
		_open_hill()
		if with_sim:
			if people == null:
				_start_sim()
			else:
				_sim_awake(true)
			_sim_now()
	print("xa_strongbow_mount: Strongbow built at %.0f, %.0f (foot %.0f m, lip %.0f m: %.0f m of face) in %d ms: %s" % [
		foot.x, foot.y, foot_h, lip_h, lip_h - foot_h, int(report["build_ms"]), str(report["metrics"])])


## the walker's colliders: the design's structural buckets (world_stream.gd's own choice), their faces scaled into this frame
## (a scaled body is not the physics engine's to trust)
func _collide(d: Node3D) -> int:
	var body := StaticBody3D.new()
	body.name = "StrongbowColliders"
	var X := design_xf()
	var n := 0
	var rock := SbSeat.rock_of(d)
	for b: Node in d.get_node("Buckets").get_children():
		var mi := b as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or (KratorWorldStream._is_nonstructural_bucket(mi) and not _label(mi).contains("walk fixtures")):
			continue
		var F := mi.mesh.get_faces()
		if F.is_empty():
			continue
		var sh: ConcavePolygonShape3D
		if mi == rock:
			sh = SbSeat.rock_shape(mi, X)
		else:
			for i in F.size():
				F[i] = X * F[i]
			sh = ConcavePolygonShape3D.new()
			sh.backface_collision = true
			sh.set_faces(F)
		var cs := CollisionShape3D.new()
		cs.shape = sh
		cs.name = "Bucket_%s" % mi.name
		body.add_child(cs)
		n += 1
	# the pieces laid as boxes (landings, gangways, bridges, treads, platforms); not rails and ties thinner than a hand
	for m: MultiMeshInstance3D in SbHuman.multis(d):
		var mm := m.multimesh
		if not SbHuman.unit_box(mm):
			continue
		var st := SbHuman.stride(mm)
		var B := mm.buffer
		for r in mm.instance_count:
			var T := SbHuman.get_xf(B, r * st)
			var s := T.basis.get_scale().abs() * design_k
			if T.origin.y < SbSeat.FLOOR - 50.0 or minf(s.x, minf(s.y, s.z)) < 0.12:
				continue
			var bs := BoxShape3D.new()
			bs.size = s
			var c2 := CollisionShape3D.new()
			c2.shape = bs
			c2.name = "%s_%d" % [m.name, r]
			c2.transform = Transform3D(T.basis.orthonormalized(), X * T.origin)
			body.add_child(c2)
			n += 1
	add_child(body)
	return n


static func _label(mi: MeshInstance3D) -> String:
	return str((mi.get_meta("krator", {}) as Dictionary).get("label", ""))


## the houses' plots handed to the region: no hill drawn or grown on in them (main thread, once built and in the tree)
func _open_hill() -> void:
	var m: Dictionary = homes.get("mask") if homes != null else {}
	if m.is_empty():
		region.call("set_house_mask", {})
		return
	var o := Vector2(roundf(transform.origin.x), roundf(transform.origin.z))
	var ax := Vector2(transform.basis.x.x, transform.basis.x.z)
	var az := Vector2(transform.basis.z.x, transform.basis.z.z)
	var off := Vector2(transform.origin.x, transform.origin.z) - o
	m = m.duplicate()
	m.merge({"o": o, "ax": ax, "az": az, "x0": float(m["x0"]) + off.dot(ax), "z0": float(m["z0"]) + off.dot(az)}, true)
	region.call("set_house_mask", m)


## a point (world) in the plot of a house in the hillside: its rooms, and the yard before its door
func room_at(p: Vector3) -> bool:
	if not built or homes == null or not is_inside_tree():
		return false
	var q := get_parent_node_3d().to_local(p)
	return float(region.call("house_sd", q.x, q.z)) < 0.0


## the walker let through the ground's collider while in such a plot (the house's own floor, walls and yard hold it), the hill solid
## again as it leaves. Each physics step, before the walker's own: the ground's body is remade as the walker goes
var _through: Array = []


func let_through(w: PhysicsBody3D) -> void:
	if _through.is_empty() and not built:
		return
	var want := []
	if room_at(w.global_position):
		for n: String in ["_col_body", "_col_next"]:
			if region.get(n) != null:
				want.append(region.get(n))
	for b: Variant in _through:
		if is_instance_valid(b) and not want.has(b):
			w.remove_collision_exception_with(b)
	for b: Node in want:
		w.add_collision_exception_with(b)
	_through = want


## the caravan, for a host that steps it itself (tests/xa_theodiga_phys_probe.gd)
func step_caravan_trains(dt: float) -> void:
	if refit != null:
		refit.call("step_caravan_trains", dt)


var _world_ref: Node = null


func _world_scene() -> Node:
	var n: Node = get_parent()
	while n != null and not n.has_method("jump_to"):
		n = n.get_parent()
	if n != null:
		_world_ref = n
	return _world_ref


func drop() -> void:
	if not built:
		return
	if _dress >= 0:
		KWorkers.join(_dress)
		_dress = -1
	if _sim_task >= 0:
		KWorkers.join(_sim_task)
		_sim_task = -1
	_sim_steps.clear()
	_sim_new = null
	_sim_awake(false)
	if inside != null and is_instance_valid(inside):
		_inside_kept = inside.call("unmount_state")
	for c in get_children():
		if c == people:
			continue
		c.queue_free()
	arcology = null
	refit = null
	homes = null
	rooms = null
	inside = null
	built = false
	region.call("set_house_mask", {})
	report["dropped"] = int(report["dropped"]) + 1


## each frame (xanadu_open): within mount_r the build starts on a worker, the host out of the tree while it runs (every node it
## makes is made out of the tree), back under the anchor when done; past drop_r it is dropped. One build at a time
var _task := -1
var _holder: Node3D = null


func update(cam_global: Vector3) -> void:
	if region == null:
		return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_holder.add_child(self)
		if inside != null and inside.has_method("attach_to_world"):
			inside.call("attach_to_world", _world_scene())
		_open_hill()
		if with_sim:
			if people == null:
				_start_sim()
			else:
				_sim_awake(true)
		print("xa_strongbow_mount: Strongbow mounted (built on a worker in %d ms)" % int(report.get("build_ms", 0)))
		return
	if _sim_task >= 0:
		if KWorkers.pump(_sim_task):
			KWorkers.join(_sim_task)
			_sim_task = -1
		return
	if built and not _sim_steps.is_empty():
		_run_sim_steps(1)
		return
	if not is_inside_tree():
		return
	var d := (global_transform * Vector3(0.0, FOOT_Y, 0.0)).distance_to(cam_global)
	if not built and d < mount_r:
		if not prefetch_ground(HG_BUDGET_MS):
			return
		_world_ref = _world_scene()
		_holder = get_parent()
		_holder.remove_child(self)
		KratorWorld.hold_parts()
		_task = KWorkers.track(WorkerThreadPool.add_task(build_now, false, "strongbow"), "strongbow")
	elif built and d > drop_r:
		drop()


func _start_sim() -> void:
	if homes == null or (homes.get("lots") as Array).is_empty():
		return
	people = Node3D.new()
	people.name = "StrongbowPeople"
	add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "StrongbowSimCrowd"
		cr.set("mode", "strongbow")
		cr.set("ground_fn", Callable(self, "land_at"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = PlacedStrongbowSim.new()
	_sim_new.name = "StrongbowSim"
	_sim_new.set("budget_ms", PlacedStrongbowSim.TICK_MS)
	var day := 30.0
	var hour := 9.5
	var host := get_parent()
	while host != null and not ("sky" in host and host.get("sky") != null):
		host = host.get_parent()
	if host != null:
		day = float((host.get("sky") as Object).get("day"))
		hour = float((host.get("sky") as Object).get("hour"))
		if host.has_method("open_nearest_town_trade") and _sim_new.has_signal("trade_requested"):
			var h_ref := host
			var s_ref := _sim_new
			_sim_new.connect("trade_requested", func(_pid: String) -> void: h_ref.call("open_nearest_town_trade", s_ref))
	var a: Array = PlacedStrongbowSim.adapt_from_mount(self)
	var on_worker: Array = []
	for st: Array in _sim_new.call("setup_steps", a[0], a[1], day, hour, cr):
		if SIM_ON_WORKER.has(str(st[0])):
			on_worker.append(st)
			continue
		if str(st[0]) == "caravans":
			_sim_steps.append(func() -> void: people.add_child(_sim_new))
		_sim_steps.append(_sim_new.call.bind("run_step", st))
	_sim_steps.append(func() -> void:
		if cr != null:
			people.add_child(cr)
		crowd = cr
		sim = _sim_new
		_sim_new = null
		_tell_floors())
	_mount_xf = transform
	_sim_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "strongbow city people"), "strongbow city people")
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowd.prewarm.bind(_sim_new.call("pool_specs")), false, "strongbow city clothes"), "strongbow city clothes")


func _sim_worker(sm: Node3D, steps: Array) -> void:
	for st: Array in steps:
		sm.call("run_step", st)


func _run_sim_steps(n: int) -> void:
	for _k in range(mini(n, _sim_steps.size())):
		if _sim_steps.size() == 1 and _dress >= 0:
			return
		var t := Time.get_ticks_usec()
		(_sim_steps.pop_front() as Callable).call()
		report["sim_step_ms_max"] = maxf(float(report.get("sim_step_ms_max", 0.0)), (Time.get_ticks_usec() - t) / 1000.0)
	if sim != null and _sim_steps.is_empty():
		report["sim"] = sim.call("city_report")


func _sim_now() -> void:
	if _dress >= 0:
		KWorkers.join(_dress)
		_dress = -1
	if _sim_task >= 0:
		KWorkers.join(_sim_task)
		_sim_task = -1
	_run_sim_steps(_sim_steps.size())


func _tell_floors() -> void:
	if sim == null or not built:
		return
	var out := {}
	for b: Node in find_children("*", "CollisionObject3D", true, false):
		if people != null and people.is_ancestor_of(b):
			out[(b as CollisionObject3D).get_rid()] = true
		elif not FLOORS.has(str(b.name)):
			out[(b as CollisionObject3D).get_rid()] = true
	sim.set("not_floor", out)


func _sim_awake(on: bool) -> void:
	if people == null:
		return
	if on:
		_tell_floors()
	people.visible = on
	people.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _sim_task < 0 and built and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or not built or not is_instance_valid(sim) or people == null or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam)

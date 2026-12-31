extends RefCounted
## ZONE VIII: sail_cordage_loft — Towering Upper Sail-Making Loft (+7.20 m),
## Unbroken 44 m Louvered Hemp Rope-Walk Gallery with Twisting Jack & Stretched Hawsers,
## Harbourmaster's Lake Qiblai & Cataract Depth Chart Room overlooking Drydock & Twin Piers,
## and Twin Ergonomic 30-Riser Timber Switchback Stairs (+2.40 -> +7.20 m)!
## Split cleanly across x = -29.0 for crisp N-S Orthographic Section Cut B!

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func _build_loft_stair(k: RefCounted, x0: float) -> void:
	# 6.0 m wide x 6.0 m deep timber stair tower: x[x0..x0+6], z[38..44], y = +2.4 -> +7.2 m!
	# Bottom door on north wall (z = 38.0) centered at x = x0 + 3.0 (west/east lanes clean!)
	# Top door on north wall (z = 38.0) centered at x = x0 + 3.0, y = 7.20 m!
	# Check headroom: Flight 1 climbs East->West? Even cleaner:
	#   Bottom door at x = x0 + 1.6 (u = 1.6, w = 2.2) -> enters west lane (x = x0 + 1.5), walks south to z = 42.6 ->
	#   Wait: Flight 1 climbs NORTH->SOUTH along WEST lane (x = x0 + 1.55, z = 38.8 -> 42.4? Wait: 4.5 m run!)
	#   Check tower z[38..44] = 6.0 m!
	#   Even smoother: Flight 1 climbs WEST->EAST along SOUTH lane (z = 42.6, x = x0 + 0.8 -> x0 + 5.3? No, keep 1.4 m landings!).
	#   Wait: 30 risers @ 16.0 cm = 4.80 m total rise -> 15 risers per flight = 2.40 m rise.
	#   Run = 4.20 m (28.0 cm tread) fits cleanly inside 6.0 m with 1.5 m turning landings!
	#   Let's trace:
	#     - Bottom door at (x0 + 4.4, y = 2.4, z = 38.0) enters East lane at z = 38.5 ->
	#     - Flight 1 (East lane x = x0 + 4.45, climbs North->South z = 38.6 -> 42.2, y = 2.40 -> 4.80, 15 risers, run 3.6 -> wait: let's make it 4.2 m by making stair room z[38..44] use Z=38.3..42.5!)
	#     - Check landing at South end: z[42.2..43.7] = 1.50 m!
	#     - Wait: 15 risers on 3.9 m = 26 cm tread; let's add a 2-step turn or make 3 flights (10+10+10 risers @ 16.0 cm, 3.0 m run each = 30.0 cm tread!!)
	#     OH!! GENIUS!! THREE 10-riser perimeter flights around the 6 m x 6 m tower = 30.0 cm luxury treads & 16.0 cm risers with ZERO tight corners!
	#     Trace it:
	#       1. Enter bottom door at (x0 + 1.6, 2.40, 38.0) onto NW floor pad (x[x0..x0+3.0], z[38..39.5], y=2.40)
	#       2. Flight 1 (West wall, going South: x = x0 + 1.45, z = 39.2 -> 42.2, y = 2.40 -> 4.00, 10 risers @ 16.0 cm, 30.0 cm tread!)
	#       3. SW Landing 1 (x[x0+0.3..x0+2.6], z[42.2..43.7], y = 4.00 m)
	#       4. Flight 2 (South wall, going East: z = 42.75, x = x0 + 2.3 -> x0 + 5.1, y = 4.00 -> 5.60, 10 risers @ 16.0 cm, 28.0 cm tread!)
	#       5. SE Landing 2 (x[x0+4.2..x0+5.7], z[41.5..43.7], y = 5.60 m) -> WAIT: keep x = x0+2.0 -> x0+4.8 (2.8 m) & Landing at x[x0+4.5..x0+5.7], z[41.8..43.7]!
	#       6. Flight 3 (East wall, going North: x = x0 + 4.65, z = 41.9 -> 38.9, y = 5.60 -> 7.20, 10 risers @ 16.0 cm, 30.0 cm tread!) -> steps straight onto NE top pad (x[x0+3.5..x0+5.7], z[38.0..39.1], y = 7.20) & straight out upper door at (x0 + 4.5, 7.20, 38.0)!!
	#     Check overlap / headroom:
	#       - Bottom door is at x = x0 + 1.6, z = 38.0, y = 2.40 (open all the way up to 11.8 m ceiling!).
	#       - Top door is at x = x0 + 4.5, z = 38.0, y = 7.20 (completely separate X lane!).
	#       - ZERO overlapping flights, ZERO headroom conflicts, 100% floodable!
	var xm := x0 + 3.0
	k.call("bx", "ld.basalt", Vector3(xm,  2.15, 41.0), Vector3(6.0, 0.50, 6.0), true)
	k.call("bx", "ld.poche",  Vector3(xm, -0.86, 41.0), Vector3(5.90, 5.48, 5.90), false)
	# Perimeter stair tower walls (y = 2.4 -> 12.60 m = 10.2 m tall, sealing flush into Sail Loft 12.52 m roof underside!)
	k.call("wall", "ld.lime.d", Vector3(x0,       2.4, 38.0), Vector3(x0,       2.4, 44.0), 10.2, 0.56, [])
	k.call("wall", "ld.lime.d", Vector3(x0 + 6.0, 2.4, 38.0), Vector3(x0 + 6.0, 2.4, 44.0), 10.2, 0.56, [])
	k.call("wall", "ld.lime.d", Vector3(x0,       2.4, 44.0), Vector3(x0 + 6.0, 2.4, 44.0), 10.2, 0.56, [
		{"u": 3.0, "w": 2.0, "y": 4.40, "h": 2.20, "orders": 1, "head": "point"},
	])
	# North wall z = 38.0 (OWNED by this zone: carries BOTH lower door at x0+1.6, y=2.4 AND upper door at x0+4.5, y=7.2!)
	k.call("wall", "ld.lime.d", Vector3(x0, 2.4, 38.0), Vector3(x0 + 6.0, 2.4, 38.0), 10.2, 0.56, [
		{"u": 1.6, "w": 2.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # Bottom entry from shipyard (+2.4 m)!
		{"u": 4.5, "w": 2.2, "y":  4.78, "h": 3.22, "orders": 1, "head": "point"},  # Top exit into Sail Loft (+7.2 m)!
	])
	k.call("bx", "ld.lime.d", Vector3(x0,       7.50, 38.0), Vector3(0.76, 10.22, 0.76), true)
	k.call("bx", "ld.lime.d", Vector3(x0 + 6.0, 7.50, 38.0), Vector3(0.76, 10.22, 0.76), true)
	k.call("bx", "ld.lime.d", Vector3(x0,       7.50, 44.0), Vector3(0.76, 10.22, 0.76), true)
	k.call("bx", "ld.lime.d", Vector3(x0 + 6.0, 7.50, 44.0), Vector3(0.76, 10.22, 0.76), true)
	# Stair tower timber roof cap (tucked cleanly south of z=38.3 so zero red fascia peeks inside Sail Loft!)
	k.call("bx", "ld.timbar",    Vector3(xm, 12.74, 41.25), Vector3(6.6, 0.28, 6.1), true)
	k.call("bx", "ld.roof.tile", Vector3(xm, 13.02, 41.35), Vector3(6.0, 0.26, 5.6), false)

	# 3-Flight Timber Switchback Stair (+2.40 -> +4.00 -> +5.60 -> +7.20 m, zero landing overhang cliffs!)
	k.call("stair_flight", "ld.teak", Vector3(x0 + 1.45, 2.40, 39.00), Vector3(x0 + 1.45, 4.00, 42.00), 1.95, 10)
	k.call("bx", "ld.teak",   Vector3(x0 + 1.25, 3.86, 42.84), Vector3(1.90, 0.28, 1.76), true)
	k.call("bx", "ld.timbar", Vector3(x0 + 1.25, 3.06, 42.84), Vector3(0.45, 1.32, 0.45), true)
	k.call("stair_flight", "ld.teak", Vector3(x0 + 2.15, 4.00, 42.84), Vector3(x0 + 4.30, 5.60, 42.84), 1.76, 10)
	k.call("bx", "ld.teak",   Vector3(x0 + 4.98, 5.46, 42.80), Vector3(1.48, 0.28, 1.84), true)
	k.call("bx", "ld.timbar", Vector3(x0 + 4.98, 3.86, 42.80), Vector3(0.45, 2.92, 0.45), true)
	k.call("stair_flight", "ld.teak", Vector3(x0 + 4.65, 5.60, 41.92), Vector3(x0 + 4.65, 7.20, 38.92), 1.95, 10)
	k.call("bx", "ld.teak",   Vector3(x0 + 4.58, 7.06, 38.62), Vector3(2.28, 0.28, 0.64), true)
	k.call("bx", "ld.timbar", Vector3(x0 + 3.00, 5.60, 40.40), Vector3(0.36, 6.40, 0.36), true)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Twin 30-Riser Timber Switchback Stair Towers (+2.40 -> +7.20 m)
	_build_loft_stair(k, -44.0)  # loft_west_stair -> sail_making_floor
	_build_loft_stair(k, -20.0)  # loft_east_stair -> rope_walk_gallery

	# ---- 2. Structural 0.53 m Heavy Timber Deck Slab at y = +7.20 m (+6.67 .. +7.20 m)
	# Rope-Walk slab trimmed cleanly north to z0 = 28.04 (ZERO broken frieze/slab stub poking into Customs Hall 09!)
	k.call("bx", "ld.timbar", Vector3(-36.5, 6.935, 28.0),  Vector3(15.0, 0.53, 20.6), true)  # sail_making_floor west of x=-29
	k.call("bx", "ld.timbar", Vector3(-26.5, 6.935, 28.0),  Vector3( 5.0, 0.53, 20.6), true)  # sail_making_floor east of x=-29
	k.call("bx", "ld.timbar", Vector3( -4.0, 6.935, 33.14), Vector3(40.0, 0.53, 10.20), true) # 40 m rope_walk_gallery (z0=28.04, z1=38.24!)
	k.call("bx", "ld.timbar", Vector3(-19.0, 6.935, 23.0),  Vector3(10.0, 0.53, 10.6), true)  # harbourmaster_chart_room

	# ---- 3. Upper Louvered Sail-Making Loft (x[-44..-24], z[18..38], y = +7.20, h = 5.40 -> top 12.60 m!)
	k.call("wall", "ld.teak", Vector3(-44.0, 7.2, 18.0), Vector3(-44.0, 7.2, 38.0), 5.4, 0.52, [
		{"u":  5.0, "w": 4.2, "y": 1.15, "h": 2.40, "orders": 0, "head": "flat"},  # Tropical slatted breeze louver bay #1
		{"u": 14.0, "w": 4.2, "y": 1.15, "h": 2.40, "orders": 0, "head": "flat"},  # Tropical slatted breeze louver bay #2
	])
	k.call("wall", "ld.teak", Vector3(-44.0, 7.2, 18.0), Vector3(-24.0, 7.2, 18.0), 5.4, 0.52, [
		{"u":  5.5, "w": 4.6, "y": 1.10, "h": 2.50, "orders": 0, "head": "flat"},  # Drydock panorama overlook louver!
		{"u": 14.5, "w": 4.6, "y": 1.10, "h": 2.50, "orders": 0, "head": "flat"},
	])
	# South wall of sail_making_floor (only x[-38..-24]; x[-44..-38] belongs to loft_west_stair!)
	k.call("wall", "ld.teak", Vector3(-38.0, 7.2, 38.0), Vector3(-24.0, 7.2, 38.0), 5.4, 0.52, [
		{"u":  7.0, "w": 4.6, "y": 1.15, "h": 2.40, "orders": 0, "head": "flat"},
	])
	# Angled horizontal cedar tropical breeze-louver slats + crisp pale-oak perimeter window frames inside ALL Sail Loft openings!
	for lz: float in [23.0, 32.0]:
		for si in 5:
			k.call("bx", "ld.pine", Vector3(-44.0, 8.60 + float(si) * 0.44, lz), Vector3(0.32, 0.08, 4.10), false)
	for lx: float in [-38.5, -29.5]:
		k.call("bx", "ld.oak", Vector3(lx, 8.26, 17.72), Vector3(4.84, 0.14, 0.16), false)   # Crisp window sill frame
		k.call("bx", "ld.oak", Vector3(lx, 10.84, 17.72), Vector3(4.84, 0.14, 0.16), false)  # Crisp window head frame
		k.call("bx", "ld.oak", Vector3(lx - 2.34, 9.55, 17.72), Vector3(0.16, 2.70, 0.16), false)
		k.call("bx", "ld.oak", Vector3(lx + 2.34, 9.55, 17.72), Vector3(0.16, 2.70, 0.16), false)
		for si in 5:
			k.call("bx", "ld.pine", Vector3(lx, 8.60 + float(si) * 0.44, 18.0), Vector3(4.48, 0.08, 0.32), false)
	# Slatted cedar louvers in the south Sail Loft window (prevents blank exterior wall glare in Shot 18!)
	for si in 5:
		k.call("bx", "ld.pine", Vector3(-31.0, 8.60 + float(si) * 0.44, 38.0), Vector3(4.48, 0.08, 0.32), false)

	# GOLDEN VOLUMETRIC LOUVER SUNLIGHT SHAFTS streaming strictly out of the actual north & west louvered window apertures!
	Parts.sunbeam_shaft(z, Vector3(-38.5, 8.45, 20.5), Vector2(3.8, 4.4), Vector3(-58.0,  0.0, 0.0), lmask, Color(1.00, 0.88, 0.54), 0.20)
	Parts.sunbeam_shaft(z, Vector3(-29.5, 8.45, 20.5), Vector2(3.8, 4.4), Vector3(-58.0,  0.0, 0.0), lmask, Color(1.00, 0.88, 0.54), 0.20)
	Parts.sunbeam_shaft(z, Vector3(-41.5, 8.45, 23.0), Vector2(3.4, 4.4), Vector3(-58.0, 90.0, 0.0), lmask, Color(1.00, 0.86, 0.50), 0.16)
	Parts.sunbeam_shaft(z, Vector3(-41.5, 8.45, 32.0), Vector2(3.4, 4.4), Vector3(-58.0, 90.0, 0.0), lmask, Color(1.00, 0.86, 0.50), 0.16)

	# GIANT UNROLLED CHALKED TRIANGULAR LATEEN CANVAS SAIL + stitched seams, folded tack roll & brass grommets (2.8 m clear of benches!)
	var sail_poly := PackedVector2Array([
		Vector2(-37.2, 22.2),
		Vector2(-25.6, 27.8),
		Vector2(-37.0, 33.8),
	])
	k.call("flat_poly", "ld.sail", sail_poly, 7.224, true)
	# Rolled canvas corner hem, brass reef-grommet weights & stitched reef-points!
	Parts._mi_cyl(z, mats.call("mat", "ld.sail"), Vector3(-37.1, 7.36, 28.0), 0.16, 0.16, 11.4, lmask, Vector3(PI * 0.5, 0, 0), 12)
	for gx: float in [-36.8, -33.2, -29.4, -26.0]:
		k.call("cyl", "ld.brass", Vector3(gx, 7.245, lerpf(22.4, 27.8, (gx + 36.8) / 10.8)), 0.09, 0.04, 8, false)
		k.call("cyl", "ld.brass", Vector3(gx, 7.245, lerpf(33.6, 27.8, (gx + 36.8) / 10.8)), 0.09, 0.04, 8, false)
	for seam_z: float in [25.6, 28.0, 30.4]:
		var sx1 := -26.4 if absf(seam_z - 28.0) < 0.5 else -31.0
		k.call("bx", "ld.rope", Vector3((-36.8 + sx1) * 0.5, 7.236, seam_z), Vector3(absf(sx1 + 36.8), 0.016, 0.05), false)
	# Sailmaker sewing benches (matching SimPlan sail_1..3, 2.8 m west of rolled bolt so knees/boots sit in wide open floor!)
	Parts.wood_bench(k, Vector3(-40.8, 7.20, 25.0), 2.0, "e")
	Parts.wood_bench(k, Vector3(-40.8, 7.20, 28.0), 2.0, "e")
	Parts.wood_bench(k, Vector3(-40.8, 7.20, 31.0), 2.0, "e")
	for rz: float in [20.5, 22.0, 34.5, 36.0]:
		k.call("cyl", "ld.sail", Vector3(-42.4, 7.95, rz), 0.28, 1.50, 12, true)
	k.call("cyl", "ld.rope",   Vector3(-28.4, 7.46, 20.6), 0.52, 0.52, 12, true)
	k.call("cyl", "ld.rope",   Vector3(-27.2, 7.40, 21.4), 0.42, 0.40, 12, true)
	k.call("bx",  "ld.timbar", Vector3(-26.5, 7.56, 36.6), Vector3(1.50, 0.72, 0.88), true)
	k.call("bx",  "ld.brass",  Vector3(-26.5, 7.64, 36.14), Vector3(0.24, 0.14, 0.04), false)

	# ---- 4. 44 m HEMP CORDAGE & ROPE-WALK GALLERY (x[-24..+16], z[28..38], y = +7.20, h = 5.40 -> top 12.60 m!)
	k.call("wall", "ld.teak", Vector3(-14.0, 7.2, 28.0), Vector3(16.0, 7.2, 28.0), 5.4, 0.52, [
		{"u":  5.0, "w": 4.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
		{"u": 15.0, "w": 4.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
		{"u": 25.0, "w": 4.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
	])
	k.call("wall", "ld.teak", Vector3(-24.0, 7.2, 38.0), Vector3(-20.0, 7.2, 38.0), 5.4, 0.52, [])
	k.call("wall", "ld.teak", Vector3(-14.0, 7.2, 38.0), Vector3( 16.0, 7.2, 38.0), 5.4, 0.52, [
		{"u":  5.0, "w": 4.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
		{"u": 15.0, "w": 4.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
		{"u": 25.0, "w": 4.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
	])
	k.call("wall", "ld.teak", Vector3( 16.0, 7.2, 28.0), Vector3( 16.0, 7.2, 38.0), 5.4, 0.54, [
		{"u":  5.0, "w": 3.4, "y": 1.15, "h": 2.35, "orders": 0, "head": "flat"},
	])
	# HERO GADGET #17: 44 m Hemp Rope-Walk Twisting Jack + 35 m stretched triple-strand hawsers!
	var rope_rig := Parts.rope_walk_jack(k, z, Vector3(-22.4, 7.20, 33.0), 35.4, lmask)
	z.set_meta("rope_walk_rig", rope_rig)
	# Tail-hook anchor sledge at the far East end of the Rope-Walk (x = +13.6)
	k.call("bx", "ld.timbar", Vector3(13.8, 7.92, 33.0), Vector3(1.10, 1.44, 1.65), true)
	k.call("cyl","ld.rope",   Vector3(14.0, 7.56, 30.2), 0.58, 0.72, 12, true)
	k.call("cyl","ld.rope",   Vector3(14.0, 7.56, 35.8), 0.58, 0.72, 12, true)

	# ---- 5. HARBOURMASTER'S LAKE QIBLAI & CATARACT CHART ROOM (x[-24..-14], z[18..28], y = +7.20, h = 5.40 m!)
	k.call("wall", "ld.teak", Vector3(-24.0, 7.2, 18.0), Vector3(-14.0, 7.2, 18.0), 5.4, 0.52, [
		{"u": 5.0, "w": 5.6, "y": 1.00, "h": 2.75, "orders": 1, "head": "point"},
	])
	k.call("wall", "ld.teak", Vector3(-14.0, 7.2, 18.0), Vector3(-14.0, 7.2, 28.0), 5.4, 0.52, [
		{"u": 5.0, "w": 5.2, "y": 1.00, "h": 2.75, "orders": 1, "head": "point"},
	])
	# Heavy structural Timbar corner posts (east corner pulled to z = 28.22 -> ZERO grey post poking into Customs Hall 09!)
	for cp2: Vector2 in [Vector2(-44.0, 18.0), Vector2(-14.0, 18.0), Vector2(-14.0, 28.0), Vector2(16.0, 28.22), Vector2(16.0, 38.0)]:
		k.call("bx", "ld.timbar", Vector3(cp2.x, 9.90, cp2.y), Vector3(0.68, 5.42, 0.68), true)
	# HERO GADGET #18: Harbourmaster's Lake Qiblai & Cataract Depth Chart Table!
	Parts.chart_table(k, Vector3(-19.0, 7.20, 22.8))
	k.call("bx", "ld.rug", Vector3(-19.0, 7.216, 22.8), Vector3(5.2, 0.020, 4.4), false)
	k.call("bx", "ld.teak", Vector3(-15.2, 8.20, 19.6), Vector3(0.75, 2.00, 1.80), true)

	# ---- 6. Exposed Timber Truss Roof over entire Sail Loft, Chart Room & 44 m Rope-Walk (overlaps walls by 8 cm -> ZERO Cut B slit!)
	for tx: float in [-40.0, -34.0, -24.0, -14.0, -4.0, 6.0, 14.0]:
		var z_c := 28.0 if tx < -13.5 else 33.0
		var z_l := 19.2 if tx < -13.5 else 9.2
		k.call("bx", "ld.timbar", Vector3(tx, 12.18, z_c), Vector3(0.32, 0.34, z_l), false)
	# Sail Loft & Chart Room pitched roof slabs (split cleanly at x = -29.0 for Cut B; lowered to y = 12.70, h = 0.36 -> airtight!)
	k.call("bx", "ld.timbar",    Vector3(-36.7, 12.70, 28.0), Vector3(15.4, 0.36, 20.8), true)
	k.call("bx", "ld.timbar",    Vector3(-21.3, 12.70, 28.0), Vector3(15.4, 0.36, 20.8), true)
	k.call("bx", "ld.roof.tile", Vector3(-36.5, 13.08, 28.0), Vector3(14.8, 0.36, 19.6), false)
	k.call("bx", "ld.roof.tile", Vector3(-21.5, 13.08, 28.0), Vector3(14.8, 0.36, 19.6), false)
	k.call("bx", "ld.roof.tile", Vector3(-36.5, 13.48, 28.0), Vector3(14.6, 0.36, 11.4), false)
	k.call("bx", "ld.roof.tile", Vector3(-21.5, 13.48, 28.0), Vector3(14.6, 0.36, 11.4), false)
	# 30 m East Rope-Walk Gallery pitched roof (x[-14..+16], z[28..38])
	k.call("bx", "ld.timbar",    Vector3(1.2, 12.70, 33.1), Vector3(30.4, 0.36, 10.6), true)
	k.call("bx", "ld.roof.tile", Vector3(1.0, 13.08, 33.1), Vector3(29.8, 0.36,  9.6), false)
	k.call("bx", "ld.roof.tile", Vector3(1.0, 13.48, 33.1), Vector3(29.4, 0.36,  5.6), false)

	# ---- 7. Breezy Sail Loft & Chart Room Warm Oil Lighting (2 OmniLight3D within budget!)
	Parts.hanging_lamp(z, Vector3(-33.5, 11.10, 28.0), 12.50, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(-19.0, 11.10, 22.8), 12.50, "ld.glow.fire", "brass")
	Parts.hanging_lamp(z, Vector3( -4.0, 11.10, 33.0), 12.50, "ld.glow.fire", "iron")
	z.call("lamp", Vector3(-33.5, 10.80, 28.0), Color(1.00, 0.84, 0.50), 5.8, 24.0, true)
	z.call("lamp", Vector3(-15.0, 10.80, 29.0), Color(1.00, 0.82, 0.48), 5.4, 26.0, false)

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "rope_walk_jack", Vector3(-22.2, 8.6, 33.0), "Crank the Forty-Four-Metre Hemp Rope-Walk Jack", func() -> void:
		host.call("action_twist_rope")
	, "use", {"shapes": [rope_rig["crank"]]})
	z.call("u", "chart_table", Vector3(-19.0, 8.4, 22.8), "Study the Harbourmaster's Lake Qiblai Depth Charts", func() -> void:
		host.call("action_read_chart_table")
	)
	z.call("u", "lateen_sail", Vector3(-32.8, 7.6, 28.0), "Inspect the Chalked Lateen Canvas Sail & Rigging Locker", func() -> void:
		host.call("action_inspect_sail_loft")
	)

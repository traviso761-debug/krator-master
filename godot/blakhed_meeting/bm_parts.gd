extends RefCounted
## BLAKHED MEETING GROUNDS ARCHITECTURAL & STORYTELLING ASSEMBLIES (2027-01-02).
## Citadel & Black Ninth craft bar:
##   - Strict Zero-English-in-3D: all monoliths, walls, banners & tablets carry bold 3D
##     non-literate Fellgang pictograms & notched tally marks (crossed-blade-over-peace-ring,
##     coiled-hawser-on-peg, ice-saw-over-notched-slat, raised-palms ring, 5-notch shepherds' score).
##   - Solid collided structural geometry (zero hollow uncollided lathes tripping LookAudit).
##   - ZERO flame geometry inside the Dugout Ice-House (cold-blue lanternlobelia lamps only!).
##   - Rim herd beasts remain explicitly unnamed (cobs/ponies & 2.4 m Dalab pack-lizards sculpted).

## Helper: create a solid Node3D highlight proxy shape or mesh group for crisp [Alt] outlines.
static func hl_box(parent: Node3D, pos: Vector3, size: Vector3, lmask: int, mat: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(maxf(0.12, size.x - 0.08), maxf(0.12, size.y - 0.08), maxf(0.12, size.z - 0.08))
	mi.mesh = bm
	mi.position = pos + Vector3(0.0, 0.05, 0.0)
	mi.layers = lmask
	if mat != null:
		mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


## Bold 3D carved/painted Fellgang Pictogram: Crossed-Blade-over-Peace-Ring (ZERO English!).
## normal_dir points outward from the stone face (+Z, -Z, +X, or -X).
static func pictogram_truce_ring(k: RefCounted, center: Vector3, normal_dir: Vector3, scale_f := 1.0) -> void:
	var n := normal_dir.normalized()
	var right := Vector3.UP.cross(n).normalized()
	if right.length() < 0.1:
		right = Vector3.RIGHT
	var base := center + n * 0.04
	# White-lime peace circle (12-segment raised ring)
	var r := 0.24 * scale_f
	for i in 12:
		var a0 := float(i) * TAU / 12.0
		var a1 := float(i + 1) * TAU / 12.0
		var p0 := base + right * (cos(a0) * r) + Vector3.UP * (sin(a0) * r)
		var p1 := base + right * (cos(a1) * r) + Vector3.UP * (sin(a1) * r)
		k.call("rod", "bm.lime.white", p0, p1, 0.026 * scale_f, 0.026 * scale_f, 6, true)
	# Crossed blades above the peace ring (bound by ochre peace cord at the crossing!)
	var top := base + Vector3.UP * (0.34 * scale_f) + n * 0.02
	k.call("rod", "bm.bolt", top - right * (0.22 * scale_f) - Vector3.UP * (0.16 * scale_f), top + right * (0.22 * scale_f) + Vector3.UP * (0.16 * scale_f), 0.022 * scale_f, 0.016 * scale_f, 6, true)
	k.call("rod", "bm.bolt", top + right * (0.22 * scale_f) - Vector3.UP * (0.16 * scale_f), top - right * (0.22 * scale_f) + Vector3.UP * (0.16 * scale_f), 0.022 * scale_f, 0.016 * scale_f, 6, true)
	# Ochre hemp binding knot over the crossing
	k.call("bx", "bm.lime.ochre", top + n * 0.02, Vector3(0.11, 0.11, 0.11) * scale_f, false)


## Bold 3D Pictogram Header: Coiled-Hawser-on-Peg (Fowlers' West Wall — ZERO English!).
static func pictogram_fowler_coil(k: RefCounted, center: Vector3, normal_dir: Vector3, scale_f := 1.0) -> void:
	var n := normal_dir.normalized()
	var right := Vector3.UP.cross(n).normalized()
	var base := center + n * 0.05
	# Dark riveted plate backing
	var sz := Vector3(0.10, 0.96, 2.20) * scale_f if absf(n.x) > 0.5 else Vector3(2.20, 0.96, 0.10) * scale_f
	k.call("bx", "bm.rail.steel", center, sz, false)
	# White-lime border bars
	var bar_sz := Vector3(0.12, 0.08, 2.12) * scale_f if absf(n.x) > 0.5 else Vector3(2.12, 0.08, 0.12) * scale_f
	k.call("bx", "bm.lime.white", center + Vector3.UP * (0.42 * scale_f), bar_sz, false)
	k.call("bx", "bm.lime.white", center - Vector3.UP * (0.42 * scale_f), bar_sz, false)
	# Coiled rope spiral rings + central iron peg + 5 ochre vote-notches flanking each side
	for ri in 2:
		var r := (0.26 - float(ri) * 0.09) * scale_f
		for i in 12:
			var a0 := float(i) * TAU / 12.0
			var a1 := float(i + 1) * TAU / 12.0
			var p0 := base + right * (cos(a0) * r) + Vector3.UP * (sin(a0) * r)
			var p1 := base + right * (cos(a1) * r) + Vector3.UP * (sin(a1) * r)
			k.call("rod", "bm.hemp" if ri == 0 else "bm.lime.ochre", p0, p1, 0.030 * scale_f, 0.030 * scale_f, 6, true)
	k.call("rod", "bm.bolt", base, base + n * (0.22 * scale_f), 0.045 * scale_f, 0.032 * scale_f, 8, true)
	for side: float in [-1.0, 1.0]:
		for ni in 4:
			var p := base + right * (side * (0.46 + float(ni) * 0.12) * scale_f)
			k.call("rod", "bm.lime.white", p - Vector3.UP * (0.18 * scale_f), p + Vector3.UP * (0.18 * scale_f), 0.022 * scale_f, 0.022 * scale_f, 6, true)


## Bold 3D Pictogram Header: Ice-Saw-over-Notched-Slat (Ice-Cutters' East Wall — ZERO English!).
static func pictogram_ice_saw(k: RefCounted, center: Vector3, normal_dir: Vector3, scale_f := 1.0) -> void:
	var n := normal_dir.normalized()
	var right := Vector3.UP.cross(n).normalized()
	var base := center + n * 0.05
	var sz := Vector3(0.10, 0.96, 2.20) * scale_f if absf(n.x) > 0.5 else Vector3(2.20, 0.96, 0.10) * scale_f
	k.call("bx", "bm.rail.steel", center, sz, false)
	var bar_sz := Vector3(0.12, 0.08, 2.12) * scale_f if absf(n.x) > 0.5 else Vector3(2.12, 0.08, 0.12) * scale_f
	k.call("bx", "bm.lime.ochre", center + Vector3.UP * (0.42 * scale_f), bar_sz, false)
	k.call("bx", "bm.lime.ochre", center - Vector3.UP * (0.42 * scale_f), bar_sz, false)
	# Long serrated pale-steel ice-saw bar on top
	k.call("rod", "bm.tin", base - right * (0.76 * scale_f) + Vector3.UP * (0.14 * scale_f), base + right * (0.76 * scale_f) + Vector3.UP * (0.14 * scale_f), 0.044 * scale_f, 0.036 * scale_f, 6, true)
	for ti in 8:
		var tx := lerpf(-0.60, 0.60, float(ti) / 7.0) * scale_f
		var tp := base + right * tx + Vector3.UP * (0.04 * scale_f)
		k.call("bx", "bm.lime.white", tp, Vector3(0.06, 0.12, 0.06) * scale_f, false)
	# Notched tally slat bar below in pale timber + glacier-blue diamond center
	k.call("rod", "bm.plank.pale", base - right * (0.68 * scale_f) - Vector3.UP * (0.18 * scale_f), base + right * (0.68 * scale_f) - Vector3.UP * (0.18 * scale_f), 0.040 * scale_f, 0.040 * scale_f, 6, true)
	k.call("bx", "bm.ice.blue", base - Vector3.UP * (0.18 * scale_f) + n * 0.03, Vector3(0.18, 0.18, 0.18) * scale_f, false)


## Bold 3D Pictogram Shield: Raised-Palms-in-Ring (Fair Judges' Stand — ZERO English!).
static func pictogram_raised_palms(k: RefCounted, center: Vector3, normal_dir: Vector3, scale_f := 1.0) -> void:
	var n := normal_dir.normalized()
	var right := Vector3.UP.cross(n).normalized()
	var base := center + n * 0.05
	var sz := Vector3(1.65, 1.15, 0.10) * scale_f
	k.call("bx", "bm.wool.red", center, sz, false)
	k.call("bx", "bm.timber.smoke", center + Vector3.UP * (0.60 * scale_f), Vector3(1.85, 0.12, 0.16) * scale_f, false)
	# Ochre peace ring
	var r := 0.38 * scale_f
	for i in 14:
		var a0 := float(i) * TAU / 14.0
		var a1 := float(i + 1) * TAU / 14.0
		k.call("rod", "bm.lime.ochre", base + right * (cos(a0) * r) + Vector3.UP * (sin(a0) * r),
			base + right * (cos(a1) * r) + Vector3.UP * (sin(a1) * r), 0.032 * scale_f, 0.032 * scale_f, 6, true)
	# Twin white-lime raised palms inside the ring
	for side: float in [-0.15, 0.15]:
		var pc := base + right * (side * scale_f) - Vector3.UP * (0.04 * scale_f)
		k.call("bx", "bm.lime.white", pc, Vector3(0.12, 0.18, 0.06) * scale_f, false)
		for fi in 3:
			var fx := (float(fi) - 1.0) * 0.045 * scale_f
			k.call("rod", "bm.lime.white", pc + right * fx + Vector3.UP * (0.07 * scale_f),
				pc + right * (fx * 1.15) + Vector3.UP * (0.24 * scale_f), 0.016 * scale_f, 0.012 * scale_f, 5, true)


## 5-Notch Traveller Shepherds' Score Bundle incised on oak hurdle posts (yan, tyan, tethera, methera, pip!).
static func shepherds_score_marks(k: RefCounted, pos: Vector3, normal_dir: Vector3, bundles := 2) -> void:
	var n := normal_dir.normalized()
	var right := Vector3.UP.cross(n).normalized()
	if right.length() < 0.1:
		right = Vector3.RIGHT
	for bi in bundles:
		var bc := pos + Vector3.UP * (float(bi) * 0.22) + n * 0.03
		for ni in 4:
			var np := bc + right * ((float(ni) - 1.5) * 0.034)
			k.call("rod", "bm.lime.white", np - Vector3.UP * 0.06, np + Vector3.UP * 0.06, 0.008, 0.008, 4, true)
		# Fifth diagonal slash crossing the 4 vertical scores
		k.call("rod", "bm.lime.ochre", bc - right * 0.075 - Vector3.UP * 0.055 + n * 0.01,
			bc + right * 0.075 + Vector3.UP * 0.055 + n * 0.01, 0.010, 0.010, 4, true)


## Canonical 3.5 m Cable-Bound Fellgang Truce Monolith (16 ringing the Marketplace Truce Sanctuary!).
## Cardinal monoliths carry glowing iron braziers, weapon-binding rails (Dalab spear, Tears matchlock,
## Wildcat hooked knife, Fowler cliff-pick bound in hemp!), and carved water-and-salt basins!
static func truce_monolith(
	k: RefCounted, pos: Vector3, face_dir: Vector3,
	is_cardinal := false, with_weapon_rail := false, with_salt_basin := false, idx := 0
) -> void:
	var n := face_dir.normalized()
	var right := Vector3.UP.cross(n).normalized()
	if right.length() < 0.1:
		right = Vector3.RIGHT
	# Stepped drystone plinth base (solid collider)
	k.call("bx", "bm.kerb",    pos + Vector3(0, 0.18, 0), Vector3(1.56, 0.36, 1.56), true)
	k.call("bx", "bm.slate.d", pos + Vector3(0, 0.44, 0), Vector3(1.24, 0.24, 1.24), true)
	# Tapered 3.5 m rim-slate monolith shaft (3 battered courses -> authentic quarried profile!)
	k.call("bx", "bm.slate",   pos + Vector3(0, 1.20, 0), Vector3(0.92, 1.36, 0.78), true)
	k.call("bx", "bm.slate",   pos + Vector3(0, 2.34, 0), Vector3(0.80, 1.06, 0.68), true)
	k.call("bx", "bm.slate.d", pos + Vector3(0, 3.16, 0), Vector3(0.66, 0.68, 0.56), false)
	# White & ochre lime peace bands painted around the shaft
	k.call("bx", "bm.lime.white", pos + Vector3(0, 1.72, 0), Vector3(0.95, 0.16, 0.81), false)
	k.call("bx", "bm.lime.ochre", pos + Vector3(0, 2.02, 0), Vector3(0.88, 0.12, 0.74), false)
	# Braided Ancient steel cable lashed tightly around the monolith & anchored down to a plinth lug
	for cy: float in [1.18, 2.48]:
		var w := 0.50 if cy < 1.8 else 0.44
		var d := 0.43 if cy < 1.8 else 0.38
		var cpts := PackedVector3Array([
			pos + Vector3(-w, cy, -d), pos + Vector3(w, cy, -d),
			pos + Vector3(w, cy, d), pos + Vector3(-w, cy, d), pos + Vector3(-w, cy, -d),
		])
		k.call("tube", "bm.cable.steel", cpts, 0.042, 6, true)
	# Bold 3D crossed-blade-over-peace-ring pictogram on the inward-facing side
	pictogram_truce_ring(k, pos + Vector3(0, 2.36, 0) + n * 0.35, n, 0.92)
	# Cardinal sculpted flared wrought-iron fire-basket brazier & organic peat flame tongues on top of the 3.5 m monolith!
	if is_cardinal:
		k.call("cyl", "bm.iron.dark", pos + Vector3(0, 3.56, 0), 0.36, 0.12, 10, false)
		k.call("cyl", "bm.iron.dark", pos + Vector3(0, 3.68, 0), 0.44, 0.14, 10, false)
		for bi_r in 6:
			var ba := float(bi_r) * TAU / 6.0
			var p_lo := pos + Vector3(cos(ba) * 0.30, 3.60, sin(ba) * 0.30)
			var p_hi := pos + Vector3(cos(ba) * 0.48, 4.04, sin(ba) * 0.48)
			k.call("rod", "bm.iron.dark", p_lo, p_hi, 0.026, 0.022, 5, true)
		var ring_pts := PackedVector3Array()
		for ri_b in 13:
			var ra := float(ri_b) * TAU / 12.0
			ring_pts.append(pos + Vector3(cos(ra) * 0.46, 3.96, sin(ra) * 0.46))
		k.call("tube", "bm.iron.dark", ring_pts, 0.032, 6, false)
		peat_fire_cluster(k, pos + Vector3(0, 3.68, 0), 0.44)
	# Weapon-Binding Rail holding 4 bold canonical peace-corded silhouettes (Dalab halberd-spear, Tears matchlock, Wildcat hooked knife, Fowler cliff-pick!)
	if with_weapon_rail:
		var rp := pos + right * 1.48 + n * 0.62
		k.call("bx", "bm.kerb", rp + Vector3(0, 0.10, 0), Vector3(1.75, 0.20, 0.42), true)
		k.call("bx", "bm.iron.dark", rp + Vector3(0, 0.72, 0) - right * 0.74, Vector3(0.12, 1.44, 0.12), true)
		k.call("bx", "bm.iron.dark", rp + Vector3(0, 0.72, 0) + right * 0.74, Vector3(0.12, 1.44, 0.12), true)
		k.call("rod", "bm.rail.steel", rp + Vector3(0, 1.24, 0) - right * 0.78, rp + Vector3(0, 1.24, 0) + right * 0.78, 0.044, 0.044, 8, true)
		k.call("rod", "bm.rail.steel", rp + Vector3(0, 0.56, 0) - right * 0.78, rp + Vector3(0, 0.56, 0) + right * 0.78, 0.036, 0.036, 8, true)
		var wxs: Array[float] = [-0.50, -0.17, 0.17, 0.50]
		# 1. Dalab broad bronze halberd-spear
		var p_sp: Vector3 = rp + right * wxs[0]
		k.call("rod", "bm.oak", p_sp + Vector3(0, 0.18, 0), p_sp + Vector3(0, 1.88, 0), 0.030, 0.026, 6, true)
		k.call("bx", "bm.bronze", p_sp + Vector3(0, 2.02, 0), Vector3(0.14, 0.42, 0.05), false)
		k.call("bx", "bm.bronze", p_sp + Vector3(0, 1.84, 0) + right * 0.10, Vector3(0.18, 0.20, 0.04), false)
		# 2. Golden Tears heavy brass-banded matchlock
		var p_ml := rp + right * wxs[1]
		k.call("bx",  "bm.timber", p_ml + Vector3(0, 0.64, 0), Vector3(0.10, 0.76, 0.14), false)
		k.call("rod", "bm.iron.dark", p_ml + Vector3(0, 0.80, 0), p_ml + Vector3(0, 1.78, 0), 0.030, 0.026, 6, true)
		k.call("bx",  "bm.bronze", p_ml + Vector3(0, 1.42, 0), Vector3(0.09, 0.10, 0.09), false)
		# 3. Wildcat curved hooked long-knife
		var p_wk := rp + right * wxs[2]
		k.call("rod", "bm.hide.dark", p_wk + Vector3(0, 0.72, 0), p_wk + Vector3(0, 1.06, 0), 0.030, 0.028, 6, true)
		k.call("bx",  "bm.bolt", p_wk + Vector3(0, 1.38, 0), Vector3(0.09, 0.56, 0.04), false)
		k.call("bx",  "bm.bolt", p_wk + Vector3(0, 1.62, 0) + right * 0.07, Vector3(0.16, 0.10, 0.04), false)
		# 4. Fowler iron cliff-pick
		var p_fp := rp + right * wxs[3]
		k.call("rod", "bm.oak", p_fp + Vector3(0, 0.24, 0), p_fp + Vector3(0, 1.42, 0), 0.032, 0.028, 6, true)
		k.call("rod", "bm.iron.rust", p_fp + Vector3(0, 1.38, 0) - right * 0.26, p_fp + Vector3(0, 1.34, 0) + right * 0.28, 0.038, 0.020, 6, true)
		# Thick braided golden hemp peace-cord wrappings securing every weapon fast to the rail!
		for wx: float in wxs:
			k.call("cyl", "bm.hemp", rp + right * wx + Vector3(0, 1.24, 0), 0.085, 0.14, 8, false)
			k.call("cyl", "bm.hemp", rp + right * wx + Vector3(0, 0.56, 0), 0.075, 0.10, 8, false)
	# Carved Water-and-Salt Hospitality Basin & Tin Dipper
	if with_salt_basin:
		var bp := pos - right * 1.24 + n * 0.34
		k.call("cyl", "bm.drystone", bp + Vector3(0, 0.44, 0), 0.48, 0.88, 12, true)
		k.call("cyl", "bm.kerb",     bp + Vector3(0, 0.90, 0), 0.60, 0.16, 12, false)
		k.call("cyl", "bm.water",    bp + Vector3(0, 0.95, 0), 0.46, 0.08, 12, false)
		k.call("cyl", "bm.salt",     bp + right * 0.38 + Vector3(0, 1.00, 0), 0.16, 0.12, 10, false)
		k.call("rod", "bm.tin",      bp + Vector3(0, 0.98, 0), bp - right * 0.34 + Vector3(0, 1.14, 0), 0.018, 0.016, 6, true)
		k.call("cyl", "bm.tin",      bp + Vector3(0, 0.97, 0), 0.085, 0.08, 8, false)
	# Natural faceted rim boulder grounding non-cardinal monoliths
	if not is_cardinal and idx % 2 == 0:
		k.call("boulder", "bm.boulder", pos + right * 1.28 + n * 0.18 + Vector3(0, 0.18, 0), 0.42, 0.52, idx, true)


## Uncarved Cable-Bound Peace Stone inside the 7.4 m Peace Ring.
static func peace_stone(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "bm.kerb",      pos + Vector3(0, 0.18, 0), 1.68, 0.30, 14, true)
	k.call("cyl", "bm.slate.d",   pos + Vector3(0, 0.38, 0), 1.26, 0.16, 12, true)
	# Raw uncarved rim-slate monolith block (angled shoulder steps -> authentic geological slab!)
	k.call("bx",  "bm.slate",     pos + Vector3(0, 1.18, 0), Vector3(1.20, 1.52, 0.90), true)
	k.call("bx",  "bm.slate.d",   pos + Vector3(0.10, 2.04, -0.04), Vector3(0.94, 0.50, 0.74), true)
	k.call("bx",  "bm.slate.pale",pos + Vector3(-0.08, 2.38, 0.03), Vector3(0.64, 0.36, 0.56), false)
	# Heavy braided Ancient steel cable coiled 3 times around the Peace Stone & staked to the ring
	for ci in 3:
		var cy := 0.86 + float(ci) * 0.36
		var cpts := PackedVector3Array([
			pos + Vector3(-0.67, cy, -0.51), pos + Vector3(0.67, cy + 0.06, -0.51),
			pos + Vector3(0.67, cy + 0.12, 0.51), pos + Vector3(-0.67, cy + 0.06, 0.51),
			pos + Vector3(-0.67, cy, -0.51),
		])
		k.call("tube", "bm.cable.steel", cpts, 0.058, 8, true)
	k.call("rod", "bm.cable.steel", pos + Vector3(0.67, 0.86, 0.51), pos + Vector3(1.38, 0.24, 0.94), 0.054, 0.048, 8, true)
	k.call("bx", "bm.iron.dark", pos + Vector3(1.42, 0.24, 0.96), Vector3(0.30, 0.36, 0.30), true)
	k.call("cyl", "bm.lime.white", pos + Vector3(0, 0.33, 0), 1.50, 0.04, 16, false)


## Perpetual Hospitality Hearth & Forged Iron Tripod Broth Kettle.
static func perpetual_hearth(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "bm.drystone",   pos + Vector3(0, 0.31, 0), 1.56, 0.50, 14, true)
	k.call("cyl", "bm.kerb",       pos + Vector3(0, 0.58, 0), 1.62, 0.12, 14, false)
	peat_fire_cluster(k, pos + Vector3(0, 0.48, 0), 0.95)
	var apex := pos + Vector3(0, 2.52, 0)
	for ti in 3:
		var ang := float(ti) * TAU / 3.0 + 0.35
		var foot := pos + Vector3(cos(ang) * 1.44, 0.20, sin(ang) * 1.44)
		k.call("rod", "bm.iron.dark", foot, apex, 0.058, 0.044, 8, true)
	k.call("rod", "bm.bolt", apex, pos + Vector3(0, 1.48, 0), 0.034, 0.034, 8, true)
	k.call("cyl", "bm.iron.dark",  pos + Vector3(0, 1.20, 0), 0.60, 0.48, 14, false)
	k.call("cyl", "bm.copper",     pos + Vector3(0, 1.40, 0), 0.64, 0.12, 14, false)
	k.call("cyl", "bm.broth",      pos + Vector3(0, 1.46, 0), 0.56, 0.06, 12, false)
	# Stacked cut moorsponge peat bricks beside the hearth + hospitality bench & tin mugs
	for pi in 5:
		k.call("bx", "bm.peat.brick", pos + Vector3(1.98, 0.16 + float(pi) * 0.21, -0.58 + float(pi % 2) * 0.14), Vector3(0.68, 0.19, 0.42), pi == 0)
	k.call("bx", "bm.oak", pos + Vector3(1.94, 0.44, 0.98), Vector3(1.36, 0.12, 0.54), true)
	k.call("bx", "bm.drystone", pos + Vector3(1.42, 0.25, 0.98), Vector3(0.24, 0.38, 0.46), true)
	k.call("bx", "bm.drystone", pos + Vector3(2.46, 0.25, 0.98), Vector3(0.24, 0.38, 0.46), true)
	k.call("cyl", "bm.tin", pos + Vector3(1.75, 0.58, 0.98), 0.08, 0.16, 8, false)
	k.call("cyl", "bm.tin", pos + Vector3(2.14, 0.58, 0.98), 0.08, 0.16, 8, false)


## Timber-Framed Bronze Truce Bell with Steep Pitched Gabled Turf Belfry Roof (authentic mortised timber joinery!).
static func bronze_truce_bell(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	# Stepped drystone plinth & heavy timber A-frame belfry posts with forged iron mortise straps
	k.call("bx", "bm.kerb",     pos + Vector3(0, 0.22, 0), Vector3(3.10, 0.38, 2.40), true)
	k.call("bx", "bm.slate.d",  pos + Vector3(0, 0.46, 0), Vector3(2.74, 0.14, 2.04), false)
	for sx: float in [-1.10, 1.10]:
		k.call("bx", "bm.timber.smoke", pos + Vector3(sx, 2.18, 0.0), Vector3(0.32, 3.55, 0.32), true)
		k.call("rod", "bm.timber", pos + Vector3(sx, 0.48, -0.84), pos + Vector3(sx, 3.62, 0.0), 0.12, 0.10, 8, true)
		k.call("rod", "bm.timber", pos + Vector3(sx, 0.48,  0.84), pos + Vector3(sx, 3.62, 0.0), 0.12, 0.10, 8, true)
		# Bolted forged-iron post-head collar & diagonal timber knee-brace tying into oak header beam!
		k.call("bx",  "bm.iron.dark", pos + Vector3(sx, 3.56, 0.0), Vector3(0.38, 0.20, 0.44), false)
		k.call("rod", "bm.timber",    pos + Vector3(sx, 3.04, 0.0), pos + Vector3(sx * 0.62, 3.74, 0.0), 0.09, 0.09, 6, true)
	# Heavy mortised smoked-oak header beam with iron end-straps supporting the bronze bell yoke (authentic timber-on-timber!)
	k.call("bx", "bm.timber.smoke", pos + Vector3(0, 3.82, 0), Vector3(3.04, 0.30, 0.40), false)
	k.call("bx", "bm.iron.dark",    pos + Vector3(0, 3.82, 0), Vector3(0.56, 0.34, 0.44), false)
	var eave_y := 3.92; var ridge_y := 4.96; var hw := 1.72; var hd := 1.24; var th := 0.24
	# Front & back sloped pitched roof faces (ridge runs E-W along X!)
	for sz: float in [-1.0, 1.0]:
		var a := pos + Vector3(-hw, eave_y, sz * hd)
		var b := pos + Vector3(-hw, ridge_y, 0.0)
		var c := pos + Vector3( hw, ridge_y, 0.0)
		var d := pos + Vector3( hw, eave_y, sz * hd)
		var nu := (b - a).cross(d - a).normalized()
		if nu.y < 0.0:
			nu = -nu
		var off := nu * th
		k.call("quad", "bm.turf.moss", a + off, d + off, c + off, b + off, nu)
		k.call("quad", "bm.timber.smoke", a, b, c, d, -nu)
		k.call("quad", "bm.timber", a, a + off, b + off, b, Vector3(-1, 0, 0))
		k.call("quad", "bm.timber", d + off, d, c, c + off, Vector3(1, 0, 0))
		k.call("quad", "bm.timber", a, d, d + off, a + off, Vector3(0, 0, sz))
	# Timber gable infill & ridge cap + weighted eave boulders
	for gx: float in [-1.25, 1.25]:
		var no := Vector3(-1, 0, 0) if gx < 0.0 else Vector3(1, 0, 0)
		k.call("quad", "bm.timber.smoke", pos + Vector3(gx, eave_y, -1.05), pos + Vector3(gx, eave_y, 1.05), pos + Vector3(gx, ridge_y - 0.06, 0.04), pos + Vector3(gx, ridge_y - 0.06, -0.04), no)
	k.call("bx", "bm.timber.smoke", pos + Vector3(0, ridge_y + th + 0.04, 0), Vector3(hw * 2.04, 0.16, 0.34), false)
	for bx_b: float in [-0.92, 0.92]:
		k.call("boulder", "bm.boulder", pos + Vector3(bx_b, eave_y + th + 0.16, -0.82), 0.24, 0.22, int(bx_b * 10.0), false)
		k.call("boulder", "bm.boulder", pos + Vector3(bx_b, eave_y + th + 0.16,  0.82), 0.24, 0.22, int(bx_b * 10.0) + 2, false)
	# Animated Bronze Truce Bell + hemp pull-rope
	var piv := Node3D.new()
	piv.name = "TruceBellPivot"
	piv.position = pos + Vector3(0, 3.68, 0)
	parent.add_child(piv)
	var m_br := StandardMaterial3D.new()
	m_br.albedo_color = Color(0.76, 0.56, 0.28); m_br.metallic = 0.78; m_br.roughness = 0.32
	var m_ir := StandardMaterial3D.new()
	m_ir.albedo_color = Color(0.32, 0.35, 0.40); m_ir.metallic = 0.68; m_ir.roughness = 0.46
	var m_rp := StandardMaterial3D.new()
	m_rp.albedo_color = Color(0.78, 0.65, 0.40); m_rp.roughness = 0.86
	var yk := MeshInstance3D.new(); var ykm := BoxMesh.new(); ykm.size = Vector3(1.22, 0.20, 0.26)
	yk.mesh = ykm; yk.material_override = m_ir; yk.layers = lmask; piv.add_child(yk)
	var b1 := MeshInstance3D.new(); var cm1 := CylinderMesh.new(); cm1.top_radius = 0.28; cm1.bottom_radius = 0.46; cm1.height = 0.64; cm1.radial_segments = 16
	b1.mesh = cm1; b1.position = Vector3(0, -0.44, 0); b1.material_override = m_br; b1.layers = lmask; piv.add_child(b1)
	var b2 := MeshInstance3D.new(); var cm2 := CylinderMesh.new(); cm2.top_radius = 0.46; cm2.bottom_radius = 0.62; cm2.height = 0.26; cm2.radial_segments = 16
	b2.mesh = cm2; b2.position = Vector3(0, -0.84, 0); b2.material_override = m_br; b2.layers = lmask; piv.add_child(b2)
	var clp := MeshInstance3D.new(); var spm := SphereMesh.new(); spm.radius = 0.11; spm.height = 0.22
	clp.mesh = spm; clp.position = Vector3(0, -0.98, 0); clp.material_override = m_ir; clp.layers = lmask; piv.add_child(clp)
	var rope := MeshInstance3D.new(); var rpm := CylinderMesh.new(); rpm.top_radius = 0.028; rpm.bottom_radius = 0.028; rpm.height = 2.40; rpm.radial_segments = 8
	rope.mesh = rpm; rope.position = Vector3(0.58, -1.24, 0); rope.material_override = m_rp; rope.layers = lmask; piv.add_child(rope)
	return {"pivot": piv}


## Stocked Autumn Fair Timber Booth (8 around the Truce Square — draped cloths, fascia, lanterns & piled wares!).
static func fair_booth(k: RefCounted, pos: Vector3, facing_dir: Vector3, ware_kind: String, awning_key := "bm.wool.red") -> void:
	var f := facing_dir.normalized()
	var r := Vector3.UP.cross(f).normalized()
	if r.length() < 0.1:
		r = Vector3.RIGHT
	var along_x := absf(r.x) > 0.5
	var w := 4.80; var d := 2.50
	var base_sz := Vector3(w, 0.16, d) if along_x else Vector3(d, 0.16, w)
	k.call("bx", "bm.timber.smoke", pos + Vector3(0, 0.08, 0), base_sz, true)
	# 4 corner timber posts + diagonal knee-braces + overhead fascia header
	for sx: float in [-w * 0.46, w * 0.46]:
		for sd: float in [-d * 0.44, d * 0.44]:
			var h_p := (2.85 if sd > 0.0 else 2.28) - 0.12
			var pp := pos + r * sx + f * sd
			k.call("bx", "bm.timber", pp + Vector3(0, 0.12 + h_p * 0.5, 0), Vector3(0.20, h_p, 0.20), true)
	# Front timber fascia & hanging woven pennant valence
	var fas_p := pos + f * (d * 0.46) + Vector3(0, 2.68, 0)
	var fas_sz := Vector3(w + 0.24, 0.26, 0.14) if along_x else Vector3(0.14, 0.26, w + 0.24)
	k.call("bx", "bm.timber.smoke", fas_p, fas_sz, false)
	var val_sz := Vector3(w + 0.18, 0.28, 0.08) if along_x else Vector3(0.08, 0.28, w + 0.18)
	k.call("bx", awning_key, fas_p + Vector3(0, -0.24, 0) + f * 0.08, val_sz, false)
	# Front counter bench draped with colorful woven wool cloth + back shelving
	var cnt_p := pos + f * (d * 0.28)
	var cnt_sz := Vector3(w - 0.36, 0.84, 0.78) if along_x else Vector3(0.78, 0.84, w - 0.36)
	k.call("bx", "bm.oak", cnt_p + Vector3(0, 0.54, 0), cnt_sz, true)
	var drp_sz := Vector3(w - 0.54, 0.62, 0.06) if along_x else Vector3(0.06, 0.62, w - 0.54)
	k.call("bx", awning_key, cnt_p + f * 0.41 + Vector3(0, 0.64, 0), drp_sz, false)
	var bk_p := pos - f * (d * 0.36)
	var bk_sz := Vector3(w - 0.36, 1.85, 0.18) if along_x else Vector3(0.18, 1.85, w - 0.36)
	k.call("bx", "bm.timber.smoke", bk_p + Vector3(0, 1.04, 0), bk_sz, true)
	# Back display shelf holding stacked trade crates & hanging brass lantern!
	var sh_sz := Vector3(w - 0.50, 0.10, 0.44) if along_x else Vector3(0.44, 0.10, w - 0.50)
	k.call("bx", "bm.oak", bk_p + f * 0.26 + Vector3(0, 1.24, 0), sh_sz, false)
	k.call("rod", "bm.iron.dark", pos + r * (w * 0.42) + f * (d * 0.44) + Vector3(0, 2.74, 0), pos + r * (w * 0.42) + f * (d * 0.44) + Vector3(0, 2.28, 0), 0.016, 0.016, 5, true)
	k.call("cyl", "bm.tallow",    pos + r * (w * 0.42) + f * (d * 0.44) + Vector3(0, 2.16, 0), 0.11, 0.20, 8, false)
	# Sloped woven wool/canvas awning
	var a0 := pos - r * (w * 0.56) - f * (d * 0.54) + Vector3(0, 2.30, 0)
	var a1 := pos + r * (w * 0.56) - f * (d * 0.54) + Vector3(0, 2.30, 0)
	var a2 := pos + r * (w * 0.56) + f * (d * 0.58) + Vector3(0, 2.92, 0)
	var a3 := pos - r * (w * 0.56) + f * (d * 0.58) + Vector3(0, 2.92, 0)
	var an := (a1 - a0).cross(a3 - a0).normalized()
	if an.y < 0.0:
		an = -an
	k.call("quad", awning_key, a0 + an * 0.08, a1 + an * 0.08, a2 + an * 0.08, a3 + an * 0.08, an)
	k.call("quad", "bm.canvas", a0, a3, a2, a1, -an)
	# Flanking ground-level trade barrel & crate beside every booth for rich market clutter!
	k.call("cyl", "bm.oak", pos - r * (w * 0.58) + f * 0.24 + Vector3(0, 0.44, 0), 0.34, 0.88, 10, true)
	k.call("cyl", "bm.iron.dark", pos - r * (w * 0.58) + f * 0.24 + Vector3(0, 0.66, 0), 0.355, 0.06, 10, false)
	k.call("bx",  "bm.timber", pos + r * (w * 0.58) + f * 0.16 + Vector3(0, 0.34, 0), Vector3(0.68, 0.68, 0.68), true)
	# Stocked trade goods on counter & back shelf!
	match ware_kind:
		"salt":
			for si in 5:
				var sp := cnt_p + r * (-1.45 + float(si) * 0.72) + Vector3(0, 1.12, 0)
				k.call("bx", "bm.salt", sp, Vector3(0.50, 0.36, 0.40), false)
				if si % 2 == 0:
					k.call("bx", "bm.salt", sp + Vector3(0, 0.34, 0), Vector3(0.40, 0.28, 0.34), false)
		"cheese":
			for ci in 6:
				var cp := cnt_p + r * (-1.65 + float(ci) * 0.66) + Vector3(0, 1.06, 0)
				k.call("cyl", "bm.cheese", cp, 0.24, 0.22, 10, false)
				k.call("cyl", "bm.cheese", cp + Vector3(0, 0.22, 0), 0.21, 0.18, 10, false)
		"grain":
			for gi in 5:
				var gp := cnt_p + r * (-1.5 + float(gi) * 0.74) + Vector3(0, 1.16, 0)
				k.call("cyl", "bm.sack", gp, 0.27, 0.46, 10, false)
				k.call("cyl", "bm.hemp", gp + Vector3(0, 0.16, 0), 0.20, 0.06, 8, false)
		"copper":
			for ki in 5:
				var kp := cnt_p + r * (-1.5 + float(ki) * 0.74) + Vector3(0, 1.10, 0)
				k.call("cyl", "bm.copper" if ki % 2 == 0 else "bm.tin", kp, 0.19, 0.30, 10, false)
				k.call("cyl", "bm.bronze", kp + Vector3(0, 0.18, 0), 0.15, 0.06, 10, false)
		"rope":
			for ri in 5:
				var rp := cnt_p + r * (-1.5 + float(ri) * 0.74) + Vector3(0, 1.10, 0)
				k.call("cyl", "bm.hemp", rp, 0.26, 0.30, 12, false)
				k.call("cyl", "bm.timber.smoke", rp, 0.10, 0.32, 8, false)
		"eggs":
			for ei in 4:
				var ep := cnt_p + r * (-1.4 + float(ei) * 0.92) + Vector3(0, 1.08, 0)
				k.call("bx", "bm.oak", ep, Vector3(0.66, 0.28, 0.48), false)
				k.call("cyl", "bm.bone", ep + Vector3(-0.15, 0.17, 0), 0.11, 0.17, 8, false)
				k.call("cyl", "bm.bone", ep + Vector3( 0.15, 0.17, 0), 0.11, 0.17, 8, false)
		"wool":
			for wi in 4:
				var wp := cnt_p + r * (-1.4 + float(wi) * 0.92) + Vector3(0, 1.14, 0)
				var mk := "bm.wool.red" if wi % 3 == 0 else ("bm.wool.teal" if wi % 3 == 1 else "bm.wool.ochre")
				k.call("bx", mk, wp, Vector3(0.70, 0.38, 0.50), false)
		_:
			for qi in 4:
				var qp := cnt_p + r * (-1.4 + float(qi) * 0.92) + Vector3(0, 1.12, 0)
				k.call("bx", "bm.wool.teal" if qi % 2 == 0 else "bm.wool.red", qp, Vector3(0.62, 0.32, 0.46), false)
				k.call("cyl", "bm.copper", qp + Vector3(0, 0.24, 0), 0.13, 0.18, 8, false)


## Z2 HERO: Fowlers' 72-Peg Rope Wall (6 rows x 12 columns = 72 pegs!) with hand-scrawled chalk-circled Empty Peg #19!
## Features organic multi-strand hanging braided cliff-ropes with dangling tails, leather lashings & chalk/tackle shelf below!
static func fowlers_72_peg_wall(k: RefCounted, wall_x: float, z_center: float, floor_y: float) -> void:
	k.call("bx", "bm.timber.smoke", Vector3(wall_x + 0.10, floor_y + 2.45, z_center), Vector3(0.18, 3.80, 19.60), true)
	for stz: float in [-9.6, -4.8, 0.0, 4.8, 9.6]:
		k.call("bx", "bm.timber", Vector3(wall_x + 0.22, floor_y + 2.45, z_center + stz), Vector3(0.22, 3.92, 0.26), false)
	# Richly dressed Fowler chalk & cliff-tackle bench running beneath the 72-peg wall (pitons, egg-baskets, tallow pots, marlinespikes & wax cakes!)
	k.call("bx", "bm.oak", Vector3(wall_x + 0.62, floor_y + 0.36, z_center), Vector3(0.92, 0.12, 18.80), true)
	for lz_f: float in [-8.4, -2.8, 2.8, 8.4]:
		k.call("bx", "bm.timber.smoke", Vector3(wall_x + 0.62, floor_y + 0.18, z_center + lz_f), Vector3(0.84, 0.36, 0.24), true)
		k.call("cyl", "bm.hemp", Vector3(wall_x + 0.66, floor_y + 0.54, z_center + lz_f + 1.1), 0.26, 0.24, 14, false)
	for fi_b: Array in [
		[-6.2, "basket"], [-3.8, "pitons"], [-1.1, "chalk"], [1.4, "pot"], [4.6, "basket"], [6.8, "pitons"],
	]:
		var bz_f: float = z_center + float(fi_b[0]); var bk := str(fi_b[1])
		if bk == "basket":
			k.call("bx",  "bm.oak",    Vector3(wall_x + 0.64, floor_y + 0.56, bz_f), Vector3(0.54, 0.28, 0.68), false)
			k.call("cyl", "bm.bone",   Vector3(wall_x + 0.62, floor_y + 0.72, bz_f - 0.14), 0.10, 0.15, 8, false)
			k.call("cyl", "bm.bone",   Vector3(wall_x + 0.68, floor_y + 0.72, bz_f + 0.14), 0.10, 0.15, 8, false)
		elif bk == "pitons":
			k.call("bx",  "bm.hide.dark", Vector3(wall_x + 0.64, floor_y + 0.48, bz_f), Vector3(0.46, 0.12, 0.56), false)
			for pti in 3:
				k.call("rod", "bm.bolt", Vector3(wall_x + 0.48, floor_y + 0.56, bz_f - 0.14 + float(pti) * 0.14), Vector3(wall_x + 0.84, floor_y + 0.56, bz_f - 0.10 + float(pti) * 0.14), 0.018, 0.008, 5, true)
		elif bk == "chalk":
			# Wooden chalk tray, broken white lime lump & steel marlinespike right below Empty Peg #19!
			k.call("bx",  "bm.timber.smoke", Vector3(wall_x + 0.64, floor_y + 0.46, bz_f), Vector3(0.46, 0.08, 0.66), false)
			k.call("bx",  "bm.lime.white",   Vector3(wall_x + 0.64, floor_y + 0.53, bz_f - 0.12), Vector3(0.18, 0.11, 0.16), false)
			k.call("rod", "bm.bolt",         Vector3(wall_x + 0.50, floor_y + 0.52, bz_f + 0.12), Vector3(wall_x + 0.86, floor_y + 0.52, bz_f + 0.24), 0.020, 0.008, 6, true)
		else:
			k.call("cyl", "bm.copper", Vector3(wall_x + 0.64, floor_y + 0.56, bz_f), 0.16, 0.26, 12, false)
			k.call("cyl", "bm.cheese", Vector3(wall_x + 0.64, floor_y + 0.50, bz_f + 0.42), 0.14, 0.14, 10, false)

	# Pictogram header above the 72 pegs (Coiled-Hawser-on-Peg, ZERO English!)
	pictogram_fowler_coil(k, Vector3(wall_x + 0.24, floor_y + 4.95, z_center), Vector3(1, 0, 0), 1.18)

	# 6 rows x 12 columns = 72 oak pegs; 71 hold sleek 18-segment hanging elliptical cliff-rope hanks, Peg #19 is EMPTY & hand-chalked!
	var peg_num := 0
	for row in 6:
		var py := floor_y + 0.94 + float(row) * 0.56
		k.call("bx", "bm.oak", Vector3(wall_x + 0.22, py, z_center), Vector3(0.12, 0.12, 19.0), false)
		for col in 12:
			peg_num += 1   # 1..72
			var pz := z_center - 8.25 + float(col) * 1.50
			k.call("rod", "bm.iron.dark" if peg_num == 19 else "bm.oak",
				Vector3(wall_x + 0.24, py, pz), Vector3(wall_x + 0.56, py + 0.04, pz), 0.030, 0.022, 6, true)
			if peg_num == 19:
				# CONSPICUOUSLY EMPTY PEG #19: rough hand-scrawled irregular lime-chalk ring flush on plank + dead-slate tag!
				var cr := 0.29
				for ci in 12:
					var a0 := float(ci) * TAU / 12.0
					var a1 := float(ci + 1) * TAU / 12.0
					var w0 := cr * (0.90 + 0.16 * sin(float(ci) * 2.7))
					var w1 := cr * (0.90 + 0.16 * sin(float(ci + 1) * 2.7))
					k.call("rod", "bm.lime.white",
						Vector3(wall_x + 0.205, py + sin(a0) * w0 * 1.08, pz + cos(a0) * w0),
						Vector3(wall_x + 0.205, py + sin(a1) * w1 * 1.08, pz + cos(a1) * w1), 0.015, 0.018, 4, true)
				# Black-notched dead-slate tag nailed beside Peg #19
				k.call("bx", "bm.tablet",     Vector3(wall_x + 0.23, py - 0.18, pz + 0.44), Vector3(0.06, 0.36, 0.24), false)
				k.call("bx", "bm.lime.white", Vector3(wall_x + 0.27, py - 0.12, pz + 0.44), Vector3(0.02, 0.04, 0.16), false)
				k.call("bx", "bm.lime.white", Vector3(wall_x + 0.27, py - 0.20, pz + 0.44), Vector3(0.02, 0.04, 0.16), false)
				k.call("bx", "bm.chalk.red",  Vector3(wall_x + 0.27, py - 0.28, pz + 0.44), Vector3(0.02, 0.04, 0.16), false)
			else:
				# Sleek 18-segment hanging elliptical double-strand cliff-rope hank with whipped leather waist tie (ZERO octagonal doughnuts!)
				var r_h := 0.115 + float((peg_num * 7) % 5) * 0.012
				var r_v := 0.185 + float((peg_num * 5) % 4) * 0.014
				var skew := float((peg_num * 11) % 5 - 2) * 0.010
				var cpts := PackedVector3Array()
				for ci in 19:
					var a := float(ci) * TAU / 18.0
					var droop := 1.0 + (0.24 if sin(a) < 0.0 else -0.18)
					var x_wob := 0.39 + 0.024 * sin(a * 2.0 + float(peg_num))
					cpts.append(Vector3(wall_x + x_wob, py - 0.14 + sin(a) * r_v * droop, pz + skew + cos(a) * r_h))
				var rkey := "bm.hemp" if peg_num % 3 != 0 else ("bm.plank.pale" if peg_num % 5 != 0 else "bm.hide")
				k.call("tube", rkey, cpts, 0.025, 8, true)
				k.call("bx", "bm.hide.dark", Vector3(wall_x + 0.40, py - 0.02, pz + skew), Vector3(0.075, 0.05, 0.10), false)


## Z2 HERO: Ice-Cutters' 48-Slat Tally Wall (4 rows x 12 columns = 48 notched timber slats!)
## + ominous crimson-chalk Dalab 12% toll rumour tally (12 bold red strokes + slashed slats, ZERO English!).
static func icecutters_48_slat_wall(k: RefCounted, wall_x: float, z_center: float, floor_y: float) -> void:
	k.call("bx", "bm.timber.smoke", Vector3(wall_x - 0.10, floor_y + 2.15, z_center), Vector3(0.18, 3.20, 10.60), true)
	# Mounted solidly on a dark slate fascia plaque cleanly BELOW the +4.2 m open gallery balusters!
	k.call("bx", "bm.slate.d", Vector3(wall_x - 0.16, floor_y + 3.68, z_center), Vector3(0.14, 0.84, 3.20), false)
	pictogram_ice_saw(k, Vector3(wall_x - 0.26, floor_y + 3.68, z_center), Vector3(-1, 0, 0), 0.92)
	var slat_num := 0
	for row in 4:
		var sy := floor_y + 0.96 + float(row) * 0.64
		k.call("bx", "bm.rail.steel", Vector3(wall_x - 0.22, sy, z_center), Vector3(0.10, 0.10, 10.0), false)
		for col in 12:
			slat_num += 1   # 1..48
			var sz := z_center - 4.40 + float(col) * 0.80
			var flipped := (slat_num % 5 == 0)
			# Shaded ice-blue wood paint (bm.slat.ice) instead of unshaded emissive blocks!
			var skey := "bm.slat.ice" if flipped else ("bm.plank.pale" if slat_num % 2 == 0 else "bm.oak")
			k.call("bx", skey, Vector3(wall_x - 0.28, sy, sz), Vector3(0.10, 0.44, 0.48), false)
			k.call("bx", "bm.slate.d", Vector3(wall_x - 0.34, sy + (0.08 if flipped else -0.06), sz), Vector3(0.03, 0.05, 0.38), false)
			# Bold crimson-chalk Dalab 12% toll rumour slash-marks right across the prominent eye-level bottom slats (slats 4..9)!
			if row == 0 and col >= 3 and col <= 8:
				k.call("rod", "bm.chalk.red",
					Vector3(wall_x - 0.35, sy - 0.17, sz - 0.16),
					Vector3(wall_x - 0.35, sy + 0.17, sz + 0.16), 0.020, 0.020, 5, true)
	# Framed dark-slate tally apron holding crisp 5+5+2 (= 12) red-chalk Dalab 12% toll hash marks strictly inside board!
	k.call("bx", "bm.timber",  Vector3(wall_x - 0.19, floor_y + 0.44, z_center), Vector3(0.10, 0.42, 4.60), false)
	k.call("bx", "bm.slate.d", Vector3(wall_x - 0.23, floor_y + 0.44, z_center), Vector3(0.08, 0.32, 4.30), false)
	for grp in 3:
		var gz0 := z_center - 1.55 + float(grp) * 1.45
		var n_v := 4 if grp < 2 else 2
		for vi in n_v:
			var vz := gz0 + float(vi) * 0.18
			k.call("bx", "bm.chalk.red", Vector3(wall_x - 0.28, floor_y + 0.44, vz), Vector3(0.02, 0.22, 0.045), false)
		if grp < 2:
			k.call("rod", "bm.chalk.red",
				Vector3(wall_x - 0.29, floor_y + 0.34, gz0 - 0.06),
				Vector3(wall_x - 0.29, floor_y + 0.54, gz0 + 0.62), 0.020, 0.020, 5, true)


## Sculpted Organic Highland Peat Fire Cluster (smoldering ember mound, irregular charred turves & soft curling multi-segment flames!).
## NEVER call inside bm_icehouse! (ZERO blocky logs or spiky paper-cone triangles!)
static func peat_fire_cluster(k: RefCounted, pos: Vector3, scale_f := 1.0) -> void:
	# Layered domed glowing charcoal-peat ember bed
	k.call("cyl", "bm.peat.coal",  pos + Vector3(0, 0.06 * scale_f, 0), 0.72 * scale_f, 0.10 * scale_f, 16, false)
	k.call("cyl", "bm.peat.coal",  pos + Vector3(0.05 * scale_f, 0.12 * scale_f, -0.04 * scale_f), 0.46 * scale_f, 0.09 * scale_f, 14, false)
	# Irregular angular charred peat clods & split hearth-logs banking the glowing coals (ZERO uniform rectangular bricks!)
	for bi in 7:
		var a := float(bi) * TAU / 7.0 + 0.41
		var r_b := (0.44 + float(bi % 3) * 0.09) * scale_f
		var bp := pos + Vector3(cos(a) * r_b, (0.09 + float(bi % 2) * 0.04) * scale_f, sin(a) * r_b)
		k.call("boulder", "bm.peat.brick", bp, (0.20 + float(bi % 2) * 0.05) * scale_f, (0.14 + float(bi % 3) * 0.03) * scale_f, bi * 5 + 3, false)
	for li in 2:
		var la := 0.55 + float(li) * 1.85
		k.call("rod", "bm.timber.smoke",
			pos + Vector3(cos(la) * 0.48, 0.08, sin(la) * 0.48) * scale_f,
			pos + Vector3(-cos(la) * 0.18, 0.24, -sin(la) * 0.18) * scale_f,
			0.072 * scale_f, 0.048 * scale_f, 7, true)
	# Soft 5-point curving S-bend molten-orange & warm-gold flame plumes rising organically from the glowing coals!
	var tongues := [
		[Vector3( 0.00, 0.10,  0.00), Vector3( 0.05, 0.24, -0.03), Vector3( 0.08, 0.40,  0.02), Vector3(-0.02, 0.55,  0.05), Vector3( 0.02, 0.66,  0.03), 0.115, "bm.peat.flame"],
		[Vector3(-0.18, 0.09,  0.12), Vector3(-0.14, 0.22,  0.08), Vector3(-0.10, 0.36,  0.05), Vector3(-0.16, 0.48,  0.09), Vector3(-0.12, 0.56,  0.07), 0.088, "bm.peat.flame.tip"],
		[Vector3( 0.18, 0.09, -0.14), Vector3( 0.14, 0.23, -0.08), Vector3( 0.08, 0.37, -0.04), Vector3( 0.14, 0.49, -0.06), Vector3( 0.10, 0.58, -0.03), 0.090, "bm.peat.flame"],
		[Vector3( 0.14, 0.09,  0.16), Vector3( 0.08, 0.20,  0.11), Vector3( 0.04, 0.32,  0.06), Vector3( 0.10, 0.42,  0.04), Vector3( 0.07, 0.48,  0.05), 0.074, "bm.peat.flame.tip"],
		[Vector3(-0.15, 0.09, -0.16), Vector3(-0.09, 0.21, -0.10), Vector3(-0.05, 0.33, -0.06), Vector3(-0.11, 0.43, -0.08), Vector3(-0.08, 0.50, -0.06), 0.076, "bm.peat.flame"],
		[Vector3( 0.02, 0.11,  0.04), Vector3(-0.03, 0.24,  0.02), Vector3( 0.03, 0.36, -0.02), Vector3(-0.01, 0.46,  0.01), Vector3( 0.01, 0.52,  0.00), 0.068, "bm.peat.flame.tip"],
	]
	for tg: Array in tongues:
		var pts := PackedVector3Array([
			pos + (tg[0] as Vector3) * scale_f,
			pos + (tg[1] as Vector3) * scale_f,
			pos + (tg[2] as Vector3) * scale_f,
			pos + (tg[3] as Vector3) * scale_f,
			pos + (tg[4] as Vector3) * scale_f,
		])
		var rad := float(tg[5]) * scale_f
		k.call("tube", str(tg[6]), pts, [rad, rad * 0.88, rad * 0.62, rad * 0.32, rad * 0.08], 8, true)


## Z2 HERO: Sunken Peat Hearth Pit + Tapered 4-Sided Riveted Iron Pyramid Smoke-Hood & Roof Flue!
## Lifted cleanly to y = 3.55 m with warm copper/bronze rivet rim catching orange firelight (ZERO pitch-black box!).
static func double_hall_peat_hearth(k: RefCounted, pos: Vector3, ceil_y: float) -> void:
	# Raised stone curb & hearth apron framing the glowing sunken peat trench
	k.call("bx", "bm.slate.d", pos + Vector3(-1.08, 0.20, 0.0), Vector3(0.32, 0.40, 2.50), true)
	k.call("bx", "bm.slate.d", pos + Vector3( 1.08, 0.20, 0.0), Vector3(0.32, 0.40, 2.50), true)
	k.call("bx", "bm.slate.d", pos + Vector3( 0.0,  0.20, -1.10), Vector3(2.48, 0.40, 0.32), true)
	k.call("bx", "bm.slate.d", pos + Vector3( 0.0,  0.20,  1.10), Vector3(2.48, 0.40, 0.32), true)
	k.call("bx", "bm.kerb",    pos + Vector3( 0.0,  0.06,  0.0), Vector3(2.96, 0.08, 2.98), false)
	peat_fire_cluster(k, pos + Vector3(0, 0.10, 0), 1.15)
	# Overhead TAPERED 4-SIDED RIVETED IRON PYRAMID SMOKE-HOOD (lifted to y = 3.58 m -> clean axial view of Bigun's Seat!)
	var y0 := pos.y + 3.58
	var y1 := y0 + 1.15
	var hw0 := 1.18; var hd0 := 1.18
	var hw1 := 0.46; var hd1 := 0.46
	var b00 := Vector3(pos.x - hw0, y0, pos.z - hd0)
	var b10 := Vector3(pos.x + hw0, y0, pos.z - hd0)
	var b11 := Vector3(pos.x + hw0, y0, pos.z + hd0)
	var b01 := Vector3(pos.x - hw0, y0, pos.z + hd0)
	var t00 := Vector3(pos.x - hw1, y1, pos.z - hd1)
	var t10 := Vector3(pos.x + hw1, y1, pos.z - hd1)
	var t11 := Vector3(pos.x + hw1, y1, pos.z + hd1)
	var t01 := Vector3(pos.x - hw1, y1, pos.z + hd1)
	# 4 outward & inward sloped hammered-steel pyramid hood skirts (7 cm real plate thickness -> 0 LookAudit back-face ties!)
	var hood_faces := [
		[b00, b10, t10, t00, Vector3(0, 0.5, -1)],
		[b10, b11, t11, t10, Vector3(1, 0.5, 0)],
		[b11, b01, t01, t11, Vector3(0, 0.5, 1)],
		[b01, b00, t00, t01, Vector3(-1, 0.5, 0)],
	]
	for hf: Array in hood_faces:
		var a: Vector3 = hf[0]; var b: Vector3 = hf[1]; var c: Vector3 = hf[2]; var d: Vector3 = hf[3]
		var no: Vector3 = (hf[4] as Vector3).normalized()
		var ho := no * 0.035
		k.call("quad", "bm.rail.steel", a + ho, b + ho, c + ho, d + ho, no)
		k.call("quad", "bm.iron.rust",  b - ho, a - ho, d - ho, c - ho, -no)
	# Burnished copper/bronze chamfered lower lip & riveted iron corner hip ribs catching warm orange hearth glow!
	k.call("bx", "bm.bronze",     Vector3(pos.x, y0, pos.z - hd0), Vector3(hw0 * 2.08, 0.14, 0.12), false)
	k.call("bx", "bm.bronze",     Vector3(pos.x, y0, pos.z + hd0), Vector3(hw0 * 2.08, 0.14, 0.12), false)
	k.call("bx", "bm.bronze",     Vector3(pos.x - hw0, y0, pos.z), Vector3(0.12, 0.14, hd0 * 2.08), false)
	k.call("bx", "bm.bronze",     Vector3(pos.x + hw0, y0, pos.z), Vector3(0.12, 0.14, hd0 * 2.08), false)
	for crn: Array in [[b00, t00], [b10, t10], [b11, t11], [b01, t01]]:
		k.call("rod", "bm.bolt", crn[0] as Vector3, crn[1] as Vector3, 0.042, 0.036, 6, true)
	# Tapered iron flue chimney seated deeply inside pyramid apex + riveted collar box sealing the seam (ZERO bright slit!)
	var flue_bot := y1 - 0.24
	var flue_h := maxf(1.0, ceil_y - flue_bot)
	k.call("cyl", "bm.rail.steel", Vector3(pos.x, flue_bot + flue_h * 0.5, pos.z), 0.46, flue_h, 12, false)
	k.call("bx",  "bm.iron.dark",  Vector3(pos.x, y1 - 0.02, pos.z), Vector3(1.06, 0.26, 1.06), false)
	k.call("cyl", "bm.bronze",     Vector3(pos.x, y1 + 0.15, pos.z), 0.52, 0.12, 12, false)
	for sx: float in [-1.08, 1.08]:
		for sz: float in [-1.08, 1.08]:
			k.call("rod", "bm.bolt", Vector3(pos.x + sx, y0 + 0.08, pos.z + sz), Vector3(pos.x + sx * 0.62, ceil_y - 0.10, pos.z + sz * 0.62), 0.034, 0.034, 6, true)


## Z2 HERO: Bigun's Horned Seat, Chained Iron-Bound Rulebook & Live Count Board!
static func biguns_seat_and_rulebook(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "bm.kerb",    pos + Vector3(0, 0.18, 0), Vector3(5.80, 0.36, 3.30), true)
	k.call("bx", "bm.slate.d", pos + Vector3(0, 0.44, -0.25), Vector3(4.30, 0.20, 2.30), true)
	var sp := pos + Vector3(0, 0.54, -0.45)
	k.call("bx", "bm.rail.steel", sp + Vector3(0, 0.32, 0), Vector3(1.26, 0.64, 0.96), true)
	k.call("bx", "bm.hide",       sp + Vector3(0, 0.68, 0.06), Vector3(1.08, 0.12, 0.80), false)
	k.call("bx", "bm.rail.steel", sp + Vector3(0, 1.38, -0.38), Vector3(1.28, 1.56, 0.18), true)
	k.call("bx", "bm.iron.rust",  sp + Vector3(-0.64, 0.84, 0.02), Vector3(0.16, 0.48, 0.92), false)
	k.call("bx", "bm.iron.rust",  sp + Vector3( 0.64, 0.84, 0.02), Vector3(0.16, 0.48, 0.92), false)
	for sx: float in [-1.0, 1.0]:
		var hpts := PackedVector3Array([
			sp + Vector3(sx * 0.54, 2.10, -0.36),
			sp + Vector3(sx * 0.86, 2.40, -0.24),
			sp + Vector3(sx * 0.98, 2.78, -0.06),
		])
		k.call("tube", "bm.bone", hpts, [0.068, 0.050, 0.022], 8, true)
	var lp := pos + Vector3(1.80, 0.54, 0.35)
	k.call("bx", "bm.iron.dark",  lp + Vector3(0, 0.56, 0), Vector3(0.64, 1.12, 0.56), true)
	k.call("bx", "bm.rail.steel", lp + Vector3(0, 1.16, 0.04), Vector3(0.86, 0.10, 0.68), false)
	k.call("bx", "bm.hide.dark",  lp + Vector3(0, 1.26, 0.04), Vector3(0.64, 0.10, 0.48), false)
	k.call("bx", "bm.parch",      lp + Vector3(0, 1.32, 0.04), Vector3(0.58, 0.04, 0.42), false)
	k.call("rod", "bm.bolt",      lp + Vector3(-0.30, 1.26, 0.04), lp + Vector3(-0.56, 0.64, 0.18), 0.024, 0.024, 6, true)
	var cb := pos + Vector3(-1.88, 0.54, 0.25)
	k.call("bx", "bm.timber.smoke", cb + Vector3(0, 1.10, 0), Vector3(1.38, 1.65, 0.18), true)
	k.call("bx", "bm.lime.white",   cb + Vector3(-0.34, 1.22, 0.11), Vector3(0.46, 0.96, 0.04), false)
	k.call("bx", "bm.slat.ice",     cb + Vector3( 0.34, 1.22, 0.11), Vector3(0.46, 0.96, 0.04), false)


## Stretched-Hide Fellgang War-Drum on Bolted Salvage Frame.
static func war_drum(k: RefCounted, pos: Vector3, scale_f := 1.0) -> void:
	k.call("bx", "bm.iron.dark", pos + Vector3(-0.56, 0.52, 0) * scale_f, Vector3(0.14, 1.04, 0.64) * scale_f, true)
	k.call("bx", "bm.iron.dark", pos + Vector3( 0.56, 0.52, 0) * scale_f, Vector3(0.14, 1.04, 0.64) * scale_f, true)
	k.call("cyl", "bm.timber.smoke", pos + Vector3(0, 0.86, 0) * scale_f, 0.56 * scale_f, 0.72 * scale_f, 14, true)
	k.call("cyl", "bm.hide",         pos + Vector3(0, 1.24, 0) * scale_f, 0.54 * scale_f, 0.08 * scale_f, 14, false)
	k.call("cyl", "bm.lime.ochre",   pos + Vector3(0, 0.86, 0) * scale_f, 0.59 * scale_f, 0.12 * scale_f, 14, false)
	k.call("rod", "bm.oak", pos + Vector3(-0.40, 1.32, -0.18) * scale_f, pos + Vector3(0.28, 1.32, 0.16) * scale_f, 0.022 * scale_f, 0.020 * scale_f, 6, true)
	k.call("rod", "bm.oak", pos + Vector3( 0.36, 1.32, -0.22) * scale_f, pos + Vector3(-0.24, 1.32, 0.22) * scale_f, 0.022 * scale_f, 0.020 * scale_f, 6, true)


## Z3 HERO: Hung Iron Market Weigh-Beam — SOLIDLY BOLTED TO LONGITUDINAL TRUSS CARRIER BEAM & RIDGE KING-STRUTS (FIXES P0 #1!).
static func market_weigh_beam(k: RefCounted, parent: Node3D, pos: Vector3, ceil_y: float, lmask: int) -> Dictionary:
	# Longitudinal smoked-timber carrier beam spanning cleanly across neighboring roof trusses (z = -6.8 .. +6.8!)
	var beam_y := ceil_y - 0.16
	k.call("bx", "bm.timber.smoke", Vector3(pos.x, beam_y, pos.z), Vector3(0.42, 0.42, 13.8), false)
	# Vertical riveted steel hanger-post & angled diagonal knee-braces tying carrier beam squarely into ridge beam (y = 8.64 m!)
	k.call("bx",  "bm.timber.smoke", Vector3(pos.x, (beam_y + 8.62) * 0.5, pos.z), Vector3(0.32, 8.62 - beam_y, 0.32), false)
	k.call("rod", "bm.timber",       Vector3(pos.x, beam_y + 0.12, pos.z - 2.6), Vector3(pos.x, 8.48, pos.z), 0.13, 0.13, 6, true)
	k.call("rod", "bm.timber",       Vector3(pos.x, beam_y + 0.12, pos.z + 2.6), Vector3(pos.x, 8.48, pos.z), 0.13, 0.13, 6, true)
	# Heavy iron saddle collar clasping the carrier beam + forged vertical suspension rod down to the weigh-fulcrum!
	k.call("bx",  "bm.rail.steel",   Vector3(pos.x, beam_y - 0.02, pos.z), Vector3(0.66, 0.52, 0.72), false)
	k.call("bx",  "bm.bronze",       Vector3(pos.x, beam_y - 0.32, pos.z), Vector3(0.46, 0.16, 0.46), false)
	k.call("rod", "bm.iron.dark",    Vector3(pos.x, beam_y - 0.36, pos.z), pos + Vector3(0, 3.45, 0), 0.058, 0.052, 8, true)
	# Stepped slate weighing plinth beneath the scale with brass standard weights!
	k.call("bx",  "bm.kerb", pos + Vector3(0, 0.14, 0), Vector3(4.80, 0.28, 2.30), true)
	for wi in 3:
		k.call("cyl", "bm.bronze", pos + Vector3(-1.8 + float(wi) * 0.36, 0.38, 0.78), 0.10 - float(wi) * 0.02, 0.22 - float(wi) * 0.04, 10, false)

	var m_ir := StandardMaterial3D.new(); m_ir.albedo_color = Color(0.32, 0.35, 0.40); m_ir.metallic = 0.72; m_ir.roughness = 0.38
	var m_br := StandardMaterial3D.new(); m_br.albedo_color = Color(0.80, 0.60, 0.28); m_br.metallic = 0.80; m_br.roughness = 0.32
	var m_sl := StandardMaterial3D.new(); m_sl.albedo_color = Color(0.94, 0.91, 0.86); m_sl.roughness = 0.58
	var m_ch := StandardMaterial3D.new(); m_ch.albedo_color = Color(0.88, 0.64, 0.24); m_ch.roughness = 0.50

	var beam_piv := Node3D.new(); beam_piv.name = "WeighBeamPivot"; beam_piv.position = pos + Vector3(0, 3.38, 0); parent.add_child(beam_piv)
	var bm := MeshInstance3D.new(); var bmm := BoxMesh.new(); bmm.size = Vector3(3.60, 0.18, 0.16)
	bm.mesh = bmm; bm.material_override = m_ir; bm.layers = lmask; beam_piv.add_child(bm)
	var ptr := MeshInstance3D.new(); var ptm := CylinderMesh.new(); ptm.top_radius = 0.025; ptm.bottom_radius = 0.08; ptm.height = 0.62
	ptr.mesh = ptm; ptr.position = Vector3(0, 0.34, 0); ptr.material_override = m_br; ptr.layers = lmask; beam_piv.add_child(ptr)

	var pan_l := Node3D.new(); pan_l.position = pos + Vector3(-1.62, 1.35, 0); parent.add_child(pan_l)
	var pan_r := Node3D.new(); pan_r.position = pos + Vector3( 1.62, 1.35, 0); parent.add_child(pan_r)
	for pi in 2:
		var pn: Node3D = pan_l if pi == 0 else pan_r
		for cx: float in [-0.38, 0.38]:
			var ch := MeshInstance3D.new(); var chm := CylinderMesh.new(); chm.top_radius = 0.026; chm.bottom_radius = 0.026; chm.height = 2.02
			ch.mesh = chm; ch.position = Vector3(cx * 0.45, 1.02, 0); ch.rotation.z = -cx * 0.24
			ch.material_override = m_ir; ch.layers = lmask; pn.add_child(ch)
		var tray := MeshInstance3D.new(); var trm := CylinderMesh.new(); trm.top_radius = 0.58; trm.bottom_radius = 0.48; trm.height = 0.12; trm.radial_segments = 14
		tray.mesh = trm; tray.material_override = m_br; tray.layers = lmask; pn.add_child(tray)
		if pi == 0:
			var sb := MeshInstance3D.new(); var sbm := BoxMesh.new(); sbm.size = Vector3(0.56, 0.38, 0.46)
			sb.mesh = sbm; sb.position = Vector3(0, 0.24, 0); sb.material_override = m_sl; sb.layers = lmask; pn.add_child(sb)
		else:
			var cw := MeshInstance3D.new(); var cwm := CylinderMesh.new(); cwm.top_radius = 0.34; cwm.bottom_radius = 0.34; cwm.height = 0.26; cwm.radial_segments = 12
			cw.mesh = cwm; cw.position = Vector3(0, 0.18, 0); cw.material_override = m_ch; cw.layers = lmask; pn.add_child(cw)
	return {"beam": beam_piv, "pan_l": pan_l, "pan_r": pan_r, "base_y": pos.y + 1.35}


## Z3 HERO: Blakhed Ropewalk Twister-Jack Rig (catenary strands on trestles!) + Prominent Blade-Nicked Peg #19 Sample Bench!
static func ropewalk_twister_jack(k: RefCounted, parent: Node3D, pos: Vector3, track_len: float, lmask: int) -> Dictionary:
	# Heavy timber guide rails seated cleanly atop transverse sleeper ties running N-S along the Ropewalk floor!
	for rx: float in [-0.74, 0.74]:
		k.call("bx", "bm.timber.smoke", pos + Vector3(rx, 0.21, 0.0), Vector3(0.24, 0.20, track_len), true)
		k.call("bx", "bm.rail.steel",   pos + Vector3(rx, 0.34, 0.0), Vector3(0.10, 0.06, track_len), false)
	for ti_s in 9:
		var tz_s := lerpf(-track_len * 0.44, track_len * 0.44, float(ti_s) / 8.0)
		k.call("bx", "bm.timber", pos + Vector3(0.0, 0.05, tz_s), Vector3(1.88, 0.10, 0.26), false)
	# Fixed North Twister-Head Frame & South Tail-Anchor Sled with timber A-braces
	for sz_end: float in [-track_len * 0.45, track_len * 0.45]:
		var ep := pos + Vector3(0, 0, sz_end)
		k.call("bx", "bm.timber", ep + Vector3(-0.78, 1.08, 0), Vector3(0.26, 2.16, 0.38), true)
		k.call("bx", "bm.timber", ep + Vector3( 0.78, 1.08, 0), Vector3(0.26, 2.16, 0.38), true)
		k.call("bx", "bm.rail.steel", ep + Vector3(0, 2.02, 0), Vector3(1.98, 0.24, 0.36), false)
		k.call("bx", "bm.oak", ep + Vector3(0, 1.18, 0), Vector3(1.66, 0.34, 0.30), true)
		var bdir := -1.0 if sz_end > 0.0 else 1.0
		for bx_b: float in [-0.78, 0.78]:
			k.call("rod", "bm.timber.smoke", ep + Vector3(bx_b, 0.20, bdir * 1.15), ep + Vector3(bx_b, 1.85, 0), 0.09, 0.08, 6, true)
	# 5 Intermediate Oak Rope-Rest Trestles ("top-carts") supporting the stretched strands!
	var trestle_zs: Array[float] = [-9.2, -4.6, 0.0, 4.6, 9.2]
	for tz_r: float in trestle_zs:
		var rp_t := pos + Vector3(0, 0, tz_r)
		k.call("bx", "bm.oak", rp_t + Vector3(0, 1.10, 0), Vector3(1.38, 0.14, 0.22), true)
		k.call("rod", "bm.timber.smoke", rp_t + Vector3(-0.56, 0.18, 0), rp_t + Vector3(-0.44, 1.08, 0), 0.075, 0.068, 6, true)
		k.call("rod", "bm.timber.smoke", rp_t + Vector3( 0.56, 0.18, 0), rp_t + Vector3( 0.44, 1.08, 0), 0.075, 0.068, 6, true)
		# Grooved wooden laying-top cone resting on middle trestle
		if absf(tz_r) < 0.1:
			k.call("cyl", "bm.oak", rp_t + Vector3(0, 1.24, 0), 0.22, 0.24, 10, false)
	# Three silky smooth catenary-sagging braided lobelarch strands dipping organically between trestles!
	var spans := [-track_len * 0.44, -9.2, -4.6, 0.0, 4.6, 9.2, track_len * 0.44]
	for sx: float in [-0.38, 0.0, 0.38]:
		var pts := PackedVector3Array()
		for si in range(spans.size() - 1):
			var z0 := float(spans[si]); var z1 := float(spans[si + 1])
			for sub in 4:
				var t := float(sub) / 4.0
				var sag := 0.15 * 4.0 * t * (1.0 - t)
				pts.append(pos + Vector3(sx, 1.20 - sag, lerpf(z0, z1, t)))
		pts.append(pos + Vector3(sx, 1.20, float(spans[spans.size() - 1])))
		k.call("tube", "bm.hemp", pts, 0.044, 8, true)
	# Animated Geared Crank & Master Twister Wheel at the North Head (plus secondary hand-crank wheel at South sled!)
	var wheel_piv := Node3D.new()
	wheel_piv.name = "RopewalkGearPivot"
	wheel_piv.position = pos + Vector3(0, 1.26, -track_len * 0.45 + 0.24)
	parent.add_child(wheel_piv)
	var m_ir := StandardMaterial3D.new(); m_ir.albedo_color = Color(0.36, 0.39, 0.44); m_ir.metallic = 0.72; m_ir.roughness = 0.40
	var m_br := StandardMaterial3D.new(); m_br.albedo_color = Color(0.80, 0.60, 0.28); m_br.metallic = 0.80; m_br.roughness = 0.32
	var gear := MeshInstance3D.new(); var gm := CylinderMesh.new(); gm.top_radius = 0.62; gm.bottom_radius = 0.62; gm.height = 0.14; gm.radial_segments = 16
	gear.mesh = gm; gear.rotation.x = PI * 0.5; gear.material_override = m_ir; gear.layers = lmask; wheel_piv.add_child(gear)
	for si in 6:
		var spk := MeshInstance3D.new(); var spm := BoxMesh.new(); spm.size = Vector3(1.38, 0.09, 0.09)
		spk.mesh = spm; spk.rotation.z = float(si) * PI / 6.0; spk.material_override = m_br; spk.layers = lmask; wheel_piv.add_child(spk)
	# PROMINENT FOREGROUND HERO: Inspection Workbench holding the BLADE-NICKED PEG #19 SEVERED ROPE SAMPLE (world ~71.4, 0, +4.4!)
	var tp := pos + Vector3(-3.40, 0.0, 6.40)
	k.call("bx", "bm.oak",          tp + Vector3(0, 0.90, 0), Vector3(1.88, 0.12, 1.18), true)
	k.call("bx", "bm.timber.smoke", tp + Vector3(0, 0.32, 0), Vector3(1.62, 0.08, 0.92), false)
	for lx: float in [-0.78, 0.78]:
		for lz: float in [-0.46, 0.46]:
			k.call("bx", "bm.timber.smoke", tp + Vector3(lx, 0.45, lz), Vector3(0.14, 0.90, 0.14), true)
	# Pale linen cloth runner making the severed dark-hemp & crimson cut-mark pop unmistakably!
	k.call("bx", "bm.canvas", tp + Vector3(0.0, 0.97, 0.0), Vector3(1.48, 0.03, 0.88), false)
	# Thick braided coiled cliff-hawser with UNMISTAKABLE DIAGONAL BLADE-SEVERED END & SPLAYED FRAYED STRANDS!
	var rcoil := PackedVector3Array()
	for ci in 13:
		var a := float(ci) * TAU / 12.0
		rcoil.append(tp + Vector3(-0.34 + cos(a) * 0.28, 1.04 + float(ci) * 0.008, -0.04 + sin(a) * 0.24))
	k.call("tube", "bm.hemp", rcoil, 0.056, 8, true)
	# Main cut rope stub projecting across the linen cloth with clean sliced end + 4 splayed golden frayed strands!
	k.call("rod", "bm.hemp", tp + Vector3(-0.08, 1.03, 0.02), tp + Vector3(0.46, 1.03, 0.08), 0.056, 0.052, 8, true)
	# Crimson chalk inspection slash right across the razor-nicked cut edge!
	k.call("bx",  "bm.chalk.red", tp + Vector3(0.48, 1.04, 0.08), Vector3(0.06, 0.11, 0.12), false)
	for fi in 4:
		var fa := (float(fi) - 1.5) * 0.28
		k.call("rod", "bm.plank.pale", tp + Vector3(0.48, 1.03, 0.08), tp + Vector3(0.76, 1.00, 0.08 + sin(fa) * 0.24), 0.022, 0.010, 5, true)
	# Steel marlinespike & hooked Wildcat-pattern blade lying beside the severed hawser for direct forensic comparison!
	k.call("rod", "bm.hide.dark", tp + Vector3(-0.42, 1.01, 0.30), tp + Vector3(-0.22, 1.01, 0.30), 0.026, 0.024, 6, true)
	k.call("bx",  "bm.bolt",      tp + Vector3( 0.02, 1.01, 0.30), Vector3(0.36, 0.03, 0.06), false)
	k.call("bx",  "bm.bolt",      tp + Vector3( 0.18, 1.01, 0.24), Vector3(0.08, 0.03, 0.12), false)
	# Notched black-slate Peg #19 evidence tag propped upright on the bench (coiled ring + white lime notches, ZERO English!)
	k.call("bx",  "bm.tablet",    tp + Vector3( 0.42, 1.16, -0.26), Vector3(0.42, 0.36, 0.06), false)
	k.call("bx",  "bm.lime.white",tp + Vector3( 0.42, 1.24, -0.22), Vector3(0.28, 0.04, 0.02), false)
	k.call("bx",  "bm.lime.white",tp + Vector3( 0.42, 1.16, -0.22), Vector3(0.28, 0.04, 0.02), false)
	k.call("bx",  "bm.chalk.red", tp + Vector3( 0.42, 1.08, -0.22), Vector3(0.28, 0.04, 0.02), false)
	# Hanging bronze inspection lamp dropped cleanly from roof timber bracket directly over Peg #19 bench!
	k.call("rod", "bm.iron.dark", Vector3(tp.x, 5.20, tp.z), tp + Vector3(0, 2.55, 0), 0.020, 0.020, 6, true)
	k.call("cyl", "bm.bronze",    tp + Vector3(0, 2.56, 0), 0.24, 0.08, 10, false)
	k.call("cyl", "bm.tallow",    tp + Vector3(0, 2.38, 0), 0.14, 0.26, 10, false)
	return {"wheel": wheel_piv}


## Z5 HERO: Hanging Cold-Blue Bioluminescent Lanternlobelia Chill-Lamp (ZERO FLAME — strictly Ice-House!).
static func lanternlobelia_lamp(k: RefCounted, pos: Vector3, ceil_y: float) -> void:
	k.call("rod", "bm.iron.dark", Vector3(pos.x, ceil_y - 0.06, pos.z), pos + Vector3(0, 0.42, 0), 0.026, 0.026, 6, true)
	k.call("cyl", "bm.iron.dark",   pos + Vector3(0, 0.36, 0), 0.28, 0.09, 10, false)
	k.call("cyl", "bm.lobelia.glow",pos + Vector3(0, 0.14, 0), 0.21, 0.36, 12, false)
	k.call("cyl", "bm.iron.dark",   pos + Vector3(0, -0.08, 0), 0.24, 0.08, 10, false)
	for bi in 4:
		var ang := float(bi) * PI * 0.5
		var off := Vector3(cos(ang) * 0.24, 0.0, sin(ang) * 0.24)
		k.call("rod", "bm.iron.dark", pos + off + Vector3(0, -0.06, 0), pos + off + Vector3(0, 0.36, 0), 0.018, 0.018, 5, true)


## Z5 HERO: Ice-Sawing Block — Glossy Crystalline Pond-Ice Slab, Timber Sawdust Cribbing, Steel Frame Saw & Ice-Tongs!
static func icehouse_saw_block(k: RefCounted, pos: Vector3) -> void:
	# Smoked-timber floor cribbing frame containing pale pine wood-shavings (ZERO green moss!)
	k.call("bx", "bm.timber.smoke", pos + Vector3(0, 0.09, -1.04), Vector3(3.26, 0.18, 0.16), false)
	k.call("bx", "bm.timber.smoke", pos + Vector3(0, 0.09,  1.04), Vector3(3.26, 0.18, 0.16), false)
	k.call("bx", "bm.timber.smoke", pos + Vector3(-1.55, 0.09, 0), Vector3(0.16, 0.18, 2.24), false)
	k.call("bx", "bm.timber.smoke", pos + Vector3( 1.55, 0.09, 0), Vector3(0.16, 0.18, 2.24), false)
	k.call("bx", "bm.sawdust",      pos + Vector3(0, 0.07, 0),     Vector3(2.94, 0.10, 1.92), false)
	# Heavy iron-bolted oak sawbuck trestle with legs & horizontal tie-rails (distinct from plain black box!)
	k.call("bx", "bm.oak",          pos + Vector3(0, 0.86, 0), Vector3(2.40, 0.18, 1.32), true)
	for lx: float in [-0.96, 0.96]:
		for lz: float in [-0.50, 0.50]:
			k.call("bx", "bm.timber.smoke", pos + Vector3(lx, 0.45, lz), Vector3(0.22, 0.78, 0.22), true)
		k.call("bx", "bm.rail.steel", pos + Vector3(lx, 0.44, 0), Vector3(0.16, 0.14, 1.16), false)
	k.call("bx", "bm.timber",       pos + Vector3(0, 0.36, 0), Vector3(2.04, 0.14, 0.22), false)
	# Glossy crystalline translucent-look glacier-blue pond-ice slab clamped in the saw-kerf!
	k.call("bx", "bm.ice.blue",     pos + Vector3(-0.24, 1.28, 0.0), Vector3(1.38, 0.66, 0.92), false)
	k.call("bx", "bm.ice.deep",     pos + Vector3( 0.74, 1.24, 0.0), Vector3(0.42, 0.58, 0.86), false)
	# Sparkling frost ice-chips spilled on the oak trestle edge
	k.call("bx", "bm.ice.blue",     pos + Vector3( 0.50, 1.00, 0.46), Vector3(0.24, 0.12, 0.18), false)
	k.call("bx", "bm.ice.deep",     pos + Vector3(-0.98, 1.02, 0.42), Vector3(0.22, 0.14, 0.22), false)
	# Tall serrated steel two-man ice-saw standing cleanly in the kerf + forged iron ice-tongs!
	k.call("bx",  "bm.tin",         pos + Vector3( 0.50, 1.66, 0.0), Vector3(0.04, 1.22, 0.24), false)
	k.call("rod", "bm.oak",         pos + Vector3( 0.50, 2.28, -0.32), pos + Vector3(0.50, 2.28, 0.32), 0.036, 0.036, 6, true)
	k.call("rod", "bm.iron.dark",   pos + Vector3(-0.98, 0.98, 0.46), pos + Vector3(-0.62, 1.44, 0.46), 0.026, 0.022, 6, true)
	k.call("rod", "bm.iron.dark",   pos + Vector3(-0.30, 0.98, 0.46), pos + Vector3(-0.62, 1.44, 0.46), 0.026, 0.022, 6, true)
	k.call("cyl", "bm.bronze",      pos + Vector3(-0.62, 1.44, 0.46), 0.055, 0.08, 8, false)


## Z5: Nulab Ice-Sledge on Upturned Iron-Shod Runners loaded with Glossy Glacier-Blue Ice & Hemp Lashings!
static func ice_sledge(k: RefCounted, pos: Vector3, yaw_90 := false) -> void:
	var sx := 2.90 if not yaw_90 else 1.54
	var sz := 1.54 if not yaw_90 else 2.90
	for s: float in [-0.60, 0.60]:
		var rp := pos + (Vector3(0, 0.14, s) if not yaw_90 else Vector3(s, 0.14, 0))
		var rsz := Vector3(sx, 0.18, 0.14) if not yaw_90 else Vector3(0.14, 0.18, sz)
		k.call("bx", "bm.iron.dark", rp, rsz, true)
		# Upturned curved sledge runner noses!
		if not yaw_90:
			k.call("rod", "bm.iron.dark", pos + Vector3(-sx * 0.48, 0.16, s), pos + Vector3(-sx * 0.60, 0.46, s), 0.06, 0.05, 6, true)
			k.call("rod", "bm.iron.dark", pos + Vector3( sx * 0.48, 0.16, s), pos + Vector3( sx * 0.60, 0.46, s), 0.06, 0.05, 6, true)
	k.call("bx", "bm.oak", pos + Vector3(0, 0.38, 0), Vector3(sx - 0.24, 0.14, sz - 0.16), true)
	# Pale pine sawdust packing + stacked glossy crystalline glacier-blue pond-ice blocks!
	k.call("bx", "bm.sawdust",  pos + Vector3(0, 0.50, 0), Vector3(sx - 0.40, 0.12, sz - 0.30), false)
	k.call("bx", "bm.ice.blue", pos + Vector3(-0.48 if not yaw_90 else 0.0, 0.84, 0.0 if not yaw_90 else -0.48),
		Vector3(0.96, 0.58, 0.96), false)
	k.call("bx", "bm.ice.deep", pos + Vector3( 0.52 if not yaw_90 else 0.0, 0.80, 0.0 if not yaw_90 else  0.52),
		Vector3(0.92, 0.50, 0.92), false)
	# Braided golden hemp lashing ropes criss-crossing the glacier-blue ice blocks fast to the sledge rails!
	if not yaw_90:
		for lx: float in [-0.52, 0.52]:
			var lpts := PackedVector3Array([
				pos + Vector3(lx, 0.40, -0.66), pos + Vector3(lx, 1.15, -0.48),
				pos + Vector3(lx, 1.16,  0.48), pos + Vector3(lx, 0.40,  0.66),
			])
			k.call("tube", "bm.hemp", lpts, 0.028, 6, true)
	# Spilled pine sawdust patch beside runners
	k.call("bx", "bm.sawdust", pos + Vector3(0.2, 0.03, sz * 0.62), Vector3(1.10, 0.04, 0.46), false)


## Z6 HERO: Kradz Cavers' Vent-Tripod Cartography Rig + Sculpted Rim-Adit Contour Map Table (ZERO floating lamps!).
static func kradz_vent_tripod(k: RefCounted, pos: Vector3) -> void:
	# Bolt-ringed survey vent cap on floor with iron flange studs
	k.call("cyl", "bm.iron.dark", pos + Vector3(0, 0.10, 0), 1.02, 0.20, 14, true)
	k.call("cyl", "bm.slate.d",   pos + Vector3(0, 0.12, 0), 0.74, 0.22, 14, false)
	k.call("cyl", "bm.bronze",    pos + Vector3(0, 0.22, 0), 0.82, 0.05, 14, false)
	# Tall 3-leg bolted iron descending tripod meeting at y = 3.16 m with bolted foot shoes
	var apex := pos + Vector3(0, 3.16, 0)
	for ti in 3:
		var ang := float(ti) * TAU / 3.0 + 0.52
		var foot := pos + Vector3(cos(ang) * 1.52, 0.08, sin(ang) * 1.52)
		k.call("rod", "bm.rail.steel", foot, apex, 0.058, 0.046, 8, true)
		k.call("bx",  "bm.iron.dark", foot + Vector3(0, 0.09, 0), Vector3(0.32, 0.18, 0.32), true)
	# Overhead bronze pulley block, descending cliff-rope & caged cyan-green Kradz fungus-lamp hung firmly on rope!
	k.call("cyl", "bm.bronze",     apex + Vector3(0, -0.22, 0), 0.24, 0.16, 12, false)
	k.call("rod", "bm.hemp",       apex + Vector3(0, -0.24, 0), pos + Vector3(0, 0.22, 0), 0.032, 0.032, 6, true)
	# Caged iron frame around the descending fungus-lamp
	k.call("cyl", "bm.iron.dark",  pos + Vector3(0, 1.74, 0), 0.22, 0.07, 10, false)
	k.call("cyl", "bm.kradz.glow", pos + Vector3(0, 1.55, 0), 0.16, 0.30, 10, false)
	k.call("cyl", "bm.iron.dark",  pos + Vector3(0, 1.36, 0), 0.22, 0.07, 10, false)
	# HERO Enamel Rim-Adit Cartography Map Table beside the tripod!
	var mp := pos + Vector3(2.45, 0.0, 0.20)
	k.call("bx", "bm.oak",          mp + Vector3(0, 0.88, 0), Vector3(2.10, 0.12, 1.32), true)
	k.call("bx", "bm.timber.smoke", mp + Vector3(0, 0.30, 0), Vector3(1.86, 0.08, 1.06), false)
	for lx: float in [-0.88, 0.88]:
		for lz: float in [-0.52, 0.52]:
			k.call("bx", "bm.timber.smoke", mp + Vector3(lx, 0.44, lz), Vector3(0.14, 0.88, 0.14), true)
	# Framed dark-slate relief rim-adit contour slab with stepped strata contours, glowing vent lines & ochre railway tunnels!
	k.call("bx", "bm.slate.d",      mp + Vector3(-0.08, 0.96, 0.0), Vector3(1.66, 0.08, 1.02), false)
	k.call("bx", "bm.kerb",         mp + Vector3(-0.34, 1.02, -0.14), Vector3(0.68, 0.06, 0.48), false)
	k.call("bx", "bm.slate.pale",   mp + Vector3(-0.42, 1.06, -0.18), Vector3(0.42, 0.05, 0.28), false)
	k.call("bx", "bm.kerb",         mp + Vector3( 0.28, 1.02,  0.16), Vector3(0.56, 0.06, 0.40), false)
	# Branching cyan vent shafts & ochre Tungang deep-adit survey lines (ZERO English!)
	k.call("rod", "bm.kradz.glow",  mp + Vector3(-0.76, 1.04, -0.26), mp + Vector3(0.62, 1.04,  0.22), 0.026, 0.026, 5, true)
	k.call("rod", "bm.kradz.glow",  mp + Vector3(-0.22, 1.06, -0.08), mp + Vector3(0.36, 1.04, -0.34), 0.022, 0.022, 5, true)
	k.call("rod", "bm.lime.ochre",  mp + Vector3(-0.62, 1.03,  0.30), mp + Vector3(0.54, 1.03, -0.18), 0.022, 0.022, 5, true)
	# Brass cartographer's dividers, rolled depth-scroll tubes & firmly seated iron-caged desk fungus-lamp!
	k.call("rod", "bm.bronze",      mp + Vector3( 0.42, 1.02,  0.36), mp + Vector3(0.68, 1.02,  0.24), 0.014, 0.010, 5, true)
	k.call("rod", "bm.bronze",      mp + Vector3( 0.42, 1.02,  0.36), mp + Vector3(0.64, 1.02,  0.44), 0.014, 0.010, 5, true)
	for ri_s in 3:
		k.call("rod", "bm.parch",   mp + Vector3(-0.82, 0.99, 0.32 + float(ri_s) * 0.07), mp + Vector3(-0.32, 0.99, 0.32 + float(ri_s) * 0.07), 0.030, 0.030, 6, true)
	# Grounded iron-caged fungus-lantern firmly bolted to table corner (ZERO floating!)
	var lp := mp + Vector3(0.82, 0.94, -0.44)
	k.call("cyl", "bm.iron.dark",   lp + Vector3(0, 0.04, 0), 0.16, 0.08, 10, false)
	k.call("cyl", "bm.kradz.glow",  lp + Vector3(0, 0.22, 0), 0.11, 0.28, 10, false)
	k.call("cyl", "bm.iron.dark",   lp + Vector3(0, 0.38, 0), 0.15, 0.06, 10, false)
	for li in 3:
		var la := float(li) * TAU / 3.0
		k.call("rod", "bm.iron.dark", lp + Vector3(cos(la) * 0.13, 0.05, sin(la) * 0.13), lp + Vector3(cos(la) * 0.13, 0.38, sin(la) * 0.13), 0.012, 0.012, 4, true)


## Z7 HERO: Cairn Hall Notched Black-Slate Dead-Tally Rack with Tablet #19 & Solitary Wildcat's Feather!
static func cairn_dead_tally_shrine(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "bm.drystone", pos + Vector3(0, 0.42, 0), Vector3(1.42, 0.84, 5.40), true)
	k.call("bx", "bm.kerb",     pos + Vector3(0, 0.88, 0), Vector3(1.52, 0.12, 5.56), false)
	for ti in 9:
		var tz := -2.10 + float(ti) * 0.525
		var is_19 := (ti == 4)
		var th := 0.94 if is_19 else (0.64 + float((ti * 3) % 3) * 0.10)
		var tx := pos.x + (0.04 if is_19 else 0.18)
		k.call("bx", "bm.tablet", Vector3(tx, pos.y + 0.94 + th * 0.5, pos.z + tz), Vector3(0.10, th, 0.36), false)
		for ni in 3:
			k.call("bx", "bm.lime.white", Vector3(tx - 0.06, pos.y + 1.10 + float(ni) * 0.14, pos.z + tz), Vector3(0.02, 0.03, 0.22), false)
		if is_19:
			var r := 0.125
			for ci in 10:
				var a0 := float(ci) * TAU / 10.0
				var a1 := float(ci + 1) * TAU / 10.0
				k.call("rod", "bm.lime.ochre",
					Vector3(tx - 0.07, pos.y + 1.66 + sin(a0) * r, pos.z + tz + cos(a0) * r),
					Vector3(tx - 0.07, pos.y + 1.66 + sin(a1) * r, pos.z + tz + cos(a1) * r), 0.019, 0.019, 5, true)
			# Exact matching white/white/crimson 3-bar Peg #19 detective badge (locks triad across Shots 05 -> 08 -> 16!)
			k.call("bx", "bm.lime.white", Vector3(tx - 0.07, pos.y + 1.44, pos.z + tz), Vector3(0.03, 0.045, 0.28), false)
			k.call("bx", "bm.lime.white", Vector3(tx - 0.07, pos.y + 1.32, pos.z + tz), Vector3(0.03, 0.045, 0.28), false)
			k.call("bx", "bm.chalk.red",  Vector3(tx - 0.07, pos.y + 1.20, pos.z + tz), Vector3(0.03, 0.055, 0.28), false)
			# Prominent angled crimson-and-white barred Wildcat's Feather propped cleanly beside Tablet #19 so its silhouette reads from the ring!
			var fp := Vector3(pos.x - 0.46, pos.y + 1.02, pos.z + tz + 0.18)
			k.call("bx",  "bm.slate.d",   fp + Vector3(0.0, -0.02, 0.0), Vector3(0.38, 0.06, 0.88), false)
			k.call("rod", "bm.bone",      fp + Vector3(-0.08, 0.03, -0.44), fp + Vector3(0.14, 0.36, 0.46), 0.026, 0.012, 6, true)
			k.call("rod", "bm.feather",   fp + Vector3(-0.04, 0.08, -0.30), fp + Vector3(0.12, 0.34, 0.44), 0.115, 0.036, 8, true)
			k.call("bx",  "bm.lime.white",fp + Vector3(0.02, 0.18, -0.06), Vector3(0.18, 0.09, 0.18), false)
			k.call("bx",  "bm.chalk.red", fp + Vector3(0.08, 0.27,  0.22), Vector3(0.20, 0.09, 0.22), false)
		elif ti % 2 == 0:
			# Small smooth memorial cairn pebble offerings along the altar ledge
			k.call("boulder", "bm.slate.pale", Vector3(pos.x - 0.38, pos.y + 1.00, pos.z + tz), 0.11, 0.10, ti, false)
	# Twin quiet tallow vigil dishes flanking the ledge
	for vz: float in [-1.45, 1.55]:
		k.call("cyl", "bm.slate.d", pos + Vector3(-0.46, 1.00, vz), 0.20, 0.12, 10, false)
		k.call("cyl", "bm.tallow",  pos + Vector3(-0.46, 1.12, vz), 0.08, 0.14, 8, false)


## Z8 HERO: Winterings Traveller Spoked Bow-Top Vardo Wagon with Smooth Curved Vaulted Canopy!
static func winterings_vardo_wagon(k: RefCounted, pos: Vector3, yaw := 0.0, body_key := "bm.vardo.green") -> void:
	var cs := cos(yaw); var sn := sin(yaw)
	var xf := func(lx: float, ly: float, lz: float) -> Vector3:
		return pos + Vector3(lx * cs - lz * sn, ly, lx * sn + lz * cs)
	k.call("bx", "bm.timber.smoke", xf.call(0.0, 0.88, 0.0), Vector3(2.10, 0.18, 4.10), true)
	for sx: float in [-1.18, 1.18]:
		for sz: float in [-1.38, 1.38]:
			var wc: Vector3 = xf.call(sx, 0.68, sz)
			var w_r := 0.66
			for si in 10:
				var a0 := float(si) * TAU / 10.0
				var a1 := float(si + 1) * TAU / 10.0
				var p0: Vector3 = wc + Vector3(-sn * cos(a0) * w_r, sin(a0) * w_r, cs * cos(a0) * w_r)
				var p1: Vector3 = wc + Vector3(-sn * cos(a1) * w_r, sin(a1) * w_r, cs * cos(a1) * w_r)
				k.call("rod", "bm.iron.dark", p0, p1, 0.044, 0.044, 6, true)
				if si % 2 == 0:
					k.call("rod", "bm.oak", wc, p0, 0.024, 0.022, 5, true)
	k.call("bx", body_key,        xf.call(0.0, 1.56, -0.10), Vector3(2.08, 1.18, 3.60), true)
	k.call("bx", "bm.lime.ochre", xf.call(0.0, 1.58, -0.10), Vector3(2.16, 0.14, 3.66), false)
	k.call("bx", "bm.vardo.red",  xf.call(0.0, 2.08, -0.10), Vector3(2.14, 0.16, 3.64), false)
	# Smooth 10-segment vaulted bow-top curved canvas canopy (true barrel arch, zero blocky stair-steps!)
	var segs := 10
	var rx := 1.14; var ry := 1.12; var y_base := 2.15; var z0 := -2.02; var z1 := 1.82
	for si in segs:
		var a0 := float(si) * PI / float(segs)
		var a1 := float(si + 1) * PI / float(segs)
		var p00: Vector3 = xf.call(cos(a0) * rx, y_base + sin(a0) * ry, z0)
		var p10: Vector3 = xf.call(cos(a1) * rx, y_base + sin(a1) * ry, z0)
		var p11: Vector3 = xf.call(cos(a1) * rx, y_base + sin(a1) * ry, z1)
		var p01: Vector3 = xf.call(cos(a0) * rx, y_base + sin(a0) * ry, z1)
		var am := (a0 + a1) * 0.5
		var n_out := Vector3(cos(am) * cs, sin(am), cos(am) * sn).normalized()
		var ckey := "bm.wool.ochre" if (si == 4 or si == 5) else "bm.canvas"
		k.call("quad", ckey, p00, p01, p11, p10, n_out)
		k.call("quad", "bm.timber", p00, p10, p11, p01, -n_out)
	# Front & rear curved canvas tympana closing the bow-top canopy cleanly
	for z_cap: float in [z0, z1]:
		var no_z := Vector3(-sn, 0.0, cs) if z_cap == z1 else Vector3(sn, 0.0, -cs)
		var pc: Vector3 = xf.call(0.0, y_base, z_cap)
		for si in segs:
			var a0 := float(si) * PI / float(segs)
			var a1 := float(si + 1) * PI / float(segs)
			var pa: Vector3 = xf.call(cos(a0) * rx, y_base + sin(a0) * ry, z_cap)
			var pb: Vector3 = xf.call(cos(a1) * rx, y_base + sin(a1) * ry, z_cap)
			k.call("quad", body_key, pc, pa, pb, pc.lerp(pb, 0.01), no_z)
	# Rear porch steps, chimney stove-pipe, front cob hitch shafts & burnished copper kettle!
	k.call("bx",  "bm.oak",       xf.call(0.0, 0.56, 2.08), Vector3(1.10, 0.16, 0.48), false)
	k.call("cyl", "bm.iron.dark", xf.call(0.68, 3.38, -1.25), 0.08, 1.10, 8, false)
	for shx: float in [-0.56, 0.56]:
		k.call("rod", "bm.oak", xf.call(shx, 0.88, -2.05), xf.call(shx * 0.86, 0.88, -3.75), 0.045, 0.038, 6, true)
	k.call("cyl", "bm.copper", xf.call(0.76, 1.38, 1.82), 0.19, 0.26, 10, false)


## Z8: Open-Entry Curved Hazel-Hoop Canvas Bender Tent with Tied-Back Wool Flaps, Glowing Camp Lantern, Stakes & Guy-Lines!
static func traveller_bender_tent(k: RefCounted, pos: Vector3, with_fire := true) -> void:
	var segs := 10
	var rx := 1.72; var ry := 1.94; var z0 := -1.55; var z1 := 1.55
	# Smooth curved vaulted canvas dome shell over bent hazel-wood hoops (3 cm real canvas thickness -> zero coplanar!)
	for si in segs:
		var a0 := float(si) * PI / float(segs)
		var a1 := float(si + 1) * PI / float(segs)
		var p00 := pos + Vector3(cos(a0) * rx, sin(a0) * ry, z0)
		var p10 := pos + Vector3(cos(a1) * rx, sin(a1) * ry, z0)
		var p11 := pos + Vector3(cos(a1) * rx, sin(a1) * ry, z1)
		var p01 := pos + Vector3(cos(a0) * rx, sin(a0) * ry, z1)
		var i00 := pos + Vector3(cos(a0) * (rx - 0.04), sin(a0) * (ry - 0.04), z0)
		var i10 := pos + Vector3(cos(a1) * (rx - 0.04), sin(a1) * (ry - 0.04), z0)
		var i11 := pos + Vector3(cos(a1) * (rx - 0.04), sin(a1) * (ry - 0.04), z1)
		var i01 := pos + Vector3(cos(a0) * (rx - 0.04), sin(a0) * (ry - 0.04), z1)
		var am := (a0 + a1) * 0.5
		var n_out := Vector3(cos(am), sin(am), 0.0).normalized()
		var ckey := "bm.wool.red" if (si == 4 or si == 5) else ("bm.wool.ochre" if (si == 3 or si == 6) else "bm.canvas")
		k.call("quad", ckey, p00, p01, p11, p10, n_out)
		k.call("quad", "bm.hide.dark", i00, i10, i11, i01, -n_out)
	# Rear South (z1) warm patchwork canvas end-wall; FRONT North (z0) INVITING OPEN DOORWAY ARCH with tied-back wool flaps!
	var pc_b := pos + Vector3(0, 0.05, z1)
	for si in segs:
		var a0 := float(si) * PI / float(segs)
		var a1 := float(si + 1) * PI / float(segs)
		var ekey := "bm.wool.ochre" if (si == 4 or si == 5) else "bm.canvas"
		k.call("quad", ekey, pc_b, pos + Vector3(cos(a1) * rx, sin(a1) * ry, z1), pos + Vector3(cos(a0) * rx, sin(a0) * ry, z1), pc_b + Vector3(0, 0.01, 0), Vector3(0, 0, 1))
	# Tied-back angled crimson & teal doorway canvas flaps on North entrance (z0) + hemp tie-back cords!
	for sx: float in [-1.0, 1.0]:
		var fkey := "bm.wool.teal" if sx < 0.0 else "bm.wool.red"
		k.call("bx", fkey, pos + Vector3(sx * 1.18, 0.72, z0 - 0.08), Vector3(0.68, 1.28, 0.12), false)
		k.call("rod", "bm.hemp", pos + Vector3(sx * 1.50, 0.76, z0 - 0.10), pos + Vector3(sx * 0.90, 0.72, z0 - 0.14), 0.022, 0.022, 5, true)
	# Warm glowing hanging brass camp lantern & cozy layered wool sleeping-pallet visible right inside the open arch!
	k.call("rod", "bm.iron.dark", pos + Vector3(0, ry - 0.04, z0 + 0.42), pos + Vector3(0, 1.48, z0 + 0.42), 0.014, 0.014, 5, true)
	k.call("cyl", "bm.bronze",    pos + Vector3(0, 1.48, z0 + 0.42), 0.12, 0.05, 8, false)
	k.call("cyl", "bm.tallow",    pos + Vector3(0, 1.34, z0 + 0.42), 0.08, 0.22, 8, false)
	k.call("bx",  "bm.timber.smoke", pos + Vector3(0, 0.08, 0.0), Vector3(2.40, 0.16, 2.50), true)
	k.call("bx",  "bm.wool.red",     pos + Vector3(0, 0.22, 0.15), Vector3(1.85, 0.14, 1.95), false)
	k.call("cyl", "bm.wool.ochre",   pos + Vector3(0, 0.36, 0.78), 0.18, 1.35, 8, false)
	# Exposed arched hazel-wood ribs hugging exterior canvas + pitched wooden tent stakes & taut hemp guy-lines on BOTH flanks!
	for zi: float in [-1.45, -0.48, 0.48, 1.45]:
		var pts := PackedVector3Array()
		for i in 11:
			var a := float(i) * PI / 10.0
			pts.append(pos + Vector3(cos(a) * (rx + 0.04), sin(a) * (ry + 0.04), zi))
		k.call("tube", "bm.timber", pts, 0.040, 6, true)
	for gz: float in [-1.25, 0.0, 1.25]:
		for sx_g: float in [-1.0, 1.0]:
			var eaves_pt := pos + Vector3(sx_g * (rx - 0.18), 1.04, gz)
			var stake_bot := pos + Vector3(sx_g * (rx + 0.92), 0.0, gz)
			var stake_top := pos + Vector3(sx_g * (rx + 1.04), 0.36, gz)
			k.call("rod", "bm.oak",  stake_bot, stake_top, 0.036, 0.026, 5, true)
			k.call("rod", "bm.hemp", eaves_pt, stake_top - Vector3(sx_g * 0.04, 0.08, 0.0), 0.016, 0.016, 5, true)
	# Stacked firewood & fodder sack beside tent
	for wi in 3:
		k.call("rod", "bm.timber.smoke", pos + Vector3(-2.35, 0.10 + float(wi) * 0.12, -0.5), pos + Vector3(-2.35, 0.10 + float(wi) * 0.12, 0.5), 0.08, 0.08, 6, true)
	k.call("cyl", "bm.sack", pos + Vector3(2.35, 0.34, 0.4), 0.30, 0.68, 10, true)
	if with_fire:
		var fp := pos + Vector3(0, 0, 3.25)
		k.call("cyl", "bm.boulder", fp + Vector3(0, 0.16, 0), 0.90, 0.32, 10, true)
		peat_fire_cluster(k, fp + Vector3(0, 0.16, 0), 0.68)
		var ap := fp + Vector3(0, 1.48, 0)
		for ti in 3:
			var ang := float(ti) * TAU / 3.0
			k.call("rod", "bm.iron.dark", fp + Vector3(cos(ang) * 0.86, 0.05, sin(ang) * 0.86), ap, 0.030, 0.024, 6, true)
		k.call("cyl", "bm.copper", fp + Vector3(0, 0.80, 0), 0.27, 0.26, 10, false)


## Z8: Organic Sculpted Traveller Cob / Pony (tapered equine muzzle, pointed ears, leather halter, draped saddle-cloth & feathered hooves — ZERO BoxMesh bricks!).
static func make_sculpted_cob(parent: Node3D, pos: Vector3, yaw: float, lmask: int, piebald := false) -> Dictionary:
	var root := Node3D.new()
	root.name = "FairfellCob"
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	var m_coat := StandardMaterial3D.new()
	m_coat.albedo_color = Color(0.88, 0.85, 0.80) if piebald else Color(0.46, 0.24, 0.13)
	m_coat.roughness = 0.78
	var m_patch := StandardMaterial3D.new()
	m_patch.albedo_color = Color(0.16, 0.13, 0.11) if piebald else Color(0.14, 0.10, 0.08)
	m_patch.roughness = 0.84
	var m_snout := StandardMaterial3D.new()
	m_snout.albedo_color = Color(0.32, 0.27, 0.25) if piebald else Color(0.24, 0.16, 0.12)
	m_snout.roughness = 0.72
	var m_tack := StandardMaterial3D.new()
	m_tack.albedo_color = Color(0.26, 0.14, 0.07)
	m_tack.roughness = 0.56
	var m_blk := StandardMaterial3D.new()
	m_blk.albedo_color = Color(0.76, 0.20, 0.15) if piebald else Color(0.16, 0.46, 0.50)
	m_blk.roughness = 0.80
	var m_trim := StandardMaterial3D.new()
	m_trim.albedo_color = Color(0.84, 0.66, 0.24)
	m_trim.roughness = 0.74
	var m_eye := StandardMaterial3D.new()
	m_eye.albedo_color = Color(0.05, 0.04, 0.04)
	m_eye.roughness = 0.16
	var m_feather := StandardMaterial3D.new()
	m_feather.albedo_color = Color(0.86, 0.82, 0.75) if piebald else Color(0.22, 0.14, 0.09)
	m_feather.roughness = 0.88

	var add_m := func(p: Node3D, msh: Mesh, p_loc: Vector3, rot: Vector3, scl: Vector3, mat: Material) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = msh; mi.position = p_loc; mi.rotation = rot; mi.scale = scl
		mi.material_override = mat; mi.layers = lmask; p.add_child(mi)

	# Muscular highland cob barrel + rounded shoulder chest & hindquarters croup
	var bm := CapsuleMesh.new(); bm.radius = 0.34; bm.height = 1.44; bm.radial_segments = 12
	add_m.call(root, bm, Vector3(0, 1.05, 0.0), Vector3(PI * 0.5, 0, 0), Vector3(0.96, 1.0, 1.02), m_coat)
	var sp_chest := SphereMesh.new(); sp_chest.radius = 0.35; sp_chest.height = 0.70; sp_chest.radial_segments = 12; sp_chest.rings = 8
	add_m.call(root, sp_chest, Vector3(0, 1.06,  0.42), Vector3.ZERO, Vector3(0.96, 1.04, 1.04), m_coat)
	add_m.call(root, sp_chest, Vector3(0, 1.08, -0.44), Vector3.ZERO, Vector3(1.00, 1.04, 1.08), m_patch if piebald else m_coat)
	if piebald:
		add_m.call(root, sp_chest, Vector3(0.10, 1.12, 0.24), Vector3.ZERO, Vector3(0.86, 0.88, 0.90), m_patch)

	# Curved draped Traveller woven saddle-blanket hugging the barrel + sculpted leather riding saddle (ZERO flat cube!)
	var bl_cyl := CylinderMesh.new(); bl_cyl.top_radius = 0.365; bl_cyl.bottom_radius = 0.365; bl_cyl.height = 0.62; bl_cyl.radial_segments = 14
	add_m.call(root, bl_cyl, Vector3(0, 1.08, -0.02), Vector3(PI * 0.5, 0, 0), Vector3(0.98, 1.0, 1.02), m_blk)
	var tr_cyl := CylinderMesh.new(); tr_cyl.top_radius = 0.368; tr_cyl.bottom_radius = 0.368; tr_cyl.height = 0.50; tr_cyl.radial_segments = 14
	add_m.call(root, tr_cyl, Vector3(0, 1.08, -0.02), Vector3(PI * 0.5, 0, 0), Vector3(0.98, 1.0, 1.02), m_trim)
	var bl_in := CylinderMesh.new(); bl_in.top_radius = 0.371; bl_in.bottom_radius = 0.371; bl_in.height = 0.42; bl_in.radial_segments = 14
	add_m.call(root, bl_in, Vector3(0, 1.08, -0.02), Vector3(PI * 0.5, 0, 0), Vector3(0.98, 1.0, 1.02), m_blk)
	var sad_seat := CapsuleMesh.new(); sad_seat.radius = 0.16; sad_seat.height = 0.50; sad_seat.radial_segments = 10
	add_m.call(root, sad_seat, Vector3(0, 1.38, -0.02), Vector3(PI * 0.5, 0, 0), Vector3(1.18, 1.0, 0.55), m_tack)
	var sp_pom := SphereMesh.new(); sp_pom.radius = 0.13; sp_pom.height = 0.24; sp_pom.radial_segments = 10; sp_pom.rings = 6
	add_m.call(root, sp_pom, Vector3(0, 1.44,  0.18), Vector3.ZERO, Vector3(1.22, 0.72, 0.65), m_tack)
	add_m.call(root, sp_pom, Vector3(0, 1.45, -0.22), Vector3.ZERO, Vector3(1.30, 0.78, 0.68), m_tack)

	# Arched muscular cob neck + throatlatch blend
	var nm := CylinderMesh.new(); nm.top_radius = 0.14; nm.bottom_radius = 0.24; nm.height = 0.64; nm.radial_segments = 10
	add_m.call(root, nm, Vector3(0, 1.38, 0.62), Vector3(0.58, 0, 0), Vector3(0.86, 1.0, 1.06), m_coat)
	var sp_poll := SphereMesh.new(); sp_poll.radius = 0.155; sp_poll.height = 0.30; sp_poll.radial_segments = 10; sp_poll.rings = 6
	add_m.call(root, sp_poll, Vector3(0, 1.66, 0.84), Vector3.ZERO, Vector3(0.86, 1.0, 1.08), m_patch if piebald else m_coat)

	# Sculpted organic equine head: cranium -> tapered muzzle -> soft snout + pointed ears + glass eyes + leather halter!
	var muz := CylinderMesh.new(); muz.top_radius = 0.072; muz.bottom_radius = 0.138; muz.height = 0.42; muz.radial_segments = 10
	add_m.call(root, muz, Vector3(0, 1.54, 1.02), Vector3(2.04, 0, 0), Vector3(0.86, 1.0, 1.0), m_patch if piebald else m_coat)
	var snt := SphereMesh.new(); snt.radius = 0.082; snt.height = 0.15; snt.radial_segments = 8; snt.rings = 6
	add_m.call(root, snt, Vector3(0, 1.44, 1.18), Vector3.ZERO, Vector3(0.92, 0.88, 1.05), m_snout)
	var ear := CylinderMesh.new(); ear.top_radius = 0.012; ear.bottom_radius = 0.040; ear.height = 0.17; ear.radial_segments = 7
	add_m.call(root, ear, Vector3(-0.082, 1.83, 0.84), Vector3(0.18, 0,  0.22), Vector3.ONE, m_patch)
	add_m.call(root, ear, Vector3( 0.082, 1.83, 0.84), Vector3(0.18, 0, -0.22), Vector3.ONE, m_patch)
	var eye_m := SphereMesh.new(); eye_m.radius = 0.025; eye_m.height = 0.05; eye_m.radial_segments = 6; eye_m.rings = 4
	add_m.call(root, eye_m, Vector3(-0.112, 1.67, 0.91), Vector3.ZERO, Vector3.ONE, m_eye)
	add_m.call(root, eye_m, Vector3( 0.112, 1.67, 0.91), Vector3.ZERO, Vector3.ONE, m_eye)
	# Leather halter noseband & browband
	var nose_band := CylinderMesh.new(); nose_band.top_radius = 0.095; nose_band.bottom_radius = 0.095; nose_band.height = 0.036; nose_band.radial_segments = 10
	add_m.call(root, nose_band, Vector3(0, 1.49, 1.10), Vector3(2.04, 0, 0), Vector3(0.90, 1.0, 1.02), m_tack)
	var crown_band := CylinderMesh.new(); crown_band.top_radius = 0.148; crown_band.bottom_radius = 0.148; crown_band.height = 0.034; crown_band.radial_segments = 10
	add_m.call(root, crown_band, Vector3(0, 1.68, 0.82), Vector3(1.15, 0, 0), Vector3(0.88, 1.0, 1.02), m_tack)

	# Layered thick cob mane crest & full sweeping horsehair tail
	var mane_cap := CapsuleMesh.new(); mane_cap.radius = 0.052; mane_cap.height = 0.28; mane_cap.radial_segments = 7
	for mi_i in 4:
		var t_m := float(mi_i) / 3.0
		add_m.call(root, mane_cap, Vector3(0, lerpf(1.36, 1.74, t_m), lerpf(0.38, 0.74, t_m)), Vector3(0.62, 0, 0), Vector3(0.85, 1.0, 1.15), m_patch)
	var t_dock := CylinderMesh.new(); t_dock.top_radius = 0.048; t_dock.bottom_radius = 0.078; t_dock.height = 0.34; t_dock.radial_segments = 8
	add_m.call(root, t_dock, Vector3(0, 1.10, -0.78), Vector3(-0.55, 0, 0), Vector3.ONE, m_patch)
	var t_plume := CapsuleMesh.new(); t_plume.radius = 0.082; t_plume.height = 0.68; t_plume.radial_segments = 8
	add_m.call(root, t_plume, Vector3(0, 0.74, -0.88), Vector3(-0.14, 0, 0), Vector3(0.92, 1.0, 1.05), m_patch)

	# Articulated smooth cob legs: muscular upper leg -> knee joint -> cannon -> classic feathered fetlock -> dark hoof!
	var legs: Array[Node3D] = []
	var leg_up := CylinderMesh.new(); leg_up.top_radius = 0.092; leg_up.bottom_radius = 0.060; leg_up.height = 0.44; leg_up.radial_segments = 12
	var leg_kn := SphereMesh.new(); leg_kn.radius = 0.060; leg_kn.height = 0.12; leg_kn.radial_segments = 10; leg_kn.rings = 6
	var leg_lo := CylinderMesh.new(); leg_lo.top_radius = 0.054; leg_lo.bottom_radius = 0.046; leg_lo.height = 0.34; leg_lo.radial_segments = 12
	var leg_ft := CylinderMesh.new(); leg_ft.top_radius = 0.050; leg_ft.bottom_radius = 0.078; leg_ft.height = 0.15; leg_ft.radial_segments = 12
	var leg_hf := CylinderMesh.new(); leg_hf.top_radius = 0.058; leg_hf.bottom_radius = 0.068; leg_hf.height = 0.07; leg_hf.radial_segments = 12
	for lp: Vector3 in [Vector3(-0.22, 0.86, 0.48), Vector3(0.22, 0.86, 0.48), Vector3(-0.22, 0.86, -0.48), Vector3(0.22, 0.86, -0.48)]:
		var piv := Node3D.new(); piv.position = lp; root.add_child(piv)
		add_m.call(piv, leg_up, Vector3(0, -0.22, 0), Vector3.ZERO, Vector3.ONE, m_coat)
		add_m.call(piv, leg_kn, Vector3(0, -0.43, 0), Vector3.ZERO, Vector3.ONE, m_coat)
		add_m.call(piv, leg_lo, Vector3(0, -0.60, 0), Vector3.ZERO, Vector3.ONE, m_coat)
		add_m.call(piv, leg_ft, Vector3(0, -0.76, 0), Vector3.ZERO, Vector3.ONE, m_feather)
		add_m.call(piv, leg_hf, Vector3(0, -0.825, 0), Vector3.ZERO, Vector3.ONE, m_patch)
		legs.append(piv)
	return {"root": root, "legs": legs}


## Z8/Exterior: Crisp Bristling 3,653 m Highland Tussock Sedge, Wind-Bent Heather Twigs & Frost-Split Scree (ZERO smooth mushroom domes!).
static func alpine_flora_tuft(k: RefCounted, pos: Vector3, scale_f := 1.0, seed_i := 0) -> void:
	var a0 := float(seed_i) * 1.618
	# Basal angular frost-shattered slate scree rocks anchoring the tussock
	k.call("boulder", "bm.boulder", pos + Vector3(cos(a0) * 0.14 * scale_f, 0.10 * scale_f, sin(a0) * 0.14 * scale_f), 0.30 * scale_f, 0.22 * scale_f, seed_i + 3, false)
	if seed_i % 2 == 0:
		k.call("boulder", "bm.slate.d", pos + Vector3(-cos(a0) * 0.22 * scale_f, 0.07 * scale_f, -sin(a0) * 0.22 * scale_f), 0.20 * scale_f, 0.14 * scale_f, seed_i + 11, false)
	# 7 radiating bristling tapered sedge grass blades & gnarly heather stems leaning slightly leeward!
	for bi in 7:
		var ang := a0 + float(bi) * TAU / 7.0 + float((seed_i + bi) % 3) * 0.16
		var reach := (0.28 + float((bi * 3) % 4) * 0.09) * scale_f
		var ht := (0.34 + float((bi * 5) % 4) * 0.11) * scale_f
		var tip := pos + Vector3(cos(ang) * reach + 0.08 * scale_f, ht, sin(ang) * reach)
		var fkey := "bm.turf" if bi % 3 == 0 else ("bm.hemp" if bi % 3 == 1 else "bm.timber.smoke")
		k.call("rod", fkey, pos + Vector3(cos(ang) * 0.05, 0.02, sin(ang) * 0.05), tip, 0.038 * scale_f, 0.008 * scale_f, 4, true)


## Z8: Canonical 2.4 m Striped Dalab Pack-Lizard (sweeping tail, ochre flank stripes, crested head, splayed clawed legs & caravan panniers!).
static func dalab_pack_lizard(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var cs := cos(yaw); var sn := sin(yaw)
	var xf := func(lx: float, ly: float, lz: float) -> Vector3:
		return pos + Vector3(lx * cs - lz * sn, ly, lx * sn + lz * cs)
	# Continuous sweeping scaly reptile spine: tail tip -> tail root -> broad belly -> shoulder -> raised reptilian snout (2.8 m overall!)
	var spine := PackedVector3Array([
		xf.call( 0.24, 0.14, -1.78),
		xf.call( 0.08, 0.28, -1.16),
		xf.call( 0.00, 0.56, -0.58),
		xf.call( 0.00, 0.72,  0.04),
		xf.call( 0.00, 0.70,  0.64),
		xf.call( 0.00, 0.86,  1.06),
		xf.call( 0.00, 0.84,  1.44),
	])
	k.call("tube", "bm.lizard.skin", spine, [0.04, 0.14, 0.28, 0.40, 0.34, 0.22, 0.11], 10, true)
	# Dorsal bone crest spines & bold golden-ochre Dalab pack-lizard zebra flank stripes!
	for ds_i in 6:
		var dz := -0.78 + float(ds_i) * 0.36
		var dy := 0.96 if absf(dz) < 0.5 else 0.82
		k.call("rod", "bm.lime.ochre", xf.call(-0.34, dy - 0.16, dz), xf.call(0.34, dy - 0.16, dz), 0.075, 0.075, 6, true)
		k.call("bx",  "bm.bone",       xf.call(0.0, dy + 0.10, dz), Vector3(0.08, 0.16, 0.14), false)
	# Sculpted brow ridges & dark eyes on the reptilian skull
	for ex: float in [-0.14, 0.14]:
		k.call("cyl", "bm.lime.ochre", xf.call(ex, 0.94, 1.16), 0.055, 0.08, 6, false)
		k.call("cyl", "bm.iron.dark",  xf.call(ex * 1.15, 0.93, 1.20), 0.032, 0.06, 6, false)
	# Woven Dalab caravan saddle-cloth, twin strapped salt/spice panniers & leather harness girths!
	k.call("bx", "bm.wool.red", xf.call(0.0, 0.96, 0.02), Vector3(0.86, 0.18, 0.92), false)
	for sx: float in [-0.54, 0.54]:
		k.call("bx", "bm.sack",      xf.call(sx, 0.80, 0.02), Vector3(0.38, 0.54, 0.88), true)
		k.call("bx", "bm.hide.dark", xf.call(sx, 0.80, 0.02), Vector3(0.42, 0.10, 0.92), false)
		k.call("bx", "bm.salt",      xf.call(sx, 1.12, 0.02), Vector3(0.28, 0.22, 0.56), false)
	# 4 Splayed muscular lizard legs (upper thigh angling outward -> knee -> sturdy lower foreleg -> clawed feet!)
	for lp: Array in [[-1.0, 0.54], [1.0, 0.54], [-1.0, -0.44], [1.0, -0.44]]:
		var side: float = lp[0]; var lz: float = lp[1]
		var hip: Vector3  = xf.call(side * 0.24, 0.62, lz)
		var knee: Vector3 = xf.call(side * 0.56, 0.44, lz + 0.08)
		var foot: Vector3 = xf.call(side * 0.58, 0.06, lz + 0.14)
		k.call("rod", "bm.lizard.skin", hip, knee, 0.13, 0.10, 7, true)
		k.call("rod", "bm.lizard.skin", knee, foot, 0.095, 0.078, 7, true)
		k.call("bx",  "bm.hide.dark",   foot + Vector3(0, 0.02, 0), Vector3(0.22, 0.08, 0.26), false)


## Z8: Canonically Unnamed Fellgang Rim-Herd Beast (thick layered shaggy highland fleece, humped shoulders, sweeping curved horns — NEVER named!).
static func unnamed_rim_herd_beast(k: RefCounted, pos: Vector3, yaw := 0.0, scale_f := 1.0) -> void:
	var cs := cos(yaw); var sn := sin(yaw)
	var xf := func(lx: float, ly: float, lz: float) -> Vector3:
		return pos + Vector3((lx * cs - lz * sn) * scale_f, ly * scale_f, (lx * sn + lz * cs) * scale_f)
	# Heavy shaggy humped highland barrel & lowered browsing head
	var torso := PackedVector3Array([
		xf.call(0.0, 0.88, -0.78),
		xf.call(0.0, 1.02, -0.10),
		xf.call(0.0, 1.18,  0.48),
		xf.call(0.0, 0.98,  0.96),
		xf.call(0.0, 0.78,  1.22),
	])
	k.call("tube", "bm.herd.coat", torso, [0.34 * scale_f, 0.50 * scale_f, 0.52 * scale_f, 0.30 * scale_f, 0.17 * scale_f], 10, true)
	# Layered shaggy fleece skirt hanging down flanks & thick woolly shoulder cape (unmistakable shaggy highland silhouette!)
	var skirt := PackedVector3Array([
		xf.call(0.0, 0.68, -0.64),
		xf.call(0.0, 0.72,  0.02),
		xf.call(0.0, 0.78,  0.56),
	])
	k.call("tube", "bm.hide.dark", skirt, [0.32 * scale_f, 0.46 * scale_f, 0.44 * scale_f], 8, true)
	# Dark muzzle, bushy hanging tail & wide outward-sweeping curved pale-bone highland horns!
	k.call("rod", "bm.herd.coat", xf.call(0.0, 0.88, -0.82), xf.call(0.0, 0.42, -0.96), 0.08 * scale_f, 0.11 * scale_f, 6, true)
	for sx: float in [-1.0, 1.0]:
		var hp := PackedVector3Array([
			xf.call(sx * 0.16, 1.06, 0.92),
			xf.call(sx * 0.44, 1.14, 0.98),
			xf.call(sx * 0.60, 1.32, 0.90),
			xf.call(sx * 0.54, 1.46, 0.82),
		])
		k.call("tube", "bm.bone", hp, [0.056 * scale_f, 0.042 * scale_f, 0.026 * scale_f, 0.012 * scale_f], 7, true)
		# Shaggy ear tuft below each horn base
		k.call("rod", "bm.herd.coat", xf.call(sx * 0.22, 0.98, 0.90), xf.call(sx * 0.36, 0.94, 0.88), 0.05 * scale_f, 0.02 * scale_f, 5, true)
	# 4 sturdy shaggy highland legs with distinct dark cloven hooves!
	for lp: Array in [[-0.28, 0.46], [0.28, 0.46], [-0.28, -0.48], [0.28, -0.48]]:
		k.call("rod", "bm.herd.coat", xf.call(float(lp[0]), 0.74, float(lp[1])), xf.call(float(lp[0]), 0.18, float(lp[1])), 0.11 * scale_f, 0.08 * scale_f, 7, true)
		k.call("cyl", "bm.iron.dark", xf.call(float(lp[0]), 0.08, float(lp[1])), 0.085 * scale_f, 0.16 * scale_f, 7, false)


## Tall Rim-Timber Lanternlobelia Street Post (cold-blue chill-lamps lighting square lanes!).
static func lanternlobelia_post(k: RefCounted, pos: Vector3, arm_dir := Vector3(1, 0, 0)) -> void:
	var ad := arm_dir.normalized()
	k.call("bx", "bm.kerb",         pos + Vector3(0, 0.22, 0), Vector3(0.72, 0.44, 0.72), true)
	k.call("bx", "bm.timber.smoke", pos + Vector3(0, 2.08, 0), Vector3(0.22, 3.74, 0.22), true)
	k.call("rod", "bm.iron.dark",   pos + Vector3(0, 3.66, 0), pos + ad * 0.90 + Vector3(0, 3.78, 0), 0.034, 0.028, 6, true)
	var lp := pos + ad * 0.86 + Vector3(0, 3.26, 0)
	k.call("rod", "bm.iron.dark",   pos + ad * 0.86 + Vector3(0, 3.76, 0), lp + Vector3(0, 0.24, 0), 0.018, 0.018, 5, true)
	k.call("cyl", "bm.lobelia.glow",lp, 0.16, 0.28, 10, false)
	k.call("cyl", "bm.iron.dark",   lp + Vector3(0, 0.18, 0), 0.22, 0.06, 8, false)
	k.call("cyl", "bm.iron.dark",   lp - Vector3(0, 0.18, 0), 0.19, 0.06, 8, false)


## Sculpted 3,653 m West Rift Rim Glaciated Basalt Escarpment & Alpine Massif (high-res smooth geological strata + crisp PBR basalt normals!).
static func _west_rift_massif(parent: Node3D, mat: Material, pos: Vector3, span_x: float, height: float, depth_z: float, seed_i: int, lmask: int, rot_y := 0.0, tone := 0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 96
	var nz := 36
	var h_hash := func(ix: int, iz: int) -> float:
		var v: float = sin(float(ix) * 12.9898 + float(iz) * 78.233 + float(seed_i) * 37.719) * 43758.5453
		return v - floorf(v)
	var vnoise := func(px: float, pz: float) -> float:
		var fx: float = floorf(px); var fz: float = floorf(pz)
		var tx: float = px - fx; var tz: float = pz - fz
		tx = tx * tx * (3.0 - 2.0 * tx); tz = tz * tz * (3.0 - 2.0 * tz)
		var ix0 := int(fx); var iz0 := int(fz)
		var a: float = float(h_hash.call(ix0, iz0)); var b: float = float(h_hash.call(ix0 + 1, iz0))
		var c: float = float(h_hash.call(ix0, iz0 + 1)); var d: float = float(h_hash.call(ix0 + 1, iz0 + 1))
		return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)
	var grid: Array = []
	for iz in range(nz + 1):
		var row: Array[Vector3] = []
		var vz := float(iz) / float(nz)
		var z_loc := (vz - 0.5) * depth_z
		var z_env := pow(maxf(0.0, sin(vz * PI)), 0.62)
		for ix in range(nx + 1):
			var vx := float(ix) / float(nx)
			var x_loc := (vx - 0.5) * span_x
			var x_env := pow(maxf(0.0, sin(vx * PI)), 0.34)
			var spine_z: float = 0.50 + 0.14 * sin(vx * TAU * 1.3 + float(seed_i)) + 0.08 * cos(vx * TAU * 2.9 - float(seed_i))
			var dist_sp: float = absf(vz - spine_z)
			var ridge_env: float = pow(maxf(0.0, 1.0 - dist_sp / 0.64), 1.18)
			# Broad glaciated highland massif shoulders & cirque saddles (organic peaks, zero needle spikes!)
			var p1: float = smoothstep(0.0, 1.0, clampf(1.18 - absf(vx - 0.22) * 2.9, 0.0, 1.0)) * (0.76 + 0.14 * float(h_hash.call(1, seed_i)))
			var p2: float = smoothstep(0.0, 1.0, clampf(1.22 - absf(vx - 0.52) * 2.5, 0.0, 1.0)) * (0.90 + 0.10 * float(h_hash.call(2, seed_i)))
			var p3: float = smoothstep(0.0, 1.0, clampf(1.16 - absf(vx - 0.80) * 3.0, 0.0, 1.0)) * (0.74 + 0.14 * float(h_hash.call(3, seed_i)))
			var base_h: float = maxf(p1, maxf(p2, p3))
			# Multi-octave glaciated alpine ridges, cirques & erosional gullies
			var r1: float = 1.0 - absf(float(vnoise.call(vx * 7.5 + float(seed_i), vz * 5.0)) * 2.0 - 1.0)
			var r2: float = 1.0 - absf(float(vnoise.call(vx * 16.0, vz * 10.5 + float(seed_i) * 0.7)) * 2.0 - 1.0)
			var r3: float = 1.0 - absf(float(vnoise.call(vx * 32.0 + float(seed_i) * 0.3, vz * 20.0)) * 2.0 - 1.0)
			var gully: float = float(vnoise.call(vx * 12.0 - float(seed_i), vz * 8.0)) * 0.12
			var fbm: float = pow(r1, 1.65) * 0.26 + pow(r2, 1.80) * 0.16 + pow(r3, 1.90) * 0.07 + gully
			var raw_h: float = maxf(0.0, (base_h * 0.74 + fbm) * x_env * maxf(z_env * 0.54, ridge_env))
			# Crisp weathered volcanic strata benches catching raking morning light
			var strata_bench: float = sin(raw_h * 26.0) * 0.030 * smoothstep(0.14, 0.82, raw_h)
			var y_loc: float = (raw_h + strata_bench) * height - 2.6
			if ix == 0 or ix == nx or iz == 0 or iz == nz:
				y_loc = -(10.0 + float(seed_i) * 0.65)
			row.append(Vector3(x_loc, y_loc, z_loc))
		grid.append(row)

	# Smooth vertex-averaged surface normals (ZERO flat-shaded origami triangle creases!)
	var norms: Array = []
	for iz in range(nz + 1):
		var nrow: Array[Vector3] = []
		for ix in range(nx + 1):
			var dx_v: Vector3 = (grid[iz][mini(nx, ix + 1)] as Vector3) - (grid[iz][maxi(0, ix - 1)] as Vector3)
			var dz_v: Vector3 = (grid[mini(nz, iz + 1)][ix] as Vector3) - (grid[maxi(0, iz - 1)][ix] as Vector3)
			var n_v := dz_v.cross(dx_v).normalized()
			if n_v.y < 0.0:
				n_v = -n_v
			nrow.append(n_v)
		norms.append(nrow)

	# Crisp 3,653 m West Rift Rim Dsb +3 C Palette: autumn russet-olive talus -> misty charcoal-blue basalt cliffs -> snow-dusted alpine couloirs!
	var c_fell  := Color(0.28, 0.30, 0.19) if tone == 0 else (Color(0.24, 0.28, 0.28) if tone == 1 else Color(0.30, 0.36, 0.46))
	var c_slate := Color(0.22, 0.28, 0.38) if tone == 0 else (Color(0.26, 0.34, 0.46) if tone == 1 else Color(0.36, 0.46, 0.60))
	var c_crag  := Color(0.14, 0.19, 0.27) if tone == 0 else (Color(0.18, 0.25, 0.36) if tone == 1 else Color(0.28, 0.38, 0.52))
	var c_frost := Color(0.92, 0.96, 1.00)
	var sun_dir := Vector3(0.64, 0.46, 0.61).normalized()
	st.set_smooth_group(1)
	for iz in nz:
		for ix in nx:
			var tris := [[[iz, ix], [iz, ix + 1], [iz + 1, ix + 1]], [[iz, ix], [iz + 1, ix + 1], [iz + 1, ix]]]
			for tri: Array in tris:
				for idx: Array in tri:
					var vi: int = int(idx[0]); var vj: int = int(idx[1])
					var v: Vector3 = grid[vi][vj]
					var vn: Vector3 = (norms[vi][vj] as Vector3).normalized()
					var slope_up := clampf(vn.y, 0.0, 1.0)
					var sun_dot := clampf(vn.dot(sun_dir) * 0.5 + 0.5, 0.0, 1.0)
					var hn := clampf((v.y + 2.0) / maxf(1.0, height), 0.0, 1.0)
					var strata := 0.5 + 0.5 * sin(v.y * 0.56 + v.x * 0.030 + float(seed_i))
					var rock_c := c_crag.lerp(c_slate, strata * 0.78)
					var col := c_fell.lerp(rock_c, smoothstep(0.05, 0.28, hn))
					# Snow/frost gathers naturally on high shelves & couloirs while steep walls show basalt!
					var frost_k := smoothstep(0.38, 0.78, hn) * smoothstep(0.46, 0.76, slope_up)
					col = col.lerp(c_frost, clampf(frost_k * (0.88 if tone > 0 else 0.72), 0.0, 0.92))
					var shade := lerpf(0.46, 1.08, pow(sun_dot, 1.12))
					col = Color(col.r * shade, col.g * shade, col.b * lerpf(shade + 0.14, shade, sun_dot), 1.0)
					st.set_normal(vn)
					st.set_color(col)
					st.set_uv(Vector2(v.x * 0.04, v.y * 0.05 + v.z * 0.03))
					st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Sculpted 360-Degree West Rift Rim Highland Amphitheater, Craggy Scree-and-Tussock Fell Skirt, Organic Krummholz Scrub & Bedrock Outcrops!
static func build_rim_horizon(parent: Node3D, mats: RefCounted, lmask: int) -> Node3D:
	var sc := Node3D.new()
	sc.name = "BlakhedRimHorizon"
	parent.add_child(sc)
	var m_wall: Material = mats.call("mat", "bm.drystone")
	var m_roof: Material = mats.call("mat", "bm.turf.moss")
	var m_timb: Material = mats.call("mat", "bm.timber.smoke")
	var m_boul: Material = mats.call("mat", "bm.boulder")
	var m_pale: Material = mats.call("mat", "bm.slate.pale")
	var m_snow: Material = mats.call("mat", "bm.snow.drift")
	var m_pine := StandardMaterial3D.new()
	m_pine.albedo_color = Color(0.15, 0.23, 0.13)
	m_pine.albedo_texture = mats.call("tex", "ground.moss001", "albedo")
	m_pine.normal_enabled = true
	m_pine.normal_texture = mats.call("tex", "ground.moss001", "normal")
	m_pine.normal_scale = 1.25
	m_pine.roughness = 0.92
	m_pine.uv1_scale = Vector3(1.6, 1.6, 1.6)
	var m_pine_ol := StandardMaterial3D.new()
	m_pine_ol.albedo_color = Color(0.24, 0.28, 0.15)
	m_pine_ol.albedo_texture = mats.call("tex", "ground.moss001", "albedo")
	m_pine_ol.roughness = 0.94
	m_pine_ol.uv1_scale = Vector3(1.6, 1.6, 1.6)
	var m_heath_rus := StandardMaterial3D.new()
	m_heath_rus.albedo_color = Color(0.36, 0.25, 0.14)
	m_heath_rus.albedo_texture = mats.call("tex", "ground.turf.native", "albedo")
	m_heath_rus.roughness = 0.95
	m_heath_rus.uv1_scale = Vector3(1.4, 1.4, 1.4)

	# Triplanar PBR textured highland materials: [0] craggy scree/sedge/frost fell skirt, [1] inner basalt cliffs, [2] far alpine massifs!
	var strata_mats: Array[StandardMaterial3D] = []
	for ti in 3:
		var sm := StandardMaterial3D.new()
		sm.vertex_color_use_as_albedo = true
		sm.roughness = 0.95
		sm.metallic = 0.0
		sm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		sm.uv1_triplanar = true
		sm.uv1_world_triplanar = true
		if ti == 0:
			# Crisp rocky basalt-scree & alpine sedge relief breaking up the mid-ground hillside (ZERO smooth brown mud!)
			sm.albedo_texture = mats.call("tex", "stone.flag.basalt", "albedo")
			sm.normal_enabled = true
			sm.normal_texture = mats.call("tex", "stone.flag.basalt", "normal")
			sm.normal_scale = 2.40
			sm.uv1_scale = Vector3(0.14, 0.14, 0.14)
			sm.albedo_color = Color(1.62, 1.66, 1.64)
		else:
			sm.albedo_texture = mats.call("tex", "stone.flag.basalt", "albedo")
			sm.normal_enabled = true
			sm.normal_texture = mats.call("tex", "stone.flag.basalt", "normal")
			sm.normal_scale = 2.40
			sm.uv1_scale = Vector3(0.020, 0.020, 0.020)
			sm.albedo_color = Color(1.88, 2.02, 2.28) if ti == 1 else Color(1.80, 2.02, 2.40)
		strata_mats.append(sm)

	# 1. Rugged Glacial-Hummock Fell Skirt with Rocky Scree Fans, Olive Tussock & Sheltered Frost Pockets (ZERO bald smooth ramp!)
	var sk_st := SurfaceTool.new()
	sk_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	sk_st.set_smooth_group(1)
	var n_ang := 128
	var n_rad := 34
	var sk_grid: Array = []
	for ir in range(n_rad + 1):
		var ring_pts: Array[Vector3] = []
		var tr := float(ir) / float(n_rad)
		var r_scale := lerpf(1.0, 6.2, pow(tr, 1.35))
		for ia in range(n_ang + 1):
			var ang := float(ia) * TAU / float(n_ang)
			var cx := cos(ang); var cz := sin(ang)
			var px := 2.0 + cx * 52.0 * r_scale
			var pz := 24.0 + cz * 60.0 * r_scale
			var d_out := maxf(maxf(absf(px - 2.0) - 82.0, -70.0 - pz), pz - 118.0)
			var out_w := smoothstep(-4.0, 22.0, d_out)
			var hummock := (
				sin(px * 0.032 + pz * 0.024) * 3.1
				+ cos(px * 0.068 - pz * 0.055) * 1.85
				+ sin(px * 0.14 - pz * 0.12) * 0.95
				+ cos(px * 0.24 + pz * 0.21) * 0.42
			) * out_w
			var rise := pow(maxf(0.0, tr - 0.14) / 0.86, 1.48) * 21.5 * out_w
			var py := -0.36 + (0.28 + hummock + rise) * out_w
			ring_pts.append(Vector3(px, py, pz))
		sk_grid.append(ring_pts)
	var sk_norms: Array = []
	var sk_cols: Array = []
	var c_sedge  := Color(0.18, 0.24, 0.13)
	var c_russet := Color(0.24, 0.22, 0.16)
	var c_scree  := Color(0.24, 0.28, 0.36)
	var c_frost  := Color(0.76, 0.82, 0.88)
	var sk_sun   := Vector3(0.64, 0.46, 0.61).normalized()
	for ir in range(n_rad + 1):
		var tr := float(ir) / float(n_rad)
		var nr: Array[Vector3] = []
		var cr: Array[Color] = []
		for ia in range(n_ang + 1):
			var v: Vector3 = sk_grid[ir][ia]
			var va_r: Vector3 = sk_grid[mini(n_rad, ir + 1)][ia] - sk_grid[maxi(0, ir - 1)][ia]
			var va_a: Vector3 = sk_grid[ir][(ia + 1) % n_ang] - sk_grid[ir][(ia + n_ang - 1) % n_ang]
			var nrm := va_r.cross(va_a).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			var pat := 0.5 + 0.5 * sin(v.x * 0.052 + v.z * 0.044)
			var pat2 := 0.5 + 0.5 * cos(v.x * 0.13 - v.z * 0.11)
			var steep := clampf((1.0 - nrm.y) * 2.8, 0.0, 1.0)
			var rock_k := clampf(smoothstep(0.10, 0.62, tr) * 0.62 + steep * 0.78 + pat2 * 0.28, 0.0, 0.94)
			var col := c_sedge.lerp(c_russet, pat * 0.48).lerp(c_scree, rock_k)
			# High-altitude (+3 C Dsb) sheltered frost/snow pockets in cool shaded hill hollows!
			var snow_p := smoothstep(0.62, 0.86, sin(v.x * 0.045 - v.z * 0.038) * 0.5 + 0.5) * smoothstep(0.16, 0.45, tr) * (1.0 - steep * 0.7)
			col = col.lerp(c_frost, clampf(snow_p * 0.58, 0.0, 0.60))
			var sh := lerpf(0.64, 1.12, clampf(nrm.dot(sk_sun) * 0.5 + 0.5, 0.0, 1.0))
			nr.append(nrm)
			cr.append(Color(col.r * sh, col.g * sh, col.b * sh, 1.0))
		sk_norms.append(nr)
		sk_cols.append(cr)
	for ir in n_rad:
		for ia in n_ang:
			var quads := [
				[[ir, ia], [ir + 1, ia], [ir + 1, ia + 1]],
				[[ir, ia], [ir + 1, ia + 1], [ir, ia + 1]],
			]
			for tri_q: Array in quads:
				for idx_q: Array in tri_q:
					var ri_q: int = int(idx_q[0]); var ai_q: int = int(idx_q[1])
					sk_st.set_normal(sk_norms[ri_q][ai_q] as Vector3)
					sk_st.set_color(sk_cols[ri_q][ai_q] as Color)
					sk_st.add_vertex(sk_grid[ri_q][ai_q] as Vector3)
	var sk_mi := MeshInstance3D.new()
	sk_mi.mesh = sk_st.commit()
	sk_mi.material_override = strata_mats[0]
	sk_mi.layers = lmask
	sk_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sc.add_child(sk_mi)

	# 1b. Rich 3,653 m Mid-Ground Alpine Landscape Dressing: Craggy Slate Outcrops, Scree Fans & Wind-Bent Krummholz Juniper!
	var bough_sp := SphereMesh.new(); bough_sp.radius = 1.0; bough_sp.height = 1.15; bough_sp.radial_segments = 10; bough_sp.rings = 6
	var trunk_cy := CylinderMesh.new(); trunk_cy.top_radius = 0.07; trunk_cy.bottom_radius = 0.16; trunk_cy.height = 1.8; trunk_cy.radial_segments = 6
	var ledge_bx := BoxMesh.new(); ledge_bx.size = Vector3(2.8, 0.85, 1.9)
	var hill_y := func(hx: float, hz: float) -> float:
		var d_o := maxf(maxf(absf(hx - 2.0) - 82.0, -70.0 - hz), hz - 118.0)
		var ow := smoothstep(-4.0, 22.0, d_o)
		var r_sc := Vector2((hx - 2.0) / 52.0, (hz - 24.0) / 60.0).length()
		var tr_h := pow(clampf((r_sc - 1.0) / 5.2, 0.0, 1.0), 1.0 / 1.35)
		var hum := (
			sin(hx * 0.032 + hz * 0.024) * 3.1
			+ cos(hx * 0.068 - hz * 0.055) * 1.85
			+ sin(hx * 0.14 - hz * 0.12) * 0.95
			+ cos(hx * 0.24 + hz * 0.21) * 0.42
		) * ow
		var rs := pow(maxf(0.0, tr_h - 0.14) / 0.86, 1.48) * 21.5 * ow
		return -0.36 + (0.28 + hum + rs) * ow
	var add_krummholz := func(p_pos: Vector3, sc_f: float, yaw_f: float) -> void:
		var tn := Node3D.new(); tn.position = p_pos - Vector3(0, 0.22, 0); tn.rotation.y = yaw_f; tn.scale = Vector3.ONE * sc_f; sc.add_child(tn)
		for tr_s: Array in [
			[Vector3(0.0, 0.72, 0.0), Vector3(0.10, 0.0, 0.34), Vector3(1.0, 1.0, 1.0)],
			[Vector3(-0.22, 0.56, 0.18), Vector3(-0.18, 0.4, -0.42), Vector3(0.76, 0.80, 0.76)],
		]:
			var trk := MeshInstance3D.new(); trk.mesh = trunk_cy; trk.position = tr_s[0] as Vector3; trk.rotation = tr_s[1] as Vector3; trk.scale = tr_s[2] as Vector3
			trk.material_override = m_timb; trk.layers = lmask; trk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tn.add_child(trk)
		for bp: Array in [
			[Vector3(-0.42, 1.48,  0.08), Vector3(1.18, 0.56, 0.96), m_pine],
			[Vector3( 0.24, 1.12, -0.26), Vector3(0.95, 0.48, 0.88), m_pine_ol],
			[Vector3(-0.78, 1.82, -0.10), Vector3(0.84, 0.44, 0.76), m_pine],
			[Vector3( 0.52, 0.76,  0.34), Vector3(0.88, 0.40, 0.82), m_pine],
			[Vector3(-0.16, 0.44, -0.52), Vector3(0.78, 0.36, 0.74), m_heath_rus],
		]:
			var cr := MeshInstance3D.new(); cr.mesh = bough_sp; cr.position = bp[0] as Vector3; cr.scale = bp[1] as Vector3
			cr.material_override = bp[2] as Material; cr.layers = lmask; cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tn.add_child(cr)
	var add_bedrock_ledge := func(p_pos: Vector3, sc_v: Vector3, yaw_f: float) -> void:
		var rn := Node3D.new(); rn.position = p_pos - Vector3(0, 0.35, 0); rn.rotation.y = yaw_f; sc.add_child(rn)
		for rl: Array in [
			[Vector3(0.0, sc_v.y * 0.26, 0.0), Vector3(sc_v.x, sc_v.y * 0.88, sc_v.z), Vector3(0.10, 0.0, -0.18), m_boul],
			[Vector3(sc_v.x * 0.32, sc_v.y * 0.48, sc_v.z * 0.16), Vector3(sc_v.x * 0.68, sc_v.y * 0.66, sc_v.z * 0.76), Vector3(-0.08, 0.35, -0.14), m_wall],
			[Vector3(-sc_v.x * 0.36, sc_v.y * 0.18, -sc_v.z * 0.22), Vector3(sc_v.x * 0.54, sc_v.y * 0.52, sc_v.z * 0.60), Vector3(0.12, -0.45, 0.10), m_boul],
		]:
			var rm := MeshInstance3D.new(); rm.mesh = ledge_bx; rm.position = rl[0] as Vector3; rm.scale = rl[1] as Vector3; rm.rotation = rl[2] as Vector3
			rm.material_override = rl[3] as Material; rm.layers = lmask; rm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rn.add_child(rm)

	# Dense 220-piece 360-degree mid-ground hillside band (1.03x .. 2.35x -> grounded crags & krummholz across EVERY visible slope!)
	var rng_seed := 1337
	for oi in 220:
		rng_seed = (rng_seed * 1103515245 + 12345) & 0x7fffffff
		var ang_o := (float(oi) / 220.0) * TAU + float(rng_seed % 100) * 0.0004
		rng_seed = (rng_seed * 1103515245 + 12345) & 0x7fffffff
		var rad_f := 1.04 + float(rng_seed % 100) / 100.0 * 1.32
		var ox := 2.0 + cos(ang_o) * 86.0 * rad_f
		var oz := 24.0 + sin(ang_o) * 98.0 * rad_f
		if absf(ox - 2.0) < 82.0 and oz > -71.0 and oz < 119.0:
			continue
		var oy: float = float(hill_y.call(ox, oz))
		var kind_o := oi % 6
		if kind_o == 0 or kind_o == 2 or kind_o == 4:
			add_bedrock_ledge.call(Vector3(ox, oy, oz), Vector3(1.9 + float(oi % 4) * 0.65, 1.3 + float(oi % 3) * 0.55, 1.6 + float(oi % 3) * 0.55), ang_o * 1.5)
		elif kind_o == 1 or kind_o == 3:
			add_krummholz.call(Vector3(ox, oy, oz), 1.20 + float(oi % 4) * 0.38, ang_o * 1.3)
		else:
			var hmi := MeshInstance3D.new(); hmi.mesh = bough_sp; hmi.material_override = m_heath_rus if oi % 2 == 0 else m_pine_ol
			hmi.scale = Vector3(2.8 + float(oi % 3) * 0.8, 0.52, 2.2 + float(oi % 3) * 0.6)
			hmi.position = Vector3(ox, oy - 0.04, oz); hmi.rotation.y = ang_o
			hmi.layers = lmask; hmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sc.add_child(hmi)

	# Targeted hero bedrock crags, krummholz clusters & frost ledges right on the visible mid-ground ridges in Shots 01, 02, 03, 11 & 17!
	for sc_p: Array in [
		[Vector3(-84.0, 0.0,  16.0), Vector3(2.4, 1.8, 1.8), "ledge"], [Vector3(-82.0, 0.0,  34.0), Vector3(1.55, 1.55, 1.55), "pine"],
		[Vector3(-79.0, 0.0,  24.0), Vector3(1.40, 1.40, 1.40), "pine"], [Vector3(-92.0, 0.0,  82.0), Vector3(2.8, 2.1, 2.0), "ledge"],
		[Vector3(-88.0, 0.0, 102.0), Vector3(1.65, 1.65, 1.65), "pine"], [Vector3(-108.0, 0.0,  94.0), Vector3(3.2, 2.4, 2.2), "ledge"],
		[Vector3(-124.0, 0.0, 112.0), Vector3(1.80, 1.80, 1.80), "pine"], [Vector3(-72.0, 0.0, 124.0), Vector3(1.50, 1.50, 1.50), "pine"],
		[Vector3(-60.0, 0.0, 128.0), Vector3(2.6, 1.9, 1.8), "ledge"], [Vector3(-24.0, 0.0, 132.0), Vector3(2.8, 2.0, 2.0), "ledge"],
		[Vector3( -6.0, 0.0, 136.0), Vector3(1.65, 1.65, 1.65), "pine"], [Vector3( 14.0, 0.0, 130.0), Vector3(2.8, 2.1, 2.0), "ledge"],
		[Vector3( 36.0, 0.0, 128.0), Vector3(1.55, 1.55, 1.55), "pine"], [Vector3( 56.0, 0.0, 128.0), Vector3(2.6, 1.9, 1.8), "ledge"],
		[Vector3( 86.0, 0.0,  84.0), Vector3(3.0, 2.2, 2.2), "ledge"], [Vector3(106.0, 0.0,  96.0), Vector3(3.4, 2.5, 2.4), "ledge"],
		[Vector3( 94.0, 0.0,  62.0), Vector3(1.70, 1.70, 1.70), "pine"], [Vector3(114.0, 0.0,  72.0), Vector3(1.85, 1.85, 1.85), "pine"],
		[Vector3( 84.0, 0.0,  52.0), Vector3(2.4, 1.8, 1.8), "ledge"], [Vector3( 54.0, 0.0, -56.0), Vector3(2.6, 1.9, 1.8), "ledge"],
		[Vector3( 44.0, 0.0, -68.0), Vector3(1.60, 1.60, 1.60), "pine"], [Vector3(-56.0, 0.0, -58.0), Vector3(2.8, 2.0, 2.0), "ledge"],
		[Vector3(-48.0, 0.0, -66.0), Vector3(1.65, 1.65, 1.65), "pine"], [Vector3(-28.0, 0.0, -82.0), Vector3(3.2, 2.3, 2.2), "ledge"],
		[Vector3( 26.0, 0.0, -84.0), Vector3(3.0, 2.2, 2.0), "ledge"], [Vector3(-68.0, 0.0, -32.0), Vector3(2.6, 1.9, 1.8), "ledge"],
		[Vector3(-88.0, 0.0, -24.0), Vector3(1.60, 1.60, 1.60), "pine"], [Vector3(-106.0, 0.0, -48.0), Vector3(3.4, 2.4, 2.2), "ledge"],
	]:
		var sp_pos: Vector3 = sc_p[0] as Vector3; var sp_sc: Vector3 = sc_p[1] as Vector3; var sk := str(sc_p[2])
		var sy_h: float = float(hill_y.call(sp_pos.x, sp_pos.z))
		var p_gr := Vector3(sp_pos.x, sy_h, sp_pos.z)
		if sk == "pine":
			add_krummholz.call(p_gr, sp_sc.x, sp_pos.x * 0.13)
		else:
			add_bedrock_ledge.call(p_gr, sp_sc, sp_pos.z * 0.11)
	# Weathered outer highland drystone pasture boundary walls extending from Fairfell & Market corners into the moorland!
	for ow: Array in [
		[Vector3( 88.0, 0.85,  26.0), Vector3(24.0, 1.4, 0.9),  0.22],
		[Vector3( 92.0, 0.85, 118.0), Vector3(28.0, 1.4, 0.9), -0.35],
		[Vector3(-88.0, 0.85, 122.0), Vector3(26.0, 1.4, 0.9),  0.28],
		[Vector3(-88.0, 0.85, -36.0), Vector3(24.0, 1.4, 0.9), -0.25],
	]:
		var owp: Vector3 = ow[0] as Vector3
		var wmi_o := MeshInstance3D.new(); var wbm_o := BoxMesh.new(); wbm_o.size = ow[1] as Vector3
		wmi_o.mesh = wbm_o; wmi_o.position = Vector3(owp.x, float(hill_y.call(owp.x, owp.z)) + 0.70, owp.z); wmi_o.rotation.y = float(ow[2])
		wmi_o.material_override = m_wall; wmi_o.layers = lmask; wmi_o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sc.add_child(wmi_o)


	# 2. Pitched Gabled Blakhed Outer-Ring Stone-and-Turf Cottages (real triangular pitched roofs + chimneys!)
	var cottages := [
		[Vector3(-96, 0, -48), Vector3(14, 4.8, 10), 0.12],  [Vector3(-102, 0, -14), Vector3(12, 4.6, 15), -0.08],
		[Vector3(-98, 0,  34), Vector3(14, 4.8, 13), 0.06],  [Vector3( -96, 0,  88), Vector3(13, 4.6, 11), -0.14],
		[Vector3(-54, 0, -88), Vector3(16, 4.8, 11), 0.05],  [Vector3(   0, 0, -94), Vector3(18, 5.4, 12),  0.00],
		[Vector3( 52, 0, -88), Vector3(15, 4.8, 11), -0.06], [Vector3(  98, 0, -42), Vector3(14, 5.0, 11),  0.10],
		[Vector3(102, 0,  16), Vector3(13, 4.8, 15), -0.05], [Vector3(  96, 0,  72), Vector3(14, 4.6, 13),  0.08],
		[Vector3(-76, 0, 136), Vector3(16, 4.6, 11), 0.14],  [Vector3(  78, 0, 134), Vector3(15, 4.8, 12), -0.12],
	]
	for ct: Array in cottages:
		var cp: Vector3 = ct[0]; var csz: Vector3 = ct[1]; var cyaw: float = ct[2]
		var cn := Node3D.new(); cn.position = cp; cn.rotation.y = cyaw; sc.add_child(cn)
		var wmi := MeshInstance3D.new(); var wbm := BoxMesh.new(); wbm.size = csz
		wmi.mesh = wbm; wmi.position = Vector3(0, csz.y * 0.5 - 0.3, 0); wmi.material_override = m_wall; wmi.layers = lmask; cn.add_child(wmi)
		# True triangular pitched mossy-turf prism roof!
		var rst := SurfaceTool.new(); rst.begin(Mesh.PRIMITIVE_TRIANGLES)
		var hw := csz.x * 0.5 + 0.9; var hd := csz.z * 0.5 + 0.9; var ey := csz.y - 0.25; var ry := csz.y + 2.45
		var p0 := Vector3(-hw, ey, -hd); var p1 := Vector3(hw, ey, -hd)
		var p2 := Vector3(-hw, ey,  hd); var p3 := Vector3(hw, ey,  hd)
		var r0 := Vector3(-hw, ry, 0.0); var r1 := Vector3(hw, ry, 0.0)
		var add_q := func(qa: Vector3, qb: Vector3, qc: Vector3, qd: Vector3, want_n: Vector3) -> void:
			var wn := want_n.normalized()
			var gn := (qb - qa).cross(qc - qa)
			var verts: Array = [qa, qc, qb, qa, qd, qc] if gn.dot(wn) > 0.0 else [qa, qb, qc, qa, qc, qd]
			for qv_v: Variant in verts:
				var qv: Vector3 = qv_v
				rst.set_normal(wn); rst.set_uv(Vector2(qv.x * 0.2, qv.z * 0.2)); rst.add_vertex(qv)
		add_q.call(p0, r0, r1, p1, Vector3(0.0, 1.0, -0.55))
		add_q.call(r0, p2, p3, r1, Vector3(0.0, 1.0,  0.55))
		add_q.call(p0, p1, p3, p2, Vector3.DOWN)
		for qtri: Array in [[p2, r0, p0, Vector3(-1, 0, 0)], [p1, r1, p3, Vector3(1, 0, 0)]]:
			var ta: Vector3 = qtri[0]; var tb: Vector3 = qtri[1]; var tc: Vector3 = qtri[2]; var wn: Vector3 = qtri[3]
			var gn := (tb - ta).cross(tc - ta)
			var tverts: Array = [ta, tc, tb] if gn.dot(wn) > 0.0 else [ta, tb, tc]
			for tv_v: Variant in tverts:
				var tv: Vector3 = tv_v
				rst.set_normal(wn); rst.set_uv(Vector2(tv.z * 0.2, tv.y * 0.2)); rst.add_vertex(tv)
		var rmi := MeshInstance3D.new(); rmi.mesh = rst.commit(); rmi.material_override = m_roof; rmi.layers = lmask; cn.add_child(rmi)
		var chmi := MeshInstance3D.new(); var chbm := BoxMesh.new(); chbm.size = Vector3(1.3, 2.6, 1.3)
		chmi.mesh = chbm; chmi.position = Vector3(csz.x * 0.22, csz.y + 1.85, 0); chmi.material_override = m_wall; chmi.layers = lmask; cn.add_child(chmi)
		var rbm_t := MeshInstance3D.new(); var tb := BoxMesh.new(); tb.size = Vector3(csz.x + 1.6, 0.24, 0.30)
		rbm_t.mesh = tb; rbm_t.position = Vector3(0, ry + 0.05, 0); rbm_t.material_override = m_timb; rbm_t.layers = lmask; cn.add_child(rbm_t)

	# 3. Full 360-Degree Textured Fractured-Basalt West Rift Rim Alpine Amphitheater!
	var inner_massifs := [
		[Vector3(-235, 0, -140), 220.0, 52.0, 120.0,  0.55, 11, 1],
		[Vector3(-250, 0,   35), 240.0, 62.0, 130.0,  1.52, 12, 1],
		[Vector3(-215, 0,  215), 230.0, 58.0, 125.0,  2.35, 13, 1],
		[Vector3( -75, 0,  275), 245.0, 54.0, 125.0,  0.12, 14, 1],
		[Vector3( 115, 0,  270), 240.0, 56.0, 120.0, -0.18, 15, 1],
		[Vector3( 245, 0,  155), 230.0, 48.0, 115.0,  1.10, 16, 1],
		[Vector3( 255, 0,  -45), 240.0, 50.0, 120.0,  1.65, 17, 1],
		[Vector3( 185, 0, -210), 225.0, 46.0, 115.0,  2.55, 18, 1],
		[Vector3( -20, 0, -250), 255.0, 52.0, 125.0, -0.06, 19, 1],
	]
	for im: Array in inner_massifs:
		_west_rift_massif(sc, strata_mats[1], im[0] as Vector3, float(im[1]), float(im[2]), float(im[3]), int(im[5]), lmask, float(im[4]), 0)

	var far_massifs := [
		[Vector3(-340, 0, -240), 340.0, 96.0, 175.0,  0.72, 21, 2],
		[Vector3(-365, 0,   20), 360.0, 112.0, 185.0, 1.56, 22, 2],
		[Vector3(-290, 0,  310), 350.0, 104.0, 180.0, 2.38, 23, 2],
		[Vector3(   0, 0,  380), 390.0, 98.0, 190.0,  0.04, 24, 2],
		[Vector3( 290, 0,  300), 350.0, 94.0, 180.0, -0.68, 25, 2],
		[Vector3( 365, 0,   10), 360.0, 92.0, 185.0,  1.52, 26, 2],
		[Vector3( 265, 0, -310), 345.0, 88.0, 175.0, -2.42, 27, 2],
		[Vector3( -30, 0, -365), 375.0, 94.0, 185.0,  0.08, 28, 2],
	]
	for fm: Array in far_massifs:
		_west_rift_massif(sc, strata_mats[2], fm[0] as Vector3, float(fm[1]), float(fm[2]), float(fm[3]), int(fm[5]), lmask, float(fm[4]), 2)
	return sc


## Crisp Solid Matte-Black Architectural Section Cut-Plane Poché Overlays (hidden during normal play,
## toggled ON exclusively inside _set_cut() so Shots 19 & 20 show textbook black battered wall/roof/slab/berm poché!).
static func build_section_poche(parent: Node3D, lmask: int) -> Dictionary:
	var m_cut := StandardMaterial3D.new()
	m_cut.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_cut.albedo_color = Color(0.04, 0.045, 0.055)
	m_cut.cull_mode = BaseMaterial3D.CULL_DISABLED

	var add_box := func(root: Node3D, pos: Vector3, sz: Vector3) -> void:
		var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = pos; mi.material_override = m_cut; mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mi)

	var add_poly := func(root: Node3D, pts: PackedVector3Array) -> void:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(1, pts.size() - 1):
			st.add_vertex(pts[0]); st.add_vertex(pts[i]); st.add_vertex(pts[i + 1])
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m_cut; mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mi)

	# --- 1. E-W Longitudinal Section Cut Poché at z = +0.02 (Shot 19 looking North -Z!) ---
	var ew := Node3D.new(); ew.name = "SectionPocheEW"; ew.visible = false; parent.add_child(ew)
	var zc := 0.02
	# Continuous solid bedrock/ground earth poché strip below grade (X[-78..+84], y = -5.2..0.0)
	add_box.call(ew, Vector3(3.0, -2.60, zc), Vector3(164.0, 5.20, 0.08))
	# Double Hall sliced battered outer West wall (x=-74, tapered outer batter toe!), Vestibule & East wall
	add_poly.call(ew, PackedVector3Array([
		Vector3(-75.15, 0.0, zc), Vector3(-73.58, 0.0, zc), Vector3(-73.58, 7.40, zc), Vector3(-74.42, 7.40, zc), Vector3(-74.55, 4.80, zc),
	]))
	add_box.call(ew, Vector3(-50.0, 3.27, zc), Vector3(0.70, 0.88, 0.08))
	add_box.call(ew, Vector3(-44.0, 5.12, zc), Vector3(0.80, 4.58, 0.08))
	# Double Hall +4.2 m gallery slab (X[-50..-44], y=3.70..4.20)
	add_box.call(ew, Vector3(-47.0, 3.95, zc), Vector3(6.20, 0.50, 0.08))
	# Double Hall pitched turf gable roof cross-section (thick 0.52 m inverted-V chevron!)
	add_poly.call(ew, PackedVector3Array([
		Vector3(-75.1, 7.35, zc), Vector3(-59.0, 10.60, zc), Vector3(-59.0, 11.16, zc), Vector3(-75.1, 7.90, zc),
	]))
	add_poly.call(ew, PackedVector3Array([
		Vector3(-59.0, 10.60, zc), Vector3(-42.9, 7.35, zc), Vector3(-42.9, 7.90, zc), Vector3(-59.0, 11.16, zc),
	]))
	# Market Weigh-Hall & Ropewalk sliced walls (x=44 above 3.42..6.20, x=64 above 3.42..6.25, battered outer East x=82!)
	add_box.call(ew, Vector3(44.0, 4.81, zc), Vector3(0.80, 2.78, 0.08))
	add_box.call(ew, Vector3(64.0, 4.84, zc), Vector3(0.74, 2.84, 0.08))
	add_poly.call(ew, PackedVector3Array([
		Vector3(81.58, 0.0, zc), Vector3(83.05, 0.0, zc), Vector3(82.52, 3.50, zc), Vector3(82.42, 5.40, zc), Vector3(81.58, 5.40, zc),
	]))
	# Market Weigh-Hall pitched turf roof cross-section (X[43.6..64.4], eave 6.15 -> ridge 8.80)
	add_poly.call(ew, PackedVector3Array([
		Vector3(43.5, 6.15, zc), Vector3(54.0, 8.80, zc), Vector3(54.0, 9.34, zc), Vector3(43.5, 6.68, zc),
	]))
	add_poly.call(ew, PackedVector3Array([
		Vector3(54.0, 8.80, zc), Vector3(64.4, 6.15, zc), Vector3(64.4, 6.68, zc), Vector3(54.0, 9.34, zc),
	]))
	# Ropewalk pitched turf roof cross-section (X[63.6..83.0], eave 5.35 -> ridge 7.55)
	add_poly.call(ew, PackedVector3Array([
		Vector3(63.6, 5.35, zc), Vector3(73.0, 7.55, zc), Vector3(73.0, 8.08, zc), Vector3(63.6, 5.88, zc),
	]))
	add_poly.call(ew, PackedVector3Array([
		Vector3(73.0, 7.55, zc), Vector3(82.8, 5.35, zc), Vector3(82.8, 5.88, zc), Vector3(73.0, 8.08, zc),
	]))

	# --- 2. N-S Cross Section Cut Poché at x = -0.02 (Shot 20 looking East +X!) ---
	var ns := Node3D.new(); ns.name = "SectionPocheNS"; ns.visible = false; parent.add_child(ns)
	var xc := -0.02
	# Solid bedrock earth poché: North (Z[-70..+44], y=-5.2..0.0), Deep Ice-House sub-floor (Z[+44..+64], y=-6.4..-3.2), South Fairfell (Z[+64..+118], y=-5.2..+0.6)!
	add_box.call(ns, Vector3(xc, -2.60, -13.0), Vector3(0.08, 5.20, 114.0))
	add_box.call(ns, Vector3(xc, -4.90,  54.0), Vector3(0.08, 3.40,  21.0))
	add_box.call(ns, Vector3(xc, -2.30,  91.0), Vector3(0.08, 5.80,  54.0))
	# Head's House sliced battered outer North wall (z=-68), z=-52, z=-36, +3.6 m porch slab & pitched roofs!
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 0.0, -68.98), Vector3(xc, 0.0, -67.60), Vector3(xc, 4.40, -67.60), Vector3(xc, 4.40, -68.42), Vector3(xc, 2.80, -68.54),
	]))
	add_box.call(ns, Vector3(xc, 4.91, -52.0), Vector3(0.08, 4.18, 0.74))
	add_box.call(ns, Vector3(xc, 3.18, -36.0), Vector3(0.08, 0.76, 0.76))
	add_box.call(ns, Vector3(xc, 3.35, -44.0), Vector3(0.08, 0.50, 16.2))
	# Head's House pitched turf roofs (Archive Z[-68..-52] 4.35->6.35 & Main Z[-52..-35.1] 6.95->9.20)
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 4.35, -68.4), Vector3(xc, 6.35, -60.0), Vector3(xc, 6.88, -60.0), Vector3(xc, 4.88, -68.4),
	]))
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 6.35, -60.0), Vector3(xc, 4.35, -51.6), Vector3(xc, 4.88, -51.6), Vector3(xc, 6.88, -60.0),
	]))
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 6.95, -52.4), Vector3(xc, 9.20, -44.0), Vector3(xc, 9.74, -44.0), Vector3(xc, 7.48, -52.4),
	]))
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 9.20, -44.0), Vector3(xc, 6.95, -35.0), Vector3(xc, 7.48, -35.0), Vector3(xc, 9.74, -44.0),
	]))
	# Dugout Ice-House sliced 4.80 m North portal wall, airlock wall, raised sloped earth barrow overburden (5.05 -> 3.20 m) & south berm!
	add_box.call(ns, Vector3(xc, 3.82, 44.0), Vector3(0.08, 2.00, 0.86))
	add_box.call(ns, Vector3(xc, 0.42, 50.0), Vector3(0.08, 1.56, 0.78))
	add_box.call(ns, Vector3(xc, -1.00, 64.0), Vector3(0.08, 4.40, 0.96))
	add_box.call(ns, Vector3(xc, -0.35, 66.0), Vector3(0.08, 5.80, 4.10))
	# Sloped Ice-House Loading Bay timber shed roof poché (Z[36.2..44.0]) + Raised Earth Barrow cross-section (5.05 -> 4.55 -> 3.20 m)!
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 3.88, 36.2), Vector3(xc, 4.56, 44.0), Vector3(xc, 4.98, 44.0), Vector3(xc, 4.30, 36.2),
	]))
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 3.32, 44.0), Vector3(xc, 5.05, 44.0), Vector3(xc, 4.82, 50.2), Vector3(xc, 4.55, 55.2),
		Vector3(xc, 3.22, 65.2), Vector3(xc, 1.00, 65.2), Vector3(xc, 1.00, 50.0), Vector3(xc, 3.32, 50.0),
	]))
	# Fairfell Judges' Stand (+2.4 m masonry dais Z[69..77] & pitched turf pavilion canopy!)
	add_box.call(ns, Vector3(xc, 1.50, 73.0), Vector3(0.08, 1.80, 8.00))
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 6.45, 68.4), Vector3(xc, 7.85, 73.0), Vector3(xc, 8.32, 73.0), Vector3(xc, 6.92, 68.4),
	]))
	add_poly.call(ns, PackedVector3Array([
		Vector3(xc, 7.85, 73.0), Vector3(xc, 6.45, 77.6), Vector3(xc, 6.92, 77.6), Vector3(xc, 8.32, 73.0),
	]))
	return {"ew": ew, "ns": ns}


extends Node3D
## THE BEASTS THAT COME AND GO (PLAN.md, section 6): the twelve horses and six mules of the raids, the smugglers' four, the fence's two, the drovers', the charcoal
## burner's, the caravan master's own. Rigged ones out of the caravans' pack (KratorCaravanSpawner), led by whoever the sim says (bn_sim_layer.gd `beasts`), standing
## where its plan says. On the back of each is what the sim has laid there: hide packs, sacks, bales, as many as the load fills. Nothing here moves a beast or loads one.
##
## A rig is made when its beast is first to be seen, one a frame, and kept. Beasts cast no shadow (one that breathes has every lamp near it draw its shadows again);
## there is a dark patch under each. bn_folk.gd owns this, asks it for a rider's saddle, and lends it its packs, its ropes and its lanterns.

const PEOPLE := 1 << 19
const OUT_M := 300.0
const SAY_M := 130.0                   # how far off its load is drawn
const CALM := {"horse": 1.40, "mule": 1.24}          # how high their backs are, until one has been measured
const RIDES_Z := 222.0                 # below the stair of the eight, where the road is a road, whoever has a horse gets up on it
const PIECE := [45.0, 0.095]           # what a hide pack holds
const SACK := [40.0, 0.058]            # ... and a sack
const SOLID := 4

var sim: Node3D = null
var host: Node3D = null
var mats: Object = null
var _sp: Node3D = null
var _rigs := {}                        # beast id -> {rig, root, h, w, at, yaw, pitch, v, t}
var _who := {}                         # beast id -> [the citizen that leads it, which of his string it is]
var _who_t := -9
var _solids: Array = []
var _frame := 0


func setup(p_sim: Node3D, p_host: Node3D, p_mats: Object) -> void:
	sim = p_sim
	host = p_host
	mats = p_mats
	name = "Beasts"
	_sp = KratorCaravanSpawner.make()
	add_child(_sp)
	for j in SOLID:
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(0.62, 1.5, 1.9)
		cs.shape = bx
		cs.position.y = 0.75
		b.add_child(cs)
		b.position = Vector3(0, -950.0 - 5.0 * j, 0)
		add_child(b)
		_solids.append(b)


func _make(b: Dictionary) -> Dictionary:
	var rig: Dictionary = _sp.call("spawn_fauna", str(b["kind"]), [str(b["tack"])])
	if rig.is_empty():
		return {"none": true}
	var root: Node3D = rig["root"]
	root.name = "Beast_%s" % b["id"]
	add_child(root)
	for g: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		gi.layers = PEOPLE
		gi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if gi is MeshInstance3D:
			var mi := gi as MeshInstance3D
			var m := mi.mesh
			if m != null:
				for si in m.get_surface_count():
					var mat := mi.get_active_material(si)
					if mat is StandardMaterial3D and (mat as StandardMaterial3D).roughness < 0.84:
						var dup := mat.duplicate() as StandardMaterial3D
						dup.roughness = 0.86
						dup.metallic_specular = minf(dup.metallic_specular, 0.25)
						mi.set_surface_override_material(si, dup)
	if not (mats.call("spec", "ct.under") as Dictionary).is_empty():      # (the court's)
		var under := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(1.7, 3.1)
		under.name = "Under"
		under.mesh = pm
		under.material_override = mats.call("mat", "ct.under")
		under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		under.layers = PEOPLE
		under.position = Vector3(0, 0.03, 0)
		under.visibility_range_end = 45.0
		root.add_child(under)
	var h := KratorRaidParty._back_height(root)
	var ap: AnimationPlayer = rig["anim_player"]
	if ap != null:      # (each has its own idea of the time)
		ap.advance(1.7 * float(int(b["i"]) % 7))
	return {"rig": rig, "root": root, "h": h if h > 0.8 and h < 2.2 else CALM.get(str(b["kind"]), 1.3), "at": b["at"], "yaw": float(b["yaw"]), "pitch": 0.0, "v": 0.0, "t": 0}


## every frame, from bn_folk.gd: `folk` has the packs, the ropes and the lanterns
func draw(dt: float, eye: Vector3, folk: Node3D, dark: bool) -> void:
	_frame += 1
	if _frame > _who_t + 12:
		_who_t = _frame
		_who.clear()
		for c: Dictionary in sim.get("citizens"):
			var L: Array = c["lead"]
			for j in L.size():
				_who[str(L[j])] = [str(c["id"]), j, str(L[j - 1]) if j else ""]
	var made := false
	var near: Array = []
	var t: float = sim.get("clock_min")
	var h := fposmod(t / 60.0, 24.0)
	var muster := posmod(int(floorf(t / 1440.0)), 7) == 6 and h > 20.9 and h < 22.9      # (the great party: every lantern is lit before anybody is in the saddle)
	for b: Dictionary in sim.get("beasts"):
		var id := str(b["id"])
		var r: Dictionary = _rigs.get(id, {})
		var at: Vector3 = b["at"]
		var d := at.distance_to(eye)
		var on := str(b["state"]) != "away" and not bool(b["hid"]) and d < OUT_M and bool(folk.call("shown", folk.call("zone_at", "beast." + id, at, int(b["i"]))))
		if not on:
			if r.has("root") and (r["root"] as Node3D).visible:
				(r["root"] as Node3D).visible = false
			continue
		if r.is_empty():
			if made:
				continue
			made = true
			r = _make(b)
			_rigs[id] = r
		if r.has("none"):
			continue
		var root: Node3D = r["root"]
		if not root.visible:      # (it was somewhere else when one saw it last)
			root.visible = true
			r["at"] = at
			r["yaw"] = float(b["yaw"])
			r["pitch"] = 0.0
		var step: Vector3 = at - (r["at"] as Vector3)
		var flat := Vector2(step.x, step.z).length()
		var goes := str(b["state"]) == "goes" and flat > 1e-5
		r["at"] = at
		r["v"] = lerpf(float(r["v"]), minf(flat / maxf(dt, 1e-4), 3.0) if goes else 0.0, clampf(dt * 5.0, 0.0, 1.0))
		r["yaw"] = lerp_angle(float(r["yaw"]), float(b["yaw"]), clampf(dt * 3.0, 0.0, 1.0))
		r["pitch"] = lerpf(float(r["pitch"]), clampf(atan2(step.y, flat), -0.5, 0.5) if goes else (0.0 if str(b["state"]) == "stands" else float(r["pitch"])), clampf(dt * 3.0, 0.0, 1.0))
		var xf := Transform3D(Basis(Vector3.UP, float(r["yaw"])) * Basis(Vector3.RIGHT, -float(r["pitch"])), at)
		root.transform = xf
		r["t"] = float(r["t"]) + dt
		if d < 60.0 or (_frame + int(b["i"])) % (3 if d < 130.0 else 7) == 0:
			_sp.call("_advance_beast_anim", r["rig"], float(r["v"]), r["t"])
			r["t"] = 0.0
		if d < SAY_M:
			_load(folk, b, xf, float(r["h"]))
		if d < 45.0 and str(b["state"]) == "goes" and _who.has(id):
			_rope(folk, b, xf, float(r["h"]))
		if dark and int(b["i"]) % 2 == 0 and (str(b["zone"]) != "court" or str(b["state"]) == "goes" or muster and str(b.get("own", "")) == "house" or _laden(b)):
			folk.call("add_lamp", xf * Vector3(0.42, float(r["h"]) - 0.02, 0.30), float(r["yaw"]))
		if d < 9.0 and str(b["state"]) == "stands":
			near.append([d, xf])
	near.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	for j in SOLID:
		var s: StaticBody3D = _solids[j]
		if j < near.size():
			var l: Vector3 = (near[j][1] as Transform3D).affine_inverse() * eye
			if absf(l.x) > 0.62 or absf(l.z) > 1.25 or l.y > 2.6:      # (whoever is in the middle of one already is let out)
				s.transform = near[j][1]
				continue
		s.position = Vector3(0, -950.0 - 5.0 * j, 0)


static func _laden(b: Dictionary) -> bool:
	for g: String in b["load"]:
		if float(b["load"][g]) > 0.5:
			return true
	return false


## what is on its back: the first two pieces at its sides, the third across, and so on up
func _load(folk: Node3D, b: Dictionary, xf: Transform3D, h: float) -> void:
	var L: Dictionary = b["load"]
	if L.is_empty():
		return
	var hides := 0
	var sacks := 0
	var bolts := 0
	var kg := 0.0
	var m3 := 0.0
	for g: String in L:
		var q := float(L[g])
		var v := q / float((sim.get_script() as GDScript).call("dens", g))
		if g in ["barley", "charcoal", "salt", "dung"]:
			sacks += int(ceilf(maxf(q / float(SACK[0]), v / float(SACK[1])) - 1e-4))
		elif g == "cloth":
			bolts += int(ceilf(q / 24.0 - 1e-4))
		else:
			kg += q
			m3 += v
	hides = int(ceilf(maxf(kg / float(PIECE[0]), m3 / float(PIECE[1])) - 1e-4))
	var n := 0
	for q: Array in [[folk.HIDE, hides], [folk.FULL, sacks], [folk.BOLT, bolts]]:
		for j in mini(int(q[1]), 7 - n):
			folk.call("add", q[0], xf * _place(n, int(q[0]) == folk.HIDE, h))
			n += 1


## where the n-th piece of a load lies, in the beast's axes
static func _place(n: int, hide: bool, h: float) -> Transform3D:
	if n < 2 or n == 3 or n == 4:      # at its sides: a pack on its edge, a sack along its ribs
		var s := 1.0 if n % 2 == 0 else -1.0
		var up := 0.0 if n < 2 else 0.30
		if hide:
			# (the pack's height goes outward, its breadth up, its length along the beast)
			return Transform3D(Basis(Vector3(0, 0, -s), Vector3(s, 0, 0), Vector3(0, 1, 0)), Vector3(s * 0.275, h - 0.26 + up, -0.08))
		return Transform3D(Basis(Vector3(0, 0, 1), Vector3(s * 0.62, 0.78, 0).normalized(), Vector3(-0.78, s * 0.62, 0).normalized()), Vector3(s * 0.235, h - 0.34 + up, -0.10))
	var k: int = {2: 0, 5: 1, 6: 2}.get(n, 0)
	return Transform3D(Basis(Vector3.UP, 0.12 * (k - 1) + PI * 0.5 * float(k % 2)), Vector3(0, h - 0.02 + 0.24 * k, -0.08))


## from its head to the hand of whoever leads it, or to the pack of the one before it
func _rope(folk: Node3D, b: Dictionary, xf: Transform3D, h: float) -> void:
	var q: Array = _who[str(b["id"])]
	var from := xf * Vector3(0.0, h + 0.02, 1.12)
	var to := Vector3.ZERO
	if str(q[2]) != "":
		var r: Dictionary = _rigs.get(str(q[2]), {})
		if not r.has("root") or not (r["root"] as Node3D).visible:
			return
		to = (r["root"] as Node3D).transform * Vector3(0.0, float(r["h"]) - 0.12, -0.75)
	else:
		var s: Dictionary = (folk.get("_st") as Dictionary).get(str(q[0]), {})
		if s.is_empty() or absf(float(s["pose"])) > 0.2:
			return
		to = Transform3D(Basis(Vector3.UP, float(s["yaw"])), s["at"]) * Vector3(-0.27, 0.90, -0.02)
	var l := from.distance_to(to)
	if l > 6.0 or l < 0.2:
		return
	var z := (to - from) / l
	var x := Vector3.UP.cross(z).normalized()
	folk.call("add", folk.ROPE, Transform3D(Basis(x, z.cross(x), z * l), from))


## where somebody sits who rides, or {}: whoever has a horse gets up on it once the stair is behind him, and leads it up the stair
func saddle(c: Dictionary) -> Dictionary:
	var L: Array = c["lead"]
	if L.is_empty() or not str(c["role"]) in ["sworn", "ronin", "bashi"]:
		return {}
	var b: Dictionary = (sim.get("_beast") as Dictionary)[str(L[0])]
	if str(b["kind"]) != "horse" or str(b["state"]) != "goes" or (b["at"] as Vector3).z < RIDES_Z or bool(b["hid"]):
		return {}
	var r: Dictionary = _rigs.get(str(b["id"]), {})
	var h: float = r.get("h", CALM["horse"])
	var yaw: float = r.get("yaw", b["yaw"])
	return {"at": (b["at"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0, h + 0.03 - 0.45, -0.06), "yaw": yaw}

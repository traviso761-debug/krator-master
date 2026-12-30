# KChar: the character record. The GDScript twin of core/charactermodels/src/10-rig.js (KCHAR) for the MakeHuman bodies
# (kit.style "mpfb"); held to it by tests/character/kchar_test.gd against core/charactermodels/tests/golden-mpfb.json.
#   morph_weights(rec, kit) -> PackedFloat64Array, one weight per kit.morph.targets entry
#   morph_joints(skel, kit, w) -> { d: Array[Vector3] (each joint's rest move, model space), t: Array[Vector3] (new rest offsets) }
#   parts(rec, kit) -> Array of { key, mesh, role, slot }      hidden(rec, kit) -> PackedByteArray, 1 per hidden skin triangle
#   stranger(seed, kit, people, spread) -> a record drawn from a people's ranges with KRand (core/rand)
#   blank(kit) -> an empty record
# skel and kit are the parsed data/mpfb_<body>/skeleton.json and kit.json; people is one entry of data/peoples.json.
# Read 10-rig.js's comments for what each field means; nothing here differs. (The earlier Meshy kit's pose sliders
# were not ported: that kit is no longer built by default.)
class_name KChar
extends RefCounted

const KRand := preload("res://tests/rand/krand.gd")
const SLOTS := ["feet", "legs", "torso", "hair", "beard", "head", "back", "implant", "gloves"]
const RACES := ["african", "asian", "caucasian"]
const AGE := [-0.6, 0.9]


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


# a joint's morph move as a Vector3 (morph_joints' d holds Vector3; a record read from JSON, arrays)
static func _dv(x: Variant) -> Vector3:
	return x if x is Vector3 else _v(x)


static func _q(a: Array) -> Quaternion:
	return Quaternion(a[0], a[1], a[2], a[3])


# JS Math.round: halves go up (Godot's round() sends -2.5 to -3)
static func _round(x: float) -> float:
	return floor(x + 0.5)


static func fk(skel: Dictionary, t: Array) -> Dictionary:
	var J: Array = skel["joints"]
	var R := []
	var P := []
	for i in J.size():
		var p: int = int(J[i]["parent"])
		if p < 0:
			R.append(_q(J[i]["r"]))
			P.append(t[i])
		else:
			R.append(R[p] * _q(J[i]["r"]))
			P.append(P[p] + R[p] * t[i])
	return {"R": R, "P": P}


static func key(glb: String) -> String:
	return glb.trim_prefix("pieces/").trim_suffix(".glb")


# the kit's items by what they are looked up by, made once for the kit (it holds thousands: a walk of the whole list for each
# slot, mod and piece of each figure dressed was most of a crowd's dressing time). Every list is in the kit's own order.
static func _index(kit: Dictionary) -> Dictionary:
	var items: Array = kit["items"]
	if int(kit.get("_item_ix_n", -1)) != items.size():
		var ix := {"id": {}, "slot": {}, "glb": {}, "at": {}, "last": {}}
		for i in items.size():
			var it: Dictionary = items[i]
			var id_slot := str(it["id"]) + "|" + str(it["slot"])
			(ix["last"] as Dictionary)[str(it["id"])] = i
			for kv: Array in [["id", id_slot, it], ["slot", str(it["slot"]), it], ["glb", str(it.get("glb", "")), it], ["at", id_slot, i]]:
				var by: Dictionary = ix[kv[0]]
				if not by.has(kv[1]):
					by[kv[1]] = []
				(by[kv[1]] as Array).append(kv[2])
		kit["_item_ix"] = ix
		kit["_item_ix_n"] = items.size()
	return kit["_item_ix"]


## the items of this id in this slot; the items of a slot; the items drawn by a file ("pieces/.."); where in kit.items those
## of an id and slot stand. Shared lists: not to be written to
static func items_of(kit: Dictionary, id: Variant, slot: String) -> Array:
	return (_index(kit)["id"] as Dictionary).get(str(id) + "|" + slot, [])


static func items_in(kit: Dictionary, slot: String) -> Array:
	return (_index(kit)["slot"] as Dictionary).get(slot, [])


static func items_drawn_by(kit: Dictionary, glb: String) -> Array:
	return (_index(kit)["glb"] as Dictionary).get(glb, [])


static func items_at(kit: Dictionary, id: Variant, slot: String) -> Array:
	return (_index(kit)["at"] as Dictionary).get(str(id) + "|" + slot, [])


## where the last item of an id stands in kit.items, whatever its slot (-1: none)
static func last_at(kit: Dictionary, id: String) -> int:
	return (_index(kit)["last"] as Dictionary).get(id, -1)


static func item(rec: Dictionary, kit: Dictionary, slot: String) -> Variant:
	var id = rec.get(slot) if slot == "hair" or slot == "beard" else rec.get("armour", {}).get(slot)
	if id == null:
		return null
	# an animal head in place of the human one wears no hair, beard or non-beast headgear (KCHAR.replacesHead)
	var beast := replaces_head(rec, kit)
	if (slot == "hair" or slot == "beard" or slot == "implant") and beast:
		return null
	for it in items_of(kit, id, slot):
		if fits(it, rec, kit):
			if beast and slot == "head" and not it.get("fits_beast", false):
				return null
			return it
	return null


# body mods (core/charactermodels/tools/mods.py, kit items in slot "mods"): record.mods lists the ids worn, one of a group at
# a time; a mod granting arms 4 gives the body four (as KCHAR.mods / arms / fits)
static func mods(rec: Dictionary, kit: Dictionary) -> Array:
	var out := []
	var seen := {}
	for id in rec.get("mods", []):
		for it in items_of(kit, id, "mods"):
			if not seen.has(it.get("group")):
				seen[it.get("group")] = true
				out.append(it)
	return out


# a worn mod puts an animal head in place of the human one (kit item replaces_head: tools/mods.py lizard_head)
static func replaces_head(rec: Dictionary, kit: Dictionary) -> bool:
	for m in mods(rec, kit):
		if m.get("replaces_head", false):
			return true
	return false


# a worn mod replaces the lower legs and feet with digitigrade paws (kit item replaces_feet: tools/digitigrade.py)
static func replaces_feet(rec: Dictionary, kit: Dictionary) -> bool:
	for m in mods(rec, kit):
		if m.get("replaces_feet", false):
			return true
	return false


# a worn mod is a machine frame in place of the whole body (kit item replaces_body: tools/robot.py, Hub 01's worker
# robot): its hide and hide_parts leave out all of the base, and nothing is worn over it (fits)
static func replaces_body(rec: Dictionary, kit: Dictionary) -> bool:
	for m in mods(rec, kit):
		if m.get("replaces_body", false):
			return true
	return false


static func arms(rec: Dictionary, kit: Dictionary) -> int:
	for m in mods(rec, kit):
		if int(m.get("grants", {}).get("arms", 2)) >= 4:
			return 4
	return 2


# a torso item is made for two arms or four (kit item arms, 2 by default); digitigrade and non-digitigrade characters
# cannot equip each others' boots/footwear (slot "feet", kit item digitigrade vs replaces_feet); digitigrade legs also
# leave off fitted ankle-length trousers while keeping kilts, skirts and loincloths (KCHAR.fits)
static func fits(it: Dictionary, rec: Dictionary, kit: Dictionary) -> bool:
	if it["slot"] != "mods" and replaces_body(rec, kit):
		return false
	# a child wears the children's wardrobe alone (kit item child; KCHAR.fits)
	if not bool(it.get("child", false)) and not youth(rec, kit).is_empty():
		return false
	if it["slot"] == "torso":
		return int(it.get("arms", 2)) == arms(rec, kit)
	if it["slot"] == "feet":
		return bool(it.get("digitigrade", false)) == replaces_feet(rec, kit)
	if it["slot"] == "legs" and replaces_feet(rec, kit):
		var h = it.get("hides")
		return bool(it.get("loose", false)) or bool(it.get("digitigrade", false)) or (h != null and int(h) < 900)
	return true


static func parts(rec: Dictionary, kit: Dictionary) -> Array:
	var out := [{"key": key(kit["base_glb"]), "mesh": "*", "role": "base", "slot": "base"}]
	var hat = item(rec, kit, "head")
	# a four-armed top's lower sleeves are a piece of their own (sleeves2), left off a cybernetic pair (a bare mod)
	var bare := false
	for m in mods(rec, kit):
		bare = bare or m.get("bare", false)
	for slot in SLOTS:
		var it = item(rec, kit, slot)
		if it != null and not (slot == "hair" and hat != null and hat.get("covers_hair", false)):
			out.append({"key": key(it["glb"]), "mesh": "*", "role": slot if slot == "hair" or slot == "beard" else "armour", "slot": slot})
		if it != null and it.has("sleeves2") and not bare:
			out.append({"key": key(it["sleeves2"]), "mesh": "*", "role": "armour", "slot": slot})
	for m in mods(rec, kit):
		out.append({"key": key(m["glb"]), "mesh": "*", "role": "mod", "slot": "mods"})
	return out


static func unbits(b64: String, n: int) -> PackedByteArray:
	var raw := Marshalls.base64_to_raw(b64)
	var out := PackedByteArray()
	out.resize(n)
	for i in n:
		out[i] = (raw[i >> 3] >> (i & 7)) & 1
	return out


static func hidden(rec: Dictionary, kit: Dictionary) -> PackedByteArray:
	var n: int = int(kit["base_tris"])
	var o := PackedByteArray()
	o.resize(n)
	for slot in SLOTS:
		var it = item(rec, kit, slot)
		if it == null or not it.has("hide"):
			continue
		var b := unbits(it["hide"], n)
		for i in n:
			o[i] |= b[i]
	# a mod that replaces part of the body (cybernetic arms in place of the arms) hides the skin it replaces
	for it in mods(rec, kit):
		if it.has("hide"):
			var b := unbits(it["hide"], n)
			for i in n:
				o[i] |= b[i]
	return o


# the base's small parts drawn over the skin (the nipples: "Human.nipple") that a worn item covers whole (kit item
# hide_parts), as { material name: true }: never in a hide, they are left out as a surface (KCHAR.hiddenParts)
static func hidden_parts(rec: Dictionary, kit: Dictionary) -> Dictionary:
	var out := {}
	for slot in SLOTS:
		var it = item(rec, kit, slot)
		if it != null:
			for m in it.get("hide_parts", []):
				out[m] = true
	# and a mod's (an animal head leaves out the lips, ears, brows, lashes and eyes it covers)
	for it in mods(rec, kit):
		for m in it.get("hide_parts", []):
			out[m] = true
	return out


static func blank(kit: Dictionary) -> Dictionary:
	return {"body": kit["body"], "hair": null, "beard": null,
		"armour": {"torso": null, "legs": null, "feet": null, "head": null, "back": null, "implant": null, "gloves": null},
		"sliders": {}, "morph": {}, "ancestry": null, "skin": null, "hair_color": null, "eye_color": null, "people": null,
		"dye": {}, "facepaint": null, "makeup": null}


# ---- children (CHILDREN.md; core/charactermodels/tools/children.py): twin of KCHAR.youth. rec.age in years; under ADULT a
# MakeHuman body takes the child targets (kit.morph.child: per age [age, target, head, hips, scale]), weighed piecewise
# between the knots, the last fading out to ADULT as the age slider's young end comes in. {} for a grown record, else
# {k: per knot its weight, young, head, hips, scale}: the figure scales the body by scale, a clip's hips motion by hips,
# the face's points and mouth by head
const ADULT := 19.4


static func youth(rec: Dictionary, kit: Dictionary) -> Dictionary:
	var M: Dictionary = kit.get("morph", {}) if kit.get("morph") is Dictionary else {}
	var K: Array = M.get("child", []) if M.get("child") is Array else []
	var av: Variant = rec.get("age") if rec != null else null
	if K.is_empty() or av == null or not (float(av) < ADULT):
		return {}
	var a := float(av)
	var n := K.size()
	var k: Array = []
	k.resize(n)
	k.fill(0.0)
	var young := 0.0
	if a <= float(K[0][0]):
		k[0] = 1.0
	elif a >= float(K[n - 1][0]):
		young = minf(1.0, (a - float(K[n - 1][0])) / (ADULT - float(K[n - 1][0])))
		k[n - 1] = 1.0 - young
	else:
		for i in n - 1:
			if a < float(K[i + 1][0]):
				var f: float = (a - float(K[i][0])) / (float(K[i + 1][0]) - float(K[i][0]))
				k[i] = 1.0 - f
				k[i + 1] = f
				break
	var mix := func(c: int) -> float:
		var s := 0.0
		var t := 0.0
		for j in n:
			s += float(k[j]) * float(K[j][c])
			t += float(k[j])
		return s + (1.0 - t)
	return {"k": k, "young": young, "head": mix.call(2), "hips": mix.call(3), "scale": mix.call(4)}


# Godot only (no twin in 10-rig.js): a child drawn from pieces that hold no child shapes (a crowd figure's never do; a full
# figure's only where the pieces were built with them). The grown body at the age's stature, its head larger for it, so:
# {scale, head, stature: over a grown one's}, or {} for a grown record. youth()'s own scale is a correction on top of the child shapes, not a stature:
# taken alone it made a child of four 1.15 times a grown man.
const SMALL_M := {"mpfb_male": [[2.0, 0.87], [4.0, 1.03], [8.0, 1.28], [12.0, 1.49], [16.0, 1.70], [19.4, 1.75]],
	"mpfb_female": [[2.0, 0.86], [4.0, 1.02], [8.0, 1.27], [12.0, 1.50], [16.0, 1.61], [19.4, 1.64]]}
const SMALL_HEAD := [[2.0, 1.36], [4.0, 1.28], [8.0, 1.15], [12.0, 1.07], [16.0, 1.02], [19.4, 1.0]]


# the youngest body (small_child_weights) over the grown one, crown to sole, and the head's part of it (measured as drawn:
# tests/crowd_child_test.gd): the scale makes up for the one and takes off what the larger head adds
const SMALL_BODY := {"mpfb_male": 0.906, "mpfb_female": 0.92}
const SMALL_HEAD_SHARE := 0.117


static func _at_age(rows: Array, a: float) -> float:
	for i in range(1, rows.size()):
		if a < float(rows[i][0]):
			return lerpf(float(rows[i - 1][1]), float(rows[i][1]), clampf(inverse_lerp(float(rows[i - 1][0]), float(rows[i][0]), a), 0.0, 1.0))
	return float(rows[rows.size() - 1][1])


static func small_child(rec: Dictionary, kit: Dictionary) -> Dictionary:
	if youth(rec, kit).is_empty():
		return {}
	var rows: Array = SMALL_M.get(String(kit.get("body", "")), SMALL_M["mpfb_male"])
	var a := float(rec["age"])
	var stature := _at_age(rows, a) / float(rows[rows.size() - 1][1])
	var head := _at_age(SMALL_HEAD, a)
	var body := float(SMALL_BODY.get(String(kit.get("body", "")), SMALL_BODY["mpfb_male"])) * (1.0 + SMALL_HEAD_SHARE * (head - 1.0))
	return {"scale": stature / body, "head": head, "stature": stature}


# the shapes such a child does have: the youngest of the age slider and no bust; `rec`'s own face with them (null: none, a crowd's)
static func small_child_weights(kit: Dictionary, rec: Variant = null) -> PackedFloat64Array:
	var grown: Dictionary = (rec as Dictionary).duplicate(false) if rec is Dictionary else {}
	grown.erase("age")
	var w := morph_weights(grown, kit)
	for s in kit["morph"]["morphs"]:
		if s.get("group", "") != "Body":
			continue
		for k: String in ["minus", "plus"]:
			if s.has(k):
				w[int(s[k])] = 0.0
		if (s["id"] == "age" or s["id"] == "cupsize") and s.has("minus"):
			w[int(s["minus"])] = 1.0
	return w


static func morph_weights(rec: Dictionary, kit: Dictionary) -> PackedFloat64Array:
	var M: Dictionary = kit["morph"]
	var w := PackedFloat64Array()
	w.resize(M["targets"].size())
	var mv: Dictionary = rec.get("morph", {}) if rec.get("morph") != null else {}
	for s in M["morphs"]:
		var v := float(mv.get(s["id"], 0.0)) * float(s.get("reach", 1.0))
		if v < 0 and s.has("minus"):
			w[int(s["minus"])] = -v
		elif v > 0 and s.has("plus"):
			w[int(s["plus"])] = v
	var a = rec.get("ancestry")
	var A: Dictionary = M["ancestry"]
	if a != null:
		var total := 0.0
		for r in RACES:
			total += maxf(0.0, float(a.get(r, 0.0)))
		var base: Array = A["base"]
		var bsum: float = base[0] + base[1] + base[2]
		if total > 0:
			for k in RACES.size():
				var r: String = RACES[k]
				if A.get(r) != null:
					w[int(A[r])] = maxf(0.0, float(a.get(r, 0.0))) / total - float(base[k]) / bsum
	var y := youth(rec, kit)
	if not y.is_empty():      # a child: the other sliders' adult deltas damped (KCHAR.morphWeights)
		var young := float(y["young"])
		var age_s = null
		for s in M["morphs"]:
			var f := 1.0
			if s["id"] == "age":
				f = 0.0
				age_s = s
			elif s.get("group", "") == "Body":
				f = young if (s["id"] == "cupsize" or s["id"] == "firmness") else 0.3 + 0.7 * young
			elif s.get("group", "") == "Face":
				f = float(y["head"])
			if s.has("minus"):
				w[int(s["minus"])] *= f
			if s.has("plus"):
				w[int(s["plus"])] *= f
		for r in RACES:
			if A.get(r) != null:
				w[int(A[r])] *= float(y["head"])
		if age_s != null and age_s.has("minus"):
			w[int(age_s["minus"])] = young
		var K: Array = M["child"]
		for j in K.size():
			w[int(K[j][1])] = float(y["k"][j])
	return w


static func morph_joints(skel: Dictionary, kit: Dictionary, w: PackedFloat64Array) -> Dictionary:
	var M: Dictionary = kit["morph"]
	var J: Array = skel["joints"]
	var d := []
	for j in J:
		d.append(Vector3.ZERO)
	# float64 sums like the JS, then one Vector3 (float32) per joint
	var acc := []
	for j in J:
		acc.append([0.0, 0.0, 0.0])
	for t in M["morph_joints"]:
		var x: float = w[int(t)]
		if x == 0:
			continue
		for r in M["morph_joints"][t]:
			var v: Array = acc[int(r[0])]
			v[0] += x * float(r[1])
			v[1] += x * float(r[2])
			v[2] += x * float(r[3])
	for i in J.size():
		d[i] = Vector3(acc[i][0], acc[i][1], acc[i][2])
	for i in M["follow"]:
		var p: int = int(J[int(i)]["parent"])
		if p >= 0:
			d[int(i)] = d[p]
	var bind := []
	for j in J:
		bind.append(_v(j["t"]))
	var R: Array = fk(skel, bind)["R"]
	var t := []
	for i in J.size():
		var p: int = int(J[i]["parent"])
		if p < 0:
			t.append(bind[i] + d[i])
		else:
			t.append(bind[i] + R[p].inverse() * (d[i] - d[p]))
	return {"d": d, "t": t}


# ---- a child in the crowd (CHILDREN.md, "In the crowd") ----
# A crowd figure (KCharFigure crowd_lite) has no blend shapes. Grown, it is the default body, whatever its record's sliders
# say. A child's shape is baked into its light meshes at a whole year of age, so that a crowd's children share them; the
# child stands on that year's joints, scaled to the height its own record has by hand (its people's ancestry and its face
# put that up to 6 % off the plain child's of its age).

## the targets a child's body is mixed from (morph_weights): the ages' own and the age slider's young end
static func child_targets(kit: Dictionary) -> PackedInt32Array:
	var out := PackedInt32Array()
	for k in kit["morph"].get("child", []):
		out.append(int(k[1]))
	for s in kit["morph"]["morphs"]:
		if s["id"] == "age" and s.has("minus"):
			out.append(int(s["minus"]))
	return out


## how high the head joint stands over the ball of the foot, the joints at t (morph_joints), before the figure's scale
static func head_height(skel: Dictionary, t: Array) -> float:
	var P: Array = fk(skel, t)["P"]
	var J: Array = skel["joints"]
	var y := 0.0
	for i in J.size():
		if J[i]["name"] == "Head":
			y += (P[i] as Vector3).y
		elif J[i]["name"] == "LeftToeBase":
			y -= (P[i] as Vector3).y
	return y


## what a child of the crowd is drawn with, {} for a grown record: {step: the whole year its body is baked at (the youngest
## age target's at the least), w, morph: that year's weights and joints, hips, head: that year's (youth), scale: its stature}
static func crowd_child(skel: Dictionary, kit: Dictionary, rec: Dictionary) -> Dictionary:
	var y := youth(rec, kit)
	if y.is_empty():
		return {}
	var step := clampi(roundi(float(rec["age"])), ceili(float(kit["morph"]["child"][0][0])), floori(ADULT))
	var year := {"age": float(step)}
	var yy := youth(year, kit)
	var w := morph_weights(year, kit)
	var m := morph_joints(skel, kit, w)
	var by_hand := head_height(skel, morph_joints(skel, kit, morph_weights(rec, kit))["t"])
	return {"step": step, "w": w, "morph": m, "hips": yy["hips"], "head": yy["head"],
		"scale": float(y["scale"]) * by_hand / head_height(skel, m["t"])}


# ---- peoples ----
static func _hex(c: String) -> Array:
	return [c.substr(1, 2).hex_to_int(), c.substr(3, 2).hex_to_int(), c.substr(5, 2).hex_to_int()]


static func _tohex(v: Array) -> String:
	var s := "#"
	for x in v:
		s += "%02x" % int(clampf(_round(x), 0, 255))
	return s


static func along(stops: Array, u: float) -> String:
	if stops.size() == 1:
		return stops[0]
	var f := u * (stops.size() - 1)
	var i: int = mini(stops.size() - 2, int(floor(f)))
	var k := f - i
	var a := _hex(stops[i])
	var b := _hex(stops[i + 1])
	return _tohex([a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k])


static func _mix(x: String, y: String, k: float) -> String:
	var a := _hex(x)
	var b := _hex(y)
	return _tohex([a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k])


# Godot only (no twin in 10-rig.js): an outlaw band's tier is dressed by the band and bodied by its home people
# (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.1). Its outfit's `body_from` names that people, or lists
# [[people, weight], ...] to draw one. The peoples by id, the base file and the Godot-native overlay merged, are read
# from data/characters the first time a tier asks; a test or a tool may fill `home_peoples` first.
static var home_peoples: Dictionary = {}


static func home_people(spec: Variant, r) -> Dictionary:
	if home_peoples.is_empty():
		var nat_kits: GDScript = load("res://krator/character/kchar_native_kits.gd")
		for p_v: Variant in nat_kits.call("load_merged_peoples_array", "res://data/characters"):
			if p_v is Dictionary and (p_v as Dictionary).has("id"):
				home_peoples[String((p_v as Dictionary)["id"])] = p_v
	var pid := ""
	if spec is String or spec is StringName:
		pid = String(spec)
	elif spec is Array and (spec as Array).size() > 0:
		var tot := 0.0
		for e_v: Variant in spec:
			tot += float((e_v as Array)[1]) if e_v is Array and (e_v as Array).size() > 1 else 1.0
		var x: float = r.next() * tot
		var acc := 0.0
		for e_v: Variant in spec:
			var e: Array = e_v if e_v is Array else [e_v, 1.0]
			acc += float(e[1]) if e.size() > 1 else 1.0
			pid = String(e[0])
			if x < acc:
				break
	var hp: Variant = home_peoples.get(pid)
	return hp as Dictionary if hp is Dictionary else {}


static func stranger(sd: int, kit: Dictionary, people = null, spread := 0.45, region = "") -> Dictionary:
	var r = KRand.Stream.new(sd)
	var rec := blank(kit)
	var P: Dictionary = people if people != null else {}
	var reg_str: String = String(region) if region != null else ""
	var styles = P.get("styles", {}).get(String(kit["body"]).trim_prefix("mpfb_"))
	# a people with its own clothes dresses a stranger in one tier's outfit (as KCHAR.stranger; optional `region` filters outfits[t].region)
	var outfits = P.get("outfits", {}).get(String(kit["body"]).trim_prefix("mpfb_"))
	var outfit = null
	if outfits != null and P.has("tiers"):
		var tiers: Array = P["tiers"]
		var t_sum := 1.0
		if reg_str != "":
			var reg_tiers := []
			var rs := 0.0
			for tw in tiers:
				var o_cand = outfits.get(tw[0])
				if o_cand is Dictionary and String(o_cand.get("region", "")) == reg_str and float(tw[1]) > 0.0:
					reg_tiers.append(tw)
					rs += float(tw[1])
			if reg_tiers.size() > 0:
				tiers = reg_tiers
				t_sum = rs if rs > 0.0 else 1.0
		var x: float = r.next() * t_sum
		var acc := 0.0
		for t in tiers.size():
			acc += float(tiers[t][1])
			if x < acc or t == tiers.size() - 1:
				rec["tier"] = tiers[t][0]
				outfit = outfits.get(rec["tier"])
				break
	# the people the body is drawn from: the people itself, or an outlaw tier's home people (`body_from`, above)
	var PB: Dictionary = P
	if outfit is Dictionary and (outfit as Dictionary).get("body_from") != null:
		var hp := home_people((outfit as Dictionary)["body_from"], r)
		if not hp.is_empty():
			PB = hp
			styles = PB.get("styles", {}).get(String(kit["body"]).trim_prefix("mpfb_"))
	# a people's mods and its tier's, where the body has them (no draw of their own)
	var md := []
	var mod_ids: Array = P.get("mods", []) + (PB.get("mods", []) if PB != P else []) + (outfit.get("mods", []) if outfit != null else [])
	for id in mod_ids:
		for it in items_of(kit, id, "mods"):
			md.append(id)
	if md.size():
		rec["mods"] = md
	for slot in SLOTS:
		if outfit != null and slot != "hair" and slot != "beard":
			var want = outfit.get(slot)
			var ok := false
			for it in (items_of(kit, want, slot) if want != null else []):
				ok = ok or fits(it, rec, kit)
			rec["armour"][slot] = want if ok else null
			continue
		if slot == "head" or slot == "back" or slot == "implant" or slot == "gloves":
			rec["armour"][slot] = null
			continue
		var sex := String(kit["body"]).trim_prefix("mpfb_")
		var have := []
		for it in items_in(kit, slot):     # a culture's own clothes go only to its people's strangers
			if (it.get("culture") == null or it.get("culture") == P.get("id") or it.get("culture") == PB.get("id")) and (slot != "hair" or it.get("gender") == null or it.get("gender") == sex) and fits(it, rec, kit):
				have.append(it)
		if slot == "hair" and styles != null:
			var pref := []
			for it in have:
				if styles.has(it["id"]):
					pref.append(it)
			if pref.size() and r.next() < float(PB.get("style_share", 0.75)):   # the people's share of its own styles (10-rig.js)
				have = pref
		var odds: float = float(PB.get("beard", 0.4)) if slot == "beard" else (0.92 if slot == "hair" else 0.9)
		var id = null
		if have.size() and r.next() < odds:
			id = have[int(floor(r.next() * have.size()))]["id"]
		if outfit != null and outfit.has(slot):
			var ow = outfit.get(slot)
			var ok2 := false
			for it in (items_of(kit, ow, slot) if ow != null else []):
				ok2 = ok2 or fits(it, rec, kit)
			id = ow if ok2 else null
		if slot == "hair" or slot == "beard":
			rec[slot] = id
		else:
			rec["armour"][slot] = id
	rec["morph"] = {}
	var bias: Dictionary = PB.get("morph", {})
	for s in kit["morph"]["morphs"]:
		# an expression (the grin) is worn only when a people's or a record's morph names it: no draw, no crowd changes
		if s.get("group", "") == "Expression" and not bias.has(s["id"]):
			continue
		var v: float
		if bias.has(s["id"]):
			var lr: Array = bias[s["id"]]
			v = lr[0] + (lr[1] - lr[0]) * r.next()
		elif s["id"] == "age":
			v = AGE[0] + (AGE[1] - AGE[0]) * r.next()
		else:
			v = (r.next() * 2 - 1) * spread * (1.0 if s["group"] == "Face" else 0.8)
		v = _round(v * 100) / 100
		if v != 0:
			rec["morph"][s["id"]] = v
	var A: Dictionary = PB.get("ancestry", {"african": [0, 1], "asian": [0, 1], "caucasian": [0, 1]})
	rec["ancestry"] = {}
	for k in RACES:
		var lr: Array = A.get(k, [0, 0])
		rec["ancestry"][k] = _round((lr[0] + (lr[1] - lr[0]) * r.next()) * 100) / 100
	rec["skin"] = along(PB.get("skin", ["#f1d2bd", "#c58c63", "#5a3a26"]), r.next())
	var hairs: Array = PB.get("hair", ["#2a1d15", "#5a3a22", "#8a6238", "#c9a35a"])
	var hair: String = hairs[int(floor(r.next() * hairs.size()))]
	var age := float(rec["morph"].get("age", 0.0))
	var grey := float(PB.get("grey", 0.45))
	if age > grey:
		hair = _mix(hair, "#b8b4ae", minf(1.0, (age - grey) / (1 - grey) * (0.6 + 0.6 * r.next())))
	rec["hair_color"] = hair
	var eyes: Array = PB.get("eyes", ["#3b2414", "#5a3a22", "#6e5a2e", "#4a5a3a", "#4e6a80"])
	rec["eye_color"] = eyes[int(floor(r.next() * eyes.size()))]
	if PB.get("coat") != null:            # a furred people's coat (as KCHAR.stranger)
		rec["coat"] = PB["coat"]
	if outfit != null and outfit.get("hold") != null:
		rec["hold"] = (outfit["hold"] as Dictionary).duplicate(true)
	if P.get("godot_native", false):
		var sc_spec = outfit.get("scale") if (outfit is Dictionary and outfit.has("scale")) else PB.get("scale", P.get("scale"))
		if sc_spec is Array and (sc_spec as Array).size() >= 2:
			rec["scale"] = _round((float(sc_spec[0]) + (float(sc_spec[1]) - float(sc_spec[0])) * r.next()) * 100.0) / 100.0
		elif sc_spec is float or sc_spec is int:
			rec["scale"] = float(sc_spec)
		if outfit is Dictionary and outfit.get("skin") is Array and (outfit["skin"] as Array).size() > 0:
			rec["skin"] = along(outfit["skin"], r.next())
		if outfit is Dictionary and outfit.get("morph") is Dictionary:
			if not (rec.get("morph") is Dictionary):
				rec["morph"] = {}
			var om: Dictionary = outfit["morph"] as Dictionary
			for mk_v: Variant in om.keys():
				var mk: String = str(mk_v)
				var mv_spec: Variant = om[mk_v]
				if mv_spec is Array and (mv_spec as Array).size() >= 2:
					(rec["morph"] as Dictionary)[mk] = _round((float((mv_spec as Array)[0]) + (float((mv_spec as Array)[1]) - float((mv_spec as Array)[0])) * r.next()) * 100.0) / 100.0
				elif mv_spec is float or mv_spec is int:
					(rec["morph"] as Dictionary)[mk] = float(mv_spec)
			age = float((rec["morph"] as Dictionary).get("age", age))
		if outfit is Dictionary and outfit.get("sliders") is Dictionary:
			rec["sliders"] = (outfit["sliders"] as Dictionary).duplicate(true)
		if outfit is Dictionary and outfit.get("ancestry") is Dictionary:
			rec["ancestry"] = (outfit["ancestry"] as Dictionary).duplicate(true)
		if outfit is Dictionary and outfit.get("hair_colors") is Array and (outfit["hair_colors"] as Array).size() > 0:
			var oh: Array = outfit["hair_colors"]
			var hc: String = oh[int(floor(r.next() * oh.size()))]
			if age > grey:
				hc = _mix(hc, "#b8b4ae", minf(1.0, (age - grey) / (1 - grey) * (0.6 + 0.6 * r.next())))
			rec["hair_color"] = hc
		if outfit is Dictionary and outfit.get("eye_colors") is Array and (outfit["eye_colors"] as Array).size() > 0:
			var oe: Array = outfit["eye_colors"]
			rec["eye_color"] = oe[int(floor(r.next() * oe.size()))]
		if outfit is Dictionary and outfit.get("facepaint") != null:
			rec["facepaint"] = (outfit["facepaint"] as Dictionary).duplicate(true)
	rec["people"] = P.get("id")
	return rec


# a people's child (twin of KCHAR.child): age in years (< 0: drawn from people.children.ages, 3 to 12); the children's
# wardrobe only (a children's outfit of the people's, else each slot drawn), face sliders at 0.6 of a stranger's spread
# and the people's face biases, no body or age slider, no beard, headgear or mods, hair never grey
static func child(sd: int, kit: Dictionary, people = null, age := -1.0) -> Dictionary:
	var r = KRand.Stream.new(sd)
	var rec := blank(kit)
	var P: Dictionary = people if people != null else {}
	var C: Dictionary = P.get("children", {}) if P.get("children") is Dictionary else {}
	var sex := String(kit["body"]).trim_prefix("mpfb_")
	var ages: Array = C.get("ages", [3, 12])
	var a: float = age if age >= 0.0 else float(ages[0]) + (float(ages[1]) - float(ages[0])) * r.next()
	rec["age"] = _round(a * 10) / 10
	rec["tier"] = "child"
	var outs = C.get("outfits", {}).get(sex)
	var o = null
	if outs is Array and (outs as Array).size() > 0:
		o = outs[int(floor(r.next() * outs.size()))]
	for slot in ["torso", "legs", "feet"]:
		var id = null
		if o != null:
			var want = o.get(slot)
			if want != null:
				for it in items_of(kit, want, slot):
					if bool(it.get("child", false)):
						id = want
						break
		else:
			var have := []
			for it in items_in(kit, slot):
				if bool(it.get("child", false)):
					have.append(it)
			if have.size() and r.next() < (0.8 if slot == "feet" else 1.0):
				id = have[int(floor(r.next() * have.size()))]["id"]
		rec["armour"][slot] = id
	var hairs := []
	for it in items_in(kit, "hair"):
		if bool(it.get("child", false)):
			hairs.append(it)
	var styles = C.get("styles", {}).get(sex)
	if styles == null:
		styles = P.get("styles", {}).get(sex)
	if styles != null:
		var pref := []
		for it in hairs:
			if styles.has(it["id"]):
				pref.append(it)
		if pref.size():
			hairs = pref
	rec["hair"] = hairs[int(floor(r.next() * hairs.size()))]["id"] if hairs.size() and r.next() < 0.95 else null
	rec["morph"] = {}
	var bias: Dictionary = P.get("morph", {})
	for s in kit["morph"]["morphs"]:
		if s.get("group", "") != "Face":
			continue
		var v: float
		if bias.has(s["id"]):
			var lr: Array = bias[s["id"]]
			v = lr[0] + (lr[1] - lr[0]) * r.next()
		else:
			v = (r.next() * 2 - 1) * 0.45 * 0.6
		v = _round(v * 100) / 100
		if v != 0:
			rec["morph"][s["id"]] = v
	var A: Dictionary = P.get("ancestry", {"african": [0, 1], "asian": [0, 1], "caucasian": [0, 1]})
	rec["ancestry"] = {}
	for k in RACES:
		var lr: Array = A.get(k, [0, 0])
		rec["ancestry"][k] = _round((lr[0] + (lr[1] - lr[0]) * r.next()) * 100) / 100
	rec["skin"] = along(P.get("skin", ["#f1d2bd", "#c58c63", "#5a3a26"]), r.next())
	var hc: Array = P.get("hair", ["#2a1d15", "#5a3a22", "#8a6238", "#c9a35a"])
	rec["hair_color"] = hc[int(floor(r.next() * hc.size()))]
	var eyes: Array = P.get("eyes", ["#3b2414", "#5a3a22", "#6e5a2e", "#4a5a3a", "#4e6a80"])
	rec["eye_color"] = eyes[int(floor(r.next() * eyes.size()))]
	if P.get("coat") != null:
		rec["coat"] = P["coat"]
	rec["people"] = P.get("id")
	return rec


# the capsules a garment's cloth chains stay out of, their radii under morph weights w (as KCHAR.colliders)
static func colliders(skel: Dictionary, w: PackedFloat64Array, d: Array = []) -> Array:
	var out := []
	# d (morph_joints' d): the seat's rest ends moved into the morphed body, each with its joint, its offset from the
	# joint scaled as the radius is (KCHAR.colliders: in a child of 8 the base's buttocks are at its shoulders)
	var P := []
	if not d.is_empty():
		var t0 := []
		for j in skel["joints"]:
			t0.append(_v(j["t"]))
		P = fk(skel, t0)["P"]
	for c in skel.get("colliders", []):
		var r: float = float(c["r"])
		for t in c.get("dr", {}):
			var ti := int(t)
			if ti < w.size():
				r += w[ti] * float(c["dr"][t])
		# the seat's have rest ends (pa, pb: the body's model space) carried by joints a and b
		# the push's end radii (ra, rb) scale with the capsule's
		var k: float = maxf(0.01, r) / float(c["r"])
		var pa = _v(c["pa"]) if c.has("pa") else null
		var pb = _v(c["pb"]) if c.has("pb") else null
		if not P.is_empty():
			if pa != null:
				pa = (P[int(c["a"])] as Vector3) + _dv(d[int(c["a"])]) + (pa - (P[int(c["a"])] as Vector3)) * k
			if pb != null:
				pb = (P[int(c["b"])] as Vector3) + _dv(d[int(c["b"])]) + (pb - (P[int(c["b"])] as Vector3)) * k
		out.append({"a": int(c["a"]), "b": int(c["b"]), "r": maxf(0.01, r), "pa": pa, "pb": pb,
			"ra": float(c.get("ra", c["r"])) * k, "rb": float(c.get("rb", c["r"])) * k})
	return out


# activity(table, act, ctx) (10-rig.js KCHAR.activity): what a simulated person doing act looks like, from
# data/activities.json. ctx: { seed, furniture, trade, role }; the override by furniture wins, then trade, then role; one
# clip of the list per person by KRand.hash(seed, the id's salt). Returns { act, clip, prop, enter, exit, gap, mapped }.
# prop names one hand for every clip of the act: hold it through KCharFigure.hold_for(clip, prop), which puts a drink or a food
# in the hand the clip lifts
static func act_salt(id: String) -> int:
	var h := 0
	for i in id.length():
		h = (h * 31 + id.unicode_at(i)) & 0x7fffffff
	return h


static func _act_over(m, k) -> Variant:
	if k == null or not (m is Dictionary) or not m.has(k):
		return null
	var o = m[k]
	return {"clips": [o]} if o is String else o


# activity_layers(table, act, ctx): the entry act stands for (its aliases followed, or the table's fallback) and what ctx lays
# over it, nearest first: { act, entry, mapped, layers, by_furniture (the first layer is the furniture's) }. activity() takes
# the first clips and the first prop it finds in them; a caller that has to choose among the clips itself reads the layers
# (sim_crowd.gd: only what a person can do where they stand)
static func activity_layers(table: Dictionary, act: String, ctx: Dictionary = {}) -> Dictionary:
	var A: Dictionary = table.get("activities", {})
	var id := act
	var e = A.get(id)
	var n := 0
	while e != null and e.has("alias") and n < 8:
		id = e["alias"]
		e = A.get(id)
		n += 1
	var mapped: bool = e != null
	if e == null:
		id = table.get("fallback", "IDLE")
		e = A.get(id, {"clips": ["idle"]})
	var layers: Array = []
	var furniture_over = _act_over(e.get("by_furniture"), ctx.get("furniture"))
	for cand in [
		furniture_over,
		_act_over(e.get("by_trade"), ctx.get("trade")),
		_act_over(e.get("by_role"), ctx.get("role")),
		_act_over(e.get("by_people"), ctx.get("people")),
		e,
	]:
		if cand is Dictionary:
			layers.append(cand)
	return {"act": id, "entry": e, "mapped": mapped, "layers": layers, "by_furniture": furniture_over is Dictionary}


# one clip of a list per person, the same one every time they are asked
static func act_pick(clips: Array, act: String, seed: int) -> String:
	if clips.size() < 2:
		return clips[0]
	return clips[floori(KRand.unit(KRand.hash_ints(seed, [act_salt(act)])) * clips.size())]


static func activity(table: Dictionary, act: String, ctx: Dictionary = {}) -> Dictionary:
	var at := activity_layers(table, act, ctx)
	var layers: Array = at["layers"]
	var clips: Array = ["idle"]
	for lay in layers:
		if (lay as Dictionary).has("clips"):
			clips = lay["clips"]
			break
	var seed := int(ctx.get("seed", 0)) if ctx.get("seed") != null else 0
	var out := {"act": at["act"], "clip": act_pick(clips, at["act"], seed), "gap": at["entry"].get("gap"), "mapped": at["mapped"]}
	for k in ["prop", "enter", "exit"]:
		var val = null
		for lay in layers:
			if (lay as Dictionary).has(k):
				val = lay[k]
				break
		out[k] = val
	return out


# speech_plan(text, opts) (10-rig.js KCHAR.speechPlan): turns a dialogue line into timed mouth & lip viseme beats with
# zero audio needed. Classes: 0 open (a), 1 round (o/u/w), 2 wide (e/i/y), 3 dent (f/v/s/t/d/n/l/r/k partial closure),
# 4 press (m/b/p full lip press, open=0). Pauses on spaces, commas and sentence stops, shutting when done.
static func _viseme_class(ch: String) -> int:
	if ch == "m" or ch == "b" or ch == "p":
		return 4
	if ch == "o" or ch == "u" or ch == "w" or ch == "q":
		return 1
	if ch == "e" or ch == "i" or ch == "y":
		return 2
	if ch == "a":
		return 0
	return 3


static func _is_letter(code: int) -> bool:
	return (code >= 97 and code <= 122) or (code >= 65 and code <= 90) or code >= 192


static func speech_plan(text: String, opts: Dictionary = {}) -> Dictionary:
	var rx := RegEx.new()
	rx.compile("\\[[^\\]]*\\]")
	var s: String = rx.sub(text, " ", true).strip_edges()
	var rate: float = maxf(0.4, float(opts.get("rate", 1.0)))
	var k: float = 1.0 / rate
	var steps: Array = []
	var t: float = 0.0
	var i: int = 0
	var n: int = s.length()
	var word_idx: int = 0
	while i < n:
		var ch: String = s.substr(i, 1)
		if ch == "." or ch == "!" or ch == "?" or ch == "…":
			var bang: bool = ch == "!" or ch == "?"
			if bang and not steps.is_empty():
				var prev_d: Dictionary = steps[steps.size() - 1]
				prev_d["brow"] = maxf(float(prev_d["brow"]), 0.65)
			while i < n:
				var c2: String = s.substr(i, 1)
				if c2 != "." and c2 != "!" and c2 != "?" and c2 != "…":
					break
				i += 1
			var pd: float = 0.28 * k
			steps.append({"t0": t, "t1": t + pd, "open": 0.0, "vowel": 4, "brow": 0.0, "blink": true})
			t += pd
			continue
		if ch == "," or ch == ";" or ch == ":" or ch == "—" or ch == "–":
			i += 1
			var cd: float = 0.16 * k
			steps.append({"t0": t, "t1": t + cd, "open": 0.0, "vowel": 4, "brow": 0.0, "blink": false})
			t += cd
			continue
		if not _is_letter(s.unicode_at(i)):
			var had_word: bool = (not steps.is_empty()) and float((steps[steps.size() - 1] as Dictionary)["open"]) > 0.12
			while i < n and not _is_letter(s.unicode_at(i)) and not ",;:—–.!?…".contains(s.substr(i, 1)):
				i += 1
			if had_word and i < n:
				var wd: float = 0.042 * k
				var pv: int = int((steps[steps.size() - 1] as Dictionary)["vowel"])
				steps.append({"t0": t, "t1": t + wd, "open": 0.08, "vowel": pv, "brow": 0.0, "blink": false})
				t += wd
			continue
		var w0: int = i
		while i < n and (_is_letter(s.unicode_at(i)) or s.substr(i, 1) == "'"):
			i += 1
		var word: String = s.substr(w0, i - w0).to_lower().replace("'", "")
		if word.is_empty():
			continue
		var syl_in_word: int = 0
		var j: int = 0
		var wl: int = word.length()
		while j < wl:
			var c0: String = word.substr(j, 1)
			var vc: int = _viseme_class(c0)
			j += 1
			while j < wl and _viseme_class(word.substr(j, 1)) == vc:
				j += 1
			if vc == 2 and c0 == "e" and j == wl and wl > 3 and syl_in_word > 0:
				continue
			var is_vowel: bool = vc <= 2
			var stressed: bool = is_vowel and syl_in_word == 0 and (wl >= 4 or (word_idx % 3) == 0)
			var dur: float = (0.066 if vc == 4 else (0.055 if vc == 3 else (0.112 if stressed else 0.092))) * k
			var op: float = 0.0 if vc == 4 else (0.30 if vc == 3 else (0.96 if stressed else 0.72))
			var br: float = 0.38 if (stressed and (word_idx % 2) == 0) else 0.0
			steps.append({"t0": t, "t1": t + dur, "open": op, "vowel": vc, "brow": br, "blink": false})
			t += dur
			if is_vowel:
				syl_in_word += 1
		word_idx += 1
	return {"duration": t, "steps": steps}


static func speech_sample(plan: Dictionary, t: float) -> Dictionary:
	var L: Array = plan.get("steps", [])
	var dur: float = float(plan.get("duration", 0.0))
	if L.is_empty() or t < 0.0 or t >= dur:
		return {"active": false, "open": 0.0, "vowel": 4, "brow": 0.0, "blink": false}
	var lo: int = 0
	var hi: int = L.size() - 1
	while lo < hi:
		var mid: int = (lo + hi) >> 1
		if t >= float((L[mid] as Dictionary)["t1"]):
			lo = mid + 1
		else:
			hi = mid
	var st: Dictionary = L[lo]
	var t0: float = float(st["t0"])
	var t1: float = float(st["t1"])
	var u: float = (t - t0) / (t1 - t0) if t1 > t0 else 0.5
	var vc: int = int(st["vowel"])
	var env: float = (0.45 + 0.55 * sin(PI * clampf(u, 0.0, 1.0))) if vc <= 2 else 1.0
	return {"active": true, "open": float(st["open"]) * env, "vowel": vc, "brow": float(st["brow"]), "blink": bool(st["blink"]) and u < 0.25}

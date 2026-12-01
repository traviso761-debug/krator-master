extends RefCounted
## The puna's animals' anatomy for the run-time rig (krator/fauna_autorig.gd), measured off Guari's own pack
## (godot/data/guari/fauna/fauna.glb, the fauna kit's meshes: they face +Z, stand on y = 0, +X their left): where each
## animal's joints are, which bones may take which vertices, and how it walks.
##   the camelids    the cushion llama and the alpaca PACE (a side's two legs together, as camelids do), and the vicuna (the
##                   llama's mesh, slighter, in the wild one's cinnamon: PLAN-PLATEAU.md's "vicuna-like grazers")
##   the puma        a four-beat walk; its third clip a crouch on the ledge, not a graze
##   the viscacha    a rodent's hop (the hind legs together, then the fore)
##   the flamingo    a wader's walk; its third clip the filter (the head down in the water, the bill upside down)
##   the condor      a perched bird: a waddle, tearing at a carcass, and the wings held out to the sun



## a quadruped's bones and gates from its measurements:
##   lx the legs' half-gauge, fz bz the fore and hind legs' z, belly the trunk's underside, top_f top_b the legs' tops
##   (inside the trunk), knee hock the lower joints, foot the pastern; pelvis spine chest the trunk's line; neck (one or
##   two points), head, muzzle, ear [base, tip] (the left; the right mirrors), tail (points, the last its tip); zr a leg's reach in z
static func quad(m: Dictionary) -> Dictionary:
	var bones: Array = []
	var neck: Array = m["neck"]
	bones.append(["Pelvis", "", m["pelvis"], m["spine"]])
	bones.append(["Spine", "Pelvis", m["spine"], m["chest"]])
	bones.append(["Chest", "Spine", m["chest"], neck[0]])
	var nn: Array = []
	for k in range(neck.size()):
		var nm := "Neck%d" % (k + 1)
		var nxt: Vector3 = neck[k + 1] if k + 1 < neck.size() else m["head"]
		bones.append([nm, "Chest" if k == 0 else "Neck%d" % k, neck[k], nxt])
		nn.append(nm)
	bones.append(["Head", nn[nn.size() - 1], m["head"], m["muzzle"]])
	var ear: Array = m["ear"]
	bones.append(["EarL", "Head", ear[0], ear[1]])
	bones.append(["EarR", "Head", _mx(ear[0]), _mx(ear[1])])
	var tail: Array = m["tail"]
	var tn: Array = []
	for k in range(tail.size() - 1):
		var nm2 := "Tail%d" % (k + 1)
		bones.append([nm2, "Pelvis" if k == 0 else "Tail%d" % k, tail[k], tail[k + 1]])
		tn.append(nm2)
	var lx: float = m["lx"]
	var gates := {}
	var belly: float = m["belly"]
	var zr: float = m["zr"]
	for L: String in ["FL", "FR", "BL", "BR"]:
		var fore := L.begins_with("F")
		var sx := 1.0 if L.ends_with("L") else -1.0
		var z: float = m["fz"] if fore else m["bz"]
		var top: float = m["top_f"] if fore else m["top_b"]
		var mid: float = m["knee"] if fore else m["hock"]
		var ft: float = m["foot"]
		bones.append([L + "_Up", "Chest" if fore else "Pelvis", Vector3(sx * lx, top, z), Vector3(sx * lx, mid, z)])
		bones.append([L + "_Lo", L + "_Up", Vector3(sx * lx, mid, z), Vector3(sx * lx, ft, z)])
		bones.append([L + "_Ft", L + "_Lo", Vector3(sx * lx, ft, z), Vector3(sx * lx, 0.0, z + 0.05)])
		# a leg weighs on its own side, under the trunk's middle, within its reach fore and aft
		var box := AABB(Vector3(0.008 if sx > 0.0 else -1.0, -0.2, z - zr), Vector3(0.992, belly + 0.08 + 0.2, 2.0 * zr))
		for part: String in ["_Up", "_Lo", "_Ft"]:
			gates[L + part] = {"box": box}
	# the trunk keeps off the lower legs
	for b: String in ["Pelvis", "Spine", "Chest"]:
		gates[b] = {"box": AABB(Vector3(-5, belly - 0.10, -5), Vector3(10, 10, 10))}
	for b2: String in nn + ["Head", "EarL", "EarR"]:
		gates[b2] = {"box": AABB(Vector3(-5, belly, float(m["chest"].z) - 0.05), Vector3(10, 10, 10))}
	# the tail only behind its root (the rump stays with the pelvis)
	for b3: String in tn:
		gates[b3] = {"box": AABB(Vector3(-5, -5, -10), Vector3(10, 10, 10.0 + float((tail[0] as Vector3).z) + 0.03))}
	var spec := {"kind": "quad", "bones": bones, "gates": gates, "neck": nn, "share": m.get("share", [0.6, 0.4] if nn.size() == 2 else [1.0]),
		"head": "Head", "muzzle": m["muzzle"], "tail": tn, "leg_len": m["top_b"]}
	if m.has("hw"):
		spec["masses"] = _masses(m)
	for k2: String in ["gait", "cycle", "swing", "flex", "bob", "graze_y", "head_world", "share", "third", "third_len", "crouch_drop", "tint"]:
		if m.has(k2):
			spec[k2] = m[k2]
	return spec


## the masses that join each leg to the body at its side (krator/fauna_autorig.gd, THE MASSES), from the trunk's measures:
## hw its half-width at its widest, top_s top_h its back over the shoulder and the hip, leg_r a lower leg's radius; ks kh
## the shoulder's and the haunch's heft, sf how far forward the stifle stands (a camelid's long free thigh, a rodent's
## crouched haunch)
static func _masses(m: Dictionary) -> Array:
	var out: Array = []
	var hw: float = m["hw"]
	var belly: float = m["belly"]
	var lx: float = m["lx"]
	var fz: float = m["fz"]
	var bz: float = m["bz"]
	var lr: float = m["leg_r"]
	var df: float = float(m["top_s"]) - belly
	var dh: float = float(m["top_h"]) - belly
	var ks: float = m.get("ks", 1.0)
	var kh: float = m.get("kh", 1.0)
	var sf: float = m.get("sf", 1.0)
	# THE NECK'S ROOT: the neck does not butt onto the trunk's front as a tube; it flares, deep and wide, into the withers
	# above and the brisket below. A loft along the neck's own line, from inside the chest to two thirds of the way up its
	# first bone, weighted from the chest to the neck (so it bows with the neck in the graze); "neck_r" the neck's own
	# half-width and half-depth where the flare ends
	if m.has("neck_r"):
		var nk: Array = m["neck"]
		var n0: Vector3 = nk[0]
		var n1: Vector3 = nk[1] if nk.size() > 1 else (m["head"] as Vector3)
		var d := (n1 - n0).normalized()
		var L := n0.distance_to(n1)
		# the neck as measured 0.7 up its first bone: its half-width, and how far it reaches behind (up the crest) and in front
		# (the throat) of the bone's line; the flare ends on the neck's own middle at a hair under its own size, so it
		# vanishes into the neck instead of standing proud of it as a ridge
		var nr: Array = m["neck_r"]
		var az := d.cross(Vector3.RIGHT).normalized()
		var off := 0.5 * (float(nr[1]) - float(nr[2]))
		var top := n0.lerp(n1, 0.7) + az * off
		# set high, so its top fills the withers' notch where the neck's top line meets the back
		var root := n0 - d * (0.35 * L) + Vector3(0.0, 0.10 * df, -0.05 * df)
		var mid := n0 + d * (0.15 * L) + az * (0.8 * off) + Vector3(0.0, 0.02 * df, 0.02 * df)
		out.append({"bones": ["Chest", "Neck1"], "blend": [0.35, 0.8], "pts": [root, mid, top],
			"rx": [0.62 * hw, 0.50 * hw, 0.95 * float(nr[0])], "rz": [0.34 * df, 0.28 * df, 0.95 * 0.5 * (float(nr[1]) + float(nr[2]))]})
	for sd: String in ["L", "R"]:
		var sx := 1.0 if sd == "L" else -1.0
		# THE SHOULDER: the scapula from high on the withers, down and forward over the upper arm to the elbow
		var elbow := Vector3(sx * (lx + 0.012), belly - 0.07 * df, fz + 0.05 * df)
		out.append({"bones": ["Chest", "F" + sd + "_Up"], "blend": [0.35, 0.85],
			"pts": [Vector3(sx * hw * 0.62, belly + 0.74 * df, fz - 0.24 * df), Vector3(sx * hw * 0.80, belly + 0.30 * df, fz - 0.02 * df), elbow],
			"rx": [0.18 * hw, 0.30 * hw * ks, lr * 1.5], "rz": [0.10 * df, 0.20 * df * ks, lr * 1.7]})
		# the forearm, the elbow to the knee
		out.append({"bones": ["F" + sd + "_Up", "F" + sd + "_Lo"], "blend": [0.85, 1.0],
			"pts": [elbow, Vector3(sx * lx, float(m["knee"]), fz)], "rx": [lr * 1.5, lr * 1.3, lr * 0.95], "rz": [lr * 1.7, lr * 1.35, lr * 1.0]})
		# THE HAUNCH: the thigh from the rump, down and forward to the stifle below the belly
		var stifle := Vector3(sx * (lx + 0.015), belly - 0.14 * dh, bz + 0.20 * dh * sf)
		out.append({"bones": ["Pelvis", "B" + sd + "_Up"], "blend": [0.3, 0.8],
			"pts": [Vector3(sx * hw * 0.55, belly + 0.82 * dh, bz - 0.20 * dh), Vector3(sx * hw * 0.80, belly + 0.40 * dh, bz - 0.05 * dh), stifle],
			"rx": [0.20 * hw, 0.36 * hw * kh, lr * 1.7], "rz": [0.14 * dh, 0.30 * dh * kh, lr * 2.0]})
		# the gaskin, the stifle back down to the hock
		out.append({"bones": ["B" + sd + "_Up", "B" + sd + "_Lo"], "blend": [0.85, 1.0],
			"pts": [stifle, Vector3(sx * lx, float(m["hock"]), bz - 0.02)], "rx": [lr * 1.7, lr * 1.3, lr * 0.9], "rz": [lr * 2.0, lr * 1.5, lr * 1.0]})
	return out


static func _mx(p: Vector3) -> Vector3:
	return Vector3(-p.x, p.y, p.z)


static var _specs := {}


static func specs() -> Dictionary:
	if not _specs.is_empty():
		return _specs
	var llama := {"lx": 0.14, "fz": 0.44, "bz": -0.34, "belly": 0.82, "top_f": 1.02, "top_b": 1.0, "knee": 0.45, "hock": 0.47, "foot": 0.10,
		"pelvis": Vector3(0, 1.10, -0.34), "spine": Vector3(0, 1.12, 0.04), "chest": Vector3(0, 1.12, 0.40),
		"neck": [Vector3(0, 1.06, 0.47), Vector3(0, 1.40, 0.78)], "head": Vector3(0, 1.70, 1.02), "muzzle": Vector3(0, 1.66, 1.42),
		"ear": [Vector3(0.05, 1.84, 1.03), Vector3(0.06, 2.0, 1.03)], "tail": [Vector3(0, 1.08, -0.57), Vector3(0, 1.0, -0.84)], "zr": 0.17,
		"hw": 0.20, "top_s": 1.40, "top_h": 1.38, "leg_r": 0.034, "sf": 1.1, "neck_r": [0.105, 0.28, 0.18],
		"gait": "pace", "cycle": 1.15, "swing": 0.30, "flex": 0.75, "bob": 0.018, "graze_y": 0.10, "head_world": 1.45, "share": [0.85, 0.15]}
	var alpaca := {"lx": 0.14, "fz": 0.35, "bz": -0.27, "belly": 0.62, "top_f": 0.82, "top_b": 0.80, "knee": 0.33, "hock": 0.35, "foot": 0.07,
		"pelvis": Vector3(0, 0.88, -0.27), "spine": Vector3(0, 0.90, 0.04), "chest": Vector3(0, 0.92, 0.31),
		"neck": [Vector3(0, 0.86, 0.37), Vector3(0, 1.18, 0.64)], "head": Vector3(0, 1.40, 0.85), "muzzle": Vector3(0, 1.37, 1.15),
		"ear": [Vector3(0.05, 1.48, 0.86), Vector3(0.06, 1.60, 0.86)], "tail": [Vector3(0, 0.85, -0.52), Vector3(0, 0.78, -0.68)], "zr": 0.14,
		"hw": 0.20, "top_s": 1.18, "top_h": 1.14, "leg_r": 0.034, "sf": 1.1, "neck_r": [0.095, 0.25, 0.12],
		"gait": "pace", "cycle": 1.0, "swing": 0.30, "flex": 0.75, "bob": 0.015, "graze_y": 0.08, "head_world": 1.45, "share": [0.85, 0.15]}
	var vicuna := llama.duplicate()
	vicuna["tint"] = Color(1.0, 0.84, 0.66)
	vicuna["cycle"] = 1.0
	var puma := {"lx": 0.12, "fz": 0.47, "bz": -0.38, "belly": 0.44, "top_f": 0.70, "top_b": 0.66, "knee": 0.25, "hock": 0.27, "foot": 0.06,
		"pelvis": Vector3(0, 0.68, -0.38), "spine": Vector3(0, 0.68, 0.05), "chest": Vector3(0, 0.70, 0.45),
		"neck": [Vector3(0, 0.72, 0.52)], "head": Vector3(0, 0.86, 0.82), "muzzle": Vector3(0, 0.80, 1.09),
		"ear": [Vector3(0.06, 0.94, 0.80), Vector3(0.07, 1.02, 0.80)], "tail": [Vector3(0, 0.68, -0.55), Vector3(0, 0.64, -0.90), Vector3(0, 0.60, -1.22), Vector3(0, 0.565, -1.53)], "zr": 0.18,
		"hw": 0.21, "top_s": 0.92, "top_h": 0.92, "leg_r": 0.034, "ks": 1.0, "kh": 0.9, "neck_r": [0.09, 0.15, 0.13],
		"gait": "walk", "cycle": 1.25, "swing": 0.36, "flex": 0.8, "bob": 0.012, "third": ["crouch", "crouch"], "third_len": 6.0, "crouch_drop": 0.15}
	var viscacha := {"lx": 0.063, "fz": 0.168, "bz": -0.124, "belly": 0.20, "top_f": 0.26, "top_b": 0.24, "knee": 0.10, "hock": 0.10, "foot": 0.02,
		"pelvis": Vector3(0, 0.27, -0.12), "spine": Vector3(0, 0.30, 0.02), "chest": Vector3(0, 0.30, 0.15),
		"neck": [Vector3(0, 0.30, 0.18)], "head": Vector3(0, 0.37, 0.29), "muzzle": Vector3(0, 0.34, 0.44),
		"ear": [Vector3(0.03, 0.42, 0.27), Vector3(0.035, 0.60, 0.25)], "tail": [Vector3(0, 0.24, -0.22), Vector3(0, 0.20, -0.38), Vector3(0, 0.18, -0.55)], "zr": 0.09,
		"hw": 0.095, "top_s": 0.40, "top_h": 0.40, "leg_r": 0.02, "kh": 1.35, "sf": 1.4, "neck_r": [0.058, 0.085, 0.078],
		"gait": "bound", "cycle": 0.45, "swing": 0.45, "flex": 0.9, "bob": 0.02, "graze_y": 0.03, "head_world": 1.0}
	_specs["cushion-llama"] = quad(llama)
	_specs["alpaca"] = quad(alpaca)
	_specs["vicuna"] = quad(vicuna)
	_specs["thin-air-puma"] = quad(puma)
	_specs["plateau-viscacha"] = quad(viscacha)
	_specs["flamingo"] = _flamingo()
	_specs["mountain-condor"] = _condor()
	return _specs


## the flamingo: surfaces 0 plumage, 1 bill, 2 eyes, 3 the folded flight feathers, 4 the legs
static func _flamingo() -> Dictionary:
	var bones := [
		["Hips", "", Vector3(0, 0.76, -0.02), Vector3(0, 0.84, -0.08)],
		["Body", "Hips", Vector3(0, 0.84, -0.08), Vector3(0, 0.90, 0.15)],
		["Tail", "Body", Vector3(0, 0.86, -0.28), Vector3(0, 0.84, -0.38)],
		["Neck1", "Body", Vector3(0, 0.92, 0.16), Vector3(0, 1.07, 0.22)],
		["Neck2", "Neck1", Vector3(0, 1.07, 0.22), Vector3(0, 1.24, 0.22)],
		["Neck3", "Neck2", Vector3(0, 1.24, 0.22), Vector3(0, 1.38, 0.22)],
		["Head", "Neck3", Vector3(0, 1.40, 0.23), Vector3(0, 1.35, 0.37)],
	]
	var gates := {}
	for L: String in ["L", "R"]:
		var sx := 0.05 if L == "L" else -0.05
		bones.append([L + "_Up", "Hips", Vector3(sx, 0.74, 0.0), Vector3(sx, 0.38, -0.04)])
		bones.append([L + "_Lo", L + "_Up", Vector3(sx, 0.38, -0.04), Vector3(sx, 0.04, 0.0)])
		bones.append([L + "_Ft", L + "_Lo", Vector3(sx, 0.04, 0.0), Vector3(sx, 0.0, 0.07)])
		var box := AABB(Vector3(0.0 if sx > 0.0 else -1.0, -0.2, -1.0), Vector3(1.0, 1.0, 2.0))
		for part: String in ["_Up", "_Lo", "_Ft"]:
			gates[L + part] = {"surf": [4], "box": box}
	for b: String in ["Hips", "Body", "Tail", "Neck1", "Neck2", "Neck3"]:
		gates[b] = {"surf": [0, 3]}
	gates["Head"] = {"surf": [0, 1, 2]}
	# the head's plumage only above the neck's top
	gates["Head"]["box"] = AABB(Vector3(-5, 1.33, 0.12), Vector3(10, 10, 10))
	return {"kind": "wader", "bones": bones, "gates": gates, "neck": ["Body", "Neck1", "Neck2", "Neck3"], "share": [0.25, 0.5, 0.2, 0.05], "bow_max": 2.9,
		"head": "Head", "muzzle": Vector3(0, 1.35, 0.37), "tail": ["Tail"], "leg_len": 0.74,
		"gait": "biped", "cycle": 1.3, "swing": 0.32, "flex": 0.9, "bob": 0.02,
		"graze_y": 0.45, "head_world": 2.5, "third": ["filter", "filter"], "third_len": 6.0}


## the condor, perched: surfaces 0 plumage (and the tail), 1 bill, 2 eyes, 3 the folded wings, 4 the legs
static func _condor() -> Dictionary:
	var bones := [
		["Hips", "", Vector3(0, 0.24, 0.02), Vector3(0, 0.36, -0.10)],
		["Body", "Hips", Vector3(0, 0.36, -0.10), Vector3(0, 0.42, 0.35)],
		["Neck", "Body", Vector3(0, 0.44, 0.38), Vector3(0, 0.52, 0.52)],
		["Head", "Neck", Vector3(0, 0.53, 0.54), Vector3(0, 0.40, 0.82)],
		["Tail", "Body", Vector3(0, 0.40, -0.55), Vector3(0, 0.43, -1.0)],
		["WingL", "Body", Vector3(0.12, 0.44, 0.08), Vector3(0.16, 0.30, -0.78)],
		["WingR", "Body", Vector3(-0.12, 0.44, 0.08), Vector3(-0.16, 0.30, -0.78)],
	]
	var gates := {"WingL": {"surf": [3], "box": AABB(Vector3(0.0, -5, -5), Vector3(5, 10, 10))},
		"WingR": {"surf": [3], "box": AABB(Vector3(-5, -5, -5), Vector3(5, 10, 10))},
		"Hips": {"surf": [0]}, "Body": {"surf": [0]}, "Tail": {"surf": [0]}, "Neck": {"surf": [0]},
		"Head": {"surf": [0, 1, 2], "box": AABB(Vector3(-5, -5, 0.46), Vector3(10, 10, 10))}}
	for L: String in ["L", "R"]:
		var sx := 0.09 if L == "L" else -0.09
		bones.append([L + "_Up", "Hips", Vector3(sx, 0.22, 0.02), Vector3(sx, 0.07, 0.03)])
		bones.append([L + "_Lo", L + "_Up", Vector3(sx, 0.07, 0.03), Vector3(sx, 0.02, 0.05)])
		bones.append([L + "_Ft", L + "_Lo", Vector3(sx, 0.02, 0.05), Vector3(sx, 0.0, 0.11)])
		var box := AABB(Vector3(0.0 if sx > 0.0 else -1.0, -0.2, -1.0), Vector3(1.0, 1.0, 2.0))
		for part: String in ["_Up", "_Lo", "_Ft"]:
			gates[L + part] = {"surf": [4], "box": box}
	return {"kind": "perch", "bones": bones, "gates": gates, "neck": ["Body", "Neck"], "share": [0.35, 0.65],
		"head": "Head", "muzzle": Vector3(0, 0.40, 0.82), "tail": ["Tail"], "leg_len": 0.22,
		"gait": "biped", "cycle": 0.8, "swing": 0.28, "flex": 0.5, "bob": 0.025,
		"graze_y": 0.10, "head_world": 0.9, "third": ["feed", "feed"], "third_len": 4.0}

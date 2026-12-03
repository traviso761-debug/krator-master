extends RefCounted
## The lore encyclopedia (res://data/lore/encyclopedia.json: entries of one paragraph each, from LORE.md), and tooltips
## made of it. No class_name: take it with  const KratorLore := preload("res://krator/lore.gd")
##   KratorLore.entry("ring-sea")            -> the entry, or {}
##   KratorLore.find("the Ring Sea")         -> the entry a title or an alias names (case and a leading "the" aside), or {}
##   KratorLore.tip("Izani")                 -> "Izani\n<its paragraph, wrapped>", or "" when the lore has no such term
##   KratorLore.tip_for_name("Iziz — Arcology & Vernacular District")   -> the tip of the first lore term the name holds
##   KratorLore.attach(control, "Dasri")     -> sets the control's tooltip when the term is known; returns whether it did
const PATH := "res://data/lore/encyclopedia.json"
const WRAP := 76

static var _doc := {}
static var _by_id := {}
static var _by_name := {}
static var _loaded := false

const PLACE_BLURBS := {
	"deep-ward": {
		"id": "deep-ward",
		"title": "Deep-Ward (qDīp-cWād)",
		"category": "cities",
		"aliases": ["deep-ward", "deep-ward (qdīp-cwād)", "qdīp-cwād", "deep-ward anchorage"],
		"text": "Deep-Ward (qDīp-cWād, px 148,492) is the sheltered home storm roadstead of the Fleet-Born (cFlīt-qBōn) in the Drownlands: two thousand pelagic dive-nomads living aboard coupled three-hull Ark-Wards moored behind a +125.4 m serpentinite refuge skerry beside an -85 m Lost-City brucite fault trench. With zero land cottages and a 1.88 m diurnal tide unable to careen deep hulls, crews smelt silvery paktong offshore, dive caustic vents for frost-coral, and warp out over the deep trench within four minutes when 260 Hz hydrophones catch an approaching Ghost Tsunami.",
	},
}


static func load_doc(path: String = PATH) -> Dictionary:
	if _loaded:
		return _doc
	_loaded = true
	if not FileAccess.file_exists(path):
		return _doc
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		return _doc
	_doc = parsed
	for e_v: Variant in (_doc.get("entries", []) as Array):
		var e: Dictionary = e_v
		_by_id[str(e.get("id", ""))] = e
		_by_name[_norm(str(e.get("title", "")))] = e
		for a_v: Variant in (e.get("aliases", []) as Array):
			if not _by_name.has(_norm(str(a_v))):
				_by_name[_norm(str(a_v))] = e
	return _doc


static func _norm(s: String) -> String:
	var t := s.strip_edges().to_lower()
	if t.begins_with("the "):
		t = t.substr(4)
	return t


static func entries() -> Array:
	return load_doc().get("entries", []) as Array


static func categories() -> Array:
	return load_doc().get("categories", []) as Array


static func entry(id: String) -> Dictionary:
	load_doc()
	if _by_id.has(id):
		return _by_id.get(id, {}) as Dictionary
	if PLACE_BLURBS.has(id):
		return PLACE_BLURBS[id] as Dictionary
	return {}


static func find(term: String) -> Dictionary:
	load_doc()
	var k := _norm(term)
	if _by_name.has(k):
		return _by_name.get(k, {}) as Dictionary
	for fb_v: Variant in PLACE_BLURBS.values():
		var fb: Dictionary = fb_v as Dictionary
		if _norm(str(fb.get("title", ""))) == k:
			return fb
		for al_v: Variant in (fb.get("aliases", []) as Array):
			if _norm(str(al_v)) == k:
				return fb
	return {}


static func wrap_text(text: String, width: int = WRAP) -> String:
	var out := PackedStringArray()
	var line := ""
	for w: String in text.split(" ", false):
		if line != "" and line.length() + 1 + w.length() > width:
			out.append(line)
			line = w
		else:
			line = w if line == "" else line + " " + w
	if line != "":
		out.append(line)
	return "\n".join(out)


static func tip(term: String) -> String:
	var e := find(term)
	if e.is_empty():
		e = entry(term)
	if e.is_empty():
		return ""
	return "%s\n%s" % [str(e.get("title", "")), wrap_text(str(e.get("text", "")))]


## the first lore term in a display name: the part before a dash, then its pieces at commas and ampersands
static func tip_for_name(display_name: String) -> String:
	var head := display_name
	for sep: String in [" — ", " - ", ": "]:
		if head.contains(sep):
			head = head.get_slice(sep, 0)
	var t := tip(head)
	if t != "":
		return t
	for part: String in head.replace(" & ", ", ").split(", ", false):
		t = tip(part)
		if t != "":
			return t
	return ""


static func attach(control: Control, term: String) -> bool:
	var t := tip(term)
	if t == "" or control == null:
		return false
	control.tooltip_text = t
	return true

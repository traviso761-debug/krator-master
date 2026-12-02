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
	return _by_id.get(id, {}) as Dictionary


static func find(term: String) -> Dictionary:
	load_doc()
	return _by_name.get(_norm(term), {}) as Dictionary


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

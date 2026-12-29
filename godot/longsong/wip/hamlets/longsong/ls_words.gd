extends RefCounted
## WHAT IS SAID ABOUT THINGS at Longsong. The words stand beside the things: each zone's builder has a table NOTES (looks and reads) and a table HINTS (more about a use
## the builder made, by its prompt); what is read in whole books has files of its own (longsong/ls_books_*.gd, tables BOOKS: id -> {title, pages, note}), which a note
## names with `book`. A look is what whoever carries a broom here would say if asked: begin with what is before one's eyes, one thing each, nothing explained, no more
## than fifty words. A reading is the Order's own: exact, dated by the watch, honest about what is only inferred, and dry.

const WHO := "What You Carry"
const SHELVES := ["res://longsong/ls_books_order.gd", "res://longsong/ls_books_world.gd", "res://longsong/ls_books_house.gd"]
static var _books := {}


static func builder(zone: String) -> Script:
	var f := ("res://longsong/ls_%s.gd" if zone.begins_with("h_") else "res://longsong/ls_z_%s.gd") % zone      # (h_jang: a hamlet)
	return load(f) if ResourceLoader.exists(f) else null


static func table(zone: String, name: String, d: Variant) -> Variant:
	var b := builder(zone)
	return b.get_script_constant_map().get(name, d) if b != null else d


## a book of the house's: {title, pages, note}
static func book(id: String) -> Dictionary:
	if _books.is_empty():
		for f: String in SHELVES:
			if ResourceLoader.exists(f):
				_books.merge((load(f) as Script).get_script_constant_map().get("BOOKS", {}))
	return _books.get(id, {})


## a note stands at `p`, or at several places (`at`: then it is one note, told at each, with ids name#0, name#1 ...; `each`: a box for each of them)
static func of(zone: String) -> Array:
	var out: Array = []
	var b := builder(zone)
	var where := b != null and b.get_script_method_list().any(func(f: Dictionary) -> bool: return f["name"] == "placed")
	for row: Dictionary in table(zone, "NOTES", []):
		var q := row
		if where:      # (a builder that reckons where its things stand says so itself: static func placed(row) -> what is to be added to it)
			q = row.duplicate()
			q.merge(b.call("placed", row), true)
		var ps: Array = q["at"] if q.has("at") else [q["p"]]
		for i in ps.size():
			var o := q.duplicate()
			o["p"] = ps[i]
			o["id"] = str(q["id"]) if ps.size() == 1 else "%s#%d" % [q["id"], i]
			if q.has("book"):
				o.merge(book(str(q["book"])), true)      # (the book as it is, and what the builder wrote only where there is none yet)
			if q.has("each"):
				var e: Array = (q["each"] as Array)[i]
				o["boxes"] = e if e[0] is Array else [e]
			if q.has("seek") and ps.size() > 1 and not q.has("one"):
				o["seek"] = ps[i]
			out.append(o)
	return out


static func hint(zone: String, prompt: String, _at := Vector3.INF) -> Dictionary:
	return (table(zone, "HINTS", {}) as Dictionary).get(prompt, {})

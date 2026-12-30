extends RefCounted
## WHAT IS SAID ABOUT THINGS in the House of the Ninth Spoke. The words stand beside the things: each zone's builder has a table NOTES (looks and reads) and
## a table HINTS (more about a use the builder made, by its prompt); this only fetches them. Whoever reads a note reads the tag that is tied to the thing: the
## Keeper of the Left-hand Book's entry for it (PLAN.md, section 3): dry, exact, numbered, on nobody's side, and she knows who sweeps the yard.
##   tools/print_notes.gd prints all of them in a row: they are to be read in a row

const WHO := "What You Carry"


static func builder(zone: String) -> Script:
	var f := "res://black_ninth/bn_z_%s.gd" % zone
	return load(f) if ResourceLoader.exists(f) else null


static func table(zone: String, name: String, d: Variant) -> Variant:
	var b := builder(zone)
	return b.get_script_constant_map().get(name, d) if b != null else d


## a note stands at `p`, or at several places (`at`: then it is one note, told at each, with ids name#0, name#1 ...; `each`: a box for each of them)
static func of(zone: String) -> Array:
	var out: Array = []
	for q: Dictionary in table(zone, "NOTES", []):
		var ps: Array = q["at"] if q.has("at") else [q["p"]]
		for i in ps.size():
			var o := q.duplicate()
			o["p"] = ps[i]
			o["id"] = str(q["id"]) if ps.size() == 1 else "%s#%d" % [q["id"], i]
			if q.has("each"):
				var e: Array = (q["each"] as Array)[i]
				o["boxes"] = e if e[0] is Array else [e]
			if q.has("seek") and ps.size() > 1 and not q.has("one"):
				o["seek"] = ps[i]
			out.append(o)
	return out


static func hint(zone: String, prompt: String, _at := Vector3.INF) -> Dictionary:
	return (table(zone, "HINTS", {}) as Dictionary).get(prompt, {})

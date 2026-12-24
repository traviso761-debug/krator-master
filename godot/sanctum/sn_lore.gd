extends RefCounted
## WHAT IS LOOKED AT AND READ IN THE SANCTUM, and what the visitor makes of it (2026-12-24).
const WHO := "The Second Secretary"

const NOTES := {
	"gate": [
		{"kind": "look", "id": "wardens", "name": "Wardens of the gate", "say": "Look at the Wardens", "p": [7.4, 1.6, 48.31], "reach": 4.2, "text": "Bronze."},
	],
}


static func of(zone: String) -> Array:
	var out: Array = []
	for q: Dictionary in NOTES.get(zone, []):
		var o := q.duplicate()
		o["p"] = Vector3(q["p"][0], q["p"][1], q["p"][2])
		out.append(o)
	return out

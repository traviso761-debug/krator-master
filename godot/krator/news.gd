extends RefCounted
## KNews: news as plain records, who has heard each, and how it passes from one holder to the next. A settlement's sim
## keeps one. It is the ground diplomacy will stand on: what a town thinks of a polity is what its people have heard of
## it, and what the world thinks of the town is what the caravans carried out of it, and when they got there.
##   const KNews := preload("res://krator/news.gd")
##   var news := KNews.new(); news.load_data()                    # sources and lines from data/news/news.json
##   var id := news.add({"kind": "court", "about": "raja", "text": "...", "born": now_min, "weight": 0.6, "tone": 0.3})
##   news.learn("cv:caravan_0", id, now_min)                      # a holder is any stable id: "c:12", "cv:caravan_0"
##   news.exchange("cv:caravan_0", "c:12", now_min, 2)            # each tells the other what is most worth telling
##   news.standing(holders, "raja", now_min)                      # -1..1, by what those holders have heard and how well
##   news.carry_out("cv:caravan_0", "roketstad", arrive_min)      # the town's own news leaves with a caravan
## A record: {id, kind, about (whose standing it moves), where, born (minute), weight 0..1 (how much it matters: how
## readily it is retold), tone -1..1 (the hearer's regard for `about`), power -1..1 (the hearer's sense of its
## strength), ttl_days, source ("local" or a source id), official, urgent, text, data, topic}. Later news on a
## topic takes the place of earlier news on it in whoever hears it (the legions gathering, then drawn back; the subsidy
## late, then come): nobody goes on telling what they know to be stale.
## A knowing: {at (minute heard), from (holder), hops (mouths it came through), fid 0..1 (how much of it is left)}.
## Told again, news loses a little (RETELL_FID a mouth); written or official news read off a notice loses nothing. The
## same news heard again from a better source replaces the worse knowing: a heliograph's bare word first, the caravan's
## full story days later.
## Plain data and integer hashes only: nothing here draws from a clock or a random stream, so a day replays the same.

const DAY := 1440.0
const RETELL_FID := 0.88          # what is left of a story after one more mouth
const TELL_MIN := 0.04            # under this worth nobody bothers to pass it on
const BETTER_BY := 0.12           # a second hearing replaces the first when it is this much fuller
const GARBLED := 0.30             # with less than this left of it, a story is no longer passed on
const EAGER := 0.6                # in passing talk (a gated telling), the chance a thing is told is its worth times this

var items: Dictionary = {}        # id -> record
var known: Dictionary = {}        # holder -> {id -> knowing}
var abroad: Dictionary = {}       # source id -> {id -> {arrive, fid, hops, by}}: what the world has of this place's news
var sources: Dictionary = {}      # key (a host's own: Skywatch uses the convoy kind) -> {id, name, about, days, cap, ...}
var templates: Dictionary = {}    # source id -> Array of line templates; "local" -> {kind -> template}
var stats: Dictionary = {"items": 0, "told": 0, "bettered": 0, "read": 0, "expired": 0, "carried_out": 0}


static func h32(s: String) -> int:
	var h := 2166136261
	for i in range(s.length()):
		h = ((h ^ s.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return h


func load_data(path: String = "res://data/news/news.json") -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return false
	sources = (d as Dictionary).get("sources", {})
	templates = (d as Dictionary).get("templates", {})
	return true


## a source by its own id (the sources table is keyed by the host's key)
func source(source_id: String) -> Dictionary:
	for k: String in sources:
		if str((sources[k] as Dictionary).get("id", "")) == source_id:
			return sources[k]
	return {}


func add(rec: Dictionary) -> String:
	var r := rec.duplicate(true)
	if not r.has("id") or str(r["id"]) == "":
		r["id"] = "n:%08x" % h32("%s|%s|%s" % [str(r.get("kind", "")), str(r.get("text", "")), str(r.get("born", 0.0))])
	var id := str(r["id"])
	if items.has(id):
		return id
	r["kind"] = str(r.get("kind", "talk"))
	r["about"] = str(r.get("about", ""))
	r["where"] = str(r.get("where", ""))
	r["born"] = float(r.get("born", 0.0))
	r["weight"] = clampf(float(r.get("weight", 0.4)), 0.0, 1.0)
	r["tone"] = clampf(float(r.get("tone", 0.0)), -1.0, 1.0)
	r["power"] = clampf(float(r.get("power", 0.0)), -1.0, 1.0)
	r["ttl_days"] = maxf(0.25, float(r.get("ttl_days", 7.0)))
	r["source"] = str(r.get("source", "local"))
	r["official"] = bool(r.get("official", false))
	r["urgent"] = bool(r.get("urgent", false))
	r["text"] = str(r.get("text", ""))
	r["topic"] = str(r.get("topic", ""))
	items[id] = r
	stats["items"] = int(stats["items"]) + 1
	return id


## how much of a piece of news is still news: 1 when it happened, 0 when its time is up
func fresh(id: String, now: float) -> float:
	if not items.has(id):
		return 0.0
	var r: Dictionary = items[id]
	return clampf(1.0 - (now - float(r["born"])) / (float(r["ttl_days"]) * DAY), 0.0, 1.0)


func what(holder: String) -> Dictionary:
	return known.get(holder, {})


func knows(holder: String, id: String) -> bool:
	return (known.get(holder, {}) as Dictionary).has(id)


## a holder hears a thing. -> 1 new to it, 2 a fuller telling of what it had, 0 nothing gained
func learn(holder: String, id: String, now: float, from: String = "", hops: int = 0, fid: float = 1.0) -> int:
	if not items.has(id):
		return 0
	if not known.has(holder):
		known[holder] = {}
	var mine: Dictionary = known[holder]
	if mine.has(id):
		if fid < float((mine[id] as Dictionary)["fid"]) + BETTER_BY:
			return 0
		mine[id] = {"at": now, "from": from, "hops": hops, "fid": fid}
		stats["bettered"] = int(stats["bettered"]) + 1
		return 2
	# later news on the same topic: the holder already has it (this is stale), or this takes the older one's place
	var topic: String = str((items[id] as Dictionary)["topic"])
	if topic != "":
		var born: float = float((items[id] as Dictionary)["born"])
		var stale: Array = []
		for other: String in mine:
			var o: Dictionary = items.get(other, {})
			if o.is_empty() or str(o["topic"]) != topic:
				continue
			if float(o["born"]) > born:
				return 0
			stale.append(other)
		for other2: String in stale:
			mine.erase(other2)
	mine[id] = {"at": now, "from": from, "hops": hops, "fid": fid}
	return 1


## how much a holder has to say about a thing now: what it matters, how new it is, how much of it the holder has
func worth(holder: String, id: String, now: float) -> float:
	var k: Dictionary = (known.get(holder, {}) as Dictionary).get(id, {})
	if k.is_empty() or not items.has(id):
		return 0.0
	return float((items[id] as Dictionary)["weight"]) * fresh(id, now) * (0.15 + 0.85 * float(k["fid"]))


## what a holder knows, the most worth telling first
func top(holder: String, now: float, n: int = 3) -> Array:
	var rows: Array = []
	for id: String in (known.get(holder, {}) as Dictionary):
		var w := worth(holder, id, now)
		if w > TELL_MIN:
			rows.append([w, id])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]) or (float(a[0]) == float(b[0]) and str(a[1]) < str(b[1])))
	var out: Array = []
	for i in range(mini(n, rows.size())):
		out.append(str((rows[i] as Array)[1]))
	return out


## one holder tells another: up to n things the listener has not heard (or has only a thin word of), the weightiest
## first. `keep` 1.0 passes it whole (read off a notice, a written dispatch). `gate` >= 0 makes it passing talk: each
## thing is told only on its chance (its worth times EAGER), drawn from a hash of the two, the thing and the gate (the
## host's tick), so that light news goes slowly and the same day replays the same. -> the ids the listener gained
func tell(from: String, to: String, now: float, n: int = 1, keep: float = RETELL_FID, gate: int = -1) -> Array:
	var gained: Array = []
	if from == to or n <= 0 or not known.has(from):
		return gained
	var theirs: Dictionary = known.get(to, {})
	var rows: Array = []
	var mine: Dictionary = known[from]
	for id: String in mine:
		var k: Dictionary = mine[id]
		var fid_new: float = float(k["fid"]) * keep
		if fid_new < GARBLED or (theirs.has(id) and fid_new < float((theirs[id] as Dictionary)["fid"]) + BETTER_BY):
			continue
		var w := worth(from, id, now)
		if w > TELL_MIN:
			rows.append([w, id])
	if rows.is_empty():
		return gained
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]) or (float(a[0]) == float(b[0]) and str(a[1]) < str(b[1])))
	for i in range(mini(n, rows.size())):
		var id2 := str((rows[i] as Array)[1])
		var k2: Dictionary = mine[id2]
		if gate >= 0 and float(h32("%s|%s|%s|%d" % [from, to, id2, gate]) % 1000) >= clampf(float((rows[i] as Array)[0]) * EAGER, 0.02, 0.9) * 1000.0:
			continue
		if learn(to, id2, now, from, int(k2["hops"]) + 1, float(k2["fid"]) * keep) > 0:
			gained.append(id2)
			stats["told" if keep < 1.0 else "read"] = int(stats["told" if keep < 1.0 else "read"]) + 1
	return gained


## two holders talk: each tells the other up to n things. -> how many tellings landed
func exchange(a: String, b: String, now: float, n: int = 1, gate: int = -1) -> int:
	return tell(a, b, now, n, RETELL_FID, gate).size() + tell(b, a, now, n, RETELL_FID, gate).size()


## the share of those holders who have heard a thing
func reach(id: String, holders: Array) -> float:
	if holders.is_empty():
		return 0.0
	var c := 0
	for h: Variant in holders:
		if (known.get(str(h), {}) as Dictionary).has(id):
			c += 1
	return float(c) / float(holders.size())


## what those holders make of someone, by all they have heard of it: -1..1. `field` "tone" is their regard for it,
## "power" their sense of its strength. A thing counts by its weight, how new it is, how many of them have heard it
## and how much of it reached them.
func standing(holders: Array, about: String, now: float, field: String = "tone") -> float:
	if holders.is_empty():
		return 0.0
	var s := 0.0
	for id: String in items:
		var r: Dictionary = items[id]
		if str(r["about"]) != about or absf(float(r[field])) < 1e-4:
			continue
		var fr := fresh(id, now)
		if fr <= 0.0:
			continue
		var fid_sum := 0.0
		for h: Variant in holders:
			var k: Dictionary = (known.get(str(h), {}) as Dictionary).get(id, {})
			if not k.is_empty():
				fid_sum += float(k["fid"])
		s += float(r[field]) * float(r["weight"]) * fr * fid_sum / float(holders.size())
	return clampf(s, -1.0, 1.0)


## news whose time is up is forgotten by everyone, and dropped. -> how many
func tidy(now: float) -> int:
	var dead: Array = []
	for id: String in items:
		if fresh(id, now) <= 0.0:
			dead.append(id)
	for id2: String in dead:
		items.erase(id2)
		for h: String in known:
			(known[h] as Dictionary).erase(id2)
	stats["expired"] = int(stats["expired"]) + dead.size()
	return dead.size()


static func _fill(text: String, slots: Dictionary, seed_s: String) -> String:
	var out := text
	for key: String in slots:
		var opts: Array = slots[key]
		if not opts.is_empty():
			out = out.replace("{%s}" % key, str(opts[h32(seed_s + "|" + key) % opts.size()]))
	return out


## what happened at a source on a day: the same records for the same source and day, whoever asks and whenever. A
## template with `every` N comes up on about one day in N.
func from_abroad(source_id: String, day: int) -> Array:
	var out: Array = []
	var src := source(source_id)
	var rows: Array = templates.get(source_id, [])
	for ti: int in range(rows.size()):
		var t: Dictionary = rows[ti]
		var every: int = maxi(1, int(t.get("every", 7)))
		var seed_s := "%s|%d|%d" % [source_id, ti, day]
		if h32(seed_s) % every != 0:
			continue
		var r := {
			"id": "a:%s:%d:%d" % [source_id, ti, day],
			"kind": str(t.get("kind", "talk")),
			"about": str(t.get("about", src.get("about", source_id))),
			"where": str(src.get("name", source_id)),
			"born": float(day) * DAY + float(h32(seed_s + "|at") % 1440),
			"weight": float(t.get("weight", 0.4)),
			"tone": float(t.get("tone", 0.0)),
			"power": float(t.get("power", 0.0)),
			"ttl_days": float(t.get("ttl_days", 7.0)),
			"source": source_id,
			"official": bool(t.get("official", false)),
			"urgent": bool(t.get("urgent", false)),
			"text": _fill(str(t.get("text", "")), t.get("slots", {}), seed_s),
			"topic": str(t.get("topic", "%s:%d" % [source_id, ti])),
		}
		if t.has("data"):
			r["data"] = (t["data"] as Dictionary).duplicate(true)
		out.append(r)
	return out


## a carrier come from a source takes on what happened there between two days (both counted), the weightiest `cap`
## of it, whole. -> the ids
func load_carrier(holder: String, source_id: String, from_day: int, to_day: int, now: float, cap: int = 3) -> Array:
	var rows: Array = []
	for d: int in range(maxi(from_day, to_day - 30), to_day + 1):
		for r_v: Variant in from_abroad(source_id, d):
			var r: Dictionary = r_v
			var age_left := 1.0 - (now - float(r["born"])) / (float(r["ttl_days"]) * DAY)
			if age_left > 0.05:
				rows.append([float(r["weight"]) * age_left, r])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]) or (float(a[0]) == float(b[0]) and str((a[1] as Dictionary)["id"]) < str((b[1] as Dictionary)["id"])))
	# of two things on one topic, only the later is brought
	var latest: Dictionary = {}
	for row_v: Variant in rows:
		var rr: Dictionary = (row_v as Array)[1]
		var tp: String = str(rr["topic"])
		if not latest.has(tp) or float(rr["born"]) > float(latest[tp]):
			latest[tp] = float(rr["born"])
	var out: Array = []
	for i in range(rows.size()):
		if out.size() >= cap:
			break
		var rec: Dictionary = (rows[i] as Array)[1]
		if float(rec["born"]) < float(latest[str(rec["topic"])]):
			continue
		var id := add(rec)
		if learn(holder, id, now, "src:" + source_id, 0, 1.0) > 0:
			out.append(id)
	return out


## a local event from the "local" lines: {text, weight, tone, ...} of that kind with its slots filled from `vals`
func local(kind: String, vals: Dictionary, born: float, id: String = "") -> String:
	var t: Dictionary = (templates.get("local", {}) as Dictionary).get(kind, {})
	if t.is_empty():
		return ""
	var text := str(t.get("text", ""))
	for key: String in vals:
		text = text.replace("{%s}" % key, str(vals[key]))
	var r := {"id": id, "kind": kind, "about": str(vals.get("about", t.get("about", ""))), "where": str(vals.get("where", "")), "born": born,
		"weight": float(t.get("weight", 0.3)), "tone": float(t.get("tone", 0.0)), "power": float(t.get("power", 0.0)),
		"ttl_days": float(t.get("ttl_days", 3.0)), "source": "local", "official": bool(t.get("official", false)), "text": text,
		"topic": str(vals.get("topic", t.get("topic", "")))}
	if vals.has("data"):
		r["data"] = (vals["data"] as Dictionary).duplicate(true)
	return add(r)


## a carrier leaves for a source with what it heard here: this place's own news it holds is known there from
## `arrive` on. -> how many pieces went
func carry_out(holder: String, source_id: String, arrive: float) -> int:
	if not abroad.has(source_id):
		abroad[source_id] = {}
	var there: Dictionary = abroad[source_id]
	var n := 0
	for id: String in (known.get(holder, {}) as Dictionary):
		if not items.has(id) or str((items[id] as Dictionary)["source"]) != "local":
			continue
		var k: Dictionary = (known[holder] as Dictionary)[id]
		if there.has(id) and float((there[id] as Dictionary)["fid"]) >= float(k["fid"]):
			continue
		# the record goes with it: the town may forget, the world keeps what it was told
		there[id] = {"arrive": arrive, "fid": float(k["fid"]), "hops": int(k["hops"]) + 1, "by": holder, "rec": (items[id] as Dictionary).duplicate(true)}
		n += 1
	stats["carried_out"] = int(stats["carried_out"]) + n
	return n


## what a source has heard of this place by now: Array of {id, arrive, fid, hops, by, rec}
func known_abroad(source_id: String, now: float) -> Array:
	var out: Array = []
	var there: Dictionary = abroad.get(source_id, {})
	for id: String in there:
		var k: Dictionary = there[id]
		if float(k["arrive"]) <= now:
			var row := k.duplicate()
			row["id"] = id
			out.append(row)
	return out


## what a source makes of someone (this place, say) by what the caravans brought it: -1..1
func standing_abroad(source_id: String, about: String, now: float, field: String = "tone") -> float:
	var s := 0.0
	for k_v: Variant in known_abroad(source_id, now):
		var k: Dictionary = k_v
		var r: Dictionary = k["rec"]
		if str(r["about"]) != about:
			continue
		var fr := clampf(1.0 - (now - float(r["born"])) / (float(r["ttl_days"]) * DAY * 2.0), 0.0, 1.0)     # far off, old news is still news
		s += float(r[field]) * float(r["weight"]) * fr * float(k["fid"])
	return clampf(s, -1.0, 1.0)


static func age_words(mins: float) -> String:
	if mins < 90.0:
		return "just now"
	if mins < DAY * 0.75:
		return "today"
	if mins < DAY * 1.75:
		return "yesterday"
	return "%d days ago" % int(roundf(mins / DAY))


## what a holder would say if asked for news: its best piece, how it came by it, and how sure it is. `label_of` turns
## a holder id into a name ("a driver of the Izani convoy"). "" when it has nothing worth telling
func say(holder: String, now: float, label_of: Callable = Callable()) -> String:
	var ids := top(holder, now, 1)
	if ids.is_empty():
		return ""
	var id := str(ids[0])
	var r: Dictionary = items[id]
	var k: Dictionary = (known[holder] as Dictionary)[id]
	var from := str(k["from"])
	var who := str(label_of.call(from)) if label_of.is_valid() and from != "" else ""
	var lead := "They say: " if float(k["fid"]) < 0.62 else ("I hear: " if float(k["fid"]) < 0.9 else "")
	var tail := ""
	if who != "":
		tail = " I had it from %s, %s." % [who, age_words(now - float(k["at"]))]
	return "%s%s%s" % [lead, str(r["text"]), tail]

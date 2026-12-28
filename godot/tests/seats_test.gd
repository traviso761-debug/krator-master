extends SceneTree
## Seats (krator/kseats.gd) and the party sat on them (krator/party/kparty_seats.gd, the Party Yard's eating corner):
## what a piece is by its key (a barrel is not a bar), a bench's places and its turn to the table, the seat's height read
## from its mesh, the best seat for eating and for resting, claims, a town's sitter drawn; then Kira sent to eat at the table (her hips onto
## the bench, the bread eaten), Kiri to the diwan and then beside her (they talk), a seat already taken refused, and
## Kira got up by an order to walk (the seat given back). Headless:
##   <godot> --headless --path godot --script res://tests/seats_test.gd
const KSeats := preload("res://krator/kseats.gd")
const KPartySeatsS := preload("res://krator/party/kparty_seats.gd")

var yard: Node3D = null
var party: Node3D = null
var ps: Node = null
var seats: RefCounted = null
var f := 0
var fails := 0
var passes := 0
var heard: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_unit()
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


## the seats' own arithmetic, no figures
func _unit() -> void:
	ok("a bench is a seat, a counter and a bar are tables, a brazier a hearth", KSeats.kind_of("hl_rus_log_bench") == "seat"
		and KSeats.kind_of("jimjam_common_counter") == "table" and KSeats.kind_of("reedlake_common_bar") == "table"
		and KSeats.kind_of("dasri_qishr_brazier_hearth") == "hearth")
	ok("a barrel is not a bar, an alembic bench not a seat", KSeats.kind_of("generic_trade_barrel") == "" and KSeats.kind_of("hl_rus_quench_barrel") == ""
		and KSeats.kind_of("ard_apothecary_bronze_alembic_bench") == "")
	var S: RefCounted = KSeats.new()
	S.call("add_piece", "yuni_common_tavern_table", Vector3(0, 0, 0), 0.0, Vector3(1.8, 0.795, 1.8), "r")
	var nb: int = S.call("add_piece", "hl_rus_log_bench", Vector3(0, 0, -1.35), 0.0, Vector3(2.0, 0.53, 0.3), "r", 0.46)
	S.call("add_piece", "hl_rus_log_bench", Vector3(0, 0, 1.35), 0.0, Vector3(2.0, 0.53, 0.3), "r", 0.46)
	S.call("add_piece", "dasri_mafraj_diwan", Vector3(6, 0, 0), -PI * 0.5, Vector3(2.35, 1.86, 1.045), "r", 0.44)
	S.call("add_piece", "dasri_qishr_brazier_hearth", Vector3(4.5, 0, 2.0), 0.0, Vector3(0.86, 0.77, 0.84), "r")
	S.call("add_piece", "hl_rus_log_bench", Vector3(0, 0, -1.35), 0.0, Vector3(2.0, 0.53, 0.3), "other room", 0.46)
	S.call("link")
	ok("a 2 m bench gives three places", nb == 3, str(nb))
	var by: Dictionary = S.get("by_id")
	var north: Dictionary = by["seat-0-1"]
	var south: Dictionary = by["seat-1-1"]
	var diwan: Dictionary = by["seat-2-1"]
	var away: Dictionary = by["seat-3-1"]
	ok("both benches are at the table, the one behind it turned round to face it", str(north["table"]) != "" and str(south["table"]) != ""
		and absf(float(north["yaw"])) < 0.01 and absf(absf(float(south["yaw"])) - PI) < 0.01, "%.2f %.2f" % [float(north["yaw"]), float(south["yaw"])])
	ok("a bench in another room is not at this table", str(away["table"]) == "")
	ok("the diwan is backed, by the brazier, at no table", bool(diwan["backed"]) and str(diwan["hearth"]) != "" and str(diwan["table"]) == "")
	var eat := str(S.call("find", "eat", Vector3(3, 0, 0), "r"))
	var rest := str(S.call("find", "relax", Vector3(1, 0, 0), "r"))
	ok("eating finds a place at the table, resting the diwan (though the benches are nearer)", str((by[eat] as Dictionary)["table"]) != ""
		and str((by[rest] as Dictionary)["key"]) == "dasri_mafraj_diwan", "%s %s" % [eat, rest])
	ok("a claimed seat is not another's", bool(S.call("claim", eat, "a")) and not bool(S.call("claim", eat, "b")) and str(S.call("find", "eat", (by[eat] as Dictionary)["at"], "r")) != eat)
	S.call("claim", rest, "a")
	ok("a second claim lets the first seat go", bool(S.call("is_free", eat)) and str(S.call("seat_of", "a")) == rest and (S.call("audit") as Array).is_empty())
	var st: Vector3 = S.call("stand_spot", eat)
	var f0: Dictionary = S.call("frame", eat, "relax", 0.0)
	var f9: Dictionary = S.call("frame", eat, "relax", 9.0)
	var hip: Vector2 = KSeats.HIPS["ual_sit"]
	var yaw := float(f9["yaw"])
	var hips_at := (f9["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0.0, hip.x + float(f9["seat_h"]) - KSeats.made_for("ual_sit"), hip.y)
	var want := ((by[eat] as Dictionary)["at"] as Vector3) + Vector3(0.0, KSeats.HIP_OVER, 0.0)
	ok("she sits down from where she stands, on the floor, and the clip's hips, as much lower as the seat is, come to rest on it", (f0["pos"] as Vector3).distance_to(st) < 0.01
		and hips_at.distance_to(want) < 0.01 and str(f9["clip"]) == "ual_sit" and absf((f9["pos"] as Vector3).y - st.y) < 0.001, "%s vs %s" % [hips_at, want])
	var u9: Dictionary = S.call("rise", eat, "eat", 9.0)
	ok("getting up ends on her feet where she stood", bool(u9["done"]) and (u9["pos"] as Vector3).distance_to(st) < 0.01)
	# a child of four, its legs half a man's: over the same place of the seat, further back; how high it sits is its figure's to say, by the
	# seat's height (tests/character/seat_heights_test.gd), and it gets down again where it stood
	var c9: Dictionary = S.call("frame", eat, "relax", 9.0, 0.5)
	var child_hips := (c9["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0.0, 0.0, hip.y) * 0.5
	var child_want := (by[eat] as Dictionary)["at"] as Vector3
	ok("a child's hips come over the same place of the seat, which it is told the height of", Vector2(child_hips.x - child_want.x, child_hips.z - child_want.z).length() < 0.01
		and c9["seat_h"] == f9["seat_h"] and absf((c9["pos"] as Vector3).y - st.y) < 0.001, "%s vs %s, %s" % [child_hips, child_want, c9["seat_h"]])
	ok("a child gets down onto its feet where it stood", ((S.call("frame", eat, "relax", 0.0, 0.5) as Dictionary)["pos"] as Vector3).distance_to(st) < 0.01
		and ((S.call("rise", eat, "relax", 9.0, 0.5) as Dictionary)["pos"] as Vector3).distance_to(st) < 0.01)
	# a town's sim finds and claims a seat in one, and a town's crowd draws who is in it (KratorSimCrowd.seat_person)
	var got: Dictionary = S.call("take", "c", "social", Vector3(0, 0, -2), 3.0)
	var id := str(got["id"])
	var sat: Dictionary = S.call("frame", id, "social", 9.0)
	ok("a seat taken is the taker's, with the spot to stand and the place and turn sat in it; none where there is none", str(S.call("seat_of", "c")) == id
		and got["stand"] == S.call("stand_spot", id) and got["pos"] == sat["pos"] and got["yaw"] == sat["yaw"]
		and (S.call("take", "d", "social", Vector3(60, 0, 0), 3.0) as Dictionary).is_empty() and str(S.call("seat_of", "d")) == "")
	var actor := Node3D.new()
	actor.position = (got["stand"] as Vector3) + Vector3(0.1, 0, 0.1)
	actor.rotation.y = float(got["yaw"]) + 2.0
	var e := {"actor": actor, "fig": null}
	KratorSimCrowd.seat_person(e, S, id, "social", 0.05)
	ok("whose figure has walked up comes to stand before it first, its back to it", str(e["idle_clip"]) == KratorSimCrowd.STANDS_BY
		and e["world_pos"] == got["stand"] and absf(angle_difference(float(e["yaw"]), float(got["yaw"]))) < 0.001, "%s %s" % [e["idle_clip"], e["world_pos"]])
	actor.position = e["world_pos"]
	actor.rotation.y = e["yaw"]
	KratorSimCrowd.seat_person(e, S, id, "social", 0.05)
	ok("and sits down from there", str(e["idle_clip"]) == KSeats.DOWN_CLIP and (e["world_pos"] as Vector3).distance_to(actor.position) < 0.01
		and absf(angle_difference(float(e["yaw"]), actor.rotation.y)) < 0.01, "%s %s" % [e["idle_clip"], e["world_pos"]])
	for i in range(40):
		KratorSimCrowd.seat_person(e, S, id, "social", 0.05)
	ok("two seconds on it sits in the seat, facing its way", str(e["idle_clip"]) == str(sat["clip"]) and (e["world_pos"] as Vector3).distance_to(sat["pos"]) < 0.001
		and absf(angle_difference(float(e["yaw"]), float(sat["yaw"]))) < 0.001, "%s %s" % [e["idle_clip"], e["world_pos"]])
	actor.position += Vector3(0.3, 0, 0)
	e.erase("seat")
	for i in range(int(KratorSimCrowd.COMES_S / 0.05) + 40):
		KratorSimCrowd.seat_person(e, S, id, "social", 0.05)
	ok("and one that does not get there sits in it all the same", str(e["idle_clip"]) == str(sat["clip"]) and (e["world_pos"] as Vector3).distance_to(sat["pos"]) < 0.001)
	actor.position += Vector3(3, 0, 0)
	e.erase("seat")
	KratorSimCrowd.seat_person(e, S, id, "social", 0.05)
	ok("whose figure was drawn elsewhere (another's until now, or the hour was set) is sat at once", str(e["idle_clip"]) == str(sat["clip"]) and (e["world_pos"] as Vector3).distance_to(sat["pos"]) < 0.001)
	actor.free()


func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		ps.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


func hips_of(m: Node3D) -> Vector3:
	var fig: KCharFigure = m.get("fig")
	var sk := fig.skeleton
	var bi := sk.find_bone("Hips")
	return sk.global_transform * sk.get_bone_global_pose(bi).origin


## how high over the yard's floor her ankles are, the lower and the higher
func ankles_of(m: Node3D) -> Vector2:
	var fig: KCharFigure = m.get("fig")
	var sk := fig.skeleton
	var at := ["LeftFoot", "RightFoot"].map(func(b: String) -> float: return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b))).origin.y)
	return Vector2(at.min(), at.max())


func rec(m: Node3D) -> Dictionary:
	return (ps.get("sitters") as Dictionary).get(m, {})


func _process(_dt: float) -> bool:
	f += 1
	if f != 4:
		return false
	party = yard.get("party")
	ps = yard.get("party_seats")
	seats = yard.get("seats")
	var ms: Array = party.get("members")
	if ms.size() < 2 or ps == null:
		print("SKIP  the sisters or the corner are not here (no character pieces or no Esper pack in this checkout)")
		quit(0)
		return true
	ps.connect("said", func(text: String) -> void: heard.append(text))
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var rep: Dictionary = seats.call("report")
	ok("the corner: benches, a diwan, a table and a brazier", int(rep["seats"]) == 8 and int(rep["tables"]) == 1 and int(rep["hearths"]) == 1
		and int(rep["at_tables"]) == 6, str(rep))
	var bench_h := 0.0
	var diwan_h := 0.0
	for s_v: Variant in seats.get("seats") as Array:
		var s: Dictionary = s_v
		if str(s["key"]) == "hl_rus_log_bench":
			bench_h = float(s["h"])
		else:
			diwan_h = float(s["h"])
	ok("each seat's height is read off its mesh (the bench's top, the diwan's cushion)", bench_h > 0.3 and bench_h < 0.56 and diwan_h > 0.25 and diwan_h < 0.6,
		"bench %.2f, diwan %.2f" % [bench_h, diwan_h])
	# Kira, two loaves in her pack (and no other food: the yard gives each a ration), to the table; Kiri with none
	for m_v: Variant in [kira, kiri]:
		var mv: Node3D = m_v
		var guard := 0
		while KPartySeatsS.food_of(mv) != "" and guard < 20:
			var fid := KPartySeatsS.food_of(mv)
			(mv.get("inv") as RefCounted).call("remove", fid, int((mv.get("inv") as RefCounted).call("count", fid)))
			guard += 1
	var inv: RefCounted = kira.get("inv")
	inv.call("add", "bread", 2)
	var bread0: int = inv.call("count", "bread")
	kira.call("place", Vector3(12.0, 0.0, -8.0), PI)
	kiri.call("place", Vector3(16.5, 0.0, -7.5), PI)
	var tid := str((yard.get("ids") as Dictionary)["table_seat"])
	var text := str(party.call("interaction_text", tid, [kira]))
	ok("the tooltip says she will eat at the table", text.contains("eat"), text)
	var r1: Dictionary = party.call("order_interact", tid, [kira], false)
	ok("sent to the table", bool(r1.get("ok", false)), str(r1))
	var sid := str(((party.get("things") as Dictionary)[tid] as Dictionary)["seat"])
	var r_k: Dictionary = party.call("order_interact", tid, [kiri], false)
	ok("Kira's seat is refused to Kiri", not bool(r_k.get("ok", false)), str(r_k))
	var t_arr := run(20.0, func() -> bool: return not rec(kira).is_empty())
	ok("Kira walks there and sits", not rec(kira).is_empty() and str(rec(kira)["purpose"]) == "eat", "%.1f s" % t_arr)
	var stand: Vector3 = seats.call("stand_spot", sid)
	ok("she sits down from her stand spot, her back to the bench", Vector2(kira.position.x - stand.x, kira.position.z - stand.z).length() < 0.1
		and absf(angle_difference(float(kira.get("yaw")), float(seats.call("facing", sid)))) < 0.05)
	var stood := ankles_of(kira)
	run(KSeats.DOWN_S + KSeats.SWAP_S + 0.6)
	var fig: KCharFigure = kira.get("fig")
	var seat_at: Vector3 = ((seats.get("by_id") as Dictionary)[sid] as Dictionary)["at"]
	var hp := hips_of(kira)
	ok("sat: eating (the drink-and-eat clip), her hips on the bench", fig._clip == "sit_drink" and Vector2(hp.x - seat_at.x, hp.z - seat_at.z).length() < 0.16
		and absf(hp.y - (seat_at.y + KSeats.HIP_OVER)) < 0.12, "%s, hips %s, seat %s" % [fig._clip, hp, seat_at])
	var sat_on := ankles_of(kira)
	ok("... and her feet on the floor, or the balls of them", maxf(absf(sat_on.x - stood.x), absf(sat_on.y - stood.x)) < 0.035,
		"a bench of %.2f m, her ankles %.3f and %.3f m up, stood %.3f" % [bench_h, sat_on.x, sat_on.y, stood.x])
	ok("her activity is eating", str(kira.get("activity")) == "Eating")
	run(17.0)
	ok("the meal over, a loaf is gone and she sits on at her ease", int(inv.call("count", "bread")) == bread0 - 1 and str(rec(kira)["purpose"]) == "relax",
		"%d of %d, %s" % [int(inv.call("count", "bread")), bread0, str(rec(kira)["purpose"])])
	ok("it is said she has eaten", heard.any(func(h: String) -> bool: return h.contains("eaten")), str(heard))
	# Kiri to the diwan, then beside Kira
	var dsid := ""
	for s_v2: Variant in seats.get("seats") as Array:
		if bool((s_v2 as Dictionary)["backed"]):
			dsid = str((s_v2 as Dictionary)["id"])
			break
	var r2: Dictionary = party.call("order_interact", str((ps.get("thing_by_seat") as Dictionary)[dsid]), [kiri], false)
	run(25.0, func() -> bool: return not rec(kiri).is_empty() and str(rec(kiri)["state"]) == "sat")
	var hk := hips_of(kiri)
	var d_at: Vector3 = ((seats.get("by_id") as Dictionary)[dsid] as Dictionary)["at"]
	ok("Kiri sits cross-legged on the low diwan at her ease (no food, no table)", bool(r2.get("ok", false)) and not rec(kiri).is_empty() and str(rec(kiri)["purpose"]) == "relax"
		and (kiri.get("fig") as KCharFigure)._clip == "sit_crosslegged" and Vector2(hk.x - d_at.x, hk.z - d_at.z).length() < 0.16 and absf(hk.y - (d_at.y + KSeats.HIP_OVER)) < 0.12,
		"%s hips %s seat %s" % [(kiri.get("fig") as KCharFigure)._clip, hk, d_at])
	var next := ""
	var best := INF
	for s_v3: Variant in seats.get("seats") as Array:
		var s3: Dictionary = s_v3
		if str(s3["by"]) == "" and (s3["at"] as Vector3).distance_to(seat_at) < best:
			best = (s3["at"] as Vector3).distance_to(seat_at)
			next = str(s3["id"])
	party.call("order_interact", str((ps.get("thing_by_seat") as Dictionary)[next]), [kiri], false)
	ok("sent on while sat, she gets up first", str(rec(kiri).get("state", "")) == "up")
	run(30.0, func() -> bool: return not rec(kiri).is_empty() and str(rec(kiri)["id"]) == next and str(rec(kiri)["state"]) == "sat")
	run(1.0)
	ok("beside Kira, the two of them talk", str(rec(kiri).get("purpose", "")) == "social" and str(rec(kira).get("purpose", "")) == "social",
		"%s / %s" % [str(rec(kiri).get("purpose", "")), str(rec(kira).get("purpose", ""))])
	ok("the diwan is free again", bool(seats.call("is_free", dsid)))
	# Kira sent off across the yard
	party.call("order_move", Vector3(10.0, 0.0, -4.0), [kira])
	run(0.3)
	ok("an order to walk gets her up first (she does not slide off the seat)", str(rec(kira).get("state", "")) == "up" and bool(kira.get("slaved")))
	var rose := [0.0, 0.0]                 # (how high her hips come, and how far they go down again before she is off)
	run(3.0, func() -> bool:
		rose[0] = maxf(rose[0], hips_of(kira).y)
		rose[1] = maxf(rose[1], rose[0] - hips_of(kira).y)
		return rec(kira).is_empty())
	ok("... in one go, not back onto it at the end", rec(kira).is_empty() and rose[1] < 0.08, "her hips to %.2f m, down again by %.2f" % rose)
	run(12.0, func() -> bool: return Vector2(kira.position.x - 10.0, kira.position.z + 4.0).length() < 0.3)
	ok("up, she walks where she was sent and the seat is given back", rec(kira).is_empty() and not bool(kira.get("slaved")) and bool(seats.call("is_free", sid))
		and Vector2(kira.position.x - 10.0, kira.position.z + 4.0).length() < 0.3, str(kira.position))
	ok("no seat is held twice", (seats.call("audit") as Array).is_empty(), str(seats.call("audit")))
	print("seats_test: %d pass, %d fail" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true

extends RefCounted
## The choice of task: the one chain a citizen's next task is chosen on (RECONCILE.md section 5, step 7a). Esper's
## `_choose_task` was its reference and runs on it first. Plain data, pure rules: nothing here touches a node, draws a
## number or knows a town. The town is the HOST: it supplies a POLICY for each step it keeps (where to eat, where to sleep,
## what counts as work), its own steps where it has rules of its own (a raid, a moot, the hoists), and the order.
##
##   const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
##   var chain := KTownTask.chain({
##       "night": KTownTask.step(func(c, t): return t["night"], _task_sleep),     # a gate, then the policy
##       "drink": KTownTask.need_step("drink", _task_drink),                      # gated on the meter (KTownNeeds.LOW)
##       "eat": KTownTask.meal_step(meal_policy, _task_eat),                      # gated on the town's meal policy
##       "work": KTownTask.step(_work_due, _task_work), ...}, ORDER, _task_idle)
##   var task := KTownTask.choose(chain, c, ctx)                                # ctx: what the host worked out once
##
## THE ORDER is KTownNeeds.pressing's, the needs before the day (`ORDER`): night and sleep, drink, eat, heat, errand, the
## work window, social, rest. A host passes its own order to put its own steps in it (Esper puts its raid, its dead,
## an escort's trip and the heat before the night, and its midday rest before company).
##
## A STEP is {when: Callable(c, ctx) -> bool (optional: always), task: Callable(c, ctx) -> Dictionary}. Its task returns
##   {}                          to pass to the next step
##   {dest, act, dur}            the task chosen ("dest" a place id; the host checks it with `settle`)
##   {done: true}                the policy set the task itself (a porter's claimed load, a pack at the larder first)
## `choose` returns the first non-empty answer with its step's name in "step"; with none, the chain's fallback's
## ({step: "fallback"}), or {} when the chain has none. CTX is a Dictionary the host fills once a choice (the hour, the
## needs, the household, the night...) and every step reads, so no step works the same thing out twice.
##
## HOW LONG: an everyday act takes the same time in every settlement (RECONCILE.md decision 5): `act(dest, ACT)` reads
## KGamePace.ACT_MIN; a town writes no minutes of its own for drink, eat, buy, company, rest. A task that is not an
## everyday act (a sleep to the morning, a porter's fetch) says its own minutes with `task`.
## TWO KINDS OF METER: satisfaction, 1 (met) to 0 (Esper's family: `need_step`, under LOW), and pressure, 0 (met) to
## 100 (Loj Twenny's KTownNeeds instance in `c.nd`, Skywatch's `c.needs`: `pressure_step`, at or over a level); the eat
## step takes either through the town's meal policy (KTownNeeds.meal_policy "meter", "pressure", "fed_time", "store").

## the chain's order by default: the needs first (KTownNeeds.pressing's drink before eat), then the day
const ORDER := ["night", "drink", "eat", "heat", "errand", "work", "social", "rest"]
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")


## a step: its gate (an empty Callable: always) and its policy
static func step(when: Callable, policy: Callable) -> Dictionary:
	return {"when": when, "task": policy}


## a step gated on a need meter under `below` (ctx["n"], else c.needs): drink, rest, company
static func need_step(key: String, policy: Callable, below: float = KTownNeeds.LOW) -> Dictionary:
	return step(func(c: Dictionary, ctx: Dictionary) -> bool:
		return KTownNeeds.low(ctx.get("n", c["needs"]), key, below), policy)


## a step gated on a pressure meter (0 met .. 100) at or over `above`: Loj Twenny's instance meters (`c.nd`, the
## default), Skywatch's (`field` "needs")
static func pressure_step(key: String, policy: Callable, above: float = 50.0, field: String = "nd") -> Dictionary:
	return step(func(c: Dictionary, _ctx: Dictionary) -> bool:
		return float((c.get(field, {}) as Dictionary).get(key, 0.0)) >= above, policy)


## the eat step, gated on the town's meal policy (KTownNeeds.meal_policy: a meter, the time since fed, a store's
## dishes); `hooks` are the host's Callables the policy reads (meal_soon, fed_today); ctx["now"] the game minute
static func meal_step(pol: Dictionary, policy: Callable, hooks: Dictionary = {}) -> Dictionary:
	return step(func(c: Dictionary, ctx: Dictionary) -> bool:
		return KTownNeeds.hungry(pol, c, float(ctx.get("now", 0.0)), hooks), policy)


## a chain: the host's steps by name, its order (steps it does not keep are passed over), its fallback (the idle task)
static func chain(steps: Dictionary, order: Array = ORDER, fallback: Callable = Callable()) -> Dictionary:
	return {"steps": steps, "order": order, "fallback": fallback}


## the task the chain chooses for c now -> {step, dest, act, dur} or {step, done: true}; {} when nothing answered
static func choose(ch: Dictionary, c: Dictionary, ctx: Dictionary) -> Dictionary:
	var steps: Dictionary = ch["steps"]
	for step_name: String in ch["order"]:
		if not steps.has(step_name):
			continue
		var s: Dictionary = steps[step_name]
		var when: Callable = s.get("when", Callable())
		if when.is_valid() and not bool(when.call(c, ctx)):
			continue
		var t: Dictionary = (s["task"] as Callable).call(c, ctx)
		if t.is_empty():
			continue
		t["step"] = step_name
		return t
	var fb: Callable = ch.get("fallback", Callable())
	if fb.is_valid():
		var t2: Dictionary = fb.call(c, ctx)
		t2["step"] = "fallback"
		return t2
	return {}


## a chosen task's place checked: none, or one the town does not know (`known(id) -> bool`), is home
static func settle(t: Dictionary, known: Callable, home: String) -> Dictionary:
	if bool(t.get("done", false)):
		return t
	var d: String = str(t.get("dest", ""))
	if d == "" or not bool(known.call(d)):
		t["dest"] = home
	return t


## a task record
static func task(dest: String, act: String, dur: float) -> Dictionary:
	return {"dest": dest, "act": act, "dur": dur}


## an everyday act at `dest`, for the time the one table gives it (KGamePace.ACT_MIN; `key` when the table's row is
## another's: Esper's packed meal is "EAT" for EAT_PACKED's time)
static func act(dest: String, act_name: String, key: String = "") -> Dictionary:
	return task(dest, act_name, KGamePace.act_min(key if key != "" else act_name))


## a contemplation of a kind (vigil, stargazing, witness, reflection) for its kind's row of the one table; the task
## carries the kind as `contemplate_kind`
static func contemplate(dest: String, kind: String) -> Dictionary:
	var t := task(dest, "CONTEMPLATE", KGamePace.act_min("CONTEMPLATE", 38.0, kind))
	t["contemplate_kind"] = kind
	return t


## the policy set the task itself
static func done() -> Dictionary:
	return {"done": true}


## the hour h is in a window [from, to) of hours (to past 24 for a night's window: [18, 30])
static func in_window(h: float, w: Array) -> bool:
	return KTownPlaces.in_window(h, w)


## the night: from `from` to `to` o'clock (22 to 4.5 in Esper)
static func is_night(h: float, from: float = 22.0, to: float = 4.5) -> bool:
	return h >= from or h < to

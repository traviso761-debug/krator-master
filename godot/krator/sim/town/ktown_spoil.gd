extends RefCounted
## Spoilage, keeping and seasoning for a settlement whose goods sit in real stores: the rules of
## core/simulation/77-sim-6-govern.js, for a host that keeps its stock per place (Skywatch; Xanadu next).
##
##   const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
##   var rotted: Dictionary = KTownSpoil.night(stores, {"flatbread": 0.06}, {"whole": false})   # at midnight
##
## SPOILAGE. Each night `spoil[good]` of each perishable's stock in the town's stores rots (its warehouses, shops and
## workshops: the `stock` dictionaries the host passes). The households' own larders do not (the host leaves them out).
## `whole`: true rots whole units only (a town counting in whole units, as the JS does); false, the share as it is.
## KEEPING. With `keep` ({by, goods, share, per}): of what would rot of `keep.goods` in a store, `share` is kept instead
## while the town holds `by` (salt), one unit of it drawn (`draw`: Callable(by, n) -> what it got) for every `per` kept.
## SEASONING. `seasoned(stores, by, least)`: the town's stores hold at least `least` of `by`.
## -> {good: rotted}, and with keeping the kept under "kept": {good: kept, <by>: drawn}. The host books the rotted
## as spoiled (its books balance). Deterministic: no draws.

static func night(stores: Array, spoil: Dictionary, opt: Dictionary = {}) -> Dictionary:
	var whole: bool = bool(opt.get("whole", true))
	var keep: Dictionary = opt.get("keep", {})
	var draw: Callable = opt.get("draw", Callable())
	var stock_of: Callable = opt.get("stock_of", Callable())
	var out: Dictionary = {}
	var kept: Dictionary = {}
	if not keep.is_empty():
		kept[keep["by"]] = 0.0
	for gv: Variant in spoil:
		var g: String = str(gv)
		var share: float = float(spoil[gv])
		if not (share > 0.0):
			continue
		var keeps: bool = not keep.is_empty() and (keep["goods"] as Array).has(g) and draw.is_valid()
		var n: float = 0.0
		for sv: Variant in stores:
			var stk: Dictionary = sv
			var have: float = float(stk.get(g, 0.0))
			var k: float = have * share
			if whole:
				k = floor(k)
			if k > 0.0 and keeps:
				var want: float = k * float(keep["share"])
				if whole:
					want = floor(want)
				var avail: float = float(stock_of.call(keep["by"])) if stock_of.is_valid() else INF
				var q: float = minf(ceil(want / float(keep["per"])), floor(avail))
				if q > 0.0:
					var got: float = float(draw.call(keep["by"], q))
					var kp: float = minf(want, got * float(keep["per"]))
					k -= kp
					kept[g] = float(kept.get(g, 0.0)) + kp
					kept[keep["by"]] = float(kept[keep["by"]]) + got
			if k > 1e-9:
				stk[g] = have - k
				n += k
		if n > 0.0:
			out[g] = n
	if not keep.is_empty():
		out["kept"] = kept
	return out


static func seasoned(stores: Array, by: String, least: float = 1.0) -> bool:
	var n: float = 0.0
	for sv: Variant in stores:
		n += float((sv as Dictionary).get(by, 0.0))
	return n >= least

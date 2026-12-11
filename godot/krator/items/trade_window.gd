extends PanelContainer
## The trade screen: the player (or anyone a town lets trade) at a shop, the shop's wares and prices on the left, what the
## shop will buy from the trader's bag on the right. Prices show in the shop's money with their worth in Talents, and the
## trader's purse in its own. Any shop record a town keeps (KTrade's shape) can be opened; nothing here is a town's.
##   var win := preload("res://krator/items/trade_window.gd").new()
##   win.bind(money, shop, player_inv, "player")      # a KMoney, a KTrade shop, a KInventory, an account id
##   win.traded.connect(func(kind, good, n, r): <the town settles its own books>)
## The rules are KTrade's (buy, sell, what is refused and why); this only shows them and asks.

const KItems := preload("res://krator/items/kitems.gd")
const KTrade := preload("res://krator/items/ktrade.gd")

signal closed()
signal refused(why: String)
signal traded(kind: String, good: String, n: int, result: Dictionary)

var money: RefCounted = null
var shop: Dictionary = {}
var inv: RefCounted = null
var payer := ""
var _title: Label
var _purse: Label
var _till: Label
var _wares: ItemList
var _bag: ItemList
var _qty: SpinBox
var _buy: Button
var _sell: Button
var _note: Label
var _ware_ids: Array = []
var _bag_ids: Array = []


func _init() -> void:
	name = "TradeWindow"
	custom_minimum_size = Vector2(640, 420)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.082, 0.071, 0.054, 0.96)
	sb.border_color = Color(0.76, 0.58, 0.26, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(10)
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.add_theme_font_size_override("font_size", 15)
	_title.add_theme_color_override("font_color", Color(0.98, 0.93, 0.80))
	head.add_child(_title)
	var x := Button.new()
	x.text = "×"
	x.focus_mode = Control.FOCUS_NONE
	x.pressed.connect(close)
	head.add_child(x)
	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 10)
	v.add_child(cols)
	_wares = _column(cols, "For sale")
	_bag = _column(cols, "The shop will buy")
	_wares.item_selected.connect(func(_i: int): _bag.deselect_all(); _update_buttons())
	_bag.item_selected.connect(func(_i: int): _wares.deselect_all(); _update_buttons())
	_wares.item_activated.connect(func(_i: int): _do_buy())
	_bag.item_activated.connect(func(_i: int): _do_sell())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	var ql := Label.new()
	ql.text = "How many"
	row.add_child(ql)
	_qty = SpinBox.new()
	_qty.min_value = 1
	_qty.max_value = 99
	_qty.value = 1
	_qty.value_changed.connect(func(_v: float): _update_buttons())
	row.add_child(_qty)
	_buy = Button.new()
	_buy.text = "Buy"
	_buy.pressed.connect(_do_buy)
	row.add_child(_buy)
	_sell = Button.new()
	_sell.text = "Sell"
	_sell.pressed.connect(_do_sell)
	row.add_child(_sell)
	var money_row := HBoxContainer.new()
	v.add_child(money_row)
	_purse = _small(money_row)
	_purse.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_till = _small(money_row)
	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 12)
	_note.add_theme_color_override("font_color", Color(0.95, 0.62, 0.45))
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_note)


func _column(parent: Container, head_s: String) -> ItemList:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(col)
	var h := Label.new()
	h.text = head_s
	h.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
	col.add_child(h)
	var il := ItemList.new()
	il.size_flags_vertical = Control.SIZE_EXPAND_FILL
	il.custom_minimum_size = Vector2(290, 260)
	col.add_child(il)
	return il


func _small(parent: Container) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
	parent.add_child(l)
	return l


## open the screen on a shop for a trader: its money, its bag and its account
func bind(p_money: RefCounted, p_shop: Dictionary, p_inv: RefCounted, p_payer: String) -> void:
	money = p_money
	shop = p_shop
	inv = p_inv
	payer = p_payer
	if not shop.has("ledger"):
		KTrade.open_shop(money, shop)
	_note.text = ""
	visible = true
	refresh()


func close() -> void:
	visible = false
	closed.emit()


func _payer_cur() -> String:
	return str((money.call("acct", payer) as Dictionary).get("currency", shop.get("currency", "")))


func refresh() -> void:
	if money == null:
		return
	var keeper: String = str(shop.get("keeper", ""))
	_title.text = str(shop.get("name", "")) + ("  ·  " + keeper if keeper != "" else "")
	var pcur := _payer_cur()
	var scur: String = str(shop["currency"])
	_purse.text = "Your purse: " + str(money.call("format", int(money.call("balance", payer)), pcur, true))
	_till.text = "The till: " + str(money.call("format", int(money.call("balance", str(shop["till"]))), scur, true))
	var sel_w := _selected(_wares, _ware_ids)
	var sel_b := _selected(_bag, _bag_ids)
	_wares.clear()
	_ware_ids.clear()
	var stock: Dictionary = shop.get("stock", {}) as Dictionary
	var goods: Array = (shop.get("prices", {}) as Dictionary).keys()
	goods.sort()
	for g_v: Variant in goods:
		var g := str(g_v)
		var have := int(floor(float(stock.get(g, 0.0)) + 1e-6))
		if have <= 0:
			continue
		var each: String = str(money.call("format", int(shop["prices"][g]), scur, true))
		var it := KTrade.item_of(shop, g)
		_wares.add_item("%s  ×%d   %s each" % [KItems.label(it), have, each])
		_wares.set_item_tooltip(_wares.item_count - 1, "%.1f kg each" % KItems.kg(it))
		_ware_ids.append(g)
	_bag.clear()
	_bag_ids.clear()
	var buys: Array = (shop.get("buys", {}) as Dictionary).keys()
	buys.sort()
	for g_v: Variant in buys:
		var g := str(g_v)
		var mine := int(floor(float(inv.call("amount", KTrade.item_of(shop, g))) + 1e-6)) if inv != null else 0
		if mine <= 0:
			continue
		var offer: String = str(money.call("format", int(shop["buys"][g]), scur, true))
		_bag.add_item("%s  ×%d   %s each" % [KItems.label(KTrade.item_of(shop, g)), mine, offer])
		_bag_ids.append(g)
	_reselect(_wares, _ware_ids, sel_w)
	_reselect(_bag, _bag_ids, sel_b)
	_update_buttons()


func _selected(il: ItemList, ids: Array) -> String:
	var s := il.get_selected_items()
	return str(ids[s[0]]) if s.size() > 0 and s[0] < ids.size() else ""


func _reselect(il: ItemList, ids: Array, g: String) -> void:
	var i := ids.find(g)
	if i >= 0:
		il.select(i)


func _update_buttons() -> void:
	var gw := _selected(_wares, _ware_ids)
	var gb := _selected(_bag, _bag_ids)
	var n := int(_qty.value)
	_buy.disabled = gw == ""
	_sell.disabled = gb == ""
	if gw != "":
		_buy.text = "Buy for " + str(money.call("format", KTrade.cost_to(money, shop, gw, n, _payer_cur()), _payer_cur(), false))
	else:
		_buy.text = "Buy"
	if gb != "":
		_sell.text = "Sell for " + str(money.call("format", KTrade.offer_to(money, shop, gb, n, _payer_cur()), _payer_cur(), false))
	else:
		_sell.text = "Sell"


func _do_buy() -> void:
	var g := _selected(_wares, _ware_ids)
	if g == "":
		return
	_settle("buy", g, KTrade.buy(money, shop, inv, payer, g, int(_qty.value)))


func _do_sell() -> void:
	var g := _selected(_bag, _bag_ids)
	if g == "":
		return
	_settle("sell", g, KTrade.sell(money, shop, inv, payer, g, int(_qty.value)))


func _settle(kind: String, g: String, r: Dictionary) -> void:
	if bool(r["ok"]):
		_note.text = ""
		traded.emit(kind, g, int(_qty.value), r)
	else:
		_note.text = str(r["why"])
		refused.emit(str(r["why"]))
	refresh()

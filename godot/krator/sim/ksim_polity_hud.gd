class_name KSimPolityHud
extends CanvasLayer
## Shared Settlement Governance & Faction Drawer ([G] key)
## Identical interchangeable UI for EVERY Krator settlement (Longsong, Skywatch, Esper,
## Guari, Airuna, Tiguantin Viejo, Solta, Mantis): displays Governance Archetype, active
## Decree, Treasury in canonical Izani Talents (T), global conservation residual, treaties
## with neighboring tribes/orders/countries, and live controls to cycle decrees, hot-swap
## governance archetypes, step a governance day, or broker intel trades.

var world: KSimWorldPolities = null
var governance: KSimGovernance = null
var settlement_id: String = ""
var panel: PanelContainer = null
var _body: RichTextLabel = null
var _day_counter: int = 1
var chrome_enabled: bool = true
var panel_open: bool = false


func setup(p_world: KSimWorldPolities, p_settlement_id: String, show_chrome: bool = true) -> void:
	world = p_world
	settlement_id = p_settlement_id
	governance = (world.governances.get(settlement_id) as KSimGovernance) if world != null else null
	chrome_enabled = show_chrome
	layer = 13
	_build_ui()
	visible = chrome_enabled


func switch_settlement(p_settlement_id: String) -> void:
	if world == null or not world.governances.has(p_settlement_id):
		return
	settlement_id = p_settlement_id
	governance = world.governances.get(settlement_id) as KSimGovernance
	refresh()


func _build_ui() -> void:
	panel = PanelContainer.new()
	panel.name = "PolityGovernanceDrawer"
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = 14.0
	panel.offset_right = 384.0
	panel.offset_top = 48.0
	panel.offset_bottom = 520.0
	panel.visible = panel_open

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.10, 0.88)
	style.border_color = Color(0.72, 0.62, 0.30, 0.90)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "SETTLEMENT GOVERNANCE & FACTIONS [P]"
	title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42))
	vbox.add_child(title)

	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.custom_minimum_size = Vector2(345.0, 310.0)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_body)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	vbox.add_child(row1)
	_btn(row1, "Cycle Decree", Callable(self, "_on_cycle_decree"))
	_btn(row1, "Swap Archetype", Callable(self, "_on_swap_archetype"))

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	vbox.add_child(row2)
	_btn(row2, "Step World Day", Callable(self, "_on_step_day"))
	_btn(row2, "Trade Intel", Callable(self, "_on_trade_intel"))


func _btn(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func toggle_panel() -> void:
	panel_open = not panel_open
	if panel != null:
		panel.visible = panel_open
	if panel_open:
		refresh()


func refresh() -> void:
	if _body == null or governance == null or governance.faction == null or world == null:
		return
	var f: KSimFaction = governance.faction
	var treaty_lines := ""
	for oid: String in f.treaties.keys():
		var of: KSimFaction = world.factions.get(oid)
		var oname := of.display_name if of != null else oid
		var okind := of.kind if of != null else "?"
		var tlist := ", ".join(PackedStringArray(f.treaties[oid] as Array))
		treaty_lines += "  • %s [%s] (%+.0f): %s\n" % [oname, okind, f.relation_with(oid), tlist]
	if treaty_lines == "":
		treaty_lines = "  (no active treaties)\n"

	_body.text = (
		"[b]%s[/b]\n" % f.display_name
		+ "Archetype: [color=#ffdd77]%s[/color]\n" % governance.archetype_id
		+ "Active Decree: %s\n" % governance.active_decree
		+ "Treasury: [color=#88ee99]%.2f T[/color] (Talents)\n" % f.treasury_talents
		+ "World Conservation Residual: %.6f T\n" % world.conservation_residual()
		+ "Legitimacy: %.0f%% | Stability: %.0f%%\n\n" % [f.legitimacy * 100.0, f.stability * 100.0]
		+ "[b]ACTIVE TREATIES (TRIBES / ORDERS / COUNTRIES)[/b]\n"
		+ treaty_lines
	)


func _on_cycle_decree() -> void:
	if governance == null:
		return
	var decs: Array = governance.profile.get("decrees", [])
	if decs.is_empty():
		return
	var idx := (decs.find(governance.active_decree) + 1) % decs.size()
	governance.enact_decree(str(decs[idx]))
	refresh()


func _on_swap_archetype() -> void:
	if governance == null:
		return
	var keys := KSimGovernance.ARCHETYPES.keys()
	var idx := (keys.find(governance.archetype_id) + 1) % keys.size()
	governance.swap_archetype(str(keys[idx]))
	refresh()


func _on_step_day() -> void:
	if world == null:
		return
	_day_counter += 1
	world.step_world_day(_day_counter)
	refresh()


func _on_trade_intel() -> void:
	if world == null or governance == null or governance.faction == null:
		return
	var f: KSimFaction = governance.faction
	for oid: String in f.treaties.keys():
		if world.factions.has(oid):
			var buyer: KSimFaction = world.factions[oid]
			KSimFaction.trade_intel(f, buyer, "SEEN", "Regional caravan & border report from " + f.display_name, 45.0, _day_counter)
			governance.metrics["intel_trades"] = int(governance.metrics["intel_trades"]) + 1
			break
	refresh()

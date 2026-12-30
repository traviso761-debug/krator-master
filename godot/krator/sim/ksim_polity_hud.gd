class_name KSimPolityHud
extends CanvasLayer
## Unified Settlement Governance & Organization Drawer ([P] / [G] key)
## Displays Settlement Governance Archetypes, active Decrees, Eightfold-Prismarchy seats,
## and all 6 pillars of every `KSimOrganization` (Budget & Cash Flows in Talents/quds,
## Real Estate, Owned & Traded Goods, Leadership & Roster, Intra/Transnational Diplomacy
## & Active Objective Pursuits, and Internal Governance).

var world: KSimWorldPolities = null
var governance: KSimGovernance = null
var settlement_id: String = ""
var focused_org_id: String = ""
var panel: PanelContainer = null
var _body: RichTextLabel = null
var _day_counter: int = 1
var chrome_enabled: bool = true
var panel_open: bool = false


func setup(p_world: KSimWorldPolities, p_settlement_id: String, show_chrome: bool = true) -> void:
	world = p_world
	settlement_id = p_settlement_id
	focused_org_id = p_settlement_id
	governance = (world.governances.get(settlement_id) as KSimGovernance) if world != null else null
	chrome_enabled = show_chrome
	layer = 13
	_build_ui()
	visible = chrome_enabled


func switch_settlement(p_settlement_id: String) -> void:
	if world == null:
		return
	if world.governances.has(p_settlement_id):
		settlement_id = p_settlement_id
		focused_org_id = p_settlement_id
		governance = world.governances.get(settlement_id) as KSimGovernance
		refresh()
	elif world.factions.has(p_settlement_id):
		focused_org_id = p_settlement_id
		refresh()


func focus_organization(p_org_id: String) -> void:
	if world == null or not world.factions.has(p_org_id):
		return
	focused_org_id = p_org_id
	if world.governances.has(p_org_id):
		governance = world.governances.get(p_org_id) as KSimGovernance
	refresh()


func _build_ui() -> void:
	panel = PanelContainer.new()
	panel.name = "PolityGovernanceDrawer"
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = 14.0
	panel.offset_right = 434.0
	panel.offset_top = 48.0
	panel.offset_bottom = 610.0
	panel.visible = panel_open

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.10, 0.90)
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
	title.text = "GOVERNANCE, ORDERS & ORGANIZATIONS [P]"
	title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42))
	vbox.add_child(title)

	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.custom_minimum_size = Vector2(395.0, 395.0)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_body)

	var row0 := HBoxContainer.new()
	row0.add_theme_constant_override("separation", 4)
	vbox.add_child(row0)
	_btn(row0, "Prev Org", Callable(self, "_on_prev_org"))
	_btn(row0, "Next Org", Callable(self, "_on_next_org"))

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


func _active_faction() -> KSimFaction:
	if world == null:
		return null
	if focused_org_id != "" and world.factions.has(focused_org_id):
		return world.factions[focused_org_id] as KSimFaction
	if governance != null and governance.faction != null:
		return governance.faction
	return world.factions.get(settlement_id) as KSimFaction


func refresh() -> void:
	if _body == null or world == null:
		return
	var f := _active_faction()
	if f == null:
		return
	var gov_for_f: KSimGovernance = world.governances.get(f.id) as KSimGovernance
	if gov_for_f == null and f.id == settlement_id:
		gov_for_f = governance

	var org := f as KSimOrganization
	var header := "[b]%s[/b] [color=#aaaaaa](%s)[/color]\n" % [f.display_name, org.org_scope if org != null else f.kind]
	if gov_for_f != null:
		header += "Archetype: [color=#ffdd77]%s[/color] | Decree: %s\n" % [gov_for_f.archetype_id, gov_for_f.active_decree]
	elif org != null:
		header += "Governance: [color=#ffdd77]%s[/color] | Motion: %s\n" % [
			str(org.internal_governance.get("model", f.kind)),
			str(org.internal_governance.get("active_motion", "-"))
		]
	var quds := KSimOrganization.talents_to_quds(f.treasury_talents)
	header += "Treasury: [color=#88ee99]%.2f T[/color] (%.0f qud) | World Residual: %.6f T\n" % [
		f.treasury_talents, quds, world.conservation_residual()
	]
	if org != null:
		header += "Cash Flow: [color=#88ee99]+%.1f T[/color] in / [color=#ff9988]-%.1f T[/color] out (Net %+.1f T)\n" % [
			org.total_revenues_talents(), org.total_expenses_talents(), org.net_cash_flow_talents()
		]
		var ldr := str(org.internal_governance.get("leader_name", ""))
		var ltitle := str(org.internal_governance.get("leader_title", "Head"))
		if ldr != "":
			header += "Leader: [color=#ffd280]%s[/color] (%s) | Sworn: %d\n" % [ldr, ltitle, f.manpower]
		if not org.real_estate.is_empty():
			header += "\n[b]REAL ESTATE (%d holdings, %.0f T value)[/b]\n" % [org.real_estate.size(), org.total_real_estate_value_talents()]
			for pi in range(mini(3, org.real_estate.size())):
				var p: Dictionary = org.real_estate[pi]
				header += "  • %s [%s]\n" % [str(p.get("name", "")), str(p.get("settlement_id", ""))]
		if not org.inventory_kg.is_empty():
			var top_goods := PackedStringArray()
			for gk_v: Variant in org.inventory_kg.keys():
				var gk := str(gk_v)
				if float(org.inventory_kg[gk]) >= 1.0 and top_goods.size() < 6:
					top_goods.append("%s:%.0f" % [gk, float(org.inventory_kg[gk])])
			header += "\n[b]OWNED & TRADED STOCKS[/b]\n  %s\n" % ", ".join(top_goods)
		if not org.objectives.is_empty():
			header += "\n[b]OBJECTIVE PURSUITS[/b]\n"
			for obj_v: Variant in org.objectives:
				var obj: Dictionary = obj_v
				header += "  • [%s] %s (%.0f/%.0f, #%d)\n" % [
					str(obj.get("level", "")), str(obj.get("title", "")),
					float(obj.get("progress", 0.0)), float(obj.get("goal", 100.0)), int(obj.get("completions", 0))
				]

	var treaty_lines := ""
	for oid: String in f.treaties.keys():
		var of: KSimFaction = world.factions.get(oid)
		var oname := of.display_name if of != null else oid
		var tlist := ", ".join(PackedStringArray(f.treaties[oid] as Array))
		treaty_lines += "  • %s (%+.0f): %s\n" % [oname, f.relation_with(oid), tlist]
	if treaty_lines == "":
		treaty_lines = "  (no active treaties)\n"

	_body.text = header + "\n[b]DIPLOMACY & TREATIES[/b]\n" + treaty_lines


func _cycle_org(step: int) -> void:
	if world == null or world.factions.is_empty():
		return
	var keys := world.factions.keys()
	var cur := keys.find(focused_org_id)
	var nxt := posmod((0 if cur < 0 else cur) + step, keys.size())
	focus_organization(str(keys[nxt]))


func _on_prev_org() -> void:
	_cycle_org(-1)


func _on_next_org() -> void:
	_cycle_org(1)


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
	if world == null:
		return
	var f := _active_faction()
	if f == null:
		return
	for oid: String in f.treaties.keys():
		if world.factions.has(oid):
			var buyer: KSimFaction = world.factions[oid]
			KSimFaction.trade_intel(f, buyer, "SEEN", "Regional caravan & border report from " + f.display_name, 45.0, _day_counter)
			if governance != null:
				governance.metrics["intel_trades"] = int(governance.metrics["intel_trades"]) + 1
			break
	refresh()

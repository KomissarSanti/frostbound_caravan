extends Control

const GameStateScript := preload("res://scripts/game_state.gd")
const HeatEngineViewScript := preload("res://scripts/heat_engine_view.gd")

var state
var root: VBoxContainer
var stats_grid: GridContainer
var status_label: Label
var rings_label: Label
var report_label: Label
var event_panel: PanelContainer
var event_title: Label
var event_body: Label
var event_choices: VBoxContainer
var action_buttons: Array[Button] = []
var law_box: VBoxContainer
var expedition_label: Label
var expedition_buttons: Array[Button] = []
var log_label: Label
var end_day_button: Button
var engine_view: Control

var palette := {
	"bg": Color("#111820"),
	"panel": Color("#1d2a32"),
	"panel_alt": Color("#26353e"),
	"line": Color("#5a737f"),
	"text": Color("#edf4f6"),
	"muted": Color("#a8bbc4"),
	"heat": Color("#dd7548"),
	"cold": Color("#78b7d6"),
	"danger": Color("#d95c5c"),
	"hope": Color("#a9c96f")
}

func _ready() -> void:
	state = GameStateScript.new()
	_build_theme()
	_build_ui()
	_refresh()

func _build_theme() -> void:
	var background := ColorRect.new()
	background.color = palette["bg"]
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	root = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 18)
	root.offset_left = 28
	root.offset_top = 28
	root.offset_right = -28
	root.offset_bottom = -28
	scroll.add_child(root)

	var title := Label.new()
	title.text = "Frostbound Caravan"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", palette["text"])
	root.add_child(title)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 28)
	status_label.add_theme_color_override("font_color", palette["muted"])
	root.add_child(status_label)

	stats_grid = GridContainer.new()
	stats_grid.columns = 2
	stats_grid.add_theme_constant_override("h_separation", 12)
	stats_grid.add_theme_constant_override("v_separation", 12)
	root.add_child(stats_grid)

	var engine_panel := _panel()
	engine_panel.custom_minimum_size = Vector2(0, 370)
	root.add_child(engine_panel)

	var engine_box := VBoxContainer.new()
	engine_box.add_theme_constant_override("separation", 12)
	engine_panel.add_child(engine_box)

	var engine_title := Label.new()
	engine_title.text = "HEAT ENGINE"
	engine_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	engine_title.add_theme_font_size_override("font_size", 34)
	engine_title.add_theme_color_override("font_color", palette["heat"])
	engine_box.add_child(engine_title)

	engine_view = Control.new()
	engine_view.set_script(HeatEngineViewScript)
	engine_view.custom_minimum_size = Vector2(0, 220)
	engine_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	engine_box.add_child(engine_view)

	rings_label = Label.new()
	rings_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rings_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rings_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rings_label.add_theme_font_size_override("font_size", 30)
	rings_label.add_theme_color_override("font_color", palette["text"])
	engine_box.add_child(rings_label)

	report_label = Label.new()
	report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_label.add_theme_font_size_override("font_size", 25)
	report_label.add_theme_color_override("font_color", palette["text"])
	root.add_child(report_label)

	_build_event_panel()
	_build_action_panel()
	_build_law_panel()
	_build_expedition_panel()
	_build_log_panel()

func _build_event_panel() -> void:
	event_panel = _panel()
	root.add_child(event_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	event_panel.add_child(box)

	event_title = Label.new()
	event_title.add_theme_font_size_override("font_size", 30)
	event_title.add_theme_color_override("font_color", palette["heat"])
	box.add_child(event_title)

	event_body = Label.new()
	event_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_body.add_theme_font_size_override("font_size", 24)
	event_body.add_theme_color_override("font_color", palette["text"])
	box.add_child(event_body)

	event_choices = VBoxContainer.new()
	event_choices.add_theme_constant_override("separation", 10)
	box.add_child(event_choices)

func _build_action_panel() -> void:
	var panel := _panel()
	root.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var heading := _section_heading("Actions")
	box.add_child(heading)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)

	action_buttons.append(_action_button(grid, "Fuel", Callable(state, "gather_fuel")))
	action_buttons.append(_action_button(grid, "Rations", Callable(state, "cook_rations")))
	action_buttons.append(_action_button(grid, "Repair", Callable(state, "repair_engine")))
	action_buttons.append(_action_button(grid, "Care", Callable(state, "care_for_sick")))

	end_day_button = _action_button(box, "End Day", Callable(state, "end_day"))

func _build_law_panel() -> void:
	var panel := _panel()
	root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_section_heading("Laws"))
	law_box = VBoxContainer.new()
	law_box.add_theme_constant_override("separation", 8)
	box.add_child(law_box)

func _build_expedition_panel() -> void:
	var panel := _panel()
	root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_section_heading("Expeditions"))

	expedition_label = Label.new()
	expedition_label.add_theme_font_size_override("font_size", 22)
	expedition_label.add_theme_color_override("font_color", palette["muted"])
	box.add_child(expedition_label)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	box.add_child(grid)
	expedition_buttons.append(_action_button(grid, "Wreck", func() -> void:
		state.start_expedition("wreck")
		_refresh()
	))
	expedition_buttons.append(_action_button(grid, "Cave", func() -> void:
		state.start_expedition("ice_cave")
		_refresh()
	))
	expedition_buttons.append(_action_button(grid, "Camp", func() -> void:
		state.start_expedition("abandoned_camp")
		_refresh()
	))

func _build_log_panel() -> void:
	var panel := _panel()
	root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_section_heading("Log"))
	log_label = Label.new()
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.add_theme_font_size_override("font_size", 20)
	log_label.add_theme_color_override("font_color", palette["muted"])
	box.add_child(log_label)

func _refresh() -> void:
	status_label.text = "Day %d/%d  |  AP %d  |  %s" % [
		state.day,
		state.MAX_DAY,
		state.action_points,
		state.get_engine_status()
	]
	rings_label.text = state.get_ring_status_text()
	engine_view.call("set_engine_state", state.get_engine_status(), rings_label.text)
	report_label.text = state.last_report
	expedition_label.text = state.get_expedition_status()
	log_label.text = state.get_log_text()

	_refresh_stats()
	_refresh_event()
	_refresh_laws()
	_refresh_buttons()

func _refresh_stats() -> void:
	for child in stats_grid.get_children():
		child.queue_free()
	for line in state.get_resource_lines():
		var chip := _chip(line)
		stats_grid.add_child(chip)

func _refresh_event() -> void:
	for child in event_choices.get_children():
		child.queue_free()

	if state.pending_event.is_empty():
		event_panel.visible = false
		return

	event_panel.visible = true
	event_title.text = String(state.pending_event.get("title", "Crisis"))
	event_body.text = String(state.pending_event.get("body", ""))
	var choices: Array = state.pending_event.get("choices", [])
	for i in range(choices.size()):
		var choice: Dictionary = choices[i]
		var button := Button.new()
		button.text = "%s\n%s" % [choice.get("label", "Choose"), choice.get("summary", "")]
		button.custom_minimum_size = Vector2(0, 88)
		button.add_theme_font_size_override("font_size", 22)
		button.pressed.connect(func(index := i) -> void:
			state.choose_event(index)
			_refresh()
		)
		event_choices.add_child(button)

func _refresh_laws() -> void:
	for child in law_box.get_children():
		child.queue_free()

	var available: Array = state.get_available_laws()
	if available.is_empty():
		var empty := Label.new()
		empty.text = "All laws enacted."
		empty.add_theme_color_override("font_color", palette["muted"])
		empty.add_theme_font_size_override("font_size", 22)
		law_box.add_child(empty)
		return

	var count := mini(available.size(), 3)
	for i in range(count):
		var law: Dictionary = available[i]
		var button := Button.new()
		button.text = "%s\n%s" % [law["title"], law["summary"]]
		button.custom_minimum_size = Vector2(0, 86)
		button.add_theme_font_size_override("font_size", 21)
		button.disabled = not state.can_act()
		button.pressed.connect(func(id := String(law["id"])) -> void:
			state.enact_law(id)
			_refresh()
		)
		law_box.add_child(button)

func _refresh_buttons() -> void:
	var can_act: bool = state.can_act()
	for button in action_buttons:
		button.disabled = not can_act
	for button in expedition_buttons:
		button.disabled = not can_act or not state.expedition.is_empty()
	end_day_button.disabled = state.game_over or not state.pending_event.is_empty()

	if state.game_over:
		if state.victory:
			report_label.text = "Victory\n%s" % state.result_reason
			report_label.add_theme_color_override("font_color", palette["hope"])
		else:
			report_label.text = "Defeat\n%s" % state.result_reason
			report_label.add_theme_color_override("font_color", palette["danger"])
	else:
		report_label.add_theme_color_override("font_color", palette["text"])

func _action_button(parent: Control, text: String, action: Variant) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 78)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 24)
	if action is Callable:
		button.pressed.connect(func() -> void:
			action.call()
			_refresh()
		)
	parent.add_child(button)
	return button

func _section_heading(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", palette["cold"])
	return label

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = palette["panel"]
	style.border_color = palette["line"]
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _chip(text: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 58)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = palette["panel_alt"]
	style.border_color = palette["line"]
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)

	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 23)
	label.add_theme_color_override("font_color", palette["text"])
	panel.add_child(label)
	return panel

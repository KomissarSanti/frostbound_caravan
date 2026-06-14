class_name GameState
extends RefCounted

const MAX_DAY := 10
const AP_PER_DAY := 3

var day := 1
var action_points := AP_PER_DAY
var heat := 14
var food := 12
var materials := 9
var population := 24
var sick := 1
var hope := 58
var fear := 22
var engine_integrity := 72

var game_over := false
var victory := false
var last_report := "The heat engine wakes under a pale sky."
var result_reason := ""

var log_entries: Array[String] = []
var pending_event := {}
var enacted_law_ids: Array[String] = []
var delayed_effects: Array = []
var expedition := {}

var event_ids_seen: Array[String] = []

var laws := [
	{
		"id": "extended_shifts",
		"title": "Extended Shifts",
		"body": "Fuel crews work beyond the safe bell.",
		"cost": 1,
		"effects": {"fear": 6, "hope": -2},
		"persistent": {"fuel_bonus": 2},
		"summary": "+2 fuel from Gather Fuel. Fear rises."
	},
	{
		"id": "ration_stretching",
		"title": "Ration Stretching",
		"body": "Thin soup keeps more bowls filled.",
		"cost": 1,
		"effects": {"hope": -3},
		"persistent": {"food_saving": 1},
		"summary": "-1 nightly food cost. Hope falls."
	},
	{
		"id": "heated_infirmary",
		"title": "Heated Infirmary",
		"body": "The sick sleep near the engine pipes.",
		"cost": 1,
		"effects": {"heat": -2, "hope": 3},
		"persistent": {"care_bonus": 1},
		"summary": "Care heals +1 extra sick. Costs heat now."
	},
	{
		"id": "salvage_crews",
		"title": "Salvage Crews",
		"body": "Damaged outer cabins are stripped for parts.",
		"cost": 1,
		"effects": {"materials": 5, "fear": 4},
		"persistent": {},
		"summary": "+5 materials now. Fear rises."
	},
	{
		"id": "quiet_hours",
		"title": "Quiet Hours",
		"body": "All nonessential work stops after dusk.",
		"cost": 1,
		"effects": {"fear": -8, "hope": 2},
		"persistent": {"fuel_bonus": -1},
		"summary": "Fear falls, but Gather Fuel gives -1."
	}
]

var event_deck := [
	{
		"id": "children_outer_ring",
		"day_min": 2,
		"title": "Children In The Outer Ring",
		"body": "Families ask to move their children closer to the engine. There is room only if work crews sleep colder.",
		"choices": [
			{"label": "Move the children", "summary": "Hope rises. Workers get sick.", "effects": {"hope": 6, "sick": 2}},
			{"label": "Keep the order", "summary": "Fear rises. Engine work stays stable.", "effects": {"fear": 6, "engine": 3}}
		]
	},
	{
		"id": "ration_theft",
		"day_min": 3,
		"title": "Missing Rations",
		"body": "A crate of food is gone. The guards have one suspect and little proof.",
		"choices": [
			{"label": "Public punishment", "summary": "Fear rises. Food is recovered.", "effects": {"food": 3, "fear": 7, "hope": -4}},
			{"label": "Quiet pardon", "summary": "Hope rises. Food stays lost.", "effects": {"food": -2, "hope": 5}}
		]
	},
	{
		"id": "injured_scout",
		"day_min": 3,
		"title": "Injured Scout",
		"body": "A scout returns with a broken leg and a map to a wreck. He needs heat and food to survive.",
		"choices": [
			{"label": "Treat him", "summary": "Spend supplies, gain a route lead.", "effects": {"heat": -2, "food": -2, "hope": 4, "materials": 2}},
			{"label": "Take the map", "summary": "Save supplies. Hope suffers later.", "effects": {"materials": 3, "hope": -3}, "delayed": {"days": 2, "effects": {"fear": 5}, "text": "The scout's death hardens the camp."}}
		]
	},
	{
		"id": "broken_pipe",
		"day_min": 4,
		"title": "Broken Heat Pipe",
		"body": "Steam hisses under the work ring. Repairs need parts before nightfall.",
		"choices": [
			{"label": "Repair fully", "summary": "Spend materials, protect the engine.", "effects": {"materials": -3, "engine": 8}},
			{"label": "Patch with cloth", "summary": "Save parts, risk sickness.", "effects": {"heat": -1, "sick": 2, "fear": 3}}
		]
	},
	{
		"id": "funeral_request",
		"day_min": 4,
		"title": "A Funeral Request",
		"body": "The bereaved ask for one quiet hour and a little fuel for rites.",
		"choices": [
			{"label": "Grant the rites", "summary": "Spend heat, restore hope.", "effects": {"heat": -2, "hope": 7}},
			{"label": "No fuel for the dead", "summary": "Keep heat. Fear rises.", "effects": {"fear": 5, "hope": -3}}
		]
	},
	{
		"id": "extra_shift",
		"day_min": 5,
		"title": "One More Shift",
		"body": "Foremen can push crews through the night and bring in badly needed fuel.",
		"choices": [
			{"label": "Push them", "summary": "Gain heat, create sickness.", "effects": {"heat": 6, "sick": 2, "fear": 4}},
			{"label": "Let them rest", "summary": "Hope rises, no fuel gained.", "effects": {"hope": 4}}
		]
	},
	{
		"id": "food_cache_dispute",
		"day_min": 5,
		"title": "Food Cache Dispute",
		"body": "Scouts found canned food, but two families claim it by right of loss.",
		"choices": [
			{"label": "Give it to all", "summary": "Food enters stores. Hope rises.", "effects": {"food": 5, "hope": 2}},
			{"label": "Reward the finders", "summary": "Fear falls, stores get less.", "effects": {"food": 2, "fear": -4}}
		]
	},
	{
		"id": "engine_prayer",
		"day_min": 6,
		"title": "Prayer At The Engine",
		"body": "People gather near the hot plates. Engineers say the crowd blocks maintenance.",
		"choices": [
			{"label": "Let them gather", "summary": "Hope rises. Engine wears down.", "effects": {"hope": 6, "engine": -5}},
			{"label": "Clear the deck", "summary": "Engine safe. Fear rises.", "effects": {"fear": 5, "engine": 3}}
		]
	},
	{
		"id": "shelter_priority",
		"day_min": 6,
		"title": "Storm Shelter Priority",
		"body": "The whiteout is close. There is not enough warm shelter for everyone.",
		"choices": [
			{"label": "Protect workers", "summary": "Engine survives better. Hope falls.", "effects": {"engine": 8, "hope": -5}},
			{"label": "Protect families", "summary": "Hope rises. Repairs slow.", "effects": {"hope": 6, "materials": -2}}
		]
	},
	{
		"id": "stranger_gate",
		"day_min": 7,
		"title": "Stranger At The Gate",
		"body": "A frozen stranger begs to board. He says more survivors trail behind him.",
		"choices": [
			{"label": "Let him in", "summary": "Population rises, food pressure grows.", "effects": {"population": 2, "food": -2, "hope": 3}},
			{"label": "Bar the gate", "summary": "Fear falls for some, hope falls for others.", "effects": {"fear": -2, "hope": -5}}
		]
	},
	{
		"id": "sick_overflow",
		"day_min": 8,
		"title": "Sick Ward Overflow",
		"body": "The infirmary is full. The engine room can be cleared as emergency space.",
		"choices": [
			{"label": "Clear engine room", "summary": "Heal sick, damage engine output.", "effects": {"sick": -3, "engine": -6, "hope": 4}},
			{"label": "Keep engine crews working", "summary": "Engine holds. Fear rises.", "effects": {"engine": 5, "fear": 6}}
		]
	},
	{
		"id": "exile_demand",
		"day_min": 8,
		"title": "Demand For Exile",
		"body": "A frightened crowd demands that the weakest be left behind before the final push.",
		"choices": [
			{"label": "Refuse exile", "summary": "Hope rises. Fear rises too.", "effects": {"hope": 5, "fear": 5}},
			{"label": "Allow it", "summary": "Population falls. Fear drops hard.", "effects": {"population": -2, "fear": -12, "hope": -8}}
		]
	}
]

func _init() -> void:
	add_log("Day 1: The caravan starts moving.")
	pending_event = _event_for_day()

func available_workers() -> int:
	return maxi(population - sick, 0)

func can_act() -> bool:
	return action_points > 0 and not game_over and pending_event.is_empty()

func get_law_bonus(key: String) -> int:
	var total := 0
	for law in laws:
		if enacted_law_ids.has(law["id"]):
			var persistent: Dictionary = law.get("persistent", {})
			total += int(persistent.get(key, 0))
	return total

func gather_fuel() -> void:
	if not _spend_action():
		return
	var gain := 5 + get_law_bonus("fuel_bonus")
	if day >= 7:
		gain -= 1
	gain = maxi(gain, 1)
	heat += gain
	last_report = "Crews salvaged %d heat from frozen wreckage." % gain
	add_log(last_report)

func cook_rations() -> void:
	if not _spend_action():
		return
	var gain := 4
	if heat <= 2:
		gain = 3
	food += gain
	hope += 1
	last_report = "The galley stretched supplies into %d warm rations." % gain
	add_log(last_report)
	_clamp_state()

func repair_engine() -> void:
	if not can_act():
		return
	if materials < 2:
		_set_blocked("Repairs need 2 materials.")
		return
	_spend_action()
	materials -= 2
	var gain := 12
	engine_integrity = mini(engine_integrity + gain, 100)
	last_report = "Engine crews sealed cracked heat lines. Integrity +%d." % gain
	add_log(last_report)
	_clamp_state()

func care_for_sick() -> void:
	if not can_act():
		return
	if food < 2:
		_set_blocked("The infirmary needs 2 food for recovery meals.")
		return
	_spend_action()
	food -= 2
	var healed := 2 + get_law_bonus("care_bonus")
	var before := sick
	sick = maxi(sick - healed, 0)
	hope += 2
	last_report = "The infirmary recovered %d people." % (before - sick)
	add_log(last_report)
	_clamp_state()

func start_expedition(route_id: String) -> void:
	if not can_act():
		return
	if not expedition.is_empty():
		_set_blocked("A scout team is already outside the caravan.")
		return
	_spend_action()
	var route := _route_data(route_id)
	expedition = {
		"route": route_id,
		"title": route["title"],
		"return_day": day + int(route["duration"]),
		"risk": int(route["risk"])
	}
	last_report = "Scouts depart toward %s. They should return on day %d." % [route["title"], expedition["return_day"]]
	add_log(last_report)

func enact_law(law_id: String) -> void:
	if not can_act():
		return
	if enacted_law_ids.has(law_id):
		_set_blocked("That law is already active.")
		return
	var law := _law_by_id(law_id)
	if law.is_empty():
		_set_blocked("Unknown law.")
		return
	var cost := int(law.get("cost", 1))
	if action_points < cost:
		_set_blocked("Not enough action points for this law.")
		return
	action_points -= cost
	enacted_law_ids.append(law_id)
	_apply_effects(law.get("effects", {}))
	last_report = "Law enacted: %s. %s" % [law["title"], law["summary"]]
	add_log(last_report)
	_check_end_conditions()

func choose_event(index: int) -> void:
	if pending_event.is_empty() or game_over:
		return
	var choices: Array = pending_event.get("choices", [])
	if index < 0 or index >= choices.size():
		return
	var choice: Dictionary = choices[index]
	var title := String(pending_event.get("title", "Event"))
	_apply_effects(choice.get("effects", {}))
	if choice.has("delayed"):
		var delayed: Dictionary = choice["delayed"]
		delayed_effects.append({
			"day": day + int(delayed.get("days", 1)),
			"effects": delayed.get("effects", {}),
			"text": delayed.get("text", "A past choice returns.")
		})
	last_report = "%s: %s" % [title, choice.get("summary", choice.get("label", "Resolved"))]
	add_log(last_report)
	pending_event = {}
	_check_end_conditions()

func end_day() -> void:
	if game_over:
		return
	if not pending_event.is_empty():
		_set_blocked("Resolve the current crisis before ending the day.")
		return

	var heat_cost := _night_heat_cost()
	var food_cost := _night_food_cost()

	heat -= heat_cost
	food -= food_cost
	engine_integrity -= 3

	var night_report := "Night %d: spent %d heat and %d food." % [day, heat_cost, food_cost]

	if day == 7:
		fear += 10
		engine_integrity -= 6
		night_report = "The whiteout hits. " + night_report
	elif day >= 5 and day <= 6:
		night_report += " The storm front is close."

	if heat < 0:
		var cold_damage := absi(heat)
		sick += cold_damage
		fear += 7
		hope -= 5
		heat = 0
		night_report += " Cold spreads through the outer ring."

	if food < 0:
		fear += 5
		hope -= 6
		sick += 1
		food = 0
		night_report += " Hunger breaks morale."

	if sick > population / 2:
		fear += 8
		hope -= 4
		night_report += " Too many people are sick to work."

	last_report = night_report
	add_log(night_report)
	_clamp_state()

	if _check_end_conditions():
		return

	if day >= MAX_DAY:
		game_over = true
		victory = true
		result_reason = "The caravan reaches a thermal valley at dawn."
		last_report = result_reason
		add_log("Victory: " + result_reason)
		return

	day += 1
	action_points = AP_PER_DAY
	_start_new_day()

func get_resource_lines() -> Array[String]:
	return [
		"Heat %d" % heat,
		"Food %d" % food,
		"Parts %d" % materials,
		"People %d" % population,
		"Sick %d" % sick,
		"Hope %d" % hope,
		"Fear %d" % fear,
		"Engine %d%%" % engine_integrity
	]

func get_engine_status() -> String:
	if day == 7:
		return "WHITEOUT"
	if engine_integrity < 35:
		return "FAILING"
	if heat <= 3:
		return "COLD"
	if fear >= 70:
		return "PANIC"
	if hope <= 25:
		return "DESPAIR"
	return "STABLE"

func get_ring_status_text() -> String:
	var outer := "exposed"
	var work := "strained"
	var core := "warm"
	if heat <= 3:
		outer = "frozen"
		work = "cold"
	if day == 7:
		outer = "lost in storm"
		work = "whiteout"
	if engine_integrity < 35:
		core = "unstable"
	return "Core: %s\nWork Ring: %s\nOuter Ring: %s" % [core, work, outer]

func get_log_text(limit := 8) -> String:
	var start := maxi(log_entries.size() - limit, 0)
	var lines := []
	for i in range(start, log_entries.size()):
		lines.append(log_entries[i])
	return "\n".join(lines)

func get_available_laws() -> Array:
	var result := []
	for law in laws:
		if not enacted_law_ids.has(law["id"]):
			result.append(law)
	return result

func get_expedition_status() -> String:
	if expedition.is_empty():
		return "No team outside."
	return "%s returns on day %d." % [expedition["title"], expedition["return_day"]]

func _start_new_day() -> void:
	_apply_delayed_effects()
	_resolve_expedition_if_ready()
	if not game_over:
		pending_event = _event_for_day()
		if pending_event.is_empty():
			last_report = "Day %d begins. The ice road is quiet." % day
			add_log(last_report)
		else:
			last_report = "Day %d crisis: %s" % [day, pending_event["title"]]
			add_log(last_report)
		_check_end_conditions()

func _night_heat_cost() -> int:
	var cost := 4
	if day == 7:
		cost = 10
	elif engine_integrity < 45:
		cost = 6
	if enacted_law_ids.has("heated_infirmary"):
		cost += 1
	return cost

func _night_food_cost() -> int:
	return maxi(int(population / 8.0), 1) - get_law_bonus("food_saving")

func _spend_action() -> bool:
	if not can_act():
		if not pending_event.is_empty():
			_set_blocked("Resolve the current crisis first.")
		return false
	action_points -= 1
	return true

func _set_blocked(text: String) -> void:
	last_report = text
	add_log(text)

func _apply_effects(effects: Dictionary) -> void:
	for key in effects.keys():
		var amount := int(effects[key])
		match String(key):
			"heat":
				heat += amount
			"food":
				food += amount
			"materials":
				materials += amount
			"population":
				population += amount
			"sick":
				sick += amount
			"hope":
				hope += amount
			"fear":
				fear += amount
			"engine":
				engine_integrity += amount
	_clamp_state()

func _clamp_state() -> void:
	heat = maxi(heat, 0)
	food = maxi(food, 0)
	materials = maxi(materials, 0)
	population = maxi(population, 0)
	sick = clampi(sick, 0, population)
	hope = clampi(hope, 0, 100)
	fear = clampi(fear, 0, 100)
	engine_integrity = clampi(engine_integrity, 0, 100)

func _check_end_conditions() -> bool:
	_clamp_state()
	if population <= 0:
		return _lose("No one remains to move the caravan.")
	if engine_integrity <= 0:
		return _lose("The heat engine fails.")
	if hope <= 0:
		return _lose("Hope collapses.")
	if fear >= 100:
		return _lose("Panic overtakes the caravan.")
	if sick >= population and population > 0:
		return _lose("Every able body is down sick.")
	return false

func _lose(reason: String) -> bool:
	game_over = true
	victory = false
	result_reason = reason
	last_report = "Defeat: " + reason
	add_log(last_report)
	return true

func _event_for_day() -> Dictionary:
	for event in event_deck:
		if event_ids_seen.has(event["id"]):
			continue
		if day >= int(event.get("day_min", 1)) and day <= int(event.get("day_max", MAX_DAY)):
			event_ids_seen.append(event["id"])
			return event.duplicate(true)
	return {}

func _apply_delayed_effects() -> void:
	var remaining := []
	for item in delayed_effects:
		if int(item.get("day", 99)) <= day:
			_apply_effects(item.get("effects", {}))
			var text := String(item.get("text", "A delayed consequence arrives."))
			add_log(text)
			last_report = text
		else:
			remaining.append(item)
	delayed_effects = remaining

func _resolve_expedition_if_ready() -> void:
	if expedition.is_empty():
		return
	if int(expedition["return_day"]) > day:
		return

	var route := _route_data(String(expedition["route"]))
	var roll := (day * 17 + fear + sick * 3) % 100
	var risk := int(expedition["risk"])
	var title := String(expedition["title"])

	if roll < risk:
		sick += 2
		fear += 5
		last_report = "The %s team returns frostbitten and empty-handed." % title
	else:
		_apply_effects(route["success"])
		last_report = "The %s team returns with supplies." % title
	add_log(last_report)
	expedition = {}
	_clamp_state()

func _route_data(route_id: String) -> Dictionary:
	match route_id:
		"wreck":
			return {"title": "Wreck Field", "duration": 1, "risk": 18, "success": {"materials": 5, "heat": 2}}
		"ice_cave":
			return {"title": "Ice Cave", "duration": 2, "risk": 28, "success": {"food": 4, "heat": 3}}
		"abandoned_camp":
			return {"title": "Abandoned Camp", "duration": 2, "risk": 35, "success": {"population": 2, "food": 2, "hope": 4}}
	return {"title": "Unknown Route", "duration": 1, "risk": 50, "success": {"materials": 1}}

func _law_by_id(law_id: String) -> Dictionary:
	for law in laws:
		if String(law["id"]) == law_id:
			return law
	return {}

func add_log(text: String) -> void:
	if text.strip_edges().is_empty():
		return
	log_entries.append(text)
	if log_entries.size() > 40:
		log_entries.pop_front()

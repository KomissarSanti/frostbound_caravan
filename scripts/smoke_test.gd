extends SceneTree

const GameStateScript := preload("res://scripts/game_state.gd")

func _initialize() -> void:
	var state = GameStateScript.new()
	var guard := 0

	while not state.game_over and guard < 30:
		if not state.pending_event.is_empty():
			state.choose_event(0)

		if state.can_act():
			state.gather_fuel()
		if state.can_act():
			state.cook_rations()
		if state.can_act() and state.materials >= 2:
			state.repair_engine()
		if state.can_act():
			state.care_for_sick()

		state.end_day()
		guard += 1

	if not state.game_over:
		push_error("Smoke test failed: run did not end.")
		quit(1)
		return

	print("Smoke test ended on day %d. Victory=%s. Reason=%s" % [state.day, str(state.victory), state.result_reason])
	quit(0)


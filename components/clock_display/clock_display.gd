class_name ClockDisplay
extends Label

# --- Virtual methods ---
func _ready() -> void:
	SignalBus.action_performed.connect(_on_action_performed)
	SignalBus.day_started.connect(_on_day_started)
	_refresh_text()


# --- Private methods ---
func _on_action_performed(_action_name: String, _success: bool) -> void:
	_refresh_text()


func _on_day_started(_day_number: int) -> void:
	_refresh_text()


func _refresh_text() -> void:
	text = "Day %d — Budget %d/%d" % [GameState.current_day, GameState.day_budget_remaining, GameState.day_budget_max]

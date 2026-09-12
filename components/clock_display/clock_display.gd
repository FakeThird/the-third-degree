class_name ClockDisplay
extends Label

# --- Private state ---
var _current_day: int = 1
var _action_count: int = 0


# --- Virtual methods ---
func _ready() -> void:
	SignalBus.action_performed.connect(_on_action_performed)
	SignalBus.day_started.connect(_on_day_started)
	_refresh_text()


# --- Private methods ---
func _on_action_performed(_action_name: String, _success: bool) -> void:
	_action_count += 1
	_refresh_text()


func _on_day_started(day_number: int) -> void:
	_current_day = day_number
	_action_count = 0
	_refresh_text()


func _refresh_text() -> void:
	text = "Day %d — Action %d" % [_current_day, _action_count]

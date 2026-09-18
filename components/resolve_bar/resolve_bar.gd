class_name ResolveBar
extends Control

# --- Exported config ---
@export var bg_color: Color = Color(0.05, 0.0, 0.0)
@export var fill_color: Color = Color(0.85, 0.8, 0.7)
@export var tween_duration: float = 0.4

# --- Private state ---
var _resolve_value: float = 0.0
var _displayed_value: float = 50.0
var _tween: Tween

# --- Virtual methods ---
func _ready() -> void:
	SignalBus.resolve_changed.connect(_on_resolve_changed)
	queue_redraw()


func _draw() -> void:
	var s: Vector2 = size
	draw_rect(Rect2(Vector2.ZERO, s), bg_color)
	draw_rect(Rect2(Vector2(0, 0), Vector2(s.x, s.y * 0.15)), bg_color)
	draw_rect(Rect2(Vector2(0, s.y * 0.85), Vector2(s.x, s.y * 0.15)), bg_color)
	# Uses _displayed_value (the eased value), NOT the raw signal value.
	var marker_y: float = s.y * (1.0 - _displayed_value / 100.0)
	draw_line(Vector2(0, marker_y), Vector2(s.x, marker_y), fill_color, 3.0)


# --- Private methods ---
func _on_resolve_changed(new_value: float) -> void:
	var target: float = clamp(new_value, 0.0, 100.0)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_displayed_value, _displayed_value, target, tween_duration).set_trans(Tween.TRANS_SINE)

func _set_displayed_value(v: float) -> void:
	_displayed_value = v
	queue_redraw()

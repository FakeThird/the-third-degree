class_name ResolveBar
extends Control

# --- Exported config ---
@export var bg_color: Color = Color(0.05, 0.0, 0.0)
@export var fill_color: Color = Color(0.85, 0.8, 0.7)


# --- Private state ---
var _resolve_value: float = 0.0


# --- Virtual methods ---
func _ready() -> void:
	SignalBus.resolve_changed.connect(_on_resolve_changed)
	queue_redraw()


func _draw() -> void:
	var s: Vector2 = size
	draw_rect(Rect2(Vector2.ZERO, s), bg_color)
	var fill_height: float = s.y * (_resolve_value / 100.0)
	draw_rect(Rect2(Vector2(0, s.y - fill_height), Vector2(s.x, fill_height)), fill_color)


# --- Private methods ---
func _on_resolve_changed(new_value: float) -> void:
	_resolve_value = clamp(new_value, 0.0, 100.0)
	queue_redraw()

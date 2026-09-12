class_name GuardBar
extends Control

# --- Exported config ---
@export var sweet_spot_min: float = 35.0
@export var sweet_spot_max: float = 65.0

@export var bg_color: Color = Color(0.05, 0.0, 0.0)
@export var sweet_spot_color: Color = Color(0.95, 0.93, 0.88, 0.3)
@export var marker_color: Color = Color(0.95, 0.93, 0.88)
@export var extreme_warn_color: Color = Color(0.75, 0.1, 0.1, 0.5)


# --- Private state ---
var _guard_value: float = 50.0


# --- Virtual methods ---
func _ready() -> void:
	SignalBus.guard_changed.connect(_on_guard_changed)
	queue_redraw()


func _draw() -> void:
	var s: Vector2 = size

	draw_rect(Rect2(Vector2.ZERO, s), bg_color)

	# Danger zones at either extreme — top (100/complacent), bottom (0/hostile).
	# Y is inverted vs a normal 0-100 mental model, since screen Y grows downward.
	draw_rect(Rect2(Vector2(0, 0), Vector2(s.x, s.y * 0.15)), extreme_warn_color)
	draw_rect(Rect2(Vector2(0, s.y * 0.85), Vector2(s.x, s.y * 0.15)), extreme_warn_color)

	# Marked sweet-spot zone.
	var sweet_y0: float = s.y * (1.0 - sweet_spot_max / 100.0)
	var sweet_y1: float = s.y * (1.0 - sweet_spot_min / 100.0)
	draw_rect(Rect2(Vector2(0, sweet_y0), Vector2(s.x, sweet_y1 - sweet_y0)), sweet_spot_color)

	# Current value marker.
	var marker_y: float = s.y * (1.0 - _guard_value / 100.0)
	draw_line(Vector2(0, marker_y), Vector2(s.x, marker_y), marker_color, 3.0)


# --- Private methods ---
func _on_guard_changed(new_value: float) -> void:
	_guard_value = clamp(new_value, 0.0, 100.0)
	queue_redraw()

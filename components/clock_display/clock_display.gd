class_name ClockDisplay
extends Label

# --- Exported config ---
@export var face_color: Color = Color(0.05, 0.0, 0.0)
@export var ring_color: Color = Color(0.95, 0.93, 0.88)
@export var sweep_color: Color = Color(0.85, 0.8, 0.7, 0.6)
@export var tick_color: Color = Color(0.95, 0.93, 0.88, 0.5)
@export var tween_duration: float = 0.4


# --- Private state ---
var _displayed_fraction: float = 1.0
var _tween: Tween


# --- Virtual methods ---
func _ready() -> void:
	text = ""
	SignalBus.action_performed.connect(_on_action_performed)
	SignalBus.day_started.connect(_on_day_started)
	_displayed_fraction = _budget_fraction()
	queue_redraw()


func _draw() -> void:
	var radius: float = min(size.x, size.y) * 0.5
	var center: Vector2 = size * 0.5

	draw_circle(center, radius, face_color)
	draw_arc(center, radius, 0, TAU, 64, ring_color, 2.0)

	for i in range(12):
		var angle: float = i * TAU / 12.0
		var outer: Vector2 = center + Vector2(sin(angle), -cos(angle)) * radius
		var inner: Vector2 = center + Vector2(sin(angle), -cos(angle)) * (radius * 0.85)
		draw_line(inner, outer, tick_color, 1.5)

	if _displayed_fraction > 0.0:
		var points := PackedVector2Array()
		points.append(center)
		var steps: int = max(2, int(64 * _displayed_fraction))
		for i in range(steps + 1):
			var t: float = float(i) / float(steps)
			var angle: float = -PI * 0.5 + t * TAU * _displayed_fraction
			points.append(center + Vector2(cos(angle), sin(angle)) * radius)
		draw_polygon(points, PackedColorArray([sweep_color]))


# --- Private methods ---
func _on_action_performed(_action_name: String, _success: bool) -> void:
	_tween_to(_budget_fraction())


func _on_day_started(_day_number: int) -> void:
	_tween_to(_budget_fraction())


func _budget_fraction() -> float:
	if GameState.day_budget_max <= 0:
		return 0.0
	return clamp(float(GameState.day_budget_remaining) / float(GameState.day_budget_max), 0.0, 1.0)


func _tween_to(target: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_fraction, _displayed_fraction, target, tween_duration).set_trans(Tween.TRANS_SINE)


func _set_fraction(v: float) -> void:
	_displayed_fraction = v
	queue_redraw()

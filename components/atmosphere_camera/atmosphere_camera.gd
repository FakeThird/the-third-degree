extends Camera2D

# --- Exported config ---
@export var max_offset := Vector2(10, 10)
@export var follow_speed := 16.0  # raised from 4.0 — higher = snappier, less "floaty" catch-up

## Fraction of the screen, measured from center, that counts as "dead" —
## mouse movement inside this zone causes zero camera offset. 0.4 means the
## camera only starts reacting once the mouse is past 40% of the way from
## center toward an edge, in either axis independently.
@export_range(0.0, 0.9, 0.01) var deadzone_ratio := 0.4	

## Hard world-space bounds the camera's final position (position + offset)
## may never exceed. Leave at Rect2() (zero size) to disable clamping.
@export var world_bounds := Rect2()

# --- Virtual methods ---
func _ready() -> void:
	make_current()


func _process(delta: float) -> void:
	var viewport_size: Vector2 = get_viewport_rect().size

	# DisplayServer gives the real OS-level cursor position regardless of
	# whether this camera lives inside a SubViewport (e.g. the dither pass's
	# WorldViewport) — sidesteps SubViewport mouse-coordinate ambiguity.
	var mouse_pos: Vector2 = DisplayServer.mouse_get_position() - get_window().position

	var normalized: Vector2 = ((mouse_pos / viewport_size) - Vector2(0.5, 0.5)) * 2.0

	var target_offset: Vector2 = Vector2(
		_apply_deadzone(normalized.x) * max_offset.x,
		_apply_deadzone(normalized.y) * max_offset.y
	)

	offset = offset.lerp(target_offset, follow_speed * delta)
	_clamp_to_world_bounds()


# --- Private methods ---
func _apply_deadzone(value: float) -> float:
	var sign_val: float = sign(value)
	var magnitude: float = abs(value)
	if magnitude < deadzone_ratio:
		return 0.0
	var rescaled: float = (magnitude - deadzone_ratio) / (1.0 - deadzone_ratio)
	return sign_val * rescaled


func _clamp_to_world_bounds() -> void:
	if world_bounds.size == Vector2.ZERO:
		return

	var half_view: Vector2 = get_viewport_rect().size * 0.5 * zoom
	var effective_pos: Vector2 = global_position + offset

	var min_pos: Vector2 = world_bounds.position + half_view
	var max_pos: Vector2 = world_bounds.position + world_bounds.size - half_view

	var clamped: Vector2 = Vector2(
		clamp(effective_pos.x, min_pos.x, max_pos.x),
		clamp(effective_pos.y, min_pos.y, max_pos.y)
	)

	offset = clamped - global_position

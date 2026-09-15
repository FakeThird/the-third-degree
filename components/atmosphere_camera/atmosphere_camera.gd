extends Camera2D

# --- Exported config ---
@export var max_offset := Vector2(10, 10)
@export var follow_speed := 16.0  # raised from 4.0 — higher = snappier, less "floaty" catch-up

## Fraction of the screen, measured from center, that counts as "dead" —
## mouse movement inside this zone causes zero camera offset. 0.4 means the
## camera only starts reacting once the mouse is past 40% of the way from
## center toward an edge, in either axis independently.
@export_range(0.0, 0.9, 0.01) var deadzone_ratio := 0.4	


# --- Virtual methods ---
func _ready() -> void:
	make_current()


func _process(delta: float) -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()

	# Normalized position, -1 to 1 on each axis, 0 = dead center.
	var normalized: Vector2 = ((mouse_pos / viewport_size) - Vector2(0.5, 0.5)) * 2.0

	var target_offset: Vector2 = Vector2(
		_apply_deadzone(normalized.x) * max_offset.x,
		_apply_deadzone(normalized.y) * max_offset.y
	)

	offset = offset.lerp(target_offset, follow_speed * delta)


# --- Private methods ---
## Below deadzone_ratio, returns 0 (no movement). Above it, rescales the
## remaining range (deadzone_ratio to 1.0) back up to a full 0-1 range, so
## the camera still reaches max_offset right at the screen edge rather than
## being permanently scaled down by the dead zone.
func _apply_deadzone(value: float) -> float:
	var sign_val: float = sign(value)
	var magnitude: float = abs(value)
	if magnitude < deadzone_ratio:
		return 0.0
	var rescaled: float = (magnitude - deadzone_ratio) / (1.0 - deadzone_ratio)
	return sign_val * rescaled

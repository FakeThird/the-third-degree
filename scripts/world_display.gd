extends TextureRect

# --- Exported config ---
@export var source_viewport_path: NodePath


# --- Private state ---
var _palette_tween: Tween
var _dither_strength_tween: Tween


# --- Virtual methods ---
func _ready() -> void:
	var viewport: SubViewport = get_node(source_viewport_path)
	texture = viewport.get_texture()

	SignalBus.palette_tween_requested.connect(_on_palette_tween_requested)
	SignalBus.dither_strength_tween_requested.connect(_on_dither_strength_tween_requested)


# --- Private methods ---
func _on_palette_tween_requested(dark_color: Color, light_color: Color, duration: float) -> void:
	if _palette_tween:
		_palette_tween.kill()

	if duration <= 0.0:
		material.set_shader_parameter("dark_color", dark_color)
		material.set_shader_parameter("light_color", light_color)
		return

	var current_dark: Color = material.get_shader_parameter("dark_color")
	var current_light: Color = material.get_shader_parameter("light_color")

	_palette_tween = create_tween().set_parallel(true)
	_palette_tween.tween_method(
		func(c): material.set_shader_parameter("dark_color", c),
		current_dark, dark_color, duration
	)
	_palette_tween.tween_method(
		func(c): material.set_shader_parameter("light_color", c),
		current_light, light_color, duration
	)


func _on_dither_strength_tween_requested(new_strength: float, duration: float) -> void:
	if _dither_strength_tween:
		_dither_strength_tween.kill()

	if duration <= 0.0:
		material.set_shader_parameter("dither_strength", new_strength)
		return

	var current: float = material.get_shader_parameter("dither_strength")
	_dither_strength_tween = create_tween()
	_dither_strength_tween.tween_method(
		func(v): material.set_shader_parameter("dither_strength", v),
		current, new_strength, duration
	)

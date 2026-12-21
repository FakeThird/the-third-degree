class_name BlackoutTransition
extends ColorRect

@export var fade_duration: float = 0.25
@export var hold_duration: float = 0.3


func _ready() -> void:
	color = PaletteConstants.DEFAULT_DARK
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	SignalBus.blackout_requested.connect(_on_blackout_requested)
	SignalBus.palette_tween_requested.connect(_on_palette_tween_requested)


func _on_palette_tween_requested(dark: Color, _light: Color, duration: float) -> void:
	var t := create_tween()
	t.tween_property(self, "color", dark, duration)

func _on_blackout_requested() -> void:
	show()
	mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, fade_duration)
	tween.tween_interval(hold_duration)
	tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	await tween.finished
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	SignalBus.blackout_finished.emit()

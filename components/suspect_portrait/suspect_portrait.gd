class_name SuspectPortrait
extends Node2D

# --- Constants ---
const ANIM_NAME := "current"


# --- Exported config ---
@export var fps: float = 12.0


# --- Onready references ---
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

	
# --- Public methods ---
## Does nothing (and hides) if no asset resolves for this suspect/category —
## exactly "if there's no asset, do nothing," per current scope.
func play_for(suspect: Suspect, category: String) -> void:
	var frames: Array[Texture2D] = AssetManager.resolve_frames(suspect, category)
	if frames.is_empty():
		hide()
		return

	var sf := SpriteFrames.new()
	sf.add_animation(ANIM_NAME)
	sf.set_animation_loop(ANIM_NAME, true)
	sf.set_animation_speed(ANIM_NAME, fps)
	for tex in frames:
		sf.add_frame(ANIM_NAME, tex)

	sprite.sprite_frames = sf
	sprite.play(ANIM_NAME)
	show()

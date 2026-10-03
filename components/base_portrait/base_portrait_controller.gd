class_name BasePortraitController
extends TextureRect

@export var base_texture: Texture2D
@export var ejected_texture: Texture2D

@export_group("Nature Portraits")
@export var nervous_texture: Texture2D
@export var cautious_texture: Texture2D
@export var stoic_texture: Texture2D
@export var aggressive_texture: Texture2D
@export var regretful_texture: Texture2D
@export var crazy_texture: Texture2D
@export var patient_texture: Texture2D


func _ready() -> void:
	texture = base_texture
	SignalBus.suspect_started.connect(_on_suspect_started)
	SignalBus.nature_revealed.connect(_on_nature_revealed)
	SignalBus.suspect_ejected.connect(_on_suspect_ejected)
	SignalBus.confession_reached.connect(_on_confession_reached)


func _on_suspect_started(_suspect: Suspect) -> void:
	texture = base_texture


func _on_nature_revealed(nature: NatureData) -> void:
	var tex: Texture2D = _texture_for_nature(nature.nature_name)
	if tex != null:
		texture = tex


func _on_suspect_ejected(_reason: String) -> void:
	texture = ejected_texture


func _on_confession_reached(_was_coerced: bool) -> void:
	var suspect := InterrogationController.suspect
	if suspect and suspect.special_case:
		var override_tex: Texture2D = suspect.special_case.on_confession_portrait()
		if override_tex != null:
			texture = override_tex


func _texture_for_nature(nature_name: String) -> Texture2D:
	match nature_name:
		"Nervous": return nervous_texture
		"Cautious": return cautious_texture
		"Stoic": return stoic_texture
		"Aggressive": return aggressive_texture
		"Regretful": return regretful_texture
		"Crazy": return crazy_texture
		"Patient": return patient_texture
		_: return null

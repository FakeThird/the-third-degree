class_name DialogueBox
extends PanelContainer

@onready var message_label: Label = $Content/MessageLabel
@onready var chance_label: Label = $Content/ChanceLabel

func show_message(text: String) -> void:
	message_label.text = text
	chance_label.text = ""
	show()

func show_chance_preview(action_name: String, chance: float) -> void:
	message_label.text = "Attempt %s?" % action_name
	chance_label.text = "Success chance: %.0f%%" % chance
	show()

func hide_box() -> void:
	hide()

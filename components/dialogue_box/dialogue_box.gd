class_name DialogueBox
extends PanelContainer

@onready var message_label: Label = $Content/MessageLabel
@onready var chance_label: Label = $Content/ChanceLabel

func show_message(text: String) -> void:
	message_label.text = text
	chance_label.text = ""
	show()

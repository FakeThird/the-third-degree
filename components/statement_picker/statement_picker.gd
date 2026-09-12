class_name StatementPicker
extends PanelContainer

signal statement_selected(statement: Evidence)

@onready var statement_list: VBoxContainer = $StatementList

func open_with(statements: Array[Evidence]) -> void:
	for child in statement_list.get_children():
		child.queue_free()

	for statement in statements:
		var btn := Button.new()
		btn.text = statement.statement_text
		btn.pressed.connect(func(): _on_statement_button_pressed(statement))
		statement_list.add_child(btn)

	show()

func _on_statement_button_pressed(statement: Evidence) -> void:
	hide()
	statement_selected.emit(statement)

func close() -> void:
	hide()

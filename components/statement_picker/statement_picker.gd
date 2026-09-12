class_name StatementPicker
extends PanelContainer

# --- Signals ---
signal statement_selected(statement: Evidence)


# --- Onready references ---
@onready var statement_list: VBoxContainer = $StatementList


# --- Public methods ---
func open_with(statements: Array[Evidence]) -> void:
	for child in statement_list.get_children():
		child.queue_free()

	for statement in statements:
		var btn := Button.new()
		btn.text = statement.statement_text
		btn.pressed.connect(func(): _on_statement_button_pressed(statement))
		statement_list.add_child(btn)

	show()


func close() -> void:
	hide()


# --- Private methods ---
func _on_statement_button_pressed(statement: Evidence) -> void:
	hide()
	statement_selected.emit(statement)

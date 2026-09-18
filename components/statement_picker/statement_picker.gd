class_name StatementPicker
extends PanelContainer

# --- Onready references ---
@onready var statement_list: VBoxContainer = $StatementList


# --- Virtual methods ---
func _ready() -> void:
	SignalBus.review_opened.connect(_on_review_opened)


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
func _on_review_opened(statements: Array[Evidence]) -> void:
	open_with(statements)


func _on_statement_button_pressed(statement: Evidence) -> void:
	hide()
	SignalBus.statement_selected.emit(statement)

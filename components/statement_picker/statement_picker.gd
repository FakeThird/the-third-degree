class_name StatementPicker
extends PanelContainer

const NO_EVIDENCE_TAG := "no_evidence"

# --- Onready references ---
@onready var statement_list: VBoxContainer = $StatementList


# --- Virtual methods ---
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	SignalBus.review_opened.connect(_on_review_opened)


# --- Public methods ---
func open_with(statements: Array[Evidence]) -> void:
	for child in statement_list.get_children():
		child.queue_free()

	for statement in statements:
		_add_statement_button(statement.statement_text, statement)

	# From Day 4 on, the file may be empty. There is always the question itself.
	if GameState.current_day >= 4:
		var none := Evidence.new()
		none.statement_text = "No file. Only the question."
		none.evidence_tag = NO_EVIDENCE_TAG
		none.is_matched = false
		_add_statement_button(none.statement_text, none)

	var back := Button.new()
	back.text = "Back"
	back.pressed.connect(close)
	statement_list.add_child(back)

	show()


func close() -> void:
	hide()


# --- Private methods ---
func _add_statement_button(label: String, statement: Evidence) -> void:
	var btn := Button.new()
	btn.text = label
	btn.pressed.connect(func(): _on_statement_button_pressed(statement))
	statement_list.add_child(btn)


func _on_review_opened(statements: Array[Evidence]) -> void:
	open_with(statements)


func _on_statement_button_pressed(statement: Evidence) -> void:
	hide()
	SignalBus.statement_selected.emit(statement)

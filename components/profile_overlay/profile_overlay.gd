class_name ProfileOverlay
extends PanelContainer

# --- Signals ---
signal closed

# --- Onready references ---
@onready var name_label: Label = $Content/NameLabel
@onready var crime_label: Label = $Content/CrimeLabel
@onready var known_statements_list: VBoxContainer = $Content/KnownStatementsList
@onready var close_button: Button = $CloseButton


# --- Virtual methods ---
func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)


# --- Public methods ---
func open_for(suspect: Suspect) -> void:
	name_label.text = suspect.suspect_name
	crime_label.text = suspect.crime_description
	_refresh_statements(suspect)
	show()


# --- Private methods ---
func _refresh_statements(suspect: Suspect) -> void:
	for child in known_statements_list.get_children():
		child.queue_free()

	if suspect.available_statements.is_empty():
		var placeholder := Label.new()
		placeholder.text = "Nothing on record yet."
		known_statements_list.add_child(placeholder)
		return

	for statement in suspect.available_statements:
		var line := Label.new()
		line.text = "• %s" % statement.statement_text
		known_statements_list.add_child(line)


func _on_close_pressed() -> void:
	hide()
	closed.emit()

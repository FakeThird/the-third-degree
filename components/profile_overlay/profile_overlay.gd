class_name ProfileOverlay
extends PanelContainer

# --- Exported config ---
@export var slide_duration: float = 0.35


# --- Onready references ---
@onready var name_label: Label = $Content/NameLabel
@onready var crime_label: Label = $Content/CrimeLabel
@onready var known_statements_list: VBoxContainer = $Content/KnownStatementsList
@onready var close_button: Button = $CloseButton


# --- Private state ---
var _onscreen_position: Vector2
var _offscreen_position: Vector2
var _tween: Tween


# --- Virtual methods ---
func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	_onscreen_position = position
	_offscreen_position = _onscreen_position + Vector2(size.x, size.y)
	position = _offscreen_position
	hide()


# --- Public methods ---
func open_for(suspect: Suspect) -> void:
	name_label.text = suspect.suspect_name
	crime_label.text = suspect.crime_description
	_refresh_statements(suspect)
	position = _offscreen_position
	show()
	SignalBus.profile_opened.emit()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position", _onscreen_position, slide_duration)\
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)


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
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "position", _offscreen_position, slide_duration)\
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
	_tween.tween_callback(hide)
	SignalBus.profile_closed.emit()

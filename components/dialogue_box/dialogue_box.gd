class_name DialogueBox
extends PanelContainer

# --- Enums ---
enum State { HIDDEN, FILLING, COMPLETE }


# --- Exported config ---
@export var chars_per_second: float = 40.0
@export_range(0.0, 1.0) var bg_alpha: float = 0.35


# --- Onready references ---
@onready var message_label: Label = $Margin/Content/MessageLabel
@onready var chance_label: Label = $Margin/Content/ChanceLabel


# --- Private state ---
var _state: State = State.HIDDEN
var _queue: Array[String] = []
var _current_text: String = ""
var _visible_chars: float = 0.0


# --- Virtual methods ---
func _ready() -> void:
	_apply_bg_alpha()
	hide()
	set_process(false)
	SignalBus.dialogue_queued.connect(_on_dialogue_queued)


func _input(event: InputEvent) -> void:
	if _state == State.HIDDEN:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _state != State.FILLING:
		return
	_visible_chars += chars_per_second * delta
	message_label.visible_characters = int(_visible_chars)
	if _visible_chars >= _current_text.length():
		_complete_current_line()


# --- Public methods ---
## Drops any pending lines and closes immediately. Used when something bigger
## (a day ending, a monologue) must take over the screen.
func force_close() -> void:
	_queue.clear()
	if _state == State.HIDDEN and not visible:
		return
	set_process(false)
	_close()


# --- Private methods ---
func _apply_bg_alpha() -> void:
	var sb: StyleBox = get_theme_stylebox("panel")
	if sb == null:
		return
	var copy: StyleBox = sb.duplicate()
	if copy is StyleBoxFlat:
		copy.bg_color.a = bg_alpha
	elif copy is StyleBoxTexture:
		copy.modulate_color.a = bg_alpha
	else:
		return
	add_theme_stylebox_override("panel", copy)


func _on_dialogue_queued(lines: Array[String]) -> void:
	if lines.is_empty():
		return
	_queue = lines.duplicate()
	_show_next_line()


func _show_next_line() -> void:
	if _queue.is_empty():
		_close()
		return
	_current_text = _queue.pop_front()
	chance_label.text = ""
	message_label.text = _current_text
	message_label.visible_characters = 0
	_visible_chars = 0.0
	_state = State.FILLING
	set_process(true)
	if not visible:
		show()
		SignalBus.dialogue_box_opened.emit()


func _complete_current_line() -> void:
	message_label.visible_characters = -1
	_state = State.COMPLETE
	set_process(false)


func _handle_click() -> void:
	match _state:
		State.FILLING:
			_complete_current_line()
		State.COMPLETE:
			_show_next_line()


func _close() -> void:
	_state = State.HIDDEN
	hide()
	SignalBus.dialogue_box_closed.emit()

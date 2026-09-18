class_name DialogueBox
extends PanelContainer

signal opened
signal closed

enum State { HIDDEN, FILLING, COMPLETE }

@export var chars_per_second: float = 40.0

@onready var message_label: Label = $Margin/Content/MessageLabel
@onready var chance_label: Label = $Margin/Content/ChanceLabel

var _state: State = State.HIDDEN
var _queue: Array[String] = []
var _current_text: String = ""
var _visible_chars: float = 0.0


func _ready() -> void:
	hide()
	set_process(false)


func _input(event: InputEvent) -> void:
	if _state == State.HIDDEN:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click()
		get_viewport().set_input_as_handled()


## New primary entry point — replaces single-string show_message for anything
## that can produce more than one line (Talk's nature+statement reveal, the
## Question/Lie dual-preview from Review).
func queue_lines(lines: Array[String]) -> void:
	if lines.is_empty():
		return
	_queue = lines.duplicate()
	_show_next_line()


## Kept for convenience / call-sites that only ever have one line.
func show_message(text: String) -> void:
	queue_lines([text])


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
		opened.emit()
		SignalBus.dialogue_box_opened.emit()


func _process(delta: float) -> void:
	if _state != State.FILLING:
		return
	_visible_chars += chars_per_second * delta
	message_label.visible_characters = int(_visible_chars)
	if _visible_chars >= _current_text.length():
		_complete_current_line()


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
	closed.emit()
	SignalBus.dialogue_box_closed.emit()

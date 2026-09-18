class_name ActionPanel
extends HBoxContainer

@onready var talk_button: Button = $TalkButton
@onready var review_button: Button = $ReviewButton
@onready var question_button: Button = $QuestionButton
@onready var lie_button: Button = $LieButton
@onready var threaten_button: Button = $ThreatenButton
@onready var coerce_button: Button = $CoerceButton

var controller: InterrogationController
var dialogue_box: DialogueBox
var statement_picker: StatementPicker

var _pending_statement: Evidence = null
var _locked: bool = false


func _ready() -> void:
	talk_button.pressed.connect(_on_talk_pressed)
	review_button.pressed.connect(_on_review_pressed)
	question_button.pressed.connect(_on_question_pressed)
	lie_button.pressed.connect(_on_lie_pressed)
	threaten_button.pressed.connect(_on_threaten_pressed)
	coerce_button.pressed.connect(_on_coerce_pressed)
	SignalBus.confession_reached.connect(_on_interrogation_resolved.bind("confessed"))
	SignalBus.suspect_ejected.connect(_on_interrogation_resolved.bind("ejected"))
	_hide_review_subbuttons()


func setup(p_controller: InterrogationController, p_dialogue_box: DialogueBox, p_statement_picker: StatementPicker) -> void:
	controller = p_controller
	dialogue_box = p_dialogue_box
	statement_picker = p_statement_picker
	statement_picker.statement_selected.connect(_on_statement_selected)
	# New: dialogue box open/close now drives the button lockout directly.
	dialogue_box.opened.connect(_on_dialogue_opened)
	dialogue_box.closed.connect(_on_dialogue_closed)


func unlock() -> void:
	_locked = false
	_clear_pending()
	_set_action_buttons_enabled(true)


func _on_dialogue_opened() -> void:
	_set_action_buttons_enabled(false)


func _on_dialogue_closed() -> void:
	if not _locked:
		_set_action_buttons_enabled(true)


func _on_talk_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	var result: Dictionary = controller._talk()
	if not result.get("success", false) and result.get("reason", "") == "no_budget":
		dialogue_box.queue_lines(["No budget left today."])
		return

	var lines: Array[String] = []
	if result["success"]:
		if result.get("nature_revealed", false):
			lines.append("This one seems... %s." % controller.suspect.nature.display_name)
		if result.get("statement", null) != null:
			lines.append("They let something slip.")
		if lines.is_empty():
			lines.append("You get them talking.")
	else:
		lines.append("They stay quiet.")
	dialogue_box.queue_lines(lines)


func _on_review_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	if controller.suspect.available_statements.is_empty():
		dialogue_box.queue_lines(["Nothing to review yet — try Talk first."])
		return
	statement_picker.open_with(controller.suspect.available_statements)


func _on_statement_selected(statement: Evidence) -> void:
	if _locked:
		return
	_pending_statement = statement
	var q_chance: float = controller.preview_success_chance(true, statement)
	var l_chance: float = controller.preview_success_chance(false, statement)
	dialogue_box.queue_lines([
		"Question: %s" % controller.flavor_text_for_chance(q_chance),
		"Lie: %s" % controller.flavor_text_for_chance(l_chance),
	])
	_show_review_subbuttons()


func _on_question_pressed() -> void:
	if _locked or _pending_statement == null:
		return
	var statement := _pending_statement
	var result: Dictionary = controller.question(statement)
	_show_result("Question", result)
	_clear_pending()


func _on_lie_pressed() -> void:
	if _locked or _pending_statement == null:
		return
	var statement := _pending_statement
	var result: Dictionary = controller.lie(statement)
	_show_result("Lie", result)
	_clear_pending()


func _on_threaten_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	var result: Dictionary = controller.threaten()
	if result.get("reason", "") == "no_budget":
		dialogue_box.queue_lines(["No budget left today."])
		return
	dialogue_box.queue_lines(["You lean in hard."])


func _on_coerce_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	var result: Dictionary = controller.coerce()
	if result.get("reason", "") == "no_budget":
		dialogue_box.queue_lines(["No budget left today."])
		return
	dialogue_box.queue_lines(["You ease off, offer them a way out."])


func _on_interrogation_resolved(_signal_arg, _reason: String) -> void:
	_locked = true
	_clear_pending()
	_set_action_buttons_enabled(false)


func _show_result(action_name: String, result: Dictionary) -> void:
	if result.get("reason", "") == "no_budget":
		dialogue_box.queue_lines(["No budget left today."])
		return
	if result.get("reason", "") == "no_statement":
		dialogue_box.queue_lines(["Nothing to work with yet."])
		return
	if result["success"]:
		dialogue_box.queue_lines(["%s lands. Resolve rising." % action_name])
	else:
		dialogue_box.queue_lines(["%s falls flat. They pull back." % action_name])


func _show_review_subbuttons() -> void:
	question_button.visible = true
	lie_button.visible = true
	review_button.visible = false


func _hide_review_subbuttons() -> void:
	question_button.visible = false
	lie_button.visible = false
	review_button.visible = true


func _clear_pending() -> void:
	_pending_statement = null
	_hide_review_subbuttons()


func _set_action_buttons_enabled(enabled: bool) -> void:
	talk_button.disabled = not enabled
	review_button.disabled = not enabled
	question_button.disabled = not enabled
	lie_button.disabled = not enabled
	threaten_button.disabled = not enabled
	coerce_button.disabled = not enabled

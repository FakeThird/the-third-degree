class_name ActionPanel
extends HBoxContainer

# --- Onready references ---
@onready var talk_button: Button = $TalkButton
@onready var review_button: Button = $ReviewButton
@onready var question_button: Button = $QuestionButton
@onready var lie_button: Button = $LieButton
@onready var threaten_button: Button = $ThreatenButton
@onready var coerce_button: Button = $CoerceButton


# --- Private state ---
var _pending_statement: Evidence = null
var _locked: bool = false


# --- Virtual methods ---
func _ready() -> void:
	talk_button.pressed.connect(_on_talk_pressed)
	review_button.pressed.connect(_on_review_pressed)
	question_button.pressed.connect(_on_question_pressed)
	lie_button.pressed.connect(_on_lie_pressed)
	threaten_button.pressed.connect(_on_threaten_pressed)
	coerce_button.pressed.connect(_on_coerce_pressed)

	SignalBus.confession_reached.connect(_on_interrogation_resolved.bind("confessed"))
	SignalBus.suspect_ejected.connect(_on_interrogation_resolved.bind("ejected"))
	SignalBus.statement_selected.connect(_on_statement_selected)
	SignalBus.dialogue_box_opened.connect(_on_dialogue_opened)
	SignalBus.dialogue_box_closed.connect(_on_dialogue_closed)
	SignalBus.profile_opened.connect(_on_profile_opened)
	SignalBus.profile_closed.connect(_on_profile_closed)

	_hide_review_subbuttons()


# --- Public methods ---
func unlock() -> void:
	_locked = false
	_clear_pending()
	_set_action_buttons_enabled(true)


# --- Private methods ---
func _on_dialogue_opened() -> void:
	_set_action_buttons_enabled(false)


func _on_dialogue_closed() -> void:
	if not _locked:
		_set_action_buttons_enabled(true)


func _on_profile_opened() -> void:
	_set_action_buttons_enabled(false)


func _on_profile_closed() -> void:
	if not _locked:
		_set_action_buttons_enabled(true)


func _on_talk_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	var result: Dictionary = InterrogationController._talk()
	if not result.get("success", false) and result.get("reason", "") == "no_budget":
		var lines: Array[String] = ["No budget left today."]
		SignalBus.dialogue_queued.emit(lines)
		return

	var lines: Array[String] = []
	if result["success"]:
		if result.get("nature_revealed", false):
			lines.append("This one seems... %s." % InterrogationController.suspect.nature.display_name)
		if result.get("statement", null) != null:
			lines.append("They let something slip.")
		if lines.is_empty():
			lines.append("You get them talking.")
	else:
		lines.append("They stay quiet.")
	SignalBus.dialogue_queued.emit(lines)


func _on_review_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	if InterrogationController.suspect.available_statements.is_empty():
		var lines: Array[String] = ["Nothing to review yet — try Talk first."]
		SignalBus.dialogue_queued.emit(lines)
		return
	SignalBus.review_opened.emit(InterrogationController.suspect.available_statements)


func _on_statement_selected(statement: Evidence) -> void:
	if _locked:
		return
	_pending_statement = statement
	var q_chance: float = InterrogationController.preview_success_chance(true, statement)
	var l_chance: float = InterrogationController.preview_success_chance(false, statement)
	var lines: Array[String] = [
		"Question: %s" % InterrogationController.flavor_text_for_chance(q_chance),
		"Lie: %s" % InterrogationController.flavor_text_for_chance(l_chance),
	]
	SignalBus.dialogue_queued.emit(lines)
	_show_review_subbuttons()


func _on_question_pressed() -> void:
	if _locked or _pending_statement == null:
		return
	var statement := _pending_statement
	var result: Dictionary = InterrogationController.question(statement)
	_show_result("Question", result)
	_clear_pending()


func _on_lie_pressed() -> void:
	if _locked or _pending_statement == null:
		return
	var statement := _pending_statement
	var result: Dictionary = InterrogationController.lie(statement)
	_show_result("Lie", result)
	_clear_pending()


func _on_threaten_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	var result: Dictionary = InterrogationController.threaten()
	if result.get("reason", "") == "no_budget":
		var lines: Array[String] = ["No budget left today."]
		SignalBus.dialogue_queued.emit(lines)
		return
	var lines: Array[String] = ["You lean in hard."]
	SignalBus.dialogue_queued.emit(lines)


func _on_coerce_pressed() -> void:
	if _locked:
		return
	_clear_pending()
	var result: Dictionary = InterrogationController.coerce()
	if result.get("reason", "") == "no_budget":
		var lines: Array[String] = ["No budget left today."]
		SignalBus.dialogue_queued.emit(lines)
		return
	var lines: Array[String] = ["You ease off, offer them a way out."]
	SignalBus.dialogue_queued.emit(lines)


func _on_interrogation_resolved(_signal_arg, _reason: String) -> void:
	_locked = true
	_clear_pending()
	_set_action_buttons_enabled(false)


func _show_result(action_name: String, result: Dictionary) -> void:
	if result.get("reason", "") == "no_budget":
		var lines: Array[String] = ["No budget left today."]
		SignalBus.dialogue_queued.emit(lines)
		return
	if result.get("reason", "") == "no_statement":
		var lines: Array[String] = ["Nothing to work with yet."]
		SignalBus.dialogue_queued.emit(lines)
		return
	if result["success"]:
		var lines: Array[String] = ["%s lands. Resolve rising." % action_name]
		SignalBus.dialogue_queued.emit(lines)
	else:
		var lines: Array[String] = ["%s falls flat. They pull back." % action_name]
		SignalBus.dialogue_queued.emit(lines)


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

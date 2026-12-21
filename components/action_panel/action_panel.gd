class_name ActionPanel
extends HBoxContainer

@onready var talk_button: Button = $TalkButton
@onready var review_button: Button = $ReviewButton
@onready var question_button: Button = $QuestionButton
@onready var lie_button: Button = $LieButton
@onready var threaten_button: Button = $ThreatenButton
@onready var coerce_button: Button = $CoerceButton

var _pending_statement: Evidence = null
var _locked: bool = false
var _corrupted: bool = false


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
	SignalBus.day5_corruption_triggered.connect(_on_day5_corruption_triggered)

	_hide_review_subbuttons()


## Single-line dialogue. Always sends a properly typed Array[String];
## a bare ["..."] literal arrives untyped and is silently rejected.
func _say(text: String) -> void:
	var lines: Array[String] = [text]
	SignalBus.dialogue_queued.emit(lines)


func unlock() -> void:
	_locked = false
	_clear_pending()
	_set_action_buttons_enabled(true)


func lock() -> void:
	_locked = true
	_clear_pending()
	_set_action_buttons_enabled(false)


func _on_day5_corruption_triggered() -> void:
	_corrupted = true
	talk_button.text = "Send"
	review_button.text = "Them"
	threaten_button.text = "To"
	coerce_button.text = "Die"


func _force_confession() -> void:
	var suspect := InterrogationController.suspect
	suspect.resolve = 100.0
	SignalBus.resolve_changed.emit(100.0)
	GameState.register_confession(true)


func _on_dialogue_opened() -> void:
	_set_action_buttons_enabled(false)


func _on_dialogue_closed() -> void:
	if not _locked:
		_set_action_buttons_enabled(true)


func _on_profile_opened() -> void:
	_set_action_buttons_enabled(false)
	if GameState.current_day == 5 and not GameState.day5_marquee_triggered:
		GameState.day5_marquee_triggered = true
		SignalBus.day5_corruption_triggered.emit()


func _on_profile_closed() -> void:
	if not _locked:
		_set_action_buttons_enabled(true)


func _on_talk_pressed() -> void:
	if _locked:
		return
	if _corrupted:
		_force_confession()
		return
	_clear_pending()
	var result: Dictionary = InterrogationController._talk()
	if not result.get("success", false) and result.get("reason", "") == "no_budget":
		_say("The hour is up. There's nothing left to give this room.")
		return
	if result.get("reason", "") == "nothing_left":
		_say("Whatever they had, they've given. The rest is silence.")
		return

	var suspect := InterrogationController.suspect
	if result.get("forced_confession", false):
		return

	var category: String = DialogueCategory.FIRST_TALK if result.get("is_first_talk", false) else DialogueCategory.CONSECUTIVE_TALK
	var lines: Array[String] = []

	if result["success"]:
		if result.get("nature_revealed", false):
			var nature_fallback: Array[String] = ["This one seems... %s." % suspect.nature.display_name]
			lines.append_array(DialogueResolver.resolve(
				suspect, DialogueCategory.NATURE_REVEALED, nature_fallback
			))
		var talk_fallback: Array[String] = []
		if result.get("statement", null) != null:
			talk_fallback = ["They let something slip."]
		else:
			talk_fallback = ["They speak, but say nothing that matters."]
		lines.append_array(DialogueResolver.resolve(suspect, category, talk_fallback))
		if result.get("statement", null) != null:
			lines.append(result["statement"].statement_text)
	else:
		var quiet_fallback: Array[String] = ["They stay quiet."]
		lines.append_array(DialogueResolver.resolve(suspect, category, quiet_fallback))

	if not lines.is_empty():
		SignalBus.dialogue_queued.emit(lines)


func _on_review_pressed() -> void:
	if _locked:
		return
	if _corrupted:
		_force_confession()
		return
	_clear_pending()
	var suspect := InterrogationController.suspect
	if suspect.available_statements.is_empty() and GameState.current_day < 4:
		_say("There's nothing in the file I can put in front of them. Not yet.")
		return
	SignalBus.review_opened.emit(suspect.available_statements)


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
	if _corrupted:
		_force_confession()
		return
	_clear_pending()
	var suspect := InterrogationController.suspect
	var result: Dictionary = InterrogationController.threaten()
	if result.get("reason", "") == "no_budget":
		_say("The hour is up.")
		return

	var fallback: Array[String] = ["You lean in hard."]
	var lines: Array[String] = DialogueResolver.resolve(suspect, DialogueCategory.THREATENED, fallback)
	if result.get("guard_maxed", false):
		lines.append_array(DialogueResolver.resolve(suspect, DialogueCategory.GUARD_MAXED, []))
	if not lines.is_empty():
		SignalBus.dialogue_queued.emit(lines)


func _on_coerce_pressed() -> void:
	if _locked:
		return
	if _corrupted:
		_force_confession()
		return
	_clear_pending()
	var suspect := InterrogationController.suspect
	var result: Dictionary = InterrogationController.coerce()
	if result.get("reason", "") == "no_budget":
		_say("The hour is up.")
		return

	var fallback: Array[String] = ["You ease off, offer them a way out."]
	var lines: Array[String] = DialogueResolver.resolve(suspect, DialogueCategory.COERCED, fallback)
	if result.get("rapport_maxed", false):
		lines.append_array(DialogueResolver.resolve(suspect, DialogueCategory.RAPPORT_MAXED, []))
	if not lines.is_empty():
		SignalBus.dialogue_queued.emit(lines)


func _on_interrogation_resolved(_signal_arg, _reason: String) -> void:
	_locked = true
	_clear_pending()
	_set_action_buttons_enabled(false)


func _show_result(_action_name: String, result: Dictionary) -> void:
	if result.get("reason", "") == "no_budget":
		_say("The hour is up.")
		return
	if result.get("reason", "") == "no_statement":
		_say("I have nothing to put in front of them.")
		return
	if InterrogationController.suspect.resolve >= 100.0:
		return
	if result["success"]:
		_say("That landed. Something in their face gives way.")
	else:
		_say("That missed. They pull back into themselves.")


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

class_name ActionPanel
extends HBoxContainer

# --- Enums ---
enum PendingType { NONE, QUESTION, LIE }


# --- Onready references ---
@onready var talk_button: Button = $TalkButton
@onready var question_button: Button = $QuestionButton
@onready var lie_button: Button = $LieButton
@onready var threaten_button: Button = $ThreatenButton
@onready var coerce_button: Button = $CoerceButton


# --- Public state ---
var controller: InterrogationController
var dialogue_box: DialogueBox
var statement_picker: StatementPicker


# --- Private state ---
var _pending_type: PendingType = PendingType.NONE
var _pending_statement: Evidence = null
var _picker_pending_type: PendingType = PendingType.NONE


# --- Virtual methods ---
func _ready() -> void:
	talk_button.pressed.connect(_on_talk_pressed)
	question_button.pressed.connect(_on_question_pressed)
	lie_button.pressed.connect(_on_lie_pressed)
	threaten_button.pressed.connect(_on_threaten_pressed)
	coerce_button.pressed.connect(_on_coerce_pressed)


# --- Public methods ---
## Injected by whatever assembles the room scene, since this panel needs a
## live controller + suspect + dialogue box + statement picker to operate on.
func setup(p_controller: InterrogationController, p_dialogue_box: DialogueBox, p_statement_picker: StatementPicker) -> void:
	controller = p_controller
	dialogue_box = p_dialogue_box
	statement_picker = p_statement_picker
	statement_picker.statement_selected.connect(_on_statement_selected)


# --- Private methods ---
func _on_talk_pressed() -> void:
	_clear_pending()  # pressing a different action cancels any armed Question/Lie
	var result: Dictionary = controller._talk()
	if not result.get("success", false) and result.get("reason", "") == "no_budget":
		dialogue_box.show_message("No budget left today.")
		return
	if result["success"]:
		var msg := "You get them talking."
		if result.get("nature_revealed", false):
			msg += " Something about them becomes clearer."
		if result.get("statement", null) != null:
			msg += " They let something slip."
		dialogue_box.show_message(msg)
	else:
		dialogue_box.show_message("They stay quiet.")


func _on_question_pressed() -> void:
	if _pending_type == PendingType.QUESTION and _pending_statement != null:
		# Already armed from a previous press — this click confirms it.
		var statement: Evidence = _pending_statement
		var result: Dictionary = controller.question(statement)
		_show_result("Question", result)
		_clear_pending()
		return

	if controller.suspect.available_statements.is_empty():
		dialogue_box.show_message("Nothing to ask about yet — try Talk first.")
		_clear_pending()
		return
	_clear_pending()
	_picker_pending_type = PendingType.QUESTION
	statement_picker.open_with(controller.suspect.available_statements)


func _on_lie_pressed() -> void:
	if _pending_type == PendingType.LIE and _pending_statement != null:
		var statement: Evidence = _pending_statement
		var result: Dictionary = controller.lie(statement)
		_show_result("Lie", result)
		_clear_pending()
		return

	if controller.suspect.available_statements.is_empty():
		dialogue_box.show_message("Nothing to build a lie from yet — try Talk first.")
		_clear_pending()
		return
	_clear_pending()
	_picker_pending_type = PendingType.LIE
	statement_picker.open_with(controller.suspect.available_statements)


func _on_threaten_pressed() -> void:
	_clear_pending()
	var result: Dictionary = controller.threaten()
	if result.get("reason", "") == "no_budget":
		dialogue_box.show_message("No budget left today.")
		return
	dialogue_box.show_message("You lean in hard.")


func _on_coerce_pressed() -> void:
	_clear_pending()
	var result: Dictionary = controller.coerce()
	if result.get("reason", "") == "no_budget":
		dialogue_box.show_message("No budget left today.")
		return
	dialogue_box.show_message("You ease off, offer them a way out.")


func _on_statement_selected(statement: Evidence) -> void:
	if _picker_pending_type == PendingType.QUESTION:
		_pending_type = PendingType.QUESTION
		_pending_statement = statement
		var chance: float = controller.preview_success_chance(true, statement)
		dialogue_box.show_message(controller.flavor_text_for_chance(chance))
		_arm_button(question_button)
	elif _picker_pending_type == PendingType.LIE:
		_pending_type = PendingType.LIE
		_pending_statement = statement
		var chance: float = controller.preview_success_chance(false, statement)
		dialogue_box.show_message(controller.flavor_text_for_chance(chance))
		_arm_button(lie_button)
	_picker_pending_type = PendingType.NONE


func _show_result(action_name: String, result: Dictionary) -> void:
	if result.get("reason", "") == "no_budget":
		dialogue_box.show_message("No budget left today.")
		return
	if result.get("reason", "") == "no_statement":
		dialogue_box.show_message("Nothing to work with yet.")
		return
	if result["success"]:
		dialogue_box.show_message("%s lands. Resolve rising." % action_name)
	else:
		dialogue_box.show_message("%s falls flat. They pull back." % action_name)


## Visually marks which button is "armed" awaiting a second press — plain text
## change for now; a real highlight/glow is a Phase 3 art pass, not logic.
func _arm_button(button: Button) -> void:
	button.text = button.text + " ?"


func _clear_pending() -> void:
	if _pending_type == PendingType.QUESTION:
		question_button.text = "Question"
	elif _pending_type == PendingType.LIE:
		lie_button.text =

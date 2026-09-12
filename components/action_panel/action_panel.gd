class_name ActionPanel
extends HBoxContainer

@onready var talk_button: Button = $TalkButton
@onready var question_button: Button = $QuestionButton
@onready var lie_button: Button = $LieButton
@onready var threaten_button: Button = $ThreatenButton
@onready var coerce_button: Button = $CoerceButton

var controller: InterrogationController
var dialogue_box: DialogueBox

## Injected by whatever assembles the room scene (interrogation_room.gd), since
## this panel needs a live controller + suspect + dialogue box to operate on.
func setup(p_controller: InterrogationController, p_dialogue_box: DialogueBox) -> void:
	controller = p_controller
	dialogue_box = p_dialogue_box

func _ready() -> void:
	talk_button.pressed.connect(_on_talk_pressed)
	question_button.pressed.connect(_on_question_pressed)
	lie_button.pressed.connect(_on_lie_pressed)
	threaten_button.pressed.connect(_on_threaten_pressed)
	coerce_button.pressed.connect(_on_coerce_pressed)

func _on_talk_pressed() -> void:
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

## Question/Lie need a statement chosen first — for now, auto-picks the first
## available one. A real statement-selection UI (list/picker) is a separate
## piece we haven't built yet; flagging that this is a placeholder.
func _get_first_statement() -> Evidence:
	if controller.suspect.available_statements.is_empty():
		return null
	return controller.suspect.available_statements[0]

func _on_question_pressed() -> void:
	var statement: Evidence = _get_first_statement()
	if statement == null:
		dialogue_box.show_message("Nothing to ask about yet — try Talk first.")
		return
	var result: Dictionary = controller.question(statement)
	_show_result("Question", result)

func _on_lie_pressed() -> void:
	var statement: Evidence = _get_first_statement()
	if statement == null:
		dialogue_box.show_message("Nothing to build a lie from yet — try Talk first.")
		return
	var result: Dictionary = controller.lie(statement)
	_show_result("Lie", result)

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

func _on_threaten_pressed() -> void:
	var result: Dictionary = controller.threaten()
	if result.get("reason", "") == "no_budget":
		dialogue_box.show_message("No budget left today.")
		return
	dialogue_box.show_message("You lean in hard.")

func _on_coerce_pressed() -> void:
	var result: Dictionary = controller.coerce()
	if result.get("reason", "") == "no_budget":
		dialogue_box.show_message("No budget left today.")
		return
	dialogue_box.show_message("You ease off, offer them a way out.")

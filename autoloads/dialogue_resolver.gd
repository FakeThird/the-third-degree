extends Node

const SILENCE := "__silent__"

var defaults: SuspectDialogueSet
var default_interrogator_notes: SuspectDialogueSet
var day5_interrogator_notes: SuspectDialogueSet


func _ready() -> void:
	defaults = load("res://resources/dialogue/default_suspect_lines.tres")
	if defaults == null:
		defaults = SuspectDialogueSet.new()

	default_interrogator_notes = load("res://resources/dialogue/default_interrogator_notes.tres")
	if default_interrogator_notes == null:
		default_interrogator_notes = SuspectDialogueSet.new()

	day5_interrogator_notes = load("res://resources/dialogue/day5_interrogator_notes.tres")
	if day5_interrogator_notes == null:
		day5_interrogator_notes = SuspectDialogueSet.new()


## Day 5: suspects never speak — this reroutes to the interrogator's own
## voice instead, automatically, for every existing call site.
func resolve(suspect: Suspect, category: String, fallback_lines: Array[String] = []) -> Array[String]:
	if GameState.current_day == 5:
		return resolve_interrogator(suspect, category, fallback_lines)
	return _resolve_against(suspect.dialogue if suspect else null, defaults, category, fallback_lines)


func resolve_interrogator(suspect: Suspect, category: String, fallback_lines: Array[String] = []) -> Array[String]:
	var default_set: SuspectDialogueSet = default_interrogator_notes
	if GameState.current_day == 5:
		default_set = day5_interrogator_notes
	return _resolve_against(suspect.interrogator_notes if suspect else null, default_set, category, fallback_lines)


func speak(suspect: Suspect, category: String, fallback_lines: Array[String] = []) -> void:
	var lines: Array[String] = resolve(suspect, category, fallback_lines)
	if lines.is_empty():
		return
	SignalBus.dialogue_queued.emit(lines)


func _resolve_against(override_set: SuspectDialogueSet, default_set: SuspectDialogueSet, category: String, fallback_lines: Array[String]) -> Array[String]:
	var override: Array[String] = []
	if override_set:
		override = override_set.get_lines(category)

	if override.size() == 1 and override[0] == SILENCE:
		return []
	if not override.is_empty():
		return override

	var default_lines: Array[String] = []
	if default_set:
		default_lines = default_set.get_lines(category)

	if not default_lines.is_empty():
		return default_lines
	return fallback_lines

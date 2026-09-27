extends Node

# --- Constants ---
## A suspect override whose array is exactly this one entry means "say
## nothing here, on purpose" — distinct from an empty array, which means
## "no override, use the default instead."
const SILENCE := "__silent__"


# --- Public state ---
var defaults: SuspectDialogueSet
var default_interrogator_notes: SuspectDialogueSet


# --- Virtual methods ---
func _ready() -> void:
	defaults = load("res://resources/dialogue/default_suspect_lines.tres")
	if defaults == null:
		defaults = SuspectDialogueSet.new()

	default_interrogator_notes = load("res://resources/dialogue/default_interrogator_notes.tres")
	if default_interrogator_notes == null:
		default_interrogator_notes = SuspectDialogueSet.new()


# --- Public methods ---
## Resolves suspect-spoken lines for a category: suspect override (if any and
## not silenced) -> shared default -> caller-supplied fallback -> nothing.
func resolve(suspect: Suspect, category: String, fallback_lines: Array[String] = []) -> Array[String]:
	return _resolve_against(suspect.dialogue if suspect else null, defaults, category, fallback_lines)


## Same resolution order, but for the interrogator's own inner-voice lines
## about this suspect, instead of the suspect's spoken lines.
func resolve_interrogator(suspect: Suspect, category: String, fallback_lines: Array[String] = []) -> Array[String]:
	return _resolve_against(suspect.interrogator_notes if suspect else null, default_interrogator_notes, category, fallback_lines)


## Convenience — resolve() + emit in one call. Does nothing if there's
## nothing to say (silenced or genuinely empty), rather than showing a blank
## dialogue box.
func speak(suspect: Suspect, category: String, fallback_lines: Array[String] = []) -> void:
	var lines: Array[String] = resolve(suspect, category, fallback_lines)
	if lines.is_empty():
		return
	SignalBus.dialogue_queued.emit(lines)


# --- Private methods ---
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

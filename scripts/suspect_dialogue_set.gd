## One line-set: either a suspect's own spoken lines, or the interrogator's
## inner-voice lines about that suspect — same shape, used for both (see
## Suspect.dialogue vs Suspect.interrogator_notes).
class_name SuspectDialogueSet
extends Resource

@export var entrance: Array[String] = []
@export var first_talk: Array[String] = []
@export var consecutive_talk: Array[String] = []
@export var threatened: Array[String] = []
@export var coerced: Array[String] = []
@export var guard_maxed: Array[String] = []
@export var rapport_maxed: Array[String] = []
@export var confession: Array[String] = []
@export var ejected: Array[String] = []
@export var nature_revealed: Array[String] = []

## Overflow slot for any category not yet promoted to a named field above —
## key must match a DialogueCategory constant. Lets you add new "etc."
## categories later without touching this script.
@export var extra: Dictionary = {}


func get_lines(category: String) -> Array[String]:
	match category:
		DialogueCategory.ENTRANCE: return entrance
		DialogueCategory.FIRST_TALK: return first_talk
		DialogueCategory.CONSECUTIVE_TALK: return consecutive_talk
		DialogueCategory.THREATENED: return threatened
		DialogueCategory.COERCED: return coerced
		DialogueCategory.GUARD_MAXED: return guard_maxed
		DialogueCategory.RAPPORT_MAXED: return rapport_maxed
		DialogueCategory.CONFESSION: return confession
		DialogueCategory.EJECTED: return ejected
		DialogueCategory.NATURE_REVEALED: return nature_revealed
		_: return extra.get(category, [])

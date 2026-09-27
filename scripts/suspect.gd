class_name Suspect
extends Resource

@export var suspect_name: String = ""
@export var crime_description: String = ""
@export var crime_tag: String = ""

@export var base_guard: float = 50.0
@export var nature: NatureData

## Pool this suspect can still yield via Talk. Drawn down at runtime.
@export var statement_pool: Array[Evidence] = []

## New — dialogue framework (see DialogueResolver).
@export var dialogue: SuspectDialogueSet
@export var interrogator_notes: SuspectDialogueSet
@export var special_case: SpecialCaseData
@export var assets: SuspectAssets

# --- Runtime state — only valid on a duplicated instance, see note below ---
var current_guard: float = 50.0
var resolve: float = 0.0
var nature_revealed: bool = false
var talks_used: int = 0
var available_statements: Array[Evidence] = []
var guard_maxed_triggered: bool = false
var rapport_maxed_triggered: bool = false

func start_interrogation() -> void:
	current_guard = base_guard
	resolve = 0.0
	nature_revealed = false
	talks_used = 0
	available_statements.clear()
	guard_maxed_triggered = false
	rapport_maxed_triggered = false

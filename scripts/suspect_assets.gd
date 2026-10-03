## Folder-based per-suspect visual asset overrides, keyed by the same
## DialogueCategory constants the dialogue system uses. Each folder should
## contain a zero-padded PNG sequence (frame_0001.png, frame_0002.png, ...)
## matching Part 6's existing footage-export convention.
class_name SuspectAssets
extends Resource

const SILENT := "__none__"

## Used for any category not explicitly listed in scenario_folders below.
@export var default_folder: String = ""

## Category (DialogueCategory constant) -> folder path under res://.
## Set a value to SuspectAssets.SILENT to explicitly opt a category out of
## even the default_folder fallback — distinct from just leaving it unset.
@export var scenario_folders: Dictionary = {}


func get_folder(category: String) -> String:
	return scenario_folders.get(category, "")

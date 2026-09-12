# SuspectManager Autoload
extends Node

# Ordered per-act suspect resource paths. Extend these arrays as you add
# suspects in Phase 2 — Act 2/3 arrays intentionally left empty for now.
var act_rosters: Dictionary = {
	1: [
		"res://resources/suspects/act1_marcus_webb.tres",
		"res://resources/suspects/act1_priya_shah.tres",
		"res://resources/suspects/act1_tomas_reyes.tres",
	],
	2: [],
	3: [],
}

var current_act: int = 1
var _queue: Array[Suspect] = []

func start_act(act_number: int) -> void:
	current_act = act_number
	_queue.clear()
	var paths: Array = act_rosters.get(act_number, [])
	for path in paths:
		var res: Suspect = load(path)
		_queue.append(res)

func has_next_suspect() -> bool:
	return not _queue.is_empty()

## Returns a fresh duplicated instance — never hand out the cached shared Resource,
## per the runtime-state note in suspect.gd.
func pull_next_suspect() -> Suspect:
	if _queue.is_empty():
		return null
	var template: Suspect = _queue.pop_front()
	var live: Suspect = template.duplicate(true)
	live.start_interrogation()
	return live

func act_complete() -> bool:
	return _queue.is_empty()

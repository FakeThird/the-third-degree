extends Node

# --- Public state ---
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


# --- Private state ---
var _queue: Array[Suspect] = []


# --- Public methods ---
func start_act(act_number: int) -> void:
	current_act = act_number
	_queue.clear()
	var paths: Array = act_rosters.get(act_number, [])
	for path in paths:
		var res: Suspect = load(path)
		_queue.append(res)


## Refills the queue for the SAME act — placeholder for repeating suspects
## across multiple days until real per-day content exists. Not a design
## decision, just what's available to test with right now.
func restart_current_act() -> void:
	start_act(current_act)


func has_next_suspect() -> bool:
	return not _queue.is_empty()


## Returns a fresh duplicated instance — never hand out the cached shared Resource.
func pull_next_suspect() -> Suspect:
	if _queue.is_empty():
		return null
	var template: Suspect = _queue.pop_front()
	var live: Suspect = template.duplicate(true)
	live.start_interrogation()
	return live


func act_complete() -> bool:
	return _queue.is_empty()

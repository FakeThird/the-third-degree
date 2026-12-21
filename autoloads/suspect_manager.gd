extends Node

# --- Public state ---
var day_rosters: Dictionary = {
	1: [
		"res://resources/suspects/d1_holt.tres",
		"res://resources/suspects/d1_fuentes.tres",
		"res://resources/suspects/d1_lou.tres",
		"res://resources/suspects/d1_okafor.tres",
		"res://resources/suspects/d1_petrov.tres",
	],
	2: [
		"res://resources/suspects/d2_dunmore.tres",
		"res://resources/suspects/d2_salas.tres",
		"res://resources/suspects/d2_voss.tres",
		"res://resources/suspects/d2_cho.tres",
		"res://resources/suspects/d2_reyes.tres",
	],
	3: [
		"res://resources/suspects/d3_dreyer.tres",
		"res://resources/suspects/d3_osei.tres",
		"res://resources/suspects/d3_pruitt.tres",
		"res://resources/suspects/d3_bauer.tres",
		"res://resources/suspects/d3_tate.tres",
	],
	4: [
		"res://resources/suspects/d4_voss.tres",
		"res://resources/suspects/d4_marsh.tres",
		"res://resources/suspects/d4_linden.tres",
		"res://resources/suspects/d4_nandy.tres",
		"res://resources/suspects/d4_whitfield.tres",
	],
	5: [
		"res://resources/suspects/d5_cross.tres",
		"res://resources/suspects/d5_kemp.tres",
		"res://resources/suspects/d5_qadir.tres",
		"res://resources/suspects/d5_lundgren.tres",
		"res://resources/suspects/d5_ortiz.tres",
	],
}
var current_act: int = 1


# --- Private state ---
var _queue: Array[Suspect] = []


# --- Public methods ---
## Kept for compatibility with existing call sites (ui_test.gd's _ready()
## still calls start_act(1) once at game start) — just forwards to the
## day-based loader using GameState's current day.
func start_act(_act_number: int) -> void:
	current_act = 1
	start_day(GameState.current_day)


func start_day(day_number: int) -> void:
	_queue.clear()
	var paths: Array[String] = []
	if day_rosters.has(day_number):
		paths = Array(day_rosters[day_number], TYPE_STRING, "", null)

	for path: String in paths:
		var res: Suspect = load(path)
		if res == null:
			push_warning("SuspectManager: could not load suspect file: %s" % path)
			continue
		_queue.append(res)


## Refills the queue for the CURRENT day — used both when retrying a missed
## quota and when genuinely advancing (ui_test.gd calls this right after
## GameState.start_new_day(), so GameState.current_day is already correct
## by the time this runs).
func restart_current_act() -> void:
	start_day(GameState.current_day)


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

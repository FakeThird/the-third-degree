extends Node

# --- Constants ---
const ENDING_PATHS: Array[String] = [
	"res://resources/endings/clean_hands.tres",
	"res://resources/endings/the_machine.tres",
	"res://resources/endings/removed.tres",
	"res://resources/endings/secret.tres",
]


# --- Private state ---
var _endings: Array[EndingData] = []


# --- Virtual methods ---
func _ready() -> void:
	for path in ENDING_PATHS:
		var data: EndingData = load(path)
		if data != null:
			_endings.append(data)
	_endings.sort_custom(func(a, b): return a.priority > b.priority)


# --- Public methods ---
func evaluate() -> EndingData:
	for ending in _endings:
		if _matches(ending):
			return ending
	return null


## Call this once the game actually decides it's over. Builds the ending's
## body text plus a stats readout, and pushes both through the same
## monologue pipeline used for daily open/close lines.
func trigger_ending() -> void:
	var ending: EndingData = evaluate()
	if ending == null:
		push_warning("EndingEvaluator: no ending matched — check EndingData thresholds cover every case.")
		return

	var lines: Array[String] = []
	lines.append_array(ending.body_lines)
	lines.append_array(_format_stats_lines())
	SignalBus.monologue_requested.emit(lines)


# --- Private methods ---
func _matches(ending: EndingData) -> bool:
	if ending.requires_secret_flag and not GameState.secret_ending_flag:
		return false
	if ending.min_coerced_confessions >= 0 and GameState.coerced_confessions < ending.min_coerced_confessions:
		return false
	if ending.max_coerced_confessions >= 0 and GameState.coerced_confessions > ending.max_coerced_confessions:
		return false
	if ending.min_quota_missed_days >= 0 and GameState.days_quota_missed < ending.min_quota_missed_days:
		return false
	if ending.max_quota_missed_days >= 0 and GameState.days_quota_missed > ending.max_quota_missed_days:
		return false
	return true


func _format_stats_lines() -> Array[String]:
	return [
		"Total confessions: %d" % GameState.total_confessions,
		"Coerced: %d" % GameState.coerced_confessions,
		"Days quota missed: %d" % GameState.days_quota_missed,
	]

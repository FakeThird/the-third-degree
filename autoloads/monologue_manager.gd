extends Node

# --- Constants ---
# Explicit paths (not a folder scan): folder scans break in exported builds,
# where resources are renamed inside the package.
const MONOLOGUE_PATHS: Array[String] = [
	"res://resources/monologues/day1.tres",
	"res://resources/monologues/day2.tres",
	"res://resources/monologues/day3.tres",
	"res://resources/monologues/day4.tres",
	"res://resources/monologues/day5.tres",
]


# --- Private state ---
var _by_act: Dictionary = {}       # act:int -> MonologueData
var _day_overrides: Dictionary = {} # day_number:int -> MonologueData


# --- Virtual methods ---
func _ready() -> void:
	_load_all()


# --- Public methods ---
func get_open_lines(day_number: int, act: int) -> Array[String]:
	var data: MonologueData = _day_overrides.get(day_number, _by_act.get(act))
	if data == null or data.open_lines.is_empty():
		var fallback: Array[String] = ["Day %d begins." % day_number]
		return fallback
	return data.open_lines


func get_close_lines(day_number: int, act: int) -> Array[String]:
	var data: MonologueData = _day_overrides.get(day_number, _by_act.get(act))
	if data == null or data.close_lines.is_empty():
		var fallback: Array[String] = ["Day %d ends." % day_number]
		return fallback
	return data.close_lines


# --- Private methods ---
func _load_all() -> void:
	for path in MONOLOGUE_PATHS:
		var data: MonologueData = load(path)
		if data == null:
			push_warning("MonologueManager: could not load %s" % path)
			continue
		if data.day_number >= 0:
			_day_overrides[data.day_number] = data
		else:
			_by_act[data.act] = data

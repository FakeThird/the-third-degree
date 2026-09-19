extends Node

# --- Constants ---
const MONOLOGUE_PATHS: Array[String] = [
	"res://resources/monologues/act1_generic.tres",
	"res://resources/monologues/act2_generic.tres",
	"res://resources/monologues/act3_generic.tres",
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
		return ["Day %d begins." % day_number]
	return data.open_lines


func get_close_lines(day_number: int, act: int) -> Array[String]:
	var data: MonologueData = _day_overrides.get(day_number, _by_act.get(act))
	if data == null or data.close_lines.is_empty():
		return ["Day %d ends." % day_number]
	return data.close_lines


# --- Private methods ---
func _load_all() -> void:
	for path in MONOLOGUE_PATHS:
		var data: MonologueData = load(path)
		if data == null:
			continue
		if data.day_number >= 0:
			_day_overrides[data.day_number] = data
		else:
			_by_act[data.act] = data

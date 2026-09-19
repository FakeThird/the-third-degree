class_name MonologueData
extends Resource

@export var act: int = 1
## -1 means "generic fallback for this act." Set to a real day number to
## override the act-generic lines for one specific day.
@export var day_number: int = -1

@export var open_lines: Array[String] = []
@export var close_lines: Array[String] = []

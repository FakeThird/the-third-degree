class_name EndingData
extends Resource

@export var id: String = ""
@export var title: String = ""
@export var body_lines: Array[String] = []

## Checked in descending order — give the Secret ending the highest number
## so it's evaluated before the others.
@export var priority: int = 0

@export var requires_secret_flag: bool = false

## -1 on any of these four means "no constraint" — leave unset to ignore it.
@export var min_coerced_confessions: int = -1
@export var max_coerced_confessions: int = -1
@export var min_quota_missed_days: int = -1
@export var max_quota_missed_days: int = -1

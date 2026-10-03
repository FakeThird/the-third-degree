extends Node

# --- Constants ---
const ACTION_COSTS := {
	"talk": 1,
	"question": 1,
	"lie": 1,
	"threaten": 2,
	"coerce": 2,
}


# --- Public state ---
var current_day: int = 1
var day_budget_max: int = 30
var day_budget_remaining: int = day_budget_max

## Confessions required to pass each day. Adjustable per day — add/change
## entries freely. Missing a day here falls back to 2.
var quota_by_day: Dictionary = {
	1: 2,
	2: 2,
	3: 2,
	4: 2,
	5: 1,
}
var confessions_today: int = 0

var total_confessions: int = 0
var coerced_confessions: int = 0
var days_quota_missed: int = 0
var day5_marquee_triggered: bool = false

var _quota_evaluated_today: bool = false


# --- Public methods ---
func spend_budget(action_name: String) -> bool:
	# Day 5: the clock is frozen — every action is "free," by design.
	if current_day == 5:
		return true

	var cost: int = ACTION_COSTS.get(action_name, 0)
	if cost > day_budget_remaining:
		return false
	day_budget_remaining -= cost
	if day_budget_remaining <= 0:
		evaluate_quota()
	return true


func register_confession(was_coerced: bool) -> void:
	confessions_today += 1
	total_confessions += 1
	if was_coerced:
		coerced_confessions += 1
	SignalBus.confession_reached.emit(was_coerced)


func quota_required() -> int:
	return quota_by_day.get(current_day, 2)


func evaluate_quota() -> void:
	if _quota_evaluated_today:
		return
	_quota_evaluated_today = true
	var met := confessions_today >= quota_required()
	if not met:
		days_quota_missed += 1
	SignalBus.day_ended.emit(met)


## Advances to a genuinely new day.
func start_new_day() -> void:
	current_day += 1
	day_budget_remaining = day_budget_max
	confessions_today = 0
	_quota_evaluated_today = false
	SignalBus.day_started.emit(current_day)


## Resets for a repeat of the SAME day — quota was missed. Day number does
## not change.
func reset_for_day_repeat() -> void:
	day_budget_remaining = day_budget_max
	confessions_today = 0
	_quota_evaluated_today = false

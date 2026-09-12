# GameState Autoload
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

# Quota keyed by act, not a standalone day formula — placeholder values, not final.
var quota_by_act: Dictionary = {
	1: 1,
	2: 2,
	3: 3,
}
var confessions_today: int = 0

# Silent tallies — feed the Part 1 ending thresholds later.
var total_confessions: int = 0
var coerced_confessions: int = 0
var days_quota_missed: int = 0


# --- Public methods ---
func spend_budget(action_name: String) -> bool:
	var cost: int = ACTION_COSTS.get(action_name, 0)
	if cost > day_budget_remaining:
		return false
	day_budget_remaining -= cost
	if day_budget_remaining <= 0:
		_evaluate_quota()
	return true


func register_confession(was_coerced: bool) -> void:
	confessions_today += 1
	total_confessions += 1
	if was_coerced:
		coerced_confessions += 1
	SignalBus.confession_reached.emit(was_coerced)


func quota_required() -> int:
	return quota_by_act.get(SuspectManager.current_act, 1)


func start_new_day() -> void:
	current_day += 1
	day_budget_remaining = day_budget_max
	confessions_today = 0
	SignalBus.day_started.emit(current_day)


# --- Private methods ---
func _evaluate_quota() -> void:
	var met := confessions_today >= quota_required()
	if not met:
		days_quota_missed += 1
	SignalBus.day_ended.emit(met)

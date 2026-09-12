extends Node

var current_day: int = 1
var day_budget_max: int = 12
var day_budget_remaining: int = day_budget_max

@export var quota_required: int = 3   # flat placeholder — escalation curve deferred, see note below
var confessions_today: int = 0

# Silent tallies — feed the Part 1 ending thresholds later.
var total_confessions: int = 0
var coerced_confessions: int = 0
var days_quota_missed: int = 0

const ACTION_COSTS := {
	"talk": 1,
	"question": 1,
	"lie": 1,
	"threaten": 2,
	"coerce": 2,
}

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

func _evaluate_quota() -> void:
	var met := confessions_today >= quota_required
	if not met:
		days_quota_missed += 1
	SignalBus.day_ended.emit(met)

func start_new_day() -> void:
	current_day += 1
	day_budget_remaining = day_budget_max
	confessions_today = 0
	# quota_required intentionally left flat for now
	SignalBus.day_started.emit(current_day)

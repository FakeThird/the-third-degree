extends Node

# --- Exported config ---
@export var resolve_gain_matched: float = 60.0
@export var resolve_gain_per_success: float = 45.0
@export var resolve_gain_bonus: float = 15.0


# --- Public state ---
var suspect: Suspect


# --- Public methods ---
func start_suspect(new_suspect: Suspect) -> void:
	suspect = new_suspect
	SignalBus.guard_changed.emit(suspect.current_guard)
	SignalBus.resolve_changed.emit(suspect.resolve)


func _talk() -> Dictionary:
	if not GameState.spend_budget("talk"):
		return {"success": false, "reason": "no_budget"}

	var is_first_talk: bool = suspect.talks_used == 0
	var chance: float = max(0.15, 0.70 - (suspect.talks_used * 0.20))
	suspect.talks_used += 1
	var hit := randf() < chance

	var result := {
		"success": hit, "nature_revealed": false, "statement": null,
		"is_first_talk": is_first_talk, "forced_confession": false,
	}

	if hit:
		if not suspect.nature_revealed and suspect.nature:
			suspect.nature_revealed = true
			result["nature_revealed"] = true
			SignalBus.nature_revealed.emit(suspect.nature)
		if not suspect.statement_pool.is_empty():
			var ev: Evidence = suspect.statement_pool.pop_front()
			suspect.available_statements.append(ev)
			result["statement"] = ev
			SignalBus.statement_revealed.emit(ev)

		if suspect.special_case and suspect.special_case.on_talk_success(suspect):
			suspect.resolve = 100.0
			SignalBus.resolve_changed.emit(suspect.resolve)
			result["forced_confession"] = true
			_check_confession(false)  # a designed narrative beat, not pressure-extracted

	SignalBus.action_performed.emit("talk", hit)
	return result


func question(statement: Evidence) -> Dictionary:
	if not statement in suspect.available_statements:
		return {"success": false, "reason": "no_statement"}
	if not GameState.spend_budget("question"):
		return {"success": false, "reason": "no_budget"}

	suspect.available_statements.erase(statement)

	if statement.is_matched:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_matched)
		SignalBus.resolve_changed.emit(suspect.resolve)
		_check_confession(false)
		SignalBus.action_performed.emit("question", true)
		return {"success": true, "chance": 100.0, "matched": true}

	var chance := _success_chance(false, statement)
	var hit := randf() * 100.0 < chance
	if hit:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_per_success)
		SignalBus.resolve_changed.emit(suspect.resolve)
		_check_confession(true)
	else:
		_push_guard_to_extreme()

	SignalBus.action_performed.emit("question", hit)
	return {"success": hit, "chance": chance, "matched": false}


func lie(statement: Evidence) -> Dictionary:
	if not statement in suspect.available_statements:
		return {"success": false, "reason": "no_statement"}
	if not GameState.spend_budget("lie"):
		return {"success": false, "reason": "no_budget"}

	var chance := _success_chance(false, statement)
	var hit := randf() * 100.0 < chance
	suspect.available_statements.erase(statement)

	if hit:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_per_success)
		SignalBus.resolve_changed.emit(suspect.resolve)
		_check_confession(true)
	else:
		_push_guard_to_extreme()

	SignalBus.action_performed.emit("lie", hit)
	return {"success": hit, "chance": chance}


func threaten() -> Dictionary:
	if not GameState.spend_budget("threaten"):
		return {"success": false, "reason": "no_budget"}

	var nature_mod: float = suspect.nature.threaten_guard_modifier if (suspect.nature_revealed and suspect.nature) else 0.0
	suspect.current_guard = clamp(suspect.current_guard + _guard_shift(nature_mod, false), 0.0, 100.0)
	SignalBus.guard_changed.emit(suspect.current_guard)

	var near_extreme: bool = suspect.current_guard <= 15.0
	var bonus_statement: Evidence = _maybe_bonus_statement(near_extreme)
	var bonus_resolve: bool = _maybe_bonus_resolve(near_extreme)
	var extremes: Dictionary = _check_guard_extremes()

	if suspect.current_guard <= 0.0:
		SignalBus.suspect_ejected.emit("shutdown")

	SignalBus.action_performed.emit("threaten", true)
	return {
		"success": true, "guard": suspect.current_guard,
		"bonus_statement": bonus_statement, "bonus_resolve": bonus_resolve,
		"guard_maxed": extremes["guard_maxed"], "rapport_maxed": extremes["rapport_maxed"],
	}


func coerce() -> Dictionary:
	if not GameState.spend_budget("coerce"):
		return {"success": false, "reason": "no_budget"}

	var nature_mod: float = suspect.nature.coerce_guard_modifier if (suspect.nature_revealed and suspect.nature) else 0.0
	suspect.current_guard = clamp(suspect.current_guard + _guard_shift(nature_mod, true), 0.0, 100.0)
	SignalBus.guard_changed.emit(suspect.current_guard)

	var near_extreme: bool = suspect.current_guard >= 85.0
	var bonus_statement: Evidence = _maybe_bonus_statement(near_extreme)
	var bonus_resolve: bool = _maybe_bonus_resolve(near_extreme)
	var extremes: Dictionary = _check_guard_extremes()

	SignalBus.action_performed.emit("coerce", true)
	return {
		"success": true, "guard": suspect.current_guard,
		"bonus_statement": bonus_statement, "bonus_resolve": bonus_resolve,
		"guard_maxed": extremes["guard_maxed"], "rapport_maxed": extremes["rapport_maxed"],
	}


func preview_success_chance(is_question: bool, statement: Evidence) -> float:
	return _success_chance(is_question, statement)


func flavor_text_for_chance(chance: float) -> String:
	if chance == 0.0:
		return "There is no chance of this succeeding."
	elif chance < 20.0:
		return "I don't believe this will work."
	elif chance < 40.0:
		return "There's a low-chance of this working."
	elif chance < 60.0:
		return "This could go either way."
	elif chance < 80.0:
		return "This has a good chance of working."
	else:
		return "This will be extremely effective."


# --- Private methods ---
func _guard_shift(nature_mod: float, positive: bool) -> float:
	var magnitude: float = randf_range(15.0, 25.0) + nature_mod
	return magnitude if positive else -magnitude


func _push_guard_to_extreme() -> void:
	var magnitude: float = randf_range(15.0, 25.0)
	if suspect.current_guard >= 50.0:
		suspect.current_guard = clamp(suspect.current_guard + magnitude, 0.0, 100.0)
	else:
		suspect.current_guard = clamp(suspect.current_guard - magnitude, 0.0, 100.0)
	SignalBus.guard_changed.emit(suspect.current_guard)
	_check_guard_extremes()
	if suspect.current_guard <= 0.0:
		SignalBus.suspect_ejected.emit("shutdown")


## Fires guard_maxed/rapport_maxed at most once per suspect (per
## start_interrogation()), regardless of which action pushed Guard there.
func _check_guard_extremes() -> Dictionary:
	var result := {"guard_maxed": false, "rapport_maxed": false}
	if suspect.current_guard <= 0.0 and not suspect.guard_maxed_triggered:
		suspect.guard_maxed_triggered = true
		result["guard_maxed"] = true
	elif suspect.current_guard >= 100.0 and not suspect.rapport_maxed_triggered:
		suspect.rapport_maxed_triggered = true
		result["rapport_maxed"] = true
	return result


func _maybe_bonus_statement(near_extreme: bool) -> Evidence:
	if near_extreme and randf() < 0.10 and not suspect.statement_pool.is_empty():
		var ev: Evidence = suspect.statement_pool.pop_front()
		suspect.available_statements.append(ev)
		SignalBus.statement_revealed.emit(ev)
		return ev
	return null


func _maybe_bonus_resolve(near_extreme: bool) -> bool:
	if near_extreme and randf() < 0.10:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_bonus)
		SignalBus.resolve_changed.emit(suspect.resolve)
		_check_confession(true)
		return true
	return false


func _success_chance(is_question: bool, statement: Evidence) -> float:
	if suspect.special_case:
		var overridden: float = suspect.special_case.override_success_chance(suspect, is_question)
		if overridden >= 0.0:
			return overridden

	var sweet_spot_bonus: float = 30.0 - abs(suspect.current_guard - 50.0) * 0.6
	var nature_mod: float = 0.0
	if suspect.nature_revealed and suspect.nature:
		nature_mod = suspect.nature.question_modifier if is_question else suspect.nature.lie_modifier
	var evidence_bonus: float = (25.0 if statement.is_matched else 0.0) if is_question else 0.0
	return clamp(20.0 + sweet_spot_bonus + nature_mod + evidence_bonus, 5.0, 95.0)


func _check_confession(was_coerced: bool) -> void:
	if suspect.resolve >= 100.0:
		GameState.register_confession(was_coerced)

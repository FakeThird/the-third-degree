extends Node

# --- Exported config ---
@export var resolve_gain_matched: float = 60.0
@export var resolve_gain_per_success: float = 45.0
@export var resolve_gain_bonus: float = 15.0

@export_group("Talk balance")
@export var talk_base_chance: float = 0.80
@export var talk_decay_per_use: float = 0.10
@export var talk_min_chance: float = 0.40
@export var talk_pity_after_fails: int = 2
@export var early_day_talk_bonus: Dictionary = {1: 0.15, 2: 0.08}
@export var matched_first_through_day: int = 2


# --- Public state ---
var suspect: Suspect
var _talk_fail_streak: int = 0


# --- Public methods ---
func start_suspect(new_suspect: Suspect) -> void:
	suspect = new_suspect
	_talk_fail_streak = 0
	if GameState.current_day <= matched_first_through_day:
		# Early days: matched evidence comes out of the pool before red herrings.
		suspect.statement_pool.sort_custom(func(a: Evidence, b: Evidence) -> bool:
			return a.is_matched and not b.is_matched)
	SignalBus.guard_changed.emit(suspect.current_guard)
	SignalBus.resolve_changed.emit(suspect.resolve)
	SignalBus.suspect_started.emit(suspect)


func _talk() -> Dictionary:
	# Nothing left to reveal: don't burn budget on a Talk that can't pay off.
	var nothing_left: bool = suspect.statement_pool.is_empty() \
		and (suspect.nature_revealed or suspect.nature == null) \
		and suspect.special_case == null
	if nothing_left:
		return {"success": false, "reason": "nothing_left"}

	if not GameState.spend_budget("talk"):
		return {"success": false, "reason": "no_budget"}

	var is_first_talk: bool = suspect.talks_used == 0
	var talk_mult: float = suspect.nature.talk_yield_multiplier if suspect.nature else 1.0
	var base: float = talk_base_chance - suspect.talks_used * talk_decay_per_use
	var chance: float = max(talk_min_chance, base * talk_mult)
	chance += early_day_talk_bonus.get(GameState.current_day, 0.0)
	chance = clamp(chance, 0.0, 0.95)
	suspect.talks_used += 1

	# Pity timer: a suspect can only stonewall so many times in a row.
	var hit: bool = _talk_fail_streak >= talk_pity_after_fails or randf() < chance
	_talk_fail_streak = 0 if hit else _talk_fail_streak + 1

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
			_check_confession(false)

	SignalBus.action_performed.emit("talk", hit)
	return result


## statement.evidence_tag == "no_evidence" is a synthetic, always-available
## statement (see StatementPicker) — not drawn from the pool, not erased.
func question(statement: Evidence) -> Dictionary:
	var is_no_evidence: bool = statement.evidence_tag == "no_evidence"

	if not is_no_evidence and not statement in suspect.available_statements:
		return {"success": false, "reason": "no_statement"}
	if not GameState.spend_budget("question"):
		return {"success": false, "reason": "no_budget"}

	if not is_no_evidence:
		suspect.available_statements.erase(statement)

	if statement.is_matched:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_matched)
		SignalBus.resolve_changed.emit(suspect.resolve)
		suspect.consecutive_fails = 0
		_check_confession(false)
		SignalBus.action_performed.emit("question", true)
		return {"success": true, "chance": 100.0, "matched": true}

	var chance := _success_chance(true, statement)
	var hit := randf() * 100.0 < chance
	if hit:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_per_success)
		SignalBus.resolve_changed.emit(suspect.resolve)
		suspect.consecutive_fails = 0
		_check_confession(not is_no_evidence == false)  # no_evidence confessions always count coerced
	else:
		suspect.consecutive_fails += 1
		_push_guard_to_extreme()

	SignalBus.action_performed.emit("question", hit)
	return {"success": hit, "chance": chance, "matched": false}


func lie(statement: Evidence) -> Dictionary:
	var is_no_evidence: bool = statement.evidence_tag == "no_evidence"

	if not is_no_evidence and not statement in suspect.available_statements:
		return {"success": false, "reason": "no_statement"}
	if not GameState.spend_budget("lie"):
		return {"success": false, "reason": "no_budget"}

	var chance := _success_chance(false, statement)
	var hit := randf() * 100.0 < chance
	if not is_no_evidence:
		suspect.available_statements.erase(statement)

	if hit:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_per_success)
		SignalBus.resolve_changed.emit(suspect.resolve)
		suspect.consecutive_fails = 0
		_check_confession(true)
	else:
		suspect.consecutive_fails += 1
		_push_guard_to_extreme()

	SignalBus.action_performed.emit("lie", hit)
	return {"success": hit, "chance": chance}


func threaten() -> Dictionary:
	if not GameState.spend_budget("threaten"):
		return {"success": false, "reason": "no_budget"}

	var nature_mod: float = suspect.nature.threaten_guard_modifier if (suspect.nature_revealed and suspect.nature) else 0.0
	var mult: float = suspect.nature.guard_shift_multiplier if (suspect.nature_revealed and suspect.nature) else 1.0
	suspect.current_guard = clamp(suspect.current_guard + _guard_shift(nature_mod, mult, false), 0.0, 100.0)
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
	var mult: float = suspect.nature.guard_shift_multiplier if (suspect.nature_revealed and suspect.nature) else 1.0
	suspect.current_guard = clamp(suspect.current_guard + _guard_shift(nature_mod, mult, true), 0.0, 100.0)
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
	if is_question and statement.is_matched:
		return 100.0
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
func _guard_shift(nature_mod: float, mult: float, positive: bool) -> float:
	var magnitude: float = (randf_range(15.0, 25.0) + nature_mod) * mult
	return magnitude if positive else -magnitude


func _push_guard_to_extreme() -> void:
	var magnitude: float = randf_range(10.0, 20.0)
	if suspect.nature_revealed and suspect.nature:
		magnitude *= suspect.nature.extreme_push_multiplier
	if suspect.current_guard >= 50.0:
		suspect.current_guard = clamp(suspect.current_guard + magnitude, 0.0, 100.0)
	else:
		suspect.current_guard = clamp(suspect.current_guard - magnitude, 0.0, 100.0)
	SignalBus.guard_changed.emit(suspect.current_guard)
	_check_guard_extremes()
	if suspect.current_guard <= 0.0:
		SignalBus.suspect_ejected.emit("shutdown")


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
	var rapport_bonus: float = 0.0

	if suspect.nature_revealed and suspect.nature:
		var n := suspect.nature
		if n.chaos_range > 0.0:
			nature_mod = randf_range(0.0, n.chaos_range)
		else:
			nature_mod = n.question_modifier if is_question else n.lie_modifier
			nature_mod -= n.fail_streak_penalty * suspect.consecutive_fails
		rapport_bonus = n.rapport_bonus_scale * (suspect.current_guard / 100.0) * 30.0

	var evidence_bonus: float = (25.0 if statement.is_matched else 0.0) if is_question else 0.0
	return clamp(20.0 + sweet_spot_bonus + nature_mod + rapport_bonus + evidence_bonus, 5.0, 95.0)


func _check_confession(was_coerced: bool) -> void:
	if suspect.resolve >= 100.0:
		GameState.register_confession(was_coerced)

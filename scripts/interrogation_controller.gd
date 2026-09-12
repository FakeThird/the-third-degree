class_name InterrogationController
extends Node

# --- Exported config ---
@export var suspect: Suspect

## Resolve gain when a Question matches the suspect's real evidence tag — deterministic, no roll.
@export var resolve_gain_matched: float = 60.0

## Resolve gain when a Lie, or a mismatched Question, succeeds via the chance formula.
@export var resolve_gain_per_success: float = 45.0

## Small resolve gain Threaten/Coerce can land as a bonus when pushing Guard near an extreme.
@export var resolve_gain_bonus: float = 15.0


# --- Public methods ---
## Note: named with a leading underscore by convention, but called externally
## (ActionPanel, test harness) — functionally public despite the name.
func _talk() -> Dictionary:
	if not GameState.spend_budget("talk"):
		return {"success": false, "reason": "no_budget"}

	var chance: float = max(0.15, 0.70 - (suspect.talks_used * 0.20))
	suspect.talks_used += 1
	var hit := randf() < chance

	var result := {"success": hit, "nature_revealed": false, "statement": null}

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

	SignalBus.action_performed.emit("talk", hit)
	return result


func question(statement: Evidence) -> Dictionary:
	if not statement in suspect.available_statements:
		return {"success": false, "reason": "no_statement"}
	if not GameState.spend_budget("question"):
		return {"success": false, "reason": "no_budget"}

	suspect.available_statements.erase(statement)

	if statement.is_matched:
		# Matched: deterministic, high gain, never coerced.
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_matched)
		SignalBus.resolve_changed.emit(suspect.resolve)
		_check_confession(false)
		SignalBus.action_performed.emit("question", true)
		return {"success": true, "chance": 100.0, "matched": true}

	# Mismatched: chance-based, mirrors Lie's mechanics (uses lie_modifier, not question_modifier).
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

	if suspect.current_guard <= 0.0:
		SignalBus.suspect_ejected.emit("shutdown")

	SignalBus.action_performed.emit("threaten", true)
	return {"success": true, "guard": suspect.current_guard, "bonus_statement": bonus_statement, "bonus_resolve": bonus_resolve}


func coerce() -> Dictionary:
	if not GameState.spend_budget("coerce"):
		return {"success": false, "reason": "no_budget"}

	var nature_mod: float = suspect.nature.coerce_guard_modifier if (suspect.nature_revealed and suspect.nature) else 0.0
	suspect.current_guard = clamp(suspect.current_guard + _guard_shift(nature_mod, true), 0.0, 100.0)
	SignalBus.guard_changed.emit(suspect.current_guard)

	var near_extreme: bool = suspect.current_guard >= 85.0
	var bonus_statement: Evidence = _maybe_bonus_statement(near_extreme)
	var bonus_resolve: bool = _maybe_bonus_resolve(near_extreme)

	SignalBus.action_performed.emit("coerce", true)
	return {"success": true, "guard": suspect.current_guard, "bonus_statement": bonus_statement, "bonus_resolve": bonus_resolve}


## Public preview — same math as the internal check, but read-only: no budget
## spent, no statement consumed, no state mutated. This is what "shown before
## you commit" (Part 2) actually calls.
func preview_success_chance(is_question: bool, statement: Evidence) -> float:
	return _success_chance(is_question, statement)


## Placeholder flavor lines — thresholds and wording are a first draft only,
## not specified anywhere in the design doc. Revisit properly in Phase 4.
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


## Failed Lie / mismatched Question no longer costs Resolve — instead it pushes Guard
## further toward whichever extreme it's already leaning (amplifies current lean).
func _push_guard_to_extreme() -> void:
	var magnitude: float = randf_range(15.0, 25.0)
	if suspect.current_guard >= 50.0:
		suspect.current_guard = clamp(suspect.current_guard + magnitude, 0.0, 100.0)
	else:
		suspect.current_guard = clamp(suspect.current_guard - magnitude, 0.0, 100.0)
	SignalBus.guard_changed.emit(suspect.current_guard)
	if suspect.current_guard <= 0.0:
		SignalBus.suspect_ejected.emit("shutdown")


func _maybe_bonus_statement(near_extreme: bool) -> Evidence:
	if near_extreme and randf() < 0.10 and not suspect.statement_pool.is_empty():
		var ev: Evidence = suspect.statement_pool.pop_front()
		suspect.available_statements.append(ev)
		SignalBus.statement_revealed.emit(ev)
		return ev
	return null


## Threaten/Coerce landing near an extreme also get an independent chance to
## nudge Resolve directly. Treated as a coerced gain since it comes from
## pressure, not evidence — not explicit in the design doc.
func _maybe_bonus_resolve(near_extreme: bool) -> bool:
	if near_extreme and randf() < 0.10:
		suspect.resolve = min(100.0, suspect.resolve + resolve_gain_bonus)
		SignalBus.resolve_changed.emit(suspect.resolve)
		_check_confession(true)
		return true
	return false


func _success_chance(is_question: bool, statement: Evidence) -> float:
	var sweet_spot_bonus: float = 30.0 - abs(suspect.current_guard - 50.0) * 0.6
	var nature_mod: float = 0.0
	if suspect.nature_revealed and suspect.nature:
		nature_mod = suspect.nature.question_modifier if is_question else suspect.nature.lie_modifier
	var evidence_bonus: float = (25.0 if statement.is_matched else 0.0) if is_question else 0.0
	return clamp(20.0 + sweet_spot_bonus + nature_mod + evidence_bonus, 5.0, 95.0)


func _check_confession(was_coerced: bool) -> void:
	if suspect.resolve >= 100.0:
		GameState.register_confession(was_coerced)

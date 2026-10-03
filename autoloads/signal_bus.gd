# SignalBus Autoload
extends Node

# --- Signals ---
signal action_performed(action_name: String, success: bool)
signal resolve_changed(new_value: float)
signal guard_changed(new_value: float)
signal statement_revealed(statement: Evidence)
signal nature_revealed(nature: NatureData)
signal suspect_ejected(reason: String)
signal confession_reached(was_coerced: bool)
signal day_started(day_number: int)
signal day_ended(quota_met: bool)

signal dialogue_queued(lines: Array[String])
signal dialogue_box_opened
signal dialogue_box_closed

signal review_opened(statements: Array[Evidence])
signal statement_selected(statement: Evidence)

signal profile_opened
signal profile_closed

signal palette_tween_requested(dark_color: Color, light_color: Color, duration: float)
signal dither_strength_tween_requested(new_strength: float, duration: float)

signal monologue_requested(lines: Array[String])
signal monologue_opened
signal monologue_closed
signal monologue_finished

signal suspect_started(suspect: Suspect)
signal blackout_requested
signal blackout_finished
signal day5_corruption_triggered

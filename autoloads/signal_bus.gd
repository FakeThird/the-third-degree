# SignalBus Autoload
extends Node

signal action_performed(action_name: String, success: bool)
signal resolve_changed(new_value: float)
signal guard_changed(new_value: float)
signal statement_revealed(statement: Evidence)
signal nature_revealed(nature: NatureData)
signal suspect_ejected(reason: String)
signal confession_reached(was_coerced: bool)
signal day_started(day_number: int)
signal day_ended(quota_met: bool)

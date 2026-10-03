class_name NatureData
extends Resource

@export var nature_name: String = ""
@export var display_name: String = ""
@export var description: String = ""

@export var question_modifier: float = 0.0
@export var lie_modifier: float = 0.0
@export var threaten_guard_modifier: float = 0.0
@export var coerce_guard_modifier: float = 0.0

## Stoic: <1.0 shrinks how much Threaten/Coerce move Guard at all.
@export var guard_shift_multiplier: float = 1.0

## Cautious: scales an extra success bonus by how high current Guard is
## (0 at Guard 0, full bonus at Guard 100).
@export var rapport_bonus_scale: float = 0.0

## Aggressive: amplifies the guard-swing penalty on a failed Question/Lie.
@export var extreme_push_multiplier: float = 1.0

## Aggressive: each consecutive failed Question/Lie subtracts this much
## more from success chance — failures snowball.
@export var fail_streak_penalty: float = 0.0

## Crazy: if > 0, ignores question/lie_modifier entirely and instead adds
## a fresh random value between 0 and this, every single check.
@export var chaos_range: float = 0.0

## Patient: multiplies Talk's base success chance. <1.0 = harder to get
## anything out of them via Talk specifically.
@export var talk_yield_multiplier: float = 1.0

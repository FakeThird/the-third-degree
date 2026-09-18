class_name NatureData
extends Resource

@export var nature_name: String = ""
@export var description: String = ""
@export var display_name: String = ""

## Applied to Question/Lie success chance once the nature is revealed via Talk.
@export var question_modifier: float = 0.0
@export var lie_modifier: float = 0.0

## Applied to how far Threaten/Coerce swing the Guard bar for this suspect.
@export var threaten_guard_modifier: float = 0.0
@export var coerce_guard_modifier: float = 0.0

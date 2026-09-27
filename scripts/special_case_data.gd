## Base hook class for suspect-specific behavior overrides. Most suspects
## leave Suspect.special_case null and none of this runs. For a suspect that
## needs genuinely different behavior (not just different text), create a
## small script extending this one and override only the hook(s) you need —
## everything else keeps the normal InterrogationController math.
class_name SpecialCaseData
extends Resource

## Called after a successful Talk. Return true to force an immediate
## confession, skipping the normal Resolve math for this suspect entirely.
func on_talk_success(suspect: Suspect) -> bool:
	return false


## Called before the normal Question/Lie success-chance formula runs.
## Return -1.0 to let the normal formula proceed unmodified, or 0-100 to
## force that exact chance instead.
func override_success_chance(suspect: Suspect, is_question: bool) -> float:
	return -1.0

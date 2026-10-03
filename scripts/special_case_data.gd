class_name SpecialCaseData
extends Resource

## Called after a successful Talk. Return true to force an immediate
## confession, skipping normal Resolve math entirely.
func on_talk_success(suspect: Suspect) -> bool:
	return false


## Called before the normal Question/Lie success-chance formula runs.
## Return -1.0 to let the normal formula proceed, or 0-100 to force that
## exact chance instead.
func override_success_chance(suspect: Suspect, is_question: bool) -> float:
	return -1.0


## Called the moment this suspect confesses. Return a Texture2D to swap the
## portrait to something specific (e.g. a suspect who turns violent after
## confessing), or null for no override.
func on_confession_portrait() -> Texture2D:
	return null

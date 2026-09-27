class_name SuspectPortrait
extends TextureRect

## Does nothing if the suspect has no assets configured, or the requested
## category/default resolves to null — exactly "if there's no asset, do
## nothing," per current scope.
func show_for(suspect: Suspect, category: String = "") -> void:
	if suspect == null or suspect.assets == null:
		return
	var tex: Texture2D = suspect.assets.get_asset(category)
	if tex == null:
		return
	texture = tex

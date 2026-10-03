extends Node

# --- Private state ---
var _frame_cache: Dictionary = {}  # folder_path:String -> Array[Texture2D]


# --- Public methods ---
## Resolves a suspect + category down to a ready-to-play frame list.
## Returns [] whenever there's genuinely nothing to show — no suspect, no
## assets set, category explicitly silenced, or the folder is empty/missing.
func resolve_frames(suspect: Suspect, category: String) -> Array[Texture2D]:
	if suspect == null or suspect.assets == null:
		return []

	var folder: String = suspect.assets.get_folder(category)
	if folder == SuspectAssets.SILENT:
		return []
	if folder.is_empty():
		folder = suspect.assets.default_folder
	if folder.is_empty():
		return []

	return _load_frames(folder)


## Call if assets are hot-reloaded/replaced during a dev session — normal
## play never needs this, since folder contents are fixed per run.
func clear_cache() -> void:
	_frame_cache.clear()


# --- Private methods ---
func _load_frames(folder_path: String) -> Array[Texture2D]:
	if _frame_cache.has(folder_path):
		return _frame_cache[folder_path]

	var frames: Array[Texture2D] = []
	var dir := DirAccess.open(folder_path)
	if dir == null:
		_frame_cache[folder_path] = frames
		return frames

	var filenames: Array[String] = []
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and (file_name.ends_with(".png") or file_name.ends_with(".webp")):
			filenames.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()

	filenames.sort()  # relies on zero-padded filenames for correct frame order

	for fname in filenames:
		var tex: Texture2D = load(folder_path.path_join(fname))
		if tex != null:
			frames.append(tex)

	_frame_cache[folder_path] = frames
	return frames

extends TextureRect

@export var source_viewport_path: NodePath

func _ready() -> void:
	var viewport: SubViewport = get_node(source_viewport_path)
	texture = viewport.get_texture()

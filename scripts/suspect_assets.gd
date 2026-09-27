## Placeholder for the future hand-footage pipeline (Part 6/7 — blocked on
## unfilmed assets). Texture2D stands in for whatever the real asset type
## ends up being (likely SpriteFrames for the PNG-sequence AnimatedSprite2D
## pipeline once filming exists). Swap the type then; the resolution
## pattern below won't need to change.
class_name SuspectAssets
extends Resource

@export var default_asset: Texture2D

## Category (matches DialogueCategory constants) -> Texture2D. Lets a
## specific moment (e.g. guard_maxed) swap to a different asset than the
## suspect's default.
@export var scenario_assets: Dictionary = {}


func get_asset(category: String = "") -> Texture2D:
	if scenario_assets.has(category):
		return scenario_assets[category]
	return default_asset

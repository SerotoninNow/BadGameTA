extends TileMapLayer
## a layer with dangerous tiles (like ravines). hidden and without collisions when hazards are disabled.

func _ready() -> void:
	enabled = Const.HAZARDS_ENABLED

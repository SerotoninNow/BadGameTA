extends TileMapLayer
## A layer with dangerous tiles (like ravines). Hidden and without collisions when hazards are disabled.

func _ready() -> void:
	enabled = Const.HAZARDS_ENABLED

class_name TileDoor
extends TileMapLayer
## A door made of a single tile, that swaps between its open and closed version.
## Tiles are found by their "label" custom data.

signal opened ## Emitted when the door opens. Connect a sound here.
signal closed ## Emitted when the door closes. Connect a sound here.

@export var open_tile := "Brown door open"
@export var closed_tile := "Brown door closed"
@export var cell := Vector2i.ZERO ## The bottom-left cell of the closed door.
@export var starts_open := false
@export var auto_close_delay := 0.0 ## If greater than 0, a door that starts open closes after this many seconds.

var is_open := false

func _ready() -> void:
	is_open = starts_open
	_draw_door()
	if starts_open and auto_close_delay > 0.0:
		if SceneManager._loading_in_progress:
			await SceneManager.load_complete # Wait for the screen to fade in.
		await get_tree().create_timer(auto_close_delay, false).timeout
		close()

func open() -> void:
	if not is_open:
		is_open = true
		_draw_door()
		opened.emit()

func close() -> void:
	if is_open:
		is_open = false
		_draw_door()
		closed.emit()

func _draw_door() -> void:
	clear()
	var label := open_tile if is_open else closed_tile
	for i in tile_set.get_source_count():
		var source_id := tile_set.get_source_id(i)
		var source := tile_set.get_source(source_id) as TileSetAtlasSource
		for j in source.get_tiles_count():
			var coords := source.get_tile_id(j)
			if source.get_tile_data(coords, 0).get_custom_data("label") == label:
				# The open door is one row taller, as it swings into the room.
				set_cell(cell + Vector2i(0, 1 if is_open else 0), source_id, coords)
				return
	push_warning("%s: no tile labeled '%s'." % [get_path(), label])

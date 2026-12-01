extends Marker2D
## manage player instantiation in a level.

@export var player_scene: PackedScene ## reference to the player scene.
@export_range(1, 4) var player_id := 1 ## the player id.

@onready var parent = get_parent()

func _ready() -> void:
	_instantiate_player.call_deferred()

func _instantiate_player():
	var player: PlayerEntity = player_scene.instantiate() as PlayerEntity
	if player:
		player.player_id = player_id
		player.global_position = global_position
		parent.add_child.call_deferred(player)
		Globals.player_added_to_scene.emit(player)
	queue_free()

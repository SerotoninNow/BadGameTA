@tool
extends Area2D
class_name InteractionArea
## adds a pre-configured area2d, ready to be set as an interaction_area in a stateinteract.

func _init() -> void:
  monitorable = false
  monitoring = true
  collision_layer = 0
  collision_mask = 8
  z_index = -1

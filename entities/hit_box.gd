@tool
## the hitbox is an area2d that can be used to detect collisions with hurtboxes and apply damage to the entities that own them.
class_name HitBox
extends Area2D

@export var hp_change: int = 0 ## set to change the hp of the entities the hitbox collides with. a positive value will increase the hp, a negative value will decrease it.

func _init() -> void:
  monitorable = true
  monitoring = false
  collision_mask = 0
  z_index = -1

extends CanvasLayer
class_name HpBar

@export_category("Texture")
@export var texture_under: TextureRect ## the texture to show under the main bar.
@export var texture_progress: TextureRect ## the texture to use to represent the hp value.

var value := 0: ## the current value of the bar.
	set(new_value):
		value = new_value
		texture_progress.size.x = gap * new_value
		texture_progress.visible = value > 0
var max_value := 0: ## the max value of the bar.
	set(new_value):
		max_value = new_value
		texture_under.size.x = gap * new_value

@onready var gap = texture_progress.size.x / 2

##used to initialize the hp bar.
func init_hud(health_controller: HealthController):
	await self.ready
	max_value = health_controller.max_hp
	value = health_controller.hp
	health_controller.hp_changed.connect(_on_hp_changed)

func _on_hp_changed(hp):
	value = hp

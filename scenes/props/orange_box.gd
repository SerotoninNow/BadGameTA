extends StaticBody2D
## Placeholder to try interactions out: shows a message when the player interacts with it.

@onready var label: Label = $Label

var _tween: Tween

func _ready() -> void:
	$Interactable.interacted.connect(_on_interacted)

func _on_interacted(_entity: CharacterEntity) -> void:
	print("Interacted with ", name)
	if _tween:
		_tween.kill()
	label.show()
	_tween = create_tween()
	_tween.tween_interval(1.5)
	_tween.tween_callback(label.hide)

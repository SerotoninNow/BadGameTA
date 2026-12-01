extends Node
## Decides when a pop-up should appear: each press of a watched button has a chance to trigger one.
## There is no pop-up yet. To show it, connect to the [signal triggered] signal:
## [codeblock]
## PopupTrigger.triggered.connect(func(_button): show_my_popup())
## [/codeblock]

signal triggered(button: BaseButton) ## Emitted when a pop-up should appear.

const CHANCE := 1.0 / 6.0

## Makes every press of this button roll for a pop-up.
func watch(button: BaseButton) -> void:
	var on_pressed := _roll.bind(button)
	if not button.pressed.is_connected(on_pressed):
		button.pressed.connect(on_pressed)

func _roll(button: BaseButton) -> void:
	if randf() < CHANCE:
		print_debug("Pop-up triggered by ", button.name)
		triggered.emit(button)

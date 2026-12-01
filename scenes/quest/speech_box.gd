extends CanvasLayer
## a line of speech at the bottom of the screen. click anywhere to continue.

signal _clicked

## shows the lines one at a time. the caller pauses the game.
func say(speaker: String, lines: Array) -> void:
	%Speaker.text = speaker
	show()
	for line in lines:
		%Line.text = line
		await _clicked
	hide()

func _ready() -> void:
	hide()
	%Screen.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_clicked.emit())

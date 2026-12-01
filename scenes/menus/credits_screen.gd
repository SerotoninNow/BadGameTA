extends CanvasLayer
## shows the credits. closes with the close button or escape.

signal closed

const CREDITS := [
	["Art", [
		["Character Templates Pack", "ErisEsra()", "https://erisesra.itch.io/character-templates-pack"],
		["Pixel Interior - Living Room & Kitchen", "bitglow", "https://bitglow.itch.io/pixelinterior-livingroomkitchen"],
		["Free Billboards and Advertising Pixel Art", "CraftPix.net", "https://craftpix.net/freebies/free-billboards-and-advertising-pixel-art/"],
	]],
	["Fonts", [
		["W95FA", "MadeByArne", "https://www.dafont.com/madebyarne.d9142"],
		["Liberation Serif", "Red Hat and Google", "https://github.com/liberationfonts/liberation-fonts"],
	]],
	["Code", [
		["Godot Engine", "Juan Linietsky, Ariel Manzur and contributors", "https://godotengine.org/license"],
		["Godot 2D Top-Down Template", "Stefano Mercadante", "https://github.com/stesproject/godot-2d-topdown-template"],
		["Dialogue Manager", "Nathan Hoad and contributors", "https://github.com/nathanhoad/godot_dialogue_manager"],
		["Godot 4 Game Template", "Peter DV (baconandgames)", "https://github.com/baconandgames/godot4-game-template"],
		["TileBitTools", "dandeliondino", ""],
	]],
]

@onready var text: RichTextLabel = %Text
@onready var close_button: Button = %Close

func _ready() -> void:
	text.text = _get_text()
	text.meta_clicked.connect(func(url): OS.shell_open(str(url)))
	close_button.pressed.connect(close)
	close_button.grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	closed.emit()
	queue_free()

func _get_text() -> String:
	var lines: Array[String] = []
	for section in CREDITS:
		lines.append("[center][color=#85654f]- %s -[/color][/center]" % section[0])
		for entry in section[1]:
			var author: String = entry[1]
			if not entry[2].is_empty():
				author = "[url=%s]%s[/url]" % [entry[2], author]
			lines.append("[center]%s[/center]" % entry[0])
			lines.append("[center][color=#8a3a2a]by %s[/color][/center]" % author)
			lines.append("")
	return "\n".join(lines).strip_edges()

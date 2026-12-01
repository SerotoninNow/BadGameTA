extends CanvasLayer
## grandma's letter with the recipe. done steps are crossed out.
## a small box in the top left corner opens it again.

signal closed

const STEPS := [
	"Preheat the oven",
	"Get the ingredients from the fridge",
	"Put them on the counter",
	"Pie crust: flour, butter, sugar, water",
	"Filling: pick a can",
	"Top crust: flour, butter, sugar, water",
	"Put the pie in the oven",
	"Take it out when it's done",
	"Bring it to Grandma",
]

var done := 0 ## how many steps are done.
var can_open := true
var _icon: AssetBox
var _was_paused := false

func _ready() -> void:
	_icon = AssetBox.create("recipe_icon", "Recipe", Rect2(4, 4, 52, 32))
	_icon.mouse_filter = Control.MOUSE_FILTER_STOP
	_icon.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and can_open:
			open())
	add_child(_icon)
	move_child(_icon, 0)
	%Close.pressed.connect(close)
	%Paper.hide()
	_icon.hide()

func open() -> void:
	var lines := PackedStringArray()
	for i in STEPS.size():
		var line := "%d. %s" % [i + 1, STEPS[i]]
		lines.append("[s]%s[/s]" % line if i < done else line)
	%Steps.text = "\n".join(lines)
	_was_paused = get_tree().paused
	get_tree().paused = true
	%Paper.show()

func close() -> void:
	%Paper.hide()
	_icon.show()
	get_tree().paused = _was_paused
	closed.emit()

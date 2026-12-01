extends CanvasLayer
## a box in the middle of the screen asking to confirm an action. yes and no swap places randomly.
## available everywhere as confirmbox:
## [codeblock]
## if await confirmbox.ask("open the fridge?"):
##     open_fridge()
## [/codeblock]

signal answered(yes: bool)

@onready var label: Label = %Label
@onready var buttons: HBoxContainer = %Buttons
@onready var yes_button: Button = %Yes
@onready var no_button: Button = %No

var _was_paused := false

func _ready() -> void:
	hide()
	yes_button.pressed.connect(_answer.bind(true))
	no_button.pressed.connect(_answer.bind(false))
	PopupTrigger.watch(yes_button)
	PopupTrigger.watch(no_button)

## shows the box and waits for an answer. returns true for yes.
## the game is paused meanwhile. if the box is already open, waits for its turn.
func ask(text: String) -> bool:
	while visible:
		await answered
	label.text = text
	buttons.move_child(yes_button, randi() % 2)
	_was_paused = get_tree().paused
	get_tree().paused = true
	show()
	return await answered

func _answer(yes: bool) -> void:
	if not visible:
		return
	hide()
	get_tree().paused = _was_paused
	answered.emit(yes)

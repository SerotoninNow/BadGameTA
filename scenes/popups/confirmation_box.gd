extends CanvasLayer
## A box in the middle of the screen asking to confirm an action. Yes and No swap places randomly.
## Available everywhere as ConfirmBox:
## [codeblock]
## if await ConfirmBox.ask("Open the fridge?"):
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

## Shows the box and waits for an answer. Returns true for yes.
## The game is paused meanwhile. If the box is already open, waits for its turn.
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

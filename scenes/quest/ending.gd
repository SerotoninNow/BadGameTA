extends CanvasLayer
## fades to black and shows the outcome of the game in yellow. a slowly growing x closes the game,
## and "try again" starts it over.

## the text of each outcome, by filling.
const OUTCOMES := {
	"cherry": "You accidentally used cherries with pits, and your grandmother choked :(",
	"chili": "Why would you fill a pie with hot chilis?! Your grandmother burned to a crisp :(",
	"cheery": "Your grandmother was put into a festive mood, began a jolly dance, and broke her hip :(",
}
const FADE_TIME := 3.0
const TEXT_TIME := 2.5
const X_START := 6.0 ## size of the x when it appears, in pixels.
const X_END := 160.0 ## size it stops growing at.
const X_SPEED := 3.0 ## pixels it grows by each second.

var _x_size := X_START

@onready var black: ColorRect = %Black
@onready var label: Label = %Text
@onready var close_button: Control = %Close
@onready var try_again: Button = %TryAgain

func _ready() -> void:
	set_process(false)
	black.modulate.a = 0.0
	label.modulate.a = 0.0
	close_button.hide()
	try_again.hide()
	try_again.pressed.connect(_try_again)
	close_button.draw.connect(_draw_x)
	close_button.gui_input.connect(_on_close_input)

## keyboard and gamepad can't reach what's behind.
func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()

func play(filling: String) -> void:
	label.text = OUTCOMES.get(filling, "")
	var tween := create_tween()
	tween.tween_property(black, "modulate:a", 1.0, FADE_TIME)
	tween.tween_interval(1.0)
	tween.tween_property(label, "modulate:a", 1.0, TEXT_TIME)
	await tween.finished
	_resize_x()
	close_button.show()
	try_again.show()
	set_process(true)

func _process(delta: float) -> void:
	_x_size = minf(_x_size + X_SPEED * delta, X_END)
	_resize_x()

func _resize_x() -> void:
	close_button.size = Vector2.ONE * floorf(_x_size)
	close_button.position = Vector2(get_viewport().get_visible_rect().size.x - close_button.size.x - 4, 4)
	close_button.queue_redraw()

func _draw_x() -> void:
	var end := close_button.size.x
	var thickness := maxf(1.0, end / 8.0)
	var inset := thickness / 2.0
	var color := Color(0.6, 0.6, 0.6)
	close_button.draw_line(Vector2(inset, inset), Vector2(end - inset, end - inset), color, thickness)
	close_button.draw_line(Vector2(end - inset, inset), Vector2(inset, end - inset), color, thickness)

## starts over in the kitchen, as with a new game.
func _try_again() -> void:
	try_again.disabled = true
	set_process(false)
	get_tree().paused = false
	DataManager.reset_file_data()
	var level: Node = Globals.get_current_level()
	SceneManager.swap_scenes(level.scene_file_path, get_tree().root, level, Const.TRANSITION.FADE_TO_WHITE)

func _on_close_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_tree().quit()

extends Control
## a single ad, at a random position. after a countdown, an x to close it appears in a random corner.
## once the x is there, clicking the ad instead counts as a miss.

signal closed
signal missed

const COUNTDOWN := 5 ## seconds to wait before the ad can be closed.

@onready var window: Control = %Window
@onready var title_bar: Control = %TitleBar
@onready var ad: TextureRect = %Ad
@onready var counter: Control = %Counter
@onready var counter_label: Label = %CounterLabel
@onready var close_button: TextureButton = %Close

var _time_left := float(COUNTDOWN)

func _ready() -> void:
	counter_label.text = str(COUNTDOWN)
	close_button.hide()
	close_button.pressed.connect(close)
	ad.gui_input.connect(_on_ad_input)

## shows an image, enlarged by the given amount.
func show_ad(image: Texture2D, title: String, enlarge: int) -> void:
	ad.texture = image
	ad.custom_minimum_size = image.get_size() * enlarge
	title_bar.title = title
	window.reset_size()
	var free_space := (get_viewport_rect().size - window.size).max(Vector2.ZERO)
	window.position = (free_space * Vector2(randf(), randf())).floor()

func close() -> void:
	if not is_queued_for_deletion():
		queue_free()
		closed.emit()

func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	counter_label.text = str(ceili(_time_left))
	if _time_left <= 0.0:
		_show_close_button()

## shows the x in a random corner of the ad.
func _show_close_button() -> void:
	counter.hide()
	var corner := Vector2(randi() % 2, randi() % 2)
	close_button.position = (ad.size - close_button.size) * corner
	close_button.show()

func _on_ad_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if close_button.visible:
			missed.emit()

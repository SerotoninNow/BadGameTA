class_name Draggable
extends AssetBox
## something that can be dragged with the left mouse button. it moves back if it isn't accepted where it's dropped.

signal dropped(item: Draggable, point: Vector2)

var draggable := true
var home := Vector2.ZERO
var _dragging := false
var _grab := Vector2.ZERO ## where it was grabbed.

static func create_item(asset_id: String, placeholder_text: String, rect: Rect2) -> Draggable:
	var item := Draggable.new()
	item.position = rect.position
	item.size = rect.size
	item.home = rect.position
	item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	item.set_asset(asset_id, placeholder_text)
	return item

func go_home() -> void:
	z_index = 0
	position = home

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and draggable:
			_dragging = true
			_grab = event.global_position - position
			z_index = 10
		elif not event.pressed and _dragging:
			_dragging = false
			dropped.emit(self, position + size / 2.0)
	elif event is InputEventMouseMotion and _dragging:
		position = (event.global_position - _grab).clamp(Vector2.ZERO, get_viewport_rect().size - size)

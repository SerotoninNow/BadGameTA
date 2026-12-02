class_name AssetBox
extends Control
## shows res://scenes/quest/assets/<id>.png, or a white box with text as long as that image is missing.

const FOLDER := "res://scenes/quest/assets/"
const FONT := preload("res://ui/fonts/w95fa.woff2")

var text := "" ## shown in the white box.
var id := "" ## the name of the image, without extension.

## creates a box in the given rectangle.
static func create(asset_id: String, placeholder_text: String, rect: Rect2) -> AssetBox:
	var box := AssetBox.new()
	box.position = rect.position
	box.size = rect.size
	box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_asset(asset_id, placeholder_text)
	return box

## changes what is shown.
func set_asset(asset_id: String, placeholder_text: String) -> void:
	id = asset_id
	text = placeholder_text
	for child in get_children():
		child.queue_free()
	var path := FOLDER + id + ".png"
	if ResourceLoader.exists(path):
		var image := TextureRect.new()
		image.texture = load(path)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR # images are larger than shown, so they stay sharp on big screens.
		_fill(image)
		return
	var back := ColorRect.new()
	back.color = Color.BLACK
	_fill(back)
	var front := ColorRect.new()
	_fill(front)
	front.offset_left = 1
	front.offset_top = 1
	front.offset_right = -1
	front.offset_bottom = -1
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fill(label)

func _fill(node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

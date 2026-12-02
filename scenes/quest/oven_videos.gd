extends CanvasLayer
## two videos that play while the pie is baking, to keep you entertained.
## add res://scenes/quest/assets/subway_surfers.ogv and slime.ogv. until then, white boxes are shown.

const DURATION := 13.0
const VIDEOS := [
	# file name, text of the white box, and the area it fits into.
	["subway_surfers", "Subway Surfers video", Rect2(508, 4, 128, 256)],
	["slime", "Slime video", Rect2(208, 4, 224, 126)],
]

## plays the videos, and returns when they're over.
func play() -> void:
	var nodes: Array[Control] = []
	for video in VIDEOS:
		nodes.append(_add_video(video[0], video[1], video[2]))
	await get_tree().create_timer(DURATION).timeout
	for node in nodes:
		node.queue_free()

func _add_video(id: String, text: String, area: Rect2) -> Control:
	var path := AssetBox.FOLDER + id + ".ogv"
	if not ResourceLoader.exists(path):
		var box := AssetBox.create(id, text, area)
		add_child(box)
		return box
	var player := VideoStreamPlayer.new()
	player.stream = load(path)
	player.expand = true
	player.loop = true
	player.position = area.position
	player.size = area.size
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player)
	player.play()
	_fit(player, area)
	return player

## keeps the proportions of the video, against the top of its area: the right one on the right, the other in the middle.
func _fit(player: VideoStreamPlayer, area: Rect2) -> void:
	var texture := player.get_video_texture()
	if not texture or texture.get_size().x <= 0.0:
		return
	var video_size := texture.get_size()
	player.size = (video_size * minf(area.size.x / video_size.x, area.size.y / video_size.y)).round()
	player.position = area.position
	var space := area.size.x - player.size.x
	player.position.x += space if area.end.x > 600.0 else roundf(space / 2.0)

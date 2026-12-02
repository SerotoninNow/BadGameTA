extends CanvasLayer
## the top of the counter seen from above, where the pie is made by dragging things around.
## the game is paused meanwhile by the quest.

signal step_done ## emitted after the crust, the filling and the top crust.
signal finished(filling: String)

enum Step { CRUST, FILLING, TOP }

const INGREDIENTS := ["flour", "butter", "sugar", "water"]
const FILLINGS := ["cherry", "chili", "cheery"]
const TITLES := ["Pie crust", "Filling", "Top crust"]
const SPOTS: Array[Rect2] = [
	Rect2(40, 80, 72, 72), Rect2(140, 80, 72, 72),
	Rect2(40, 220, 72, 72), Rect2(140, 220, 72, 72),
]
const CAN_SPOTS: Array[Rect2] = [Rect2(90, 50, 64, 80), Rect2(90, 148, 64, 80), Rect2(90, 246, 64, 80)]

var step := Step.CRUST
var filling := ""

var _items: Array[Draggable] = []
var _bowls: Array[Draggable] = []
var _tin: AssetBox
var _in_bowl := 0

@onready var table: Control = %Table
@onready var title: Label = %Title

func _ready() -> void:
	for i in 2:
		var bowl := Draggable.create_item("bowl%d_empty" % (i + 1), "Bowl", Rect2(276, 56 + i * 150, 112, 112))
		bowl.draggable = false
		bowl.dropped.connect(_on_bowl_dropped)
		table.add_child(bowl)
		_bowls.append(bowl)
	_tin = AssetBox.create("tin_empty", "Pie tin", Rect2(452, 114, 144, 144))
	table.add_child(_tin)
	_start(Step.CRUST)

func _start(new_step: Step) -> void:
	step = new_step
	title.text = TITLES[step]
	for item in _items:
		item.queue_free()
	_items.clear()
	_in_bowl = 0
	if step == Step.FILLING:
		var cans := FILLINGS.duplicate()
		cans.shuffle()
		for i in cans.size():
			_add_item("can_" + cans[i], cans[i].capitalize(), CAN_SPOTS[i])
	else:
		for i in INGREDIENTS.size():
			_add_item(INGREDIENTS[i], INGREDIENTS[i].capitalize(), SPOTS[i])

func _add_item(id: String, text: String, spot: Rect2) -> void:
	var item := Draggable.create_item(id, text, spot)
	item.dropped.connect(_on_item_dropped)
	table.add_child(item)
	_items.append(item)

## the name of a bowl's image: bowl1 is for the crust, bowl2 for the top crust.
## until there's an image of the ingredients in the bowl, the empty bowl is shown.
func _bowl_id(bowl: Draggable, state: String) -> String:
	var id := "bowl%d_%s" % [_bowls.find(bowl) + 1, state]
	if state == "mix" and not ResourceLoader.exists(AssetBox.FOLDER + id + ".png"):
		id = id.replace("_mix", "_empty")
	return id

func _get_bowl() -> Draggable:
	return _bowls[0] if step == Step.CRUST else _bowls[1]

func _on_item_dropped(item: Draggable, point: Vector2) -> void:
	var target: AssetBox = _tin if step == Step.FILLING else _get_bowl()
	if not target.get_rect().has_point(point):
		item.go_home()
		return
	var place := "pie tin" if step == Step.FILLING else "bowl"
	if not await ConfirmBox.ask("Put the %s in the %s?" % [item.text.to_lower() + (" filling" if step == Step.FILLING else ""), place]):
		item.go_home()
		return
	_items.erase(item)
	item.queue_free()
	if step == Step.FILLING:
		filling = item.id.trim_prefix("can_")
		_tin.set_asset("tin_" + filling, "Pie tin with %s filling" % filling)
		step_done.emit()
		_start(Step.TOP)
		return
	_in_bowl += 1
	if _in_bowl < INGREDIENTS.size():
		target.set_asset(_bowl_id(target, "mix"), "Bowl %d/%d" % [_in_bowl, INGREDIENTS.size()])
	else:
		target.set_asset(_bowl_id(target, "dough"), "Bowl of dough")
		_get_bowl().draggable = true

func _on_bowl_dropped(bowl: Draggable, point: Vector2) -> void:
	var ok := _tin.get_rect().has_point(point)
	if ok:
		ok = await ConfirmBox.ask("Put the dough in the pie tin?" if step == Step.CRUST else "Cover the pie with the dough?")
	bowl.go_home()
	if not ok:
		return
	bowl.draggable = false
	bowl.set_asset(_bowl_id(bowl, "empty"), "Bowl")
	step_done.emit()
	if step == Step.CRUST:
		_tin.set_asset("tin_crust", "Pie tin with crust")
		_start(Step.FILLING)
	else:
		_tin.set_asset("pie_raw", "Raw pie")
		title.text = ""
		finished.emit(filling)

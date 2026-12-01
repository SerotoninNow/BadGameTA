extends Node2D
## the pie quest, from talking to grandma to the ending. only what's needed for the current step can be used.

enum Step { TALK, PREHEAT, FRIDGE, COUNTER, MAKE_PIE, PUT_IN, WAIT, TAKE_OUT, SERVE, EAT }

const BAKING_VIEW := preload("res://scenes/quest/baking_view.tscn")
const ENDING := preload("res://scenes/quest/ending.tscn")
const PIE := preload("res://items/Pie.png")
const BITES := 8

const FIRST_TALK := [
	"Oh, sweetie! I'm so hungry. Would you bake me a pie?",
	"Here, I wrote down the recipe for you.",
]
const OTHER_TALK := ["Is the pie ready yet, dearie?"]

@export var player: CharacterEntity
@export var grandma: CharacterEntity

var step := Step.TALK
var filling := ""

var _busy := false
var _carried: Node2D
var _on_counter: Node2D

@onready var oven: Interactable = %Oven
@onready var fridge: Interactable = %Fridge
@onready var counter: Interactable = %Counter
@onready var table: Interactable = %Table
@onready var recipe: CanvasLayer = %Recipe
@onready var speech: CanvasLayer = %SpeechBox
@onready var grandma_interactable: Interactable = grandma.get_node("Interactable")

func _ready() -> void:
	grandma_interactable.interacted.connect(func(_entity): _run(_talk))
	oven.interacted.connect(func(_entity): _run(_use_oven))
	fridge.interacted.connect(func(_entity): _run(_use_fridge))
	counter.interacted.connect(func(_entity): _run(_use_counter))
	table.interacted.connect(func(_entity): _run(_serve))
	_update()

## does a step while nothing else can be used.
func _run(action: Callable) -> void:
	if _busy:
		return
	_busy = true
	_update()
	await _wait_for_ads()
	await action.call()
	_busy = false
	_update()

## an ad can pop up right after an answer. waits until it's closed, so it doesn't overlap what comes next.
func _wait_for_ads() -> void:
	await get_tree().process_frame
	while AdPopup.visible:
		await AdPopup.closed

func _set_step(value: Step) -> void:
	step = value
	recipe.done = {
		Step.TALK: 0, Step.PREHEAT: 0, Step.FRIDGE: 1, Step.COUNTER: 2, Step.MAKE_PIE: 3,
		Step.PUT_IN: 6, Step.WAIT: 7, Step.TAKE_OUT: 7, Step.SERVE: 8, Step.EAT: 9,
	}[value]
	_update()

func _update() -> void:
	grandma_interactable.enabled = not _busy and step != Step.SERVE and step != Step.EAT
	oven.enabled = not _busy and step in [Step.PREHEAT, Step.PUT_IN, Step.TAKE_OUT]
	fridge.enabled = not _busy and step == Step.FRIDGE
	counter.enabled = not _busy and step in [Step.COUNTER, Step.MAKE_PIE]
	table.enabled = not _busy and step == Step.SERVE
	oven.confirm_text = {
		Step.PUT_IN: "Put the pie in the oven?",
		Step.TAKE_OUT: "Take the pie out of the oven?",
	}.get(step, "Preheat the oven?")

func _talk() -> void:
	get_tree().paused = true
	await speech.say("Grandma", FIRST_TALK if step == Step.TALK else OTHER_TALK)
	if step == Step.TALK:
		_set_step(Step.PREHEAT)
		recipe.open()
		await recipe.closed
	get_tree().paused = false

func _use_oven() -> void:
	match step:
		Step.PREHEAT:
			%OvenSprite.region_rect.position = Vector2(128, 128) # the stove turned on.
			_set_step(Step.FRIDGE)
		Step.PUT_IN:
			_carry(null)
			_set_step(Step.WAIT)
			_bake()
		Step.TAKE_OUT:
			%OvenSprite.region_rect.position = Vector2(16, 128)
			_carry(_create_pie())
			_set_step(Step.SERVE)

## not awaited, so that the player can walk around meanwhile.
func _bake() -> void:
	await %OvenVideos.play()
	_set_step(Step.TAKE_OUT)

func _use_fridge() -> void:
	%FridgeSprite.region_rect.position = Vector2(128, 32) # the open fridge.
	player.input_enabled = false
	await get_tree().create_timer(0.8, false).timeout
	%FridgeSprite.region_rect.position = Vector2(16, 32)
	player.input_enabled = true
	_carry(_create_box("ingredients", "Ingredients", Vector2(72, 20)))
	_set_step(Step.COUNTER)

func _use_counter() -> void:
	_carry(null)
	_on_counter = _create_box("ingredients", "Ingredients", Vector2(72, 20))
	_on_counter.position = counter.position + Vector2(0, 1) # sorted in front of the counter,
	_on_counter.get_child(0).position.y -= 34 # but drawn on top of it.
	add_child(_on_counter)
	_set_step(Step.MAKE_PIE)
	player.input_enabled = false
	await get_tree().create_timer(0.8, false).timeout
	await _make_pie()
	player.input_enabled = true

func _make_pie() -> void:
	get_tree().paused = true
	var view := BAKING_VIEW.instantiate()
	view.step_done.connect(func(): recipe.done += 1)
	add_child(view)
	filling = await view.finished
	await _wait_for_ads()
	await get_tree().create_timer(1.0).timeout
	if recipe.get_node("%Paper").visible:
		await recipe.closed
	view.queue_free()
	_on_counter.queue_free()
	_carry(_create_box("pie_raw", "Raw pie", Vector2(50, 20)))
	_set_step(Step.PUT_IN)
	get_tree().paused = false

func _serve() -> void:
	_set_step(Step.EAT)
	recipe.can_open = false
	recipe.hide()
	player.input_enabled = false
	_carry(null)
	var pie := _create_pie()
	pie.position = table.position + Vector2(-8, 4) # sorted in front of the table,
	pie.offset = Vector2(0, -12) # but drawn on top of it.
	add_child(pie)
	grandma.face_towards(pie.global_position)
	await get_tree().create_timer(1.0, false).timeout
	await _eat(pie)
	await get_tree().create_timer(0.8, false).timeout
	var ending := ENDING.instantiate()
	add_child(ending)
	await ending.play(filling)

## grandma eats the pie from left to right, tin included.
func _eat(pie: Sprite2D) -> void:
	var sprite: AnimatedSprite2D = grandma.get_node("AnimatedSprite2D")
	var width := PIE.get_width()
	pie.region_enabled = true
	pie.centered = false
	pie.offset -= PIE.get_size() / 2.0
	var start := pie.offset.x
	for i in range(1, BITES + 1):
		sprite.position.x += 3
		await get_tree().create_timer(0.15, false).timeout
		sprite.position.x -= 3
		var eaten := width * i / float(BITES)
		pie.region_rect = Rect2(eaten, 0, width - eaten, PIE.get_height())
		pie.offset.x = start + eaten
		pie.visible = i < BITES
		await get_tree().create_timer(0.3, false).timeout

func _create_pie() -> Sprite2D:
	var pie := Sprite2D.new()
	pie.texture = PIE
	pie.scale = Vector2(2, 2) # like the characters.
	return pie

func _create_box(id: String, text: String, box_size: Vector2) -> Node2D:
	var node := Node2D.new()
	node.add_child(AssetBox.create(id, text, Rect2(-box_size / 2.0, box_size)))
	return node

## shows something above the player's head. null for nothing.
func _carry(node: Node2D) -> void:
	if is_instance_valid(_carried):
		_carried.queue_free()
	_carried = node
	if node:
		node.position = Vector2(0, -44)
		node.z_index = 5
		player.add_child(node)

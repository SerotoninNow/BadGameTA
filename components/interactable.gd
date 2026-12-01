## add to any object to make it interactable with the mouse: it's outlined while the cursor is over it,
## and on right click the player walks to it and interacts. needs a collisionshape2d child, as the hover area.
class_name Interactable
extends Area2D

const OUTLINE_SHADER = preload("res://shaders/solid_color.gdshader")
const DIRECTIONS: Array[Vector2] = [
	Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(-1, 0),
	Vector2(1, 0), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1),
]

@export var sprite: Node2D ## the sprite2d or animatedsprite2d to outline.
@export var more_sprites: Array[Node2D] = [] ## other sprites to outline together with it, for objects made of several parts.
@export var outline_color := Color.WHITE
@export var outline_width := 2.0 ## in pixels.
@export var reach := 48.0 ## how close the player must get in order to interact.
@export_multiline var confirm_text := "" ## if set, a confirmation box with this text is shown before interacting.
@export var enabled := true ## if false, it can't be hovered or interacted with.
@export var on_interact: State ## optional state to enable on interaction. it receives the entity as a parameter.

## emitted when an entity interacts with this object.
signal interacted(entity: CharacterEntity)

static var _under_cursor: Array[Interactable] = []

var _outline: Array[Sprite2D] = []
var _handlers: Array[StateInteract] = []

## the interactable under the cursor, null if there is none.
static func get_hovered() -> Interactable:
	for i in range(_under_cursor.size() - 1, -1, -1):
		if _under_cursor[i].is_available():
			return _under_cursor[i]
	return null

func _init() -> void:
	monitoring = false
	monitorable = false
	input_pickable = true
	collision_layer = 1 << 7 # layer "interactable", needed to detect the mouse.
	collision_mask = 0

func _ready() -> void:
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	_create_outline()

func _exit_tree() -> void:
	_set_hovered(false)

func _process(_delta: float) -> void:
	_show_outline(get_hovered() == self)

## makes this object available for interaction only when one of its stateinteract can be triggered.
func add_handler(state: StateInteract) -> void:
	_handlers.append(state)

func is_available() -> bool:
	return enabled and (_handlers.is_empty() or _handlers.any(func(state): return state.is_available()))

func is_in_reach(entity: Node2D) -> bool:
	return global_position.distance_to(entity.global_position) <= reach

func interact(entity: CharacterEntity) -> void:
	if not confirm_text.is_empty() and not await ConfirmBox.ask(confirm_text):
		return
	interacted.emit(entity)
	if on_interact:
		on_interact.enable({"entity": entity})

func _set_hovered(value: bool) -> void:
	_under_cursor.erase(self)
	if value:
		_under_cursor.append(self)
	set_process(value)
	# only one object at a time is outlined, even when they overlap.
	for interactable in _under_cursor:
		interactable._show_outline(interactable == get_hovered())
	if not value:
		_show_outline(false)

func _show_outline(value: bool) -> void:
	_update_outline()
	for copy in _outline:
		copy.visible = value

func _create_outline() -> void:
	set_process(false)
	if not sprite:
		push_warning("%s: set a sprite to outline." % [get_path()])
		return
	var outline_material := ShaderMaterial.new()
	outline_material.shader = OUTLINE_SHADER
	outline_material.set_shader_parameter("fill_color", outline_color)
	for part in _get_sprites():
		for direction in DIRECTIONS:
			var copy := Sprite2D.new()
			copy.material = outline_material
			copy.show_behind_parent = true
			# behind all the sprites, to outline them as a single shape. also needed for sprites
			# with y sorting, which would otherwise draw the outline on top of themselves.
			if not more_sprites.is_empty() or part.y_sort_enabled:
				copy.z_index = -1
			copy.visible = false
			copy.position = direction * outline_width
			part.add_child.call_deferred(copy)
			_outline.append(copy)

func _get_sprites() -> Array[Node2D]:
	var sprites: Array[Node2D] = [sprite]
	sprites.append_array(more_sprites)
	return sprites

## keeps the outline aligned with the sprites, even if they're animated.
func _update_outline() -> void:
	for copy in _outline:
		var source := copy.get_parent()
		if not source:
			continue
		copy.offset = source.offset
		copy.centered = source.centered
		copy.flip_h = source.flip_h
		copy.flip_v = source.flip_v
		if source is AnimatedSprite2D:
			copy.texture = source.sprite_frames.get_frame_texture(source.animation, source.frame)
		elif source is Sprite2D:
			copy.texture = source.texture
			copy.region_enabled = source.region_enabled
			copy.region_rect = source.region_rect
			copy.hframes = source.hframes
			copy.vframes = source.vframes
			copy.frame = source.frame

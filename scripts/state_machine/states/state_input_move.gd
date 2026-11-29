## Moves an entity to the position clicked by the player, walking around obstacles.
## Right clicking an Interactable moves the entity to it and interacts.
class_name StateInputMove
extends StateEntity

const ClickPathFinder = preload("res://scripts/click_path_finder.gd")
const MIN_PROGRESS := 1.0 ## Pixels the entity must get closer by to not be considered stuck.
const MAX_RETRIES := 3 ## How many times to look for another path when stuck, before giving up.

@export var run_speed_increment := 1.5
@export var arrive_distance := 0.5 ## The entity stops when it is at least this close to the clicked position.
@export var stuck_time := 0.25 ## Seconds without progress (e.g. because something moved in the way) before looking for another path.

var destination := Vector2.ZERO ## The clicked position.
var has_destination := false

var _path_finder := ClickPathFinder.new()
var _path := PackedVector2Array()
var _path_index := 0
var _needs_path := false
var _interact_target: Interactable ## What to interact with, once reached.
var _retries := 0
var _closest_distance := INF
var _time_without_progress := 0.0

func exit():
	super.exit()
	_clear_destination()
	_interact_target = null

func handle_input(event: InputEvent):
	if not entity or not entity.input_enabled:
		return
	if event is InputEventMouse and event.is_action_pressed(&"click"):
		_set_destination(entity.get_canvas_transform().affine_inverse() * event.position)
	elif event is InputEventMouse and event.is_action_pressed(&"interact_click"):
		var hovered := Interactable.get_hovered()
		if hovered:
			_set_destination(hovered.global_position)
			_interact_target = hovered

func physics_update(delta):
	if not entity:
		return
	if not entity.input_enabled:
		_clear_destination()
		_interact_target = null
		return
	entity.speed_multiplier = run_speed_increment if Input.is_action_pressed("run") else 1.0
	if _can_interact():
		_clear_destination()
	_update_path()
	if has_destination:
		_advance(delta)
	if has_destination:
		entity.move_towards(_path[_path_index])
		# Don't go past the target in the last step.
		entity.velocity = entity.velocity.limit_length(entity.global_position.distance_to(_path[_path_index]) / delta)
	else:
		entity.stop()
		_interact_with_target()

## Whether the target is close enough, so there's no need to walk any further.
func _can_interact() -> bool:
	return is_instance_valid(_interact_target) and _interact_target.is_available() and _interact_target.is_in_reach(entity)

func _interact_with_target():
	if _can_interact():
		var target := _interact_target
		entity.face_towards(target.global_position)
		_interact_target = null
		target.interact(entity)
	_interact_target = null # Arrived, or unable to get any closer.

func _set_destination(position: Vector2):
	destination = position
	has_destination = true
	_needs_path = true
	_retries = 0
	_interact_target = null

func _clear_destination():
	has_destination = false
	_needs_path = false

func _update_path():
	if not _needs_path:
		return
	_needs_path = false
	var path := _path_finder.find_path(entity, destination)
	if path.is_empty():
		_clear_destination()
	else:
		_path = path
		_path_index = 0
		_reset_progress()

func _reset_progress():
	_closest_distance = INF
	_time_without_progress = 0.0

## Goes through the points of the path, until arrived or unable to get any closer.
func _advance(delta: float):
	var distance = entity.global_position.distance_to(_path[_path_index])
	if _path_index < _path.size() - 1:
		# Turn one step before the corner, to keep the speed constant.
		if distance <= entity.max_speed * entity.speed_multiplier * delta:
			_path_index += 1
			_reset_progress()
			return
	elif distance <= arrive_distance:
		_clear_destination()
		return
	if distance < _closest_distance - MIN_PROGRESS:
		_closest_distance = distance
		_time_without_progress = 0.0
		return
	_time_without_progress += delta
	if _time_without_progress >= stuck_time:
		_retries += 1
		if _retries > MAX_RETRIES:
			_clear_destination()
		else:
			_needs_path = true
			_reset_progress()

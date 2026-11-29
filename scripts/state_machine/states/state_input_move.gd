## Moves an entity to the position clicked by the player, walking around obstacles.
class_name StateInputMove
extends StateEntity

const ClickPathFinder = preload("res://scripts/click_path_finder.gd")
const MIN_PROGRESS := 1.0 ## Pixels the entity must get closer by to not be considered stuck.
const CORNER_DISTANCE := 3.0 ## How close to get to a corner of the path before heading to the next one.
const MIN_SPEED := 60.0 ## Speed never goes below this value when slowing down near the end of the path.
const MAX_RETRIES := 3 ## How many times to look for another path when stuck, before giving up.

@export var run_speed_increment := 1.5
@export var arrive_distance := 4.0 ## The entity stops when it is at least this close to the clicked position.
@export var stuck_time := 0.25 ## Seconds without progress (e.g. because something moved in the way) before looking for another path.

var destination := Vector2.ZERO ## The clicked position.
var has_destination := false

var _path_finder := ClickPathFinder.new()
var _path := PackedVector2Array()
var _path_index := 0
var _needs_path := false
var _retries := 0
var _closest_distance := INF
var _time_without_progress := 0.0

func exit():
	super.exit()
	_clear_destination()

func handle_input(event: InputEvent):
	if not entity or not entity.input_enabled:
		return
	if event is InputEventMouse and event.is_action_pressed(&"click"):
		_set_destination(entity.get_canvas_transform().affine_inverse() * event.position)

func physics_update(delta):
	if not entity:
		return
	if not entity.input_enabled:
		_clear_destination()
		return
	entity.speed_multiplier = run_speed_increment if Input.is_action_pressed("run") else 1.0
	_update_path()
	if has_destination:
		_advance(delta)
	if has_destination:
		_limit_speed()
		entity.move_towards(_path[_path_index])
	else:
		entity.stop(true)

func _set_destination(position: Vector2):
	destination = position
	has_destination = true
	_needs_path = true
	_retries = 0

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

## Slows down near the end of the path, in order not to overshoot when the last stretch is too short to brake.
func _limit_speed():
	var remaining := entity.global_position.distance_to(_path[_path_index])
	for i in range(_path_index + 1, _path.size()):
		remaining += _path[i - 1].distance_to(_path[i])
	var safe_speed := maxf(sqrt(1.5 * entity.friction * remaining), MIN_SPEED)
	entity.speed_multiplier = minf(entity.speed_multiplier, safe_speed / entity.max_speed)

func _reset_progress():
	_closest_distance = INF
	_time_without_progress = 0.0

## Goes through the points of the path, until arrived or unable to get any closer.
func _advance(delta: float):
	var distance = entity.global_position.distance_to(_path[_path_index])
	if _path_index < _path.size() - 1:
		# Cut the corner only within the distance covered in a single frame.
		if distance <= maxf(CORNER_DISTANCE, entity.velocity.length() * delta):
			_path_index += 1
			_reset_progress()
			return
	else:
		# Start braking early enough to not slide past the destination.
		var direction = entity.global_position.direction_to(_path[_path_index])
		var approach_speed = maxf(entity.velocity.dot(direction), 0.0)
		var braking_distance = approach_speed * approach_speed / (2.0 * entity.friction)
		if distance <= maxf(arrive_distance, braking_distance):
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

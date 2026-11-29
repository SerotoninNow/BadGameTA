## Finds a walkable path for an entity, by testing where its collision shape fits.
## It relies on physics rather than on the navigation mesh, so it needs no setup in levels
## and takes account of walls, water, props, closed doors and other characters.
extends RefCounted

const CELL := 16.0 ## Half a tile, aligned with the tilemap.
const MARGIN := 40 ## How many cells around the entity and the target can be used to find a way around obstacles.
const MAX_CELLS := 120 ## Maximum width and height of the searched area, in cells.

var _space: PhysicsDirectSpaceState2D
var _query := PhysicsShapeQueryParameters2D.new()
var _shape_transform: Transform2D

## Returns the points to walk through, excluding the starting position.
func find_path(entity: CharacterBody2D, target: Vector2) -> PackedVector2Array:
	var collider: CollisionShape2D = entity.get_node("CollisionShape2D")
	_space = entity.get_world_2d().direct_space_state
	_query.shape = collider.shape
	_query.collision_mask = entity.collision_mask
	_query.exclude = [entity.get_rid()]
	_shape_transform = entity.global_transform.affine_inverse() * collider.global_transform
	var start := entity.global_position
	if collider.disabled or (_fits(target) and _is_clear(start, target)):
		return [target]

	var grid := _build_grid(start, target)
	var start_cell := _to_cell(start)
	var end_cell := _to_cell(target).clamp(grid.region.position, grid.region.end - Vector2i.ONE)
	start_cell = _closest_free_cell(grid, start_cell, start)
	var points := grid.get_point_path(start_cell, end_cell, true)
	if points.is_empty():
		return points
	# Walk to the exact target rather than to the center of its cell, when possible.
	if _fits(target) and _is_clear(points[-1], target):
		points.append(target)
	return _smooth(start, points)

func _to_cell(position: Vector2) -> Vector2i:
	return Vector2i((position / CELL).round())

func _build_grid(start: Vector2, target: Vector2) -> AStarGrid2D:
	var start_cell := _to_cell(start)
	var area := Rect2i(start_cell, Vector2i.ONE).expand(_to_cell(target)).grow(MARGIN)
	area = area.intersection(Rect2i(start_cell - Vector2i.ONE * int(MAX_CELLS / 2.0), Vector2i.ONE * MAX_CELLS))
	var grid := AStarGrid2D.new()
	grid.region = area
	grid.cell_size = Vector2.ONE * CELL
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if not _fits(Vector2(x, y) * CELL):
				grid.set_point_solid(Vector2i(x, y))
	return grid

## The entity can stand in a spot whose cell is blocked (e.g. against a wall): start from a free cell it can reach.
func _closest_free_cell(grid: AStarGrid2D, cell: Vector2i, position: Vector2) -> Vector2i:
	var best := cell
	var best_distance := INF
	for y in range(-1, 2):
		for x in range(-1, 2):
			var c := cell + Vector2i(x, y)
			var point := Vector2(c) * CELL
			var distance := position.distance_to(point)
			if distance < best_distance and not grid.is_point_solid(c) and _is_clear(position, point):
				best = c
				best_distance = distance
	if best_distance == INF:
		grid.set_point_solid(cell, false)
	return best

## Removes the points that can be skipped by walking in a straight line.
func _smooth(start: Vector2, points: PackedVector2Array) -> PackedVector2Array:
	var path := PackedVector2Array()
	var from := start
	var i := 0
	while i < points.size():
		var next := i
		for j in range(points.size() - 1, i, -1):
			if _is_clear(from, points[j]):
				next = j
				break
		from = points[next]
		path.append(from)
		i = next + 1
	return path

func _fits(position: Vector2) -> bool:
	_query.transform = Transform2D(0.0, position) * _shape_transform
	_query.motion = Vector2.ZERO
	return _space.intersect_shape(_query, 1).is_empty()

func _is_clear(from: Vector2, to: Vector2) -> bool:
	_query.transform = Transform2D(0.0, from) * _shape_transform
	_query.motion = to - from
	return _space.cast_motion(_query)[0] >= 1.0

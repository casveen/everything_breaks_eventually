extends Resource
class_name Movement

enum Direction {North, West, East, South, Up, Down}

@export var direction: Direction = Direction.North

# Convert Direction enum to Vector3i
func get_direction_vector() -> Vector3i:
	match direction:
		Direction.North: return Vector3i.FORWARD
		Direction.South: return Vector3i.BACK
		Direction.East: return Vector3i.RIGHT
		Direction.West: return Vector3i.LEFT
		Direction.Up: return Vector3i.UP
		Direction.Down: return Vector3i.DOWN
		_: return Vector3i.ZERO

# Check if this object should continue moving
func should_continue(obj) -> bool:
	return false  # Override in subclasses

# Plan the next destination for this object
func plan_next_destination(obj, current_pos: Vector3i) -> Vector3i:
	return current_pos + get_direction_vector()

# Called when movement is blocked or should stop
func stop_moving(obj) -> void:
	pass  # Override in subclasses if needed

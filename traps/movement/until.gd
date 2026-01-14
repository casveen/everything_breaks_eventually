extends Movement
class_name UntilMovement

enum Condition {Collision, Distance, TargetReached}

@export var condition: Condition = Condition.Collision
@export var max_distance: int = 10  # Used for Distance condition
@export var target_position: Vector3i  # Used for TargetReached condition

var distance_traveled: int = 0
var is_blocked: bool = false

func should_continue(obj) -> bool:
	if is_blocked:
		return false
	
	match condition:
		Condition.Collision:
			return not is_blocked  # Keep moving until blocked
		Condition.Distance:
			return distance_traveled < max_distance
		Condition.TargetReached:
			if obj.has_method("get_grid_position"):
				return obj.get_grid_position() != target_position
			return false
		_:
			return false

func plan_next_destination(obj, current_pos: Vector3i) -> Vector3i:
	if should_continue(obj):
		return current_pos + get_direction_vector()
	return current_pos

func stop_moving(obj) -> void:
	is_blocked = true

func on_step_completed(obj) -> void:
	distance_traveled += 1

func reset() -> void:
	distance_traveled = 0
	is_blocked = false

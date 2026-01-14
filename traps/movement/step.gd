extends Movement
class_name StepMovement

@export var steps: int = 1

var steps_taken: int = 0

func should_continue(obj) -> bool:
	return steps_taken < steps

func plan_next_destination(obj, current_pos: Vector3i) -> Vector3i:
	if should_continue(obj):
		return current_pos + get_direction_vector()
	return current_pos

func stop_moving(obj) -> void:
	steps_taken = steps  # Force stop

# Called after successful step to increment counter
func on_step_completed(obj) -> void:
	steps_taken += 1

# Reset for next turn/activation
func reset() -> void:
	steps_taken = 0

extends Movement
class_name NoMovement

func should_continue(obj) -> bool:
	return false  # Never moves

func plan_next_destination(obj, current_pos: Vector3i) -> Vector3i:
	return current_pos  # Stay in place

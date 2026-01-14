extends RefCounted
class_name ObjectRegistry

var objects: Array = []
var adventurers: Array = []
var non_adventurers: Array = []

func register_adventurer(adventurer) -> void:
	# Type safety checks
	assert(adventurer.has_method("is_adventurer"), "Must implement is_adventurer()")
	assert(adventurer.has_method("can_continue_moving"), "Must implement can_continue_moving()")
	assert(adventurer.has_signal("action_completed"), "Must have action_completed signal")
	
	if adventurer not in adventurers:
		adventurers.append(adventurer)
		objects.append(adventurer)

func register_non_adventurer(non_adventurer) -> void:
	# Type safety checks
	assert(non_adventurer.has_method("can_continue_moving"), "Must implement can_continue_moving()")
	assert(non_adventurer.has_signal("action_completed"), "Must have action_completed signal")
	
	if non_adventurer not in non_adventurers:
		non_adventurers.append(non_adventurer)
		objects.append(non_adventurer)

func deregister(obj) -> void:
	adventurers.erase(obj)
	non_adventurers.erase(obj)
	objects.erase(obj)

func get_objects_that_can_move() -> Array:
	return objects.filter(func(obj): return obj.can_continue_moving())

func get_all_objects() -> Array:
	return objects.duplicate()

func get_active_adventurers() -> Array:
	return adventurers.filter(func(obj): return obj.can_continue_moving())

func get_active_non_adventurers() -> Array:
	return non_adventurers.filter(func(obj): return obj.can_continue_moving())

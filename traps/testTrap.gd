extends Trap
class_name TestTrap

# This is a test trap that you can place in a scene to test the system
# Just add this script to a Node3D and configure it in the inspector

func _ready():
	super._ready()
	print("TestTrap '%s' ready at position %s" % [name, current_grid_pos])

func activate() -> void:
	super.activate()
	print("TestTrap '%s' activated! Starting movement..." % name)
	
	# Reset movement so it can move again
	if movement and movement.has_method("reset"):
		movement.reset()

# Override to add debug info
func _on_planning_start() -> void:
	print("TestTrap '%s' planning..." % name)
	super._on_planning_start()

func _on_movement_start() -> void:
	print("TestTrap '%s' moving from %s to %s" % [name, current_grid_pos, destination])
	super._on_movement_start()

func _on_interaction_start() -> void:
	print("TestTrap '%s' interacting at %s" % [name, current_grid_pos])
	super._on_interaction_start()

extends Node3D
class_name Trap

signal action_completed

@export var attributes: Array[Attribute]
@export var movement: Movement = NoMovement.new()
@export var step_execution: StepExecution
@export var is_blocking_object: bool = false

var destination: Vector3i
var current_grid_pos: Vector3i
var controller: Controller

func _ready():
	controller = get_tree().current_scene.find_child("Controller")
	await controller._ready
	controller.register(self)
	current_grid_pos = controller.grid.world_to_grid(global_position)
	destination = current_grid_pos
	
	# Create default step execution if none assigned
	if not step_execution:
		step_execution = StepExecution.new()

func is_blocking() -> bool:
	return is_blocking_object

func can_continue_moving() -> bool:
	return movement.should_continue(self)

func get_grid_position() -> Vector3i:
	return current_grid_pos

func _on_planning_start() -> void:
	if can_continue_moving():
		# Ask movement resource for next destination
		var next_pos = movement.plan_next_destination(self, current_grid_pos)
		
		# Check if destination is blocked
		if not controller.grid.is_position_blocked(next_pos):
			destination = next_pos
		else:
			# Can't move, stop planning
			movement.stop_moving(self)
	action_completed.emit()

func _on_movement_start() -> void:
	if can_continue_moving() and destination != current_grid_pos:
		# Update grid
		controller.grid.move_object(self, current_grid_pos, destination)
		# Execute visual step
		step_execution.execute_step(self, controller.grid.grid_to_world(destination))
		await step_execution.step_completed
		# Update position and notify movement resource
		current_grid_pos = destination
		if movement.has_method("on_step_completed"):
			movement.on_step_completed(self)
	action_completed.emit()

func _on_interaction_start() -> void:
	print("  [%s] Interaction start - %d attributes" % [name, attributes.size()])
	
	# Check what's at current position
	var objects_here = controller.grid.get_objects_at(current_grid_pos)
	
	# First, let attributes interact with co-located objects
	for obj in objects_here:
		if obj != self:
			print("    Interacting with %s" % obj.name)
			for attribute in attributes:
				attribute.interact(self, obj)
	
	# Then, let attributes that don't need a target act (e.g., Always triggers)
	# We pass null as the target for these cases
	if objects_here.size() == 1:  # Only this object at this position
		print("    No co-located objects, calling interact with null target")
		for attribute in attributes:
			attribute.interact(self, null)
	
	action_completed.emit()

# Called when this trap is activated by a trigger
func activate() -> void:
	print("%s was activated!" % name)
	# You can add custom activation logic here
	# For example, start moving if it has a movement resource
	if movement and movement.has_method("reset"):
		movement.reset()
	# Or trigger its own attributes
	for attribute in attributes:
		if attribute.has_method("manual_trigger"):
			attribute.manual_trigger(self)

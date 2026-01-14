extends Attribute
class_name TriggerAttribute

enum TriggerMode {OnContact, Always, Immediate, Manual}

@export var triggered_objects: Array[NodePath]  # Objects to activate
@export var trigger_mode: TriggerMode = TriggerMode.OnContact
@export var trigger_once: bool = true
@export var trigger_on_adventurer_only: bool = true

var has_been_triggered: bool = false

func interact(source, target) -> void:
	print("I am interacting!")
	# Handle different trigger modes
	match trigger_mode:
		TriggerMode.OnContact:
			_trigger_on_contact(source, target)
		TriggerMode.Always:
			_do_trigger(source)
		TriggerMode.Immediate:
			if not has_been_triggered:
				_do_trigger(source)
		TriggerMode.Manual:
			pass  # Only triggers via manual_trigger() call

func _trigger_on_contact(source, target) -> void:
	# Check if already triggered
	if trigger_once and has_been_triggered:
		return
	
	# Check if target is an adventurer (if required)
	if trigger_on_adventurer_only:
		if not (target.has_method("is_adventurer") and target.is_adventurer()):
			return
	
	_do_trigger(source)

func _do_trigger(source) -> void:
	# Trigger all connected objects
	print("    [TriggerAttribute] %s triggering %d objects" % [source.name, triggered_objects.size()])
	
	for path in triggered_objects:
		var obj = source.get_node_or_null(path)
		if obj and obj.has_method("activate"):
			obj.activate()
			print("      -> Triggered %s" % obj.name)
		elif obj:
			print("      -> WARNING: %s has no activate() method" % obj.name)
		else:
			print("      -> WARNING: Could not find object at path %s" % path)
	
	has_been_triggered = true
	
	# Trigger movement from interaction (for cascading effects)
	var controller = source.get_tree().current_scene.find_child("Controller")
	if controller:
		controller.trigger_movement_from_interaction()

func manual_trigger(source) -> void:
	"""Manually trigger this attribute (useful for testing or button presses)"""
	if not (trigger_once and has_been_triggered):
		_do_trigger(source)

func reset() -> void:
	has_been_triggered = false

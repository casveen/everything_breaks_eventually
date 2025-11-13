extends Resource
class_name StepExecution

signal step_completed

@export var animation_speed: float = 1.0
@export var tween_duration: float = 0.3

# Execute a single step movement
# obj = the object to move
# destination = world position Vector3 to move to
func execute_step(obj, destination: Vector3) -> void:
    # Create a tween for smooth movement
    var tween = obj.create_tween()
    tween.tween_property(obj, "global_position", destination, tween_duration / animation_speed)
    tween.set_ease(Tween.EASE_IN_OUT)
    tween.set_trans(Tween.TRANS_CUBIC)
    
    # Wait for tween to complete
    await tween.finished
    step_completed.emit()

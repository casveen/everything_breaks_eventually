extends RefCounted
class_name SignalBarrier

var expected_signals: Dictionary = {}  # {object: bool} - tracks completion
var timeout: float = 5.0  # Safety timeout in seconds
var timeout_timer: Timer = null
var callback: Callable

func setup(objects: Array, on_complete: Callable, timeout_duration: float = 5.0) -> void:
	expected_signals.clear()
	for obj in objects:
		expected_signals[obj] = false
	callback = on_complete
	timeout = timeout_duration
	
func mark_completed(obj) -> void:
	if obj in expected_signals:
		expected_signals[obj] = true
		check_completion()

func check_completion() -> bool:
	for completed in expected_signals.values():
		if not completed:
			return false
	# All completed!
	if callback.is_valid():
		callback.call()
	return true

func get_pending_objects() -> Array:
	var pending = []
	for obj in expected_signals:
		if not expected_signals[obj]:
			pending.append(obj)
	return pending

func reset() -> void:
	expected_signals.clear()
	if timeout_timer and timeout_timer.timeout.is_connected(_on_timeout):
		timeout_timer.timeout.disconnect(_on_timeout)
	timeout_timer = null

func _on_timeout() -> void:
	push_warning("SignalBarrier timeout! Pending objects: ", get_pending_objects())
	# Force completion to prevent stuck state
	if callback.is_valid():
		callback.call()

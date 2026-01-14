extends Attribute
class_name PoisonousAttribute

@export var poison_damage: int = 1
@export var poison_duration: int = 3  # turns

func interact(source, target) -> void:
	# Apply poison status to target
	if target.has_method("apply_poison"):
		target.apply_poison(poison_damage, poison_duration)
		print("%s poisoned %s" % [source.name, target.name])

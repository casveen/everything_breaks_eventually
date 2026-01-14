extends Attribute
class_name ContactDamageAttribute

@export var damage: int = 1

func interact(source, target) -> void:
	# Apply damage to target if it has a health system
	if target.has_method("take_damage"):
		target.take_damage(damage, source)
		print("%s dealt %d damage to %s" % [source.name, damage, target.name])

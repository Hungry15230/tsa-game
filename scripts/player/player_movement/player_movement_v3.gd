extends CharacterBody2D

@export var rotation_speed := 5.0
@export var gravity_strength := 600

var gravity_direction := Vector2.DOWN

func _physics_process(delta: float) -> void:
	# Asteroid center and direction to center.
	var center = get_parent().global_position
	var direction = (center - global_position).normalized()
	
	# Change grav direction
	# lerp lerp lerp
	# lerp interpolates grav dir and dir, using the weight to determine by how much.
	gravity_direction = gravity_direction.lerp(direction, 1.0 - exp(-rotation_speed*delta)).normalized()
	
	# Apply gravity to velocity
	velocity += gravity_direction * gravity_strength * delta
	
	# Make sure the player is facing the grav dir so it is smooth
	# Target angle is gotten from the angle where grav is pointing
	var target_angle = gravity_direction.angle() - PI / 2.0
	
	# lerp again. This time interpolates angles from rotation to target-angle
	rotation = lerp_angle(rotation, target_angle, 1.0 - exp(-rotation_speed*delta)) # lerp lerp lerp
	
	move_and_slide() # cha cha real smooth

extends CharacterBody2D

@export var rotation_speed := 5.0
@export var gravity_strength := 600.0
# so char doesn't slide willy nilly
@export var ground_friction := 12.0
@export var air_friction := 1.0

var gravity_direction := Vector2.DOWN
var gravity_fields: Array[Area2D] = []
var active_gravity_field: Area2D

# self explanatory I say as I look back later at the unimaginable horrors
func add_gravity_field(field: Area2D) -> void:
	if not gravity_fields.has(field):
		gravity_fields.append(field)
# Really these are simple. Right?
func remove_gravity_field(field: Area2D) -> void:
	gravity_fields.erase(field)

# physics time!!! waow
func _physics_process(delta: float) -> void:
	# Gets the nearest asteroid that the player is currently in the field of
	if not gravity_fields.is_empty():
		# preps vars
		var nearest_field: Area2D
		var nearest_distance := INF
		
		for field in gravity_fields:
			# Makes sure it still, ya know, exists
			if not is_instance_valid(field):
				# Uh. Do nothing if it's not there. Duh.
				continue
			
			var asteroid = field.get_parent()
			# Pythagoras is pretty cool. Gets the distance from char to asteroid
			var distance = global_position.distance_squared_to(asteroid.global_position)
			
			# If it finds a closer one, set it as the closest. Simple, right?
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_field = field
		
		# if it actually finds one, set it as current
		if nearest_field != null:
			active_gravity_field = nearest_field
	
	
	if is_instance_valid(active_gravity_field): # double checks it still exists
		# get center of current asteroid object
		var center = active_gravity_field.get_parent().global_position
		# get direction to center
		var direction = (center - global_position).normalized()
		
		# Change grav direction
		# lerp lerp lerp
		# lerp interpolates grav dir and dir, using the weight to determine by how much.
		gravity_direction = gravity_direction.lerp(direction, 1.0 - exp(-rotation_speed * delta)).normalized()
		
	# Jarvis, apply gravity
	velocity += gravity_direction * gravity_strength * delta
	
	# Keep up dir updated as opposite of grav
	up_direction = -gravity_direction
	
	# Make sure the player is facing the grav dir so it is smooth
	# Target angle is gotten from the angle where grav is pointing
	var target_angle = gravity_direction.angle() - PI / 2.0
	
	# lerp again. This time interpolates angles from rotation to target-angle
	rotation = lerp_angle(rotation, target_angle, 1.0 - exp(-rotation_speed*delta)) # lerp lerp lerp
	
	
	# Stop da slip n slide
	# finds movement along the surface
	var tangent = Vector2(-gravity_direction.y, gravity_direction.x)
	
	# apply friction
	var friction = ground_friction if is_on_floor() else air_friction
	
	var tangent_velocity = velocity.dot(tangent)
	# Make the tan vel approach zero at speed of fric * delta * 100
	tangent_velocity = move_toward(tangent_velocity, 0.0, friction * delta * 100.0)
	
	# Preserve velocity toward/away from surface
	var gravity_velocity = gravity_direction * velocity.dot(gravity_direction)
	
	# Final vel calcultation
	velocity = gravity_velocity + tangent * tangent_velocity
	
	move_and_slide() # cha cha real smooth

extends CharacterBody2D

@export_group("Gravity")
@export var rotation_speed := 5.0
var gravity_strength := 300.0
var gravity_direction := Vector2.DOWN
var gravity_fields: Array[Area2D] = []
var active_gravity_field: Area2D

@export_group("Movement")
@export var move_speed := 150.0
@export var ground_acceleration := 900.0
@export var ground_deceleration := 1200.0
@export var air_acceleration := 300.0
@export var air_deceleration := 1.0

@export_group("Jumping")
@export var jump_strength := 300.0
@export var launch_strength := 500.0

@export_group("Character")
@export var sprite: AnimatedSprite2D
@export var hitbox: CollisionShape2D
@export var camera: Camera2D
@export var inventory: CanvasLayer

var current_frame = 0
var current_progress = 0
var launching := false
var has_left_floor := false
var player_control := true
var inventory_open := false

enum state
{
	IDLE,
	WALKING,
	JUMPING,
	FLOATING
}

var current_state: state = state.IDLE

func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finish)

func _on_animation_finish() -> void:
	# print("Animation finished: ", sprite.animation)
	
	if sprite.animation == "jump":
		# print("Jump finished")
		
		if launching: velocity += -gravity_direction * launch_strength
		else: velocity += -gravity_direction * jump_strength
		
		launching = false
		current_state = state.FLOATING
		# print("State changed to floating")
		
		sprite.play("float")
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("game_jump"):
		if is_on_floor() and player_control:
			jump()
	if event.is_action_pressed("game_launch_player"):
		if is_on_floor() and player_control:
			launch()
	if  event.is_action_pressed("game_inventory"):
		handle_inventory()

func jump() -> void:
	current_state = state.JUMPING
	has_left_floor = false
	sprite.play("jump")

func launch() -> void:
	launching = true
	current_state = state.JUMPING
	sprite.play("jump")

func handle_inventory() -> void:
	if inventory_open:
		close_inventory()
	else:
		open_inventory()
	toggle_player_control()

func open_inventory() -> void:
	print("Opened inventory")
	inventory.visible = true
	inventory_open = true

func close_inventory() -> void:
	print("Closed inventory")
	inventory.visible = false
	inventory_open = false

func toggle_player_control() -> void:
	if player_control: player_control = false
	else: player_control = true

func update_animation() -> void:
	# print("Current state: ", state.keys()[current_state], " | Animation: ", sprite.animation)
	
	match current_state:
		state.IDLE:
			sprite.play("idle")
		state.WALKING:
			sprite.play("walk")
		state.JUMPING:
			sprite.play("jump")
		state.FLOATING:
			sprite.play("float")
		_:
			print("Jarvis, sh*t my pants.")

func add_gravity_field(field: Area2D) -> void:
	if not gravity_fields.has(field):
		gravity_fields.append(field)
		get_active_gravity_field()

func calculate_gravity(delta: float) -> void:
	get_active_gravity_field()
	get_gravity_direction(delta)
	# Keep up dir updated as opposite of grav
	up_direction = -gravity_direction
	
	# If it doesn't have any active fields, no gravity
	if gravity_fields and active_gravity_field:
		gravity_strength = active_gravity_field.gravity
	else:
		gravity_strength = 0

func get_nearest_asteroid() -> Node:
		# preps vars
		var nearest_asteroid: Node = null
		var nearest_distance := INF
		
		for field in gravity_fields:
			# Safety
			if not is_instance_valid(field): continue
			
			var asteroid = field.get_parent().get_parent()
			var distance = global_position.distance_squared_to(asteroid.global_position)
			
			# If it finds a closer one, set it as the closest. Simple, right?
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_asteroid = asteroid
		
		return nearest_asteroid
		
func get_active_gravity_field() -> void:
	# Safety 1 
	if gravity_fields.is_empty():
		active_gravity_field = null
		return
	
	var nearest_asteroid = get_nearest_asteroid()
	
	# Safety 2
	if nearest_asteroid == null:
		active_gravity_field = null
		return
	
	var highest_priority := -INF
	var active_field: Area2D = null
	
	for field in gravity_fields:
		# Safety 3
		if not is_instance_valid(field): continue
		
		# only work with fields belonging to nearest asteroid though others may be in range
		if field.get_parent().get_parent() != nearest_asteroid: continue
		
		var field_priority = field.field_priority
		
		if field_priority > highest_priority:
			highest_priority = field_priority
			active_field = field
	
	active_gravity_field = active_field

func get_gravity_direction(delta: float) -> void:
	# Gets gravity dir relative to current asteroid
	if is_instance_valid(active_gravity_field): # double checks it still exists
		# get center of current asteroid object
		var center = active_gravity_field.get_parent().global_position
		# get direction to center
		var direction = (center - global_position).normalized()
		
		# Change grav direction
		# lerp lerp lerp
		# lerp interpolates grav dir and dir, using the weight to determine by how much.
		gravity_direction = gravity_direction.lerp(direction, 1.0 - exp(-rotation_speed * delta)).normalized()
		# Makes sure its smooth because it changes dir based on delta

func handle_friction(input_direction: float, tangent_velocity: float, delta: float) -> float:
	# movement whilst on da ground (that's called floor)
	if is_on_floor():
		# vel to approach
		var target_velocity = input_direction * move_speed
		
		if input_direction != 0:
			# make vel on surface approach the target vel
			tangent_velocity = move_toward(tangent_velocity, target_velocity, ground_acceleration * delta)
		else:
			tangent_velocity = move_toward(tangent_velocity, 0.0, ground_deceleration * delta)
		
	else: # Air time
		if input_direction != 0:
			tangent_velocity = move_toward(tangent_velocity, input_direction * move_speed, air_acceleration * delta)
		else:
			tangent_velocity = move_toward(tangent_velocity, 0.0, air_deceleration * delta * 100.0)
	return tangent_velocity

func handle_player_rotation(delta: float) -> void:
	# Make sure the player is facing the grav dir so it is smooth
	# Target angle is gotten from the angle where grav is pointing
	var target_angle = gravity_direction.angle() - PI / 2.0
	
	# lerp again. This time interpolates angles from rotation to target-angle
	rotation = lerp_angle(rotation, target_angle, 1.0 - exp(-rotation_speed*delta)) # lerp lerp lerp

func remove_gravity_field(field: Area2D) -> void:
	gravity_fields.erase(field)
	get_active_gravity_field()

func _physics_process(delta: float) -> void:
	update_animation()
	calculate_gravity(delta)
	
	var input_direction := Input.get_axis("game_left", "game_right")
	if not player_control: input_direction = 0.0
	
	if current_state != state.JUMPING:
		if is_on_floor() and (current_state != state.FLOATING or has_left_floor):
			if input_direction != 0:
				current_state = state.WALKING
			else:
				current_state = state.IDLE
	
	# Jarvis, apply gravity
	velocity += gravity_direction * gravity_strength * delta
	
	# Finds movement dir along the *relative* surface
	var tangent = Vector2(gravity_direction.y, -gravity_direction.x)
	# Velocity along *relative* surface
	var tangent_velocity = velocity.dot(tangent)
	tangent_velocity = handle_friction(input_direction, tangent_velocity, delta)
	# Gives the direction magnitude and so voila, velocity
	var gravity_velocity = gravity_direction * velocity.dot(gravity_direction)
	
	# Final velocity calcultation
	velocity = gravity_velocity + tangent * tangent_velocity
	
	
	move_and_slide() # cha cha real smooth
	
	if current_state == state.FLOATING and not is_on_floor():
		has_left_floor = true
	
	handle_player_rotation(delta)

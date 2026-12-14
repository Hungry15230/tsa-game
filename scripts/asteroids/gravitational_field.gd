extends Area2D

@export var field_priority := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("add_gravity_field"):
		body.add_gravity_field(self)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("remove_gravity_field"):
		body.remove_gravity_field(self)

extends Area2D

@export var field_priority := 0
@export var area: CollisionPolygon2D
@export var border: Line2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	border.closed = true
	border.points = area.polygon

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("add_gravity_field"):
		body.add_gravity_field(self)

func _on_body_exited(body: Node2D) -> void:
	if body.has_method("remove_gravity_field"):
		body.remove_gravity_field(self)

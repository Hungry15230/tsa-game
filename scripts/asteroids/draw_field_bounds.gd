extends Line2D

func _ready() -> void:
	var parent := get_parent()
	print("Parent of Outer field: ", parent)
	var field := parent.get_node_or_null("Field") as CollisionPolygon2D
	var field_fill := parent.get_node_or_null("FieldFill") as Polygon2D
	
	if field:
		points = field.polygon
		closed = true
		if field_fill:
			field_fill.polygon = field.polygon

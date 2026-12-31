extends PanelContainer

const ITEM_SCENE := preload("res://scenes/inventory_item.tscn")

@export var slot_count: int = 28
@export var grid: GridContainer

func _ready() -> void:
	create_empty_slots()

func create_empty_slots() -> void:
	for child in grid.get_children():
		child.queue_free()
	
	for i in slot_count:
		var slot = ITEM_SCENE.instantiate()
		grid.add_child(slot)

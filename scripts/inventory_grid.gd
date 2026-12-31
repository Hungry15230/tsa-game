extends PanelContainer

const ITEM_SCENE := preload("res://scenes/ui/inventory/inventory_item.tscn")

@export var inventory_slots: Array[SlotData] = []
@export var grid: GridContainer

func _ready() -> void:
	create_empty_slots()

func create_empty_slots() -> void:
	for child in grid.get_children():
		child.queue_free()
	
	for slot_data in inventory_slots:
		var slot = ITEM_SCENE.instantiate()
		grid.add_child(slot)
		slot.set_slot_data(slot_data)

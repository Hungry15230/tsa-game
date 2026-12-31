extends PanelContainer

@export var icon: TextureRect
@export var count_label: Label

func set_slot_data(slot_data: SlotData) -> void:
	if slot_data == null or slot_data.item == null:
		icon.texture = null
		count_label.text = ""
		tooltip_text = ""
		return
	
	icon.texture = slot_data.item.icon
	# Remember that %s is just the var placeholder
	tooltip_text = "%s\n%s" % [slot_data.item.name, slot_data.item.description]
	count_label.text = str(slot_data.quantity) if slot_data.quantity > 1 else ""

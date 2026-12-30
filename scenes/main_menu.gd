extends Control

@export var play_button: Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play_button.pressed.connect(_play_button_pressed)

func _play_button_pressed() -> void:
	print("Play game.")
	get_tree().change_scene_to_file("res://scenes/world.tscn")

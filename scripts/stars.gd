extends ColorRect

# List of star patterns to use
@export var patterns: Array[Texture2D] = []

func _ready() -> void:
	
	if patterns.is_empty(): 
		return
	
	# chooses at random
	var random_texture: Texture2D = patterns.pick_random()
	
	# Assign it to the shader
	# Looks in this node's material, then into the shader material, than into shader paramaters, then the pattern paramater
	var mat := material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("pattern", random_texture)

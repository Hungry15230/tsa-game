shader_type canvas_item;

uniform vec4 particle_color : source_color = vec4(0.4, 0.9, 1.0, 1.0);
uniform float speed = 1.0;
uniform float density = 5.0;
uniform float particle_size = 0.25;

// random hash for staggering particles
float hash(float n) {
	return fract(sin(n) * 43758.5453123);
}

void fragment() {
	// Grid cells along the perimeter (x) and inward depth (y)
	float cell_x = floor(UV.x * density);
	float local_x = fract(UV.x * density);
	
	// Offset each column's timing so particles don't move in a flat wall
	float offset = hash(cell_x);
	float travel = fract(-UV.y - TIME * speed + offset);
	
	// Center of each particle cell
	vec2 dist = vec2(local_x - 0.5, travel - 0.5);
	float dot_mask = 1.0 - smoothstep(particle_size * 0.5, particle_size, length(dist));
	
	// Fade in at the outer edge (UV.y = 0) and fade out as they travel inward (UV.y = 1)
	float edge_fade = smoothstep(0.0, 0.2, UV.y) * (1.0 - smoothstep(0.6, 1.0, UV.y));
	
	COLOR = particle_color;
	COLOR.a *= dot_mask * edge_fade;
}

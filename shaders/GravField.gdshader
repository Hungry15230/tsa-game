shader_type canvas_item;

uniform vec4 particle_color : source_color = vec4(0.4, 0.8, 1.0, 1.0);
uniform float speed = 0.8;          // Flip sign (+ or -) to reverse inward/outward
uniform float density_along = 20.0; // Repeats along the perimeter
uniform float density_across = 2.0; // Layers across the width of the line
uniform float particle_size = 0.15; // Radius of each dot (0.0 to 0.5)

// Simple 2D hash for randomizing dot positions inside grid cells
vec2 hash22(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

void fragment() {
	// Scale UVs into a grid and scroll UV.y perpendicular to the line
	vec2 grid_uv = vec2(UV.x * density_along, UV.y * density_across - TIME * speed);
	
	vec2 cell_id = floor(grid_uv);
	vec2 cell_uv = fract(grid_uv);
	
	// Random offset within each cell so particles don't look like a rigid grid
	vec2 rand = hash22(cell_id);
	vec2 dot_pos = 0.2 + 0.6 * rand; // Keep dots away from cell borders to avoid clipping
	
	// Draw a soft circular dot
	float dist = length(cell_uv - dot_pos);
	float dot_alpha = smoothstep(particle_size, particle_size * 0.2, dist);
	
	// Fade smoothly at the outer edge (UV.y = 0) and inner edge (UV.y = 1)
	float edge_fade = sin(UV.y * PI);
	
	// Optional: subtle solid border line on the very outside edge
	float border_line = smoothstep(0.08, 0.0, UV.y) * 0.5;
	
	float final_alpha = max(dot_alpha * edge_fade, border_line);
	COLOR = vec4(particle_color.rgb, particle_color.a * final_alpha);
}

shader_type spatial;
// Alternative isolated QA material. Default depth test retained: no x-ray.
render_mode unshaded, cull_front, depth_draw_never, world_vertex_coords;
uniform float width_m : hint_range(0.015, 0.10) = 0.055;
uniform vec4 outline_color : source_color = vec4(0.99, 0.68, 0.18, 1.0);
void vertex() {
	VERTEX += normalize(NORMAL) * width_m;
}
void fragment() {
	ALBEDO = outline_color.rgb;
	EMISSION = outline_color.rgb * 0.12;
}

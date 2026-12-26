shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

// The original batch already carries ink, rune tint and fading opacity.
// Give the narrow spine headroom for glow without widening the outer veil.
uniform float flash_gain = 1.0;
void fragment() {
	float spine = smoothstep(0.32, 0.84, COLOR.a);
	float peak = max(COLOR.r, max(COLOR.g, COLOR.b));
	float energy = 0.78 * spine * smoothstep(0.64, 0.97, peak);
	ALBEDO = COLOR.rgb * (1.0 + flash_gain * energy);
	ALPHA = COLOR.a;
}

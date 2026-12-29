shader_type spatial;
render_mode cull_disabled;

// Per copy: gust phase, warmth, value, flexibility. No animation on rocks.
void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float phase = dot(root.xz, vec2(0.63, 0.39)) + TIME * 1.65;
	float sway = sin(phase) + 0.35 * sin(2.4 * phase + INSTANCE_CUSTOM.r * 6.28318);
	float tip = smoothstep(0.015, 0.50, VERTEX.y);
	VERTEX.xz += vec2(0.044, 0.017) * sway * tip * INSTANCE_CUSTOM.a;
	float warm = INSTANCE_CUSTOM.g - 0.5;
	COLOR.rgb *= vec3(1.0 + warm * 0.31, 1.0, 1.0 - warm * 0.34);
	COLOR.rgb *= (0.79 + 0.32 * INSTANCE_CUSTOM.b) * (0.64 + 0.44 * smoothstep(0.0, 0.16, VERTEX.y));
}

void fragment() {
	vec3 paint = clamp(COLOR.rgb, vec3(0.0), vec3(1.0));
	if (OUTPUT_IS_SRGB) {
		paint = pow(paint, vec3(0.454545));
	}
	ALBEDO = paint;
	ROUGHNESS = 0.89;
}

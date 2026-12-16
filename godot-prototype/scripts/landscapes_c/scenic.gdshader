shader_type spatial;
render_mode cull_back;
varying vec3 point;

void vertex() {
	point = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	// Street lamps, warm windows and cool gems are painted into the mesh.
	float bright = smoothstep(0.96,1.0,max(COLOR.r,max(COLOR.g,COLOR.b)));
	float glow = bright*(0.74+0.1*sin(TIME*3.3+point.x)+0.05*cos(TIME*6.8+point.z));
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = pow(paint,vec3(0.454545));
	}
	ALBEDO = paint;
	EMISSION = paint*glow;
	ROUGHNESS = 0.86;
}

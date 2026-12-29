shader_type spatial;
render_mode cull_back;
varying vec3 point;
uniform int motion;
uniform vec2 hinge;
uniform float rate;
uniform float amplitude;

void vertex() {
	if (motion != 0) {
		float phase = dot(MODEL_MATRIX[3].xz,vec2(0.43,0.29));
		float cycle = TIME*rate+phase;
		if (motion == 3) {
			VERTEX.y += amplitude*sin(cycle);
		} else {
			float angle = motion == 1 ? cycle : amplitude*sin(cycle);
			mat2 turn = mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
			VERTEX.xy = hinge+turn*(VERTEX.xy-hinge);
			NORMAL.xy = turn*NORMAL.xy;
		}
	}
	point = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	// Street lamps, warm windows and cool gems are painted into the mesh.
	float peak = max(COLOR.r,max(COLOR.g,COLOR.b));
	float chroma = peak-min(COLOR.r,min(COLOR.g,COLOR.b));
	// Keep pale snow and limestone below the luminous paint mask.
	float bright = smoothstep(0.91,0.99,peak)*smoothstep(0.14,0.38,chroma);
	float warmth = smoothstep(0.03,0.37,COLOR.r-COLOR.b);
	float flicker = 0.09*sin(TIME*3.3+point.x)+0.05*cos(TIME*6.8+point.z);
	float glow = bright*(1.48+warmth*flicker);
	vec3 paint = COLOR.rgb;
	if (OUTPUT_IS_SRGB) {
		paint = pow(paint,vec3(0.454545));
	}
	ALBEDO = paint;
	EMISSION = paint*glow;
	ROUGHNESS = 0.86;
}

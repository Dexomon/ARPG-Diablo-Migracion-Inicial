// World-space projection for static props with no authored tangents.
// Walls: V runs down. Horizontal faces: V runs toward +Z.
vec3 projection_weights(vec3 n) {
	vec3 w = n * n;
	w *= w;
	return w / max(dot(w, vec3(1.0)), 0.0001);
}

vec3 tile_color(sampler2D paint, vec3 p, vec3 w) {
	return texture(paint, vec2(p.z, -p.y)).rgb * w.x
	     + texture(paint, p.xz).rgb * w.y
	     + texture(paint, vec2(p.x, -p.y)).rgb * w.z;
}

// Read RG only, including two-channel normal imports. OpenGL +Y is -V.
// Blend perturbations, not axis normals, to preserve curved silhouettes.
vec3 tile_relief(sampler2D relief_map, vec3 p, vec3 w) {
	vec2 x_side = texture(relief_map, vec2(p.z, -p.y)).rg * 2.0 - 1.0;
	vec2 top = texture(relief_map, p.xz).rg * 2.0 - 1.0;
	vec2 z_side = texture(relief_map, vec2(p.x, -p.y)).rg * 2.0 - 1.0;
	return vec3(0.0, x_side.y, x_side.x) * w.x
	     + vec3(top.x, 0.0, -top.y) * w.y
	     + vec3(z_side, 0.0) * w.z;
}

vec3 raised_normal(vec3 base, vec3 delta, float strength) {
	return normalize(base + (delta - base * dot(base, delta)) * strength);
}

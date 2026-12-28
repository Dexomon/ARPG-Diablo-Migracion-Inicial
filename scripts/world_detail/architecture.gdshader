shader_type spatial;
render_mode diffuse_burley;
#include "res://scripts/world_detail/normal_projection.gdshaderinc"

uniform sampler2D stone_map : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D wood_map : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D roof_map : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tile_metres = vec3(1.0);
uniform bool flat_detail;
uniform bool relief_enabled = false;
uniform int kind = 0;
varying vec3 p;
varying vec3 n;
varying flat float finish_id;

void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	finish_id = float(kind);
	if (kind == 5) {
		// MultiMesh: a finish selector per part, preserving instance tint.
		finish_id = floor(INSTANCE_CUSTOM.r * 3.0 + 0.5);
		// Village prisms have independent width, depth and pitch.
		mat3 axes = mat3(MODEL_MATRIX);
		vec3 size_sq = vec3(dot(axes[0],axes[0]), dot(axes[1],axes[1]), dot(axes[2],axes[2]));
		n = normalize(axes * (NORMAL / max(size_sq, vec3(0.000001))));
	}
}

void fragment() {
	vec3 base = normalize(n);
	vec3 w = projection_weights(base);
	vec3 delta = vec3(0.0);
	if (!flat_detail && relief_enabled && finish_id > 0.5) {
		if (finish_id < 1.5) {
			delta = tile_relief(stone_map, p / tile_metres.x, w);
		} else if (finish_id < 2.5) {
			delta = tile_relief(wood_map, p / tile_metres.y, w);
		} else if (finish_id < 3.5) {
			delta = tile_relief(roof_map, p / tile_metres.z, w);
		} else {
			// Mixed single-surface houses. Reserve slate for the upper slopes.
			float slope = smoothstep(0.35, 0.7, base.y) * smoothstep(2.1, 2.8, p.y);
			delta = mix(tile_relief(stone_map, p / tile_metres.x, w),
			            tile_relief(roof_map, p / tile_metres.z, w), slope);
		}
	}
	NORMAL = mat3(VIEW_MATRIX) * raised_normal(base, delta, 0.72);
	ALBEDO = COLOR.rgb;
	ROUGHNESS = kind == 5 ? 0.86 : 0.83;
}

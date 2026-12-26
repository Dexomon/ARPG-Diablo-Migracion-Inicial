shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://scripts/world_detail/normal_projection.gdshaderinc"

uniform sampler2D surface_a : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D surface_b : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D surface_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_a : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_b : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_c : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tile_metres = vec3(1.0);
uniform bool flat_detail;
uniform bool relief_enabled = false;
uniform int style = 0;
varying vec3 p;
varying vec3 n;

void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 base = normalize(n) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 w = projection_weights(base);
	vec3 paint = tile_color(surface_a, p / tile_metres.x, w);
	vec3 relief = vec3(0.0);
	if (!flat_detail && relief_enabled) {
		relief = tile_relief(normal_a, p / tile_metres.x, w);
	}
	if (style != 0) {
		float blend = style == 1 ? smoothstep(0.0, 0.08, COLOR.g - COLOR.r) : smoothstep(0.25, 0.75, abs(base.y));
		paint = mix(paint, tile_color(surface_b, p / tile_metres.y, w), blend);
		if (!flat_detail && relief_enabled) {
			relief = mix(relief, tile_relief(normal_b, p / tile_metres.y, w), blend);
		}
	}
	if (style == 2) {
		float trim = smoothstep(0.04, 0.15, COLOR.r - COLOR.b) * 0.45;
		paint = mix(paint, tile_color(surface_c, p / tile_metres.z, w), trim);
		if (!flat_detail && relief_enabled) {
			relief = mix(relief, tile_relief(normal_c, p / tile_metres.z, w), trim);
		}
	}
	NORMAL = mat3(VIEW_MATRIX) * raised_normal(base, relief, 0.78);
	ALBEDO = COLOR.rgb * mix(vec3(1.0), paint * 1.8, 0.58);
	ROUGHNESS = 0.94;
}

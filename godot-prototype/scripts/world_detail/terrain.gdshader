shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://scripts/world_detail/normal_projection.gdshaderinc"
uniform sampler2D surface_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool flat_detail;
uniform bool relief_enabled = false;
uniform vec4 ground_color : source_color = vec4(.2,.25,.2,1.);
uniform vec4 accent_color : source_color = vec4(.4,.45,.3,1.);
uniform vec4 road_color : source_color = vec4(.4,.35,.26,1.);
uniform sampler2D road_mask : filter_nearest, repeat_disable;
uniform vec2 grid_size = vec2(1.);
uniform float tile_size = 9.;
uniform bool wall_surface = false;
uniform sampler2D surface_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform float texture_span=3.;
uniform bool detail_texture_available=false;
varying vec3 world_pos;
varying vec3 world_normal;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453);
}
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	vec2 u=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);
}
float segment(vec2 p,vec2 endpoint) {
	return length(p-endpoint*clamp(dot(p,endpoint)/dot(endpoint,endpoint),0.,1.));
}
void vertex() { world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment() {
	vec2 p=world_pos.xz;
	if(wall_surface && abs(world_normal.y)<.65) { p=vec2(world_pos.x+world_pos.z,world_pos.y); }
	float coarse=noise2(p*.23)*.52+noise2(p*.62)*.28+noise2(p*2.2)*.14+noise2(p*8.)*.06;
	float grit=noise2(p*16.);
	vec3 col=mix(ground_color.rgb,accent_color.rgb,smoothstep(.35,.84,coarse)*.67);
	col*=.78+grit*.44;
	if(!wall_surface) {
		vec2 grid=p/tile_size+grid_size*.5;
		vec2 cell=floor(grid);
		vec2 local=fract(grid)-.5;
		vec4 edges=texture(road_mask,(cell+.5)/grid_size);
		float d=2.;
		if(edges.r>.5) d=min(d,segment(local,vec2(0.,-.5)));
		if(edges.g>.5) d=min(d,segment(local,vec2(.5,0.)));
		if(edges.b>.5) d=min(d,segment(local,vec2(0.,.5)));
		if(edges.a>.5) d=min(d,segment(local,vec2(-.5,0.)));
		float path=1.-smoothstep(.15,.27,d+(noise2(p*1.1)-.5)*.08);
		col=mix(col,road_color.rgb*(.81+coarse*.33+grit*.12),path*.91);
	} else {
		float strata=sin(p.y*10.+noise2(p*1.8)*4.);
		col*=.85+.15*smoothstep(-.7,.4,strata);
	}
	if (detail_texture_available) {
		vec3 base = normalize(world_normal);
		vec3 w = projection_weights(base);
		vec3 coords = world_pos / texture_span;
		col *= mix(vec3(1.0), tile_color(surface_tex, coords, w) * 1.7, 0.42);
		if (!flat_detail && relief_enabled) {
			NORMAL = mat3(VIEW_MATRIX) * raised_normal(base, tile_relief(surface_normal, coords, w), 0.65);
		}
	}
	ALBEDO=col;
	ROUGHNESS=.92;
}

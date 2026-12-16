shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;
uniform vec4 tint : source_color;
uniform vec2 drift;
uniform float diameter;
uniform bool banks;
varying float fade;

void vertex() {
	// A sliding 48 m window on a world-anchored field, valid for the
	// perspective and orthographic expedition cameras. No frame callbacks.
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	vec3 back = INV_VIEW_MATRIX[2].xyz;
	vec2 center = eye.xz-back.xz*eye.y/max(back.y,0.15);
	float phase = INSTANCE_CUSTOM.w;
	float t = TIME*(0.73+phase*0.44);
	vec2 pos = INSTANCE_CUSTOM.xy*48.0+vec2(t*drift.x,cos(t*0.79+phase*47.0)*0.66);
	vec2 delta = mod(pos-center+24.0,48.0)-24.0;
	float life = fract(INSTANCE_CUSTOM.z+t*drift.y/5.0);
	float y = banks ? 0.14+INSTANCE_CUSTOM.z*0.29 : 0.18+life*5.0;
	vec3 place = vec3(center.x+delta.x,y,center.y+delta.y);
	float edges = 1.0-smoothstep(16.0,23.5,max(abs(delta.x),abs(delta.y)));
	fade = edges*(banks ? 0.082 : sin(life*3.14159265)*(0.5+0.4*phase));
	vec2 size = banks ? vec2(13.0,3.2) : vec2(diameter)*(0.7+phase*0.65);
	vec4 vertex_view = VIEW_MATRIX*vec4(place,1.0);
	vertex_view.xy += VERTEX.xy*size;
	POSITION = PROJECTION_MATRIX*vertex_view;
}

void fragment() {
	vec2 p = UV-0.5;
	float halo = 1.0-smoothstep(0.04,0.5,length(p));
	ALBEDO = tint.rgb;
	ALPHA = fade*halo;
}

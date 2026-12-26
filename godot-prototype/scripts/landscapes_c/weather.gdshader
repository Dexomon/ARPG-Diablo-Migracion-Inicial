shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;
uniform vec4 tint : source_color;
uniform vec2 drift;
uniform float diameter;
uniform bool banks;
// landscape.gd SKY. Dust is the neutral fallback.
uniform int sky;
varying float seed_phase;
varying float flutter;
varying float fade;

void vertex() {
	// A sliding 48 m window on a world-anchored field, valid for the
	// perspective and orthographic expedition cameras. No frame callbacks.
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	vec3 back = INV_VIEW_MATRIX[2].xyz;
	vec2 center = eye.xz-back.xz*eye.y/max(back.y,0.15);
	float phase = INSTANCE_CUSTOM.w;
	seed_phase = phase;
	flutter = TIME*(0.94+phase*0.61)+phase*91.0;
	float t = TIME*(0.73+phase*0.44);
	vec2 pos = INSTANCE_CUSTOM.xy*48.0+vec2(t*drift.x,cos(t*0.79+phase*47.0)*0.66);
	if (sky==1 || sky==6) {
		pos += vec2(sin(flutter*0.93),cos(flutter*0.59))*(0.67+phase);
	} else if (sky==2 || sky==3) {
		pos += vec2(cos(flutter),sin(flutter))*(sky==2 ? 0.28 : 0.68);
	}
	vec2 delta = mod(pos-center+24.0,48.0)-24.0;
	float life = fract(INSTANCE_CUSTOM.z+t*drift.y/5.0);
	float y = banks ? 0.14+INSTANCE_CUSTOM.z*0.29 : 0.18+life*5.0;
	if (!banks && (sky==3 || sky==5)) {
		y = 0.12+life*1.54+0.085*sin(flutter*1.3);
	}
	vec3 place = vec3(center.x+delta.x,y,center.y+delta.y);
	float edges = 1.0-smoothstep(16.0,23.5,max(abs(delta.x),abs(delta.y)));
	fade = edges*(banks ? 0.082 : sin(life*3.14159265)*(0.5+0.4*phase));
	vec2 size = banks ? vec2(13.0,3.2) : vec2(diameter)*(0.7+phase*0.65);
	if (!banks) {
		if (sky==1 && phase>0.72) {
			size *= vec2(2.4,2.1);
		} else if (sky==2) {
			size *= vec2(0.81,1.7);
		} else if (sky==3) {
			size *= 2.3;
			fade *= 0.66+0.32*sin(flutter*1.65);
		} else if (sky==5) {
			size *= vec2(4.3,0.83);
			fade *= 0.58;
		} else if (sky==6) {
			size *= 1.24;
		}
	}
	vec4 vertex_view = VIEW_MATRIX*vec4(place,1.0);
	vertex_view.xy += VERTEX.xy*size;
	POSITION = PROJECTION_MATRIX*vertex_view;
}

void fragment() {
	vec2 p = UV-0.5;
	float halo = 1.0-smoothstep(0.04,0.5,length(p));
	vec3 tone = tint.rgb;
	if (banks) {
		// Two interfering, slowly rolling wisps within each mist bank.
		float scroll = seed_phase*37.0+TIME*0.32;
		vec2 drift_uv = p+vec2(0.0,sin(p.x*8.4+scroll)*0.061);
		float haze = 0.72+0.21*cos(drift_uv.x*22.0+scroll+drift_uv.y*7.1);
		halo *= haze*(0.82+0.19*sin(drift_uv.y*27.0-scroll));
	} else if (sky==1 && seed_phase>0.72) {
		vec2 along = vec2(cos(flutter),sin(flutter));
		float u = dot(along,p);
		float v = dot(vec2(-along.y,along.x),p);
		float width = (0.06+0.11*abs(sin(flutter*0.79)))*max(0.0,1.0-u*u*5.6);
		halo = (1.0-smoothstep(width,width+0.028,abs(v)))*(1.0-smoothstep(0.38,0.46,abs(u)));
		tone *= vec3(0.8,0.56,0.23)*(v>0.0 ? 1.0 : 0.62);
	} else if (sky==2) {
		halo *= 0.72+0.27*sin(flutter*3.8);
		tone += vec3(0.54,0.38,0.12)*halo;
	} else if (sky==3) {
		float core = 1.0-smoothstep(0.04,0.18,length(p));
		halo = 0.25*halo+0.75*core;
		tone += vec3(0.37,0.46,0.19)*core;
	} else if (sky==6) {
		float crystal = abs(p.x)+abs(p.y);
		halo *= 0.64+0.36*(1.0-smoothstep(0.19,0.31,crystal));
	}
	// Emissive centres only on embers and wisps, never snow or fog.
	float spark = (sky==2 || sky==3) ? smoothstep(0.46,0.94,halo) : 0.0;
	ALBEDO = tone*(1.0+1.36*spark);
	ALPHA = fade*halo;
}

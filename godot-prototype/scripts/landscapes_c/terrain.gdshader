shader_type spatial;
render_mode cull_back, diffuse_burley;

uniform vec4 base_tone : source_color;
uniform vec4 patch_tone : source_color;
uniform vec4 paving : source_color;
uniform vec4 inlay : source_color;
uniform float damp;
uniform int trail;
uniform int court;
uniform bool masonry;
uniform bool wall_surface;
uniform bool has_grain;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
uniform float span;
uniform sampler2D atlas : filter_nearest, repeat_disable;
uniform vec2 grid_size;
uniform float tile_size;
uniform vec2 shift;

varying vec3 world_pos;
varying vec3 world_normal;

float hash21(vec2 p) {
	vec3 a = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

float field(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i), hash21(i+vec2(1,0)), f.x),
		mix(hash21(i+vec2(0,1)), hash21(i+vec2(1,1)), f.x), f.y);
}

// Broken joints, offset courses and a narrow bevel in metres.
float cobble(vec2 p, vec2 size, float erosion) {
	vec2 uv = p/size;
	uv.x += 0.5*mod(floor(uv.y),2.0);
	vec2 inset = (0.5-abs(fract(uv)-0.5))*size;
	float seam = min(inset.x,inset.y) + erosion;
	float worn = mix(0.83,1.15,hash21(floor(uv)));
	return worn*(0.49+0.66*smoothstep(0.003,0.046,seam)
		-0.15*smoothstep(0.046,0.104,seam));
}

vec4 flags(float value) {
	return mod(floor(value/vec4(1.0,2.0,4.0,8.0)),2.0);
}

float line_at(float x, float target, float width) {
	return 1.0-smoothstep(width,width+0.047,abs(x-target));
}

// Each court is centred on its actual public sector. The motif crosses cell edges.
vec3 plaza(vec3 under, vec2 p, float stone) {
	float r = length(p);
	float scale = court > 0 ? 12.0 : 4.8;
	vec2 v = abs(p);
	float shape = r;
	float filigree = 0.0;
	float octagon = max(max(v.x,v.y),0.707107*(v.x+v.y));
	if (court == 1) {
		// Lapis and sunburst tesserae.
		shape = octagon;
		filigree = line_at(min(max(v.x,v.y),0.707107*(v.x+v.y)),5.0,0.105);
	} else if (court == 2) {
		// Two interlocking diamonds in cold flagstone.
		shape = (v.x+v.y)*0.8;
		filigree = line_at(max(v.x,v.y),5.0,0.12)+line_at(abs(v.x-v.y),0.0,0.14);
	} else if (court == 3) {
		// Processional galleries in a square colonnade.
		shape = max(v.x,v.y);
		filigree = line_at(min(v.x,v.y),2.0,0.1)+line_at(octagon,6.0,0.12);
	} else if (court == 4) {
		// Eccentric orbit repeated in four quadrants.
		filigree = line_at(length(v-vec2(2.8)),3.8,0.11)+line_at(r,8.3,0.13);
	} else if (trail==5) {
		shape = (v.x+v.y)*0.78;
		filigree = line_at(abs(v.x-v.y),0.86,0.053)*step(0.61,min(v.x,v.y))
			+line_at(v.x+v.y,1.56,0.092)+line_at(min(v.x,v.y),0.0,0.067);
	} else {
		filigree = line_at(octagon,2.6,0.04)+line_at(r,1.2,0.065)
			+line_at(abs(v.x-v.y),0.0,0.04)*step(1.26,r)*step(r,2.56);
	}
	float ring = line_at(shape,scale-0.51,0.09)+line_at(shape,scale-0.87,0.04);
	float joints = clamp(ring+filigree,0.0,1.0);
	vec3 stonework = mix(paving.rgb*0.78,inlay.rgb,joints*0.85)*stone;
	return mix(under,stonework,1.0-smoothstep(scale-0.26,scale,shape));
}

void vertex() {
	world_pos = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment() {
	vec2 p = world_pos.xz;
	bool upright = wall_surface && abs(world_normal.y)<0.6;
	if (upright) {
		p = vec2(world_pos.x+world_pos.z,world_pos.y);
	}
	vec2 q = p+shift;
	mat2 spin = mat2(vec2(0.8,0.6),vec2(-0.6,0.8));
	float cloud = field(spin*q*0.117);
	float moss = field(q*0.59);
	float grit = field(spin*q*3.7)*0.66+field(q*9.0)*0.34;
	float regions = dot(vec3(cloud,moss,grit),vec3(0.57,0.31,0.12));
	vec3 albedo = mix(base_tone.rgb,patch_tone.rgb,smoothstep(0.25,0.75,regions));
	vec3 fleck = vec3(1.0);
	if (has_grain) {
		vec3 detail = texture(grain,q/span).rgb;
		vec3 crossing = texture(grain,vec2(q.y,-q.x)/(span*2.37)).rgb;
		fleck = vec3(0.72)+mix(detail,crossing,cloud)*0.94;
	}
	float erosion = (grit-0.5)*0.035;
	vec2 flag_size = trail==5 ? vec2(0.74) : vec2(1.23,0.76);
	vec2 flag_pos = trail==5 ? spin*p : p;
	float stone = cobble(flag_pos+vec2(0.055,0.064)*(moss-0.5),flag_size,erosion);
	float wet = 0.0;
	if (wall_surface) {
		if (masonry) {
			albedo *= cobble(p,vec2(1.56,0.52),erosion);
		} else {
			float vein = sin(p.y*9.6+cloud*15.0+moss*4.7+grit);
			albedo *= 0.72+0.34*smoothstep(-0.9,0.3,vein);
		}
		if (upright) {
			albedo *= 0.55+0.49*smoothstep(0.0,1.85,world_pos.y);
		}
	} else {
		vec2 grid = p/tile_size+grid_size*0.5;
		vec2 local = fract(grid)-0.5;
		vec4 data = floor(texture(atlas,(floor(grid)+0.5)/grid_size)*255.0+0.5);
		vec4 roads = flags(data.r);
		vec4 walls = flags(data.g);
		vec4 gaps = vec4(local.y,-local.x,-local.y,local.x)+0.5+1.0-walls;
		float edge = min(min(gaps.x,gaps.y),min(gaps.z,gaps.w))*tile_size;
		vec2 run = vec2(local.x,clamp(local.y,-roads.x*0.5,roads.z*0.5));
		vec2 across = vec2(clamp(local.x,-roads.w*0.5,roads.y*0.5),local.y);
		float east = length(local-vec2(across.x,0.0));
		float north = length(local-vec2(0.0,run.y));
		float d = min(north,east)*tile_size;
		if (trail==0) {
			// Widen and bend long footpaths. Taper to the exact line near
			// turns, endpoints and intersections to keep both edges joined.
			bool straight = data.r==5.0 || data.r==10.0;
			float axis = data.r==5.0 ? local.y : local.x;
			float sway = (cloud-0.5)*1.68*(1.0-smoothstep(0.2,0.5,abs(axis)));
			if (straight) {
				d = abs((data.r==5.0 ? local.x : local.y)*tile_size+sway);
			}
		}
		float half_width = court>0 ? 2.32 : (trail==0 ? 1.78 : 1.44);
		float scatter = trail==0 ? (regions-0.5)*1.75+(grit-0.5)*0.4 : erosion;
		float path = (1.0-smoothstep(half_width-0.14,half_width+(trail==0 ? 0.55 : 0.1),d+scatter))
			*step(0.5,dot(roads,vec4(1.0)));
		if (masonry) {
			albedo *= mix(1.0,stone,0.82);
		}
		if (damp>0.0) {
			// Shallow sheets of water stay on the ground, with dry walking lines.
			wet = damp*(1.0-path)*smoothstep(0.34,0.58,1.0-regions);
			float wave = sin(p.x*2.5+p.y*8.2+moss*10.0+TIME*1.14);
			vec3 water = vec3(0.044,0.141,0.153)*(0.83+0.24*cloud);
			albedo = mix(albedo,water+0.061*smoothstep(0.89,1.0,wave)*damp,wet*0.82*damp);
		}
		vec3 road = paving.rgb;
		if (path>0.0) {
			// Lay continuous sleepers across the through road. End the branch
			// against its edge instead of cutting diagonals through the planks.
			bool horizontal = east<north;
			if (max(east,north)*tile_size<=half_width) {
				if (roads.y*roads.w>0.5) {
					horizontal = true;
				} else if (roads.x*roads.z>0.5) {
					horizontal = false;
				}
			}
			vec2 track = horizontal ? vec2(p.x,local.y*tile_size) : vec2(p.y,local.x*tile_size);
			if (trail==0) {
				road *= 0.67+grit*0.64-0.19*line_at(d+0.23*(moss-0.5),0.85,0.09);
			} else if (trail==2 || trail==4) {
				float boards = cobble(track+vec2(0.0,2.0),vec2(0.46,4.0),0.0);
				float rivet = line_at(abs(track.y),1.12,0.035)*line_at(fract(track.x/0.46),0.5,0.058);
				if (trail==2) {
					road *= boards*(0.93+0.07*sin(track.x*61.0+grit));
					road = mix(road,inlay.rgb,rivet*0.74);
				} else {
					road *= mix(0.58,0.94,grit);
					road *= 1.0-0.43*step(0.62,fract(track.x/0.86));
					road = mix(road,vec3(0.095,0.088,0.078),line_at(abs(track.y),0.84,0.068));
				}
			} else {
				road *= stone;
				if (trail==5) {
					road = mix(road,inlay.rgb,0.69*line_at(d,1.08,0.08)
						*step(0.36,fract(track.x*1.12)));
				} else if (trail==3) {
					road = mix(road,inlay.rgb,line_at(d,half_width-0.29,0.057)*0.75);
				}
			}
			albedo = mix(albedo,road,path);
		}
		if (data.b>0.0 && (court>0 || trail==3 || trail==5)) {
			albedo = plaza(albedo,(data.ba-vec2(8.0)+local)*tile_size,stone);
		}
		albedo *= 0.56+0.44*smoothstep(0.0,1.48,edge);
	}
	// Dappled shade, slow and independent of the gameplay clock.
	float shade = field(q*0.14+TIME*vec2(0.027,0.019));
	ALBEDO = albedo*fleck*(0.82+0.21*shade+0.14*grit);
	ROUGHNESS = 0.92-0.59*wet;
	SPECULAR = 0.24+0.38*wet;
}

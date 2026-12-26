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
uniform bool flat_detail;
uniform float bank_height;
uniform vec4 earth : source_color;
uniform bool has_grain;
uniform sampler2D strata : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform int province;
uniform bool foundry;
uniform bool undercroft;
uniform bool canyon;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
// Only pigments are in sRGB. The other maps store linear data.
uniform sampler2D bed_albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bed_normal : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bed_orm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D track_albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D track_normal : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D track_orm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 pbr_span;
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

// Distances to the adjoining open squares, in metres. The same profile
// drives displacement and the smooth shading normal on both sides of a seam.
float bank_at(vec2 offset, vec2 site, vec4 free_side, vec4 free_corner) {
	vec4 d = max(vec4(0.0),tile_size*0.5+vec4(offset.y,-offset.x,-offset.y,offset.x));
	vec4 sides = d+(1.0-free_side)*tile_size;
	vec4 corners = sqrt(d*d+d.wxyz*d.wxyz)+(1.0-free_corner)*tile_size;
	vec4 near_edge = min(sides,corners);
	float distance_m = min(min(near_edge.x,near_edge.y),min(near_edge.z,near_edge.w));
	float crest = field(site*0.31);
	float roll = smoothstep(0.19,0.77,0.52*field(site*0.88)+0.48*crest);
	float toe = 0.82*smoothstep(0.24,0.79,crest);
	float slope = smoothstep(toe,1.10+1.61*roll,distance_m);
	return mix(-0.038,bank_height,slope)+slope*(1.0-slope)*(roll-0.5)*1.18;
}

void vertex() {
	if (wall_surface && bank_height>0.0) {
		float bits = floor(INSTANCE_CUSTOM.x*255.0+0.5);
		vec4 sides = flags(bits);
		vec4 corners = flags(floor(bits/16.0));
		vec2 site = (MODEL_MATRIX*vec4(VERTEX,1.0)).xz+shift;
		vec2 cell = VERTEX.xz;
		VERTEX.y = bank_at(cell,site,sides,corners);
		vec2 h = vec2(0.32,0.0);
		float rise_x = bank_at(cell+h,site+h,sides,corners)-bank_at(cell-h,site-h,sides,corners);
		float rise_z = bank_at(cell+h.yx,site+h.yx,sides,corners)-bank_at(cell-h.yx,site-h.yx,sides,corners);
		NORMAL = normalize(vec3(-rise_x,2.0*h.x,-rise_z));
	}
	world_pos = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment() {
	vec2 p = world_pos.xz;
	bool upright = wall_surface && bank_height<=0.0 && abs(world_normal.y)<0.6;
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
	float tread_mix = 0.0;
	float hardware = 0.0;
	float joint = 0.0;
	bool across_grain = false;
	// RGB data, no gamma conversion. Warp the same seamless texture with
	// world-scale fields to break repetition between adjacent pieces of ground.
	vec3 soil = texture(strata,(q+(moss-0.5)*0.18+cloud*0.57)/12.8).rgb;
	float fracture = soil.g*smoothstep(0.2,0.56,moss);
	// Shale, grit, wind-combed grasses and branching frost. Read in world
	// metres so the texture crosses cell seams without resetting at corners.
	vec3 rock = texture(relief,(q+vec2(cloud,moss)*0.26)/9.2).rgb;
	vec3 flora = texture(patina,(spin*q+0.39*cloud)/10.8).rgb;
	// The relief map stores slopes. Lighting is evaluated by the renderer.
	vec2 shale = rock.rg-vec2(0.502);
	float rough = smoothstep(0.29,0.56,regions+rock.b*0.13);
	float relief_amount = 0.73;
	vec3 shine = vec3(0.0);
	bool hillside = wall_surface && bank_height>0.0;
	if (wall_surface && !hillside) {
		if (masonry) {
			float bricks = cobble(p,vec2(1.56,0.52),erosion);
			joint = 1.0-smoothstep(0.54,0.91,bricks);
			albedo *= bricks;
		} else {
			float vein = sin(p.y*9.6+cloud*15.0+moss*4.7+grit);
			albedo *= 0.72+0.34*smoothstep(-0.9,0.3,vein);
		}
		if (upright) {
			albedo *= 1.0-0.31*fracture;
			// Runoff and exposed veins on the vertical face, fading off at the cap.
			vec2 seams = vec2(q.x*0.057+(moss-0.5)*0.022,q.y*0.09);
			float runnel = texture(patina,seams+cloud*0.19).b;
			runnel = mix(grit,runnel,smoothstep(0.32,0.72,regions)*0.74);
			float ledge = smoothstep(0.34,0.74,cloud*0.65+runnel*0.49);
			albedo *= 0.81+0.33*runnel+0.15*rock.b;
			if (province==0 && !undercroft) {
				albedo = mix(albedo,vec3(0.067,0.132,0.048),ledge*0.67);
			} else if (province==1 && canyon) {
				albedo = mix(albedo,paving.rgb,0.25*rough*ledge);
			} else if (province==2 && !foundry) {
				albedo = mix(albedo,vec3(0.53,0.75,0.78),ledge*(0.26+0.68*flora.g));
			} else {
				albedo = mix(albedo,inlay.rgb,ledge*fracture*0.44);
				if (province==4 || foundry) {
					shine = inlay.rgb*fracture*rough*(0.31+0.17*sin(1.3*TIME+moss*5.0));
				}
			}
			albedo *= 0.55+0.49*smoothstep(0.0,1.85,world_pos.y);
		}
	} else {
		vec2 grid = p/tile_size+grid_size*0.5;
		if (hillside) {
			albedo = mix(earth.rgb,patch_tone.rgb,smoothstep(0.25,0.75,regions));
		}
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
			joint = 1.0-smoothstep(0.54,0.91,stone);
			albedo *= mix(1.0,stone,0.82);
		}
		if (damp>0.0) {
			// Shallow sheets of water stay on the ground, with dry walking lines.
			wet = damp*(1.0-path)*smoothstep(0.34,0.58,1.0-regions);
			float wave = sin(p.x*2.5+p.y*8.2+moss*10.0+TIME*1.14);
			vec3 water = vec3(0.044,0.141,0.153)*(0.83+0.24*cloud);
			albedo = mix(albedo,water+0.061*smoothstep(0.89,1.0,wave)*damp,wet*0.82*damp);
		}
		tread_mix = path;
		vec3 road = paving.rgb;
		float wild = 1.0-path;
		float rim = 1.0-smoothstep(0.05,0.91,abs(d-half_width));
		rim *= step(0.5,data.r);
		// Keep polished routes readable. Gravel catches the light beyond the steps.
		float bank = (0.38+0.47*rim+0.36*rough)*wild*(1.0-wet*0.78);
		relief_amount = (0.28+0.62*bank)*(1.0-0.76*wet);
		vec3 chip = mix(albedo*0.43,paving.rgb*1.37,grit);
		albedo = mix(albedo,chip,rock.b*bank*0.87);
		if (province==0) {
			// Fallen leaves collect along the shoulders and in the lee of walls.
			float litter = soil.r*clamp(0.29+0.48*rim+0.48*moss,0.0,1.0);
			if (!undercroft && trail!=4) {
				float fringe = clamp(0.64*rough+rim,0.0,1.0)*wild;
				vec3 grass = mix(vec3(0.052,0.109,0.016),vec3(0.39,0.43,0.094),grit);
				albedo = mix(albedo,grass,flora.r*fringe*(1.0-0.7*wet));
				albedo += vec3(0.16,0.12,0.028)*flora.g*bank;
			}
			if (trail==0 || trail==2 || !masonry) {
				vec3 leaf = mix(vec3(0.14,0.19,0.052),vec3(0.54,0.27,0.052),grit);
				if (trail==4) {
					leaf = vec3(0.31,0.37,0.41);
				}
				albedo = mix(albedo,leaf,litter*wild);
			} else {
				albedo *= 1.0-0.45*fracture;
				if (!undercroft) {
					albedo = mix(albedo,vec3(0.33,0.23,0.068),litter*wild);
				}
			}
			if (trail==2) {
				vec2 pond = fract((q+shift)/6.7)-0.5;
				float ripple = fract(TIME*0.41+cloud);
				float crest = line_at(length(pond)*6.7,1.43*ripple,0.015);
				albedo += vec3(0.16,0.21,0.19)*crest*wet*(1.0-ripple);
			}
		} else if (province==1) {
			float ripple = mix(0.69,1.27,soil.b);
			if (canyon) {
				float band = sin(q.x*1.29+q.y*3.05+cloud*17.0+grit*0.64);
				float ledge = smoothstep(0.23,0.47,band)-smoothstep(0.72,0.97,band);
				ripple = (0.86+ledge*0.28)*(1.0-fracture*0.78);
			}
			albedo *= mix(1.0,ripple,wild*(masonry ? 0.35 : 0.97));
			albedo += vec3(0.28,0.19,0.096)*flora.g*bank;
			albedo *= 1.0-0.59*flora.r*rim*wild;
			float gust = field(q*vec2(0.12,0.68)-vec2(TIME*0.34,0.0));
			albedo += vec3(0.087,0.056,0.018)*smoothstep(0.59,0.97,gust)*wild;
		} else if (province==2) {
			float drift = smoothstep(0.39,0.68,regions+0.081*soil.b-0.18*rim);
			vec3 ice = mix(albedo,vec3(0.56,0.71,0.79),(foundry ? 0.092 : 0.7)*drift);
			albedo = mix(ice,vec3(0.07,0.19,0.28),fracture*(0.87-drift*0.66));
			if (!foundry) {
				albedo = mix(albedo,vec3(0.72,0.89,0.98),flora.g*wild*(1.0-drift*0.67));
				relief_amount *= 1.0-0.55*drift;
			}
			shine = vec3(0.13,0.32,0.44)*fracture*wet*wild;
		} else if (province==3) {
			albedo *= 1.0-0.62*fracture;
			albedo = mix(albedo,vec3(0.15,0.128,0.067),flora.r*bank*(1.0-stone*0.32));
			albedo = mix(albedo,inlay.rgb,flora.g*wild*fracture);
			albedo = mix(albedo,vec3(0.051,0.044,0.041),soil.r*wild*0.54);
		} else {
			float pulse = 0.52+0.26*sin(1.31*TIME+cloud*7.0);
			vec3 vein = mix(vec3(0.38,0.064,0.028),vec3(0.36,0.12,0.61),step(0.5,inlay.b));
			shine = vein*pulse*fracture*wild;
			shine += vein*pulse*flora.g*rough*wild;
			albedo *= 1.0-0.57*rock.b*wild;
			albedo = mix(albedo,vein,fracture*wild*0.69);
		}
		if (foundry) {
			float fire = fracture*wild*smoothstep(0.27,0.61,regions);
			shine = vec3(0.69,0.16,0.025)*fire*(0.73+0.21*sin(TIME*1.86+grit*5.0));
			albedo *= 1.0-0.39*fire;
		}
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
				across_grain = !horizontal;
				float boards = cobble(track+vec2(0.0,2.0),vec2(0.46,4.0),0.0);
				float rivet = line_at(abs(track.y),1.12,0.035)*line_at(fract(track.x/0.46),0.5,0.058);
				if (trail==2) {
					float grain_line = texture(patina,track/vec2(7.36,4.5)).b;
					road *= boards*(0.58+0.81*grain_line);
					relief_amount *= 1.0-path*0.82;
					road = mix(road,inlay.rgb,rivet*0.74);
					joint = mix(joint,1.0-smoothstep(0.51,0.87,boards),path);
					hardware = rivet*path;
				} else {
					float sleeper = texture(patina,track/vec2(13.76,3.28)).b;
					road *= mix(0.41,1.1,sleeper);
					road *= 1.0-0.43*step(0.62,fract(track.x/0.86));
					float rail = line_at(abs(track.y),0.84,0.068);
					road = mix(road,vec3(0.22,0.20,0.17),rail);
					hardware = rail*path;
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
			// Shallow grit and footprints fade onto the shoulder without
			// covering the walking line or the platform boundaries.
			if (trail==0) {
				albedo *= 1.0-0.41*soil.r*path;
				if (province==2) {
					float side = mod(floor(track.x/0.84),2.0)-0.5;
					vec2 boot = vec2(mod(track.x,0.84)-0.42,track.y-side*0.49);
					float print_mask = 1.0-smoothstep(0.1,0.18,length(boot*vec2(0.71,1.49)));
					albedo *= 1.0-0.36*print_mask*path;
				}
			}
		}
		if (data.b>0.0 && (court>0 || trail==3 || trail==5)) {
			albedo = plaza(albedo,(data.ba-vec2(8.0)+local)*tile_size,stone);
			relief_amount *= 0.24;
			shine *= smoothstep(4.8,6.1,length((data.ba-vec2(8.0)+local)*tile_size));
		}
		// Upper green nibble: narrow walking routes between public stops and
		// the trunk. Texture coordinates are continuous through cell seams.
		if (data.g >= 16.0 && court == 0 && !hillside) {
			vec4 turns = flags(floor(data.g/16.0));
			vec2 stem = vec2(0.0,clamp(local.y,-turns.x*0.5,turns.z*0.5));
			vec2 crossbar = vec2(clamp(local.x,-turns.w*0.5,turns.y*0.5),0.0);
			float radius = min(length(local-stem),length(local-crossbar))*tile_size;
			float worn = 1.0-smoothstep(0.49,0.98,radius+(grit-0.5)*0.34);
			vec3 tread = paving.rgb*(0.66+0.52*soil.r+0.18*moss);
			if (province==0) {
				// Pairs of ruts in the forest loam.
				tread *= 0.69+0.38*smoothstep(0.01,0.15,abs(radius-0.32));
			} else if (province==1) {
				tread = mix(tread,inlay.rgb,smoothstep(0.54,0.79,grit)*0.56);
			} else if (province==2 && !foundry) {
				// Snow compressed along the middle, a pale rim on the banks.
				tread = mix(tread,vec3(0.66,0.77,0.85),smoothstep(0.35,0.72,radius));
			} else if (province==3) {
				tread *= stone;
			} else {
				shine += inlay.rgb*worn*fracture*0.34;
			}
			float wear = worn*(1.0-path);
			if (trail!=2 && trail!=4) {
				tread_mix += wear;
			}
			albedo = mix(albedo,tread,wear*0.86);
			relief_amount *= 1.0-0.52*wear;
			wet *= 1.0-wear;
			if (data.r>0.0) {
				// Wayfarers' mark: broken lozenge with an elongated tip
				// facing the side trail, always on the main road.
				vec2 axis = vec2(turns.y-turns.w,turns.z-turns.x);
				vec2 offset = local*tile_size;
				float along = dot(offset,axis);
				float lateral = abs(dot(offset,vec2(axis.y,-axis.x)));
				float line = abs(lateral+abs(along-0.42)*0.62-0.49);
				float mark = (1.0-smoothstep(0.048,0.11,line))*smoothstep(-0.37,-0.18,along);
				albedo = mix(albedo,inlay.rgb,mark);
				shine += inlay.rgb*mark*0.37;
			}
		}
		// Run the same ground treatment up the toe. Only the old city walls
		// use a contact stripe tied to the grid.
		if (hillside) {
			float h = clamp(world_pos.y/bank_height,0.0,1.0);
			float shelf = smoothstep(0.06,0.79,h*(0.66+0.85*moss));
			vec3 cliff = mix(base_tone.rgb,patch_tone.rgb,0.19+0.32*moss);
			float ledges = smoothstep(0.29,0.66,grit+0.24*(soil.b-0.5));
			cliff *= 0.56+0.64*ledges+rock.b*0.29;
			cliff *= 1.0-0.58*fracture;
			if (province==0) {
				cliff = mix(cliff,vec3(0.093,0.16,0.05),flora.r*0.74);
			} else if (province==2 && !foundry) {
				cliff = mix(cliff,vec3(0.57,0.71,0.79),max(flora.g,0.67*h));
			} else if (province==4 || foundry) {
				shine = inlay.rgb*fracture*rough*0.48*shelf;
			}
			albedo = mix(albedo,cliff,shelf)*(1.0-0.32*sin(3.14159*h));
		} else if (court>0) {
			albedo *= 0.86+0.14*smoothstep(0.0,0.55+1.22*moss,edge);
		}
	}
	// Dappled shade, slow and independent of the gameplay clock.
	float shade = field(q*0.14+TIME*vec2(0.027,0.019));
	// Derivatives are evaluated outside the varying road branches. UVs stay
	// in metres across chunk boundaries. Board grain turns with the walkway.
	vec2 ground_uv = (q+0.12*vec2(cloud,moss))/pbr_span.x;
	vec2 road_uv = (across_grain ? p.yx : p)/pbr_span.y;
	vec3 dye = mix(texture(bed_albedo,ground_uv).rgb,texture(track_albedo,road_uv).rgb,tread_mix);
	vec3 orm = mix(texture(bed_orm,ground_uv).rgb,texture(track_orm,road_uv).rgb,tread_mix);
	vec2 bed_xy = texture(bed_normal,ground_uv).rg*2.0-1.0;
	vec2 wood_xy = texture(track_normal,road_uv).rg*2.0-1.0;
	vec2 slope = mix(bed_xy,across_grain ? wood_xy.yx : wood_xy,tread_mix);
	slope += shale*relief_amount*0.75*(1.0-tread_mix);
	slope *= (1.0-0.93*wet)*(1.0-0.78*hardware);

	// Use the interpolated bank gradient instead of the triangle normal. Orient the
	// texture normal in world space before converting to Godot view space.
	vec3 dx = dFdx(world_pos);
	vec3 dy = dFdy(world_pos);
	vec3 n = normalize(world_normal);
	vec3 perturb = upright ? vec3(slope.x,slope.y,slope.x) : vec3(slope.x,0.0,slope.y);
	perturb -= n*dot(n,perturb);
	// The bevel follows the very same joints used to colour the masonry.
	vec3 side_x = cross(dy,n);
	vec3 side_y = cross(n,dx);
	float area = dot(dx,side_x);
	vec3 bevel = (dFdx(joint)*side_x+dFdy(joint)*side_y)*sign(area)*0.016/max(abs(area),0.0000001);
	NORMAL = normalize(mat3(VIEW_MATRIX)*(flat_detail ? n : n+perturb+bevel/max(1.0,2.6*length(bevel))));

	vec3 tint = dye/(OUTPUT_IS_SRGB ? 0.73 : 0.50);
	albedo *= mix(vec3(1.0),tint,(1.0-0.85*wet)*(1.0-hardware)*0.81);
	ALBEDO = clamp(albedo*fleck*(0.82+0.21*shade+0.14*grit),vec3(0.0),vec3(1.0));
	AO = mix(orm.r*(1.0-0.33*joint),1.0,wet);
	METALLIC = mix(orm.b,0.88,hardware);
	float dry = clamp(orm.g+joint*0.14-0.065*rock.b,0.24,0.98);
	ROUGHNESS = mix(mix(dry,0.31+grit*0.13,hardware),0.15+grit*0.08,wet);
	// Preserve the coloured edges of veins. Only their hot cores radiate.
	float peak = max(shine.r,max(shine.g,shine.b));
	float ember = (foundry || province==4) ? smoothstep(0.085,0.45,peak) : 0.0;
	EMISSION = shine*(1.0+2.65*ember);
	SPECULAR = mix(0.46,0.35,wet);
}

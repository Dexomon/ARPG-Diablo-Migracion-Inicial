shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D surface_a : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D surface_b : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D surface_c : source_color, repeat_enable, filter_linear_mipmap;
uniform int style = 0;
varying vec3 p;
varying vec3 n;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
	vec3 w=pow(abs(normalize(n)),vec3(4.));
	w/=max(dot(w,vec3(1.)),.001);
	vec2 uv=p.xz*.7;
	if(w.y<.5){uv=vec2(p.x+p.z,p.y)*.7;}
	vec3 a=texture(surface_a,uv).rgb;
	vec3 b=texture(surface_b,uv).rgb;
	vec3 c=texture(surface_c,uv).rgb;
	vec3 t=a;
	if(style==1){t=mix(a,b,smoothstep(.00,.08,COLOR.g-COLOR.r));}
	if(style==2){t=mix(a,b,smoothstep(.25,.75,abs(n.y)));t=mix(t,c,smoothstep(.04,.15,COLOR.r-COLOR.b)*.45);}
	ALBEDO=COLOR.rgb*mix(vec3(1.),t*1.8,.58);
	ROUGHNESS=.94;
}

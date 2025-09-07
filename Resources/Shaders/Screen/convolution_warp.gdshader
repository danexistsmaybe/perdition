shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform sampler2D noise : repeat_enable;
uniform vec4 edge_color = vec4(1,0,0,1);
uniform float seed = 0;

uniform float strength : hint_range(0, 5, .05) = 1;
uniform float zoom_factor = 1.;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 warp_delta = vec2(
			texture(noise, .004*TIME+.1*UV+seed).x/3. - texture(noise, -.004*TIME+.1*UV+seed).x/3.,
			texture(noise, -.004*TIME+.1*UV+seed).x/3. - texture(noise, .004*TIME+.1*UV+seed).x/3.
		);
		
		
	float pulse = max(0., 5.*texture(noise, vec2(seed - 250. + .004*TIME)).r - 1.5);
		
	vec2 warped = SCREEN_UV + pulse*strength*warp_delta;
	
	
	vec2 warped_logit = vec2(
		1./(1.+pow(E,zoom_factor*-5.*(warped.x - .5))),
		1./(1.+pow(E,zoom_factor*-5.*(warped.y - .5)))
	);
	
	vec2 frag_size = SCREEN_PIXEL_SIZE;
	vec4 a = texture(screen_texture, warped_logit - frag_size);
	vec4 b = texture(screen_texture, warped_logit - vec2(0,frag_size.y));
	vec4 c = texture(screen_texture, warped_logit + vec2(frag_size.x, -1.*frag_size.y));
	
	vec4 d = texture(screen_texture, warped_logit - vec2(frag_size.x, 0));
	vec4 e = texture(screen_texture, warped_logit);
	vec4 f = texture(screen_texture, warped_logit + vec2(frag_size.x, 0.));
	
	vec4 g = texture(screen_texture, warped_logit + vec2(-1.*frag_size.x, frag_size.y));
	vec4 h = texture(screen_texture, warped_logit + vec2(0, frag_size.y));
	vec4 i = texture(screen_texture, warped_logit + frag_size);
	
	vec4 convolution = length(-1.*(a+b+c+d+f+g+h+i)+8.*e)>pow(pulse*strength, -1.) ? vec4(0,0,0,1) : vec4(1,1,1,1);
	if (convolution.r == 0.) {
		convolution.a = 1.;
		COLOR = edge_color;
	} else {
		COLOR = vec4(0,0,0,0);
	}
	//convolution.g = e.g;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

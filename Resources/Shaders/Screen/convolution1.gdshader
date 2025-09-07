shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;



void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 frag_size = TEXTURE_PIXEL_SIZE;
	vec4 a = texture(screen_texture, SCREEN_UV - frag_size);
	vec4 b = texture(screen_texture, SCREEN_UV - vec2(0,frag_size.y));
	vec4 c = texture(screen_texture, SCREEN_UV + vec2(frag_size.x, -1.*frag_size.y));
	
	vec4 d = texture(screen_texture, SCREEN_UV - vec2(frag_size.x, 0));
	vec4 e = texture(screen_texture, SCREEN_UV);
	vec4 f = texture(screen_texture, SCREEN_UV + vec2(frag_size.x, 0));
	
	vec4 g = texture(screen_texture, SCREEN_UV + vec2(-1.*frag_size.x, frag_size.y));
	vec4 h = texture(screen_texture, SCREEN_UV + vec2(0, frag_size.y));
	vec4 i = texture(screen_texture, SCREEN_UV + frag_size);
	
	vec4 convolution = -1.*(a + d + f) + -9.*e;
	convolution.g = e.g;
	convolution.a = 1.;
	COLOR = convolution;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

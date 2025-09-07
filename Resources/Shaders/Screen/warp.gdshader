shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D noise : repeat_enable;
uniform float strength; // 0 will be nothing. .7 was the value I thought was good.  1. might be too strong


void vertex() {
	// Called for every vertex the material is visible on.
}

vec2 softplus(vec2 x) {
	float B = 20.; // higher B approximates the identity function for more of the domain
	return vec2(
		(1./B)*log(1. + pow(E, B*x.x)),
		(1./B)*log(1. + pow(E, B*x.y))
	);
}

void fragment() {
	vec2 warp_delta = vec2(
			texture(noise, .005*TIME+.1*UV).x/5. - texture(noise, -.005*TIME+.1*UV).x/5.,
			texture(noise, -.005*TIME+.1*UV).x/5. - texture(noise, .005*TIME+.1*UV).x/5.
		);
	vec2 warped = SCREEN_UV + strength*warp_delta;
	vec2 warped_logit = warped - softplus(warped - 1.) + softplus(-1.*warped);
	
	
	/*vec2(
		// 1./(1.+pow(E,-2.*(warped.x - .5))),
		// 1./(1.+pow(E,-2.*(warped.y - .5)))
	);*/
	vec4 warp = texture(screen_texture, warped_logit);
	COLOR = warp;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

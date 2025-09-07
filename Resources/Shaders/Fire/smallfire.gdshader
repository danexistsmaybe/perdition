shader_type canvas_item;

uniform sampler2D noise : repeat_enable;

const vec2 resolution = vec2(24.);
uniform float curve = 1.;

void vertex() {
}

void fragment() {
	vec2 pixel_uv = floor(resolution*UV)/resolution;
	vec2 warp = .07*vec2(texture(noise, pixel_uv + .01*TIME + 50.).x, texture(noise, pixel_uv + .01*TIME + 500.).x);
	vec2 stretch = vec2(.5, .2);
	vec2 sample_uv = stretch * (warp + pixel_uv + vec2(0,.7*TIME));
	float noise_sample = texture(noise, sample_uv).x;
	vec4 color = vec4(1,0,0,1); //mix(vec4(1.,0,0,1), vec4(1,.5,0,1), pow(UV.y,3));
	vec4 discretized = vec4(
		floor(8.*color.r)/8.,
		floor(8.*(color.g + .7*noise_sample*pixel_uv.y + .5*pow(pixel_uv.y + .08, 7)))/8.,
		floor(8.*color.b)/8.,
		(.3+noise_sample)*pixel_uv.y
	);

	float negative = texture(noise, stretch * (pixel_uv + vec2(0,.7*TIME) + vec2(500,500))).r;
	float negative_cutout = mix(0,negative, pow(6.*pow(UV.x-.5, 1.5) - UV.y, 1.)); //UV.y < 4.*pow(UV.x-.5, 2) ? .2*negative : 0.;

	COLOR = discretized - curve*vec4(0,0,0,.6*negative_cutout);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

/*
float alpha = texture(noise, floor(resolution*UV + vec2(0,2.*TIME))/resolution).r;
	float r = 2.*distance(UV, vec2(.5, .8));

	vec4 color = mix(vec4(1,1,0,1), vec4(1,0,0,1), 2.*r);

	vec4 continuous = vec4(color.r, color.g, color.b, alpha/(2.*r));
	vec4 discretized = continuous; //floor(continuous*5.)/5.;
	COLOR = discretized;
*/
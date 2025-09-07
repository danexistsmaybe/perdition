shader_type canvas_item;

uniform sampler2D noise : repeat_enable;
uniform bool enable_pulse = false;
uniform float strength = 1.; // 0 will be nothing, not sure how high for a black screen

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 center = vec2(0.5);
	vec2 delta = UV - center;

	float radius = length(delta);          // distance from center
	float angle = atan(delta.y, delta.x);  // angle in radians

	vec2 radial_uv = vec2((angle + PI) / (2.0 * PI), radius);

	float warp = texture(noise, radial_uv + 1000.).x;

	float sample = texture(noise, (radial_uv*vec2(4,1)) + vec2(0,.04*TIME) + vec2(warp)).r;
	
	float pulse = mix(1., (.35 + .7*texture(noise, .005*vec2(TIME)).x), float(enable_pulse));

	vec4 color_cont = vec4(0,0,0,pow(strength,4)*2.*pow(radius, .5) - sample*sample*sample/pow(strength,4));
	
	COLOR = floor(pulse*color_cont * 3.)/3.;
	/*if (sample < .5) {
		COLOR = vec4(0,0,0,3.*radius) + vec4(0,0,0,radius - sample);
	} else {
		COLOR = vec4(0,0,0,3.0*radius);
	}*/
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}

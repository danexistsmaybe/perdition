shader_type canvas_item;

uniform sampler2D noise : repeat_enable;

uniform float strength = .4;
uniform float flow_speed_1 = .01;
uniform float flow_speed_2 = .005;
uniform vec2 flow_direction_1 = vec2(.5,.5);
uniform vec2 flow_direction_2 = vec2(.2,-.8);
uniform float color_resolution = 15.;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 pixel_uv = floor(UV * 128.*10.)/(128.*10.);

	float sample1 = .5*texture(noise, pixel_uv + flow_speed_1*TIME*normalize(flow_direction_1)).x;
	float sample2 = .5*texture(noise, pixel_uv + 100. + flow_speed_2*TIME*normalize(flow_direction_2)).x;

	COLOR = floor(vec4(
		1,1,1,
		COLOR.a*strength*(sample1 + sample2)
	)*color_resolution)/color_resolution;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}

shader_type canvas_item;

uniform vec4 inner_color;
uniform vec4 outer_color;
uniform float linear_scale;
uniform float exp_scale;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	float r = distance(UV, vec2(.5, .5));
	COLOR = mix(inner_color, outer_color, pow(linear_scale*r, exp_scale));
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

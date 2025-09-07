shader_type canvas_item;

uniform vec4 color1;
uniform vec4 color2;
uniform vec2 direction;
uniform float linear_scale;
uniform float exp_scale;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	float t = dot(UV, normalize(direction))/dot(normalize(direction), normalize(direction));
	COLOR = mix(color1, color2, pow(linear_scale*t, exp_scale));
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

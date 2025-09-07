shader_type canvas_item;

uniform float time = .5;
uniform float start_time = 0.;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 sample = texture(TEXTURE, UV);
	sample.a = TIME - start_time > (time)*UV.y ? 1. : 0.;
	COLOR = sample;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec4 color1;
uniform vec4 color2;
uniform vec4 effect_color;
uniform vec2 direction = vec2(1,0);
uniform float linear_scale = 1;
uniform float exp_scale = 1;
uniform float tolerance = .1;


void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if (distance(texture(screen_texture, SCREEN_UV), effect_color) < tolerance) {
		float t = dot(UV, normalize(direction))/dot(normalize(direction), normalize(direction));
		COLOR = mix(color1, color2, pow(linear_scale*t, exp_scale));
	} else {
		COLOR = vec4(0,0,0,0);
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

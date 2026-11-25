shader_type canvas_item;
// Blurs the screen a certain amount, with
// an option to gain clarity around the edges
// via [fade].

uniform sampler2D screen_texture:hint_screen_texture, filter_linear_mipmap;

/* The amount of blur applied. */
uniform float lod: hint_range(0.0, 5) = 0.0;
/* The amount the blur fades around the edges. */
uniform float fade = 0.1;
/* How much to retain the original texture. */
uniform float retention :hint_range(0.0, 1.0) = 0.0;

float lerp(float a, float b, float t)
{
	return a + t*(b-a);
}

void fragment(){
	
	float bias = lerp(lod, 0.0, max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * fade);
	vec4 color = texture(screen_texture, SCREEN_UV, bias);

	COLOR = mix(color, COLOR, retention);
	//COLOR.r = bias;
}
shader_type canvas_item;

uniform float speed = 0.4;
uniform float offset_multiplier = 0.4;
uniform float bars = 12.; // How many vertical bars there are. 

uniform sampler2D noise; // The noise used for bar speed.
uniform sampler2D viewport; // The viewport to use as a texture.

void fragment() {
	
	vec2 new_uv = UV;
	
	float bar_y = round(UV.y * bars) / bars;
	float offset = texture(noise, vec2(0.0, bar_y)).r;
	
	new_uv.x += TIME * (offset - 0.5) * offset_multiplier;
	
	new_uv.x = mod(new_uv.x, 1.0);
	
	
	vec4 result = texture(viewport, new_uv);
	
	// Multiply the alpha channel so alpha
	// modulates still function correctly.
	COLOR.rgb = result.rgb;
	COLOR.a *= result.a;
	
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

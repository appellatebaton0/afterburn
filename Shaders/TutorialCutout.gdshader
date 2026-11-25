shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture;

void fragment() {
	
	// Cutout anywhere where all three channels
	// are the same.
	if (COLOR.r == COLOR.g && COLOR.r == COLOR.b)
	{
		COLOR = texture(screen_texture, SCREEN_UV);
	}
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

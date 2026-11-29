shader_type canvas_item;
// Fills the visible part of a sprite with a single color. Used to draw outlines.
uniform vec4 fill_color : source_color = vec4(1.0);

void fragment() {
	COLOR = vec4(fill_color.rgb, fill_color.a * texture(TEXTURE, UV).a);
}

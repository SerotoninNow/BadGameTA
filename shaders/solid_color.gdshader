shader_type canvas_item;
// fills the visible part of a sprite with a single color. used to draw outlines.
uniform vec4 fill_color : source_color = vec4(1.0);

void fragment() {
	COLOR = vec4(fill_color.rgb, fill_color.a * texture(TEXTURE, UV).a);
}

shader_type canvas_item;
// 주석 안의 hint_depth_texture 는 세지 않는다
/* 묶음 주석 안의
   hint_screen_texture 도 세지 않는다 */
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	COLOR = textureLod(screen_tex, SCREEN_UV, 3.0);
}

shader_type spatial;
render_mode diffuse_toon, specular_disabled;
// 화면 읽기(hint_screen_texture)는 쓰지 않는다 — 주석이라 세지 않는다
/* hint_depth_texture 도 주석 */
uniform vec4 albedo : source_color = vec4(1.0);

void fragment() {
	ALBEDO = albedo.rgb;
}

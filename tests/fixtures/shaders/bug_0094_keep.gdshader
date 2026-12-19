// BUG-0094 시험 견본(tests/integration/scene/test_shader_keeper.gd) — 파일 셰이더는 ShaderKeeper가 그 Shader를 쥔다
shader_type spatial;
render_mode unshaded;

void fragment() {
	ALBEDO = vec3(0.5);
}

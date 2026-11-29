extends Node3D
# 견본(검사기 자기 검증 — 실행하지 않는다). 아래 줄 번호가 expected_bad.txt와 맞아야 한다.


func build(env: Environment, sun: DirectionalLight3D, cam: CameraAttributesPractical) -> void:
	env.ssao_enabled = true
	env.glow_enabled  =  true
	sun.shadow_enabled = true
	cam.auto_exposure_enabled = true
	var gi := VoxelGI.new()
	add_child(gi)
	add_child(ReflectionProbe.new())
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = "shader_type spatial; uniform sampler2D d : hint_depth_texture; void fragment() {}"
	# env.ssr_enabled = true  ← 주석은 세지 않는다
	if env.sdfgi_enabled == true:   # 비교는 대입이 아니다
		pass
	var not_a_setting_enabled := true
	print(not_a_setting_enabled)

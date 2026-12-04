extends Node3D
# 견본(검사기 자기 검증 — 실행하지 않는다): 통과해야 하는 꼴만.
# env.ssao_enabled = true 처럼 주석 안에 적은 것은 세지 않는다. VoxelGI.new() 도 주석이면 괜찮다.


func apply(env: Environment, sun: DirectionalLight3D, on: bool, glow: bool) -> void:
	sun.shadow_enabled = on              # 품질 적용이 정한 값(리터럴 true 아님)
	env.glow_enabled = glow
	env.ssao_enabled = false
	if env.ssr_enabled == true:
		env.ssr_enabled = false
	var probe_name := "ReflectionProbe"   # 이름 문자열일 뿐 .new( 가 아니다
	print(probe_name)
	var light := OmniLight3D.new()
	light.shadow_enabled = false
	add_child(light)
	# 수정 라운드 B-07: 통과 꼴 — false·식 값·읽기·허용 노드·주석 안 env.set_ssr_enabled(true)
	env.set_ssao_enabled(false)
	env.set_glow_enabled(glow)
	sun.set_shadow(on)
	env.set("sdfgi_enabled", false)
	if env.is_ssr_enabled() == true:
		pass
	add_child(ClassDB.instantiate("OmniLight3D"))

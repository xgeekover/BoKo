extends GdUnitTestSuite
## CoreInfo (ARCHITECTURE §12) · AssetKeyTable (DATA_MODEL §1.6). 계획 ID 없음(PS-T05가 버전 일치를 따로 본다).


## (P5-I0 — Queen D-094 · PHASE5_PLAN 단계 1.5) Core 0.2.0 = Phase 5 동결 판(W2~W4 minimum_core_version). 판을 올리면 이 값·project.godot·CHANGELOG를 함께.
## (P5-F1 — Queen D-101) Core PATCH 0.2.1 · (P5-F2 — Queen D-103) Core PATCH 0.2.2.
## (P6-I0 — Queen D-115 · PHASE6_STEP15_BRIEF §3-21) Core MINOR 0.3.0(P6 — 꾸미기·상점·업적·바람방울·소리·읽어 주기·고대비·새 화면 넷): 0.x에서 MINOR가
## 오르면 SemVer 호환 규칙(MODULE_SYSTEM — 같은 MAJOR · 같거나 더 새)상 0.2.x를 요구하던 모듈도 0.3.0에서 읽힌다(같은 MAJOR 0).
## (P6-I1 — Queen D-120 · PHASE6_STEP6_BRIEF 8절 7) Core PATCH 0.3.1(단계 6 고침 BUG-0070~0087 — 0064 제외): 네 모듈 minimum_core_version 0.3.0은
## 그대로 읽힌다(고침뿐 — 새 요구 없음).
## (P6-FL — Queen D-122) Core PATCH 0.3.2(Phase 6 창 게이트 W1을 막은 화면 결함 BUG-0091 · 0092만 — 0.3.1 동결의 예외): 고침뿐, 새 요구 없음.
## (P7-I2 — Queen D-127 · MODULE_SYSTEM 10.3절 "Phase 7" 1) Core PATCH 0.3.3(Phase 7 단계 1 · 3 Core 고침 BUG-0064 · 0088 · 0089 · 0090 · 0093 · 0094 · 0095 ·
## 0096 · 0097 + 발자국 번호 모양 D-142 — 판 올림 한 번): 고침뿐, 새 요구 없음(모듈 minimum_core_version 0.3.0 그대로).
## (P7-F — Queen D-155 · PHASE7_STEP6_BRIEF 3.1-9) Core PATCH 0.3.4(Phase 7 단계 6 Core 고침 BUG-0099 · 0100 · 0101 · BUG-0098 일부 + 미리 그리기 계약 방어 — 판 올림 한 번):
## 고침뿐, 새 요구 없음(모듈 minimum_core_version 0.3.0 그대로).
## (Queen D-176 · PHASE8_STEP15_BRIEF) Core PATCH 0.3.5(Phase 8 — 빠진 약속 D-170 · D-174 + BUG-0103 ~ 0110 + 창 아이콘 · 부팅 그림): 새 요구 없음(모듈 minimum_core_version 0.3.0 그대로).
## (D-188 · ADR-0029) Core MINOR 0.4.0(스튜디오 A단계): 새 기능이라 MINOR. 네 모듈 minimum_core_version 0.3.0은 그대로 읽힌다(0.x = 같거나 더 새).
## (D-193 · D-194 · ADR-0030) Core MINOR 0.5.0(그림 다듬기 · 자동 화질): 모듈 규칙은 같다. (D-203) Core PATCH 0.5.1(BUG-0152 — 탐험 단추는 초점을 받지 않음). (D-207 · ADR-0031 · 0032) Core MINOR 0.6.0(놀이 친구 · 새 음악): 모듈 규칙은 같다. 0.7.0은 아직 없음
func test_core_version_is_semver_0_6_0() -> void:
	assert_str(CoreInfo.CORE_VERSION).is_equal("0.6.0")
	assert_str(str(CoreInfo.core_version())).is_equal("0.6.0")
	assert_str(str(ProjectSettings.get_setting("application/config/version", ""))).is_equal(CoreInfo.CORE_VERSION)
	for v: String in ["0.2.0", "0.2.1", "0.2.2", "0.3.0", "0.3.1", "0.3.2", "0.3.3", "0.3.4", "0.3.5", "0.4.0", "0.5.0", "0.5.1", "0.6.0"]:
		var need: SemVer = SemVer.parse(v)
		assert_bool(CoreInfo.core_version().compare(need) >= 0 and CoreInfo.core_version().major == need.major).override_failure_message(v).is_true()
	for later: String in ["0.6.1", "0.7.0"]:
		assert_bool(CoreInfo.core_version().compare(SemVer.parse(later)) < 0).override_failure_message(later).is_true()


func test_supported_schemas_cover_all_formats() -> void:
	for f: String in ["boko.manifest", "boko.world", "boko.stage", "boko.program", "boko.locale", "boko.blocks",
			"boko.mechanics", "boko.progression", "boko.learning", "boko.asset_keys", "boko.save", "boko.settings",
			"boko.module_report", "boko.module_script_rules", "boko.presets", "boko.instance_lock", "boko.studio_stage", "boko.update_feed"]:
		assert_bool(CoreInfo.knows_format(f)).override_failure_message(f).is_true()
		assert_bool(CoreInfo.supports_schema(f, 1)).override_failure_message(f).is_true()
		assert_bool(CoreInfo.supports_schema(f, 2)).is_false()
		assert_bool(CoreInfo.supports_schema(f, 0)).is_false()
	assert_int(CoreInfo.SUPPORTED_SCHEMAS.size()).is_equal(18)
	assert_bool(CoreInfo.supports_schema("boko.unknown", 1)).is_false()
	assert_int(CoreInfo.max_schema("boko.save")).is_equal(1)


func _sample() -> Dictionary:
	return {"format": "boko.asset_keys", "schema_version": 1.0, "keys": [
		{"key": "core.rig.boko", "kind": "rig", "source": "procedural:boko"},
		{"key": "core.visual.timed_platform", "kind": "visual", "source": "procedural:cloud_platform"},
		{"key": "core.mat.grass_top", "kind": "mat", "source": "res://assets/materials/grass_top.tres", "module_scene_dependency": true},
	]}


func test_asset_key_table_from_dict_and_queries() -> void:
	var r := AssetKeyTable.from_dict(_sample())
	assert_bool(r.ok).is_true()
	var t: AssetKeyTable = r.value
	assert_int(t.size()).is_equal(3)
	assert_bool(t.has_key("core.rig.boko")).is_true()
	assert_str(t.get_source("core.rig.boko")).is_equal("procedural:boko")
	assert_str(t.get_kind("core.mat.grass_top")).is_equal("mat")
	assert_bool(t.is_procedural("core.rig.boko")).is_true()
	assert_bool(t.is_module_scene_dependency("core.mat.grass_top")).is_true()
	assert_bool(t.is_module_scene_dependency("core.rig.boko")).is_false()
	assert_array(t.module_scene_dependency_paths()).contains_exactly(["res://assets/materials/grass_top.tres"])
	assert_str(t.get_source("core.none.x")).is_equal("")
	var again := AssetKeyTable.from_dict(t.to_dict())
	assert_bool(again.ok).is_true()
	assert_array((again.value as AssetKeyTable).keys()).contains_exactly(t.keys())


func test_asset_key_syntax() -> void:
	assert_bool(AssetKeyTable.is_asset_key("core.mesh.tree_round")).is_true()
	assert_bool(AssetKeyTable.is_asset_key("core.mesh")).is_false()
	assert_bool(AssetKeyTable.is_asset_key("adventure.mesh.x")).is_false()
	assert_bool(AssetKeyTable.is_asset_key("core.Mesh.x")).is_false()
	assert_bool(AssetKeyTable.is_asset_key("core..x")).is_false()
	assert_str(AssetKeyTable.kind_of_key("core.sfx.wind_bell")).is_equal("sfx")


func test_asset_key_table_rejects_bad_tables() -> void:
	var cases: Array[Dictionary] = []
	var d := _sample()
	d["format"] = "boko.blocks"
	cases.append(d)
	d = _sample()
	d["schema_version"] = 2
	cases.append(d)
	d = _sample()
	(d["keys"] as Array).append({"key": "core.rig.boko", "kind": "rig", "source": "procedural:x"})   # 중복
	cases.append(d)
	d = _sample()
	(d["keys"] as Array)[0] = {"key": "core.rig.boko", "kind": "mesh", "source": "procedural:boko"}   # kind ≠ 둘째 마디
	cases.append(d)
	d = _sample()
	(d["keys"] as Array)[0] = {"key": "core.rig.boko", "kind": "rig", "source": "http://x"}            # 출처 형식
	cases.append(d)
	d = _sample()
	(d["keys"] as Array)[0] = {"key": "core.rig.boko", "kind": "rig", "source": "procedural:boko", "module_scene_dependency": true}
	cases.append(d)
	for c: Dictionary in cases:
		assert_bool(AssetKeyTable.from_dict(c).ok).override_failure_message(str(c)).is_false()

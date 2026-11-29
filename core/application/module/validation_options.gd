class_name ValidationOptions
extends RefCounted
## ModuleValidator 옵션(MODULE_SYSTEM §5.2). 부팅 = BOOT, CLI·CI = FULL. 차이는 이 객체뿐(P-1 — 검증 코드는 하나).
## Phase 1의 FULL은 BOOT와 같은 검사를 "끝까지 모으기"(P-5)로 돌릴 뿐이다 — F1~F4(씬 로드·스크립트 로드·풀이·자산 예산)는 P4.
enum Profile { BOOT, FULL }
enum StrictMode { AUTO, ALWAYS, NEVER }
var profile: Profile = Profile.BOOT
var strict_lexical: StrictMode = StrictMode.AUTO     # §3.5.4 어휘 검사(중복 키·끝 쉼표·앞자리 0·깊이)
var source_text_checks: StrictMode = StrictMode.AUTO # B* 텍스트 검사(S-4·씬 내장 스크립트·URL) — P4
var is_debug_build: bool = false                     # AUTO 해석(PlatformPort.is_debug_build())
var core_version: SemVer = null                      # null이면 CoreInfo.CORE_VERSION. 테스트·CLI --core-version
var solve: bool = true                               # FULL의 F3 — P4
var inspect_scenes: bool = true                      # FULL의 F1 — P4
var probe_scripts: bool = true                       # FULL의 F2(builtin만, external은 언제나 false) — P4
var set_mode: bool = false


## AUTO → external 또는 디버그 빌드 또는 FULL이면 켠다(§3.5.4 표). ALWAYS·NEVER는 그대로.
func resolves_strict(trust_level: StringName) -> bool:
	match strict_lexical:
		StrictMode.ALWAYS:
			return true
		StrictMode.NEVER:
			return false
	return trust_level == &"external" or is_debug_build or profile == Profile.FULL


func effective_core_version() -> SemVer:
	return core_version if core_version != null else CoreInfo.core_version()


## 보고 머리 `profile` 값(DATA_MODEL §13): &"boot" | &"full"
func profile_name() -> StringName:
	return &"full" if profile == Profile.FULL else &"boot"


## ModuleIssue.phase: 부팅 = &"boot", CLI·CI = &"ci"
func issue_phase() -> StringName:
	return &"ci" if profile == Profile.FULL else &"boot"

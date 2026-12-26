@abstract
class_name SaveStoragePort
extends RefCounted
## 저장소 — 원자적 텍스트 문서 I/O (ARCHITECTURE §5.4, ADR-0007).
## 문서 이름 → 파일: &"settings" → user://settings.json, &"slot_1" → user://saves/slot_1.json
## 정책(복구 순서·검증·마이그레이션)은 SaveManager. 이 포트는 원자적 I/O만.
## (0.6.0 — ADR-0031) 놀이 친구: set_profile이 고른 친구의 자리에서 읽고 쓴다(&"settings"만은 늘 루트). 처음 = p1 = 루트.
enum Copy { PRIMARY, BACKUP, TEMP }
const FP_ABSENT: String = "absent"          # "PRIMARY가 없음"의 지문. 쓰기에 넘기면 "없을 때만 만든다"
const FP_UNCHECKED: String = "unchecked"    # 대조 생략. 설정 문서(&"settings" · &"profile_settings")에만 허용(SM-7)
const FP_UNREADABLE: String = "unreadable"  # get_fingerprint()가 있는 PRIMARY를 읽지 못함. 어떤 실제 지문과도 같지 않다

@abstract func read_text(doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult
## tmp에 쓰기 → flush·닫기 → 다시 읽어 길이·내용 확인 → (기존 BACKUP 삭제) → 기존 PRIMARY를 BACKUP으로 → tmp를 PRIMARY로.
## PRIMARY를 건드리기 직전에 현재 지문을 expected_fingerprint와 비교 — 다르면 아무것도 바꾸지 않고(tmp만 지움)
##   ERR_FILE_ALREADY_IN_USE. 기본값 없음(모든 호출이 지문을 넘긴다). 값의 뜻 —
##   "<size>:<modified_unix>:<sha256 hex>" = 지금 PRIMARY가 그 지문일 때만 쓴다 / FP_ABSENT = PRIMARY가 없을 때만 만든다 /
##   "" = FP_ABSENT와 같다 / FP_UNCHECKED = 대조 생략 — doc == &"settings"일 때만(다른 문서면 ERR_INVALID_PARAMETER) /
##   FP_UNREADABLE = 언제나 불일치 → ERR_FILE_ALREADY_IN_USE.
## 삭제·rename 단계가 실패하면 50 ms 간격 최대 3회 다시 시도. 최종 실패 = ERR_FILE_CANT_WRITE.
@abstract func write_text_atomic(doc: StringName, text: String, expected_fingerprint: String) -> Error
## PRIMARY 지문 "<size>:<modified_unix>:<sha256 hex>"(없으면 FP_ABSENT, 있는데 읽지 못하면 FP_UNREADABLE).
@abstract func get_fingerprint(doc: StringName) -> String
## 메모리 내용을 별도 이름 <doc 줄기>.<suffix>.json(예: slot_1.conflict-<unix>.json)으로 원자적으로 쓴다. 복구 후보가 아니다(SM-8)
@abstract func write_aside(doc: StringName, suffix: String, text: String) -> Error
## 마이그레이션 직전 원본·손상 파일을 지우지 않고 다른 이름으로 보관.
@abstract func preserve_copy(doc: StringName, from_copy: Copy, suffix: String) -> Error
@abstract func exists(doc: StringName, copy: Copy = Copy.PRIMARY) -> bool
## 이제부터 읽고 쓸 친구의 자리. 모르는 이름이면 아무것도 바꾸지 않는다
@abstract func set_profile(profile: StringName) -> void
@abstract func get_profile() -> StringName
## 저장이 있는(원본 · 백업 · 임시 가운데 하나라도) 친구들 — p1 … p6 순서
@abstract func list_profiles() -> Array[StringName]
## 지금 친구를 바꾸지 않고 다른 친구의 문서를 읽는다(고르기 화면의 카드)
@abstract func read_text_of(profile: StringName, doc: StringName, copy: Copy = Copy.PRIMARY) -> StorageReadResult
## 그 친구의 저장 · 스튜디오 · 설정을 profiles/removed_<id>_<unix>/로 옮긴다(지우지 않는다 — 최근 3개만 남긴다). 지금 친구는 ERR_BUSY.
## p1이면 루트의 saves/ · studio/만 옮긴다(루트 settings.json은 컴퓨터의 것이라 그대로)
@abstract func retire_profile(profile: StringName, unix: int) -> Error

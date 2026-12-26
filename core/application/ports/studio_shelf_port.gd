@abstract
class_name StudioShelfPort
extends RefCounted
## 스튜디오 파일 선반(STUDIO.md 5절 · ADR-0029) — 목록 · 새 이름 · 버리기 · 되살리기. 읽고 쓰는 것은 SaveStoragePort 그대로(문서 이름 `st_<8 hex>` →
## `studio/<이름>.json`, SaveFileNames.dir_of — 원자적 쓰기 · 백업 하나가 진행 저장과 같다).

## 선반의 문서 이름(`st_…`만, 이름순)
@abstract func list_docs() -> PackedStringArray
## 아직 없는 새 이름
@abstract func make_id() -> String
## 버린 곳(studio/trash/)으로 옮긴다 — 최근 것만 남긴다. 백업 · 임시 파일도 함께 치운다
@abstract func discard(doc: StringName) -> Error
## 방금 버린 것을 되살린다. 같은 이름이 다시 생겼으면 ERR_ALREADY_EXISTS
@abstract func restore(doc: StringName) -> Error
## (0.6.0 — ADR-0031) 놀이 친구의 선반으로 바꾼다(SaveStoragePort.set_profile과 같은 자리)
@abstract func set_profile(profile: StringName) -> void

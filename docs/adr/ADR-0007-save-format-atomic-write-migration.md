# ADR-0007: 저장 형식(JSON) · 원자적 쓰기 · 백업 · 순차 마이그레이션

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: BRIEF D-011·D-022·D-026, `DATA_MODEL.md` §12, `ARCHITECTURE.md` §5.4·§6.5·§11.1, 실측 G-8

## 맥락

- 원문 §11.1: 로컬 저장, 저장 항목 7개(플레이어 설정·완료 월드·완료 스테이지·획득 보상·경험치·캐릭터 설정·진행 중 미션 상태), 업데이트 뒤 호환을 위한 버전 관리·마이그레이션.
- 아이들은 전원을 그냥 끄거나 창을 닫는다. 저장 중 끊겨도 별·꾸미기가 사라지면 안 된다.
- 실측(G-8, macOS): `DirAccess.rename_absolute(tmp, 기존)`이 기존 파일을 교체한다. **Windows는 미확인**(실기기 없음, D-028).
- Godot `JSON.stringify`는 int를 `3`, float를 `3.0`으로 쓰고, 읽을 때는 모두 float(DATA_MODEL F-1·F-3).

## 결정

1. **형식**: `user://saves/slot_1.json`(`boko.save`)과 `user://settings.json`(`boko.settings`)을 **나눈다**. 각 문서는 `format` + 정수 `schema_version`(D-011). 진행 중인 프로그램 초안(`drafts`)은 저장에 **포함**한다. 개인 항목은 닉네임뿐.
2. **원자적 쓰기**(`FileSaveStorage.write_text_atomic`, 기존 파일 위 rename에 기대지 않음):
   1) `<doc>.tmp`에 쓰고 닫는다 → 2) 다시 읽어 길이·파싱 확인 → 3) 기존 `<doc>.bak`이 있으면 지운다 → 4) 현재 `<doc>`을 `<doc>.bak`으로 rename → 5) `<doc>.tmp`를 `<doc>`으로 rename. 어느 단계에서 끊겨도 정상본 하나(`<doc>`, `.bak`, `.tmp` 중)가 남는다.
3. **읽기·복구 순서**(SaveManager): `<doc>` → `<doc>.tmp`(남아 있고 정상이면) → `<doc>.bak` → 모두 실패면 새 저장으로 시작하되 읽지 못한 파일은 `slot_1.corrupt-<unix>.json`으로 **보관**하고 보호자용 안내.
4. **마이그레이션**: `SaveMigrator`(domain)의 순수 함수 사슬 `migrate_n_to_n1(data) -> Dictionary`. 실행 전 원본을 `slot_1.v<old>.premigrate.bak`로 보관, 결과 검증 후에만 원자적 쓰기. 파일 버전이 Core가 아는 최대보다 크면 **덮어쓰지 않는 읽기 전용 모드**. 버전마다 `tests/fixtures/saves/v<N>/` 견본을 영구 유지.
5. **보존**: 알 수 없는 키, 지금 설치되지 않은 모듈의 진행·초안·꾸미기 항목을 지우지 않는다.
6. **저장 시점**: 스테이지 성공 직후(즉시), 미션 수락, 꾸미기 구매·장착, 설정 변경, 스테이지 나갈 때(초안), 종료 요청 — 그 밖은 30 s 디바운스. 저장 실패는 메모리 진행을 유지하고 다음 기회에 재시도.
7. **D-026**: 저장 데이터의 코인·별·XP·아이템은 실패로 줄지 않고 `best_stars`는 내려가지 않는다.
8. 저장 위치는 `application/config/use_custom_user_dir=true`, `custom_user_dir_name="BoKo"`(OS별 경로는 Phase 1·8 실측).

## 근거

- 설정과 진행을 나누면 한쪽이 깨져도 다른 쪽이 산다.
- "기존 파일 위로 rename"을 쓰지 않는 절차는 Windows rename 의미(미확인)에 의존하지 않는다. `.tmp`·`.bak`이 모두 복구 후보가 되어 어느 시점에 끊겨도 직전 정상본 이상이 남는다(REQ-SAVE-902).
- 순수 함수 마이그레이션은 견본 기반 단위 테스트로 영구 회귀 검사가 된다(REQ-SAVE-009~011).
- 손상 파일을 지우지 않으면 보호자가 지원을 받을 때 원본이 남는다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| Godot `ConfigFile` / `ResourceSaver`(.tres) | `.tres`는 로드 시 스크립트 리소스를 해석할 수 있어 저장 파일이 코드 경로가 될 위험이 있고, 마이그레이션·사람이 읽기·견본 비교가 JSON보다 불편 |
| 바이너리(`store_var`) | 사람이 못 읽음, 버전 간 디버깅 어려움, 크기 이점 미미 |
| 단일 파일 덮어쓰기 | 쓰는 중 끊기면 전체 손실 |
| `rename(tmp → 기존)` 한 번으로 교체 | Windows 동작 미확인. 확인되면 단계 3·4를 줄일 수 있으나 지금은 보수적으로 |
| 버전마다 별도 스키마 클래스 유지 | 코드가 커짐. Dictionary 단계 변환 + 현재 버전 모델 하나로 충분 |

## 결과

- 장점: 전원 차단·손상에 강함, 업데이트 호환, 테스트 가능, 사람이 읽을 수 있음.
- 단점: 파일이 최대 4~5개 생긴다(정상본·백업·임시·premigrate·corrupt). 저장 한 번에 파일 연산 4~5번(작은 파일이라 비용 미미 — 측정은 PERFORMANCE_PLAN).
- 후속 작업: Phase 1에 `FileSaveStorage`·`SaveManager`·`SaveMigrator`·견본 v1·손상/중단 주입 테스트(`InMemorySaveStorage.fail_next_write`). Phase 8에 Windows·Linux 저장 경로·rename 실측(U-AR-03).

## 관련 REQ·문서

- REQ-SAVE-001~011·901·902, REQ-ARCH-021, REQ-PROG-017(차감 없음), REQ-SAFE-001·905(닉네임만)
- BRIEF D-011·D-022·D-026·D-028, DATA_MODEL §12, ARCHITECTURE §5.4·§6.5·§11.1

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): 보호자 공간 "진행 처음부터"는 지우기 전 현재 저장을 **`slot_1.reset-<unix>.json`**(최근 1개)으로 보관한 뒤 새 저장을 원자적으로 쓴다(UI_UX_SPEC DM-UX-09, DATA_MODEL §12.1). reset 보관본은 복구 후보가 아니다.
- 개정(2026-11-28): v0.3 선택 필드 추가(`ui_state`, `StageProgress.coins_collected`·`process_stamps`, `WorldProgress.module_version_seen`, Settings 접근성·`parental` 등)는 M-1에 따라 `schema_version`을 올리지 않는다(없으면 기본값). Settings `display.ui_scale`은 1.0~1.5로 좁혀졌으므로(D-036) 범위 밖 값은 읽을 때 잘라낸다.
- 개정(2026-11-29, 수정 라운드 1 — 결정 유지): 정책 쪽 공개 API를 확정했다 — `SaveManager.load_or_create() -> SaveLoadResult`(status 6종·`migrated_from`·`preserved`·`read_only`·`notice_key`), `save_now(reason) -> Error`, `mark_dirty`·`poll()`(30 s 디바운스, 세대 번호)·`flush()`(종료), `put_draft`/`get_draft`, `set_last_location(world, anchor, stage_id)`, `reset_progress()`, 설정은 `SettingsService.load_or_default()`(ARCHITECTURE §5.14.7·§5.14.8). `progress.last_location`에 선택 필드 `stage_id`(DATA_MODEL §12.3 — 버전 불변). OS별 파일 교체 차이의 격리 원칙은 ADR-0025 결정 5.
- 개정(2026-11-29, 수정 라운드 2 — 결정 유지·보충, Queen QD-12·QD-13·ARCH_REVIEW AR3-004·AR3-005·AR3-012·AR3-016): ① **두 인스턴스 덮어쓰기 방지 2층**(AR3-005): 1층 = 단일 인스턴스 잠금(`PlatformPort.acquire_instance_lock`·`refresh_instance_lock`·`release_instance_lock`, `user://boko.lock/` 디렉터리 배타 생성 + `owner.json` 하트비트 — ADR-0025 개정, ARCHITECTURE §5.8 LK-1~7). 2층 = SaveManager **쓰기 전 지문 대조** — 읽은·쓴 때의 PRIMARY 지문(크기·수정 시각·SHA-256)을 기억하고 `write_text_atomic(doc, text, expected_fingerprint)`가 PRIMARY를 건드리기 직전 비교해 다르면 아무것도 바꾸지 않고 `ERR_FILE_ALREADY_IN_USE` → SaveManager는 **덮어쓰지 않고** 메모리 진행을 `slot_1.conflict-<unix>.json`(새 포트 메서드 `write_aside`, 최근 3개, 복구 후보 아님)에 쓰고 읽기 전용 + 보호자 공간 알림(`events.save_failed(save_conflict)`, ARCHITECTURE §5.14.7 SM-7·SM-8). 결정 2의 고정 이름 `<doc>.tmp`는 그대로 둔다(잠금이 1차, 단계 2 재검증이 섞인 파일을 거른다) ② **재시도·실패 상태**(AR3-012): 결정 2의 삭제·rename 단계(3·4·5)는 실패하면 50 ms 간격 최대 3회 다시 시도(Windows 백신·색인기의 일시적 공유 위반), 최종 실패 시 단계별로 남는 파일과 다음 읽기 결과를 ARCHITECTURE §5.4 표로 고정(5단계 실패 = PRIMARY 없음·TEMP 새 정상본 → 복구 순서가 TEMP를 먼저 읽어 손실 없음, 다음 쓰기는 4단계 건너뜀). 1단계는 `flush()` 후 `close()` — fsync 여부는 미확인이라 Phase 1 확인 항목(ARCHITECTURE G-13·U-AR-21). 근거 문장 "어느 시점에 끊겨도 직전 정상본 이상이 남는다"는 그대로이고, ARCHITECTURE §14 문구를 "직전 정상 저장 이상"으로 정확히 맞췄다 ③ **저장 시점**(결정 6 보충, QD-12): "스테이지 성공 직후" = 결과 연출보다 먼저(ENDING 진입 즉시 `run_concluded` → 평가·보상·`save_now`), 보상은 시도 ID 기준 멱등(ARCHITECTURE §5.14.5 ST-1·ST-5). 종료 요청(`NOTIFICATION_WM_CLOSE_REQUEST`)은 `flush()` 후 종료(SM-9) ④ 초안 API를 `put_draft(stage_id, program: Dictionary)`·`get_draft(stage_id) -> Dictionary`(`boko.program`)로 — SaveManager는 ProgramModel·BlockRegistry를 모른다(AR3-016).
- 개정(2026-11-29, 수정 라운드 2-보충 — 결정 유지·보충, ARCH_REVIEW §6 AR3-103): 2층(지문 대조)이 꺼지는 경로를 닫는다. ① `write_text_atomic(doc, text, expected_fingerprint)`의 기본값 `""`(v0.5 = "대조 생략")를 없앤다 — 모든 호출이 지문을 넘기고, **`""`는 `FP_ABSENT`와 같이 "PRIMARY가 없을 때만 만든다"**: 기억한 지문을 잃었거나 읽기 전에 쓰려 해도 파일이 있으면 덮어쓰지 않고 `ERR_FILE_ALREADY_IN_USE` → 충돌 사본(SM-8). 대조 생략은 명시 값 `FP_UNCHECKED`로만, 설정 문서(`settings`)에만 허용(진행 저장에 넘기면 쓰지 않고 `ERR_INVALID_PARAMETER`) ② SaveManager 상태 **`NOT_LOADED`**(`is_loaded() == false` — 잠금 `held`·부팅 실패·조립 직후): `save_now`·`reset_progress` = `ERR_UNAVAILABLE`, `flush` = 아무것도 안 하고 `OK`, `mark_dirty`·`put_draft`·`set_last_location` = 무시 + WARN 1회 — 메모리 진행이 없으므로 기본 SaveData로 PRIMARY를 덮는 길이 없다(SM-10). 파일 없이 시작(`created_new`)하면 기억하는 지문 = `FP_ABSENT`라 첫 쓰기는 만들기만. 설정도 `load_or_default()` 전에는 쓰지 않는다. 정본 ARCHITECTURE v0.6 §5.4·§5.14.7, 회귀 TEST_PLAN SD-T28.
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지·보충, ARCH_REVIEW §7 AR3-202): v0.6(AR3-103)의 "빈 지문 = 없을 때만 만들기"와 SM-7의 "`load_or_create()` **끝에** 지문을 기억"이 만나, 불러오기 **안의** 마이그레이션 쓰기(결정 4 — 결과 검증 뒤 원자적 쓰기)가 빈 지문으로 불렸다. PRIMARY(옛 버전 파일)가 있으므로 `ERR_FILE_ALREADY_IN_USE` → 충돌 모드가 되고, 스키마를 올린 첫 업데이트 뒤 **모든 실행의 저장이 `slot_1.conflict-<unix>.json`으로만 가고 PRIMARY는 옛 버전에 머문다**(v1은 스키마 1이라 잠복). 결정 보충: SaveManager는 ① PRIMARY를 **읽은 직후** 지문을 기억하고 ② **성공한 PRIMARY 쓰기마다 그 직후** 그 쓰기 결과의 지문을 다시 기억한다 — 불러오기 안의 마이그레이션·복구 쓰기와 밖의 `save_now`·`flush`·`reset_progress` 모두(ARCHITECTURE v0.7 §5.14.7 SM-7). `NOT_LOADED` 거부(SM-10)는 외부 API에만 적용하고, 불러오기 안의 쓰기는 ①의 지문을 쓴다. `get_fingerprint()`가 있는 PRIMARY를 읽지 못하면 `FP_UNREADABLE`(어떤 지문과도 다르고 `FP_ABSENT`가 아님 → 덮어쓰지 않음, §5.4). 설정은 `FP_UNCHECKED`라 해당 없음. 회귀 TEST_PLAN SD-T29(스키마 마이그레이션이 일어난 첫 실행 뒤 일반 저장이 PRIMARY에 쓰인다).

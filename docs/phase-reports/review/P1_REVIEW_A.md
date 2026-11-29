# Phase 1 반박 검토 A — 핵심 정확성·계약 준수 (독립 검토자, 2026-11-29)

> 대상 커밋 `ee773b0`(main). 범위: 저장·설정·플랫폼(P1-B), 모듈·월드·스테이지·게임 흐름·자원(P1-D), 계층 규칙 우회·Godot 함정.
> 제외: `PHASE1_FIX_LIST.md` F-01~F-19·Q-E 결정, D-045 변형 실행, `PHASE1_DOCSYNC.md` (나) Q-1~Q-11, ARCHITECTURE §13 P3/P4/P6 범위.
> 판정: **CONFIRMED** = 재현했거나(명령·출력 첨부) 인용한 코드 경로가 모호하지 않음 · **PLAUSIBLE** = 재현하지 못함.

## 요약

| 심각도 | 수 | 항목 |
|---|---|---|
| CRITICAL | 0 | — |
| MAJOR | 5 | A-01 잠금 하트비트 rename 일시 실패 → 잠금 영구 상실·살아 있는 잠금 회수 · A-02 쓰기 실패 뒤 지문 다시 기억(SM-7 ④)이 남의 지문을 받아 덮어쓰기 · A-04 열 수 없는 PRIMARY = "다른 창 충돌" → 실행마다 옛 BACKUP, 진행 든 충돌 사본이 3개 규칙으로 삭제 · A-07 모듈 로케일 `namespace`(필수) 미검사 · A-08 자기 모듈 잠금 조건·학습 목표 참조(`REF_UNKNOWN_ID`) 미검사 |
| MINOR | 8 | A-03 잠금 폴더의 낯선 파일 → 잠금 영구 off · A-05 대기 중 범위 해제 뒤 `load_now` 캐시 누락·재로드 · A-06 설정 io_error를 손상으로 보고 기본값 덮어쓰기 · A-09 서로게이트 이스케이프 중복 키 누락 · A-10 어휘 검사 이차 시간(980 KB → 11 s) · A-11 `world_file` 하위 폴더 허용 → 내보낸 빌드만 격리 · A-12 깨진 builtin manifest를 external이 대체 · A-13 문자열 안 날 제어 문자 통과 |

- **판정**: CONFIRMED 12 · CONFIRMED(검증기)/PLAUSIBLE(내보내기 영향) 1(A-11). 재현은 모두 스크래치 사본 `build/scratch/review_a/proj/`(git 무시)의 GdUnit 스위트 `tests/review_a/`(A-01~A-05)·`tests/review_a_mod/`(A-07~A-13)와 `build/scratch/review_a/run.sh <res://…>`(외부 시간 제한 포함). 저장소 추적 파일은 고치지 않았다.
- **데이터 손실 경로**: A-02·A-04는 진행 손실이 재현되지만 전제(두 쓰기 주체 + 일시 실패 / PRIMARY가 계속 열리지 않음)가 있어 MAJOR로 두었다 — Queen 판단으로 CRITICAL 상향 여지. A-01·A-03은 1층(잠금)을 끄고 A-02는 2층(지문)을 끄므로 둘이 겹치면 두 창 덮어쓰기 방지가 모두 사라진다.
- **알려진 항목과의 관계**: A-04는 Q-4/F-01(손상본 보관 범위)·Q-3/F-02(충돌 사본 실패 알림)와 다른 결함이다(원인 오판·보관 개수 삭제). 그 밖 항목도 FIX_LIST·DOCSYNC (나)에 없다.
- **확인했지만 결함을 찾지 못한 것**: 원자적 쓰기 5단계의 단계별 남는 상태·복구 순서(PRIMARY→TEMP→BACKUP)·5단계 중단 뒤 3·4단계 건너뛰기, 마이그레이션 쓰기·복구 쓰기의 지문 기억(SM-7 ①②), SM-10 읽지 않은 상태 거부, LK-5 두 번째 인스턴스 쓰기 0(조립·부팅 경로), 전이표 T1~T18·GM-1~GM-7(F-03 제외)·T14 떠나는 순서, StageManager 잠금 판정·초안 저장, ResourceManager RM-1~RM-3 기본 경로, 계층 우회(core 안 동적 `load`·`Variant.call`·문자열 경로 — 예외 등록 파일 밖 없음), 깊은 중첩 저장 JSON(600단계까지 정상, 그 이상은 Godot 파서가 거부 → 손상 처리), 의존성 해석·SemVer·경로 탈출·끝 쉼표·`01`·이스케이프 키 탐지·보고 순서와 상한.

## 발견 항목

### A-01 · MAJOR · CONFIRMED — 하트비트의 일시적 rename 실패 한 번이 잠금을 영구히 잃게 하고, 살아 있는 잠금을 두 번째 인스턴스가 회수한다

- **위치**: `core/infrastructure/platform/instance_lock.gd:198-201`(`_write_owner`: `remove(owner.json)` → `rename(tmp, owner.json)`, 재시도 없음) · `:87-90`(`refresh`: owner.json이 비면 `_lost = true`) · `:56-78`(`acquire`: owner.json 없음 = 오래됨 → 회수)
- **계약**: ARCHITECTURE §5.8 LK-7 "하트비트 중 `owner.json` 쓰기의 **일시적 실패는 잃음이 아니다**(true)" · LK-2 "ADR-0007과 같은 원칙" — ADR-0007/§5.4는 삭제·rename 단계를 50 ms×3회 다시 시도(AR3-012, 이유 = Windows 백신·색인기의 일시적 공유 위반). 잠금 쪽 rename에는 재시도가 없다.
- **실패 시나리오**: 인스턴스 A가 실행 중, 5 s 하트비트에서 `owner.json` 삭제는 성공하고 `rename(owner.json.tmp → owner.json)`이 백신 스캔 등으로 한 번 실패 → `_write_owner`는 false지만 `refresh()`는 true(:91-92). 잠금 폴더에는 `owner.json.tmp`만 남는다. (1) 5 s 뒤 A의 다음 `refresh()`는 `read_owner() == {}`라 `_lost = true` → false → Main이 하트비트를 끈다(아무도 잠금을 가져가지 않았는데 LK-7 "잠금을 잃음" WARN). (2) 그 사이·그 뒤에 두 번째 실행 B는 `owner.json` 없음 → 100 ms 재확인도 없음 → LK-3 "만든 쪽이 쓰기 전에 죽음"으로 판정 → **살아 있는 A의 잠금을 회수**(`acquired_stale`) → 두 인스턴스가 동시에 돈다. 1층 방어가 일시적 오류 한 번으로 꺼지고 2층(SM-7)만 남는다. LK-7이 "일시적 실패"를 따로 정의한 이유(아이가 겪지 않을 잠금 상실)를 정면으로 어긴다.
- **증거**(스크래치 `build/scratch/review_a/proj/tests/review_a/test_ra_lock.gd` — 삭제 후 rename 실패가 남기는 상태를 `owner.json → owner.json.tmp` 이름 바꾸기로 재현):
  ```
  test_transient_rename_failure_loses_lock_on_next_refresh FAILED
    refresh() == false: own lock considered lost after one transient rename failure
  test_second_instance_reclaims_live_lock_after_transient_rename_failure FAILED
    second instance got 'acquired_stale' while first is alive   (A의 마지막 하트비트 1 s 전)
  Statistics: 2 test cases | 0 errors | 2 failures
  ```
- **고칠 방향(참고)**: rename에 §5.4와 같은 재시도, 그리고 `refresh()`에서 `owner.json`이 없고 `owner.json.tmp`의 token이 내 것이면 그것을 다시 옮겨 놓기(또는 `acquire`의 "없음" 판정에서 `.tmp`의 token·refreshed도 보기).

### A-02 · MAJOR · CONFIRMED — 쓰기 실패 뒤 "지금 지문 다시 기억"(SM-7 ④)이 다른 인스턴스의 지문을 받아들여, 다음 저장이 그 진행을 조용히 덮어쓴다

- **위치**: `core/application/save/save_manager.gd:354`(`_fingerprint = _storage.get_fingerprint(DOC)` — 실패 종류를 가리지 않음) · `core/infrastructure/save/file_save_storage.gd:91-96`(1·2단계 실패는 지문 대조 **전**에 `ERR_FILE_CANT_WRITE`)
- **계약**: ARCHITECTURE §5.14.7 SM-7 "기억한 지문은 하나이고 언제나 **이 실행이 마지막으로 본 PRIMARY**" · SM-8 "PRIMARY를 덮어쓰지 않는다" · DATA_MODEL §12.1 conflict 사본. SM-7 ④ 문구("그 밖 I/O 실패면 … 지금 지문을 다시 기억 — 자기 실패를 충돌로 오인하지 않게")를 코드가 글자 그대로 따르지만, 1~4단계 실패는 PRIMARY를 바꾸지 않으므로 그때 읽은 "지금 지문"은 자기 결과가 아니라 **남의 쓰기**일 수 있다 — ①②의 불변식("이 실행이 본 PRIMARY")이 깨진다. 자기 실패가 PRIMARY를 바꾸는 경우는 5단계 실패(PRIMARY 없음 = `FP_ABSENT`)뿐이다.
- **실패 시나리오**: 잠금이 없거나(LK-6 `unavailable`) 잃은(LK-7 — A-01로 더 쉬워짐) 상태에서 두 인스턴스 실행. A가 `slot_1.json`(coins 10)을 읽음 → B가 자기 진행(coins 500)을 씀 → A의 다음 저장이 TEMP 쓰기에서 한 번 실패(디스크 일시 부족·백신) → A가 B의 지문을 기억 → A의 다음 저장이 지문 대조를 통과해 B의 진행을 **충돌 사본 없이** 덮어씀. 보호자 안내도 `save_write_failed` 한 번뿐.
- **증거**(스크래치 `tests/review_a/test_ra_save.gd::test_step1_failure_adopts_foreign_fingerprint` — 실물 `FileSaveStorage` + `set_fault_injector`로 `write_tmp` 1회 실패):
  ```
  test_step1_failure_adopts_foreign_fingerprint FAILED
    no conflict detected: save_now -> 0, disk coins now 11 (other instance's 500 overwritten)
  ```
- **심각도 근거**: 진행 손실(데이터 손실)이지만 두 조건(두 쓰기 주체 + 1~4단계 일시 실패)이 겹쳐야 해서 MAJOR로 둔다. 기존 SD-T25·T28·T29는 이 조합을 보지 않는다.
- **고칠 방향(참고)**: 실패 뒤 새 지문이 `FP_ABSENT`(5단계 중단)이거나 기억한 값과 같을 때만 받아들이고, 그 밖의 값이면 SM-8(충돌)로 보낸다 — 또는 포트가 지문 대조를 1단계 전에도 한다.

### A-03 · MINOR · CONFIRMED — 잠금 폴더 안의 낯선 파일 하나(예: macOS Finder `.DS_Store`)가 단일 인스턴스 잠금을 영구히 끈다

- **위치**: `core/infrastructure/platform/instance_lock.gd:204-211`(`_remove_lock_dir`: `owner.json`·`owner.json.tmp`만 지우고 폴더 삭제 — 다른 파일이 있으면 실패) · `:71-72`(회수 실패 = `unavailable`) · `:96-104`(`release`도 같은 함수 — 실패를 무시)
- **계약**: ARCHITECTURE §5.8 LK-6 — `unavailable`은 "잠금 디렉터리를 **만들 수 없음** — 권한·읽기 전용 매체"(환경 조건). LK-4 회수 규칙. 정상 종료(T16 `release_instance_lock`) 뒤 다음 실행은 `acquired`여야 한다.
- **실패 시나리오**: 보호자가 보호자 화면에 표시된 저장 위치(`get_user_data_dir_display`)를 Finder로 열어 `boko.lock` 폴더에 들어감 → `.DS_Store` 생성. 다음 정상 종료의 `release()`는 폴더를 지우지 못하고(`owner.json`만 지움) 조용히 넘어감 → 그 뒤 **모든 실행**이 `owner.json` 없음 → 오래됨 판정 → 회수에서 폴더 삭제 실패 → `unavailable(lock_reclaim_failed)` + WARN, 잠금 없이 진행. 두 번째 창도 똑같이 `unavailable`로 켜져 1층 방어가 영구히 사라진다(사용자가 알 길 없음, 복구 수단 없음).
- **증거**(스크래치 `tests/review_a/test_ra_lock.gd::test_foreign_file_in_lock_dir_disables_lock_forever`):
  ```
  test_foreign_file_in_lock_dir_disables_lock_forever FAILED
    next launch: status=unavailable code=lock_reclaim_failed
  ```
- **고칠 방향(참고)**: `_remove_lock_dir`가 폴더 안 파일을 모두 지우거나(잠금 폴더는 BoKo 전용), 폴더 삭제 실패를 회수 실패로 보지 않고 `owner.json`을 새로 써서 잡기.

### A-04 · MAJOR · CONFIRMED — 열 수 없는 PRIMARY(권한·백신 잠금)를 "다른 창 충돌"로 처리: 실행마다 옛 BACKUP에서 시작하고, 진행이 든 충돌 사본은 3개 보관 규칙으로 지워진다

- **위치**: `core/application/save/save_manager.gd:77-78`(PRIMARY 읽기 실패에도 재시도 없이 `FP_UNREADABLE` 기억) · `:122-132`(BACKUP에서 되살린 뒤 복구 쓰기) · `:351-353`(`ERR_FILE_ALREADY_IN_USE` → `_enter_conflict`) · `core/infrastructure/save/file_save_storage.gd:58-61`·`:125-127`(open 실패 = io_error·FP_UNREADABLE, 재시도 없음) · `core/application/save/save_file_names.gd:15`(`KEEP_CONFLICT = 3`)
- **계약**: SM-7 끝 문장("FP_UNREADABLE … 덮어쓰지 않는다(진행은 충돌 사본에)")은 코드와 같지만, 같은 절 §5.4는 `ERR_FILE_ALREADY_IN_USE`를 "**다른 쓰기 주체가 파일을 바꿨다는 뜻으로만** 쓴다"고 하고, SM-8은 그 사실을 보호자에게 "다른 창에서 보코가 함께 켜져 있었어요"로 알린다 — 읽기 실패가 두 인스턴스 충돌로 둔갑한다(문서 안 모순). DATA_MODEL §12.5 "어느 단계에서 끊겨도 **직전 정상 저장 이상**이 남는다"·SM-8 "어느 진행을 살릴지는 보호자가 고른다"도 깨진다(고르기 전에 지워짐).
- **실패 시나리오**: `slot_1.json`(coins 10, 최신)이 읽기 권한 없음(보호자가 다른 계정·관리자 권한으로 파일을 바꿔 넣음 — v1의 복구 방식이 바로 "보호자가 파일을 바꿔 넣는 것"), `.bak`은 coins 5. 실행마다: PRIMARY io_error → BACKUP(coins 5)에서 시작(아이에게 진행이 되돌아간 화면) → 복구 쓰기가 `FP_UNREADABLE` 대조로 충돌 모드 → 보호자 토스트 "다른 창…"(원인 오안내) → 그 실행의 진행은 `conflict-<t>.json`에만. 다음 실행도 같은 BACKUP에서 다시 시작하고, 4번째 실행에서 첫 실행의 충돌 사본이 지워진다. 백신이 부팅 순간에만 파일을 잡은 일시적 경우에도 그 실행 전체의 진행이 충돌 사본으로 가고 다음 실행은 옛 PRIMARY를 읽어 자동 복구되지 않는다(읽기에는 §5.4의 3×50 ms 재시도가 없다).
- **증거**(스크래치 `tests/review_a/test_ra_save.gd::test_unreadable_primary_runs_start_from_stale_backup_and_prune_progress` — `chmod 000 slot_1.json`, 실물 `FileSaveStorage`로 4번 실행, 실행마다 coins += 100·(n+1) 후 `save_now`):
  ```
  seen=["run0:recovered_backup coins=5 conflict=true", "run1:recovered_backup coins=5 conflict=true",
        "run2:recovered_backup coins=5 conflict=true", "run3:recovered_backup coins=5 conflict=true"]
  run 0 progress (coins 105) no longer on disk; copies=["slot_1.conflict-1795833800.json",
        "slot_1.conflict-1795833900.json", "slot_1.conflict-1795834000.json"]
  RA-EVENTS ["save_conflict", "save_conflict", "save_conflict", "save_conflict"]   (실행마다 "다른 창" 보호자 안내)
  ```
- **심각도 근거**: 재현되는 진행 손실이지만 "PRIMARY가 계속 열리지 않음"이 전제라 MAJOR. 기존 SD-T25·T28은 `InMemorySaveStorage.set_unreadable`로 "덮어쓰지 않음"만 확인하고 여러 실행·보관 개수를 보지 않는다.
- **고칠 방향(참고)**: 읽기·지문에 재시도, 그래도 못 읽으면 충돌이 아니라 읽기 전용(SM-2와 같은 처리 + 전용 안내 키), 또는 같은 원인의 충돌 사본은 지우지 않기.

### A-05 · MINOR · CONFIRMED — 대기 중 범위가 풀린 뒤 `load_now`: 범위는 "쥠"으로 기록되는데 캐시에 없어 `get_loaded()`가 null이고 같은 경로를 다시 디스크에서 읽는다

- **위치**: `core/infrastructure/resource/resource_manager.gd:52-61`(대기 중 경로의 `load_now` → `_finish_pending` 뒤 `_hold`만) · `:177-179`(`_finish_pending`: 기다리던 범위가 비면 `_cache`에 넣지 않고 돌아감)
- **계약**: ARCHITECTURE §5.14.6 RM-1 "같은 경로 = 같은 Resource 인스턴스 … Core 자산은 다시 읽지 않는다(LK-T08, PT-01 Core 재로드 0)" · RM-3 "같은 경로의 동시 요청은 디스크 로드 하나로". `list_scope`(계측)는 쥔 것으로 보고하는데 실제 캐시는 비어 있어 계측과 상태가 어긋난다.
- **실패 시나리오**: `request_async(p, stage)` 대기 중 `release_scope(stage)`(스테이지를 떠남) → 같은 프레임에 `load_now(p, core)` → 자원은 돌려주지만 `_cache`에 없음 → `get_loaded(p) == null`(S5처럼 `load_finished` 뒤 `get_loaded`로 꺼내는 호출자는 실패), 다음 `load_now(p, core)`는 디스크 로드를 한 번 더(로드 횟수 2).
- **증거**(스크래치 `tests/review_a/test_ra_rm.gd`):
  ```
  RA-RM got=true held_by_core=["res://…/ground.tres"] get_loaded_non_null=false load_counts={ "res://…/ground.tres": 2 } finished=[true]
  ```
- **고칠 방향(참고)**: `_finish_pending`에 "부른 쪽 범위"를 넘겨 캐시에 넣은 뒤 쥐기(또는 `load_now` 경로에서 `_cache[path] = res_p`).

### A-06 · MINOR · CONFIRMED — 설정 파일을 "열 수 없음"(io_error)도 손상으로 보고 기본값으로 덮어쓴다 — 보관 복사도 같은 이유로 실패해 원래 설정이 두 번째 쓰기에서 사라진다

- **위치**: `core/application/save/settings_service.gd:58-67`(`_parse` 실패 = io_error 포함 → `preserve_copy` 실패는 WARN만 → `heal = true`) · `:85-86`(`_persist()` — `FP_UNCHECKED`) · `:171-172`(`settings_io_error`를 손상과 같은 길로)
- **계약**: DATA_MODEL §12.4 끝 "손상이면 … 기본값으로 시작하며, **읽지 못한 파일은 `settings.corrupt-<…>.json`으로 보관**한다" · ARCHITECTURE §8 표 "환경 오류(저장 쓰기 실패 등) — 재시도·백업 복구". 열기 실패는 손상이 아니라 환경 오류인데 재시도 없이 기본값 쓰기로 간다.
- **실패 시나리오**: 부팅 순간 백신이 `settings.json`을 잡음(또는 권한 문제) → `read_text` io_error → 보관 `copy_absolute`도 실패(WARN `settings_preserve_failed`) → 기본값을 `write_text_atomic`(대조 생략) → 원래 파일은 `settings.json.bak`으로 밀려남 → 다음 설정 변경의 3단계(옛 BACKUP 삭제)에서 영구 삭제. 아이·보호자가 맞춘 언어·글자 크기·쉬어 가기 간격(보호자 설정)이 일시적 잠금 한 번으로 초기화된다. 진행 저장에는 영향 없음 → MINOR.
- **증거**: 코드 경로가 모호하지 않다 — `_parse`(:171-172)가 `rr.status != &"ok"`를 `settings_io_error` 실패로 돌려주고, `load_or_default`(:59-67)는 실패 종류를 가리지 않고 `heal = true`, `preserve_copy`(`file_save_storage.gd:166` `copy_absolute`)는 같은 파일을 읽어야 하므로 같은 원인으로 실패, `_persist`(:197-203)가 쓴다.
- **고칠 방향(참고)**: io_error는 재시도 후에도 실패하면 기본값으로 **메모리에서만** 시작하고(읽기 전용처럼) 파일을 쓰지 않기.

<!-- A-07~A-13: 모듈 발견·검증 조각(같은 검토 A의 병렬 분담분, 원래 번호 M-01~M-07) -->

> 범위: `core/domain/module/**`(schema 포함)·`core/application/module/**`·`core/infrastructure/module/**`·`core/domain/stage/stage_definition.gd`(world.json·stage 파싱).
> 요약: **MAJOR 2 · MINOR 5**(CRITICAL 0) — CONFIRMED 7(A-11는 내보내기 영향만 PLAUSIBLE).
> 스크래치: `build/scratch/review_a/proj/tests/review_a_mod/`(`test_mod_probe.gd`·`test_mod_service_probe.gd`·`probe.gd`·`probe2.gd`·`perf.gd`).
> 확인했지만 결함 아님: 의존성 해석(Tarjan·Kahn·전파·DEP_* 7종 이름), SemVer·Core 호환, 경로 탈출 분류(RM-5와 같은 규칙), 끝 쉼표·`01`·`1.`·이스케이프 키(`\u0041`·`\/`) 중복, 보고 정렬·상한·`line` null, BOOT 단락, 카탈로그 → 레지스트리 원자 등록·되돌리기.

### A-07 · MAJOR · CONFIRMED — 모듈 로케일 검증이 DATA_MODEL §3.3의 필수 필드 `namespace`를 모른다: 정본대로 쓴 파일엔 경고, 빠지거나 틀린 파일은 통과

- **위치**: `core/application/module/module_validator.gd:19`(`LOCALE_KEYS = ["format","schema_version","locale","messages"]`) · `:267-283`(`_parse_locale` — `namespace`를 읽지 않음, `warn_unknown`)
- **계약**: DATA_MODEL §3.3 `boko.locale` 필드 표 — `namespace` **필수 Y**, "모듈 파일은 자기 `module_id`만"(예시에도 `"namespace": "adventure_island"`) · MODULE_SYSTEM §3.4.1 `LOC_MISSING_FIELD`, §3.4.8 `LOC_NAMESPACE_MISMATCH`(단계 **B**) · §3.1 P-1(검증 코드는 하나 — 같은 형식을 Core 쪽 `JsonCatalogLoader`는 `namespace` 필수로 읽는다: `json_catalog_loader.gd:16`·`:105-110`).
- **실패 시나리오**: ① 작성자가 DATA_MODEL 예시 그대로 `locales/ko.json`에 `"namespace": "<module_id>"`를 쓰면 모든 로케일 파일에 `LOC_UNKNOWN_FIELD` 경고(정상 데이터에 경고). ② `namespace`를 빼면 아무 문제 없이 통과(필수 필드 누락이 `LOC_MISSING_FIELD`로 안 잡힘). ③ `"namespace": "core"`처럼 남의 네임스페이스를 적어도 경고 하나뿐 — `LOC_NAMESPACE_MISMATCH`는 코드 어디에도 없다. 같은 파일 형식을 Core 카탈로그 로더는 반대로(필수) 다루므로 두 검사 경로가 어긋난다.
- **테스트가 가리는 방식**: 대역 `tests/support/in_memory_module_source.gd:174-175`와 고정 견본 `tests/fixtures/modules/valid/*/locales/*.json`이 모두 `namespace` 없이 만들어져 있어, 검증기 테스트가 정본과 다른 형식을 "정상"으로 고정한다.
- **증거**(스크래치 `build/scratch/review_a/proj/tests/review_a_mod/test_mod_probe.gd`):
  ```
  test_locale_with_namespace_is_clean FAILED
    canonical locale file -> ["warning:LOC_UNKNOWN_FIELD locales/en.json $.namespace", "warning:LOC_UNKNOWN_FIELD locales/ko.json $.namespace"]
  test_locale_without_namespace_is_error FAILED   missing required namespace accepted: []
  test_locale_with_wrong_namespace_is_error FAILED   namespace 'core' accepted: [warning LOC_UNKNOWN_FIELD ×2]
  ```

### A-08 · MAJOR · CONFIRMED — "모듈 안 참조 ID"(G5, P1 범위로 선언) 중 잠금 조건·스테이지 학습 목표 참조를 보지 않는다: 자기 모듈 오타가 그대로 통과

- **위치**: `core/application/module/module_validator.gd:362-381`(`_check_world_refs` — 미션 `npc_id`·`stage_ids`, 스테이지 `mission_id`만) · `core/domain/module/schema/schema_reader.gd:317-352`(`check_unlock_spec` — 형식만) · `core/domain/stage/stage_definition.gd:63-64`(`learning`은 객체 존재만)
- **계약**: DATA_MODEL §8.4 "자기 모듈 안 대상은 반드시 있어야 한다(없으면 검증 오류 `REF_UNKNOWN_ID`) — 간주 규칙은 다른 모듈에만" · MODULE_SYSTEM §3.4.4 `REF_UNKNOWN_ID`(B): "mission `npc_id`, stage `mission_id`·`learning.objectives`, mission `stage_ids`, 보상 `items`, **모듈 안 `stage_completed` 조건** …" · 같은 표 `REF_UNDECLARED_DEPENDENCY`(B — 코드에 아예 없음). 검증기 머리 주석(`:7-8`)과 PHASE1_NOTES_D N-D06은 "G5 … 모듈 안 참조 ID"를 **P1 범위**로 적고, P4로 남긴 목록(G0·G7·G9·G10·F)에 이 검사는 없다 — 조용한 축소.
- **실패 시나리오**: `world.json` `unlock.requires = [{"type":"stage_completed","stage_id":"<자기 모듈>.s99"}]`(없는 스테이지 오타), 또는 스테이지 `learning.objectives = ["<자기 모듈>.obj_typo"]` → 문제 0개로 `VALIDATED`/`loaded`. P4 UnlockEvaluator는 자기 모듈 대상을 "충족 간주"하지 않으므로(§8.4) 그 월드·스테이지는 **영영 열리지 않는다** — 아이가 막다른 길. CI(`validate_modules.gd`)도 같은 검증기를 쓰므로(P-1) 출시 전에 잡히지 않는다(`WORLD_UNREACHABLE_CONTENT`는 F·P4).
- **증거**(`test_mod_probe.gd`):
  ```
  test_own_module_unlock_target_missing_is_ref_unknown_id FAILED   own-module typo in unlock accepted: []
  test_stage_learning_objective_unknown FAILED                      unknown learning objective accepted: []
  ```
  `grep -rn REF_UNDECLARED_DEPENDENCY core/` → 0건.

### A-09 · MINOR · CONFIRMED — 어휘 검사가 서로게이트 쌍 이스케이프 키(`"\ud83d\ude00"`)와 같은 글자 키(`"😀"`)의 중복을 놓치고, 그때 엔진 오류 줄을 찍는다

- **위치**: `core/domain/module/schema/strict_json_scanner.gd:143-149`(`\u` 하나씩 `String.chr(cp)` — 쌍을 합치지 않음)
- **계약**: MODULE_SYSTEM §3.5.3 "키에 백슬래시가 있을 때만 이스케이프를 풀어 비교한다(`"a"`와 `"a"`도 중복)" · §3.4.2 `JSON_DUPLICATE_KEY`
- **실패 시나리오**: Godot `JSON.parse`는 서로게이트 쌍을 U+1F600 하나로 합쳐 두 키를 같게 보고 **뒤 값으로 조용히 덮는다**(`size=1`). 스캐너는 반쪽 서로게이트 두 글자로 풀어 다르다고 판정 → `JSON_DUPLICATE_KEY` 없음. 덤으로 `String.chr(0xD83D)`가 `Unicode parsing error … Unpaired surrogate`를 표준 오류에 찍는다. (BoKo 스키마 키는 대부분 ASCII라 실제 영향은 작다 — 그래서 MINOR.)
- **증거**: `godot --headless -s tests/review_a_mod/probe.gd` → `parse=0 data={ "😀": 2.0 } size=1` · `Unicode parsing error, some characters were replaced with � (U+FFFD): Unpaired surrogate (d83d)` · `scan end issues=0`; GdUnit `test_surrogate_pair_duplicate_key FAILED`.

### A-10 · MINOR · CONFIRMED — 어휘 검사가 문제마다 파일 앞부분을 통째로 복사해 줄 번호를 세서(이차 시간), 한도 안 파일 하나로 부팅이 10 s 넘게 멈춘다

- **위치**: `core/domain/module/schema/strict_json_scanner.gd:223-226`(`_line_of` = `bytes.slice(0, offset).count(10)` — 문제 하나마다 O(offset) 복사) · `:40-41`(중복 키는 `_line_of`를 두 번) · 호출 `module_validator.gd:239-245`(문제 수 상한 없이 전부 `ModuleIssue`로)
- **계약**: MODULE_SYSTEM §4.2 I-8 "검증기는 어떤 입력에도 멈추지 않는다 … 퍼즈 입력(무작위 바이트·깊은 중첩·거대 숫자)" · §3.5.3 "바이트를 한 번 훑는다 … 깨끗한 파일에는 추가 비용이 없다"(문제가 많은 파일의 비용 상한은 두지 않음) · DATA_MODEL §1.5 크기 한도(로케일 1 MiB, 스테이지 512 KiB — 한도 안이면 읽는다)
- **실패 시나리오**: 같은 키가 반복되는(또는 `01`·끝 쉼표가 많은) 980 KB 로케일 파일 하나 — 크기 한도 안 — 을 디버그 빌드 부팅(builtin)이나 external 출처가 읽으면 어휘 검사만 약 11 s(같은 파일 `JSON.parse`는 10 ms). 메인 스레드 부팅 중이라 창이 응답 없음으로 보인다. 스테이지 64개 × 512 KiB면 몇 분. 문제 14만 개가 모두 `ModuleIssue`로 쌓이고 정렬된다(보고는 200개로 자르지만 기록은 자르지 않음).
- **증거**(`godot --headless -s res://tests/review_a_mod/perf.gd`, 같은 키 `"k":1` 반복):
  ```
  dupkeys n=2000   bytes=14002   scan=11ms
  dupkeys n=8000   bytes=56002   scan=71ms
  dupkeys n=32000  bytes=224002  scan=679ms
  dupkeys n=140000 bytes=980002  parse=10ms scan=10944ms issues=139999
  ```
- **고칠 방향(참고)**: 줄 번호를 훑는 동안 누적하거나(새 줄 위치 목록 + 이분 탐색), 파일당 문제 수 상한(예: 보고 상한 200)에서 멈춘다.

### A-11 · MINOR · CONFIRMED(검증기) / PLAUSIBLE(내보내기 영향) — `world_file`이 모듈 루트 밖 하위 폴더를 가리켜도 통과 → 내보낸 빌드에서만 그 월드가 격리된다

- **위치**: `core/domain/module/module_manifest.gd:128-132`(`check_asset_ref(wf, …, JSON_EXTS)` — 모듈 상대 `.json`이면 어디든) · `export_presets.cfg:10`·`:32`(`include_filter="modules/*/*.json, modules/*/stages/*.json, modules/*/locales/*.json, …"`)
- **계약**: MODULE_SYSTEM §2.1 "최상위 허용 항목: `manifest.json`, `world.json`(또는 **`world_file`이 가리키는 루트의 `.json`**) …" · §3.1 P-1(CLI·CI 통과 = 게임 통과)
- **실패 시나리오**: `manifest.world_file = "data/world.json"` → 에디터·CI(원본 트리)에서는 `VALIDATED`/`loaded`. 내보내기 필터가 `modules/*/data/*.json`을 넣지 않으므로 릴리스 PCK에는 그 파일이 없고, 부팅 검증이 `REF_FILE_NOT_FOUND`로 그 섬을 격리 — "CI는 통과했는데 게임은 거부"(P-1이 막으려던 어긋남). `world_file = "stages/s01.json"`처럼 스테이지 파일을 월드로 지정해도 형식 오류 전까지는 막지 않는다.
- **증거**: 코드 경로가 모호하지 않음(`check_asset_ref`는 `classify_asset_ref == module` + 확장자만 본다, `schema_reader.gd:247-264`). 내보내기 실측은 하지 않았다.

### A-12 · MINOR · CONFIRMED — builtin 모듈의 manifest가 깨지면 같은 이름의 external 모듈이 그 module_id를 차지해 등록된다(중복 판정이 manifest 없는 기록을 건너뜀)

- **위치**: `core/application/module/module_service.gd:220-227`(`_apply_module_id_uniqueness` — `if rec.manifest == null: continue`) · `:259-269`(`_representatives` — 오류 없는 쪽을 대표로) · `module_validator.gd:47`(manifest를 못 읽으면 `module_id = 디렉터리 이름`)
- **계약**: MODULE_SYSTEM §3.4.3 `ID_DUPLICATE_MODULE` "같은 `module_id`가 두 디렉터리에서(§2.3: builtin끼리면 둘 다, **external이 builtin과 겹치면 external만**)" · §5.1 `ModuleRecord.module_id` "manifest를 못 읽으면 디렉터리 이름" · builtin은 `MANIFEST_ID_DIR_MISMATCH`로 디렉터리 이름 = module_id가 강제되므로 디렉터리 이름이 곧 그 builtin의 신원이다.
- **실패 시나리오**: 출시 builtin `alpha_world/manifest.json`이 손상(파싱 실패) + 사용자 external 출처에 `alpha_world` 모듈 → builtin 기록은 manifest가 없어 중복 그룹에서 빠지고, external만 그룹에 남아 `ID_DUPLICATE_MODULE`이 나지 않는다 → external `alpha_world`가 `loaded`로 등록돼 builtin 월드 자리(진행 저장의 `progress.worlds.alpha_world`·NsId 네임스페이스)를 그대로 넘겨받는다. 정본은 이 경우 external을 격리해야 한다. (v1 제품 조립에는 external 출처가 없어 MINOR — `UserModuleSource`가 생기면 신뢰 경계 문제가 된다.)
- **증거**(스크래치 `build/scratch/review_a/proj/tests/review_a_mod/test_mod_service_probe.gd`):
  ```
  RA-MOD ["alpha_world user loaded []", "alpha_world builtin quarantined [\"JSON_PARSE_ERROR\"]"]
  test_external_takes_over_id_of_broken_builtin FAILED   registered: user
  ```

### A-13 · MINOR · CONFIRMED — 문자열 안의 날 제어 문자(줄바꿈·탭·U+0001)를 Godot도 어휘 검사도 받아 준다 — 표준 JSON·CI의 Python 도구는 거부

- **위치**: `core/domain/module/schema/strict_json_scanner.gd:28-47`(문자열은 닫는 따옴표까지 건너뛰기만 — 내용 검사 없음) · 코드 표 MODULE_SYSTEM §3.4.2에 해당 코드 없음
- **계약**: MODULE_SYSTEM §3.5.1 "어휘 검사를 따로 하는 이유 … Python `json`·JSON Schema 도구·향후 Creator SDK가 거부한다(**이식성**)" · §3.5.3 "문법이 맞는 JSON 바이트에서 **Godot가 놓치는 것**만 찾는다" · DATA_MODEL §1.1(파일은 JSON) — RFC 8259 §7은 U+0000–U+001F를 이스케이프 없이 문자열에 두지 못하게 한다. 실측표 E-7이 이 경우를 재지 않아 코드 목록에서 빠졌다(정본 빈틈 + 구현 빈틈).
- **실패 시나리오**: 작성자가 편집기에서 로케일 문장에 Enter를 쳐 `"…hint.1": "첫 줄<LF>둘째 줄"`을 저장 → Godot `JSON.parse` OK, 어휘 검사 0건 → 부팅·`validate_modules.gd`(CI) 모두 통과. 같은 파일을 CI의 Python 도구가 `json.load`로 읽으면 `Invalid control character`로 실패한다 — 예: `tools/ci/check_solvability.py:37-42`는 manifest를 이렇게 읽고 `ValueError`를 조용히 `pass`해 그 모듈의 스테이지 수를 0으로 센다(판정 입력이 줄어든다).
- **증거**: `godot --headless -s res://tests/review_a_mod/probe2.gd` → `{"a": "x\ny"} -> parse 0 … scan=[]`, `{"a": "x\u0001y"} -> parse 0 … scan=[]`, `{"a\tb": 1} -> parse 0 … scan=[]`. Python: `python rejects '{"a": "x\ty"}' -> Invalid control character at: line 1 column 9`.

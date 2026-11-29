# Phase 1 수정 라운드 메모 — FX-1 저장·설정·실행 잠금 (작업자 메모, 정본 아님)

> 지시: `PHASE1_FIX_ROUND_BRIEF.md`(§1 공통 규칙 · §2 C-1~C-3 · §3 소유 파일) + `PHASE1_WAVE1_BRIEF.md` §2~§5. 입력 `review/P1_REVIEW_A.md`(A-01~A-04·A-06)·`PHASE1_FIX_LIST.md`(F-01·F-02)·`review/P1_REVIEW_B.md`(B-09).
> 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR)은 고치지 않았다 — 바꿀 문장은 맨 아래 "정본 변경 요청"에 적는다.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `eab15b7`(지시 커밋) — 빨리 감기 불필요 |
| 0. 기준선 CI | 완료 | `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261129T104245Z-eab15b7-rpkk`, C6 364 testcase) |
| 1. A-01 · A-03 잠금(C-3) | 완료 | 실패 6건 확인 → `InstanceLock` 수정 → 14/14 통과 |
| 2. A-02 지문 다시 기억(C-1) | 완료 | 대역·실물 둘 다 실패 확인 → `SaveManager` ④ 수정 → 저장 suite 34/34 통과 |

## 지적별 표

| 지적 | 회귀 테스트(파일:함수) | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| A-01 | `tests/unit/infrastructure/platform/test_instance_lock.gd`: `test_owner_left_only_as_tmp_is_still_a_live_lock` · `test_heartbeat_restores_owner_left_only_as_tmp` · `test_heartbeat_rename_retries_transient_failure` · `test_heartbeat_rename_failure_never_leaves_lock_unowned` (실물 InstanceLock·실제 파일, FakeClock — 기다리지 않음) | `second instance got 'acquired_stale' while the first is alive` · `own lock considered lost after one transient rename failure` · `live lock reclaimed after a failed heartbeat rename` · 재시도 기록 `Current <N/A> / Expected 50, 50`(실행 `14 test cases \| 1 errors \| 27 failures` — 훅만 넣고 고치기 전) | 통과(`14 test cases \| 0 errors \| 0 failures`) | `core/infrastructure/platform/instance_lock.gd` |
| A-02 | `tests/integration/save/test_save_conflict_and_fingerprint.gd`: `test_failed_write_does_not_adopt_foreign_fingerprint`(InMemorySaveStorage **와** 실물 FileSaveStorage `user://test/sd_conflict/` — 실물은 `set_fault_injector`로 1단계 1회 실패) · 대조 `test_own_failed_write_is_not_mistaken_for_conflict`(대역 1단계 · 실물 1단계·5단계 끝내 실패·5단계 rename은 됐는데 실패 보고) | `memory: no conflict detected: save_now -> 0, disk coins now 11 (other instance's 500 overwritten)` · `file: no conflict detected: save_now -> 0, disk coins now 11 (other instance's 500 overwritten)`(실행 `5 test cases \| 0 errors \| 10 failures`) — 대조 테스트는 고치기 전에도 통과(고친 뒤 회귀를 막는 쪽) | 통과(`5 test cases \| 0 errors \| 0 failures`) | `core/application/save/save_manager.gd` |
| A-03 | 같은 파일: `test_release_removes_foreign_files_in_lock_dir` · `test_stale_reclaim_removes_foreign_files_only_inside_lock_dir` (`.DS_Store`·`._owner.json`·잠금 폴더 밖 형제 파일·밖을 가리키는 심볼릭 링크) | `lock dir left behind after release` · `next launch: status=unavailable code=lock_reclaim_failed` · `reclaim: status=unavailable code=lock_reclaim_failed` | 통과 | 같은 파일 + 테스트 `_wipe`가 숨김 파일까지 지움 |

## 정본과 다르게 한 곳 · 해석 (N-FX1-xx)

- **N-FX1-01 (A-01, C-3 "tmp를 소유 기록으로 인정")** — 소유 기록 = `owner.json`, 없거나 깨졌으면 `owner.json.tmp`(`read_owner()`가 둘을 차례로 본다). 그래서 LK-3의 "없거나 깨짐"·LK-4의 token 대조·LK-7의 "내 token인가"·해제의 "내 것만 지움"이 모두 이 기록 기준이다(의미 유지 — 기록이 tmp에 있을 뿐). 하트비트의 삭제·rename에 §5.4와 같은 재시도(3 × 50 ms, sleep Callable — 테스트는 FakeClock)를 넣었고, `owner.json`이 없거나 깨진 자리에서는 tmp를 덮지 않고 `owner.json`을 직접 쓴 뒤 tmp를 지운다(쓰는 도중에도 tmp가 직전 기록으로 남아 "기록이 빈 순간"이 없다). 처음 잡을 때(`_take`)도 이 길이다(빈 디렉터리에 직접 쓰기 — 쓰는 도중의 두 번째 실행은 전과 같이 100 ms 재확인).
- **N-FX1-02 (A-03, C-3)** — 해제·회수는 `DirAccess`의 `include_hidden = true`로 잠금 디렉터리 안 **파일**(숨김 포함)을 모두 지운 뒤 디렉터리를 지운다. 하위 디렉터리로는 들어가지 않는다(재귀 삭제는 디렉터리 링크를 따라 밖을 지울 위험 — 하위 디렉터리가 있으면 전처럼 `lock_reclaim_failed`). 파일 링크는 링크만 지운다(대상 불변 — 테스트로 확인). `DirAccess.get_files_at()`은 숨김 파일을 빼므로(4.7.2 실측: `[".DS_Store","._owner.json","owner.json"]` 중 `["owner.json"]`만) 원래 코드와 테스트 `_wipe`가 모두 `.DS_Store`를 남겼다.
- **N-FX1-04 (A-02, C-1의 "디스크 내용")** — application 계층은 해시를 쓸 수 없어(§2.3 허용 목록에 `HashingContext` 없음) 지문 문자열을 풀어 sha를 비교하지 않고 **포트 읽기로 내용을 비교**한다: ① 실패 뒤 지금 지문 = 기억한 지문이거나 `FP_UNREADABLE`이면 그대로 둔다 ② 지금 지문 = `FP_ABSENT`(PRIMARY 없음)이면 TEMP를 읽어 **방금 쓰려던 텍스트와 같을 때만** `FP_ABSENT`를 기억 — 5단계가 끝내 실패한 자기 쓰기(§5.4 표 "손실 없음, 다음 쓰기는 4단계 건너뜀")가 다음 저장에서 거짓 충돌이 되지 않게(C-1 글자대로 PRIMARY만 보면 이 경우 기억이 옛 PRIMARY 지문으로 남아 다음 저장이 충돌 사본으로 간다 — §5.4 표 5행과 모순) ③ 그 밖이면 PRIMARY를 읽어 같은 텍스트이고 읽기 앞뒤 지문이 같을 때만 기억(5단계 rename이 실제로는 됐는데 실패로 보고된 경우) ④ 다르면 이전 지문을 두고 WARN `save_fingerprint_kept` 1회(다음 쓰기가 SM-8로 잡는다).
- **N-FX1-03 (테스트 훅)** — `InstanceLock.set_fault_injector(f)`(단계 `owner_write`·`owner_remove`·`owner_rename`) — FileSaveStorage와 같은 꼴의 테스트 훅. 제품 경로에서는 부르지 않는다.

## 실제로 돌린 명령과 결과

## Queen 결정 요청

## 정본 변경 요청 (문서 작업자가 한꺼번에 반영)

# Phase 1 작업 메모 — P1-E 셸·조립 (작업자 메모, 정본 아님)

> P1-E가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·UI_UX_SPEC·ADR·BRIEF)은 고치지 않았다.
> 형식: `N-Exx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안". `Q-Ex` = Queen 결정 요청.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `c7c2266`(지시 커밋과 같음 — 빨리 감기 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`, V6 `xml=348 static=348`(run `20261129T061653Z-c7c2266-p78c`) |
| 0. 정본 읽기 | 완료 | STEP2_BRIEF §1·§2, WAVE1_BRIEF §2~§5, NOTES(A)·B·C·D(P1-E 몫), BRIEF §8, ARCHITECTURE §2.4 규칙 표·§4.1~§4.5·§5.8·§5.10·§5.14 전부·§5.15 UIManager·InputManager·AudioManager·§6.1·§7.1~§7.4·§8·§10.1, TEST_PLAN §1.2~§1.4·§3.7~§3.10(내 몫 ID)·§3.16·§4.1~§4.5·§5·§6.2 P1, UI_UX_SPEC §2·§4.2·§7·§9, WF-01·02·10·11·14, layer_rules.json |
| 1. D44-1 | 완료 | `save_manager.gd` 불러오기 안내 `toast_requested` emit 삭제 + 단언 2파일(SD-T12·T14 · IT-SL-05). 커밋 `b62376a` |
| 2. 조립 | 완료 | AppServices(`core/application/common/` — §4.2·§10.1 위치) · CompositionRoot · TestServices. 커밋 `b62376a` |
| 3. 셸·화면 | 완료 | App·Main·SceneManager(S1~S7)·UIManager·InputManager(P1 메뉴 액션)·AudioManager(P1 Master 음량)·테마(UiTokens·ThemeFactory)·메인 메뉴·설정·일시정지·부팅 스플래시·시작 오류·알림·확인·토스트·로딩 덮개·시험 씬·메뉴 배경·UI 순회. 커밋 `c6f1b04` |
| 4. 셸 시험 | 진행 | SD-T26 · LK-T01·T03·T05 · D44-1 안내 1회 · 부팅 실패 — 통과(반증: UIManager·SceneManager의 queue_free를 빼면 LK 3개 모두 FAIL 확인 후 원복). **ES-T12는 Q-E1 대기**(아래) — 커밋 `8ad343b` |

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

(작성 중)

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 작업 전) | run `20261129T061653Z-c7c2266-p78c` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · 348 testcase |

## Queen 결정 요청

(작성 중)

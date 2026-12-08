# Phase 4 단계 4 작업자 브리프 (Queen, 2026-12-08)

> 단계 4 = 조립·시연·측정. 둘로 나눈다: **P4-I1 통합 수정**(단계 3 병합 뒤 main을 녹색으로) → **P4-I2 조립·시연·측정**(PLAN "4 P4-I" 행). 공통 규칙·검증·보고 형식 = `PHASE4_STEP2_BRIEF.md` §2·§3(메모 `PHASE4_NOTES_<I1|I2>.md`, 커밋 신원·끝 두 줄, 개인 경로 0). 결정 = `docs/_shared/BRIEF.md` D-071~(특히 D-084). 이 브리프와 PLAN이 어긋나면 이 브리프가 이긴다.

## 1. P4-I1 통합 수정 (계획 ID 0 — main을 녹색으로)

### 1.1 지금 main (37b2351 — 단계 3 H·U·R·G 모두 병합)

마지막 main 실행(U 병합 직전 `20261208T122611Z-c0d4981-g9b1`)과 P4-U 가지 실행(`20261208T123156Z-efccd1b-u0nz`, main + U)으로 본 **화면이 처음 서로 붙어 생긴 실패**(모두 남의 몫 시험·화면 — 단계 3 작업자는 끝났다):

| 묶음 | 실패 | 원인(작업자 진단) | Queen 결정(D-084) |
|---|---|---|---|
| A 첫 실행 | SD-T26 · IT-SL-02 · LK-T01 · LK-T03 · LK-T07 · MT-150 · IT-LO-01 · IT-LO-04 + 도구 시험(playcheck 계약 · AUTO-P4-01 e2e) | 화면 표에 `first_run`이 생겨 저장이 없으면 메인 메뉴 위에 첫 실행이 뜬다 — 시험은 "맨 위 = main_menu" 기대 | **제품이 맞다**(OD-21 · WF-01). 시험 셸(ShellFixture · P4Shell · 도구 셸)의 기본 = "첫 실행을 마친 저장"으로, 첫 실행을 보는 시험만 명시적으로 빈 저장. 시험 뜻은 바꾸지 않는다 |
| B 안내 카드 | ES-T03 · ES-T10 · ES-T14 | 허브 첫 진입 기록이 생겨 퍼즐 s01에 새 블록 카드가 뜨고, 시험의 Esc가 그 카드를 닫아 일시정지가 열리지 않음 | **제품이 맞다**(Esc = 맨 위 덮개 닫기). 시험 준비에서 그 스테이지 안내를 본 것으로(`seen_blocks`·`tutorial_done` 저장) — 안내 자체를 보는 시험은 P4-R 시험이 맡는다 |
| C 허브 화면 배치 | UX-A01 · UX-A02 | `dialogue` 「다음」 단추 크기 기준 미달·Compact에서 화면 밖, `explore_hud` ≡ 단추와 미션 추적 카드 겹침(P4-U CR-U6) | **제품 고침**(P4-H 화면) — 기준을 낮추지 않는다 |
| D 누수 시험 | LK-T02 | 허브 → 퍼즐 → 허브 10회에서 `object_count`가 어느 회차에 **1 줄어듦**(늘지 않음) | 원인을 찾는다(늦게 풀리는 객체 — 소리·트윈·지연 해제 등). TEST_PLAN 기대 "동일"은 그대로 — 원인이 정당한 일회성 지연 해제면 측정 전 안정화(예열 회차)로 다루고 근거를 메모에. **허용 오차를 넣으려면 Queen 승인** |
| E 대기 줄 | `LK_T07 PENDING OFF-2`(G 시험) | W1 허브 NPC는 3명인데 시험 상황에 화면 밖 NPC가 없음 | 시험이 화면 밖 NPC 상황을 만든다(보코·카메라 위치) — 제품 처리 중지(P4-H)는 있다. **게이트 조건: C6 로그에 `PENDING` 줄 0** |

- 단계 3 작업자 변경 요청 중 남은 것(같이 처리): **CR-U1**(월드맵 「이야기 다시 보기」 → GameManager 흐름 요청, 허브 args `play_cutscene`) · **CR-U2**(SceneManager `set_content_provider` 한 줄 — 「출발점으로」 보이기) · **CR-U3·CR-H4·P4-C 요청**(`tools/development/text_limits.json`에 `core.unlock.`·`core.ui.hub.` 행과 모듈 키 행 — 값은 UI_UX_SPEC §1.3의 **기존 요소 상한**에 대응시킨다. §1.3에 없는 요소(학습 목표·업적·꾸미기 이름 등)는 제안 값만 메모에, Queen 확인 뒤 반영) · CR-G2 확인(허브 args `anchor` 마커 앞 1.6 m — P4-H 구현).
- 보안 작업자 P4-K가 동시에 MT-080(HookHost)·MT-188(월드 진입 재확인)을 쓴다 — 네 소유와 겹치지 않는다(아래).

### 1.2 할 일과 끝 조건

1. `tools/ci/run_ci.sh --phase 4`(main 기준)로 실패 목록을 직접 확인 — 위 표와 다르면 메모에 적고 Queen에게 보고.
2. 묶음 A~E와 CR을 고친다. 고칠 때마다 원인 한 줄을 메모에. 제품 동작을 바꾸는 것은 C(배치)·CR-U1·CR-U2뿐 — 그 밖은 시험 준비를 고친다. **시험의 판정 뜻·기준을 약하게 만들지 않는다**(바꿔야 하면 멈추고 Queen에게).
3. 끝 조건(깨끗한 트리 `--phase 4`): C6 실패 testcase 0 · `required_tests.json` failed 0 · C6 로그 `PENDING` 줄 0 · M1~M7·S1·V·L1·T1·G1 PASS · R1 missing = P4-I2 몫(IT-LO-02 · SCN-04 · SCN-05)과 P4-K 몫(MT-080 · MT-188)뿐 · R3 not_executed = 창 모드 9뿐.
4. 일부만 녹색이 되면 그 커밋을 메모 맨 위 "병합 가능 지점"으로 적고 계속.

### 1.3 소유 (단계 4-1 동안)

- `tests/**` 전부 — **제외**: P4-K 파일(`tests/module/{test_security,test_json_strict}.gd` · `tests/integration/module/test_scene_security_flow.gd` · `tests/unit/tools/test_pre_import_check.gd` · `tests/fixtures/modules_text/**` · K 견본 디렉터리)
- `presentation/hud/{dialogue_box,explore_hud}.*` · `presentation/app/**` · `core/application/game/**` · `presentation/menus/world_map/**`(CR-U1 단추만)
- `tools/development/{text_limits.json,auto_playcheck/**}` · `docs/game-design/UI_UX_SPEC.md`(§1.3·§9.3·§11 줄만 — 새 요소 행은 Queen 확인 뒤)

## 2. P4-I2 조립 · 시연 · 측정 (계획 ID 3: IT-LO-02 · SCN-04 · SCN-05 — P4-I1 병합 뒤, 따로 지시)

PLAN 작업 분해 "4 P4-I" 행 그대로 + 넘겨받은 일: SCN-04(headless — GameManager 흐름 + SceneManager 실제 화면 전이, E-11) + **창 짝 시험**(ID 없음, 실제 GUI 입력 — E-4, AUTO-P4-01 W1 전체 대본 `w1_full`과 겸함, P4-D CR-D3) · SCN-05 · IT-LO-02 · **VR-4 원형 재실행**(부록 B-1 — ES-T03·T10은 P4-G가 끝냄) · UX-A07·A11 모듈 문장 열거(E-9) · AUTO-UXH 실제 W1 실행 · W2 순회(`--w2`) 후보 그림 · BENCH-05 W1 축약 + `transitions[]`(P4-D CR-D2) + Windows 벤치 zip 갱신 · U-MS-18 내보낸 빌드 uid 실측 · 시연 기록 · C6·W1 시간 실측(단계 6 타임아웃 개정용). 세부는 P4-I1 병합 뒤 Queen이 지시문으로 준다.

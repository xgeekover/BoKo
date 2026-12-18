# Phase 6 단계 6 작업자 브리프 — 수정 라운드 · Core 0.3.1 PATCH · 정본 동기화 (Queen, 2026-12-14)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2절·3절(메모 `PHASE6_NOTES_<글자>.md` · 커밋 신원·끝 두 줄 · 개인 경로 0 · R1 함정 · zsh 변수 이름 `path` 금지). 결정 = BRIEF D-110~D-119. 지적 원문 = `PHASE6_REVIEW.md`(R-α RA-01~09 · R-β RB-01~08) · 결함 기록부 `docs/quality/defects/`(BUG-0064 · 0070~0087). 앞 단계 메모 = `PHASE6_NOTES_{T,D,I0,ID,PR,CS,AX,LG,PC,EX}.md`.

## 1. 큰 규칙

- 이 라운드의 Core 변경은 **0.3.1 PATCH 하나**로 묶는다(태그 `core-v0.3.0` 뒤 — MODULE_SYSTEM §10.3). 버전 글자 · CHANGELOG `[0.3.1]` · 태그 전 통합은 **P6-I1**(5절 — F1·F2·F3·ID2 병합 뒤). F1·F2·F3는 버전을 올리지 않는다.
- `modules/**`는 고치지 않는다(콘텐츠 결함이 나오면 메모 "콘텐츠 요청").
- 판정 원칙(P4-I1): 제품이 틀리면 제품을 고치고, 판정 뜻을 약하게 하지 않는다. 결함마다 **회귀 시험**(`## @test-id BUG-00nn`) + **변이**로 판별력(되돌림 · 커밋 안 함). "알려진 결함" 줄(`KNOWN_DEFECTS` 등)로 덮어 둔 것은 고친 뒤 걷는다.
- 결함 상태는 BUG 파일 · INDEX에서 `수정됨`까지(F1·F2·F3가 자기 결함 줄만 — INDEX 다른 줄은 건드리지 않음). `검증됨` = 게이트 CI 뒤 Queen.
- 저장은 `boko.save` v1 그대로 — 선택 필드만 더함(R-5: 옛 Core가 지우지 않음 · 새 Core가 없어도 읽음).
- 네 작업자(F1 · F2 · F3 · ID2)는 **같은 파일을 고치지 않는다**(2~4절 소유 표). 다른 쪽 파일이 필요하면 메모 "요청"(I1이 합침). 로캘 파일은 **파일 단위**로 나눈다.
- 창 모드는 화면이 풀려 있을 때만(`ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`) · `caffeinate -dimsu`. 잠겨 있으면 headless까지 + "창 확인 대기"(명령 한 줄).

## 2. P6-F1 화면 · 접근성 (Core)

**소유**: `presentation/**` — 단 `presentation/audio/**` · `presentation/menus/reward/**`(F2) · `presentation/menus/settings/**`(F3) · `presentation/app/**`(I1) 제외(UIManager · 테마 · 겹창 · 쉬어 가기 시계 · 옷장 · 스테이지 선택 · HUD · 탐험 · 퍼즐 · 편집기 제어 바 · 배움 노트 넘김 영역 · 메인 메뉴 · 월드맵) · `localization/{ko,en}/{explore,puzzle,editor,character}.json` · `tools/development/{ui_check,uxh_check}.gd` · `tests/integration/ui/**` · `tests/unit/tools/{test_uxh_check,test_playcheck_contract}.gd` · 메모 `PHASE6_NOTES_F1.md`.

1. **BUG-0075**(RB-01 · important): 모달을 열 때 아래 화면의 초점을 적고 닫을 때 돌려준다(`open_modal` · `_remove_from` — CD-P6-02 push/pop 꼴과 같게). 회귀 = 메인 메뉴 끝내기 취소 · 설정 「기본값으로」 · 월드맵·배움 노트 위 쉬어 가기 「계속하기」.
2. **BUG-0076**(RB-02 · RB-03): 쉬어 가기 카드는 **다른 겹창이 떠 있으면 기다린다**(UI_UX_SPEC 쉬어 가기 행) — UIManager 스택 밖 겹창(새 블록 카드 · 코치 말풍선 · 허브 대화 · 미션 패널 · 컷신)도 "겹창 열림"으로 셈(화면이 알리는 꼴 — R-8 · 층 규칙 지킴). 시험 = 각 겹창이 열린 동안 카드 안 뜸 · 닫힌 뒤 뜸(변이: 기다림 끔 → 실패).
3. **BUG-0077**(RB-04): Tab 초점을 받는 넘기는 글 영역(배움 노트 `BlockDetail` · `*Scroll` 등)에 보이는 포커스 링(테마 `ScrollContainer` focus 꼴 · `draw_focus_border`) + `uxh_check` H13이 초점 받는 넘김 영역도 센다(UX-A01 누를 것 셈은 D-066 D3 그대로 — 링 판정만 넓힘).
4. **BUG-0078**(RB-05 · pre_existing): NPC 대화를 Enter·Space로 끝낼 때 `dialogue_box.gd` SCRIPT ERROR(닫힌 뒤 `get_viewport()`).
5. **BUG-0079**(RB-06 · pre_existing): 탐험 HUD 「조작 안내」 ✕ · 길 안내 켜기/끄기에 키보드 길(정본 조작표의 키 — 없으면 정하고 HUD 안내에 표시 · Space 점프와 겹치지 않게). 👕 · 🗺은 Q-I0-2대로 Tab 정지점이 아님(월드맵 👕 길 그대로).
6. **BUG-0071**(끝낸 스테이지 타일 → 그 미션 다시 하기 제안, 수락 없음 — WF-05) · **BUG-0072**(옷장 칸 · 입기 뒤 초점) · **BUG-0073**(Compact 제어 바가 넘치면 단추 글을 줄임표/아이콘만 — xx · 큰 글자) · **BUG-0074**(LineEdit · HSlider 포커스 링 — 정본 §7.1 `focus`).
7. CR-D-1 `test_playcheck_contract.gd` `P6_SCRIPTS`에 `reward` · `palette`.
8. 창(풀려 있으면): `p6_full_kbd` 끝까지 PASS · H13 창 숫자(3D 위 링 — N-AX-03 · Q-D-3).

## 3. P6-F2 진행 · 저장 · 소리 · 문장 (Core)

**소유**: `core/**`(진행 · 저장 · 업적 · 검증기) · `core/infrastructure/platform/**`(읽어 주기 어댑터) · `presentation/audio/**` · `presentation/menus/reward/**`(배지가 그 스테이지 보상 화면에) · `localization/{ko,en}/{achievements,blocks,learn,guide,progression,reward}.json` · `tests/scenario/**` · `tests/integration/{save,progression,stage}/**` · `tests/unit/{domain,application}/**` · `tests/module/**` · 메모 `PHASE6_NOTES_F2.md`.

1. **BUG-0081**(RA-01 · important): 바람방울 월드 보너스 = **월드당 한 번** — 선택 필드 `progress.worlds.<id>.hub_collectibles_bonus`(지급 표시, 이름은 정본 DATA_MODEL에 ID2가 같은 이름으로) · 불러올 때 "다 모았는데 표시 없음"이면 한 번 보충 지급(옛 0.3.0 저장) · 모듈이 방울을 더해도 다시 안 줌 · 뺀 방울 때문에 영영 못 받는 일 없음. 시험 = 견본 모듈 판 올림 두 꼴(더함 · 뺌) · 저장 왕복 · 0.2.2 왕복(R-5).
2. **BUG-0082**(RA-02 · important — 시험): 업적 시험이 "언제 · 어디에" 알리는지를 본다 — 스테이지가 연 배지는 **그 스테이지 보상 화면**에(다음 실행 토스트로 밀리면 실패) · 개수 ≥ 2 업적도(RW-T19) · 플레이스루 `outside` 합이 아무 업적이나 받지 않게 · SCN-06 "배지 또는 토스트"를 정확한 자리로. R-α 변이 M1 · M2가 이제 잡혀야 한다(메모 표).
3. **BUG-0083**(RA-03): 읽어 주기 어댑터가 넘기기 전에 표시 꼴(`&amp;` 등 엔티티 · `<…>` 꼴 · 제어 문자)을 풀거나 지움 + 모듈 문장 검사(검증기)가 `<…>` 꼴 · 제어 문자를 거부(새 검증 코드면 MODULE_SYSTEM 표 — ID2에 요청 · M6 수). 창/실기기 확인은 대기 목록.
4. **BUG-0085**(RA-06): 선택 키 하나가 깨졌다고 저장 전체를 무효로 보지 않는다 — 그 선택 키만 버리고 WARN(아이가 새 저장을 보는 일 없음) · `play_time_sec` 상한(쓰기 실패 대신 고정).
5. **BUG-0086**(RA-07): 실행 시작 30 s 안 강제 종료 뒤 같은 "새 배지" 토스트 두 번 — 고치거나(쉬우면) 재현 시험으로 아님을 보임.
6. **BUG-0070**(오디오 큐 해제된 보드) · 고친 뒤 IT-SL-07의 2 s 기다림(N-T-09) 걷기. **BUG-0071**은 F1 — IT-SL-07 경험치 행 우회(“NPC 제안 = 그 미션” 스테이지만)는 I1이 병합 뒤 걷는다.
7. **BUG-0080**(RB-07): 업적 이름 ↔ 조건(「첫 미션 성공」 · 「그리고·또는 탐정」) — 조건을 이름 뜻에 맞추거나 이름을 조건에 맞춤(아이가 받는 순간 이해되는 쪽 · 근거를 메모에). 「효율 장인」은 8~12세 말로(R-β 7절).
8. **문장**: 블록 help = desc인 블록(ko 21 · en 10 — BUG-0068 뒤 「더 알아보기」가 숨음)에 "더 알아볼 것" 한 줄씩(짧은 문장 · 반말 · 글자 한도) · RB-08 배움 노트 과정 도장 = **반말로 통일**(Queen D-119 — 아이에게 보이는 글).
9. RA-08 = 결함 아님(Queen D-119 — "모든 월드" = 설치된 모든 월드, Plug & Play) — 바꾸지 않음.

## 4. P6-F3 출시 준수 (자산 대장 · 라이선스)

**소유**: `assets/THIRD_PARTY.md` · `export_presets.cfg` · `presentation/menus/settings/**` · `localization/{ko,en}/settings.json` · `tests/unit/tools/test_asset_check.gd` · `tools/development/asset_check*` · 메모 `PHASE6_NOTES_F3.md`.

1. **BUG-0084**(RA-04 · RA-05): 배포물에 라이선스 글이 실제로 들어간다 — `export_presets.cfg` 포함 목록에 글꼴 OFL 글 · 팩 `License.txt`(대장이 "동봉"이라 적은 것 전부) · 설정 정보 탭에서 글꼴 OFL 전문과 자산 출처를 읽을 수 있게(오프라인 · 넘김 · 키보드). 실제 내보내기(`--export-pack` 또는 CI 내보내기 길)로 파일이 들어갔는지 센다.
2. **BUG-0087**(RA-09): 모듈 폴더 PNG 16개 대장 행 · 낡은 대장 행 정리 · PS-T08(자산 검사)이 `modules/**` 자산도 대장과 맞춰 봄(대장에 없는 배포 자산 = 실패).

## 5. P6-ID2 정본 동기화 2 (F1~F3와 같은 때 — 정본만)

**소유**: P6-ID와 같음(`docs/architecture/**` · `docs/game-design/*.md` · `wireframes/**` · `docs/quality/TEST_PLAN.md` · `docs/module-system/**`(스키마 사본 제외) · `docs/performance/**` · `docs/coding-system/**`) + `docs/quality/defects/BUG-0075.md`~`BUG-0087.md` 새 파일 · INDEX 새 줄 · 셈 · 메모 `PHASE6_NOTES_ID2.md`.

1. 결함 파일 BUG-0075~0087(`PHASE6_REVIEW.md` 원문 · BUG-0070 꼴 · 상태 `분석됨` · 심각도는 D-119 표) + INDEX 줄 · 셈.
2. I0 정본 요청 CR-I0-1~14(`PHASE6_NOTES_I0.md` 5절) · ID 메모의 "Queen 확인 요청" 약 40건(D-116 — 구현대로) · Tangly 꾸미기 이름 = 로캘 「탱글이 구름친구」(GAME_DESIGN §7.6) · 보통 모드 포커스 링 = 바깥 링만(UI_UX_SPEC §7.1 — 코드대로) · RA-08 "모든 월드 = 설치된 모든 월드" · RB-08 반말 통일(WF-13 · GAME_DESIGN §7.2 ④) · BUG-0071 WF-05 · BUG-0079 조작표 키(F1이 정한 키 — F1 메모를 보고, 없으면 "F1 정함" 자리표 대신 Queen에 요청) · BUG-0081 선택 필드(DATA_MODEL — 이름 `hub_collectibles_bonus`) · BUG-0083 검증 코드(F2가 새 코드를 만들면).
3. 보코 몸 색 규칙 ②(BUG-0064 · Q-D-1): 화면에서 재는 꼴(윤곽 가장자리 |ΔL*| 중앙값 ≥ 15 · 10 % 값 ≥ 5 — **문턱은 창 실측 뒤 확정**, 지금은 "제안 · 실측 대기"로).
4. 문서마다 판 올림 + 변경 이력 한 줄(그 문서 꼴). 계획 ID 수가 바뀌면 메모에(추출기 `total` · `r4=pass`).

## 6. 검증 · 끝낼 때 (F1 · F2 · F3 · ID2)

- 마지막 커밋 위 깨끗한 트리 `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6`: 시험 실패 0 · R1 missing 0 · CU1 · M3 · S1 PASS · 그 밖 실패는 R3(창) · PR1(not_run)뿐. ID2는 R1 · R2 종료 0 · 추출기만.
- 메모(반영표 · 회귀 시험 · 변이 표 · 돌린 명령과 결과 · 태그 뒤 Core 변경 목록(파일 · 사유) · 요청 · Queen 결정 요청) 커밋. 최종 응답 40줄 이하. **push 금지.**

## 7. 그다음 (Queen 몫 — 참고)

P6-I1: 네 가지 병합 → IT-SL-07 우회 걷기 · 다른 작업자 "요청" 합침 · 창 몫(풀려 있으면) → **Core 0.3.1**(`core_info.gd` · `project.godot` · CHANGELOG `[0.3.1]` — BUG-0070~0087 · `ui_tour.gd`) → 리허설 CI → 태그 `core-v0.3.1`. 그 뒤 단계 4 P6-M 측정(0.3.1 위 — 다른 일 없이) → 단계 7 게이트.

## 8. P6-I1 통합 · Core 0.3.1 (F1 · F2 · F3 · ID2 병합 뒤 — Queen, 2026-12-18)

> 기준 = main `4581ced`(ID2 `b2c90d8` · F3 `6edd434` · F2 `d5f9085` · F1 `4581ced` 병합 — 네 가지 각각 CI 시험 실패 0, 합친 나무는 아직 CI 전). 결정 = BRIEF D-120. **이 단계는 너 혼자** 고친다 — 소유 = 단계 6 네 작업자 소유 전부 + `presentation/app/**` · `project.godot` · `core/domain/common/core_info.gd` · `CHANGELOG.md` · `tests/**` · `tools/**` · 정본 문서 · `docs/quality/defects/**` · 메모 `PHASE6_NOTES_I1.md`. `modules/**`는 고치지 않는다(필요하면 메모 "콘텐츠 요청").

1. **합친 나무 먼저**: 깨끗한 트리 `run_ci.sh --phase 6`(headless) — 네 가지가 만나며 깨진 곳을 고친다(제품이 틀리면 제품 · 판정 약화 금지).
2. **요청 모음**(각 메모 "요청" 절): R-F1-1 `project.godot` 입력 동작 `guide_toggle` = G + `expected_input_actions.json`(BUG-0079 시험이 스스로 더하는 갈래를 걷음) · R-F1-3 IT-SL-07 BUG-0071 우회 걷기 · R-F1-4 `p6_plans.gd` 낡은 주석 · R-F1-5 `controls_guide` 글 한도 범주 · F2: `repeat_times` help 줄 + F1 `test_learning_guide.gd`(help = desc 가정) · F3 R-F3-1~7(TEST_PLAN PS-T08 줄 · 화면 순회가 설정 정보 탭을 들름 · `test_core_sfx_keys.gd` 머리말 · 배움 노트·정보 탭 포커스 링 확인 · `make_world_icons.gd`는 메모만(개발 도구 · 이전부터)).
3. **Q-F3-1 모듈별 자산 대장**(D-120): `asset_check_ledger`가 `modules/<id>/THIRD_PARTY.md`(Core 대장과 같은 표 꼴)도 읽어, 모듈 자산은 Core 대장 **또는** 그 모듈 대장에 있으면 통과 — 앞으로 월드를 더할 때 Core 파일을 고치지 않게(G-1). 지금 네 월드 줄은 Core 대장에 그대로. 리허설 다섯째 월드(시험 견본)에 자산이 있으면 견본 쪽 대장으로 PR1이 통과하는지. MODULE_SYSTEM에 한 줄(모듈 대장 — 선택 파일).
4. **Q-F2-2 반말**(D-119 · D-120): 배움 노트에 보이는 블록 desc · 남은 help(ko — 해요체인 것)를 반말로(글 한도 · en은 그대로). 시험이 글자 그대로를 단언하면 같이.
5. **정본 줄**: ID2 메모 5절 "I1 확인 요청" 9개(F1 · F2가 정한 것으로 채움 — BUG-0079 G · Esc · BUG-0080 새 이름 · BUG-0083 `LOC_BAD_VALUE` 재사용 · BUG-0081 bool · BUG-0085 상한·키별 처리 · BUG-0086 결과) · R-F1-2(ADR-0026 표 · WF-04 · UI_UX_SPEC) · F2 정본 요청(DATA_MODEL §12.3 · TEST_PLAN SD-T08 · MODULE_SYSTEM 한 줄 · ARCHITECTURE 읽어 주기 정리 규칙 · 실행 시작 저장 · GAME_DESIGN §7.7 · §11 · §7.2 · WF-13 · CODING_ENGINE §1.5) · Q-F1-4(스크롤 영역 안쪽 링 · 슬라이더 링 위젯 · `has_blocking_overlay`). 문서마다 판 올림 + 변경 이력 한 줄.
6. **결함 상태**: BUG-0070~0087(0064 제외) → `수정됨`(회귀 시험 · 고친 커밋 — 각 메모) · INDEX 셈. BUG-0064는 그대로(창 실측 대기).
7. **Core 0.3.1**: `core_info.gd` `CORE_VERSION` · `project.godot` `config/version` · CHANGELOG `[0.3.1]`(태그 뒤 Core 변경 전부를 이름으로 — F1 · F2 · F3 메모 "태그 뒤 Core 변경" + `ui_tour.gd` + 이 단계 — 결함 번호와 함께, "월드 추가가 Core를 요구했나" = 아니오 · 이유) · 버전 글자 단언 고침. 네 모듈 `minimum_core_version`은 0.3.0 그대로(0.3.1은 고침뿐).
8. **창**(풀려 있으면 · `caffeinate -dimsu`): `run_ci.sh --phase 6 --windowed --w2` · `p6_full_kbd` 창 · `p6_boko`(BUG-0064 숫자). 잠겨 있으면 "창 확인 대기" + 명령.
9. **끝 검증**: 마지막 코드 커밋 위 깨끗한 트리 `caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 6 --rehearsal` → 시험 실패 0 · R1 missing 0 · **PR1 PASS** · CU1 · M3 · S1 PASS · 그 밖 실패는 R3(창)뿐. R1 · R2 종료 0. 메모(반영표 1~9 · 돌린 명령과 결과 · 다르게 한 곳 · Queen 결정 요청) 커밋. 최종 응답 40줄 이하. **push · 태그 금지**(태그 `core-v0.3.1`은 Queen).

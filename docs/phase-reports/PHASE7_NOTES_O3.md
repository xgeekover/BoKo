# Phase 7 메모 — P7-O3 단계 1a (허브 바람방울 · 글 검사 빠른 길 · 검증기 BUG-0088 · BUG-0064 그림 몫) (작업자 메모, 정본 아님)

> 지시: Queen → P7-O3(2026-12-19, 브리프 `PHASE7_STEP1_BRIEF.md` 3.6절). 기준 커밋 `c998796`(D-130) — `git merge-base --is-ancestor c998796 HEAD` 참 확인.
> 읽은 것: 브리프 1 · 2 · 3.6절, `PHASE4_STEP2_BRIEF.md` 2 · 3절, `PHASE6_STEP1_BRIEF.md` 2절, `PHASE7_PLAN.md`, `PHASE7_SURVEY_STRUCTURE.md` C-2 · C-5 · C-9,
> `PHASE7_SURVEY_TESTS.md` D절(BUG-0064 · 0088 행), 결함 파일 BUG-0064 · BUG-0088, GAME_DESIGN 7.6절 규칙 ② · 9.9절, 측정 기록 `2026-12-18_M4-DEV_P6_polish.md` 4.4 · 6절,
> MODULE_SYSTEM 2.1절, 코드(`hub_bells.gd` · `procedural_fx.gd` · `loc_key.gd` · `json_catalog_loader.gd` · `module_validator.gd` · `boko_sep.gd`).
> 임시 파일 = `build/scratch/O3/`(git 무시). **push 하지 않는다.** 화면 = 잠김(`ioreg` `CGSSessionScreenIsLocked` 참 — 작업 시작 때) → 창 몫은 "창 실행 대기".

## 1. 진행

| 할 일 | 상태 | 커밋 |
|---|---|---|
| 0. 시작 확인 · 메모 | 완료 | — |
| 1. 바람방울 반짝(재질 공유 · 화면 밖 멈춤 · 비율 연결) | 완료(headless) · 창 확인 대기 | 아래 2절 |
| 2. `LocKey.has_control_char` 빠른 길 | 완료 | 아래 3절 |
| 3. BUG-0088 | 완료 — `수정됨` | 아래 4절 |
| 4. BUG-0064 그림 몫 | 대기 — 고칠 곳은 아래 5절에 먼저 정함 | — |

## 2. 바람방울 반짝 (조사 PB C-2 — 구현만)

- **바꾼 것**: `presentation/procedural/procedural_fx.gd` — `build` · `build_for` · `build_still`에 선택 인수 `shared`(부르는 쪽이 든 사전)를 더해 같은 (효과 · 모드 · 방출기 · 색 · 팔레트)의
  `ParticleProcessMaterial`(크기 곡선 텍스처 포함) · 조각 메시 · 멈춘 반짝 메시를 한 번만 만든다(재질 만들기를 `process_material(gen, color)`로 떼어 냄 — 수치 그대로).
  인수를 주지 않는 길(허브 소품 · 컷신 · 리그 · 보코 상태)은 예전과 같다. 보이는 상자 `visibility_box(gen)` — 바람방울 반짝만 **1.4 × 1.5 × 1.4 m**(반짝이 닿는 곳 + 흔들림 + 여유), 나머지 효과는 예전 8 m 그대로.
  `presentation/explore/hub_bells.gd` — 허브 하나에 사전 `_fx_shared` 하나(정적 캐시 아님 — 허브와 함께 풀림, LK-T11 L-6과 다투지 않음) · `set_fx_ratio`가 **이미 붙은 반짝**의 `amount_ratio`에도 곧바로 건다 · `get_fx_ratio()`(시험).
- **화면 밖 멈춤을 어떻게 했나**: 엔진은 GPUParticles3D를 보이는 상자(`visibility_aabb`)가 시야에 들 때만 처리 · 그린다(Godot 문서 `visibility_aabb` — "particle system to be active"). 예전 상자 8 × 8 × 8 m는
  방울 둘레 4 m 안이 조금만 화면에 들어도 "보임"이라 화면 밖 방울도 돌았다 → 반짝 크기에 맞춘 상자로 바꿈. `VisibleOnScreenEnabler3D`를 따로 달지 않은 까닭: 그것도 화면 밖일 때만 노드를 멈추는데
  화면 밖 입자는 맞춘 상자로 이미 처리 · 그리기를 하지 않는다 — 같은 판정을 노드 8개로 한 번 더 할 뿐이다(엔진 동작은 문서 + 소스 기억, 창 확인 대기). `visibility_range`(먼 방울 숨김)는 그림이 바뀌어 넣지 않았다 — 단계 3 '낮음' 규칙(Q-PB-7) 후보로만.
- **비율 연결 확인**: 예전에도 허브 `apply_quality` → `QualityPresets.apply`가 허브 트리 아래 모든 GPUParticles3D를 맞춰서 진입 때 값은 맞았다. 빈틈 = `set_fx_ratio`가 저장만 해서 허브를 거치지 않고 부르면 이미 붙은 반짝은 그대로였다 → 고침. '낮음' = 0.5 그대로(끄지 않음).
- **움직임 줄이기 대체**: 그대로 — 켜면 방울마다 멈춘 반짝 하나(입자 0 · 예전 `build_still`과 같은 메시 · 자리 · 그림자 끔 · 사라지지 않음) · 흔들림 0, 끄면 입자로. 시험으로 확인(아래).
- **조사와 다른 점**: 조사 PB C-2는 "방울마다 GPUParticles3D 둘"이라 했으나 코드는 방울마다 방출기 **하나**(`Emitter0`)다(조각 메시 · 재질 · 곡선 텍스처가 방출기마다 따로였다).
- **시험**(새 `tests/integration/explore/test_hub_bells_glint.gd` — 5 cases, 계획 ID 없음): ① 한 허브 7개 반짝 = 재질 1 · 메시 1 · 곡선 1 + 수치가 예전 생성과 같음 · 사전 없는 길은 따로
  ② 상자가 반짝이 닿는 곳(값에서 계산)을 덮고 예전 상자의 1/50보다 작음 · 다른 효과 상자 그대로 ③ 허브 반짝도 그 상자 ④ 설정 품질 low · high → 붙은 반짝 · 다시 만든 반짝 · 새로 보이는 방울(B3) 모두 같은 비율
  ⑤ 움직임 줄이기 대체 그대로 · 멈춘 메시 공유. 실행: 5/5 통과. 기존 관련 suite 8개(바람방울 · 효과 · 소품 · 리그 다듬기 등 69 cases) 실패 0.
  고치기 전 코드면 ①(재질 7) · ②(8 m) · ④ 중 `set_fx_ratio(0.25)` 줄 · ⑤ 멈춘 메시 공유가 실패한다(코드 읽기로 확인 — 실행은 안 함).
- **창 확인 대기**: 실제 화면 밖 멈춤(draw call · 그려진 입자 수) · 허브 틀 시간 = 창 + 같은 시각 A/B(P7-M — 성능 주장은 하지 않는다). 그림이 같은지 눈 확인도 창 몫.

## 3. `LocKey.has_control_char` 빠른 길 (조사 PB C-5)

- **바꾼 것**(`core/domain/localization/loc_key.gd`): 글자마다 GDScript `unicode_at` 반복 → 엔진 안 연산 몇 번 — `to_utf32_buffer().to_int32_array()`(코드 포인트 그대로 —
  `unicode_at`과 같은 값) → `sort()` → 가장 작은 값 < 32 · 가장 큰 값 < 127이면 끝 · `bsearch(127)` · `bsearch(0x202A)` · (필요하면) `bsearch(0x2066)` 자리 값으로 네 범위를 본다.
  RegEx · 엔진 클래스 없음(domain 허용 목록 — String · PackedByteArray · PackedInt32Array 메서드뿐). 다른 후보(`strip_escapes` 길이 + UTF-8 바이트 `find`)도 같은 판정이었고 조금 느려 버렸다.
- **같은 판정 확인**: 새 `tests/unit/domain/localization/test_loc_key_control_fast.gd` 3 cases — 고치기 전 코드를 기준 함수로 옮겨 대조: 경계 26개(범위 시작 · 끝 · 바로 바깥 ·
  가운뎃점 · 한글 · BOM · 이모지) × 자리 7 · 코드 포인트 U+0001–U+2FFF 전수 × 3꼴(36,861) · 출시 글 전부(Core 로캘 + 네 월드 · 견본 로캘 — 2,806개 · 61,364자) · 고정 씨앗 무작위 5,000. 통과.
  기존 `test_loc_key.gd` 9 · `test_locale_text_markup.gd` 1 · 로더 · 카탈로그 · 흐름 suite 4개 21 cases 실패 0. **계층 검사 L1**(`tools/ci/check_layers.sh`) `PASS violations=0`. 스크립트 검사 C2 `errors=0`.
- **시간(부하 중 · 참고 — 판정 · 주장 아님, MC-1)**: 스크래치 `build/scratch/O3/gd/bench_ctrl.gd`(에디터 바이너리 headless) — 같은 글 2,806개를 예전 · 새 함수로 번갈아 15번, 가장 짧은 값:
  예전 5.69 ms → 새 1.35 ms(같은 판정 59,668 견본 불일치 0). 그때 부하 평균 2.2, 내 Godot 하나. `discover_all` BENCH-08 값은 P7-M이 조용한 기계에서 같은 시각 A/B로.

## 4. BUG-0088 — 모듈 최상위 허용 파일 이름

- **고친 곳**: `core/application/module/module_validator.gd` `TOP_FILES` = `manifest.json` · `readme.md` · `credits.md` · `license.txt` · `third_party.md`(소문자 — 같은 검증기 이름 규칙
  `^[a-z0-9_][a-z0-9_.-]*$`과 맞춤). 대문자 `README.md` 등은 지금처럼 `FILE_BAD_NAME`(오류 → 격리) — 이제 허용 목록에도 없으니 `FILE_UNEXPECTED` 경고도 같이 붙는다(다른 나쁜 루트 이름과 같은 꼴).
  새 코드 없음 — 157 · 케이스 수 164 불변. Core 판은 그대로(MODULE_SYSTEM 10.3절 "Phase 7" 1 — 단계 3 뒤 0.3.3 태그에 든다).
- **정본**: MODULE_SYSTEM **0.7.22 → 0.7.23** — 2.1절 트리(`README.md` → `readme.md`) · "최상위 허용 항목" 줄 · 머리 "작성" 칸 · 14.7 이력 행.
- **회귀**: 새 `tests/module/test_module_top_files.gd`(`## @test-id BUG-0088`, headless — CI가 읽는다) — 견본 `sky_garden_min` + 파일 하나 더함(raw_text) → builtin · external × FULL · BOOT:
  소문자 넷 → 그 파일 문제 0 · 문제 목록이 기준과 같음 · 오류 0 · 로드됨 / 대문자 셋 하나씩 → `FILE_BAD_NAME` 오류 · 격리.
  **고치기 전 코드로 먼저 돌려 실패 확인**: 16 failures(소문자 파일마다 `W:FILE_UNEXPECTED`) → 고친 뒤 1/1 통과. `tests/module` + `tests/unit/application/module` 139 cases ·
  검증기를 쓰는 다른 suite(모듈 CLI 둘 · P6 견본 · 모듈 소스 · 통합 모듈 셋 · 스테이지 정의) 52 cases 실패 0.
- **결함 파일**: `docs/quality/defects/BUG-0088.md` → `수정됨`(같은 커밋 — R5가 이 태그의 통과를 요구). `INDEX.md`는 지시대로 고치지 않았다(Queen 몫).
- **변경 요청(정합 — 해 없음, 남의 파일)**: 내보내기 · 문서에 남은 대문자 이름 — `export_presets.cfg` `exclude_filter`의 `modules/*/README.md` · `tools/development/check_export_uids.sh`
  91 · 188줄 · ARCHITECTURE 3324줄 표. `.md`는 include_filter에 없어 내보내지지 않으므로 지금 해는 없다 — 소문자 `modules/*/readme.md`로 맞출지 Queen이 정한다.

## 5. BUG-0064 — 고칠 곳 결정(코드를 고치기 전에 적음)

**떨어지는 4칸**(P6-M 실측, 규칙 ② = 가장자리 ΔE00 p10 ≥ 13 그리고 영역 ΔE00 ≥ 12): 공장 허브 **라벤더** Compact · Regular(영역 8.5 · 7.2) ·
숲 퍼즐 **바다** Compact(영역 10.1 — Regular는 12.0으로 문턱에 딱 붙음) · 숲 퍼즐 **라벤더** Regular(가장자리 p10 10.7). 넷 모두 몸 색 **라벤더 · 바다** 두 색에서만 난다.

| 후보 | 닿는 파일 | 판단 |
|---|---|---|
| **색**(몸 색 두 개) | **`core/data/progression/cosmetics.json`**(Core 색 데이터 — `core.cos_color_lavender` · `core.cos_color_ocean`의 `visual.color`) + 같은 값의 아이콘 `assets/ui/icons/cosmetics/color_{lavender,ocean}.svg`(채움 한 곳) + 정본 GAME_DESIGN 7.6절 표 두 행(소유 밖 — 변경 요청) | **고른다.** 4칸이 모두 이 두 색이다. 모듈을 건드리지 않는다(G-1′ 불필요). 저장은 꾸미기 id만 들고 있어 값만 바뀐다. 이름(라벤더 · 바다 파랑)에 맞는 색이어야 하고 초록 · 회청 계열 금지(7.6절) |
| 바닥 | 공장 허브 바닥(`modules/robo_factory` 팔레트 · 허브) · 숲 퍼즐 타일 · 안개(`modules/mystery_forest`) | **고르지 않는다** — `modules/**` = 멈추고 변경 요청 몫. 색으로 80칸이 안 되면 그때 변경 요청(공장 허브 바닥 · 숲 첫 스테이지) |
| 윤곽선 | 보코 리그(`presentation/characters/**` — 소유 밖 · 색 데이터 아님) | **고르지 않는다** — 모든 화면 · 모든 색의 그림이 바뀌고, 가장자리 p10은 올리지만 영역 ΔE00(공장 허브 라벤더 7.2 → 12)은 거의 못 올린다(몸 가면 평균에 몇 % 섞일 뿐) |

- **값은 창 실측으로만 고른다.** 색 값끼리의 ΔE00(계산 — `build/scratch/O3/py/de.py`)은 렌더 값과 크게 다르다: 라벤더 ↔ W2 tile_top 11.1(렌더 영역 8.5 · 7.2), 바다 ↔ W3 tile_top **44.2**(렌더 영역 10.1 — 숲 퍼즐은 안개 · 보라 옆면 · 조명이 섞인다). 그래서 계산으로 새 색을 정하면 지금 통과하는 문턱 근처 칸(숲 허브 라벤더 p10 13.1 · 영역 13.3, 우주 퍼즐 라벤더 p10 13.4 · 바다 13.3, 숲 퍼즐 바다 Regular 영역 12.0)을 떨어뜨릴 수 있다 → **눈 감고 색을 바꾸지 않는다.**
- 화면이 잠겨 있어 스윕(후보 색 × 80칸)을 지금 못 한다 → **창 실행 대기**. 회귀 창 시험이 후보 색을 받아 같은 80칸을 재게 만든다(아래 4절 — 환경 변수로 후보를 넣는 진단 실행, 기본은 카탈로그 색).

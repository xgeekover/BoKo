# Phase 1 단계 1 공통 지시 (Queen → P1-B · P1-C · P1-D, 2026-11-29)

> 세 작업자가 **각자 별도 git worktree**에서 동시에 일한다. 이 문서는 셋 모두에게 같은 규칙이다. 작업자별 범위는 맨 아래 표와 각자의 지시문.

## 1. 먼저 읽을 것 (이 순서)

1. `docs/phase-reports/PHASE1_PLAN.md` — 작업 분해, 단계 0 결과
2. `docs/phase-reports/PHASE1_NOTES.md` — P1-A 메모. 특히 **"다음 작업자(B·C·D)에게"** 절과 N-03·N-05·N-15·N-22
3. `docs/_shared/BRIEF.md` §8 실측 함정 전부 + D-041~D-043
4. `docs/architecture/ARCHITECTURE.md` §2(계층·금지 의존·R-1~R-19), §4.5(테스트 대체), §5.14(매니저 공개 API — **계약**), 자기 범위의 §5.x 포트, §10.1(파일 위치)
5. `docs/architecture/DATA_MODEL.md` 자기 범위 절, `docs/quality/TEST_PLAN.md` §1(결정성 DT-*)·자기 몫 테스트 ID 표, 관련 ADR

## 2. 작업 공간과 파일 소유

- **자기 worktree 폴더(현재 작업 디렉터리)에서만** 일한다. 메인 체크아웃(`…/projects/Boko`)이나 다른 worktree를 읽거나 쓰지 않는다.
- 고칠 수 있는 파일 = **아래 표의 자기 소유 경로** + 그 안에 새로 만드는 파일. P1-A가 둔 `[시그니처 골격 — 구현 P1-x]` 파일 중 자기 몫은 이어서 채운다(시그니처는 §5.14 그대로).
- **고치지 않는 파일**(Queen 전용): 계약·공통 코드 `core/application/ports/**`, `core/domain/common/**`, `core/application/common/app_config.gd`, 다른 Phase 스텁 `core/domain/{board,coding,progression}/**`·`core/application/{coding,progression}/**`, `presentation/**`(P1-E), `project.godot`, `export_presets.cfg`, `tools/**`(CI·계층 검사·`layer_rules.json`), `docs/**`의 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR·BRIEF 등), `README.md`, `CHANGELOG.md`, `assets/THIRD_PARTY.md`(P1-C만 예외), 다른 작업자 소유 파일.
- 위 파일을 바꿔야 일이 된다면: 그 부분만 멈추고 메모에 **"계약/도구 변경 요청: 무엇·왜·제안"**을 적고 나머지를 계속한다. 정본을 몰래 바꾸거나 우회하지 않는다.
- 같은 `class_name`을 두 번 만들면 R-10 위반이다. 테스트 대역(`Fake*`·`InMemory*`·`Recording*`·`Scripted*`)은 `tests/support/`에만, **그 포트의 실물을 맡은 작업자만** 만든다(표). 남의 대역이 필요하면 자기 테스트 파일 안의 `class_name` 없는 내부 클래스로 쓴다.
- 저장소 밖에 쓰지 않는다. 임시 파일은 `build/scratch/<작업자>/`(git 무시). `user://` 실제 파일 테스트는 `user://test/<suite>/`(DT-5). CI는 실행마다 격리 HOME을 쓴다.

## 3. 테스트·검증 규칙 (원문 §16 — 어기면 그 작업은 불합격)

- 실행: `tools/ci/run_ci.sh`(마지막 줄이 `CI_VERDICT RESULT: PASS`여야 끝) · 자기 몫 확인 `tools/ci/run_ci.sh --phase 1` → `build/ci/<run_id>/required_tests.json`의 `missing_in_source`·`failed`·`not_executed`에서 **자기 몫 ID가 모두 빠졌는지** 확인(다른 작업자 몫 때문에 `--phase 1` 전체는 FAIL이어도 된다).
- 계획 테스트는 함수 바로 위 `## @test-id <ID>`, 함수 이름 = 계획 표 "이름" 열. `extends GdUnitTestSuite`.
- 정적 타입 경고 = 오류(P1-A 메모 "다음 작업자에게"). 전역 함수 이름(`abs`·`str`·`log`…)을 변수로 쓰지 말 것, 안 읽는 변수 금지.
- **실행하지 않은 테스트를 통과라고 보고하지 않는다.** 보고하는 숫자는 실제 실행 출력에서 옮긴다.
- **Mock과 실물을 구분해 보고한다**: 테스트가 대역을 썼으면 "IT-xx 통과 — InMemorySaveStorage 사용"처럼 적는다.
- 계획 ID의 전제가 Phase 1에 아직 없으면(예: W1 콘텐츠·코딩 엔진 필요) **꾸며 통과시키지 않는다** — 메모에 "전제 없음: 무엇이 필요한지"를 적고 Queen에게 보고.
- 계층 검사(C3)가 잡으면 코드를 고친다. 예외 추가는 Queen만(D-042 CoreDataLoader 한 줄은 이미 등록됨).

## 4. 기록·커밋

- 메모 파일 `docs/phase-reports/PHASE1_NOTES_<B|C|D>.md`를 **단계마다 바로** 갱신한다(사용량 한도로 언제 끊길지 모른다): 진행 표, 정본과 다르게 한 곳(N-xx 형식), 실제로 돌린 명령과 결과, Queen 결정 요청.
- 자기 worktree 브랜치에 **중간 커밋**을 자주 한다(push 금지). git은 worktree 폴더에서 단순 명령으로(`git -C`·`&&` 사슬 쓰지 않기). 커밋 메시지 끝에 두 줄:

```
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FTy6gCCdn2jfmcxm3sE7dm
```

- 커밋 전에 새 파일에 개인 정보·로컬 절대 경로(`/Volumes/…`, `/Users/…`, 컴퓨터 이름)가 없는지 확인한다(공개 저장소).

## 5. 끝낼 때 보고 형식

1. 만든 것(파일·클래스), 2. 실제 실행 결과(`run_ci.sh` 마지막 줄·testcase 수, `--phase 1`에서 자기 몫 ID 상태), 3. Mock 사용 목록, 4. 정본과 다르게 한 곳, 5. 못 한 것·전제 없음, 6. Queen 결정 요청, 7. 마지막 커밋 해시와 브랜치 이름.

## 6. 소유 표

| 작업자 | 소유 경로 (새 파일 포함) | 테스트 대역 소유 | 자기 몫 계획 ID |
|---|---|---|---|
| **P1-B** 저장·설정·플랫폼 | `core/domain/save/**`, `core/application/save/**`(SaveManager·SettingsService·SaveLoadResult·ProgressView 골격 이어받음), `core/infrastructure/save/**`, `core/infrastructure/platform/**`, `tests/unit/**/save/**`, `tests/unit/**/platform/**`, `tests/integration/save/**`(하네스 셸 스크립트 제외), `tests/fixtures/save/**`, `tests/support/`의 아래 대역 | `FakeClock`, `InMemorySaveStorage`, `FakePlatform` | SD-T01~T23·T25~T29 · IT-SL-05·06(서비스 수준에서 가능하면) |
| **P1-C** 다국어·데이터·로깅·이벤트 | `core/domain/localization/**`, `core/application/localization/**`, `core/application/event/**`(EventManager 골격 이어받음), `core/application/common/boko_log.gd`(다듬기), `core/infrastructure/localization/**`, `core/infrastructure/data/**`, `core/infrastructure/logging/**`, `core/data/**`, `localization/**`, `assets/fonts/**`, `assets/THIRD_PARTY.md`(글꼴 줄 추가), `tools/development/i18n_check.gd`(새 파일 — C4가 자동 실행, 표식 `I18N_CHECK RESULT:`), `tests/fixtures/i18n_check/**`, `tests/unit/**/localization/**`·`event/**`·`logging/**`·`data/**`, `tests/integration/localization/**`, `tests/support/memory_log_sink.gd`(이어받음)와 아래 대역 | `FakeTranslation`, `InMemoryCoreData`, `MemoryLogSink` | IT-LO-05·07·08 · L10N-T01~T04 · LK-T10 · LG-T02(개인 정보 검사기 — LG-T01이 쓸 것) |
| **P1-D** 모듈·월드·스테이지·게임 흐름·리소스 | `core/domain/module/**`(ModuleManifest·WorldDefinition 골격 이어받음), `core/application/game/**`, `core/application/world/**`, `core/application/stage/**`, `core/application/module/**`(ModuleLoadReport 골격 이어받음), `core/infrastructure/module/**`, `core/infrastructure/resource/**`, `tests/unit/**/module/**`·`game/**`·`world/**`·`stage/**`·`resource/**`, `tests/integration/module/**`, `tests/fixtures/modules/**`, `tests/support/`의 아래 대역 | `InMemoryModuleSource`, `FakeAssetLoader`, `FakeModuleProbe`(필요할 때만) | LK-T08·T09 · GameManager 전이표·WorldManager·StageManager 골격·ModuleService/Validator(manifest·world 수준) 단위 테스트(계획 ID 없는 것은 ID 꼴 문자열 쓰지 않음 — R2) |
| P1-E(단계 2, 나중) | presentation/app·ui·menus, CompositionRoot·AppServices·TestServices, 시험 씬, W1 | `TestServices` | LK-T01·T03·T05 · ES-T12 · IT-SL-01~04·11·12 · IT-LO-01·03·04·06 · LG-T01 |

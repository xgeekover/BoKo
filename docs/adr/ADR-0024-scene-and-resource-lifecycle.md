# ADR-0024: 씬·리소스 수명 — 상주 셸 + 한 길 전환 + 범위(scope) 캐시

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-29
- **작성**: A2 아키텍트(수정 라운드 1, 수정자 F6 — Queen QD-4·R2-010)
- **근거 자료**: `ARCHITECTURE.md` §5.9·§5.14.2·§5.14.3·§5.14.6·§6.2·§6.4·§7.1~§7.4, `TEST_PLAN.md` LK-T01~T10·IT-MR-02·03, `PERFORMANCE_PLAN.md` PT-01, BRIEF D-029·D-037, `TECH_SPIKE_REPORT.md` §4(MultiMesh)

## 맥락

- 원문 §10 「리소스 캐싱」「불필요한 노드 생성 최소화」「필요 없는 오브젝트 비활성화」「월드 전환 시 리소스 정리」, 성능 표 「월드 전환 — 불필요한 리소스 재사용 및 정리」「메모리 가능한 한 1GB 이내」. 원문 §13 Phase 1 게이트 「기본 씬 전환 성공」.
- PRD: REQ-ARCH-013(SceneManager — 이전 씬 노드 잔존 0), REQ-ARCH-023(ResourceManager), REQ-PERF-005~008(캐싱·노드 최소화·비활성화·월드 전환 정리), REQ-PROC-112(기본 씬 전환).
- Godot 기본 방식 `get_tree().change_scene_to_file()`은 현재 씬 전체를 갈아 끼운다 — 오디오·입력·오버레이가 끊기고, 전환 순서(해제 → 로드)를 앱이 정할 수 없다. 퍼즐 3D는 CodingEditorScreen 안 SubViewport에 산다(D-037) — 콘텐츠 자리가 두 곳이다.
- Godot `ResourceLoader`는 자체 캐시를 갖지만 "어느 월드의 것인가"를 모른다 → 월드를 바꿀 때 무엇을 놓을지 앱이 따로 알아야 한다. 씬 로딩은 스레드로 할 수 있고(`load_threaded_request`), 늦게 도착한 결과가 이미 떠난 화면에 붙으면 안 된다.
- 이 결정은 v0.3까지 ARCHITECTURE 본문(§7)에만 있었고 ADR이 없었다(R2-010 — 원문 §16-4 위반).

## 결정

1. **상주 셸**: 메인 씬 `Main`(ContentRoot·UIRoot·OverlayRoot·DebugRoot + SceneManager·InputManager·AudioManager 노드)은 앱 수명 동안 바뀌지 않는다. `change_scene_to_file`·`change_scene_to_packed`·`reload_current_scene`은 presentation에서 금지(계층 검사 — ARCHITECTURE §2.3·§2.4).
2. **한 길 전환**: 주 화면 전환은 `GameManager.route_requested(Route)` → `SceneManager.request(route)` 하나뿐이다. GameManager(application)는 요청만 하고, SceneManager가 끝났다고 보고(`on_route_finished`)해야 흐름 상태가 바뀐다. 모달(보상·일시정지·설정·대화)은 Route가 아니다(ARCHITECTURE §5.14.2 GM-1~GM-7, 전이표 T1~T18).
3. **전환 절차 고정**(ARCHITECTURE §7.4 S1~S7): 세대++·입력 잠금·연출 → **떠나는 쪽 정리를 새 로드보다 먼저**(teardown·HookHost 해제·`queue_free`·범위 해제) → 새 자원 요청 → 세대 확인 → 검사·`setup(services, args)`·`add_child` → 연출 끝·잠금 해제·완료 보고. 실패는 대체 Route로 — 빈 화면으로 남지 않는다.
4. **범위 캐시**(ResourceManager = `AssetLoaderPort` 구현): 범위 = `core`(앱 수명) · `world:<module_id>`(월드 진입 ~ 다른 월드·월드맵·메인 메뉴) · `stage`(스테이지 진입 ~ 나감). 같은 경로 = 같은 Resource 인스턴스이고, 범위는 "쥠" 표시만 가진다 — `release_scope(s)`는 s의 쥠만 지우고 어느 범위도 쥐지 않은 것만 참조를 놓는다(ARCHITECTURE §5.14.6 RM-1~RM-8).
5. **인스턴스는 캐시하지 않는다**: `PackedScene`은 범위에 남겨 다시 쓰지만 노드 트리(허브 인스턴스 포함)는 떠날 때 해제하고 돌아올 때 다시 만든다. 재진입이 느리다는 **측정**이 나오면 PERFORMANCE_PLAN이 예외(명시적 캐시 + 잔존 검사 제외 목록)를 제안하고 이 ADR을 개정한다.
6. **늦은 결과 버림**: 씬 로딩(`load_generation`)·표현 완료(실행 세대)·저장 디바운스가 같은 "세대 번호" 방식을 쓴다(ADR-0004 결정 5).
7. **노드에 묶인 수명**: 트윈은 노드에 묶고(`node.create_tween()`), 신호 구독은 메서드 Callable(람다 금지 — ADR-0009 결정 7). 화면 밖·비활성 오브젝트는 `visible=false` + `process_mode=DISABLED`, 반복 메시는 MultiMesh(ADR-0010).
8. **검증**: LK-T01(부팅 → 메인 메뉴 → 시험 씬 → 메인 메뉴, 노드 잔존 0·고아 0 — Phase 1 게이트), LK-T02~T10, IT-MR-02·03, PT-01. 계측은 `list_scope()`·`get_load_counts()`(디버그·벤치·test 프로필).

## 근거

- 상주 셸이면 음악·입력·토스트가 전환 중에도 끊기지 않고, 전환 연출을 오버레이 하나로 일관되게 보여 줄 수 있다(아이에게 "멈춘 화면"이 없다).
- 해제를 로드보다 먼저 하면 월드 A·B가 동시에 메모리에 있는 순간이 없어 저사양 1 GB 목표에 유리하다(전환 연출이 그 시간을 가린다).
- 범위 + 쥠 표시는 "이전 월드 참조 0"과 "Core 재로드 0"을 함께 지킨다 — Godot 자체 캐시만 쓰면 둘 중 하나를 앱이 보장할 수 없다.
- Flow를 완료 보고에서만 바꾸면 화면과 상태가 어긋나는 순간이 없고, 테스트가 흐름을 headless로 확인할 수 있다(GameManager는 application).

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| `change_scene_to_file()`로 화면마다 씬 교체 | 상주 노드(오디오·입력·오버레이)가 끊기고, 해제/로드 순서·실패 대체를 앱이 정할 수 없다. 퍼즐 3D가 화면 안 SubViewport에 사는 구조(D-037)와 맞지 않는다 |
| 허브 인스턴스를 `remove_child`로 떼어 두었다가 다시 붙이기 | 빠르지만 REQ-ARCH-013 "이전 씬 노드 잔존 0"을 깨고, 떼어 둔 노드의 `_process`·타이머·훅이 살아 있을 위험. 측정이 필요를 보일 때만 예외로(결정 5) |
| 범위 없이 Godot `ResourceLoader` 캐시만 사용 | 월드 전환 때 무엇을 놓을지 알 수 없어 "월드 전환 시 리소스 정리"(원문 §10)를 보장·측정할 수 없다 |
| 부팅 때 모든 월드 자산 미리 로드 | 초기 로딩 최소화(원문 §10)와 1 GB 목표에 어긋난다 |
| 새 씬을 먼저 로드하고 옛 씬을 나중에 해제(교차) | 전환이 조금 짧지만 두 월드가 동시에 메모리에 있다. 저사양 우선 |
| 화면마다 `ResourcePreloader` 노드 | 수명이 노드에 묶여 범위(월드)와 맞지 않고, 계측이 흩어진다 |

## 결과

- 장점: 전환 경로 하나 · 순서 고정 · 실패해도 빈 화면 없음 · 월드 전환 정리를 테스트로 판정 · 상주 노드 유지.
- 단점·비용: 허브 재진입마다 인스턴스화 비용(측정 대상 — PERFORMANCE_PLAN `stage_exit_ms`). SceneManager·ResourceManager·GameManager 세 곳의 계약을 함께 지켜야 한다(ARCHITECTURE §5.14).
- 후속 작업: Phase 1 — SceneManager·ResourceManager·GameManager 골격, LK-T01·T03·T05·T08·T09·T10, 시험 씬(`open_test_scene`, 디버그·test 프로필). Phase 4 — 허브 진입·마커 검사·LK-T02·T04·IT-MR-02·03. Phase 7 — 범위 조정·재진입 측정.

## 관련 REQ·문서

- REQ-ARCH-012·013·023, REQ-PERF-005·006·007·008, REQ-PROC-112, REQ-MODE-902(퍼즐에 PlayerController 없음), REQ-ARCH-024(구독 정리)
- ARCHITECTURE §5.9·§5.14·§6.2·§6.4·§7, ADR-0004(세대 번호), ADR-0009(Composition Root·구독 정리), ADR-0010(MultiMesh), ADR-0020(퍼즐 SubViewport), TEST_PLAN §3.9(LK), PERFORMANCE_PLAN PT-01

## 개정 이력

- 개정(2026-11-29, 수정 라운드 2 — 결정 유지·보충, Queen QD-11·ARCH_REVIEW AR3-003·AR3-013): ① **트리 일시정지 소유권**: `get_tree().paused`의 소유자는 **GameManager**(`set_overlay(PAUSED, …)`)이고 트리에 적용하는 코드는 상주 셸 `Main` 하나다(`overlay_changed(PAUSED, x)` → 같은 호출 안에서 적용, 계층 검사 R-18). v0.4는 퍼즐 화면(일시적 콘텐츠)이 트리를 멈춰, 일시정지 메뉴에서 나갈 때 해제 신호를 받을 화면이 먼저 사라지면 트리가 계속 정지 → 스레드 로딩을 폴링하는 Main·SceneManager도 멈춤 → **로딩 화면 영구 정지** 경로가 있었고 허브 일시정지에는 소유자가 없었다 ② **노드별 `process_mode` 표**(결정 1 보충, ARCHITECTURE §7.1): `App`·`Main`·`SceneManager`·`UIRoot`/`OverlayRoot`(일시정지 메뉴·대화 상자)·`InputManager`·`AudioManager`·`DebugRoot` = `PROCESS_MODE_ALWAYS`, `ContentRoot`(월드·허브)·`PuzzleStage` = `PROCESS_MODE_PAUSABLE`(명시 — ALWAYS 부모를 끊는다) ③ **일시정지 메뉴에서 떠나는 순서 고정**(결정 2·3 보충, 전이표 T14): 오버레이 닫기 → `ExecutionController.stop()`·`close()`(GM-4 `close_stage`) → 일시정지 해제 → `SceneManager.request()` — 전환은 언제나 정지되지 않은 트리에서 돈다 ④ **떠나는 쪽 정리를 호출 사슬 밖으로**(결정 3 보충, SC-8 — AR3-013): `request()`는 S1(세대·입력 잠금·연출)만 동기로 하고 S2 이후(teardown·`queue_free`·범위 해제)는 `call_deferred`로 다음 유휴 시점에(세대 확인 후). 버튼 처리기가 반환한 뒤 이미 정리된 파사드·구독 위에서 코드가 도는 일이 없다 ⑤ 월드 진입 S5는 모듈 씬을 **인스턴스화하기 전에** 씬 규칙(실행 가능한 데이터 금지, ADR-0006 개정·QD-14)을 `ModuleProbePort.probe_scene()`으로 재확인하고, 위반이면 S6(대체 Route). 회귀 테스트(일시정지 → 섬으로, 표현 중 일시정지 10 s 후 재개)는 TEST_PLAN §3.9 ES(수정자 G2).
- 개정(2026-12-19, Phase 7 단계 1 — 결정 5 보충, Queen D-138 · 결함 BUG-0094 · 구현 P7-LK, 근거 `docs/phase-reports/PHASE7_NOTES_LK.md`): **재질 셰이더 살려 두기(ShaderKeeper)** — 결정 5(노드 트리는 캐시하지 않음)는 그대로다. 다만 Godot 4.7은 BaseMaterial3D · ParticleProcessMaterial · CanvasItemMaterial의 셰이더를 "같은 셰이더 키의 재질이 살아 있는 동안"만 두므로, 장면을 떠날 때마다 재질이 모두 풀리면 다시 들어올 때 같은 셰이더를 새로 컴파일한다. macOS 호환 렌더러(OpenGL → Metal 층)는 지운 GL 프로그램의 Metal 함수 · 파이프라인을 프로세스에 남겨 장면 진입마다 phys_footprint가 늘었다(soak 바퀴마다 +14 MB — Godot 정적 메모리 · 객체 · 자원 수는 평탄). 그래서 SceneManager가 S2(떠나는 콘텐츠 teardown **앞**)에서 떠나는 콘텐츠 · UIRoot의 재질마다 셰이더 키 서명을 만들고, **키마다 재질 하나를 앱 수명 동안 쥔다**(BaseMaterial3D = 텍스처 · next_pass를 뺀 얕은 사본 — 떠난 장면 텍스처를 붙잡지 않음 · ParticleProcessMaterial · CanvasItemMaterial = 원본(사본은 원본 셰이더를 잇지 못함 — 실측) · ShaderMaterial = 파일 셰이더만 그 Shader). 쥔 재질은 어디에도 붙이지 않고 바꾸지 않는다. 상한 512(넘으면 WARN 한 번 · 더 쥐지 않음). **잔존 검사와의 관계**: 노드 · 범위 캐시 자원은 그대로 풀리므로 REQ-ARCH-013 "이전 씬 노드 잔존 0" · 범위 해제(RM-1~RM-8) · LK-T11 정확 일치는 그대로 통과한다. 쥐는 것은 Core 코드가 만든 재질뿐이다 — 모듈에는 셰이더 파일 · 파티클 재질이 없다(2026-12-19 확인). 모듈이 재질 자원을 갖게 되면 "이전 월드 전용 경로" 잔존 검사(PT-01 `stale_cached`)에 걸리지 않는지 다시 본다. 회귀 = `tests/integration/scene/test_shader_keeper.gd`(`@test-id BUG-0094`). 결과: 수정 뒤 같은 조건 soak 기울기 +14.06 → 약 +0.6 MB/바퀴(M4 디버그 엔진 · 부하 중 참고 — 판정은 PT-05 릴리스 벤치 2 h 재측정 P7-M · RD-LOW 2차 `soak`)
- 개정(2026-12-20, Phase 7 단계 3 — 결정 유지·보충, Queen D-146 · 결함 BUG-0097 · BUG-0089 · 구현 P7-I1, 근거 `docs/phase-reports/PHASE7_NOTES_I1.md`): **덮개 연출이 있는 전환의 틀 차례** — ① 덮개가 다 덮인 틀에서는 S2를 하지 않고 다음 틀(덮인 채 시작한 틀)에서 S2~S5를 한다 ② S5를 마친 틀(새 장면 첫 그리기) · 미리 그리기 틀을 지나 보통 틀 하나 더 덮어 둔 뒤 걷는다(`UNCOVER_AFTER_BUILD_FRAMES` = 2 — 덮개 연출이 2 ~ 3틀 길어짐) ③ 화면 계약 **선택 메서드 `make_warmup() -> Node`**: 새 콘텐츠 · 맨 위 화면이 주면 S5 다음 틀에 덮개 아래에서 한 번 그리고 그 셰이더 키를 ShaderKeeper에 남긴 뒤 다음 틀에 해제한다(노드는 캐시하지 않음 — 결정 5 그대로) ④ SceneManager의 새 메서드 `keep_shaders_from(root)`(그룹 `boko_scene_manager`로 찾음 — ARCHITECTURE 표에는 단계 6 정본 맞춤 때 더함) — 화면이 닫히기 전에 자기 재질 셰이더 키를 남긴다(예: 보코 상태 3D 미리보기). 덮개 연출이 없으면(시험 셸 · `none`) 예전 차례 그대로. 붙잡는 것 = 재질 사본 2개(+8.8 KB). 입력 잠금은 덮개가 걷힌 뒤 풀림(그대로).
- 개정(2026-12-21, Phase 7 단계 6 — 결정 유지·보충, Queen D-155 · 반박 검토 R-β 5(D-153) · 구현 P7-F · 정본 맞춤 P7-T2, 근거 `docs/phase-reports/PHASE7_STEP6_BRIEF.md` 3.1절 3번 · `docs/phase-reports/PHASE7_NOTES_T2.md`): **미리 그리기 계약 굳힘**(2026-12-20 개정 ③의 빈틈 — 화면이 돌려준 노드의 소유 · 그리기 확인이 정해져 있지 않았다) — ① 화면의 선택 메서드 `make_warmup() -> Node`는 부를 때마다 **새로 만든 · 부모 없는 노드**(또는 그릴 것이 없으면 null)를 돌려준다. **소유는 SceneManager로 넘어간다** — SceneManager가 자기 아래(덮개 아래)에 붙여 한 틀 그린 뒤 떼어 해제하고, 화면은 그 노드를 쥐거나 다시 쓰지 않는다(노드는 캐시하지 않음 — 결정 5 그대로) ② **위반**(이미 부모가 있음 · 앞서 넘긴 같은 노드를 다시 줌)이면 SceneManager는 경고 한 줄을 남기고 그 노드를 **건너뛴다 — 붙이지도 해제하지도 않는다**(남의 트리에 있는 노드를 떼거나 지우지 않는다 · 전환은 그대로 끝난다) ③ "이 앱에서 미리 그린 셰이더 키"(데워짐) 표시는 그 노드가 **실제로 한 틀 그려진 뒤에만** 한다 — 창이 최소화되는 등으로 그 틀이 그려지지 않았으면 표시하지 않고 다음 전환에 다시 그린다(전에는 붙이는 순간 표시해, 한 번도 그려지지 않은 키를 다시 그리지 않았다). 이미 데워진 키뿐이면 그리지 않고 바로 해제한다(넘겨받은 노드라 해제는 SceneManager 몫) ④ 정본 선언 = ARCHITECTURE v0.9.21 §5.14.3(SceneManager `keep_shaders_from(root)` · `get_shader_keeper` · 그룹 `boko_scene_manager` · 화면 계약 `make_warmup()` · ShaderKeeper — 상한 512 · 앱 수명) · §7.4 SC-9 · SC-10(2026-12-19 · 2026-12-20 개정이 "ARCHITECTURE 표에는 단계 6 정본 맞춤 때 더함"으로 남긴 몫). 덮개 연출이 없는 전환(시험 셸 · `none`)은 부르지 않는 것 · 입력 잠금이 덮개가 걷힌 뒤 풀리는 것은 그대로. 회귀 = P7-F headless 시험(위반 · 그려지지 않은 틀 · 소유 넘김 — 시험 이름은 P7-F 메모)
- 개정(2026-12-21, Phase 7 단계 6 P7-F 병합 뒤 — 결정 유지·보충, Queen D-159 · P7-F 변경 요청 CR-F-4 · 확인 요청 Q-F-1 받음 · 구현 P7-F(Core 0.3.4) · 정본 맞춤 P7-T2, 근거 `docs/phase-reports/PHASE7_NOTES_F.md` 4 · 5절 · ARCHITECTURE v0.9.22 §5.14.3 ③ · ④ · §7.4 SC-10): ① **메뉴 화면 미리 읽기** — 앱에서 처음 덮개 연출이 있는 전환(부팅 → 메인 메뉴)의 미리 그리기 차례에 한 번, 처음 열 때 멈칫하던 메뉴 화면(⚙ 설정 · 📖 배움 노트 · 👕 보코 상태 — SceneManager `WARM_SCREENS`)의 씬을 core 범위(앱 수명 — 결정 3)로 스레드 로딩 요청한다(노드를 만들지 않음 · 기다리지 않음 · 틀을 더 쓰지 않음 · 진단 `get_warmed_screens()`). 결정 5(노드 트리는 캐시하지 않음)와 RM-6(연 화면은 닫으면 해제)은 그대로다 — 미리 읽는 것은 리소스(PackedScene · 스크립트)뿐이고, 같은 경로를 UIManager가 열면 같은 리소스 인스턴스를 받는다. 짝 고침: 배움 노트는 탭 쪽 내용을 그 탭을 처음 고를 때 짓는다(BUG-0099). ② **"그려진 뒤에만 데워짐"의 headless 예외** — 그린 틀이 하나도 없는 실행(headless — 엔진이 그린 틀 수가 늘 0)은 미리 그리기 노드를 붙였다 뗀 것을 그린 것으로 본다(그리기 · 셰이더 컴파일 자체가 없어 다시 붙여도 얻는 것이 없다. 창 제품 실행은 메인 메뉴를 그린 뒤라 0일 수 없다). 시험 손잡이 `frames_drawn_source`(비면 엔진 값 — headless 시험이 최소화 창 · 그려진 틀을 흉내 냄). 회귀 = P7-F headless 시험(`tests/integration/scene/test_p7_f_warmup_contract.gd` · `test_p7_f_menu_first_open.gd`).

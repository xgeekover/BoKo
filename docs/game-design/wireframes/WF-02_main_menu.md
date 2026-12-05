# WF-02 메인 메뉴 (`main_menu`, 원문 Main Menu)

| 항목 | 내용 |
|---|---|
| 씬 | `presentation/menus/main_menu/main_menu_screen.tscn` (배경 3D는 루트 뷰포트 `ContentRoot`) |
| REQ | REQ-UI-001, REQ-BRAND-003·005·007·008·009, REQ-SAFE-903 |
| 데이터 | `GameManager.has_save()`, `progress.last_location`, 읽기 전용 모드 여부(DATA_MODEL §12.5 M-5) |
| Phase | P1 최소(시작·설정·끝내기) · P4 완성 |

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ (3D 배경: 떠 있는 타일 섬 위 보코 idle + 구름이 천천히 — 움직임 줄이기면 구름 정지)               │
│  ╭──────────────────────────╮                                                          │
│  │  BoKo 로고                 │ (96,96) 720×240                                          │
│  │  BoKo – Coding Adventure   │ `core.brand.product_name` 40 px (REQ-BRAND-005 대시까지 일치)   │
│  ╰──────────────────────────╯                                                          │
│  CODE · PLAY · EXPLORE  (96,352) 28 px                                                  │
│  코딩으로 만들고, 모험으로 배우는 세상!  (96,396) 26 px                                         │
│                                                          ┌───────────────────────────┐ │
│                                                          │ ▶  이어하기                  │ │ (1280,520) 544×104 주 행동
│                                                          ├───────────────────────────┤ │
│                                                          │ 🗺  월드맵                   │ │ 544×80, 간격 16
│                                                          │ ⚙  설정                     │ │
│                                                          │ 👪  보호자 공간               │ │
│                                                          │ ✕  끝내기                   │ │
│                                                          └───────────────────────────┘ │
│  v0.1.0 · (읽기 전용이면) ⚠ 이 기록은 새 버전에서 저장됐어요 — 지금은 저장되지 않아요            │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

| 요소 | ID | 크기 | 아이콘 · 키 | 상태 | 출력 |
|---|---|---|---|---|---|
| 이어하기 | `menu_continue` | 544×104 | ▶ `core.ui.menu.continue` | 저장이 있을 때만. 없으면 같은 자리에 「✦ 시작하기」 `core.ui.menu.start` | `GameManager.continue_game()`(제안) → 마지막 장소(UX-R03) |
| 월드맵 | `menu_world_map` | 544×80 | 🗺 `core.ui.menu.world_map` | 저장이 없으면 숨김 | `route_requested(WORLD_MAP)` |
| 설정 | `menu_settings` | 544×80 | ⚙ `core.ui.menu.settings` | 항상 | `UIManager.push(settings)` |
| 보호자 공간 | `menu_parent` | 544×80 | 👪 `core.ui.menu.parent` | 항상 | `UIManager.push(parent_corner)`(입장 시 2초 꾹 누르기, WF-11) |
| 끝내기 | `menu_quit` | 544×80 | ✕ `core.ui.menu.quit` | 항상 | 확인 대화 상자 "끝낼까? 기록은 저장돼 있어" → 저장 후 종료 |
| 디버그 빌드 전용 | `TestScene` · `ExploreTest` | 544×80 | `core.ui.test_scene.title`「시험 장소」 · `core.ui.menu.explore_test`「탐험 시험」(en "Explore Test") | **디버그 빌드에서만**(`PlatformPort.is_debug_build()`) 주 행동 아래에 보인다 — 릴리스 메뉴에는 없음(시험 `test_explore_hub_shell.gd`). v0.4.2(P1 시험 장소 + P2-D 탐험 시험 — 정본에 없던 단추 두 개를 적음) | 둘 다 T13 `GameManager.open_test_scene(<씬>)` — 시험 장소 = `presentation/app/debug/test_scene.tscn`(P1 「기본 씬 전환」 LK-T01), 탐험 시험 = 시험 허브 `presentation/explore/test_hub/test_hub.tscn`(P2 사용자 점검 MAN-P2-02·03) |
| 버전·알림 | — | 22 px | `core.ui.menu.version`, `core.ui.notice.read_only` · `core.parent.save_conflict` · `core.ui.notice.save_unavailable` | 저장 상태 알림 줄 — **원인별 한 줄**(v0.4.1, Queen F-20 — `MainMenuScreen.save_state_notice_key`): 충돌(SM-8 — 진행은 충돌 사본에) → 저장 파일을 열 수 없음(SM-11) → 새 버전 저장(M-5) 순서로 하나. 충돌도 읽기 전용이므로 충돌을 먼저 본다 | — |

- **"처음부터 새로 하기"는 메인 메뉴에 없다** — 진행 초기화는 보호자 공간의 위험 구역에만(§10, 아이가 실수로 별·꾸미기를 잃지 않게).
- 키보드: ↑↓ 이동, Enter 실행, Esc = 끝내기 대화 상자. 첫 포커스 = 이어하기.
- Compact(1280×720): 로고 480×160 왼쪽 위, 메뉴 묶음 `(800,200) 448×` 버튼 높이 80/64.

**어린이 관점**: 큰 초록 버튼 하나만 누르면 어제 하던 곳으로 간다.

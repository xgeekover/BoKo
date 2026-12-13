# Phase 6 메모 — P6-LG 배움 노트 (단계 1b) (작업자 메모, 정본 아님)

> 지시: Queen → P6-LG(2026-12-13). 지시문 = `PHASE6_STEP1_BRIEF.md` 3.8절 · 5절(공통 규칙 = 같은 문서 2절 · `PHASE4_STEP2_BRIEF.md` 2·3절 · `PHASE1_WAVE1_BRIEF.md` 2~5절).
> 읽은 것: `PHASE6_NOTES_S.md`(3절 로케일 예약 — LG = `guide.json`·`learn.json`(`core.learn.*`) · N-S-06·07) · `PHASE6_NOTES_AX.md`(🔊 · 고대비 · N-AX-12) ·
> `PHASE6_NOTES_ED.md` · `PHASE6_NOTES_AR.md`(NewBlockArt) · UI_UX_SPEC v0.4.17 2.1절 「P6 새 화면」 · 4절 · WF-13 · WF-10 · GAME_DESIGN 7.2절 ④ · F10 ·
> CODING_ENGINE 블록 목록(= `BlockRegistry` 그대로 읽음) · DATA_MODEL 12.3절(`ui_state` — 읽기만).
> 기준 커밋 `7c5b5aa`(처음 `merge-base --is-ancestor` 거짓 → `git merge --ff-only main` 성공 후 참). 임시 파일 = `build/scratch/LG/`(git 무시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | ff 병합 `d0596e4 → 7c5b5aa` · `--import` 종료 0 |
| A. 문구(`guide.json` · `learn.json` ko·en) | 완료 | 글자 수 범주 실측 — 4절 |
| B. 화면(`learning_guide/` 모델 · 화면 · 씬) | 완료 | `check_scripts` 오류 0 · `check_layers` 0 · i18n 0 · 글꼴 글자 0 |
| C. 일시정지 「📖 배움 노트」 | 완료 | 화면 표에 있을 때만 보임(N-LG-02) |
| D. 시험 | 진행 중 | |
| E. 최종 CI | 대기 | |

## 2. 만든 것 · 고친 것

| 파일 | 무엇 |
|---|---|
| `presentation/menus/learning_guide/learning_guide_model.gd` (새) | `LearningGuideModel` — 탭 내용 계산(읽기 전용). 블록 = `BlockRegistry` + `ui_state.seen_blocks` · 배운 것 = `WorldRegistry` 학습 목표 + `ProgressionService.learning_progress` · 이야기 = 월드 컷신 id + `first_entered_at`·완료 · 도장 = `process_stamps` · 분류 = `core/data/learning/categories.json` · 튜토리얼 = `stage.tutorial_steps()` + `seen_tips`. 저장 쓰기 없음 |
| `presentation/menus/learning_guide/learning_guide_screen.gd` · `.tscn` (새) | 화면(WF-13) — 머리줄 ← 📖 · 탭 5(HFlow) · `Page_<tab>` · 블록 상세(1.5배 실물 블록 · desc · help · 예시 · NewBlockArt · 개념 · 🔊) · 배운 것 ✔/○ · 일지(이야기 · 도장) · 어른 설명 · 튜토리얼 다시 보기 카드 |
| `presentation/menus/pause/pause_menu.gd` | 「📖 배움 노트」 단추(설정 앞) — `ui.push(&"learning_guide", {tab: &"blocks", stage_id})`. 화면 표에 있을 때만. 닫히면 그 단추로 초점 |
| `localization/{ko,en}/guide.json` (새) | `core.ui.guide.*` · `core.ui.status.guide_*` · `core.ui.status.stamp_*` · `core.parent.guide.*` |
| `localization/{ko,en}/learn.json` (새) | `core.learn.<6 분류>.title·kid·parent·question` |

`core/data/learning/**`는 바꾸지 않았다(기존 `categories.json`을 읽기만 — 새 데이터 형식 없음).

## 3. 벗어남 · 결정 (N-LG)

| ID | 무엇 | 왜 |
|---|---|---|
| N-LG-01 | WF-13 키 `core.ui.guide.unseen_count` → `core.ui.status.guide_unseen` · `core.ui.guide.story_in_hub` → `core.ui.status.guide_story_in_hub` | `core.ui.guide.*`는 `text_limits.json` 버튼 범주(6/14)라 문장이 UX-A07에 걸린다(규칙 = D 소유 — N-AX-12와 같은 처리). 탭 이름도 버튼 상한 안으로 줄임(「어른을 위한 설명」 → 「어른 설명」 · 「튜토리얼 다시 보기」 → 「튜토리얼」) |
| N-LG-02 | 일시정지 📖은 **화면 표(`UIManager.SCREENS`)에 `learning_guide`가 있을 때만** 보인다 | UI_UX_SPEC 4절 "화면이 생길 때까지 … 누르면 아무 일 없는 버튼을 두지 않는다" · D-061 목적지 규칙. 등록은 I0(6절 CR-LG-1) — 등록 전에는 시험이 기록용 UIManager(`has_screen` 참)로 단추·요청을 확인 |
| N-LG-03 | 이야기 다시 보기 단추 = GameManager 전이표가 **지금** 허용할 때만 켬. 못 볼 때 안내 = 전이표가 HUB를 허용하면 "섬에서 볼 수 있어"(WF-13), 아니면 "월드맵에서 볼 수 있어" | 지금 `replay_world_intro`·`replay_world_complete` = WORLD_MAP만 · 일시정지 중 불가 → 허브 일시정지·퍼즐에서 연 노트에서는 늘 거부된다. 거부될 요청을 누르게 하지 않고, 안내 글이 사실과 맞게. 전이표가 바뀌면(CR-LG-3) 글도 따라 바뀐다 |
| N-LG-04 | 학습 목표 ✔ = 그 목표를 가진 스테이지를 **모두** 끝냄(`learning_progress` completed ≥ total > 0) · ○ = 아직. 숫자·퍼센트 없음 | PROG-022 "달성 여부" · SCN-05 "다 끝내면 completed = total". 아이 글 「해냈어 / 아직」 + 아이콘(✔ = `check.svg` · ○ = 테마 글자색 고리 — 색만으로 구분하지 않음) |
| N-LG-05 | "만나 본 생각"(배운 것 · 어른 설명의 만남 표시) = 본 블록의 `concepts` ∪ 끝낸 스테이지가 하나라도 있는 학습 목표의 `category` | 정본에 만남 기준이 없다. 둘 다 저장·데이터에서 계산 |
| N-LG-06 | 예시 프로그램 = 데이터로 만든 정적 그림: 칸 있는 블록 → 문장 칸마다 **본** 단순 명령 하나 · 식 칸 = **본** 감지·수 블록 · 식 블록 → 그 식을 받는 **본** 문장 블록 안. 단순 명령(칸 없음)은 예시 칸을 숨김 | 새 데이터 파일(형식)을 만들지 않기 위해(Core 형식 16개 고정 — CoreInfo 시험). 못 본 블록은 예시에도 쓰지 않음(WF-13 기대감) |
| N-LG-07 | "보코 그림 3컷" = AR의 `NewBlockArt` 한 장(반복 동작 · 움직임 줄이기 = 멈춘 한 장) | 3컷을 따로 그리는 공개 API가 없다(`NewBlockArt` 위상은 내부). 같은 그림을 새 블록 카드와 공유 |
| N-LG-08 | 튜토리얼 다시 보기 = 노트 안 카드에서 단계 글(`text_key`)을 이전/다음으로 넘김. 열림 = `seen_tips`에 `tutorial:<id>` 있음 또는 그 스테이지 완료. 잠긴 것 = 🔒 비활성(글 안 보임) | 실제 퍼즐 위 코치 마크 재생은 퍼즐 화면(ED) 몫 — 강제 재생 진입점이 없다(CR-LG-5). 저장은 건드리지 않음(`seen_tips` 그대로 — 시험) |
| N-LG-09 | 글만 있는 쪽(배운 것 · 일지 · 어른 설명 · 블록 상세)은 넘기는 영역이 초점을 받아 ↑↓·PageUp/Down으로 넘긴다(`KeyScroll`) | 누를 것이 없는 긴 쪽도 키보드로 끝까지 읽게. 끝에 닿으면 보통 초점 이동 |

## 4. 실행 기록

(채우는 중)

## 5. Mock · 대역

(채우는 중)

## 6. 변경 요청 (무엇 · 왜 · 제안)

(채우는 중)

## 7. Queen 결정 요청

(채우는 중)

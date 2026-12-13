# WF-14 공용 오버레이 — 로딩 · 토스트 · 확인 대화 상자(꾹 누르기) · 알림 · 쉬어 가기 · 시작 오류

| 오버레이 | 씬(제안) | REQ |
|---|---|---|
| `loading` | `presentation/ui/overlays/loading_overlay.tscn` | REQ-PERF-013·014, UX-R15 |
| `toast` | `presentation/ui/overlays/toast.tscn` | REQ-PROG-010(업적 알림), ARCHITECTURE §4.4 `toast_requested` |
| `confirm` | `presentation/ui/overlays/confirm_dialog.tscn` + 위젯 `presentation/ui/widgets/hold_button.gd` | REQ-UI-811 |
| `notice` | `presentation/ui/overlays/notice_dialog.tscn` | REQ-SAVE-902(손상 복구 안내), DATA_MODEL §12.5 M-5(읽기 전용) |
| `break_reminder` | `presentation/ui/overlays/break_reminder.tscn` | REQ-SAFE-803(Could) |
| `boot_error` | `presentation/menus/boot/boot_error_screen.tscn` | ARCHITECTURE §8 |

## 1. 로딩·전환

```text
일반 화면 전환 = 구름 와이프(구름이 왼쪽→오른쪽으로 덮음 300 ms → 로딩 → 걷힘 300 ms). **허브↔퍼즐 모드 전환 = "타일 넘김"**(화면이 발판 타일 격자로 나뉘어 차례로 뒤집힘, 0.8 s — GAME_DESIGN §4.3). 움직임 줄이기 = 둘 다 페이드 300 ms.
1 s 넘으면 가운데에: 🤖 달리는 보코(64×64 반복) + 진행 막대 640×16 + 팁 카드 "한 단계 버튼으로 보코를 천천히 볼 수 있어!"
```
팁 키 `core.ui.tip.<n>`(≤ 30자). 로딩 세대 번호로 늦은 결과는 버린다(ARCHITECTURE §6.2). 5 s 넘게 끝나지 않으면 막대 아래 "조금만 기다려 줘…", 30 s 넘으면 오류 처리(월드맵 복귀 + 토스트).

## 2. 토스트

위 가운데 `(640,104) 640×80`, 2.5 s, 큐(동시 1개). 아이콘 48 + 글 24(ko ≤ 24자 · en ≤ 52자, **≤ 2줄** — 80 px = 24 px × 줄 높이 1.45 두 줄, UI_UX_SPEC §1.3 v0.4.1). 종류: 업적(🏅 + 이름) · 되돌리기 안내(↶ 버튼 포함, 5 s) · 저장 실패(⚠ "저장이 잘 안 됐어요. 어른께 알려 주세요." — 24자, 보호자용, 10 s, 닫기 ✕) · 언어 바꿈(↶ 되돌리기 5 s).

## 3. 확인 대화 상자 · 꾹 누르기

```text
┌──────────────── 720×400 ────────────────┐
│  🧹  블록을 모두 뺄까?                       │ 제목 32 px
│  되돌리기로 다시 가져올 수 있어.                │ 본문 ≤ 2문장
│                                          │
│  [ 그대로 두기 ] (기본 포커스)  [ 모두 빼기 ]   │ 각 280×88
└──────────────────────────────────────────┘
```
- **기본 포커스는 언제나 안전한 쪽**(취소). Enter를 눌러도 위험 동작이 실행되지 않는다.
- 되돌릴 수 없는 동작(진행 처음부터)은 **위험 구역의 단추가 꾹 누르기 버튼**: 3 s 동안 누르고 있어야 다음으로, 테두리 원이 채워지고 손을 떼면 0으로 돌아감 → **그다음** 이 확인 대화 상자(기본 포커스 = 취소)가 뜬다. 차례 = 꾹 → 확인(v0.4.18 — Queen D-115 Q-PC-2, P6-PC CR-PC-6 · WF-11 §2 · UI_UX_SPEC §10.2와 같음 — 상자 안에 꾹 단추를 두지 않는다). 키보드는 포커스가 있을 때 Space·Enter를 3 s 누르기. 진행 원은 움직임 줄이기에서도 그린다(누르는 동안의 진행 표시).
- 키: `core.dialog.<id>.title|body|confirm|cancel`.

## 4. 알림 `notice`

| 경우 | 문구(해요체, 보호자용) | 버튼 | 키(`SaveLoadResult.notice_key`) |
|---|---|---|---|
| 저장 파일이 손상돼 백업으로 복구(`.tmp`·`.bak`에서 되살림) | "지난 기록 일부를 백업에서 되살렸어요." | [확인] | `core.ui.notice.recovered_backup` |
| 저장·백업 모두 손상 → 새로 시작(읽지 못한 파일은 보관) | "기록을 읽지 못해 새로 시작해요. 이전 파일은 따로 보관했어요(보호자 공간에서 위치 확인)." | [확인] | `core.ui.notice.created_after_corrupt` |
| 더 새 버전이 쓴 저장(M-5) | "이 기록은 새 버전에서 저장됐어요. 게임을 업데이트해 주세요. 지금은 저장되지 않아요." | [확인] | `core.ui.notice.read_only` |
| 저장 파일을 열 수 없음(권한·백신 — 손상 아님, 이번 실행은 저장하지 않음 — ARCHITECTURE §5.14.7 SM-11, v0.4.1) | "기록 파일을 열 수 없어 이번에는 저장하지 않아요. 원래 기록은 그대로 있어요." | [확인] | `core.ui.notice.save_unavailable`(카탈로그 `localization/<locale>/save.json`) |

- **표시 경로(D-044 D44-1)**: 불러오기 안내는 `SaveLoadResult.notice_key` **하나로만** 온다(부팅 중에는 화면이 없어 토스트가 사라지므로 SaveManager는 이 안내로 `toast_requested`를 보내지 않는다). 메인 메뉴가 처음 열린 뒤 셸이 그 키를 이 대화 상자로 **1회** 보인다. 실행 중 저장 실패 토스트(§2)는 그대로 `save_failed` → `toast_requested`.
- `.json`이 **없고** `.tmp`만 정상(쓰기 마지막 단계에서 끊김 — 잃은 것 없음)이면 안내하지 않는다(ARCHITECTURE §5.14.7 SaveLoadResult).

아이에게 보이는 화면이지만 문구는 보호자를 향한다 — 오류 코드·파일 경로·영어 기술 용어 없음.

## 5. 쉬어 가기 (SAFE-803, Could — 보호자가 켰을 때만)

가운데 카드 800×480: 🌙 보코가 기지개 + "잠깐 쉬어 갈까? 눈을 감고 다섯까지 세어 봐!" + [계속하기]. 강제로 끝내지 않는다. 퍼즐 실행 중이면 끝날 때까지 미룬다. 다른 모달(보상·대화·컷신)·전환 중에도 닫힐 때까지 미룬다. 간격에 닿았을 때 메인 메뉴처럼 시간을 재지 않는 곳에 있으면 **다시 놀 때** 곧바로 한 번(v0.4.18 — Queen D-115 Q-PC-3, P6-PC N-PC-07).

## 6. 시작 오류 `boot_error`

코어 데이터(blocks.json 등)를 읽지 못했을 때(= Core 버그, ARCHITECTURE §6.1):
"앗, 게임을 시작하지 못했어요. 어른에게 알려 주세요." + 😵‍💫 대신 **조는 보코**(무섭지 않게) + [다시 해 보기] [끝내기] + 작은 글 "기록 파일: user://logs/boko.log"(보호자용, 링크 아님).

**어린이 관점**: 문제가 생겨도 무서운 경고창·빨간 글·영어 오류가 나오지 않고, 보코가 "어른에게 말해 줘"라고 알려 준다.

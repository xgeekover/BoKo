# BoKo 기준 기기 측정 세션 지시서 (v0.8, Phase 7 — 개인 정보 검사 낱말 단위)

> **사용자가 그 PC의 Claude Code 세션에 붙일 첫 문장**(저장소를 clone한 폴더에서 세션을 연 뒤 그대로 붙인다):
>
> `이 저장소의 docs/release/perf/RD_SESSION_GUIDE.md를 읽고 그대로 따라 해 줘`
>
> **clone은 사람이 이렇게 한다(v0.7 — Windows 경로 길이 260자 제한)**: 저장소 안 경로가 최대 약 250자라 `C:\Users\…` 아래에 그냥 clone하면
> 일부 파일을 만들지 못해 checkout이 실패한다(색인 `.git\index`가 생기지 않고 `git status`가 모든 파일을 삭제 · 추적 안 됨으로 보임).
> 짧은 폴더에 긴 경로를 켜고 clone한다:
>
> `git clone -c core.longpaths=true https://github.com/xgeekover/BoKo.git C:\bk` → `cd C:\bk` → `claude`

| 항목 | 내용 |
|---|---|
| 목적 | 사용자의 저사양 PC(기준 기기 RD-LOW — 사용자 결정 D-128)에서 BoKo 벤치 빌드로 Phase 7 측정을 돌리고, 결과를 **측정 전용 가지**에 올리는 일을 그 PC의 Claude Code 세션이 이 글만 보고 따라 하게 한다 |
| 범위 | 준비 · 기기 기록 · 측정 계획 넷(`smoke` · `p7` · `soak` · `compat`) · 선택 스크린샷 · 묶음 · 회수(push). **판정은 하지 않는다**(맥 쪽 도구와 사람이 한다) |
| 상태 | **v0.8**(Queen, 2026-12-20 — 9절 개인 정보 검사: 사용자 · 컴퓨터 이름을 낱말로만 찾음 · 클라우드 폴더 전달 허용. 1차 회차 끝남 — 2차 회차 zip은 단계 3 끝에 채움 → 2차 회차 · `soak` · `compat`은 **D-149/D-154로 하지 않음**(2026-12-21 P7-P 표시 — 영향: 2차 zip 칸은 비어 있고 저사양 값은 1차 기준선뿐. 지시 내용은 다음 저사양 측정 때 쓰려고 그대로 둔다)) · v0.7(Queen, 2026-12-20 — Windows clone 경로 길이 규칙: 맨 위 clone 방법 · 2-1 확인. 1차 회차 zip · 내용은 v0.6 그대로) · v0.6(Queen, 2026-12-19 — 단계 1.5: 2절 1차 회차 zip 이름 · 크기 · SHA-256 · 커밋을 채웠다 → **1차 회차 세션을 시작할 수 있다**. 공식 macOS 릴리스 템플릿 같은 커밋 빌드에서 `userdir=BoKo_bench` 확인(경로 앞부분 `~`로 적힘 — 사용자 이름 없음) · Windows 실행 파일에 ANGLE이 정적으로 들어 있음(`compat` 계획 가능, 별도 DLL 없음)) · v0.5(P7-K, 2026-12-19 — v0.2 칸 채움 · v0.3 퍼즐 카드 닫힘 · v0.4 Queen D-134: `smoke` 8 · `p7` 140 · 사용자 폴더 두 겹 · `userdir=` · `card=` · v0.5 `soak` 인수 `-SoakS` · `-SoakPass`(P7-L 장면 연결)) — 런처 명령 줄 · 끝 요약 줄 `RD_RESULT` 형식 · 모델명 동의 인수 · 스크린샷 방법 · 결과 폴더 이름을 채웠다. ~~남은 빈칸 = 2절 표의 zip 크기 · SHA-256 · 커밋~~ → v0.6에서 1차 회차 채움(2차 회차 행은 단계 4). 런처(`run_bench.ps1`)는 Windows에서 아직 한 번도 돌지 않았다 — Linux 컨테이너의 PowerShell 7.4에서 가짜 실행 파일로 계획 · 이름 · 요약 줄만 확인했다(첫 실제 실행 = 1차 회차 `smoke`) |
| 관련 문서 | `docs/quality/PERFORMANCE_PLAN.md` §2.4(측정 계획) · §4.1 · §4.3(기기 등급 · 기록 규칙) · §7.3(결과 이름 · 회수), `docs/release/perf/WINDOWS_BENCH_HOWTO.md`(사람이 직접 할 때 — 옛 방식), `docs/phase-reports/PHASE7_PLAN.md`(단계 0 계약 목록 9), `docs/phase-reports/PHASE7_SURVEY_STRUCTURE.md`(B.3 · B.7 · B.8) |
| 관련 REQ | REQ-TEST-027 · REQ-PROC-171 · REQ-PROC-173 · REQ-PROC-174 · REQ-PERF-011 · REQ-PERF-016 · REQ-PERF-017 · REQ-PLAT-007 |

---

## 0. 세션에게 — 한 줄 규칙

- 너는 **측정 보조**다. 정해진 명령을 정해진 순서로 돌리고, 본 것을 그대로 적고, 결과를 한 번 올린다. 판정 · 수리 · 최적화를 하지 않는다.
- **오류가 나면 기록하고 멈춘다.** 고쳐서 다시 돌리지 않는다. 멈춘 까닭을 `session_notes.md`에 적고 사람에게 알린다.
- 사람이 해야 할 일(전원 · 절전 · 배율 바꾸기 · USB)은 사람에게 부탁하고, 했는지 확인받은 뒤 다음으로 간다.

## 1. 하지 말 일 (반드시 지킨다)

1. 측정 도구 · 게임 파일을 고치지 않는다 — 벤치 zip 안 파일, 저장소 파일, 런처 모두.
2. `main`(그리고 9절의 측정 전용 가지가 아닌 모든 가지)에 커밋 · push하지 않는다. push는 9절 검사를 통과한 측정 전용 가지에만 한다. `--force`를 쓰지 않는다.
3. 측정 계획이 도는 동안 도구 호출 · 웹 검색 · 큰 작업을 하지 않는다(부하 조건 MC-2 — 측정이 흔들린다). 끝 알림만 기다린다.
4. 아무것도 설치하지 않는다 — Godot 에디터 · 내보내기 템플릿 · 파이썬 · 패키지 · 드라이버. 이 일에는 필요 없다.
5. 품질 · 그래픽 드라이버 · 해상도 · 전원 · 절전 · 백신 설정을 계획 밖에서 바꾸지 않는다(필요하면 사람에게 부탁하고 기록).
6. 아이 저장 폴더를 건드리지 않는다 — Windows `%APPDATA%\BoKo\`(게임 저장이 여기 있다). 세션은 이 폴더의 파일을 지우거나 옮기거나 열어 고치지 않는다. 벤치는 두 겹으로 **진짜 `%APPDATA%\BoKo`를 쓰지 않는다**(Queen D-134 Q-K-1): ① 1차 — 벤치 빌드의 `override.cfg`가 사용자 폴더 이름을 `BoKo_bench`로 바꾼다(제품은 `BoKo`) ② 둘째 안전장치 — 런처(P7 계획)가 실행마다 게임 프로세스의 `APPDATA`를 `C:\BoKo_bench\bench_home\<결과 이름>\<home>`으로 돌린다(냉시작 = 새 폴더 `home_cold_r<n>`, 엔진 셰이더 캐시도 그 아래) — 계획이 끝나면 런처가 그 `bench_home` 폴더를 지운다. 그래픽 드라이버 캐시(`%LOCALAPPDATA%`)는 건드리지 않는다. 둘이 됐는지는 끝 요약 줄 `userdir=`(①) · `home=`(②)이 알려 준다(4절).
7. 판정(달성 · 미달)을 내리지 않는다. 등급도 **초안**만 적는다(3절).
8. 실패한 실행을 빼거나 결과 파일을 고쳐 쓰지 않는다. 실패도 결과다.
9. 자격 증명 · 토큰 · 비밀번호를 저장소 파일 · 결과 폴더 · 메모 · 명령 줄에 쓰지 않는다.
10. 컴퓨터 이름 · 사용자 이름 · 사용자 폴더 경로 · 메일 주소를 어디에도 적지 않는다. 모델명은 사용자가 동의할 때만(3절).

## 2. 준비 (약 15분)

| 순서 | 세션 | 사람 |
|---|---|---|
| 2-1 | 저장소 폴더가 깨끗한지 본다: `git status --porcelain` 출력이 비어 있고 가지가 `main`인지 · `git config core.longpaths`가 `true`인지 · 저장소 폴더 경로가 짧은지(예: `C:\bk` — 10자 안팎). 아니면 멈추고 사람에게 맨 위 clone 방법을 알린다(세션이 고치지 않는다) | 맨 위 방법으로 짧은 폴더에 clone한 뒤 그 폴더에서 세션을 연다 |
| 2-2 | 받은 zip의 SHA-256을 대조한다: `Get-FileHash -Algorithm SHA256 <zip 경로>` = 아래 표 값. 다르면 멈춘다 | USB로 zip을 준다 |
| 2-3 | `Unblock-File <zip 경로>` → `Expand-Archive <zip 경로> C:\BoKo_bench`(짧은 로컬 경로 — 공백 · 한글 · OneDrive 폴더 아님) | — |
| 2-4 | `C:\BoKo_bench\build_info.json`의 커밋이 아래 표 커밋과 같은지 본다 | — |
| 2-5 | — | 전원선 연결 · 다른 프로그램 닫기 · 화면 보호기 · 절전 · 알림 끄기 · Windows Update 일시 중지 |

| 회차 | zip 이름 | 크기 | SHA-256 | 커밋 · Core |
|---|---|---|---|---|
| 1차(기준선) | `BoKo_bench_windows_3f90687.zip` | 54,034,110 바이트 | `2014eabc4571906afc8662932e6ef8cd9a962d92925fb7ce785c51d5b05283c5` | `3f90687`(main — P7-T · P7-L · P7-K 병합 뒤 깨끗한 트리 · `build_info.json` `git_dirty: false`) · Core 0.3.2 + 도구 |
| 2차 | `BoKo_bench_windows_<커밋 7자리>.zip` | `[단계 4 — Queen]` | `[단계 4 — Queen]` | `[단계 4 — Queen]` · Core 0.3.3 — **D-149/D-154로 하지 않음**(칸 채우지 않음) |

- zip 이름 = `tools/development/build_windows_bench.sh --step all`이 만드는 이름(커밋 = 그 zip을 만든 깨끗한 `main` 커밋 앞 7자리). 풀면 `BoKo_bench\` 폴더 하나 — 2-3의 `C:\BoKo_bench`에 그 **안의 파일들**이 오도록 푼다(`C:\BoKo_bench\run_bench.ps1`이 있어야 한다. `C:\BoKo_bench\BoKo_bench\…`이면 한 단계 안쪽 폴더를 쓴다).
- 이 판의 zip인지: 폴더에 `run_bench_smoke.cmd`가 있어야 한다(옛 zip에는 없다 — 옛 런처는 결함이 있어 쓰지 않는다, `WINDOWS_BENCH_HOWTO.md` "개발자에게 — P7-K").

## 3. 기기 기록 (약 10분)

- 기기 사양은 런처가 모은다(`device.json` — 4절 `smoke` 결과 폴더에 생긴다). 세션은 그 값을 읽기만 한다.
- 사람에게 묻는다: 출시 연도(대략) · 화면 크기 · OS 배율(%) · 외장 화면 여부 · 노트북 여부 · **모델명을 기록해도 되는지**(예 / 아니요).
  - 아니요(또는 답 없음)면 모델명을 어디에도 적지 않는다. 예일 때만 런처의 동의 인수 **`-RecordModel`**을 4절 `smoke` 명령 끝에 붙인다(그때만 `device.json`에 `manufacturer` · `model`이 생기고 `model_recorded: true`. 붙이지 않으면 두 칸이 없고 `model_recorded: false`). 다른 계획에는 붙이지 않는다(기기 기록은 `smoke` 결과 하나로 충분).
  - OS 배율은 런처가 `device.json` `os_scale_percent`에 적는다(Windows가 로그인할 때 정한 값 — 그 뒤 배율을 바꿨으면 다를 수 있다. 사람이 말한 값을 `device_notes.md`에 함께 적는다).
- 등급은 **초안**만 적는다 — `docs/quality/PERFORMANCE_PLAN.md` 4.1절 RD-LOW 사양 범위(CPU · GPU · RAM · 출시 연도 · OS)와 항목마다 대조해 "범위 안 / 범위 밖(어느 항목)"만 쓴다. 등급을 정하는 것은 맥 쪽이다(범위 밖이면 "근사" — 같은 절).
- 첫 결과 폴더에 `device_notes.md`를 이 꼴로 둔다:

```text
# device_notes — RD-LOW-01
- 등급 초안: 범위 안 / 범위 밖(항목: …) — 초안, 맥 쪽이 정함
- 출시 연도(사람이 말한 값):
- 화면 크기 · 해상도 · 주사율:
- OS 배율(%):
- 외장 화면: 없음 / 있음
- 노트북: 예 / 아니요
- 모델명 기록 동의: 예 / 아니요   (아니요면 다음 줄을 비운다)
- 모델명:
- 측정자: 보호자 · 세션   (사람 이름을 쓰지 않는다)
```

## 4. 연기 시험 `smoke` (10~15분)

- 명령(세션 셸이 무엇이든 이 꼴 그대로 — Git Bash에서도 `powershell.exe`를 부른다):

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan smoke -DeviceId RD-LOW-01 -DeviceClass low
```

  - 모델명 동의가 "예"일 때만 끝에 ` -RecordModel`(3절).
  - 계획 목록만 먼저 보고 싶으면(아무것도 실행 · 생성하지 않음): 같은 명령 끝에 ` -DryRun` — 8줄과 `[run_bench] result name = …`, `plan.json` 내용이 나온다.
- 8번 실행(BENCH-00 빈 장면 · 01 퍼즐(새 블록 카드가 열린 화면 · 이어서 카드를 닫은 화면 — D-134 Q-K-5) · 02 섬(robo_factory) · 03 섬 지도 · 04 메인 메뉴 · 05 섬 오가기 한 바퀴 · 08 부팅), 실행마다 시작 전 조건 확인(약 10 s, 바쁘면 최대 5분) + 10 s 쉼. 맥 리허설 실측은 `docs/phase-reports/PHASE7_NOTES_K.md`.
- 사람은 화면이 나오는지 눈으로 본다.
- 끝나면 런처가 마지막 줄에 **끝 요약 줄** 하나를 낸다(같은 줄이 결과 폴더 `rd_result.txt`에도). 세션은 이 줄만 읽고 `session_notes.md`에 그대로 옮긴다(결과 JSON을 열어 값을 옮기지 않는다):

```text
RD_RESULT: plan=smoke name=<결과 이름> runs=8 completed=8 failed=0 skipped=0 timeout=0 missing=0 load_failed=0 driver=opengl3 gpu_timer=yes|no rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo_bench card=ok zip=<결과 이름>.zip check=ok
```

| 칸 | 뜻 |
|---|---|
| `runs` · `completed` · `failed` · `skipped` · `timeout` · `missing` | 계획한 실행 수 · 끝까지 잰 수 · 실패(시간 초과 포함) · 건너뜀(BoKo/Godot이 켜져 있음 — MC-1) · 시간 초과 · 결과가 없는 계획 줄 |
| `load_failed` | 측정 직전 컴퓨터가 바빴던 실행 수(MC-2 — 기록일 뿐 멈춤 조건 아님) |
| `driver` | 실제로 쓴 그래픽 경로(쉼표로 여러 개). 기본 = `opengl3` |
| `gpu_timer` | GPU 시간 측정이 되는지(`yes` · `no` · `mixed` · `none`) — 기록만 |
| `rss` | 메모리 표본 칸 — `ok` 또는 `empty:<빈 실행 수>` |
| `footprint` | 프로세스가 혼자 쥔 메모리 칸(`rss.csv` `footprint_kib` — Windows Private Bytes, PERFORMANCE_PLAN v0.6.1 · Queen D-131: 누수 판정 PT-05에 쓴다) — `ok` 또는 `empty:<빈 실행 수>` |
| `drawn` | 측정 창 동안 화면이 실제로 그려졌는지 — `ok` 또는 `short:<n>`(화면 잠김 · 가려짐) |
| `errors` | 게임 출력의 `ERROR` 줄 수(기록만) |
| `home` | 측정용 사용자 폴더 격리(1-6 ②) — `isolated`(정상) · `shared` · `mixed` |
| `userdir` | 게임이 실제로 쓴 사용자 폴더 이름(1-6 ① — 실행기 끝 줄, 경로 없음). 정상 = `BoKo_bench`(아이 저장 `BoKo`와 다름) |
| `card` | 퍼즐 실행에서 새 블록 카드가 설정대로였는지 — `ok` · `wrong:<n>`(카드 닫힘 실행인데 측정 직전 카드가 떠 있었거나, 열림 실행인데 카드가 없던 수) · `none`(퍼즐 실행 없음). 결과 JSON `content_stats.card` · `card_open_at_ready` · `card_close`를 실행기가 끝 줄 `card=<요청>:<open\|shut>`로 옮긴 것 |
| `zip` | 런처가 만든 묶음 파일 이름(폴더 이름 + `.zip` — 경로 없음) |
| `check` | `ok` 또는 문제 까닭(쉼표): `failed` · `skipped` · `missing` · `driver`(compat 밖에서 opengl3이 아님) · `rss` · `footprint` · `drawn` · `home` · `userdir` · `card` |

- **멈춤 조건**(하나라도 맞으면 기록하고 멈춘 뒤, 이 결과만 8~9절로 올린다) — 끝 요약 줄의 `check`가 `ok`가 아니면 멈춘다. 그 뜻:
  - 화면이 안 나오거나 실행이 실패한다 → `failed` · `missing` · `drawn`(사람이 본 화면도 `session_notes.md`에).
  - 결과의 그래픽 드라이버가 기본 경로(opengl3)가 아니다(호환 경로로 떨어졌다) → `driver`.
  - 메모리(RSS) 칸이 비어 있다 → `rss`.
  - footprint 칸이 비어 있다(누수 판정에 쓸 값이 없음) → `footprint`.
  - 측정용 사용자 폴더가 격리되지 않았다(게임이 `APPDATA`를 따르지 않음 — 냉시작이 새 폴더가 아니어서 측정이 무효. 아이 저장은 ①로 따로라 안전) → `home`.
  - 게임 사용자 폴더 이름이 `BoKo_bench`가 아니다(벤치 빌드 `override.cfg`가 안 먹음 — 아이 저장 폴더를 쓸 수 있는 빌드) → `userdir`.
  - **카드 닫힘 실행이 카드를 실제로 닫지 못했다**(`content_stats.card*` — 퍼즐 카드가 설정과 다름, D-134 Q-K-5) → `card`. 카드를 닫는 단추가 안 먹어 측정이 끝나지 못하면 `failed`로도 나온다.
  - BoKo · Godot이 켜져 있어 건너뛰었다 → `skipped`(사람에게 닫아 달라고 하고, 다시 돌리지 말고 멈춘다).

## 5. 본 측정 `p7` (약 3~4 h — 추정)

- 사람: 측정 중 컴퓨터를 쓰지 않는다. 전원선 연결.
- 명령: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan p7 -DeviceId RD-LOW-01 -DeviceClass low`
- 140번 실행(반복 r = 1~5마다 설정을 번갈아): ① 퍼즐 · 섬 · 섬 지도 · 메뉴 실사용 5 + 여유 3 ② 퍼즐 · 섬 3D 배율 1.0 · 0.5 여유 3 ③ 퍼즐 · 섬 `medium` 여유 3 ④ 퍼즐 배치 A · B × `low` · `medium` 5 ⑤ 네 섬 오가기 5 ⑥ 부팅 냉 5 · 온 5 ⑦ P6 화면(모달 · 보코 상태) 1280×720 창 3 ⑧ 퍼즐 · 섬 1280×720 창 3. 창은 기본 전체 화면(기기 기본 해상도).
- **① ④의 퍼즐 줄은 두 번씩**(Queen 결정 P7-O1 Q-O1-1 · D-134 Q-K-4 — 112 + 28 = 140): ① 퍼즐(PT-04) · ④ 퍼즐 배치 A · B(PT-AB) 실행마다 "새 블록 카드가 열린 화면"(옛 값과 같은 꼴) 바로 뒤에 "카드를 닫은 화면"(런처가 측정 전에 카드의 「알았어!」를 누름 — 실행 이름 `…puzzleA_run_closed…`)을 잰다. ② ③ ⑧의 퍼즐은 열린 화면만. PT-04 퍼즐 판정은 둘 중 나쁜 값(D-134). 사람은 할 일이 없다 — 퍼즐 화면에 큰 카드가 떴다가 저절로 닫히는 것이 정상이다. 카드 닫힘 28번 = 추정 약 30분 더.
- 세션은 명령을 **배경 실행**(끝나면 알림이 오는 방식)으로 띄운 뒤 **끝 알림이 올 때까지 도구를 부르지 않는다**(중간 출력 파일을 들여다보지 않는다). 끝나면 4절처럼 끝 요약 줄만 읽는다(멈춤 조건도 같다 — 단 `load_failed`는 기록만).
- 세션 도구가 몇 시간짜리 명령을 배경으로 띄울 수 없거나 시간 제한에 걸리면: 사람이 `C:\BoKo_bench\run_bench_p7.cmd`를 두 번 클릭해 직접 띄우고(같은 명령), 세션은 끝난 뒤 결과 폴더의 `rd_result.txt`를 읽고 8절부터 한다. 이것은 첫 `smoke`에서 정한다 — `smoke`를 배경 실행으로 띄워 끝 알림이 왔으면 `p7`도 같게(RS-2).
- 중간에 멈추면 이어 돌리지 않는다 — 다음에 처음부터 다시(같은 날이면 결과 이름 끝에 `-2`). 멈춘 결과도 8 · 9절로 올린다(실패도 결과다).

## 6. 장시간 `soak` (2 h 10분 — 2차 회차만 · 2차 회차는 D-149/D-154로 하지 않음 — Windows PT-05 미측정)

- 사람이 먼저: 절전 · 화면 보호기 · 화면 잠금 끄기, Windows Update 일시 중지, 전원선 연결. 밤에 돌려도 된다.
- 명령: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan soak -DeviceId RD-LOW-01 -DeviceClass low` (사람이 직접이면 `run_bench_soak.cmd`). 5절처럼 끝 알림만 기다린다.
- BENCH-06 1번(2시간 — 실행기 인수 `--soak-s=7200`, 장면이 2시간이 지나도 20바퀴까지 돈다 · 런처 시간 제한 = 7200 + 600 s = 2시간 10분). 길이를 바꾸지 않는다(`-SoakS` · `-SoakLaps`는 시험용). 장면 = P7-L `bench_soak.tscn`(인수 꼴 `docs/phase-reports/PHASE7_NOTES_L.md` 0절) — 2차 회차 zip에서 처음 쓴다.
- 44스테이지 메모리 패스(PT-02 — soak 바퀴와 다른 실행 1번, 최대 약 70분): Queen이 부탁한 때만 `-Plan soak -SoakPass stages`(실행 이름 조각 `soak_stages`, 실행기 인수 `--soak-pass=stages`, 시간 제한 4200 s). 결과 이름은 `soak`와 같은 꼴이라 같은 날이면 끝에 `-2`가 붙는다.

## 7. 선택 — 호환 `compat`(20분) · OS 배율 스크린샷(30분)

- `compat`: 명령 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan compat -DeviceId RD-LOW-01 -DeviceClass low`(14번 — 호환 경로 `opengl3_angle`과 기본 `opengl3`을 번갈아). 하지 않아도 된다. 이 계획만은 끝 요약 줄 `driver=opengl3_angle,opengl3`가 정상이다(`check`에 `driver`가 붙지 않는다).
- OS 배율 125 % · 150 % 스크린샷(Queen D-127 Q-PA7-7): 사람이 Windows 배율을 바꾸고(설정 → 디스플레이 → 배율), 가능하면 로그아웃했다가 다시 로그인한다(그래야 `device.json` 배율 칸도 맞다). 그다음 세션이 `smoke`를 스크린샷 인수와 함께 돈다:
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan smoke -DeviceId RD-LOW-01 -DeviceClass low -Screenshots`
  - 실행마다 측정이 끝날 때 **게임이 자기 화면만** `screen.png`로 저장한다(실행 폴더 안 — 게임 창 그림의 절반 크기, 바탕 화면 · 작업 표시줄 · 다른 창은 찍히지 않는다). 세션은 화면 캡처 도구를 쓰지 않는다.
  - 결과는 같은 날 두 번째 · 세 번째 `smoke`라 이름 끝이 `-2` · `-3`이다. `session_notes.md`에 어느 것이 125 % · 150 %인지 적는다.
  - 끝나면 사람이 원래 배율로 되돌린다.
  - **바탕 화면 캡처**(작업 표시줄 · 다른 창 · 계정 이름이 보이는 그림)는 결과에 넣지 않는다.
  - 하지 않으면 그 칸은 맥 쪽에서 "판정 불가"로 남는다 — 괜찮다.

## 8. 묶음 (계획마다)

- **결과 이름**(`docs/quality/PERFORMANCE_PLAN.md` 7.3절): `<YYYY-MM-DD>_RD-LOW-01_P7_<plan>_<commit7>`
  - 날짜 = 그 계획을 시작한 날, `plan` = `smoke` · `p7` · `soak` · `compat`, `commit7` = `build_info.json` 커밋 앞 7자리.
  - 같은 날 같은 계획을 다시 돌리면 끝에 `-2`, `-3`.
- 결과 폴더 = **런처가 이 이름으로 직접 만든다**: `C:\BoKo_bench\results\<결과 이름>\`(안: `plan.json` · `summary.txt` · `rd_result.txt` · `runs\<시각>\`(`device.json` · `build_info.json` · 실행마다 폴더)) + 묶음 `C:\BoKo_bench\results\<결과 이름>.zip`(끝 요약 줄 `zip=`). 세션이 그 폴더에 `session_notes.md`(+ 첫 결과에 `device_notes.md`)를 더한다 — zip은 노트를 넣기 전에 만들어졌으므로, 회수(9절)는 **폴더**를 복사한다.
- `session_notes.md`에는 단계별 시작 · 끝 시각, 멈춘 실행과 까닭, 사람이 본 화면 이상(깜박임 · 검은 화면 · 글자 깨짐)만 적는다. **측정값을 옮겨 적지 않는다**(측정값은 도구 출력만).
- SHA-256 목록은 만들지 않는다 — 맥에서 가지 내용으로 계산한다(11절 줄 끝 함정).

## 9. 결과 회수 — 측정 전용 가지에 push (사용자 결정 D-128)

결과 폴더 하나마다 가지 하나. 그 가지에는 **그 결과 폴더 하나만** 더한다(다른 파일 0).

1. 저장소 폴더가 깨끗한지 다시 본다(`git status --porcelain` = 빈 출력). 가지를 만든다:
   - `git fetch origin`
   - `git switch -c perf/rd-low-<YYYYMMDD>-<n> origin/main` — `<n>` = 그날 몇 번째 push인지(1부터).
2. 결과 폴더를 `docs\release\perf\incoming\<결과 이름>\`으로 복사한다(원본은 `C:\BoKo_bench` 쪽에 그대로 둔다).
3. **개인 정보 검사**(push 전 — 하나라도 걸리면 push하지 않고 멈춘다):

```powershell
$dir  = "docs\release\perf\incoming\<결과 이름>"
$pats = @(
  ('(?<![A-Za-z0-9_])' + [regex]::Escape($env:USERNAME) + '(?![A-Za-z0-9_])'),       # 낱말로만(v0.8) · 괄호 필수(쉼표가 + 보다 먼저 묶임)
  ('(?<![A-Za-z0-9_])' + [regex]::Escape($env:COMPUTERNAME) + '(?![A-Za-z0-9_])'),
  'C:[\\/]Users[\\/]',          # C:\Users\ 와 슬래시 꼴 둘 다
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
)
$hits = @(Get-ChildItem -Path $dir -Recurse -File | Select-String -Pattern $pats)
if ($hits.Count -gt 0) {
  $hits | Select-Object Path, LineNumber | Format-Table -AutoSize   # 줄 내용은 화면에 내지 않는다
  "PII_CHECK: FAIL hits=$($hits.Count)"
} else {
  "PII_CHECK: PASS"
}
```

   - `PII_CHECK: FAIL`이면: 복사한 폴더를 지우고(`Remove-Item -Recurse` — 원본은 그대로), `git switch main` → `git branch -D perf/rd-low-<YYYYMMDD>-<n>`. 결과 파일을 고쳐서 통과시키지 않는다. 사람에게 알리고, 결과는 USB로 맥에 넘긴다(옛 방식 — `docs/release/perf/WINDOWS_BENCH_HOWTO.md`).
   - 사용자 이름이 아주 짧아 엉뚱한 곳에 걸려 보여도 스스로 판단하지 않는다 — 똑같이 멈추고 사람에게 알린다.
   - (v0.8) 사용자 이름 · 컴퓨터 이름 패턴은 **낱말로만** 찾는다(앞뒤가 영문자 · 숫자 · `_`가 아닐 때). 1차 회차에서 짧은 사용자 이름이 월드 이름 `mystery_forest` 안 글자와 겹쳐 멈췄다(맥에서 확인: 걸린 줄은 모두 게임 글자 — D-147). 경로 조각(`\<이름>\`) · 따로 선 이름은 그대로 걸린다.
   - 결과를 USB 대신 사람이 고른 **본인 클라우드 폴더**(예: 구글 드라이브의 비공개 폴더)로 넘겨도 된다 — 결과 폴더를 고치지 않고 통째로(zip 하나) 올린다. 맥에서 Queen이 같은 검사를 다시 한다.
4. 커밋 — 신원은 반드시 아래 값(이 주소는 이미 공개 커밋에 있다). **다른 이름 · 메일을 쓰지 않는다**:

```powershell
git add -- "docs/release/perf/incoming/<결과 이름>"
git -c user.name=xgeekover -c user.email=94261459+xgeekover@users.noreply.github.com commit -m "perf: RD-LOW-01 P7 <plan> result <결과 이름>"
git show --stat --format="%an <%ae> | %cn <%ce>" HEAD    # 두 신원 모두 xgeekover noreply인지, 파일이 그 폴더 아래뿐인지
git diff --name-only origin/main...HEAD                    # 그 폴더 밖 파일 0
```

   - 신원이 다르거나 폴더 밖 파일이 있으면 push하지 않고 멈춘다.
5. push — `git push origin perf/rd-low-<YYYYMMDD>-<n>`. `main`에 push하지 않는다. 자격 증명은 그 PC의 git 로그인(사람이 미리 해 둔 것)을 쓴다 — 토큰을 파일 · 명령 줄에 쓰지 않는다. push가 안 되면 멈추고 USB로.
6. `git switch main` — 작업 트리를 깨끗한 `main`으로 되돌린다.
7. 사람에게 가지 이름과 결과 이름을 알린다. Queen이 맥에서 가지를 받아 검토한 뒤 `docs/release/perf/data/`로 옮긴다. **가지는 병합하지 않는다.**

## 10. 두 회차

| 회차 | zip | 차례 | 비고 |
|---|---|---|---|
| 1차 | Core 0.3.2 기준선 | 2 → 3 → 4 `smoke` → 5 `p7` → (선택 7) → 8 · 9 | 최적화 전 값 |
| 2차 | Core 0.3.3 | 2 → 4 `smoke` → 5 `p7` → 6 `soak` → (선택 7) → 8 · 9 | 1차와 같은 순서 · 같은 설정. 기기 기록(3절)은 바뀐 것만 — **D-149/D-154로 하지 않음** |

## 11. Windows 함정 (조사 `docs/phase-reports/PHASE7_SURVEY_STRUCTURE.md` B.8 요약)

| 함정 | 증상 | 대책 |
|---|---|---|
| 인터넷에서 받은 파일 표시 · SmartScreen | 스크립트 차단, "추가 정보 → 실행" | `Unblock-File`(2-3) |
| 실행 정책 | 스크립트 실행 거부 | `-ExecutionPolicy Bypass`로 띄운다(4절 꼴 · `.cmd`) |
| 세션 셸이 Git Bash | 인수 경로가 바뀜 · 한글 출력 깨짐 | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\…\run_bench.ps1"` · 경로는 백슬래시 절대 경로 |
| 스크립트 인코딩 | BOM이 없으면 한글 문자열이 깨진다 | 지금 BOM 있음 — 세션은 런처를 고치지 않는다 |
| 줄 끝 | 저장소 텍스트는 LF. 커밋 때 `.gitattributes`가 Windows CRLF를 LF로 바꾼다 | 결과 해시는 맥에서 계산(8절) |
| `python3` 없음 · 스토어 별칭 | 실행하면 스토어가 열린다 | 파이썬을 쓰지 않는다(표 · 판정은 맥) |
| 경로 공백 · 한글 · OneDrive 바탕 화면 | 동기화 · 잠금 · 긴 경로 | `C:\BoKo_bench` 같은 짧은 로컬 경로 |
| OpenGL 3.3 미만 · 오래된 인텔 드라이버 | 화면이 안 나오거나 호환 경로로 떨어짐 | `smoke`에서 드라이버 확인 → 멈추고 기록(4절) |
| `tasklist` 지역화 · 천 단위 쉼표 | 메모리 칸이 빔 | `smoke`에서 확인 → 멈추고 기록 |
| OS 배율 125 / 150 % | 창 크기 · 화면 배율 겹침 | 기록만(7절) |
| 전원 모드 · 배터리 · Windows Update · 백신 검사 | FPS 흔들림 · 부하 기다림 | 전원선 · 사람이 일시 중지 · 런처 조건 기록 |
| 화면 잠금 · 절전 · 화면 보호기 | 그린 프레임 부족 · `soak` 중단 | 사람이 미리 끈다(2-5 · 6절) |
| Claude Code 자체 | 세션 프로세스 메모리 · 대기 CPU가 측정을 흔든다 | 측정 중 도구 호출 0. 안 되면 사람이 `.cmd`로 돌리고 세션은 끝난 뒤 묶음만(5절) |

---

## 12. 미결정 · 변경 이력

### 12.1 미결정

| # | 내용 | 기본안 | 결정 |
|---|---|---|---|
| RS-1 | `[P7-K]` 칸 — zip 이름 · 크기 · SHA-256, 런처 명령 줄, 끝 요약 줄 형식, 모델명 동의 인수, 게임 창 스크린샷 방법, 결과 폴더 이름을 런처가 직접 만드는지 | **채움(v0.2)**: 명령 줄 · `RD_RESULT` · `-RecordModel` · `-Screenshots`(게임이 자기 화면만 저장) · 런처가 결과 이름으로 폴더 · zip을 만듦. **채움(v0.6 — 단계 1.5)**: 1차 회차 zip 크기 · SHA-256 · 커밋. **남음**: 2차 회차 행(단계 4) | P7-K(채움) · Queen(1.5) |
| RS-2 | 세션 도구가 몇 시간짜리 계획을 기다릴 수 있는가(5 · 6절) | 배경 실행 + 끝 알림을 기본으로, 안 되면 사람이 `.cmd`. 첫 `smoke`에서 정한다(맥에서는 정할 수 없다 — 그 PC의 세션 도구에 달림) | 1차 세션 `smoke` |
| RS-3 | 결과 폴더가 커서(실행마다 프레임 원자료) push가 무거우면 | 그대로 push. 맥 리허설 크기 = `PHASE7_NOTES_K.md` "결과 크기"(창 실행 기준 추정) — 줄인 사본은 맥에서(PERFORMANCE_PLAN 7.3절) | Queen |

### 12.2 변경 이력

| 날짜 | 판 | 내용 | 작성 |
|---|---|---|---|
| 2026-12-20 | 0.8 | 1차 세션(RD-LOW-01 · `smoke` 8/8 · `p7` 140/140)이 9-3 `PII_CHECK: FAIL`로 push 안 함 — 짧은 사용자 이름이 `mystery_forest` 안 글자와 겹침(맥 확인: 걸린 줄 모두 게임 글자 · 경로 · 메일 · 컴퓨터 이름 0). 사용자 · 컴퓨터 이름 패턴을 낱말 단위(앞뒤 `[A-Za-z0-9_]` 아님)로 바꿈 — 1차 결과에 대어 보니 짧은 이름 후보 모두 0줄. 클라우드 폴더 전달 허용(사람이 구글 드라이브로 넘김). Queen D-147 |
| 2026-12-20 | 0.7 | 1차 세션이 2-1에서 멈춤(색인 없음 · 7,570파일이 삭제 · 추적 안 됨) — 원인 = Windows 경로 260자 제한(저장소 안 최장 경로 246자 — P7-M 보관본 `docs/release/perf/data/2026-12-20_M4-DEV_P7/…`)으로 clone checkout 실패. 맨 위에 사람의 clone 방법(`-c core.longpaths=true` · 짧은 폴더 `C:\bk`) · 2-1에 `core.longpaths` · 짧은 경로 확인을 더함(Queen D-145) |
| 2026-12-19 | 0.6 | 단계 1.5: 2절 1차 회차 zip(`BoKo_bench_windows_3f90687.zip` · 54,034,110 바이트 · SHA-256 · 커밋 `3f90687` · Core 0.3.2 + 도구) 채움 → 1차 세션 시작 가능. 같은 커밋 공식 macOS 템플릿 빌드에서 `userdir=BoKo_bench` · 경로 `~` 시작 확인, Windows 실행 파일 ANGLE 정적 포함 확인 | Queen |
| 2026-12-19 | 0.5 | P7-L 병합 뒤 BENCH-06 연결: 6절 실행기 인수 `--soak-s=7200`(분 단위 `--soak-minutes` 폐기) · 44스테이지 메모리 패스 `-SoakPass stages`(부탁받은 때만) | P7-K |
| 2026-12-19 | 0.4 | Queen D-134: 1-6 사용자 폴더 두 겹(① 벤치 `override.cfg` `BoKo_bench` · ② `APPDATA` 돌리기) · 4절 `smoke` 8번(BENCH-01 카드 닫힘 1번) · 끝 요약 줄 `userdir=` · `card=` 칸과 멈춤 조건 · 5절 `p7` 140번(카드 닫힘은 ① ④만) · 약 3~4 h | P7-K |
| 2026-12-19 | 0.3 | 5절 `p7` 152번(퍼즐 카드 열림 · 닫힘 둘 다 — Queen 결정 P7-O1 Q-O1-1, BUG-0090) · 시간 약 3~4.5 h(추정) | P7-K |
| 2026-12-19 | 0.2 | `[P7-K]` 칸 채움(P7-K — `docs/phase-reports/PHASE7_NOTES_K.md`): 1-6 사용자 폴더 격리(런처가 실행마다 `APPDATA`를 `bench_home`으로) · 2절 zip 이름 꼴(크기 · SHA-256 · 커밋은 단계 1.5) · 3절 `-RecordModel` · 4절 명령 줄 · `-DryRun` · 끝 요약 줄 `RD_RESULT` 칸 표와 멈춤 조건 대응 · 5절 112번 구성 · 배경 실행 · `.cmd` 대안 · 6절 BENCH-06(L 병합 뒤 확인) · 7절 compat · `-Screenshots` 방법 · 8절 런처가 만드는 결과 폴더 · RS-1~3 · 4절 확인 항목에 footprint 칸(PERFORMANCE_PLAN 0.6.1 · Queen D-131 — `footprint=` · `check` 까닭 `footprint`) | P7-K |
| 2026-12-19 | 0.1 | 뼈대(Queen D-127 Q-PB-3 · 사용자 D-128 — `docs/phase-reports/PHASE7_PLAN.md` 단계 0 계약 목록 9): 첫 문장 · 하지 말 일 · 단계 틀(준비 · 기기 기록 · `smoke` · `p7` · `soak` · 선택 `compat` · OS 배율 · 묶음 · 회수) · 두 회차 · 측정 전용 가지 push와 개인 정보 검사 · Windows 함정 · 결과 이름. `[P7-K]` 칸은 단계 1 | P7-S |

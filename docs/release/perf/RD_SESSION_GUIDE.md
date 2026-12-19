# BoKo 기준 기기 측정 세션 지시서 (v0.1 뼈대, Phase 7 단계 0)

> **사용자가 그 PC의 Claude Code 세션에 붙일 첫 문장**(저장소를 clone한 폴더에서 세션을 연 뒤 그대로 붙인다):
>
> `이 저장소의 docs/release/perf/RD_SESSION_GUIDE.md를 읽고 그대로 따라 해 줘`

| 항목 | 내용 |
|---|---|
| 목적 | 사용자의 저사양 PC(기준 기기 RD-LOW — 사용자 결정 D-128)에서 BoKo 벤치 빌드로 Phase 7 측정을 돌리고, 결과를 **측정 전용 가지**에 올리는 일을 그 PC의 Claude Code 세션이 이 글만 보고 따라 하게 한다 |
| 범위 | 준비 · 기기 기록 · 측정 계획 넷(`smoke` · `p7` · `soak` · `compat`) · 선택 스크린샷 · 묶음 · 회수(push). **판정은 하지 않는다**(맥 쪽 도구와 사람이 한다) |
| 상태 | **뼈대**(P7-S, 2026-12-19). `[P7-K]` 표시 칸은 단계 1 P7-K가 채운다 — zip 이름 · 크기 · SHA-256, 런처 명령 줄, 끝 요약 줄 형식, 모델명 동의 인수. 채우기 전에는 이 지시서로 세션을 돌리지 않는다 |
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
6. 아이 저장 폴더를 건드리지 않는다 — Windows `%APPDATA%\BoKo\`(게임 저장이 여기 있다). 벤치는 그 아래 `bench\` 저장 루트만 스스로 비우고 쓴다. 세션은 이 폴더의 파일을 지우거나 옮기거나 열어 고치지 않는다(셰이더 캐시 처리도 런처 몫 — `[P7-K]`).
7. 판정(달성 · 미달)을 내리지 않는다. 등급도 **초안**만 적는다(3절).
8. 실패한 실행을 빼거나 결과 파일을 고쳐 쓰지 않는다. 실패도 결과다.
9. 자격 증명 · 토큰 · 비밀번호를 저장소 파일 · 결과 폴더 · 메모 · 명령 줄에 쓰지 않는다.
10. 컴퓨터 이름 · 사용자 이름 · 사용자 폴더 경로 · 메일 주소를 어디에도 적지 않는다. 모델명은 사용자가 동의할 때만(3절).

## 2. 준비 (약 15분)

| 순서 | 세션 | 사람 |
|---|---|---|
| 2-1 | 저장소 폴더가 깨끗한지 본다: `git status --porcelain` 출력이 비어 있고 가지가 `main`인지. 아니면 멈춘다 | 저장소를 clone한 폴더에서 세션을 연다 |
| 2-2 | 받은 zip의 SHA-256을 대조한다: `Get-FileHash -Algorithm SHA256 <zip 경로>` = 아래 표 값. 다르면 멈춘다 | USB로 zip을 준다 |
| 2-3 | `Unblock-File <zip 경로>` → `Expand-Archive <zip 경로> C:\BoKo_bench`(짧은 로컬 경로 — 공백 · 한글 · OneDrive 폴더 아님) | — |
| 2-4 | `C:\BoKo_bench\build_info.json`의 커밋이 아래 표 커밋과 같은지 본다 | — |
| 2-5 | — | 전원선 연결 · 다른 프로그램 닫기 · 화면 보호기 · 절전 · 알림 끄기 · Windows Update 일시 중지 |

| 회차 | zip 이름 | 크기 | SHA-256 | 커밋 · Core |
|---|---|---|---|---|
| 1차(기준선) | `[P7-K]` | `[P7-K]` | `[P7-K]` | `[P7-K]` · Core 0.3.2 + 도구 |
| 2차 | `[P7-K]` | `[P7-K]` | `[P7-K]` | `[P7-K]` · Core 0.3.3 |

## 3. 기기 기록 (약 10분)

- 기기 사양은 런처가 모은다(`device.json` — 4절 `smoke` 결과 폴더에 생긴다). 세션은 그 값을 읽기만 한다.
- 사람에게 묻는다: 출시 연도(대략) · 화면 크기 · OS 배율(%) · 외장 화면 여부 · 노트북 여부 · **모델명을 기록해도 되는지**(예 / 아니요).
  - 아니요(또는 답 없음)면 모델명을 어디에도 적지 않는다. 예일 때만 런처의 동의 인수 `[P7-K]`를 쓴다.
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

- 명령 `[P7-K]` — 꼴: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan smoke -DeviceId RD-LOW-01 -DeviceClass low`
- 사람은 화면이 나오는지 눈으로 본다.
- 끝나면 런처 끝 요약 줄(`[P7-K]` 형식)을 읽고 `session_notes.md`에 옮긴다.
- **멈춤 조건**(하나라도 맞으면 기록하고 멈춘 뒤, 이 결과만 8~9절로 올린다):
  - 화면이 안 나오거나 실행이 실패한다.
  - 결과의 그래픽 드라이버가 기본 경로(opengl3)가 아니다(호환 경로로 떨어졌다).
  - 메모리(RSS) 칸이 비어 있다.

## 5. 본 측정 `p7` (2.5~3.5 h)

- 사람: 측정 중 컴퓨터를 쓰지 않는다. 전원선 연결.
- 명령 `[P7-K]`(`-Plan p7`). 세션은 명령을 띄운 뒤 **끝 알림이 올 때까지 도구를 부르지 않는다**(중간 출력 파일을 들여다보지 않는다).
- 세션 도구가 몇 시간짜리 명령을 기다릴 수 없으면: 사람이 `.cmd`로 직접 띄우고, 세션은 끝난 뒤 8절부터 한다 `[P7-K — 맥 리허설에서 정한다]`.

## 6. 장시간 `soak` (2 h 10분 — 2차 회차만)

- 사람이 먼저: 절전 · 화면 보호기 · 화면 잠금 끄기, Windows Update 일시 중지, 전원선 연결. 밤에 돌려도 된다.
- 명령 `[P7-K]`(`-Plan soak`). 5절처럼 끝 알림만 기다린다.

## 7. 선택 — 호환 `compat`(20분) · OS 배율 스크린샷(30분)

- `compat`: 명령 `[P7-K]`(`-Plan compat`). 하지 않아도 된다.
- OS 배율 125 % · 150 % 스크린샷(Queen D-127 Q-PA7-7): 사람이 Windows 배율을 바꾸고, 게임 창 그림만 찍는다(방법 `[P7-K]`). 끝나면 원래 배율로 되돌린다.
  - **바탕 화면 캡처**(작업 표시줄 · 다른 창 · 계정 이름이 보이는 그림)는 결과에 넣지 않는다.
  - 하지 않으면 그 칸은 맥 쪽에서 "판정 불가"로 남는다 — 괜찮다.

## 8. 묶음 (계획마다)

- **결과 이름**(`docs/quality/PERFORMANCE_PLAN.md` 7.3절): `<YYYY-MM-DD>_RD-LOW-01_P7_<plan>_<commit7>`
  - 날짜 = 그 계획을 시작한 날, `plan` = `smoke` · `p7` · `soak` · `compat`, `commit7` = `build_info.json` 커밋 앞 7자리.
  - 같은 날 같은 계획을 다시 돌리면 끝에 `-2`, `-3`.
- 결과 폴더 = 런처가 만든 폴더 그대로(이름만 위 규칙 — `[P7-K]` 런처가 이 이름으로 만드는지) + `session_notes.md`(+ 첫 결과에 `device_notes.md`).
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
  [regex]::Escape($env:USERNAME),
  [regex]::Escape($env:COMPUTERNAME),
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
| 2차 | Core 0.3.3 | 2 → 4 `smoke` → 5 `p7` → 6 `soak` → (선택 7) → 8 · 9 | 1차와 같은 순서 · 같은 설정. 기기 기록(3절)은 바뀐 것만 |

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
| RS-1 | `[P7-K]` 칸 — zip 이름 · 크기 · SHA-256, 런처 명령 줄, 끝 요약 줄 형식, 모델명 동의 인수, 게임 창 스크린샷 방법, 결과 폴더 이름을 런처가 직접 만드는지 | 단계 1 P7-K가 맥 리허설 뒤 채운다 | P7-K · Queen |
| RS-2 | 세션 도구가 몇 시간짜리 계획을 기다릴 수 있는가(5 · 6절) | 안 되면 사람이 `.cmd`로 띄움 | P7-K 맥 리허설 |
| RS-3 | 결과 폴더가 커서(실행마다 프레임 원자료) push가 무거우면 | 그대로 push(용량 확인 — P7-K 리허설), 줄인 사본은 맥에서(PERFORMANCE_PLAN 7.3절) | Queen |

### 12.2 변경 이력

| 날짜 | 판 | 내용 | 작성 |
|---|---|---|---|
| 2026-12-19 | 0.1 | 뼈대(Queen D-127 Q-PB-3 · 사용자 D-128 — `docs/phase-reports/PHASE7_PLAN.md` 단계 0 계약 목록 9): 첫 문장 · 하지 말 일 · 단계 틀(준비 · 기기 기록 · `smoke` · `p7` · `soak` · 선택 `compat` · OS 배율 · 묶음 · 회수) · 두 회차 · 측정 전용 가지 push와 개인 정보 검사 · Windows 함정 · 결과 이름. `[P7-K]` 칸은 단계 1 | P7-S |

# session_notes — 2026-12-20_RD-LOW-01_P7_smoke_3f90687

- 회차: 1차(Core 0.3.2 기준선) · 지시서 `docs/release/perf/RD_SESSION_GUIDE.md` v0.7(저장소 `main` 6f81b4f)
- 측정자: 보호자 · 세션
- 시각은 UTC

## 2. 준비 (시작 시각 기록 없음 — 끝 약 08:20Z)

- 2-1 통과 — `git status --porcelain` 빈 출력 · 가지 `main` · `core.longpaths=true` · 저장소 경로 짧음 · `.git\index` 있음
- 2-2 통과 — `BoKo_bench_windows_3f90687.zip` 54,034,110 바이트 · SHA-256 표 값과 같음(사람이 USB 대신 로컬 디스크 폴더에 둠)
- 2-3 — `Unblock-File` 뒤 압축 풀기. zip 맨 위가 `BoKo_bench\` 폴더 하나라 대상을 `C:\`로 해 `C:\BoKo_bench\run_bench.ps1`이 바로 오게 함(2절 표 아래 주석대로 — 대상을 `C:\BoKo_bench`로 하면 두 겹이 됨). 풀린 파일 Zone.Identifier 0
- 2-4 통과 — `build_info.json` `git_commit` 3f90687 · `git_dirty` false. 덤: `build_info.json` `files` 11개 SHA-256 · 크기 모두 같음
- 런처 `-DryRun`(smoke, 08:20:15Z) — 8줄 · 결과 이름 같음 · 종료 코드 0 · `results` · `bench_home` 생기지 않음. 이 PC Windows PowerShell에서 런처 첫 실행(실행 정책 · 인코딩 문제 없음)
- 2-5 — 사람 확인(전원선 · 다른 프로그램 닫기 · 화면 보호기 · 절전 · 알림 끄기 · Windows Update 일시 중지)

## 3. 기기 기록

- `device_notes.md`. 모델명 기록 동의 예 → `smoke`에만 `-RecordModel`
- 시작 직전 BoKo · Godot 프로세스 0

## 4. smoke (08:30:03Z ~ 08:35:15Z)

- 명령: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan smoke -DeviceId RD-LOW-01 -DeviceClass low -RecordModel`
- 세션 도구 배경 실행 → 끝 알림 옴(종료 코드 0), 측정 중 도구 호출 0 → RS-2: `p7`도 배경 실행 + 끝 알림으로 한다
- 끝 요약 줄:

```text
RD_RESULT: plan=smoke name=2026-12-20_RD-LOW-01_P7_smoke_3f90687 runs=8 completed=8 failed=0 skipped=0 timeout=0 missing=0 load_failed=0 driver=opengl3 gpu_timer=yes rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo_bench card=ok zip=2026-12-20_RD-LOW-01_P7_smoke_3f90687.zip check=ok
```

- `check=ok` → 멈춤 조건 없음
- 계획 뒤 `C:\BoKo_bench\bench_home` 없음(런처가 지움)
- 사람이 본 화면: 이상 없음(사람 답 — 깜박임 · 검은 화면 · 글자 깨짐 없음)
- 참고(9절 1에서 발견): 08:35:01Z — 저장소 폴더에 `sh.exe.stackdump`(1,219 바이트 — Git Bash `sh.exe` 비정상 종료 덤프, 주소 · DLL 이름뿐)가 생겼다. `smoke` 끝 무렵이고 세션 도구 호출이 없던 때라 Claude Code 환경 쪽 셸로 보인다(원인 모름 — 11절 "Claude Code 자체"). 회수 전 작업 폴더를 깨끗하게 하려고 저장소 밖으로 옮겼다(지우지 않음). `p7` 동안에는 새로 생기지 않았다

## 8 · 9. 묶음 · 회수 — push 안 함(PII_CHECK: FAIL) (약 11:06Z ~ 11:09Z)

- 9-1: 작업 폴더에 `sh.exe.stackdump` 하나(위 참고) → 저장소 밖으로 옮긴 뒤 `git status --porcelain` 빈 출력 확인
- `git fetch origin`(`origin/main` c1354b2 — 지시서 · `incoming` · `.gitattributes` 바뀜 없음) → `git switch -c perf/rd-low-20261220-1 origin/main` → 이 폴더 복사(71 파일) → 개인 정보 검사 `PII_CHECK: FAIL hits=8`
- 지시서 9-3대로: 복사본 지움 · `git switch main` · `git branch -D perf/rd-low-20261220-1`. push 안 함(원격 가지 없음 확인). 결과 파일 고치지 않음
- 걸린 패턴: 사용자 이름 패턴만(8줄 — 결과 JSON 3 · `stdout.log` 5). 컴퓨터 이름 · `C:\Users\` · 메일 0. 이 PC 사용자 이름이 아주 짧다 — 지시서대로 스스로 판단하지 않고 멈춤. 걸린 단어는 사람에게 말로만 알림(파일에 적지 않음 — 1-10)
- 결과는 USB로 맥에 넘긴다(`WINDOWS_BENCH_HOWTO.md` 7절 — 사람이 함). `<결과 이름>.zip`은 이 노트를 넣기 전에 만들어졌다 — 폴더째 넘긴다

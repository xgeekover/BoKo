# session_notes — 2026-12-20_RD-LOW-01_P7_p7_3f90687

- 회차: 1차(Core 0.3.2 기준선) · 지시서 `docs/release/perf/RD_SESSION_GUIDE.md` v0.7(저장소 `main` 6f81b4f)
- 측정자: 보호자 · 세션
- 시각은 UTC
- 준비 · 기기 기록 · `smoke`: 같은 날 `2026-12-20_RD-LOW-01_P7_smoke_3f90687`의 `session_notes.md` · `device_notes.md`

## 5. p7 (08:37:20Z ~ 11:05:42Z)

- 사람: 시작 전 `smoke` 화면 이상 없음 확인 · 측정 중 노트북을 쓰지 않음 · 전원선 연결
- 시작 직전 BoKo · Godot 프로세스 0
- 명령: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\BoKo_bench\run_bench.ps1" -Plan p7 -DeviceId RD-LOW-01 -DeviceClass low`
- 세션 도구 배경 실행(RS-2 — `smoke`에서 정함) → 끝 알림 옴(종료 코드 0), 측정 중 도구 호출 0
- 끝 요약 줄:

```text
RD_RESULT: plan=p7 name=2026-12-20_RD-LOW-01_P7_p7_3f90687 runs=140 completed=140 failed=0 skipped=0 timeout=0 missing=0 load_failed=0 driver=opengl3 gpu_timer=yes rss=ok footprint=ok drawn=ok errors=0 home=isolated userdir=BoKo_bench card=ok zip=2026-12-20_RD-LOW-01_P7_p7_3f90687.zip check=ok
```

- `check=ok` → 멈춤 조건 없음
- 계획 뒤 `C:\BoKo_bench\bench_home` 없음(런처가 지움)
- 사람이 본 화면: 보고 없음(측정 중 자리를 비움)

## 8 · 9. 묶음 · 회수 — push 안 함 (약 11:09Z)

- 먼저 올린 `smoke` 결과가 개인 정보 검사에 걸려(`PII_CHECK: FAIL` — `smoke` `session_notes.md` 9절) 지시서 9-3대로 멈춤 → 이 결과는 가지를 만들지 않았다
- 같은 검사(지시서 9-3 패턴 넷)를 이 원본 폴더에 읽기 전용으로만 돌림: 사용자 이름 패턴 301줄(결과 JSON · `plan.json` · `summary.txt` · `stdout.log`) · 컴퓨터 이름 · `C:\Users\` · 메일 0 → 같은 까닭으로 push 안 함. 결과 파일 고치지 않음
- 결과는 USB로 맥에 넘긴다(`WINDOWS_BENCH_HOWTO.md` 7절 — 사람이 함). `<결과 이름>.zip`은 이 노트를 넣기 전에 만들어졌다 — 폴더째 넘긴다

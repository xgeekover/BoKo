# BoKo 성능 측정 — Windows PC에서 실행하는 방법 (보호자용 안내 · 초안)

> 이 글은 **아이 보호자**가 따라 할 수 있게 쓴 안내입니다. 개발자용 설명은 맨 아래 "개발자에게"에 따로 있습니다.
> 초안(Phase 2 P2-C, 2026-11-30) → P2-D 고침(2026-11-30 — 조립된 시험 섬이 들어간 빌드, 실제 파일 이름·결과 보내는 법).
> Windows 기기에서 아직 아무도 따라 해 보지 않았습니다. 처음 실행하신 분의 경험으로 고칩니다.

**이번에 받을 파일**: `BoKo_bench_windows_1a44d25.zip` (42,281,667 바이트 ≈ 40 MB)
— 받은 파일이 맞는지 확인하고 싶으면(선택): 이 파일의 SHA-256 = `90dcd8b548002c6cd7f37272cb24d0f04ba823ded4af6e1a828e3e876811bc2f`
(Windows에서 확인: 파일이 있는 폴더 주소창에 `powershell` 입력 → Enter → `Get-FileHash BoKo_bench_windows_1a44d25.zip` → 위 값과 같으면 맞음).

## 이 프로그램은 무엇인가요?

BoKo 게임이 **이 컴퓨터에서 얼마나 부드럽게 움직이는지** 재는 측정용 프로그램입니다. 게임 장면 몇 가지를 정해진 순서로 보여 주면서
화면이 1초에 몇 번 바뀌는지, 컴퓨터가 얼마나 바쁜지, 메모리를 얼마나 쓰는지를 기록합니다.

- **인터넷에 연결하지 않습니다.** 결과는 이 컴퓨터의 폴더에만 저장됩니다.
- **아이의 게임 저장 파일을 건드리지 않습니다.**
- 아무것도 설치하지 않습니다. 압축을 푼 폴더 하나만 쓰고, 끝나면 그 폴더를 지우면 됩니다.

## 준비물

| 무엇 | 설명 |
|---|---|
| Windows 10 또는 11 (64비트) PC | 아이가 실제로 쓸 컴퓨터가 가장 좋습니다 |
| 파일 `BoKo_bench_windows_1a44d25.zip` | 개발자에게 받은 파일(약 40 MB) — USB 메모리·메일·클라우드 무엇으로 옮겨도 됩니다 |
| 시간 약 25분 | 측정은 약 20분 — 그동안 컴퓨터를 쓰지 않습니다 |
| (노트북이면) 전원선 | 배터리로 재면 결과가 달라집니다 |

## 따라 하기

### 1. 압축 풀기

1. 받은 zip 파일을 바탕 화면 같은 곳에 둡니다.
2. 인터넷(메일·메신저·클라우드)으로 받았다면 먼저 **차단 해제**를 해 주세요:
   zip 파일을 **마우스 오른쪽 단추로 클릭 → 속성 → 아래쪽 "차단 해제"에 체크 → 확인**.
   ("차단 해제" 칸이 없으면 이미 괜찮은 것이니 넘어가세요.)
3. zip 파일을 마우스 오른쪽 단추로 클릭 → **"압축 풀기…" → "압축 풀기"**. `BoKo_bench`라는 폴더가 생깁니다.
   (zip 파일 안을 열어 본 채로 실행하면 동작하지 않습니다 — 꼭 압축을 풀어 주세요.)

### 2. 측정 전에

- 다른 프로그램(인터넷 창, 게임, 동영상)을 모두 닫아 주세요.
- 노트북이면 전원선을 꽂아 주세요. 전원 모드는 평소 그대로 두세요(바꾸지 않습니다).
- Windows 업데이트가 진행 중이면 끝난 뒤에 해 주세요.

### 3. 실행

1. `BoKo_bench` 폴더 안의 **`run_bench.cmd`** 를 두 번 클릭합니다.
2. 파란 창 **"Windows의 PC 보호"** 가 뜨면: **"추가 정보"** 를 누르고 **"실행"** 을 누릅니다.
   (아직 정식 서명을 받지 않은 시험용 프로그램이라 Windows가 한 번 확인합니다. 백신 프로그램이 물으면 "허용"을 골라 주세요.)
3. 검은 창이 뜨고 "BoKo 성능 측정을 시작해요"라는 글이 나옵니다.

### 4. 기다리기 (약 20분)

- 화면 전체가 3D 장면(섬·블록 판)으로 **여러 번**(19번) 바뀝니다. 장면 하나가 약 40초이고, 사이사이 10초씩 쉽니다.
  그중 몇 번은 주황색 보코가 섬을 혼자 달리며 점프합니다 — 정상이에요(정해진 길을 도는 측정용 장면).
- **마우스와 키보드를 만지지 말고** 기다려 주세요. 화면 보호기가 켜지지 않게 가까이 계시면 좋습니다.
- 중간에 꼭 멈춰야 하면: 게임 화면에서 **Alt + F4** 를 누르고, 바로 검은 창도 닫으세요(그때까지의 결과는 `results` 폴더에 남습니다).

### 5. 결과 보내기

1. 끝나면 검은 창에 **"끝났어요!"** 와 파일 이름이 나옵니다.
2. `BoKo_bench` 폴더 → **`results`** 폴더 안에 있는 **`BoKo_bench_results_<날짜시각>.zip`** 파일 **하나**를 개발자에게 보내 주세요
   (예: `BoKo_bench_results_20261201T103000Z.zip` — 크기는 보통 1~3 MB. 메일 첨부·메신저·USB 무엇이든 괜찮습니다).
   이 Mac으로 가져오셔도 됩니다 — USB 메모리에 옮겨 이 Mac의 BoKo 폴더 안 `build/perf/incoming/`에 넣어 주시면 개발자가 거기서 엽니다.
3. 검은 창은 아무 키나 누르면 닫힙니다.

## 결과 파일에 들어 있는 것

| 들어 있음 | 들어 있지 않음 |
|---|---|
| 측정 수치(화면이 바뀐 간격, 바쁜 정도, 메모리) | 컴퓨터 이름, 사용자(로그인) 이름 |
| 부품 정보: CPU·그래픽 카드 이름과 드라이버 버전, 메모리 크기, 저장 장치 종류, 화면 해상도, Windows 버전, 제조사·모델 이름, 노트북인지 | 다른 프로그램·파일 목록, 사진·문서, 아이의 게임 기록 |
| 측정 직전 컴퓨터가 얼마나 바빴는지, 전원선 연결 여부 | 인터넷 주소, 위치 |

## 잘 안 될 때

| 이런 일이 생기면 | 이렇게 해 보세요 |
|---|---|
| 검은 창에 "BoKo_bench.exe 를 찾지 못했어요"가 나온다 | zip 안에서 바로 실행한 경우입니다. 1단계 3번처럼 **압축을 푼 폴더**에서 다시 실행해 주세요 |
| 검은 창이 잠깐 떴다가 바로 사라진다 | 1단계 2번 "차단 해제"를 하고 다시 해 보세요. 그래도 안 되면 `results` 폴더가 있는지 보고, 있으면 그 안의 것을 모두 zip으로 묶어 보내 주세요 |
| 화면이 검게만 보이거나 깜박이다 멈춘다 | 그래픽 드라이버 문제일 수 있습니다. 끝날 때까지(또는 5분) 기다린 뒤 `results` 폴더를 보내 주세요 — 그 기록도 도움이 됩니다 |
| 백신이 파일을 지웠다 | 백신의 "검역소/격리"에서 복원하고 허용해 주세요. 어렵다면 개발자에게 알려 주세요 |
| 짧게 먼저 시험해 보고 싶다 | `BoKo_bench` 폴더 주소창에 `cmd` 를 입력하고 Enter → 뜬 창에 `run_bench.cmd -Quick` 입력 → Enter(약 4분) |

## 끝난 뒤 정리

- `BoKo_bench` 폴더와 zip 파일을 지우면 됩니다.
- 측정 중 그래픽 준비 파일이 `%APPDATA%\BoKo\shader_cache` 에 생길 수 있습니다. **BoKo 게임을 이 컴퓨터에서 쓴 적이 없다면**
  `%APPDATA%\BoKo` 폴더를 통째로 지워도 됩니다. 게임을 쓰고 있다면 `shader_cache` 폴더만 지우세요(아이의 저장은 그대로 둡니다).

---

## 개발자에게 (P2-D · Queen)

- **이번 빌드(P2-D, 커밋 `1a44d25` — 깨끗한 트리, `build_info.json` `git_dirty: false`)**: `build/windows_bench/BoKo_bench_windows_1a44d25.zip`
  42,281,667 B · SHA-256 `90dcd8b548002c6cd7f37272cb24d0f04ba823ded4af6e1a828e3e876811bc2f`. 안의 `BoKo_bench.exe` 109,268,480 B
  (`d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562` — 공식 windows_release_x86_64 템플릿 그대로) · `BoKo_bench.pck`
  4,392,752 B(`2e8426b61caa38647d9e9a955b829fd2e1240d3747aae224d01c65cc2602de22`) · `override.cfg` · `run_bench.ps1`·`run_bench.cmd`·
  `읽어주세요.txt` · `build_info.json`. 템플릿 tpz SHA-512 공식 대조 일치(SHA-256 `f298490b…248011`).
- **만드는 법**: 저장소에서 `tools/development/build_windows_bench.sh`(macOS·Linux) — 공식 Godot 4.7.2 내보내기 템플릿을 격리 폴더
  `build/godot_templates/`에 내려받아 공식 `SHA512-SUMS.txt`와 대조한 뒤(전역 Godot 폴더는 쓰지 않음) `bench_windows` 프리셋으로 내보낸다.
  순서: `--step fetch` → `--step verify` → `--step install` → `--step export`(또는 `--step all`). 이미 받은 템플릿은 다시 받지 않는다.
  결과 `build/windows_bench/BoKo_bench_windows_<커밋>.zip` = 폴더 `BoKo_bench/`에 `BoKo_bench.exe`·`BoKo_bench.pck`·`override.cfg`·
  `run_bench.cmd`·`run_bench.ps1`·`읽어주세요.txt`·`build_info.json`(파일별 SHA-256·커밋·dirty). **커밋된 깨끗한 트리에서 만든 zip만**
  측정에 쓴다(`build_info.json` `git_dirty: false` — PERFORMANCE_PLAN MC-6).
- **시작 씬**: 공식 **릴리스** 템플릿은 명령줄 씬 경로·`--main-pack`·`--path`를 거부한다(`disable_path_overrides` — P2-C 실측). 그래서
  실행 파일 옆 `override.cfg`가 시작 씬을 벤치 실행기(`res://tests/performance/bench/bench_runner.tscn`)로 바꾼다. `--bench=` 인수 없이
  `BoKo_bench.exe`를 열면 보통 게임으로 넘어간다(HANDOFF).
- **손으로 한 번 돌리기**: `BoKo_bench.exe --fullscreen -- --bench=BENCH-02 --rep=1 --quality=low --bench-out=C:\bench_out`
  (인수 전체: `bench_runner.gd` 머리 주석). 결과 `<run_id>.json` = `boko.perf_result` v1(PERFORMANCE_PLAN §7.2).
- **기본 계획**(`run_bench.ps1` — P2-D): BENCH-00 1회 → (**BENCH-02 허브 = 조립된 시험 허브 실제 장면**(`--scene=res://tests/performance/bench/bench_hub.tscn`)
  · BENCH-01 대리 · BENCH-02 대리 번갈아) × 5(실사용 측정 — vsync 켬, 60 FPS 상한, 품질 low) → BENCH-02 허브 여유 측정 3회(vsync 끔·상한 없음)
  = 19회 약 20분. 결과 폴더 이름의 `BENCH-02hub`가 실제 장면, `BENCH-02`가 대리 장면이다. `-Quick` = BENCH-00·BENCH-02 허브·BENCH-01 각 1회. 실행마다 새 프로세스, 측정 전 10 s CPU 부하 기록(MC-2), 실행 사이 10 s 쉼(MC-4),
  바깥 표본 1 s(WorkingSet64·TotalProcessorTime·GPU 3D 엔진 사용률 — WMI `Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine`,
  한국어 Windows에서 성능 카운터 이름이 번역되므로 Get-Counter 경로를 쓰지 않음), 외부 시간 제한 120 s.
- **장면 내용**: BENCH-01(퍼즐 — BoardView는 P3)은 **대리 장면**(`settings.content = "standin"`), BENCH-02는 두 가지 —
  **허브 실제 장면**(`settings.content = "scene:res://tests/performance/bench/bench_hub.tscn"` — 시험 허브 지형·P2-A 소품·보코·NPC 2 절차 리그,
  보코가 섬을 달리며 점프하는 대본, 효과음 없음)과 대리 장면(`standin` — 소품 25 % 더·NPC 8). 보고서에서 둘을 섞지 않는다.
- **받은 결과 가져오기(개발자)**: ① 사용자에게 받은 `BoKo_bench_results_<stamp>.zip`을 `build/perf/incoming/`(git 제외)에 둔다
  ② `unzip -q build/perf/incoming/BoKo_bench_results_<stamp>.zip -d build/perf/incoming/<stamp>` ③ 폴더마다 `<run_id>.json`(boko.perf_result v1)·
  `conditions.json`·`rss.csv`·`cpu.csv`·`gpu_util.csv`·`stdout.log`/`stderr.log`, 세션 폴더에 `device.json`·`summary.txt`가 있는지 본다
  ④ 판정용 보관본 = `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P2/`(PERFORMANCE_PLAN §7.3 — 크면 `frame_ms`만 남긴 사본 + 원본 zip
  SHA-256) ⑤ 요약 = `python3 -I tools/development/summarize_bench.py build/perf/incoming/<stamp> <출력 폴더>`(M4 기록 `P2_M4_2026-11-30.md`과 같은 도구 —
  summary.json·runs_reduced.json·tables.md)로 표를 만들고
  `MEASUREMENT_FORM.md`를 복사해 `docs/release/perf/<YYYY-MM-DD>_<device_id>_P2.md`로.
- **가장 먼저 볼 것**: `gpu_timer_supported`(Windows 네이티브 opengl3에서 GPU 타이머가 값을 주는지 — U-PP-14, PERFORMANCE_PLAN F4-E1 후속)와
  `device.rendering_driver`(opengl3인지, ANGLE로 대체됐는지).
- **확인하지 못한 것(정직하게)**: 이 zip은 macOS에서 만들었고 **Windows에서 실행해 보지 않았다**(기기 없음). 코드가 같은 커밋(`f225c56` — 이 zip과
  차이는 디버그 오버레이 F3 연결뿐)의 macOS 벤치 빌드(`--step macos-local` — 공식 macOS 릴리스 템플릿 + `--export-pack bench_macos` + `override.cfg`)로 허브 실제 장면·대리 장면·BENCH-00을
  모두 돌렸다(M4 측정 — `P2_M4_2026-11-30.md`). P2-C 때는 실행기·결과 파일·HANDOFF를 같은 방법으로 확인했다(PHASE2_NOTES_C). `run_bench.ps1`·`run_bench.cmd`는 문법만
  사람이 검토했다 — 첫 Windows 실행이 이 스크립트의 첫 시험이다. Windows에서 GUI 프로그램의 표준 출력 리디렉션이 비어 있을 수 있다
  (결과 판정은 `<run_id>.json`만 쓰므로 영향 없음).

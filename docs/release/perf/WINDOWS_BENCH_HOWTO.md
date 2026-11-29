# BoKo 성능 측정 — Windows PC에서 실행하는 방법 (보호자용 안내 · 초안)

> 이 글은 **아이 보호자**가 따라 할 수 있게 쓴 안내입니다. 개발자용 설명은 맨 아래 "개발자에게"에 따로 있습니다.
> 초안(Phase 2 P2-C, 2026-11-30) — Windows 기기에서 아직 아무도 따라 해 보지 않았습니다. 처음 실행하신 분의 경험으로 고칩니다.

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
| 파일 `BoKo_bench_windows_<숫자와 글자>.zip` | 개발자에게 받은 파일(약 42 MB) |
| 시간 약 20분 | 측정은 약 15분 — 그동안 컴퓨터를 쓰지 않습니다 |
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

### 4. 기다리기 (약 15분)

- 화면 전체가 3D 장면(섬·블록 판)으로 **여러 번** 바뀝니다. 장면 하나가 약 40초이고, 사이사이 몇 초씩 쉽니다.
- **마우스와 키보드를 만지지 말고** 기다려 주세요. 화면 보호기가 켜지지 않게 가까이 계시면 좋습니다.
- 중간에 꼭 멈춰야 하면: 게임 화면에서 **Alt + F4** 를 누르고, 바로 검은 창도 닫으세요(그때까지의 결과는 `results` 폴더에 남습니다).

### 5. 결과 보내기

1. 끝나면 검은 창에 **"끝났어요!"** 와 파일 이름이 나옵니다.
2. `BoKo_bench` 폴더 → **`results`** 폴더 안에 있는 **`BoKo_bench_results_<날짜시각>.zip`** 파일 **하나**를 개발자에게 보내 주세요
   (메일·메신저·USB 무엇이든 괜찮습니다).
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

- **만드는 법**: 저장소에서 `tools/development/build_windows_bench.sh`(macOS·Linux) — 공식 Godot 4.7.2 내보내기 템플릿을 격리 폴더
  `build/godot_templates/`에 내려받아 공식 `SHA512-SUMS.txt`와 대조한 뒤(전역 Godot 폴더는 쓰지 않음) `bench_windows` 프리셋으로 내보낸다.
  결과 `build/windows_bench/BoKo_bench_windows_<커밋>.zip` = 폴더 `BoKo_bench/`에 `BoKo_bench.exe`·`BoKo_bench.pck`·`override.cfg`·
  `run_bench.cmd`·`run_bench.ps1`·`읽어주세요.txt`·`build_info.json`(파일별 SHA-256·커밋·dirty). **커밋된 깨끗한 트리에서 만든 zip만**
  측정에 쓴다(`build_info.json` `git_dirty: false` — PERFORMANCE_PLAN MC-6).
- **시작 씬**: 공식 **릴리스** 템플릿은 명령줄 씬 경로·`--main-pack`·`--path`를 거부한다(`disable_path_overrides` — P2-C 실측). 그래서
  실행 파일 옆 `override.cfg`가 시작 씬을 벤치 실행기(`res://tests/performance/bench/bench_runner.tscn`)로 바꾼다. `--bench=` 인수 없이
  `BoKo_bench.exe`를 열면 보통 게임으로 넘어간다(HANDOFF).
- **손으로 한 번 돌리기**: `BoKo_bench.exe --fullscreen -- --bench=BENCH-02 --rep=1 --quality=low --bench-out=C:\bench_out`
  (인수 전체: `bench_runner.gd` 머리 주석). 결과 `<run_id>.json` = `boko.perf_result` v1(PERFORMANCE_PLAN §7.2).
- **기본 계획**(`run_bench.ps1`): BENCH-00 1회 → (BENCH-02·BENCH-01 번갈아) × 5(실사용 측정 — vsync 켬, 60 FPS 상한, 품질 low) →
  BENCH-02 여유 측정 3회(vsync 끔·상한 없음). 실행마다 새 프로세스, 측정 전 10 s CPU 부하 기록(MC-2), 실행 사이 10 s 쉼(MC-4),
  바깥 표본 1 s(WorkingSet64·TotalProcessorTime·GPU 3D 엔진 사용률 — WMI `Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine`,
  한국어 Windows에서 성능 카운터 이름이 번역되므로 Get-Counter 경로를 쓰지 않음), 외부 시간 제한 120 s.
- **대리 장면**: Phase 2의 BENCH-01·02는 퍼즐 화면(P3)·조립된 허브(P2-D)가 없어 **최악 조건을 흉내 낸 절차 장면**이다(결과 파일
  `settings.content = "standin"`). 보고서에는 "BENCH-0x 대리 장면"으로 적고 실제 장면 측정과 섞지 않는다. 조립된 허브가 생기면
  `--scene=res://…`(BENCH-02)로 바꾼다.
- **받은 결과 처리**: zip을 풀어 `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P2/`에 둔다(PERFORMANCE_PLAN §7.3 — 크면 `frame_ms`만 남긴
  사본 + 원본 SHA-256), 보고서는 `MEASUREMENT_FORM.md`(§10.2 양식)를 복사해 `docs/release/perf/<YYYY-MM-DD>_<device_id>_P2.md`로.
  **가장 먼저 볼 것**: `gpu_timer_supported`(Windows 네이티브 opengl3에서 GPU 타이머가 값을 주는지 — U-PP-14, PERFORMANCE_PLAN F4-E1 후속)와
  `device.rendering_driver`(opengl3인지, ANGLE로 대체됐는지).
- **확인하지 못한 것(정직하게)**: 이 zip은 macOS에서 만들었고 **Windows에서 실행해 보지 않았다**(기기 없음). 같은 PCK를 macOS 공식
  릴리스 템플릿 + `override.cfg`로 돌려 실행기·결과 파일·HANDOFF는 확인했다(PHASE2_NOTES_C). `run_bench.ps1`·`run_bench.cmd`는 문법만
  사람이 검토했다 — 첫 Windows 실행이 이 스크립트의 첫 시험이다. Windows에서 GUI 프로그램의 표준 출력 리디렉션이 비어 있을 수 있다
  (결과 판정은 `<run_id>.json`만 쓰므로 영향 없음).

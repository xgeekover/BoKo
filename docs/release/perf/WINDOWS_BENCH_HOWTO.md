# BoKo 성능 측정 — Windows PC에서 실행하는 방법 (보호자용 안내 · 초안)

> 이 글은 **아이 보호자**가 따라 할 수 있게 쓴 안내입니다. 개발자용 설명은 맨 아래 "개발자에게"에 따로 있습니다.
> 초안(Phase 2 P2-C, 2026-11-30) → P2-D 고침(2026-11-30 — 조립된 시험 섬이 들어간 빌드, 실제 파일 이름·결과 보내는 법) → Phase 2 수정 라운드
> 고침(2026-12-05 — 측정 도구가 컴퓨터가 조용해질 때까지 기다림, 측정 23번, 결과 요약 방법) → Phase 3 P3-M 고침(2026-12-07 — **블록 코딩 퍼즐
> 화면 측정을 더함**: 측정 68번, 약 75분) → Phase 4 P4-I2 고침(2026-12-08 — **섬 사이 오가기 측정을 더함**: 지도 → 모험 섬 → 블록 코딩 화면 → 섬,
> 측정 73번, 약 80분) → Phase 5 P5-M 고침(2026-12-12 — **네 섬 오가기·부팅·섬 8개 지도 측정을 따로 더함**: `run_bench_p5.cmd`, 측정 38번, 약 40분 —
> 기본 측정(73번)은 그대로, 개발자가 부탁할 때만) → Phase 6 P6-M 새 zip(2026-12-18 — Core 0.3.1 게임으로 다시 만든 파일. **보호자가 하실 일은 같습니다**:
> 측정 순서 · 횟수 · 시간 그대로).
> Windows 기기에서 아직 아무도 따라 해 보지 않았습니다. 처음 실행하신 분의 경험으로 고칩니다.

**이번에 받을 파일**: **`BoKo_bench_windows_4f19a24.zip`** — 크기 **53,951,473 바이트**(약 52 MB),
SHA-256 **`f85cc64b67da8b43db6ea49738506712f74b6b25729b11071b1cc8f1112a7705`**
(2026-12-18 P6-M이 **커밋된 깨끗한 트리**(커밋 `4f19a24` = Core 0.3.1 main `7b0c2ab` + P6-M 벤치 · 측정 도구 코드)에서 `tools/development/build_windows_bench.sh --step all`로
만든 zip — 기본 측정 73번 · `run_bench_p5.cmd` 38번은 이전 zip과 같은 계획이고 게임만 Core 0.3.1이다. 안의 `build_info.json`: 커밋 `4f19a24` · **`git_dirty: false`** ·
`git_untracked` 없음 · 프리셋 `bench_windows` · Godot 4.7.2.stable.official.ed1daf0bf · 템플릿 tpz SHA-256 `f298490b…248011` · `BoKo_bench.exe` = 공식 템플릿 그대로(`d34d36f3…`) ·
`BoKo_bench.pck` SHA-256 `7931d4a4…7fd34`(= M4 측정 `2026-12-18_M4-DEV_P6_polish.md`가 잰 macOS 벤치 빌드 PCK와 같은 해시 — 그 빌드는 커밋 `15fa4a3`, 차이는 저장소의 파이썬 표 도구뿐))
(이 파일이 대신하는 이전 zip: `BoKo_bench_windows_9b62ee1.zip` — 44,078,930 B · SHA-256 `e73c315abf079c544d07ad7c8629c7ca40457201f8e1c928ef258c651cebd14e`
(2026-12-12 P5-M이 **커밋된 깨끗한 트리**(커밋 `9b62ee1` = Core 0.2.2 main `b5ffee6` + P5 벤치 코드)에서 `tools/development/build_windows_bench.sh --step all`로 만든 zip —
기본 측정 73번(아래)은 이전 zip과 같은 계획이고, 새로 `run_bench_p5.cmd`(네 섬 오가기 · 부팅 · 섬 8개 지도 — 38번)가 들었다. 안의 `build_info.json`: 커밋 `9b62ee1` ·
**`git_dirty: false`** · `git_untracked` 없음 · 프리셋 `bench_windows` · Godot 4.7.2.stable.official.ed1daf0bf · 템플릿 tpz SHA-256 `f298490b…248011` ·
`BoKo_bench.exe` = 공식 템플릿 그대로(`d34d36f3…`) · `BoKo_bench.pck` SHA-256 `73d1edc0…fb92a`(= M4 측정 `2026-12-12_M4-DEV_P5_worlds.md`가 잰 macOS 벤치 빌드 PCK와 같은 해시)).
(그 앞 zip: `BoKo_bench_windows_67aa88b.zip` — 43,783,003 B · SHA-256 `ae422bb9…92b3` — Phase 4 게이트 뒤 2026-12-11 Queen이 **커밋된 깨끗한 트리**에서 `tools/development/build_windows_bench.sh`(기본 `--step all`)로 만든 zip — 측정 73번(섬 사이 오가기 BENCH-05 W1 축약) 포함. 안의 `build_info.json`: 커밋 `67aa88b`
(게이트 커밋 `6de6498` + 보고서·증거·W1 타임아웃 설정만 — 제품 코드 같음) · **`git_dirty: false`** · `git_untracked` 없음 · 프리셋 `bench_windows` · Godot 4.7.2.stable.official.ed1daf0bf ·
템플릿 tpz SHA-256 `f298490b…248011` · `BoKo_bench.exe` = 공식 템플릿 그대로(`d34d36f3…0562`) · `BoKo_bench.pck` SHA-256 `4315317e…fabe`.
이전 `BoKo_bench_windows_e987625.zip`(P4-I2, dirty — 측정에 쓰지 않음)·`BoKo_bench_windows_0e175d9.zip`(P3-J2, 깨끗함 — 섬 사이 오가기 측정 없음)은 이 파일이 대신한다. 이미 받은 P2·P3 결과는 그대로 쓴다)
— 받은 파일이 맞는지 확인하고 싶으면(선택): 파일이 있는 폴더 주소창에 `powershell` 입력 → Enter → `Get-FileHash BoKo_bench_windows_4f19a24.zip` →
위 SHA-256과 같으면 맞음(대소문자는 상관없음).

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
| 파일 `BoKo_bench_windows_4f19a24.zip` | 개발자에게 받은 파일(약 52 MB) — USB 메모리·메일·클라우드 무엇으로 옮겨도 됩니다 |
| 시간 약 1시간 30분 | 측정은 약 80분(컴퓨터가 바쁘면 더 — 아래 4단계) — 그동안 컴퓨터를 쓰지 않습니다. 시간이 모자라면 나눠도 됩니다(아래 "잘 안 될 때") |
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

- 다른 프로그램(인터넷 창, 게임, 동영상)을 모두 닫아 주세요. **BoKo 게임이 켜져 있으면 꼭 닫아 주세요** — 켜져 있으면 측정을 시작하지 않습니다.
- 노트북이면 전원선을 꽂아 주세요. 전원 모드는 평소 그대로 두세요(바꾸지 않습니다).
- Windows 업데이트가 진행 중이면 끝난 뒤에 해 주세요.

### 3. 실행

1. `BoKo_bench` 폴더 안의 **`run_bench.cmd`** 를 두 번 클릭합니다.
2. 파란 창 **"Windows의 PC 보호"** 가 뜨면: **"추가 정보"** 를 누르고 **"실행"** 을 누릅니다.
   (아직 정식 서명을 받지 않은 시험용 프로그램이라 Windows가 한 번 확인합니다. 백신 프로그램이 물으면 "허용"을 골라 주세요.)
3. 검은 창이 뜨고 "BoKo 성능 측정을 시작해요"라는 글이 나옵니다.

### 4. 기다리기 (약 80분)

- 화면 전체가 3D 장면(섬·블록 판)으로 **여러 번**(73번) 바뀝니다. 장면 하나가 약 40초이고, 사이사이 10초씩 쉽니다.
  그중 몇 번은 주황색 보코가 섬을 혼자 달리며 점프합니다 — 정상이에요(정해진 길을 도는 측정용 장면).
- 뒤쪽 45번은 **블록 코딩 화면**입니다: 왼쪽에 블록이 가득 쌓여 있고, 오른쪽 큰 퍼즐 판 가장자리를 보코가 빙글빙글 돕니다. 어떤 때는 퍼즐 판이
  화면 전체에 깔린 모양(블록 칸이 그 위를 덮음)으로 보이는데, **비교용으로 일부러 다르게 그린 것**이니 정상이에요. 보코가 가만히 있는 장면(블록만
  보이는 편집 화면)도 있습니다.
- 마지막 5번은 **섬 사이 오가기**입니다: 섬 지도 → 모험 섬(보코가 서 있음) → 블록 코딩 화면에서 보코가 혼자 퍼즐을 풂 → 칭찬 화면 → 다시 섬.
  화면이 구름·타일로 가려졌다 열리는 것이 정상이에요(그 시간을 잽니다). 그 뒤 섬에서 약 30초 그대로 있습니다.
- 장면마다 시작 전에 약 10초 동안 컴퓨터가 얼마나 바쁜지 잽니다. **바쁘면 조용해질 때까지 최대 5분 기다립니다**(검은 창에 아무 변화가 없어도
  정상이에요). 그래도 바쁘면 그 장면을 재되 "바빴음"으로 표시해 둡니다. BoKo나 Godot 프로그램이 켜져 있으면 그 장면은 건너뜁니다.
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
| 짧게 먼저 시험해 보고 싶다 | `BoKo_bench` 폴더 주소창에 `cmd` 를 입력하고 Enter → 뜬 창에 `run_bench.cmd -Quick` 입력 → Enter(약 16분 — 측정 기록으로는 횟수가 모자라 연습용) |
| 80분을 한 번에 내기 어렵다 | 나눠 주세요: `run_bench.cmd -Plan p2`(약 25분 — 섬 장면), `run_bench.cmd -Plan p3`(약 50분 — 블록 코딩 화면), `run_bench.cmd -Plan p4`(약 6분 — 섬 사이 오가기). 결과 zip을 모두 보내 주세요 |
| 개발자가 "네 섬 측정"을 따로 부탁했다 | `BoKo_bench` 폴더의 **`run_bench_p5.cmd`** 를 두 번 클릭합니다(= `run_bench.cmd -Plan p5` — 약 40분, 섬 네 곳을 차례로 오가고 섬 지도를 넘겨 봅니다). 끝나면 `results` 폴더의 새 zip 하나를 보내 주세요 |
| 검은 창에 `SKIPPED` 가 보인다 | BoKo 게임이나 Godot이 켜져 있어 그 장면을 건너뛴 것입니다. 그 프로그램을 닫고 처음부터 다시 실행해 주세요 |
| 검은 창에 `LOAD_CONTROL_FAILED` 가 보인다 | 측정하는 동안 컴퓨터가 바빴다는 표시입니다(백신 검사·업데이트 등). 끝까지 기다렸다가 결과를 보내 주시고, 가능하면 다른 시간에 한 번 더 해 주세요 |

## 끝난 뒤 정리

- `BoKo_bench` 폴더와 zip 파일을 지우면 됩니다.
- 측정 중 그래픽 준비 파일이 `%APPDATA%\BoKo\shader_cache` 에 생길 수 있습니다. **BoKo 게임을 이 컴퓨터에서 쓴 적이 없다면**
  `%APPDATA%\BoKo` 폴더를 통째로 지워도 됩니다. 게임을 쓰고 있다면 `shader_cache` 폴더만 지우세요(아이의 저장은 그대로 둡니다).

---

## 개발자에게 — Phase 6 P6-M(2026-12-18): Core 0.3.1 새 zip · P6 측정(BENCH-05 `--p6`)은 macOS · Linux만

- **새 zip**: `BoKo_bench_windows_4f19a24.zip`(53,951,473 B · SHA-256 `f85cc64b67da8b43db6ea49738506712f74b6b25729b11071b1cc8f1112a7705`) — 커밋 `4f19a24`, 깨끗한 트리,
  `--step all`. 안의 계획(`-Plan all` 73번 · `run_bench_p5.cmd` 38번)과 런처는 P5 zip과 같다 — 바뀐 것은 게임(Core 0.3.1 — P6 다듬기 · 소리 · 접근성 · 새 화면)과
  PCK 안의 새 벤치 장면 `bench_p6.tscn`뿐. zip은 커밋하지 않는다(`build/windows_bench/`).
- **P6 측정(새)**: `--bench=BENCH-05 --p6=ui|status|music`(`tests/performance/bench/bench_p6.gd` 머리 주석 — UI-016 틀 기록 · 보코 상태 미리보기 열고 닫기 10번 ·
  음악 메모리). macOS · Linux = `tests/performance/launcher/run_matrix.sh --plan p6 --exe <벤치 빌드>`(5회 × Compact 1280x720 · Regular 1920x1080, 음악은 Regular — 25번) →
  정리 `python3 -I tools/performance/p6_tables.py <결과 폴더> --out <폴더>`. **Windows 런처(`run_bench.ps1`)에는 `-P6`를 넣지 않았다** — 기준 기기 P6 측정이 필요하면
  다음 단계에 런처를 더한다(메모 `PHASE6_NOTES_M.md`). M4 참고 첫 값: `2026-12-18_M4-DEV_P6_polish.md`.
- **확인하지 못한 것**: 이 zip의 `run_bench.ps1`·`run_bench.cmd`·`run_bench_p5.cmd`는 P5 zip과 같은 파일이고 이번에도 **PowerShell이 없는 Mac — 첫 Windows 실행이 첫 시험**이다.

## 개발자에게 — Phase 5 P5-M 고침(2026-12-12): 네 섬 오가기 · 부팅 · 섬 8개 지도(BENCH-05 · 08 · 03 — `-Plan p5`)

- **돌리기(한 줄)**: Windows = **`run_bench_p5.cmd` 두 번 클릭**(= `run_bench.cmd -Plan p5`) — 반복 r = 1~5마다 BENCH-05 네 월드 + 리허설 견본 `sky_garden` 한 바퀴씩 ·
  BENCH-08 discover·부팅(4개 모듈 `boot_real` · 5개 모듈 `boot_rehearsal`) · r ≤ 3이면 BENCH-03 섬 8개 월드맵 = **38번, 약 40분**(+ 조건 기다림). 기본 `-Plan all`(73번)에는
  넣지 않았다 — 보호자에게는 따로 부탁할 때만(`읽어주세요.txt` 4번). macOS·Linux = `tests/performance/launcher/run_matrix.sh --plan p5 --exe <벤치 빌드>`
  (창 1920x1080 + headless · 월드맵 1280x720 + 1920x1080 — 66번) → 정리 `python3 -I tools/performance/p5_tables.py <결과 폴더> --out <폴더>`(PT-01 묶음별 판정 ·
  PT-02 · 안개 · 부팅 · 월드맵 · 조건 표 · 줄인 원자료) · BENCH-03 프레임 표 = `summarize_bench.py`.
- **무엇을 재나**: BENCH-05 = `bench_worlds.tscn`(머리 주석 — 대상 월드 첫 진입 · 가장 큰·작은 보드 퍼즐 + 기준 해답 · 퍼즐에서 돌아옴 · 다음 스테이지 ·
  월드맵 · 지도 순서 다음 월드로 교차 진입, 정확 검사 = 앞 월드 경로 `has_cached` 거짓 · Core 재로드 0) · BENCH-08 = `bench_boot.tscn`(제품 조립 그대로 만든 새
  ModuleService의 `discover_all()` 냉·온 + 셸 부팅 boot_ms) · BENCH-03 = `bench_worldmap.tscn`(실제 4 + 견본 4 — 자동 배치 · 쪽 넘김). 견본 출처 =
  `tests/performance/fixtures/`(리허설 복사본 · `gen_perf_map.py`). M4 참고 첫 값: `2026-12-12_M4-DEV_P5_worlds.md`.
- **확인하지 못한 것**: `run_bench.ps1 -Plan p5`와 `run_bench_p5.cmd`는 **PowerShell이 없는 Mac — 첫 Windows 실행이 첫 시험**이다(사람이 문법만 보았다).
  같은 논리의 `run_matrix.sh --plan p5`(dry-run 66행 · 실제 66번)와 같은 PCK의 macOS 벤치 빌드로 세 벤치를 모두 돌렸다.

## 개발자에게 — Phase 4 P4-I2 고침(2026-12-08): W1 축약 전환 측정(BENCH-05 — PT-01 첫 판정)

- **W1 축약 돌리기(한 줄)**: Windows = `run_bench.cmd -Plan p4`(BENCH-05 × 5, 실행마다 새 프로세스, 외부 시간 제한 600 s — 기본 `-Plan all`의 마지막 5번) ·
  손으로 한 번 = `BoKo_bench.exe --fullscreen -- --bench=BENCH-05 --rep=1 --quality=low --bench-out=C:\bench_out` · macOS·Linux =
  `tests/performance/launcher/run_matrix.sh --plan p4 --exe <벤치 빌드>` → 판정 `python3 -I tools/performance/judge_perf.py pt01 <결과 폴더> --out <폴더>`.
- **무엇을 재나**(`tests/performance/bench/bench_transition.gd` 머리 주석): 제품 셸 + **실제 W1 모듈**(`res://modules` adventure_island)로 월드맵 → 허브
  (`world_enter_ms` 첫) → 퍼즐 s01(`stage_enter_ms` 첫 — 기준 해답 3배속 실행 → 보상) → 허브(`stage_exit_ms` = PT-01 ② 돌아온 재진입), 그 뒤 실행기 측정 창 =
  허브 체류(3 s + 30 s). 전환 연출 길이 = 제품 그대로. 결과 `transitions[]`(PERFORMANCE_PLAN §7.2)에 전환마다 ms·정확 검사(이전 월드 경로 캐시 잔존·Core 재로드)·
  전후 메모리·전환 중 최대 프레임·덮개 밖 끊김(> 100 ms) 수. 교차 진입(다른 월드에서)은 월드가 하나라 없다. 벤치 저장 = `user://bench/transition/`(실행마다
  비움 — 아이 저장과 따로).
- **판정**: `judge_perf.py pt01` — 예산은 `tests/performance/budgets.json` `transitions_ms`(world_enter 3000 · stage_enter 1500 · stage_exit 2000 ms — PERFORMANCE_PLAN §5.8 추정).
  RD-LOW(`-DeviceClass low`) 결과만 MET/NOT_MET, 그 밖 기기는 REFERENCE_ONLY. **P4는 게이트 아님**(PERFORMANCE_PLAN §10.1 — 기록·예산 대조 경고).
  M4 참고 첫 값: `2026-12-08_M4-DEV_P4_w1_transitions.md`.
- **확인하지 못한 것**: `run_bench.ps1 -Plan p4`(새 계획·`transition` 실행 이름·BENCH-05 시간 제한 600 s)는 PowerShell이 없는 Mac에서 사람이 문법만 보았다 —
  첫 Windows 실행이 첫 시험이다. 같은 논리의 `run_matrix.sh --plan p4`(dry-run)와 macOS 벤치 빌드(같은 PCK 내용)로 BENCH-05를 돌려 보았다. 벤치가 RSS를 재려고
  Windows에서 `tasklist`를 부른다(못 읽으면 `rss_mib: null` — 0이라 적지 않음).

## 개발자에게 — Phase 3 P3-M 고침(2026-12-07): 퍼즐 화면 측정(BENCH-01 실제 장면 · BENCH-09 PT-AB)

- **그때의 zip**: `BoKo_bench_windows_faeb934.zip`(2026-12-08 P3-K가 같은 절차로 커밋 `4844d64`에서(PCK `fd303eed…8b40`), 이어 P3-J2가 커밋 `0e175d9`에서 다시 만든 위 "이번에 받을 파일"이 대신한다 — `BoKo_bench.exe` 같은 바이트, `BoKo_bench.pck` SHA-256 `a5023a21…5db0` = 같은 커밋 macOS 벤치 빌드 PCK. 아래는 P3-M 때 기록: 깨끗한 커밋 `faeb934`에서 `--step fetch`(템플릿 tpz는 이전 작업자 사본을 APFS 복제로 재사용 — `SHA512-SUMS.txt`만 공식
  릴리스에서 새로 받음) → `verify`(SHA-512 일치) → `install` → `export`로 만듦, zip 안 7파일 `unzip -t` 이상 없음, `BoKo_bench.exe`는 옛 zip과 같은 바이트(공식
  템플릿 그대로), `BoKo_bench.pck` SHA-256 `bd511c99…bcdf` = 같은 커밋 macOS 벤치 빌드(`--step macos-local`) PCK와 같은 해시 — M4 참고 측정이 잰 게임 내용과 같다). 예전 `BoKo_bench_windows_56f8472.zip`에는 퍼즐 장면이 없다(P2 측정용 —
  `-Plan p2`와 같은 내용이므로 이미 받은 P2 결과는 그대로 쓴다).
- **기본 계획 `-Plan all`** = P2 계획(23번, 아래 "기본 계획") 다음 **P3 계획(45번)**: 반복 r = 1~5마다 BENCH-01 **실제 퍼즐 장면**(실사용 low, 방식 A·실행 중) ·
  BENCH-09 방식 A/B 번갈아 — 실행 중 low·medium 여유 측정(PT-AB Δ 판정 값) · 실행 중 low 실사용 · 편집만 low 여유 측정. 실행마다 새 프로세스·10 s 쉼·조건
  기다림은 P2와 같다. `-Plan p3`만 따로, `-Quick` = 각 1회(연습용). 실행 이름 `…-BENCH-09puzzleB_run-r3-headroom-fs-low`(`fs` = 기기 전체 화면).
- **퍼즐 실제 장면**(`tests/performance/bench/bench_puzzle.tscn` — 머리 주석): 제품 셸(main.tscn + App.boot, 프로필 bench, 저장 루트 `user://bench/puzzle/` — 아이
  저장과 따로) + 견본 모듈 `tests/performance/fixtures/modules/perf_worst`(16×16 · 높이 0~9 · 엔티티 128, 메커닉 18종) + 퍼즐 화면(BoardFrame SubViewport ·
  PuzzleStage · 실제 절차 보코 리그) + 300노드 무한 반복 프로그램 3배속(명령 한도 300에서 끝나면 다시 실행). 벤치가 화면의 실행 표시 반영·`tick`을
  프레임마다 직접 불러 `editor_ms`·`vm_sim_ms`를 잰다(제품에 퍼즐 계측 지점이 없어서 — 변경 요청 CR-M1). **방식 B는 비교용 Mock**(전체 화면 3D + 투영
  오프셋 — 제품이 아니다, PT-AB 비교에만).
- **받은 결과 요약**: P2와 같은 `summarize_bench.py`가 퍼즐 실행도 읽는다 — `tables.md`에 "퍼즐 실제 장면 — 프레임당 스크립트 비용" 표와 **"PT-AB 퍼즐 3D 배치
  A/B" 표**(Δ = (A p50 − B p50) / B p50, 여유 측정이 판정 값, 재검토 문턱 +10 %)가 생긴다. 이 표로 `docs/release/perf/<날짜>_RD-LOW-01_P3_puzzle_view_ab.md`
  (M4 참고 보고서 `2026-12-07_M4-DEV_P3_puzzle_view_ab.md`와 같은 꼴)를 쓰고 **RD-LOW에서 Δ ≥ +10 %면 ADR-0020을 다시 연다**(PERFORMANCE_PLAN §8 PT-AB).
- **확인하지 못한 것(P3-M)**: 새 `run_bench.ps1`(-Plan·퍼즐 인수)은 이번에도 PowerShell이 없는 Mac에서 문법·괄호만 사람이 보았다(같은 논리의 `run_bench.sh`·
  `run_matrix.sh --plan p3`은 시험 `test_bench_launcher.gd`로 확인). 퍼즐 장면의 Windows 실행은 첫 실행이 첫 시험이다 — macOS 벤치 빌드(같은 커밋 PCK)로는
  돌려 보았다(`PHASE3_NOTES_M.md`).

## 개발자에게 (P2-D · Queen · Phase 2 수정 라운드 FX2-2)

- **zip을 다시 만들어야 한다(수정 라운드 뒤)**: P2-D의 `BoKo_bench_windows_1a44d25.zip`(커밋 `1a44d25`, 42,281,667 B, SHA-256
  `90dcd8b548002c6cd7f37272cb24d0f04ba823ded4af6e1a828e3e876811bc2f`)에는 **옛 `run_bench.ps1`**(조건을 기록만 함 — 기다림·건너뜀·"부하 통제
  실패" 표시 없음, BENCH-00 1회)과 **옛 벤치 실행기**(빌드 출처를 인수로만 — build_info.json을 읽지 않음)가 들어 있다. 사용자에게 건네기 전에
  병합된 깨끗한 커밋에서 `tools/development/build_windows_bench.sh --step export`로 새로 만들고, 위 "이번에 받을 파일"에 새 이름·크기·SHA-256을 적는다.
  (참고 — 옛 zip 안: `BoKo_bench.exe` 109,268,480 B `d34d36f3…0562` = 공식 windows_release_x86_64 템플릿 그대로, 템플릿 tpz SHA-512 공식 대조 일치.)
  → **다시 만듦(2026-12-05, P2-M)**: 커밋 `56f8472`(main, 깨끗함)에서 `--step fetch`(템플릿 tpz는 이전 작업자가 받은 사본을 APFS 복제로 재사용 —
  다시 내려받지 않음, `SHA512-SUMS.txt`만 공식 릴리스에서 새로 받음) → `--step verify`(SHA-512 공식 값과 일치) → `--step install` → `--step export`.
  결과 `build/windows_bench/BoKo_bench_windows_56f8472.zip`(git 제외) 42,309,039 B · SHA-256 `43beedd8…9e254`. zip 안 `BoKo_bench.exe`는 옛 zip과
  같은 바이트(`d34d36f3…0562` — 공식 템플릿 그대로), `BoKo_bench.pck` 4,430,780 B `01121fcc…8e64` = 같은 커밋의 macOS 벤치 빌드 PCK와 같은 해시
  (M4 다시 측정 `P2_M4_2026-12-05.md`가 잰 게임 내용과 같다), `run_bench.ps1`·`.cmd`는 수정 라운드 도구(CRLF). 기록 `PHASE2_NOTES_M.md`.
- **만드는 법**: 저장소에서 `tools/development/build_windows_bench.sh`(macOS·Linux) — 공식 Godot 4.7.2 내보내기 템플릿을 격리 폴더
  `build/godot_templates/`에 내려받아 공식 `SHA512-SUMS.txt`와 대조한 뒤(전역 Godot 폴더는 쓰지 않음) `bench_windows` 프리셋으로 내보낸다.
  순서: `--step fetch` → `--step verify` → `--step install` → `--step export`(또는 `--step all`). 이미 받은 템플릿은 다시 받지 않는다.
  결과 `build/windows_bench/BoKo_bench_windows_<커밋>.zip` = 폴더 `BoKo_bench/`에 `BoKo_bench.exe`·`BoKo_bench.pck`·`override.cfg`·
  `run_bench.cmd`·`run_bench.ps1`·`읽어주세요.txt`·`build_info.json`(파일별 SHA-256·커밋·dirty). **커밋된 깨끗한 트리에서 만든 zip만**
  측정에 쓴다(`build_info.json` `git_dirty: false` — PERFORMANCE_PLAN MC-6).
- **빌드 출처(수정 라운드 B-08)**: 벤치 실행기가 실행 파일 옆 `build_info.json`을 **직접 읽어** 결과 `build`에 커밋·dirty·`pck_sha256`과
  `source: "build_info.json"`을 싣는다. `run_bench.ps1`은 그 파일을 결과 폴더(세션)에 복사만 하고 커밋·dirty를 인수로 넘기지 않는다
  (`-Commit`·`-Dirty`를 주면 그 값 — `source: "args"`). 아무것도 없으면 `git_commit: "unknown"`·`git_dirty: null`(깨끗하다고 적지 않는다).
- **시작 씬**: 공식 **릴리스** 템플릿은 명령줄 씬 경로·`--main-pack`·`--path`를 거부한다(`disable_path_overrides` — P2-C 실측). 그래서
  실행 파일 옆 `override.cfg`가 시작 씬을 벤치 실행기(`res://tests/performance/bench/bench_runner.tscn`)로 바꾼다. `--bench=` 인수 없이
  `BoKo_bench.exe`를 열면 보통 게임으로 넘어간다(HANDOFF).
- **손으로 한 번 돌리기**: `BoKo_bench.exe --fullscreen -- --bench=BENCH-02 --rep=1 --quality=low --bench-out=C:\bench_out`
  (인수 전체: `bench_runner.gd` 머리 주석). 결과 `<run_id>.json` = `boko.perf_result` v1(PERFORMANCE_PLAN §7.2).
- **기본 계획**(`run_bench.ps1` — 수정 라운드): (BENCH-00 · **BENCH-02 허브 = 조립된 시험 허브 실제 장면**(`--scene=res://tests/performance/bench/bench_hub.tscn`)
  · BENCH-01 대리 · BENCH-02 대리 번갈아) × 5(실사용 측정 — vsync 켬, 60 FPS 상한, 품질 low — PERFORMANCE_PLAN §3.2 설정당 5회) → BENCH-02 허브
  여유 측정 3회(vsync 끔·상한 없음 — PT-06 ①) = 23회 약 25분(+ 조건 기다림). 결과 폴더 이름의 `BENCH-02hub`가 실제 장면, `BENCH-02`가 대리 장면이다.
  `-Quick` = 4장면 각 1회(반복 수 미달 — 요약이 "반복 수 미달"로 표시, 연습용). 세션 폴더에 `plan.json`(계획 반복 수). 실행마다 새 프로세스,
  실행 사이 10 s 쉼(MC-4), 바깥 표본 1 s(WorkingSet64·TotalProcessorTime·GPU 3D 엔진 사용률 — WMI
  `Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine`, 한국어 Windows에서 성능 카운터 이름이 번역되므로 Get-Counter 경로를 쓰지 않음),
  외부 시간 제한 120 s. 품질 medium·high·배율 스윕·냉/온시작은 이 계획에 없다(측정 기록에 "미측정 — Windows 기본 계획 밖"으로 남긴다).
- **측정 조건(수정 라운드 E-7·B-10 — PERFORMANCE_PLAN §3.1)**: 실행마다 시작 전에 MC-1(다른 `BoKo*`·`Godot*` 프로세스 0)과 MC-2(10 s 평균 CPU
  사용률 ≤ `-LoadMaxPct` 15 %)를 보고, 맞을 때까지 `-McPollS` 10 s마다 다시 보며 최대 `-McWaitS` 300 s 기다린다(MC-2 한 번 확인 ≈ 10 s).
  그래도 MC-1이 안 맞으면 그 실행을 **시작하지 않고** `skipped.json`(`result: SKIPPED`)만, MC-2만 안 맞으면 측정하되 `conditions.json`
  `load_control_failed: true`(요약 줄 `mc2=LOAD_CONTROL_FAILED(…)`). `conditions.json` 칸: `other_godot_processes`·`process_count_method`·`mc1_ok`·
  `cpu_load_pct_10s_before`·`load_max_pct`·`load_ok`·`load_control_failed`·`mc_waited_s`·`mc_wait_limit_s`·`power`·`logical_cpus`·`recorded_at_utc`
  (v0.5.2 PERFORMANCE_PLAN §2.3 정리 — Windows는 `mc2_metric` 칸 없이 늘 CPU 10 s. macOS·Linux `run_bench.sh`의 칸·인수 `--cpu-max-pct`·`--cpu-sample-s`·`--load-max`는
  PERFORMANCE_PLAN §2.3). **주기**: 한 번 보는 데 표본 10 s + 쉼 `-McPollS` 10 s = 20 s(§3.1 "10 s마다"와 다름 — Queen D-065 Q18 (b): 이미 만든 zip을 다시
  만들지 않게 그대로 두고 P7 RD-LOW 측정 전에 함께 고친다).
- **장면 내용**: BENCH-01(퍼즐 — BoardView는 P3)은 **대리 장면**(`settings.content = "standin"`), BENCH-02는 두 가지 —
  **허브 실제 장면**(`settings.content = "scene:res://tests/performance/bench/bench_hub.tscn"` — 시험 허브 지형·P2-A 소품·보코·NPC 2 절차 리그,
  보코가 섬을 달리며 점프하는 대본, 효과음 없음)과 대리 장면(`standin` — 소품 25 % 더·NPC 8). 보고서에서 둘을 섞지 않는다.
- **받은 결과 가져오기(개발자)**: ① 사용자에게 받은 `BoKo_bench_results_<stamp>.zip`을 `build/perf/incoming/`(git 제외)에 둔다
  ② `unzip -q build/perf/incoming/BoKo_bench_results_<stamp>.zip -d build/perf/incoming/<stamp>` ③ 폴더마다 `<run_id>.json`(boko.perf_result v1)·
  `conditions.json`·`rss.csv`·`cpu.csv`·`gpu_util.csv`·`stdout.log`/`stderr.log`(건너뛴 실행은 `conditions.json`·`skipped.json`만), 세션 폴더에
  `device.json`·`summary.txt`·`plan.json`·`build_info.json`이 있는지 본다 ④ 판정용 보관본 = `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P2/`
  (PERFORMANCE_PLAN §7.3 — 크면 `frame_ms`만 남긴 사본 + 원본 zip SHA-256) ⑤ 요약 = `python3 -I tools/development/summarize_bench.py
  build/perf/incoming/<stamp> <출력 폴더>`(summary.json·runs_reduced.json·tables.md). 수정 라운드 뒤 이 도구는 Windows 세션을 그대로 읽는다:
  `proc_cpu_pct_norm` = ÷ **측정한 기기의** 논리 코어 수(결과 `device.threads`, 없으면 세션 `device.json` — 요약하는 Mac의 코어 수가 아니다, B-03),
  MC-2 = `cpu_load_pct_10s_before` ≤ 15, GPU 사용률(프로세스별)은 0을 연달아 내면 "미측정", 반복 수·편차(모든 설정)·조건·빌드 출처를
  `tables.md` "측정 품질 점검(자동)" 절에 적는다 ⑥ `MEASUREMENT_FORM.md`를 복사해 `docs/release/perf/<YYYY-MM-DD>_<device_id>_P2.md`로 —
  양식 머리의 "채우는 규칙"대로(품질 문장은 도구 출력 그대로, 미측정 행을 지우지 않음).
- **가장 먼저 볼 것**: `gpu_timer_supported`(Windows 네이티브 opengl3에서 GPU 타이머가 값을 주는지 — U-PP-14, PERFORMANCE_PLAN F4-E1 후속)와
  `device.rendering_driver`(opengl3인지, ANGLE로 대체됐는지).
- **이 Mac(M4)에서 다시 잴 때**(참고 — Windows 절차와 같은 도구): `tools/development/build_windows_bench.sh --step macos-local`(build_info.json까지 —
  깨끗한 커밋에서) → `build/macos_bench_local/run_matrix.sh --exe build/macos_bench_local/BoKo_bench --device-id M4-DEV --device-class ref_dev`
  (계약 반복 수 그대로 146회 약 2시간 + 조건 기다림, 중간에 멈추면 `--resume <세션>`) → `summarize_bench.py <세션> <출력>` → 같은 양식.
- **확인하지 못한 것(정직하게)**: 수정 라운드의 `run_bench.ps1`(조건 기다림·건너뜀·plan.json·build_info 복사)은 **PowerShell이 없는 Mac에서
  문법·괄호 균형만 사람이 검토**했다 — 같은 논리를 `run_bench.sh`에 넣고 시험(`tests/unit/tools/test_bench_launcher.gd`)으로 확인했을 뿐,
  ps1 자체는 첫 Windows 실행이 첫 시험이다(PHASE2_NOTES_FX2). 옛 zip은 macOS에서 만들었고 **Windows에서 실행해 보지 않았다**(기기 없음). 코드가 같은 커밋(`f225c56` — 옛 zip과
  차이는 디버그 오버레이 F3 연결뿐)의 macOS 벤치 빌드(`--step macos-local` — 공식 macOS 릴리스 템플릿 + `--export-pack bench_macos` + `override.cfg`)로 허브 실제 장면·대리 장면·BENCH-00을
  모두 돌렸다(M4 측정 — `P2_M4_2026-11-30.md`). P2-C 때는 실행기·결과 파일·HANDOFF를 같은 방법으로 확인했다(PHASE2_NOTES_C). `run_bench.cmd`는 바꾸지 않았다.
  Windows에서 GUI 프로그램의 표준 출력 리디렉션이 비어 있을 수 있다(결과 판정은 `<run_id>.json`만 쓰므로 영향 없음).

# BoKo 성능 측정 — Windows PC에서 사람이 직접 실행하는 방법 (보호자용 안내 · Phase 7 판)

> 이 글은 **Claude Code 세션 없이 사람이 직접** 측정하고, 결과를 **USB로** 개발자의 맥에 넘길 때 따라 하는 안내입니다(Queen D-129 Q-S-9).
> 그 PC의 Claude Code 세션이 따라 하는 지시서는 `docs/release/perf/RD_SESSION_GUIDE.md`이고, **측정 계획 · 명령 · 결과 이름은 그 지시서와 같습니다**.
> 세션이 결과를 올리지 못했을 때(개인 정보 검사에 걸림 · push 실패)도 이 글의 "7. 결과 넘기기(USB)"를 씁니다.
> 개발자용 설명은 맨 아래 "개발자에게"에 따로 있습니다.
> 고친 이력: 초안 P2-C(2026-11-30) → P2-D · Phase 2 수정 라운드 · P3-M · P4-I2 · P5-M · P6-M(측정 계획 `run_bench.cmd` 73번 · `run_bench_p5.cmd` 38번 — 아래 "개발자에게"에 그대로 남김)
> → **P7-K(2026-12-19) — Phase 7 판**: 측정 계획 넷(`smoke` · `p7` · `soak` · `compat`)과 `.cmd` 넷, 결과 이름 `<날짜>_<기기>_P7_<계획>_<커밋>`, 끝 요약 줄 `RD_RESULT`, 측정용 사용자 폴더 격리.
> Windows 기기에서 아직 아무도 따라 해 보지 않았습니다(런처는 Linux 컨테이너의 PowerShell 7에서 가짜 실행 파일로 흐름만 확인 — Windows 실행이 아님). 처음 실행하신 분의 경험으로 고칩니다.

**이번에 받을 파일**: `BoKo_bench_windows_<커밋 7자리>.zip` — 이름 · 크기 · SHA-256은 **단계 1.5에서 Queen이 zip을 만든 뒤** 여기와 `RD_SESSION_GUIDE.md` 2절 표에 적습니다(아직 없음).
이 판의 zip인지는 압축을 푼 폴더에 **`run_bench_smoke.cmd`** 가 있는지로 알 수 있습니다. 그 앞 zip(`BoKo_bench_windows_4f19a24.zip` — P6-M, 53,951,473 B ·
SHA-256 `f85cc64b67da8b43db6ea49738506712f74b6b25729b11071b1cc8f1112a7705`)에는 Phase 7 계획이 없고 런처 결함(아래 "개발자에게 — P7-K")이 있어 **쓰지 않습니다**.
— 받은 파일이 맞는지 확인(선택): 파일이 있는 폴더 주소창에 `powershell` 입력 → Enter → `Get-FileHash <zip 이름>` → 적힌 SHA-256과 같으면 맞음(대소문자 상관없음).

## 이 프로그램은 무엇인가요?

BoKo 게임이 **이 컴퓨터에서 얼마나 부드럽게 움직이는지** 재는 측정용 프로그램입니다. 게임 장면 몇 가지를 정해진 순서로 보여 주면서
화면이 1초에 몇 번 바뀌는지, 컴퓨터가 얼마나 바쁜지, 메모리를 얼마나 쓰는지를 기록합니다.

- **인터넷에 연결하지 않습니다.** 결과는 이 컴퓨터의 폴더에만 저장됩니다.
- **아이의 게임 저장 파일을 건드리지 않습니다.** 측정용 사용자 폴더는 압축을 푼 폴더 안 `bench_home`에 잠깐 만들었다가 끝나면 지웁니다.
- 아무것도 설치하지 않습니다. 압축을 푼 폴더 하나만 쓰고, 끝나면 그 폴더를 지우면 됩니다.

## 준비물

| 무엇 | 설명 |
|---|---|
| Windows 10 또는 11 (64비트) PC | 측정하기로 한 저사양 PC(기준 기기 RD-LOW-01) |
| 위 zip 파일 | 개발자에게 받은 파일 — USB 메모리로 옮깁니다 |
| 시간 | `smoke` 약 10~15분 · `p7` 약 3~4시간 · (부탁받은 때만) `soak` 약 2시간 10분 · (선택) `compat` 약 20분. 날을 나눠도 됩니다 — 계획 하나는 한 번에(중간에 멈추면 다음에 처음부터) |
| (노트북이면) 전원선 | 배터리로 재면 결과가 달라집니다 |
| USB 메모리 | 결과를 개발자의 맥으로 옮길 때 |

## 따라 하기

### 1. 압축 풀기

1. 받은 zip 파일을 마우스 오른쪽 단추로 클릭 → **속성 → 아래쪽 "차단 해제"에 체크 → 확인**("차단 해제" 칸이 없으면 넘어가세요).
2. zip 파일을 마우스 오른쪽 단추로 클릭 → **"압축 풀기…"** → 위치를 **`C:\BoKo_bench`** 처럼 짧은 곳으로(공백 · 한글 · OneDrive 바탕 화면 폴더는 피해 주세요) → "압축 풀기".
   `C:\BoKo_bench` 안에 `run_bench_smoke.cmd`가 보이면 됩니다(`C:\BoKo_bench\BoKo_bench\` 안에 있으면 그 안쪽 폴더를 씁니다).
   (zip 파일 안을 열어 본 채로 실행하면 동작하지 않습니다 — 꼭 압축을 풀어 주세요.)

### 2. 측정 전에

- 다른 프로그램(인터넷 창, 게임, 동영상)을 모두 닫아 주세요. **BoKo 게임이 켜져 있으면 꼭 닫아 주세요** — 켜져 있으면 측정을 시작하지 않습니다.
- 노트북이면 전원선을 꽂아 주세요. 전원 모드는 평소 그대로 두세요(바꾸지 않습니다).
- 화면 보호기 · 절전 · 화면 잠금을 잠시 끄고, Windows 업데이트를 잠시 멈춰 주세요(`soak`는 꼭).
- 측정 중에는 **마우스와 키보드를 만지지 마세요.** 중간에 꼭 멈춰야 하면: 게임 화면에서 **Alt + F4**, 바로 검은 창도 닫으세요.

### 3. 연기 시험 `smoke` (약 10~15분)

1. `C:\BoKo_bench` 안의 **`run_bench_smoke.cmd`** 를 두 번 클릭합니다.
2. 파란 창 **"Windows의 PC 보호"** 가 뜨면: **"추가 정보"** → **"실행"**(정식 서명이 없는 시험용 프로그램이라 Windows가 한 번 확인합니다. 백신이 물으면 "허용").
3. 화면 전체가 메뉴 · 섬 · 블록 코딩 화면 · 섬 지도로 8번 바뀝니다(블록 코딩 화면은 두 번 — 두 번째에는 큰 "새 블록" 카드가 떴다가 저절로 닫힙니다). 장면마다 시작 전에 약 10초 동안 컴퓨터가 얼마나 바쁜지 잽니다(바쁘면 최대 5분 기다림 — 검은 창에 변화가 없어도 정상).
4. 끝나면 검은 창 맨 아래에 이런 줄이 나옵니다(같은 줄이 결과 폴더 `rd_result.txt`에도):
   `RD_RESULT: plan=smoke name=… runs=8 completed=8 failed=0 … home=isolated userdir=BoKo_bench card=ok … check=ok`
   - 줄 끝이 **`check=ok`** 이면 다음(4단계)으로 갑니다.
   - `check=` 뒤가 `ok`가 아니면 **멈추고** 이 결과만 7단계로 넘겨 주세요. 뜻: `failed` 실행 실패 · `skipped` BoKo/Godot이 켜져 있었음 · `missing` 중간에 멈춤 · `driver` 그래픽이 호환 경로로 바뀜 · `rss` 메모리 칸이 빔 · `footprint` 혼자 쓴 메모리 칸이 빔 · `drawn` 화면이 가려지거나 잠김 · `home` 측정용 사용자 폴더가 따로 만들어지지 않음.
   - 모델명(제조사 · 기종)을 결과에 적어도 된다고 하셨으면: 폴더 주소창에 `cmd` → Enter → `run_bench_smoke.cmd -RecordModel` → Enter로 돌립니다(적지 않는 것이 기본입니다).

### 4. 본 측정 `p7` (약 3~4시간)

1. **`run_bench_p7.cmd`** 를 두 번 클릭합니다(140번 측정 — 퍼즐 · 섬 · 섬 지도 · 메뉴를 품질 · 배율 · 창 크기를 바꿔 가며, 섬 네 곳 오가기, 부팅, 모달 열기).
   어떤 때는 화면이 작은 창(1280×720)으로 나옵니다 — 정상이에요. 퍼즐 화면에 큰 "새 블록" 카드가 떴다가 저절로 닫히는 것도 정상이에요(카드가 열린 화면과 닫힌 화면을 둘 다 잽니다).
2. 그동안 컴퓨터를 쓰지 않습니다. 끝나면 3단계 4번처럼 `RD_RESULT` 줄을 봅니다.

### 5. (부탁받은 때만) 장시간 `soak` · (선택) 호환 `compat`

- **`run_bench_soak.cmd`** — 약 2시간 10분. 섬 오가기를 2시간 동안 되풀이합니다. 시작 전에 2단계(절전 · 화면 보호기 · 잠금 끄기, 업데이트 멈춤)를 꼭 해 주세요. 밤에 돌려도 됩니다.
- **`run_bench_compat.cmd`** — 약 20분. 그래픽 경로 두 가지를 번갈아 잽니다. 이 계획만은 `driver=opengl3_angle,opengl3`가 정상입니다.

### 6. (선택) 화면 배율 스크린샷

1. 설정 → 시스템 → 디스플레이 → **배율**을 125 %로 바꿉니다(가능하면 로그아웃했다가 다시 로그인).
2. 폴더 주소창에 `cmd` → Enter → `run_bench_smoke.cmd -Screenshots` → Enter. 실행마다 **게임이 자기 화면만** `screen.png`로 저장합니다(바탕 화면 · 작업 표시줄 · 다른 창은 찍히지 않습니다).
3. 150 %로 한 번 더. 끝나면 **원래 배율로 되돌립니다.** 어느 결과가 125 % · 150 %인지 적어 두세요(결과 이름 끝이 `-2` · `-3`).

### 7. 결과 넘기기 (USB)

1. `C:\BoKo_bench\results` 폴더 안에 계획마다 **폴더 하나와 같은 이름의 zip 하나**가 생깁니다:
   `<날짜>_RD-LOW-01_P7_<계획>_<커밋>`(예 `2026-12-20_RD-LOW-01_P7_smoke_1a2b3c4` — 같은 날 다시 돌리면 끝에 `-2`).
2. 그 **zip 파일들**(적어 둔 메모가 있으면 메모도)을 USB 메모리에 복사합니다. 크기는 `smoke` 약 1 MB 이하(맥 리허설 결과 폴더 0.7 MB), `p7` 약 수십 MB(추정 — 개발자 메모 `PHASE7_NOTES_K.md`).
3. 개발자의 맥에서 BoKo 저장소 폴더 안 **`build/perf/incoming/`** 에 넣습니다(개발자가 합니다).
4. 검은 창은 아무 키나 누르면 닫힙니다.

## 결과 파일에 들어 있는 것

| 들어 있음 | 들어 있지 않음 |
|---|---|
| 측정 수치(화면이 바뀐 간격, 바쁜 정도, 메모리), 게임 출력 기록 | 컴퓨터 이름, 사용자(로그인) 이름, 사용자 폴더 경로가 든 기록(측정용 폴더는 `C:\BoKo_bench` 아래) |
| 부품 정보: CPU · 그래픽 카드 이름과 드라이버 버전, 메모리 크기, 저장 장치 종류, 화면 해상도 · 배율, Windows 버전, 노트북인지 | **제조사 · 모델 이름**(`-RecordModel`을 붙였을 때만 들어감) |
| 측정 직전 컴퓨터가 얼마나 바빴는지, 전원선 연결 여부 | 다른 프로그램 · 파일 목록, 사진 · 문서, 아이의 게임 기록, 인터넷 주소, 위치 |
| (`-Screenshots`일 때만) 게임 화면 그림 | 바탕 화면 캡처 |

## 잘 안 될 때

| 이런 일이 생기면 | 이렇게 해 보세요 |
|---|---|
| 검은 창에 "BoKo_bench.exe 를 찾지 못했어요"가 나온다 | zip 안에서 바로 실행한 경우입니다. 1단계처럼 **압축을 푼 폴더**에서 다시 실행해 주세요 |
| 검은 창이 잠깐 떴다가 바로 사라진다 | 1단계 1번 "차단 해제"를 하고 다시 해 보세요. 그래도 안 되면 `results` 폴더가 있는지 보고, 있으면 그 안의 것을 모두 USB로 넘겨 주세요 |
| 화면이 검게만 보이거나 깜박이다 멈춘다 | 그래픽 드라이버 문제일 수 있습니다. 끝날 때까지(또는 5분) 기다린 뒤 결과를 넘겨 주세요 — 그 기록도 도움이 됩니다 |
| 백신이 파일을 지웠다 | 백신의 "검역소/격리"에서 복원하고 허용해 주세요. 어렵다면 개발자에게 알려 주세요 |
| 검은 창에 `SKIPPED` 가 보인다 | BoKo 게임이나 Godot이 켜져 있어 그 장면을 건너뛴 것입니다. 그 프로그램을 닫고 처음부터 다시 실행해 주세요 |
| 검은 창에 `LOAD_CONTROL_FAILED` 가 보인다 | 측정하는 동안 컴퓨터가 바빴다는 표시입니다(백신 검사 · 업데이트 등). 끝까지 기다렸다가 결과를 넘겨 주시고, 가능하면 다른 시간에 한 번 더 해 주세요 |
| `p7`을 한 번에 돌릴 시간이 없다 | 다른 날 처음부터 돌려 주세요(이어 돌리기는 없습니다). 멈춘 결과도 넘겨 주세요 — 실패도 기록입니다 |

## 끝난 뒤 정리

- `C:\BoKo_bench` 폴더와 zip 파일을 지우면 됩니다. Phase 7 계획(`run_bench_smoke` · `p7` · `soak` · `compat`)은 `%APPDATA%\BoKo`에 아무것도 남기지 않습니다(벤치의 사용자 폴더 이름은 `BoKo_bench`이고, 측정용 폴더 `C:\BoKo_bench\bench_home`은 계획이 끝날 때 지워집니다). 혹시 `%APPDATA%\BoKo_bench` 폴더가 생겼다면 통째로 지워도 됩니다 — 아이의 저장이 아닙니다.
- 옛 계획(`run_bench.cmd` · `run_bench_p5.cmd` — 개발자가 따로 부탁할 때만)은 그래픽 준비 파일을 `%APPDATA%\BoKo\shader_cache`에 남길 수 있습니다. **BoKo 게임을 이 컴퓨터에서 쓴 적이 없다면**
  `%APPDATA%\BoKo` 폴더를 통째로 지워도 됩니다. 게임을 쓰고 있다면 `shader_cache` 폴더만 지우세요(아이의 저장은 그대로 둡니다).

---

## 개발자에게 — Phase 7 P7-K(2026-12-19): 계획 넷 · 결과 이름 · `RD_RESULT` · 사용자 폴더 격리 · 옛 ps1 결함

- **계획(PERFORMANCE_PLAN v0.6.0 §2.4 — sh · ps1 같은 실행 목록 · 같은 실행 이름)**:

| 계획 | Windows | macOS · Linux | 실행 수 |
|---|---|---|---|
| `smoke` | `run_bench_smoke.cmd` = `run_bench.ps1 -Plan smoke` | `run_matrix.sh --plan smoke --exe <벤치 빌드>` | 8(BENCH-01 카드 열림 · 닫힘) |
| `p7` | `run_bench_p7.cmd` = `-Plan p7 [-Cards "open,closed"]` | `--plan p7 [--p7-cards "open closed"]` | 140(카드 하나만이면 112) |
| `soak` | `run_bench_soak.cmd` = `-Plan soak [-SoakS 7200] [-SoakLaps N] [-SoakPass stages]` | `--plan soak [--soak-s 7200] [--soak-laps N] [--soak-pass stages]` | 1(2시간 바퀴 또는 `stages` = 44스테이지 메모리 패스 — 부탁받은 때만) |
| `compat` | `run_bench_compat.cmd` = `-Plan compat [-Drivers "opengl3_angle,opengl3"]` | `--plan compat [--drivers "opengl3_angle opengl3"]` | 14 |

  더한 인수(ps1 / sh): 창 `-Window fs|WxH` / `--p7-window`(기본 `fs` = `--fullscreen`, 태그 첫 조각 `fs`) · `-SmallWindow` / `--p7-small-window` · `-P6Window` / `--p7-p6-window`(기본 1280x720) · 허브 `-HubWorld` / `--hub-world`(기본 `robo_factory`) ·
  `-RedrawCounters` / `--redraw-counters`(진단 전용 — 판정 표에서 빠짐) · `-Screenshots` / `--screenshots` · `-RecordModel`(ps1만 — 모델명 동의) · `-KeepHome`(ps1 — `bench_home` 남김) · `-DryRun` / `--dry-run` · `-PauseS`.
  ps1 `-DryRun`의 계획 줄은 `run_matrix.sh --dry-run`과 **바이트까지 같다**(네 계획 모두 — Linux 컨테이너 PowerShell 7.4에서 대조, `PHASE7_NOTES_K.md`).
- **결과(§7.3)**: `results\<결과 이름>\`(`plan.json` · `summary.txt` · `rd_result.txt` · `runs\<stamp>\{device.json, build_info.json, <run_id>\…}`) + `results\<결과 이름>.zip`.
  결과 이름 `<YYYY-MM-DD>_<DeviceId>_P7_<plan>_<commit7>`(commit7 = `-Commit` 또는 실행 파일 옆 `build_info.json`, 같은 날 다시 → `-2`). 실행 폴더에 `run_env.json`(사용자 폴더 이름 · 격리 여부 · 창 · 드라이버 인수 · 계수기).
  맥에서: zip을 `build/perf/incoming/`에 풀고 `python3 -I tools/development/summarize_bench.py build/perf/incoming/<결과 이름> <출력>`(실제 월드 허브 · 메뉴 이름, 드라이버별 설정, 계수기 진단 표).
- **끝 요약 줄**: `RD_RESULT: plan= name= runs= completed= failed= skipped= timeout= missing= load_failed= driver= gpu_timer= rss= footprint= drawn= errors= home= userdir= card= zip= check=` — 실행기 끝 줄
  (`BOKO_BENCH RESULT … frames= gpu_timer= drawn= driver=`)과 런처 파일만 읽는다(결과 JSON을 풀지 않음). 칸 뜻 = `RD_SESSION_GUIDE.md` 4절 표.
- **사용자 폴더 1차 — 벤치 `override.cfg`(Queen D-134 Q-K-1)**: `build_windows_bench.sh`가 쓰는 `override.cfg`(실행 파일 옆)에 `config/custom_user_dir_name="BoKo_bench"` — 제품은
  `project.godot` `BoKo`. 실행기는 결과 `user_dir` = {`name`, `path`(앞부분 `%APPDATA%` · `~` — 사용자 이름 없음)}과 끝 줄 `userdir=<이름>`을 쓰고, 끝 요약 줄 `userdir=`가 `BoKo_bench`가 아니면
  `check=userdir`. 맥 실측(M4 · 에디터 실행 파일 + 같은 PCK `--main-pack` — PCK 옆 `override.cfg`): `user://` = `~/Library/Application Support/BoKo_bench`, 그 줄을 뺀 대조 = `…/BoKo`
  (`PHASE7_NOTES_K.md` 4.8절 — 공식 릴리스 템플릿 실행 파일 실측은 아님. Windows는 첫 `smoke`의 `userdir=BoKo_bench`로 확인).
- **사용자 폴더 둘째 안전장치 — 격리(ps1)**: 실행마다 `Start-Process` 직전에 이 PowerShell의 `APPDATA`를 `<exe 폴더>\bench_home\<결과 이름>\<home>`으로 바꾸고 직후 되돌린다(자식만 그 값을 물려받음).
  게임은 `use_custom_user_dir` → `%APPDATA%\BoKo_bench`(벤치 빌드)를 쓴다 — **Windows Godot이 `APPDATA` 환경 변수를 따른다는 것은 추정**(엔진 소스 기억 — 확인은 `smoke`의
  `home=isolated`). 안 따르면 `home=shared` · `check=home`으로 멈춘다(냉시작이 새 폴더가 아니어서 — 아이 저장은 1차로 따로). `LOCALAPPDATA`는 건드리지 않는다.
  격리 확인 = 실행 뒤 `bench_home\…\<home>` 안에 `BoKo_bench`(옛 빌드 `BoKo`) 폴더가 생겼나.
- **퍼즐 카드(Queen 결정 P7-O1 Q-O1-1 · BUG-0090)**: 견본 스테이지 `perf_worst.s01`은 새 블록 카드(블록 21종)를 띄운다 — P3~P6 BENCH-01 · 09 값은 카드가 열린 화면이었다.
  실행기 인수 `--card=open|closed`(기본 open — 옛 값과 이어서), 런처 `--card closed`(sh) · 종류 조각 끝 `_closed`. closed = 측정 창 전에 카드의 「알았어!」 단추(`pressed` — 아이가 누르는 것과
  같은 처리 길)로 닫음. 두 쪽 모두 화면을 열기 전에 그 스테이지 블록을 벤치 저장의 "본 블록"에서 빼서 카드가 늘 뜨게 한다. 결과 `content_stats.card` · `card_open_at_ready` ·
  `card_close` — 요약 도구는 카드 닫힘을 다른 설정("· 카드 닫힘")으로 묶고, 설정과 카드 상태가 다르면 점검 칸에 "카드 상태 다름". p7 = ① BENCH-01 · ④ BENCH-09 줄마다 open 바로 뒤
  closed(② 스윕 · ③ medium · ⑧ 작은 창은 open만 — D-134 Q-K-4), smoke = BENCH-01 open · closed 1번씩(Q-K-5). 실행기 끝 줄 `card=<요청>:<open|shut>` → 끝 요약 줄 `card=ok|wrong:<n>`.
- **footprint 열(PERFORMANCE_PLAN v0.6.1 · Queen D-131 · BUG-0094)**: `rss.csv` = `t_s,rss_kib,peak_kib,footprint_kib`(ps1 — `PrivateMemorySize64`, 1 s마다) ·
  `t_s,rss_kib,footprint_kib`(sh — macOS `footprint -f bytes -p`의 phys_footprint · Linux `RssAnon + VmSwap`, 기본 1 s마다 — `--footprint-every-s N`이면 N s마다). 못 읽으면 빈 칸.
  `summarize_bench.py` = 실행마다 `footprint_peak_mib` · "메모리 — RSS · footprint 최대" 표. 끝 요약 줄 `footprint=ok|empty:<n>`.
- **MC 주기 10 s(§2.3 v0.6.0)**: `Wait-Conditions`가 잰 10 s 표본을 쉼에서 뺀다(전에는 표본 10 s + 쉼 10 s = 20 s). 옛 계획에도 적용.
- **옛 ps1 결함(P7-K가 찾아 고침)**: PowerShell 변수 이름은 대소문자를 가리지 않아, 계획 목록 `$plan = New-Object List[object]`가 `[string]$Plan` 매개변수에 들어가 **빈 문자열**이 되었다 → 바로 다음 줄의 계획 검사에서 늘 "-Plan 은 all, p2, p3, p4, p5 중 하나예요."로 끝났다(어떤 `-Plan`이든, 기본 `all`도 — `device.json`만 쓰고 측정 0번).
  옛 파일 그대로 Linux 컨테이너 PowerShell 7.4에서 재현했다(Windows PowerShell 5.1도 같은 언어 규칙이라 같을 것으로 **추정**). P3 판(`-Plan` 추가) 이후의 모든 Windows zip에 해당 — Windows 결과가 돌아온 적이 없어 드러나지 않았다. 이제 목록 이름은 `$runPlan`.
- **확인한 것 / 못 한 것**: 홈랩 Docker 샌드박스(`mcr.microsoft.com/powershell` 7.4.2, Linux)에서 ① `Parser.ParseFile` 구문 오류 0 ② `-DryRun` 네 계획 = sh와 같은 줄 ③ Windows 전용 cmdlet(`Get-CimInstance` · `Start-Sleep`)을 가짜로 바꾸고 가짜 `BoKo_bench.exe`(bash)로 `smoke` · `compat` · `soak` · `-Plan p2 -Quick` 실행 → 결과 폴더 · zip · `RD_RESULT` · `-2` 이름 · `-RecordModel` · `-RedrawCounters` · 실패 줄 셈.
  **Windows에서 돈 것이 아니다** — 레지스트리(배율) · WMI · `Start-Process` 창 · GPU 사용률 · `APPDATA` 격리는 첫 `smoke`가 첫 시험이다.
- **1920×1080보다 큰 화면(§2.4 ① 괄호)**: Godot `--fullscreen`은 바탕 화면 해상도를 바꾸지 않는다 — 그 행은 `-Window 1920x1080`(창) 계획을 따로 돌려야 한다(기본 계획에 없음 — `PHASE7_NOTES_K.md` N-K).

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

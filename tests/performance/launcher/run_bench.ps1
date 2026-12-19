# BoKo 벤치 실행기 — Windows (PERFORMANCE_PLAN §2.3 T-4 run_bench.ps1 · §2.4 측정 계획, §3 측정 규칙, §7 BENCH). Windows PowerShell 5.1 이상.
# 하는 일: 측정 조건 확인·기록(conditions.json) · 기기 사양(device.json — 컴퓨터 이름·사용자 이름은 적지 않는다) · BoKo_bench.exe 실행 ·
#   1초마다 바깥 표본(rss.csv = WorkingSet64 · PeakWorkingSet64 · footprint_kib = PrivateMemorySize64(Private Bytes — PERFORMANCE_PLAN v0.6.1 · Queen D-131:
#   프로세스가 혼자 쥔 메모리, OS가 잘라 내는 WorkingSet과 달리 누수 추세를 가리지 않는다 — 못 읽으면 빈 칸), cpu.csv = TotalProcessorTime 차분,
#   gpu_util.csv = 프로세스별 GPU 3D 엔진 사용률) ·
#   외부 시간 제한(넘으면 강제 종료 = TIMEOUT) · 실행 사이 10초 쉼(MC-4) · 끝나면 결과 폴더를 zip 하나로.
# 측정 조건(§3.1 — Phase 2 수정 라운드 E-7·B-10): 실행마다 시작 전에
#   MC-1 다른 BoKo*·Godot* **실행 파일**(프로세스 이름) 0개 · MC-2 측정 전 10초 평균 CPU 사용률 ≤ -LoadMaxPct(기본 15 %).
#   둘 다 맞을 때까지 **주기 -McPollS(10 s — 잰 10 s 표본을 쉼에서 뺀다, v0.6.0)**마다 다시 보며 최대 -McWaitS(기본 300 s = 5분) 기다린다.
#   그래도 MC-1이 안 맞으면 그 실행은 **시작하지 않는다**(skipped.json "SKIPPED"), MC-2만 안 맞으면 측정하되 conditions.json
#   load_control_failed = true("부하 통제 실패" — 판정 무효, tools/development/summarize_bench.py가 센다).
# 빌드 출처(MC-6 — B-08): 실행 파일 옆 build_info.json(build_windows_bench.sh가 쓴다)을 **벤치 실행기가 직접 읽어** 결과 build에 싣는다
#   (이 스크립트는 그 파일을 결과 폴더에 복사만 — 커밋·dirty를 인수로 넘기지 않는다). -Commit·-Dirty를 주면 그 값이 이긴다(출처 "args").
# GPU 사용률은 WMI 클래스 Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine로 읽는다(성능 카운터 이름이 한국어 Windows에서
#   번역되므로 Get-Counter 경로 대신 — 클래스 이름은 번역되지 않는다). 못 읽으면 빈 칸("미측정").
# 사용: run_bench_smoke.cmd · run_bench_p7.cmd · run_bench_soak.cmd 더블클릭(이 스크립트를 부른다) 또는
#   powershell.exe -NoProfile -ExecutionPolicy Bypass -File run_bench.ps1 -Plan smoke|p7|soak|compat [-DeviceId RD-LOW-01] [-DeviceClass low]
#     [-Window fs|WxH] [-SmallWindow 1280x720] [-P6Window 1280x720] [-HubWorld robo_factory] [-SoakS 7200] [-SoakLaps N] [-SoakPass laps|stages] [-Drivers "opengl3_angle,opengl3"]
#     [-Cards "open,closed"]
#     [-RecordModel] [-Screenshots] [-RedrawCounters] [-KeepHome] [-DryRun] [-McWaitS 300] [-McPollS 10] [-PauseS 10]
# ── Phase 7 계획(P7-K — PERFORMANCE_PLAN v0.6.0 §2.4 · §7.1 · §7.3, macOS run_matrix.sh --plan과 **같은 실행 목록 · 같은 실행 이름**) ──
#   smoke(8번): BENCH-00 · 01(퍼즐 A 실행 중 — 카드 열림 · 이어서 카드 닫힘, D-134 Q-K-5) · 02(실제 월드 허브) · 03(월드맵) · 04(메인 메뉴) ·
#     05(첫 월드 한 바퀴) · 08(온) 각 1회, 워밍업 1 s + 창 5 s.
#   p7(140번 — 반복 r = 1..5마다 설정을 번갈아, MC-4): ① BENCH-01 · 02 · 03 · 04 실사용(r ≤ 5) · 여유(r ≤ 3, low 기본 배율 0.75)
#     ② BENCH-01 · 02 여유 배율 1.0 · 0.5(r ≤ 3 — 0.75 점 = ①) ③ BENCH-01 · 02 medium 여유(r ≤ 3) ④ BENCH-09 방식 A · B × low · medium(r ≤ 5)
#     ⑤ BENCH-05 네 월드 한 바퀴씩(r ≤ 5 — 3 s + 10 s, 시간 제한 600 s) ⑥ BENCH-08 냉(새 사용자 폴더 home_cold_r<r>) → 온(같은 폴더 바로 다음)
#     ⑦ BENCH-05 P6 `ui` · `status`(r ≤ 3, 창 -P6Window) ⑧ BENCH-01 · 02 실사용(r ≤ 3, 창 -SmallWindow).
#     퍼즐 카드(Queen 결정 P7-O1 Q-O1-1 · D-134 Q-K-4): ① BENCH-01 · ④ BENCH-09 줄은 -Cards(기본 open,closed)마다 한 줄씩 — open 바로 뒤 closed(종류 조각
#     끝 _closed, 실행기 인수 --card=closed = 측정 전에 새 블록 카드를 「알았어!」로 닫음). ② ③ ⑧은 open만. 기본 112 + 28 = 140번(-Cards open이면 옛 112번).
#   soak(1번): BENCH-06(장시간 장면 bench_soak.tscn — PHASE7_NOTES_L 0절): 실행기 인수 --soak-s=<-SoakS, 기본 7200 초>(+ -SoakLaps를 주면 --soak-laps=),
#     외부 시간 제한 = soak_s + 600 s. -SoakPass stages = PT-02 44스테이지 메모리 패스(다른 실행 1회 — 종류 조각 soak_stages, --soak-pass=stages, 4200 s).
#   compat(14번): -Drivers를 번갈아(엔진 인수 --rendering-driver) r ≤ 3마다 BENCH-01 · 02 실사용, 끝에 BENCH-08 온 1번씩. 태그 끝 angle | gl3.
#   창 -Window fs(기본) = 기기 기본 해상도 전체 화면(--fullscreen — 태그 첫 조각 fs), WxH = 그 크기의 창(--windowed --resolution WxH).
#   결과 = results\<결과 이름>\ — plan.json(계획 이름 · 실행 목록 runs[] · 반복 수) · summary.txt · rd_result.txt · runs\<stamp>\(device.json ·
#   build_info.json · <run_id>\{결과 JSON, conditions.json, run_env.json, rss.csv, cpu.csv, gpu_util.csv, stdout.log, stderr.log})
#   + 묶음 results\<결과 이름>.zip. 결과 이름 = <YYYY-MM-DD>_<DeviceId>_P7_<plan>_<commit7>(§7.3 — 날짜 = 이 PC의 오늘, commit7 = build_info.json
#   커밋 앞 7자리, 없으면 unknown. 같은 날 같은 계획이 이미 있으면 끝에 -2 · -3).
#   **사용자 폴더 분리(D-134 Q-K-1)**: ① 1차 = 벤치 빌드 override.cfg의 application/config/custom_user_dir_name="BoKo_bench"(제품 = BoKo) — 벤치는
#   %APPDATA%\BoKo_bench를 쓴다(끝 줄 userdir=BoKo_bench로 확인). ② 둘째 안전장치 = 실행마다 자식 프로세스의 APPDATA = <이 폴더>\bench_home\<결과 이름>\<home>
#   (냉시작 = 새 폴더 — 게임이 APPDATA를 따르는지는 추정, smoke 끝 줄 home=isolated로 확인). 진짜 %APPDATA%\BoKo(아이 저장)는 읽지도 쓰지도 지우지도 않는다.
#   LOCALAPPDATA(그래픽 드라이버 셰이더 캐시)는 건드리지 않는다. 계획이 끝나면 bench_home\<결과 이름>을 지운다(-KeepHome이면 둔다).
#   끝 줄 RD_RESULT(세션은 이 줄만 읽는다 — 절대 경로 없음, macOS run_matrix.sh와 같은 꼴):
#     RD_RESULT: plan=<p> name=<결과 이름> runs=<계획 수> completed=<n> failed=<n> skipped=<n> timeout=<n> missing=<n> load_failed=<n>
#       driver=<실제 드라이버들> gpu_timer=yes|no|mixed|none rss=ok|empty:<n> footprint=ok|empty:<n> drawn=ok|short:<n> errors=<ERROR 줄 수>
#       home=isolated|shared|mixed|none userdir=<게임 사용자 폴더 이름들> card=ok|wrong:<n>|none zip=<묶음 파일 이름> check=ok|<까닭,…>
#       — 까닭 = failed · skipped · missing · driver(compat 밖에서 opengl3이 아님) · rss · footprint · drawn · home · userdir(BoKo_bench가 아님) ·
#       card(퍼즐 실행의 측정 직전 카드 상태가 설정과 다름 — 끝 줄 card=<요청>:<open|shut>)
#   -RecordModel: 제조사 · 모델을 device.json에 적는다(**사람이 동의했을 때만** — 기본은 안 적고 model_recorded = false).
#   -Screenshots: 실행마다 측정 끝에 게임 창 그림 한 장(screen.png — 실행기가 게임 화면만 저장, 바탕 화면 · 작업 표시줄 아님).
#   -RedrawCounters: 진단 전용 다시 그리기 계수(판정 표에서 빠진다 — 태그 끝 redraw). -DryRun: 계획 목록 · 결과 이름 · plan.json만 보이고 끝.
# ── 옛 계획(그대로) ──
# 계획 p2(Phase 2): (BENCH-00 · BENCH-02 허브 = 조립된 시험 허브 실제 장면 · BENCH-01 대리 · BENCH-02 대리 번갈아) × Rep(기본 5 — §3.2 설정당 5회)
#   → BENCH-02 허브 여유 측정 3회(PT-06 ①).
# 계획 p3(P3-M — PERFORMANCE_PLAN §7.1 BENCH-01·09, §8 PT-AB): 퍼즐 실제 장면(bench_puzzle.tscn — 제품 셸·퍼즐 화면·견본 모듈 perf_worst) ×
#   Rep: BENCH-01 실제(방식 A·실행 중, low) 실사용 + BENCH-09 방식 A/B 번갈아 — 실행 중 low·medium 여유 측정(Δ 판정 값) · 실행 중 low 실사용 ·
#   편집만 low 여유 측정. 방식 B = 전체 화면 3D(비교용 Mock — 제품 아님). 실행 이름 `…-BENCH-09puzzleB_run-r3-headroom-fs-low`.
# 계획 p4(P4-I2 — PERFORMANCE_PLAN §7.1 BENCH-05 W1 축약 · §8 PT-01 "각 5회, 실행마다 새 프로세스"): BENCH-05 × Rep — 실제 W1 모듈로
#   월드맵 → 허브(world_enter_ms) → 퍼즐(stage_enter_ms, 기준 해답 3배속) → 허브(stage_exit_ms), 그 뒤 허브 체류 33 s. 실행 이름 `…-BENCH-05transition-r3-real_use`,
#   외부 시간 제한 600 s(§7.1 바퀴당). 판정 = 개발자 쪽 python3 -I tools/performance/judge_perf.py pt01 <결과 폴더>(결과 transitions[]).
# 계획 p5(P5-M — PERFORMANCE_PLAN §7.1 BENCH-03·05·08 · §8 PT-01·PT-02·PT-04 · §10.1 P5 행 — run_bench.sh --plan p5와 같은 논리): 반복 r(Rep)마다
#   ① BENCH-05 네 월드 + 리허설 견본 한 바퀴씩(실행 이름 `…-BENCH-05transition_<world>-r3-real_use` — 대상 월드 첫 진입 · 가장 큰·작은 보드 퍼즐 ·
#   퍼즐에서 돌아옴 · 지도 순서 다음 월드로 교차 진입, sky_garden = 모듈 묶음 rehearsal, 워밍업 3 s + 창 10 s, 외부 시간 제한 600 s)
#   ② BENCH-08 discover·부팅 4개 vs 5개 모듈(`boot_real` · `boot_rehearsal`, 1 s + 5 s) ③ r ≤ 3이면 BENCH-03 섬 8개 월드맵(`worldmap`, 3 s + 30 s).
#   판정 = 개발자 쪽 python3 -I tools/performance/p5_tables.py <결과 폴더> <출력>. -Plan all에는 들지 않는다(따로 -Plan p5 — 약 40분).
# 기본 -Plan all = p2 다음 p3 다음 p4(약 80분 + 조건 기다림). -Quick = 각 1회(반복 수 미달 — 요약이 표시, 연습용). 옛 계획의 결과 =
#   results\<stamp>\ + results\BoKo_bench_results_<stamp>.zip(그대로).
# 이 파일은 UTF-8(BOM 있음)이어야 한다 — Windows PowerShell 5.1은 BOM이 없으면 한국어를 깨뜨린다.
# 변수 이름은 대소문자를 가리지 않는다 — 계획 목록은 $runPlan(매개변수 $Plan과 다른 이름이어야 한다. P7-K가 고친 옛 결함: 목록을 $plan에
#   담으면 [string] 매개변수 $Plan에 들어가 문자열이 되어 .Add가 실패했다).
param(
  [int]$Rep = 5,
  [switch]$Quick,
  [string]$Plan = "all",
  [string]$DeviceId = "RD-LOW-01",
  [string]$DeviceClass = "low",
  [string]$Quality = "low",
  [string]$Commit = "",
  [string]$Dirty = "",
  [int]$McWaitS = 300,
  [int]$McPollS = 10,
  [double]$LoadMaxPct = 15,
  [string]$Window = "fs",
  [string]$SmallWindow = "1280x720",
  [string]$P6Window = "1280x720",
  [string]$HubWorld = "robo_factory",
  [int]$SoakS = 7200,
  [int]$SoakLaps = 0,
  [string]$SoakPass = "laps",
  [string]$Drivers = "opengl3_angle,opengl3",
  [string]$Cards = "open,closed",
  [int]$PauseS = 10,
  [switch]$RecordModel,
  [switch]$Screenshots,
  [switch]$RedrawCounters,
  [switch]$KeepHome,
  [switch]$DryRun
)
$ErrorActionPreference = "Stop"
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $here "BoKo_bench.exe"
$p7Plans = @("smoke", "p7", "soak", "compat")
$isP7 = $p7Plans -contains $Plan
if ((@("all", "p2", "p3", "p4", "p5") + $p7Plans) -notcontains $Plan) {
  Write-Host "-Plan 은 smoke, p7, soak, compat(Phase 7) 또는 all, p2, p3, p4, p5 중 하나예요."; exit 2
}
foreach ($w in @($Window, $SmallWindow, $P6Window)) {
  if ($w -ne "fs" -and $w -notmatch '^[0-9]+x[0-9]+$') { Write-Host ("창 크기는 fs 또는 1280x720 꼴이어야 해요: " + $w); exit 2 }
}
if ($SoakS -lt 1) { Write-Host "-SoakS 는 1 이상(초)이어야 해요."; exit 2 }
if ($SoakLaps -lt 0) { Write-Host "-SoakLaps 는 1 이상이어야 해요(주지 않으면 장면 기본 20바퀴)."; exit 2 }
if (@("laps", "stages") -notcontains $SoakPass) { Write-Host "-SoakPass 는 laps 또는 stages 만 돼요."; exit 2 }
$driverList = @($Drivers -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
foreach ($d in $driverList) {
  if (@("opengl3", "opengl3_angle", "opengl3_es") -notcontains $d) { Write-Host ("-Drivers 는 opengl3, opengl3_angle, opengl3_es 만 돼요: " + $d); exit 2 }
}
$cardList = @($Cards -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
if ($cardList.Count -eq 0) { Write-Host "-Cards 는 open, closed 중 하나 이상이어야 해요."; exit 2 }
foreach ($cd in $cardList) {
  if (@("open", "closed") -notcontains $cd) { Write-Host ("-Cards 는 open, closed 만 돼요: " + $cd); exit 2 }
}
if (-not $DryRun -and -not (Test-Path $exe)) { Write-Host "BoKo_bench.exe 를 찾지 못했어요. 압축을 푼 폴더 안에서 실행해 주세요."; exit 2 }
$buildInfo = Join-Path $here "build_info.json"
$buildSource = "none"
if ($Commit -ne "" -or $Dirty -ne "") { $buildSource = "args" } elseif (Test-Path $buildInfo) { $buildSource = "build_info.json" }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$outRoot = Join-Path $here "results"

# 결과 이름의 commit7(§7.3): -Commit → 실행 파일 옆 build_info.json git_commit → unknown
function Get-Commit7 {
  $c = $Commit
  if ($c -eq "" -and (Test-Path $buildInfo)) {
    try { $c = [string](Get-Content -Raw -Encoding UTF8 $buildInfo | ConvertFrom-Json).git_commit } catch { $c = "" }
  }
  if ($c -match '^[0-9a-fA-F]{7}') { return $c.Substring(0, 7).ToLower() }
  return "unknown"
}

if ($isP7) {
  $baseName = "{0}_{1}_P7_{2}_{3}" -f (Get-Date).ToString("yyyy-MM-dd"), $DeviceId, $Plan, (Get-Commit7)
  $resultName = $baseName
  $n = 2
  while ((Test-Path (Join-Path $outRoot $resultName)) -or (Test-Path (Join-Path $outRoot ($resultName + ".zip")))) {
    $resultName = "{0}-{1}" -f $baseName, $n; $n++
  }
  $sessionRoot = Join-Path $outRoot $resultName
  $session = Join-Path (Join-Path $sessionRoot "runs") $stamp
  $homeRoot = Join-Path (Join-Path $here "bench_home") $resultName
} else {
  $resultName = ""
  $sessionRoot = Join-Path $outRoot $stamp
  $session = $sessionRoot
  $homeRoot = ""
}
if (-not $DryRun) {
  New-Item -ItemType Directory -Force -Path $session | Out-Null
  if (Test-Path $buildInfo) { Copy-Item -Path $buildInfo -Destination (Join-Path $session "build_info.json") -Force }
}

function Write-Json($obj, $path) {
  $json = $obj | ConvertTo-Json -Depth 6
  [System.IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding($false)))
}

# OS 배율(%) — 로그온할 때의 값(HKCU AppliedDPI: 96 = 100 %). 못 읽으면 $null(추정 칸 — 사람이 말한 배율이 device_notes.md에)
function Get-OsScalePercent {
  try {
    $dpi = (Get-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name AppliedDPI -ErrorAction Stop).AppliedDPI
    return [int][math]::Round([double]$dpi / 96.0 * 100.0)
  } catch { return $null }
}

function Get-DeviceInfo {
  $cs = Get-CimInstance Win32_ComputerSystem
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = @(Get-CimInstance Win32_Processor)[0]
  $gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object {
      @{ name = $_.Name; driver_version = $_.DriverVersion; resolution = ("{0}x{1}" -f $_.CurrentHorizontalResolution, $_.CurrentVerticalResolution);
         refresh_hz = $_.CurrentRefreshRate; adapter_ram_mib = [int]([int64]$_.AdapterRAM / 1MB) } })
  $disks = @(Get-CimInstance -Namespace root\Microsoft\Windows\Storage -ClassName MSFT_PhysicalDisk -ErrorAction SilentlyContinue |
      ForEach-Object { @{ media_type = $_.MediaType; bus_type = $_.BusType; size_gib = [int]([int64]$_.Size / 1GB) } })
  $battery = @(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
  $info = [ordered]@{ device_id = $DeviceId; class = $DeviceClass }
  if ($RecordModel) { $info.manufacturer = $cs.Manufacturer; $info.model = $cs.Model }   # 동의 인수가 있을 때만(D-129)
  $info.model_recorded = [bool]$RecordModel
  $info.cpu = $cpu.Name.Trim(); $info.cores = $cpu.NumberOfCores; $info.threads = $cpu.NumberOfLogicalProcessors; $info.base_clock_mhz = $cpu.MaxClockSpeed
  $info.ram_mib = [int]([int64]$cs.TotalPhysicalMemory / 1MB)
  $info.gpus = $gpus; $info.disks = $disks
  $info.os = ("{0} {1} (build {2})" -f $os.Caption, $os.Version, $os.BuildNumber); $info.os_arch = $os.OSArchitecture
  $info.os_scale_percent = Get-OsScalePercent; $info.os_scale_source = "HKCU AppliedDPI (sign-in value)"
  $info.laptop = ($battery.Count -gt 0)
  $info.build_source = $buildSource
  $info.plan = $Plan; $info.result_name = $resultName
  $info.recorded_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
  $info.note = "computer name and user name are intentionally not recorded; manufacturer and model only with -RecordModel (consent)"
  return $info
}

# MC-1: 다른 BoKo*·Godot* 실행 파일(프로세스 이름 — 명령줄은 보지 않는다, N-D13과 같은 원칙)
function Get-OtherGodotCount {
  return @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like "BoKo*" -or $_.ProcessName -like "Godot*" }).Count
}

# MC-2: 10초 평균 CPU 사용률(%). 못 읽으면 -1(= 조건 모름 → 통과로 치지 않음)
function Get-CpuLoad10s {
  $loads = @()
  for ($i = 0; $i -lt 10; $i++) {
    try {
      $loads += [double](Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
    } catch { }
    Start-Sleep -Milliseconds 1000
  }
  if ($loads.Count -gt 0) { return [math]::Round(($loads | Measure-Object -Average).Average, 1) }
  return -1
}

function Get-PowerState {
  $bat = @(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
  if ($bat.Count -eq 0) { return "ac(desktop)" }
  if ($bat[0].BatteryStatus -eq 2) { return "ac" }
  return "battery"
}

# 조건이 맞을 때까지 최대 -McWaitS 초 기다린다(E-7) → 조건 사전(conditions.json 그대로). 주기 = -McPollS(잰 10 s 표본 포함 — v0.6.0, §2.3)
function Wait-Conditions {
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  while ($true) {
    $iter = [System.Diagnostics.Stopwatch]::StartNew()
    $others = Get-OtherGodotCount
    $load = Get-CpuLoad10s
    $loadOk = ($load -ge 0 -and $load -le $LoadMaxPct)
    if ($others -eq 0 -and $loadOk) { break }
    if ($sw.Elapsed.TotalSeconds -ge $McWaitS) { break }
    $left = $McPollS * 1000 - [int]$iter.ElapsedMilliseconds
    if ($left -gt 0) { Start-Sleep -Milliseconds $left }
  }
  return [ordered]@{
    other_godot_processes = $others; process_count_method = "executable_name"; mc1_ok = ($others -eq 0)
    cpu_load_pct_10s_before = $load; load_max_pct = $LoadMaxPct; load_ok = $loadOk; load_control_failed = (-not $loadOk)
    mc_waited_s = [int]$sw.Elapsed.TotalSeconds; mc_wait_limit_s = $McWaitS; mc_poll_s = $McPollS
    power = (Get-PowerState); logical_cpus = [Environment]::ProcessorCount
    recorded_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
  }
}

function Get-GpuUtil([int]$procId) {
  try {
    $rows = @(Get-CimInstance -ClassName Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -Filter ("Name LIKE 'pid_{0}_%engtype_3D'" -f $procId))
    if ($rows.Count -eq 0) { return "" }
    return [string](($rows | Measure-Object -Property UtilizationPercentage -Sum).Sum)
  } catch { return "" }
}

# 실행 파일 한 번 + 1 s 바깥 표본 + 외부 시간 제한 → @{ exit; timed_out; rss_samples; footprint_samples }. appData가 있으면 자식 프로세스만 그 APPDATA로(격리 —
# 이 PowerShell의 APPDATA는 Start-Process 직후 되돌린다)
function Invoke-Measured($argList, $dir, [int]$timeoutS, $appData) {
  $oldAppData = $env:APPDATA
  try {
    if ($appData) { New-Item -ItemType Directory -Force -Path $appData | Out-Null; $env:APPDATA = $appData }
    $p = Start-Process -FilePath $exe -ArgumentList $argList -PassThru -WorkingDirectory $here `
         -RedirectStandardOutput (Join-Path $dir "stdout.log") -RedirectStandardError (Join-Path $dir "stderr.log")
  } finally { $env:APPDATA = $oldAppData }
  try { $null = $p.Handle } catch { }   # 끝난 뒤 ExitCode를 읽으려면 핸들을 먼저 잡아 둔다(Start-Process -PassThru의 알려진 동작)
  $rss = New-Object System.Collections.Generic.List[string]; $rss.Add("t_s,rss_kib,peak_kib,footprint_kib")
  $fpCount = 0
  $cpu = New-Object System.Collections.Generic.List[string]; $cpu.Add("t_s,proc_cpu_time_s,proc_cpu_pct")
  $gpu = New-Object System.Collections.Generic.List[string]; $gpu.Add("t_s,gpu_util_pct,scope")
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  $prevCpu = 0.0; $prevT = 0.0; $timedOut = $false
  while (-not $p.HasExited) {
    $iter = [System.Diagnostics.Stopwatch]::StartNew()
    $t = $sw.Elapsed.TotalSeconds
    try {
      $p.Refresh()
      $ws = [int64]($p.WorkingSet64 / 1KB); $pk = [int64]($p.PeakWorkingSet64 / 1KB); $c = $p.TotalProcessorTime.TotalSeconds
      $fpText = ""
      try { $fpv = [int64]($p.PrivateMemorySize64 / 1KB); if ($fpv -gt 0) { $fpText = [string]$fpv; $fpCount++ } } catch { }   # 못 읽으면 빈 칸
      $rss.Add(("{0:F2},{1},{2},{3}" -f $t, $ws, $pk, $fpText))
      $pct = if ($t -gt $prevT) { ($c - $prevCpu) / ($t - $prevT) * 100.0 } else { 0.0 }
      $cpu.Add(("{0:F2},{1:F3},{2:F1}" -f $t, $c, $pct))
      $prevCpu = $c; $prevT = $t
      $gpu.Add(("{0:F2},{1},process" -f $t, (Get-GpuUtil $p.Id)))
    } catch { }
    if ($t -gt $timeoutS) { $timedOut = $true; try { Stop-Process -Id $p.Id -Force } catch { }; break }
    $left = 1000 - [int]$iter.ElapsedMilliseconds
    if ($left -gt 0) { Start-Sleep -Milliseconds $left }
  }
  try { $p.WaitForExit() } catch { }
  $enc = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllLines((Join-Path $dir "rss.csv"), $rss, $enc)
  [System.IO.File]::WriteAllLines((Join-Path $dir "cpu.csv"), $cpu, $enc)
  [System.IO.File]::WriteAllLines((Join-Path $dir "gpu_util.csv"), $gpu, $enc)
  $exitText = if ($timedOut) { "TIMEOUT" } else { [string]$p.ExitCode }
  return @{ exit = $exitText; timed_out = $timedOut; rss_samples = ($rss.Count - 1); footprint_samples = $fpCount }
}

$hubScene = "res://tests/performance/bench/bench_hub.tscn"
$puzzleScene = "res://tests/performance/bench/bench_puzzle.tscn"
$p5Worlds = @("adventure_island", "robo_factory", "mystery_forest", "space_adventure")

# 옛 계획(all · p2~p5) 한 번 — 결과 줄(summary.txt)
function Invoke-BenchRun($bench, [int]$rep, $measurement, [int]$timeoutS, $scene, $q, $layout, $pmode, $world, $modules, $warmupS, $windowS) {
  if (-not $q) { $q = $Quality }
  $kind = if ($layout) { "puzzle{0}_{1}" -f $layout, $pmode } elseif ($bench -eq "BENCH-05" -and $world) { "transition_" + $world } `
          elseif ($bench -eq "BENCH-05") { "transition" } elseif ($bench -eq "BENCH-08") { "boot_" + $(if ($modules) { $modules } else { "real" }) } `
          elseif ($bench -eq "BENCH-03") { "worldmap" } elseif ($scene) { "hub" } else { "" }
  $tag = if ($layout) { "-fs-" + $q } else { "" }
  $runId = "{0}-{1}{2}-r{3}-{4}{5}" -f $stamp, $bench, $kind, $rep, $measurement, $tag
  $dir = Join-Path $session $runId
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $cond = Wait-Conditions
  Write-Json $cond (Join-Path $dir "conditions.json")
  if (-not $cond.mc1_ok) {   # MC-1: 측정 시작 안 함(§3.1)
    Write-Json ([ordered]@{ result = "SKIPPED"; reason = "MC-1 other Godot/BoKo executables running";
                            other_godot_processes = $cond.other_godot_processes; waited_s = $cond.mc_waited_s }) (Join-Path $dir "skipped.json")
    return ("{0}{1}`t{2}`t{3}`tSKIPPED`tmc1=fail(others={4} waited={5}s)" -f $bench, $kind, $rep, $measurement, $cond.other_godot_processes,
            $cond.mc_waited_s)
  }
  $mc2 = if ($cond.load_ok) { "ok" } else { "LOAD_CONTROL_FAILED(cpu={0}% waited={1}s)" -f $cond.cpu_load_pct_10s_before, $cond.mc_waited_s }
  # 시작 씬은 실행 파일 옆 override.cfg가 정한다(공식 릴리스 템플릿은 명령줄 씬 경로를 거부한다)
  $argList = @("--fullscreen", "--", ("--bench=" + $bench), ("--rep=" + $rep),
               ("--quality=" + $q), ("--measurement=" + $measurement), ('"--bench-out=' + $dir + '"'), ("--run-id=" + $runId),
               ("--device-id=" + $DeviceId), ("--device-class=" + $DeviceClass))
  if ($Commit -ne "") { $argList += ("--build-commit=" + $Commit) }
  if ($Dirty -ne "") { $argList += ("--build-dirty=" + $Dirty) }
  if ($scene) { $argList += ("--scene=" + $scene) }
  if ($layout) { $argList += ("--layout=" + $layout); $argList += ("--puzzle-mode=" + $pmode) }
  if ($world) { $argList += ("--world=" + $world) }
  if ($modules) { $argList += ("--modules=" + $modules) }
  if ($warmupS) { $argList += ("--warmup=" + $warmupS) }
  if ($windowS) { $argList += ("--window=" + $windowS) }
  $m = Invoke-Measured $argList $dir $timeoutS $null
  $resultFile = Join-Path $dir ($runId + ".json")
  $fps = ""; $gpuTimer = ""; $status = "MISSING"
  if (Test-Path $resultFile) {
    try {
      $r = Get-Content -Raw -Encoding UTF8 $resultFile | ConvertFrom-Json
      $status = [string]$r.result; $fps = [string]$r.summary.fps_avg; $gpuTimer = [string]$r.gpu_timer_supported
    } catch { $status = "UNREADABLE" }
  }
  if ($m.timed_out) { $status = "TIMEOUT"; Write-Json @{ result = "TIMEOUT"; timeout_s = $timeoutS } (Join-Path $dir "timeout.json") }
  return ("{0}{1}`t{2}`t{3}`texit={4}`tresult={5}`tfps_avg={6}`tgpu_timer_supported={7}`tmc2={8}" -f $bench, $kind, $rep, $measurement, $m.exit,
          $status, $fps, $gpuTimer, $mc2)
}

# ── P7 계획 줄(run_matrix.sh p7()와 같은 칸): 태그 = <창 첫 조각>-<품질>[-꼬리][-redraw] ─────────────────────────────────────────────
function New-Row($bench, $kind, [int]$rep, $meas, $q, $win, $tail, $scale, $homeName, $driver, $warm, $winS) {
  $res = if ($win -eq "fs") { "fs" } else { ($win -split "x")[0] }
  $tag = "{0}-{1}" -f $res, $q
  if ($tail) { $tag = $tag + "-" + $tail }
  if ($RedrawCounters) { $tag = $tag + "-redraw" }
  $row = [ordered]@{ bench = $bench; kind = $kind; rep = $rep; meas = $meas; q = $q; window = $win; tag = $tag; scale = $scale
                     home = $(if ($homeName) { $homeName } else { "home" }); driver = $driver; warm = $warm; win = $winS
                     scene = ""; layout = ""; pmode = ""; world = ""; modules = ""; p6 = ""; bargs = @(); timeout = 120 }
  switch -Regex ($kind) {
    '^puzzle([AB])_(run|edit)(_closed)?$' {
      $row.scene = $puzzleScene; $row.layout = $Matches[1]; $row.pmode = $Matches[2]
      if ($Matches[3]) { $row.bargs = @("--card=closed") }
    }
    '^hub_(.+)$' { $row.world = $Matches[1] }
    '^worldmap$' { $row.modules = "map" }
    '^transition_(.+)$' {
      $row.world = $Matches[1]; $row.modules = "real"
      if ($row.world -eq "sky_garden") { $row.modules = "rehearsal" }
      if (-not $row.warm) { $row.warm = "3" }; if (-not $row.win) { $row.win = "10" }; $row.timeout = 600
    }
    '^boot_(.+)$' { $row.modules = $Matches[1]; if (-not $row.warm) { $row.warm = "1" }; if (-not $row.win) { $row.win = "5" } }
    '^p6_(.+)$' { $row.p6 = $Matches[1]; if (-not $row.warm) { $row.warm = "1" }; if (-not $row.win) { $row.win = "5" }; $row.timeout = 600 }
    '^soak$' {
      $row.bargs = @("--soak-s=" + $SoakS)
      if ($SoakLaps -gt 0) { $row.bargs = @($row.bargs + @("--soak-laps=" + $SoakLaps)) }
      $row.timeout = $SoakS + 600
    }
    '^soak_stages$' { $row.bargs = @("--soak-pass=stages"); $row.timeout = 4200 }
  }
  return $row
}

# 퍼즐 줄(BENCH-01 · 09)을 -Cards마다 한 줄씩(open = 옛 종류 조각, closed = 끝에 _closed)
function Add-PzRows($bench, $kind, [int]$rep, $meas, $q, $win, $tail, $scale) {
  foreach ($cd in $cardList) {
    $k = if ($cd -eq "closed") { $kind + "_closed" } else { $kind }
    $runPlan.Add((New-Row $bench $k $rep $meas $q $win $tail $scale "" "" "" ""))
  }
}

function Get-RowLabel($row) { if ($row.kind -eq "-") { return $row.bench } else { return $row.bench + $row.kind } }
function Get-RowTail($row) { return "{0}-r{1}-{2}-{3}" -f (Get-RowLabel $row), $row.rep, $row.meas, $row.tag }

# P7 실행 한 번 → 결과 사전(summary.txt 한 줄 + RD_RESULT 재료)
function Invoke-P7Run($row) {
  $label = Get-RowLabel $row
  $runId = "{0}-{1}" -f $stamp, (Get-RowTail $row)
  $dir = Join-Path $session $runId
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $out = [ordered]@{ line = ""; status = ""; driver = ""; gpu_timer = ""; frames = 0; drawn = 0; rss_samples = 0; footprint_samples = 0; errors = 0; isolated = $false;
                     load_failed = $false; userdir = ""; card = "" }
  $cond = Wait-Conditions
  Write-Json $cond (Join-Path $dir "conditions.json")
  if (-not $cond.mc1_ok) {
    Write-Json ([ordered]@{ result = "SKIPPED"; reason = "MC-1 other Godot/BoKo executables running";
                            other_godot_processes = $cond.other_godot_processes; waited_s = $cond.mc_waited_s }) (Join-Path $dir "skipped.json")
    $out.status = "SKIPPED"
    $out.line = "{0}`t{1}`t{2}`tSKIPPED`tmc1=fail(others={3} waited={4}s)`tno run" -f $label, $row.rep, $row.meas, $cond.other_godot_processes, $cond.mc_waited_s
    return $out
  }
  $out.load_failed = [bool]$cond.load_control_failed
  $mc2 = if ($cond.load_ok) { "ok" } else { "LOAD_CONTROL_FAILED(cpu={0}% waited={1}s)" -f $cond.cpu_load_pct_10s_before, $cond.mc_waited_s }
  # [string[]] — 원소 하나짜리 배열이 if 출력에서 문자열로 풀리면 + · +=가 문자열 잇기가 된다(인수가 붙어 버림)
  [string[]]$engine = if ($row.window -eq "fs") { @("--fullscreen") } else { @("--windowed", "--resolution", $row.window) }
  if ($row.driver) { $engine += @("--rendering-driver", $row.driver) }
  [string[]]$argList = $engine + @("--", ("--bench=" + $row.bench), ("--rep=" + $row.rep), ("--quality=" + $row.q), ("--measurement=" + $row.meas),
                         ('"--bench-out=' + $dir + '"'), ("--run-id=" + $runId), ("--device-id=" + $DeviceId), ("--device-class=" + $DeviceClass))
  if ($Commit -ne "") { $argList += ("--build-commit=" + $Commit) }
  if ($Dirty -ne "") { $argList += ("--build-dirty=" + $Dirty) }
  if ($row.scene) { $argList += ("--scene=" + $row.scene) }
  if ($row.layout) { $argList += ("--layout=" + $row.layout); $argList += ("--puzzle-mode=" + $row.pmode) }
  if ($row.world) { $argList += ("--world=" + $row.world) }
  if ($row.modules) { $argList += ("--modules=" + $row.modules) }
  if ($row.p6) { $argList += ("--p6=" + $row.p6) }
  if ($row.scale) { $argList += ("--render-scale=" + $row.scale) }
  if ($row.warm) { $argList += ("--warmup=" + $row.warm) }
  if ($row.win) { $argList += ("--window=" + $row.win) }
  if ($row.bargs.Count -gt 0) { $argList += $row.bargs }
  if ($RedrawCounters) { $argList += "--redraw-counters" }
  if ($Screenshots) { $argList += ('"--screenshot=' + (Join-Path $dir "screen.png") + '"') }
  $homeDir = Join-Path $homeRoot $row.home
  $m = Invoke-Measured $argList $dir $row.timeout $homeDir
  $out.rss_samples = $m.rss_samples
  $out.footprint_samples = $m.footprint_samples
  # 게임 사용자 폴더가 APPDATA(bench_home) 아래 생겼나 — 벤치 빌드 = BoKo_bench(override.cfg — D-134 Q-K-1), 옛 빌드 = BoKo
  $out.isolated = (Test-Path (Join-Path $homeDir "BoKo_bench")) -or (Test-Path (Join-Path $homeDir "BoKo")) -or
                  (Test-Path (Join-Path $homeDir "Godot\app_userdata\BoKo"))
  Write-Json ([ordered]@{ home = $row.home; home_isolated = $out.isolated; window_args = ($engine -join " "); rendering_driver_arg = [string]$row.driver;
                          redraw_counters = [bool]$RedrawCounters; screenshot = (Test-Path (Join-Path $dir "screen.png")) }) (Join-Path $dir "run_env.json")
  # 실행기 끝 줄(BOKO_BENCH RESULT <상태> … frames= gpu_timer= drawn= driver= userdir= [card=])과 ERROR 줄 — 결과 JSON을 풀지 않는다(macOS run_matrix.sh와 같게)
  $logLines = @()
  foreach ($f in @("stdout.log", "stderr.log")) {
    $lp = Join-Path $dir $f
    if (Test-Path $lp) { $logLines += @(Get-Content -Encoding UTF8 $lp) }
  }
  $end = @($logLines | Where-Object { $_ -like "BOKO_BENCH RESULT:*" } | Select-Object -Last 1)
  $endLine = if ($end.Count -gt 0) { [string]$end[0] } else { "" }
  $out.errors = @($logLines | Where-Object { $_ -match '^(ERROR|SCRIPT ERROR)' }).Count
  $status = "MISSING"
  if ($endLine -match '^BOKO_BENCH RESULT: ([A-Z_]+)') { $status = $Matches[1] }
  if ($endLine -match ' frames=([0-9]+)') { $out.frames = [int]$Matches[1] }
  if ($endLine -match ' drawn=([0-9]+)') { $out.drawn = [int]$Matches[1] }
  if ($endLine -match ' driver=([A-Za-z0-9_]+)') { $out.driver = $Matches[1] }
  if ($endLine -match ' gpu_timer=([a-z]+)') { $out.gpu_timer = $Matches[1] }
  if ($endLine -match ' userdir=(\S+)') { $out.userdir = $Matches[1] }
  if ($endLine -match ' card=([a-z]+:[a-z]+)') { $out.card = $Matches[1] }
  if ($m.timed_out) { $status = "TIMEOUT"; Write-Json @{ result = "TIMEOUT"; timeout_s = $row.timeout } (Join-Path $dir "timeout.json") }
  $out.status = $status
  $out.line = "{0}`t{1}`t{2}`texit={3}`ttimeout={4}`tmc2={5}`t{6}" -f $label, $row.rep, $row.meas, $m.exit, $(if ($m.timed_out) { 1 } else { 0 }), $mc2,
              $(if ($endLine) { $endLine } else { "no result line" })
  return $out
}

# 끝 요약 줄 RD_RESULT(머리 주석 — macOS run_matrix.sh rd_result()와 같은 셈)
function Get-RdResult($results, [int]$planned, $zipName) {
  $c = 0; $f = 0; $sk = 0; $to = 0; $lf = 0; $rssEmpty = 0; $fpEmpty = 0; $short = 0; $errs = 0; $gtYes = 0; $gtNo = 0; $iso = 0; $shared = 0
  $seenDrivers = New-Object System.Collections.Generic.List[string]
  $seenDirs = New-Object System.Collections.Generic.List[string]
  $cardN = 0; $cardBad = 0
  foreach ($x in $results) {
    if ($x.status -eq "SKIPPED") { $sk++; continue }
    if ($x.status -eq "TIMEOUT") { $to++; $f++ } elseif ($x.status -eq "COMPLETED") { $c++ } else { $f++ }
    $errs += $x.errors
    if ($x.rss_samples -le 0) { $rssEmpty++ }
    if ($x.footprint_samples -le 0) { $fpEmpty++ }
    if ($x.isolated) { $iso++ } else { $shared++ }
    if ($x.status -ne "COMPLETED") { continue }
    if ($x.load_failed) { $lf++ }
    if ($x.gpu_timer -eq "supported") { $gtYes++ } else { $gtNo++ }
    if ($x.frames -gt 0 -and ($x.drawn * 10) -lt ($x.frames * 9)) { $short++ }
    $dn = if ($x.driver) { $x.driver } else { "unknown" }
    if (-not $seenDrivers.Contains($dn)) { $seenDrivers.Add($dn) }
    $un = if ($x.userdir) { $x.userdir } else { "unknown" }
    if (-not $seenDirs.Contains($un)) { $seenDirs.Add($un) }
    if ($x.card) {
      $cardN++
      if ($x.card -ne "open:open" -and $x.card -ne "closed:shut") { $cardBad++ }
    }
  }
  $mi = $planned - $c - $f - $sk
  $gt = "none"
  if ($gtYes -gt 0 -and $gtNo -eq 0) { $gt = "yes" } elseif ($gtNo -gt 0 -and $gtYes -eq 0) { $gt = "no" } elseif ($gtYes -gt 0) { $gt = "mixed" }
  $homeState = "none"
  if ($iso -gt 0 -and $shared -eq 0) { $homeState = "isolated" } elseif ($shared -gt 0 -and $iso -eq 0) { $homeState = "shared" } elseif ($iso -gt 0) { $homeState = "mixed" }
  $rssState = if ($rssEmpty -gt 0) { "empty:$rssEmpty" } else { "ok" }
  $fpState = if ($fpEmpty -gt 0) { "empty:$fpEmpty" } else { "ok" }
  $drawnState = if ($short -gt 0) { "short:$short" } else { "ok" }
  $driverText = if ($seenDrivers.Count -gt 0) { $seenDrivers -join "," } else { "none" }
  $dirText = if ($seenDirs.Count -gt 0) { $seenDirs -join "," } else { "none" }
  $cardState = if ($cardBad -gt 0) { "wrong:$cardBad" } elseif ($cardN -gt 0) { "ok" } else { "none" }
  $why = New-Object System.Collections.Generic.List[string]
  if ($f -gt 0) { $why.Add("failed") }
  if ($sk -gt 0) { $why.Add("skipped") }
  if ($mi -gt 0) { $why.Add("missing") }
  if ($Plan -ne "compat" -and $seenDrivers.Count -gt 0 -and $driverText -ne "opengl3") { $why.Add("driver") }
  if ($rssEmpty -gt 0) { $why.Add("rss") }
  if ($fpEmpty -gt 0) { $why.Add("footprint") }
  if ($short -gt 0) { $why.Add("drawn") }
  if ($homeState -eq "shared" -or $homeState -eq "mixed") { $why.Add("home") }
  if ($seenDirs.Count -gt 0 -and $dirText -ne "BoKo_bench") { $why.Add("userdir") }
  if ($cardBad -gt 0) { $why.Add("card") }
  $check = if ($why.Count -gt 0) { $why -join "," } else { "ok" }
  return ("RD_RESULT: plan={0} name={1} runs={2} completed={3} failed={4} skipped={5} timeout={6} missing={7} load_failed={8} driver={9} " +
          "gpu_timer={10} rss={11} footprint={12} drawn={13} errors={14} home={15} userdir={16} card={17} zip={18} check={19}") -f $Plan, $resultName,
          $planned, $c, $f, $sk, $to, $mi, $lf, $driverText, $gt, $rssState, $fpState, $drawnState, $errs, $homeState, $dirText, $cardState, $zipName, $check
}

# ── 계획 목록 ────────────────────────────────────────────────────────────────────────────────────────────────────────────────
$runPlan = New-Object System.Collections.Generic.List[object]
$reps = if ($Quick) { 1 } else { $Rep }
if ($Plan -eq "smoke") {
  $smokeRows = @(@("BENCH-00", "-"), @("BENCH-01", "puzzleA_run"), @("BENCH-01", "puzzleA_run_closed"), @("BENCH-02", "hub_$HubWorld"), @("BENCH-03", "worldmap"), @("BENCH-04", "menu"),
                 @("BENCH-05", "transition_$($p5Worlds[0])"), @("BENCH-08", "boot_real"))
  foreach ($bk in $smokeRows) { $runPlan.Add((New-Row $bk[0] $bk[1] 1 "real_use" "low" $Window "" "" "home" "" "1" "5")) }
} elseif ($Plan -eq "p7") {
  $mainRows = @(@("BENCH-01", "puzzleA_run"), @("BENCH-02", "hub_$HubWorld"), @("BENCH-03", "worldmap"), @("BENCH-04", "menu"))
  for ($r = 1; $r -le 5; $r++) {
    foreach ($bk in $mainRows) {
      if ($bk[0] -eq "BENCH-01") {
        Add-PzRows $bk[0] $bk[1] $r "real_use" "low" $Window "" ""
        if ($r -le 3) { Add-PzRows $bk[0] $bk[1] $r "headroom" "low" $Window "" "" }
      } else {
        $runPlan.Add((New-Row $bk[0] $bk[1] $r "real_use" "low" $Window "" "" "" "" "" ""))
        if ($r -le 3) { $runPlan.Add((New-Row $bk[0] $bk[1] $r "headroom" "low" $Window "" "" "" "" "" "")) }
      }
    }
    if ($r -le 3) {
      foreach ($sc in @("1.0", "0.5")) {
        $runPlan.Add((New-Row "BENCH-01" "puzzleA_run" $r "headroom" "low" $Window ("s" + $sc) $sc "" "" "" ""))
        $runPlan.Add((New-Row "BENCH-02" "hub_$HubWorld" $r "headroom" "low" $Window ("s" + $sc) $sc "" "" "" ""))
      }
      $runPlan.Add((New-Row "BENCH-01" "puzzleA_run" $r "headroom" "medium" $Window "" "" "" "" "" ""))
      $runPlan.Add((New-Row "BENCH-02" "hub_$HubWorld" $r "headroom" "medium" $Window "" "" "" "" "" ""))
    }
    foreach ($q in @("low", "medium")) {
      Add-PzRows "BENCH-09" "puzzleA_run" $r "headroom" $q $Window "" ""
      Add-PzRows "BENCH-09" "puzzleB_run" $r "headroom" $q $Window "" ""
    }
    foreach ($w in $p5Worlds) { $runPlan.Add((New-Row "BENCH-05" "transition_$w" $r "real_use" "low" $Window "" "" "" "" "" "")) }
    $runPlan.Add((New-Row "BENCH-08" "boot_real" $r "real_use" "low" $Window "cold" "" "home_cold_r$r" "" "" ""))
    $runPlan.Add((New-Row "BENCH-08" "boot_real" $r "real_use" "low" $Window "warm1" "" "home_cold_r$r" "" "" ""))
    if ($r -le 3) {
      $runPlan.Add((New-Row "BENCH-05" "p6_ui" $r "real_use" "low" $P6Window "" "" "" "" "" ""))
      $runPlan.Add((New-Row "BENCH-05" "p6_status" $r "real_use" "low" $P6Window "" "" "" "" "" ""))
      $runPlan.Add((New-Row "BENCH-01" "puzzleA_run" $r "real_use" "low" $SmallWindow "" "" "" "" "" ""))
      $runPlan.Add((New-Row "BENCH-02" "hub_$HubWorld" $r "real_use" "low" $SmallWindow "" "" "" "" "" ""))
    }
  }
} elseif ($Plan -eq "soak") {
  $soakKind = if ($SoakPass -eq "stages") { "soak_stages" } else { "soak" }
  $runPlan.Add((New-Row "BENCH-06" $soakKind 1 "real_use" "low" $Window "" "" "" "" "" ""))
} elseif ($Plan -eq "compat") {
  for ($r = 1; $r -le 3; $r++) {
    foreach ($d in $driverList) {
      $dt = if ($d -eq "opengl3_angle") { "angle" } elseif ($d -eq "opengl3") { "gl3" } else { $d }
      $runPlan.Add((New-Row "BENCH-01" "puzzleA_run" $r "real_use" "low" $Window $dt "" "" $d "" ""))
      $runPlan.Add((New-Row "BENCH-02" "hub_$HubWorld" $r "real_use" "low" $Window $dt "" "" $d "" ""))
    }
  }
  foreach ($d in $driverList) {
    $dt = if ($d -eq "opengl3_angle") { "angle" } elseif ($d -eq "opengl3") { "gl3" } else { $d }
    $runPlan.Add((New-Row "BENCH-08" "boot_real" 1 "real_use" "low" $Window $dt "" "" $d "1" "5"))
  }
}
if ($Plan -eq "all" -or $Plan -eq "p2") {
  for ($r = 1; $r -le $reps; $r++) {
    $runPlan.Add(@("BENCH-00", $r, "real_use", "", "", "", "")); $runPlan.Add(@("BENCH-02", $r, "real_use", $hubScene, "", "", ""))
    $runPlan.Add(@("BENCH-01", $r, "real_use", "", "", "", "")); $runPlan.Add(@("BENCH-02", $r, "real_use", "", "", "", ""))
  }
  if (-not $Quick) { for ($r = 1; $r -le 3; $r++) { $runPlan.Add(@("BENCH-02", $r, "headroom", $hubScene, "", "", "")) } }
}
if ($Plan -eq "all" -or $Plan -eq "p3") {
  for ($r = 1; $r -le $reps; $r++) {
    $runPlan.Add(@("BENCH-01", $r, "real_use", $puzzleScene, "low", "A", "run"))
    foreach ($q in @("low", "medium")) {
      $runPlan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, $q, "A", "run")); $runPlan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, $q, "B", "run"))
    }
    $runPlan.Add(@("BENCH-09", $r, "real_use", $puzzleScene, "low", "A", "run")); $runPlan.Add(@("BENCH-09", $r, "real_use", $puzzleScene, "low", "B", "run"))
    $runPlan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, "low", "A", "edit")); $runPlan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, "low", "B", "edit"))
  }
}
if ($Plan -eq "all" -or $Plan -eq "p4") {
  for ($r = 1; $r -le $reps; $r++) { $runPlan.Add(@("BENCH-05", $r, "real_use", "", "low", "", "")) }
}
if ($Plan -eq "p5") {
  # 한 줄 = bench, 회차, 측정, 장면, 품질, 방식, 구간, 월드, 모듈 묶음, 워밍업 s, 창 s(run_bench.sh --plan p5와 같은 순서)
  for ($r = 1; $r -le $reps; $r++) {
    foreach ($w in $p5Worlds) { $runPlan.Add(@("BENCH-05", $r, "real_use", "", "low", "", "", $w, "real", "3", "10")) }
    $runPlan.Add(@("BENCH-05", $r, "real_use", "", "low", "", "", "sky_garden", "rehearsal", "3", "10"))
    $runPlan.Add(@("BENCH-08", $r, "real_use", "", "low", "", "", "", "real", "1", "5"))
    $runPlan.Add(@("BENCH-08", $r, "real_use", "", "low", "", "", "", "rehearsal", "1", "5"))
    if ($r -le 3) { $runPlan.Add(@("BENCH-03", $r, "real_use", "", "low", "", "", "", "map", "3", "30")) }
  }
}

# plan.json(P7 — run_matrix.sh plan_json과 같은 칸 이름)
if ($isP7) {
  $repsInfo = switch ($Plan) {
    "smoke" { [ordered]@{ each = 1 } }
    "p7" { [ordered]@{ real_use = 5; headroom = 3; sweep = 3; medium_headroom = 3; pt_ab = 5; worlds = 5; cold = 5; warm1 = 5; p6 = 3; small_window = 3 } }
    "soak" { [ordered]@{ soak = 1 } }
    "compat" { [ordered]@{ real_use = 3; boot_warm = 1 } }
  }
  $contract = switch ($Plan) {
    "smoke" { [ordered]@{ each = 1; note = "smoke is not for judgement" } }
    "p7" { [ordered]@{ real_use = 5; headroom = 3; sweep = 3; cold = 5; warm1 = 5; pt_ab = 5 } }
    "soak" { [ordered]@{ soak = 1; min_laps = 20 } }
    "compat" { [ordered]@{ real_use = 3 } }
  }
  $planInfo = [ordered]@{ format = "boko.bench_plan"; schema_version = 1; launcher = "tests/performance/launcher/run_bench.ps1"; plan = $Plan;
                          result_name = $resultName; hub_world = $HubWorld; p7_window = $Window; p7_small_window = $SmallWindow; p7_p6_window = $P6Window;
                          reps = $repsInfo; contract = $contract; soak_s = $SoakS; soak_laps = $(if ($SoakLaps -gt 0) { $SoakLaps } else { $null });
                          soak_pass = $SoakPass; drivers = $driverList;
                          puzzle_cards = @(if ($Plan -eq "p7") { $cardList } elseif ($Plan -eq "smoke") { "open", "closed" } else { "open" });
                          redraw_counters = [bool]$RedrawCounters; screenshots = [bool]$Screenshots;
                          runs = @($runPlan | ForEach-Object { Get-RowTail $_ }); runs_planned = $runPlan.Count;
                          mc = [ordered]@{ wait_s = $McWaitS; poll_s = $McPollS; load_max_pct = $LoadMaxPct }; pause_s = $PauseS;
                          user_folder = "override.cfg custom_user_dir_name = BoKo_bench; APPDATA per run = bench_home\<result name>\<home> (cold = new folder)"; keep_home = [bool]$KeepHome;
                          device_id = $DeviceId; device_class = $DeviceClass; started_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") }
} else {
  $planInfo = [ordered]@{ format = "boko.bench_plan"; schema_version = 1; launcher = "tests/performance/launcher/run_bench.ps1";
                          plan = $Plan; reps = [ordered]@{ real_use = $reps; headroom = $(if ($Quick) { 0 } else { 3 }); pt_ab = $reps; transition = $reps };
                          contract = [ordered]@{ real_use = 5; headroom = 3; sweep = 3; cold = 5; warm1 = 5; pt_ab = 5 };
                          runs_planned = $runPlan.Count; mc = [ordered]@{ wait_s = $McWaitS; poll_s = $McPollS; load_max_pct = $LoadMaxPct };
                          quick = [bool]$Quick; device_id = $DeviceId; device_class = $DeviceClass;
                          started_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") }
}

if ($DryRun) {   # 계획 목록 · 결과 이름 · plan.json만(아무것도 실행 · 생성하지 않는다)
  $i = 0
  foreach ($step in $runPlan) {
    $i++
    if ($isP7) {
      $line = "{0}`t{1}`tr{2}`t{3}`t{4}`t{5}`t{6}`tscale={7}`thome={8}" -f $i, (Get-RowLabel $step), $step.rep, $step.meas, $step.q, $step.window, $step.tag,
              $(if ($step.scale) { $step.scale } else { "quality" }), $step.home
      if ($step.driver) { $line += "`tdriver=" + $step.driver }
      Write-Output $line
    } else {
      Write-Output ("{0}`t{1}`tr{2}`t{3}" -f $i, $step[0], $step[1], $step[2])
    }
  }
  if ($isP7) { Write-Output ("[run_bench] result name = " + $resultName) }
  Write-Output ($planInfo | ConvertTo-Json -Depth 6)
  exit 0
}

Write-Host ""
if ($isP7) {
  $minutes = switch ($Plan) { "smoke" { "약 10~15분" } "p7" { "약 3~4시간" } "soak" { if ($SoakPass -eq "stages") { "최대 약 70분" } else { "약 {0}분" -f ([int][math]::Ceiling($SoakS / 60) + 10) } } "compat" { "약 20분" } }
  Write-Host ("BoKo 성능 측정({0})을 시작해요({1} + 조건 기다림). 화면이 몇 번 바뀌어도 그대로 두세요." -f $Plan, $minutes)
} else {
  Write-Host "BoKo 성능 측정을 시작해요. 화면이 몇 번 바뀌어도 그대로 두세요(약 80분 — -Quick이면 약 16분, -Plan p3이면 약 50분, -Plan p4이면 약 6분, -Plan p5이면 약 40분)."
}
Write-Host "그동안 다른 프로그램은 닫아 두고, 노트북이면 전원선을 꽂아 주세요."
Write-Host "(컴퓨터가 바쁘면 측정마다 최대 5분까지 조용해지기를 기다려요.)"
Write-Host ""
Write-Json (Get-DeviceInfo) (Join-Path $session "device.json")
Write-Json $planInfo (Join-Path $sessionRoot "plan.json")
$lines = New-Object System.Collections.Generic.List[string]
$results = New-Object System.Collections.Generic.List[object]
$i = 0
foreach ($step in $runPlan) {
  $i++
  if ($isP7) {
    Write-Host ("[{0}/{1}] {2} {3}회차 ({4}, {5}) 측정 중…" -f $i, $runPlan.Count, (Get-RowLabel $step), $step.rep, $step.meas, $step.tag)
    $res = Invoke-P7Run $step
    $results.Add($res)
    $line = $res.line
  } else {
    Write-Host ("[{0}/{1}] {2} {3}회차 ({4}) 측정 중…" -f $i, $runPlan.Count, $step[0], $step[1], $step[2])
    $timeoutS = if ($step[0] -eq "BENCH-05") { 600 } else { 120 }
    $p5 = if ($step.Count -ge 11) { $step[7..10] } else { @("", "", "", "") }
    $line = Invoke-BenchRun $step[0] $step[1] $step[2] $timeoutS $step[3] $step[4] $step[5] $step[6] $p5[0] $p5[1] $p5[2] $p5[3]
  }
  $lines.Add($line)
  Write-Host ("        → " + $line)
  if ($i -lt $runPlan.Count -and $PauseS -gt 0) { Start-Sleep -Seconds $PauseS }
}
$enc8 = New-Object System.Text.UTF8Encoding($false)
if ($isP7) {
  [System.IO.File]::WriteAllLines((Join-Path $sessionRoot "summary.txt"), $lines, $enc8)
  $zipName = $resultName + ".zip"
  $rd = Get-RdResult $results $runPlan.Count $zipName
  [System.IO.File]::WriteAllLines((Join-Path $sessionRoot "rd_result.txt"), [string[]]@($rd), $enc8)
  $zip = Join-Path $outRoot $zipName
  Compress-Archive -Path $sessionRoot -DestinationPath $zip -Force
  if (-not $KeepHome -and $homeRoot -and (Test-Path $homeRoot)) {   # 측정 전용 사용자 폴더만 지운다(진짜 %APPDATA%\BoKo는 건드리지 않는다)
    Remove-Item -LiteralPath $homeRoot -Recurse -Force
    $benchHome = Split-Path -Parent $homeRoot
    if (@(Get-ChildItem -LiteralPath $benchHome -Force).Count -eq 0) { Remove-Item -LiteralPath $benchHome -Force }
  }
  Write-Host ""
  Write-Host "끝났어요! 결과 폴더와 묶음:"
  Write-Host ("    results\" + $resultName)
  Write-Host ("    results\" + $zipName)
  Write-Host ""
  Write-Output $rd
} else {
  [System.IO.File]::WriteAllLines((Join-Path $session "summary.txt"), $lines, $enc8)
  $zip = Join-Path $outRoot ("BoKo_bench_results_" + $stamp + ".zip")
  Compress-Archive -Path $session -DestinationPath $zip -Force
  Write-Host ""
  Write-Host "끝났어요! 아래 파일 하나를 개발자에게 보내 주세요:"
  Write-Host ("    " + $zip)
  Write-Host ""
}

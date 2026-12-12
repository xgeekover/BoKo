# BoKo 벤치 실행기 — Windows (PERFORMANCE_PLAN §2.3 T-4 run_bench.ps1, §3 측정 규칙, §7 BENCH). Windows PowerShell 5.1 이상.
# 하는 일: 측정 조건 확인·기록(conditions.json) · 기기 사양(device.json — 컴퓨터 이름·사용자 이름은 적지 않는다) · BoKo_bench.exe 실행 ·
#   1초마다 바깥 표본(rss.csv = WorkingSet64, cpu.csv = TotalProcessorTime 차분, gpu_util.csv = 프로세스별 GPU 3D 엔진 사용률) ·
#   외부 시간 제한(넘으면 강제 종료 = TIMEOUT) · 실행 사이 10초 쉼(MC-4) · 끝나면 결과 폴더를 zip 하나로.
# 측정 조건(§3.1 — Phase 2 수정 라운드 E-7·B-10): 실행마다 시작 전에
#   MC-1 다른 BoKo*·Godot* **실행 파일**(프로세스 이름) 0개 · MC-2 측정 전 10초 평균 CPU 사용률 ≤ -LoadMaxPct(기본 15 %).
#   둘 다 맞을 때까지 -McPollS(10 s)마다 다시 보며 최대 -McWaitS(기본 300 s = 5분) 기다린다. 그래도 MC-1이 안 맞으면 그 실행은
#   **시작하지 않는다**(skipped.json "SKIPPED"), MC-2만 안 맞으면 측정하되 conditions.json load_control_failed = true("부하 통제 실패" —
#   판정 무효, tools/development/summarize_bench.py가 센다).
# 빌드 출처(MC-6 — B-08): 실행 파일 옆 build_info.json(build_windows_bench.sh가 쓴다)을 **벤치 실행기가 직접 읽어** 결과 build에 싣는다
#   (이 스크립트는 그 파일을 결과 폴더에 복사만 — 커밋·dirty를 인수로 넘기지 않는다). -Commit·-Dirty를 주면 그 값이 이긴다(출처 "args").
# GPU 사용률은 WMI 클래스 Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine로 읽는다(성능 카운터 이름이 한국어 Windows에서
#   번역되므로 Get-Counter 경로 대신 — 클래스 이름은 번역되지 않는다). 못 읽으면 빈 칸("미측정").
# 사용: run_bench.cmd 더블클릭(이 스크립트를 부른다) 또는
#   powershell -NoProfile -ExecutionPolicy Bypass -File run_bench.ps1 [-Rep 5] [-Quick] [-Plan all|p2|p3|p4|p5] [-DeviceId RD-LOW-01] [-DeviceClass low] [-McWaitS 300]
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
# 기본 -Plan all = p2 다음 p3 다음 p4(약 80분 + 조건 기다림). -Quick = 각 1회(반복 수 미달 — 요약이 표시, 연습용).
# 이 파일은 UTF-8(BOM 있음)이어야 한다 — Windows PowerShell 5.1은 BOM이 없으면 한국어를 깨뜨린다.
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
  [double]$LoadMaxPct = 15
)
$ErrorActionPreference = "Stop"
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $here "BoKo_bench.exe"
if (-not (Test-Path $exe)) { Write-Host "BoKo_bench.exe 를 찾지 못했어요. 압축을 푼 폴더 안에서 실행해 주세요."; exit 2 }
$buildInfo = Join-Path $here "build_info.json"
$buildSource = "none"
if ($Commit -ne "" -or $Dirty -ne "") { $buildSource = "args" } elseif (Test-Path $buildInfo) { $buildSource = "build_info.json" }
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$outRoot = Join-Path $here "results"
$session = Join-Path $outRoot $stamp
New-Item -ItemType Directory -Force -Path $session | Out-Null
if (Test-Path $buildInfo) { Copy-Item -Path $buildInfo -Destination (Join-Path $session "build_info.json") -Force }

function Write-Json($obj, $path) {
  $json = $obj | ConvertTo-Json -Depth 6
  [System.IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding($false)))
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
  return @{
    device_id = $DeviceId; class = $DeviceClass
    manufacturer = $cs.Manufacturer; model = $cs.Model
    cpu = $cpu.Name.Trim(); cores = $cpu.NumberOfCores; threads = $cpu.NumberOfLogicalProcessors; base_clock_mhz = $cpu.MaxClockSpeed
    ram_mib = [int]([int64]$cs.TotalPhysicalMemory / 1MB)
    gpus = $gpus; disks = $disks
    os = ("{0} {1} (build {2})" -f $os.Caption, $os.Version, $os.BuildNumber); os_arch = $os.OSArchitecture
    laptop = ($battery.Count -gt 0)
    build_source = $buildSource
    recorded_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    note = "computer name and user name are intentionally not recorded"
  }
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

# 조건이 맞을 때까지 최대 -McWaitS 초 기다린다(E-7) → 조건 사전(conditions.json 그대로)
function Wait-Conditions {
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  while ($true) {
    $others = Get-OtherGodotCount
    $load = Get-CpuLoad10s
    $loadOk = ($load -ge 0 -and $load -le $LoadMaxPct)
    if ($others -eq 0 -and $loadOk) { break }
    if ($sw.Elapsed.TotalSeconds -ge $McWaitS) { break }
    Start-Sleep -Seconds $McPollS
  }
  return [ordered]@{
    other_godot_processes = $others; process_count_method = "executable_name"; mc1_ok = ($others -eq 0)
    cpu_load_pct_10s_before = $load; load_max_pct = $LoadMaxPct; load_ok = $loadOk; load_control_failed = (-not $loadOk)
    mc_waited_s = [int]$sw.Elapsed.TotalSeconds; mc_wait_limit_s = $McWaitS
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

$hubScene = "res://tests/performance/bench/bench_hub.tscn"
$puzzleScene = "res://tests/performance/bench/bench_puzzle.tscn"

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
  $p = Start-Process -FilePath $exe -ArgumentList $argList -PassThru -WorkingDirectory $here `
       -RedirectStandardOutput (Join-Path $dir "stdout.log") -RedirectStandardError (Join-Path $dir "stderr.log")
  $null = $p.Handle   # 끝난 뒤 ExitCode를 읽으려면 핸들을 먼저 잡아 둔다(Start-Process -PassThru의 알려진 동작)
  $rss = New-Object System.Collections.Generic.List[string]; $rss.Add("t_s,rss_kib,peak_kib")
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
      $rss.Add(("{0:F2},{1},{2}" -f $t, $ws, $pk))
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
  $exit = if ($timedOut) { "TIMEOUT" } else { [string]$p.ExitCode }
  $resultFile = Join-Path $dir ($runId + ".json")
  $fps = ""; $gpuTimer = ""; $status = "MISSING"
  if (Test-Path $resultFile) {
    try {
      $r = Get-Content -Raw -Encoding UTF8 $resultFile | ConvertFrom-Json
      $status = [string]$r.result; $fps = [string]$r.summary.fps_avg; $gpuTimer = [string]$r.gpu_timer_supported
    } catch { $status = "UNREADABLE" }
  }
  if ($timedOut) { $status = "TIMEOUT"; Write-Json @{ result = "TIMEOUT"; timeout_s = $timeoutS } (Join-Path $dir "timeout.json") }
  return ("{0}{1}`t{2}`t{3}`texit={4}`tresult={5}`tfps_avg={6}`tgpu_timer_supported={7}`tmc2={8}" -f $bench, $kind, $rep, $measurement, $exit,
          $status, $fps, $gpuTimer, $mc2)
}

Write-Host ""
Write-Host "BoKo 성능 측정을 시작해요. 화면이 몇 번 바뀌어도 그대로 두세요(약 80분 — -Quick이면 약 16분, -Plan p3이면 약 50분, -Plan p4이면 약 6분, -Plan p5이면 약 40분)."
Write-Host "그동안 다른 프로그램은 닫아 두고, 노트북이면 전원선을 꽂아 주세요."
Write-Host "(컴퓨터가 바쁘면 측정마다 최대 5분까지 조용해지기를 기다려요.)"
Write-Host ""
Write-Json (Get-DeviceInfo) (Join-Path $session "device.json")
$plan = New-Object System.Collections.Generic.List[object]
$reps = if ($Quick) { 1 } else { $Rep }
if ($Plan -ne "all" -and $Plan -ne "p2" -and $Plan -ne "p3" -and $Plan -ne "p4" -and $Plan -ne "p5") { Write-Host "-Plan 은 all, p2, p3, p4, p5 중 하나예요."; exit 2 }
if ($Plan -eq "all" -or $Plan -eq "p2") {
  for ($r = 1; $r -le $reps; $r++) {
    $plan.Add(@("BENCH-00", $r, "real_use", "", "", "", "")); $plan.Add(@("BENCH-02", $r, "real_use", $hubScene, "", "", ""))
    $plan.Add(@("BENCH-01", $r, "real_use", "", "", "", "")); $plan.Add(@("BENCH-02", $r, "real_use", "", "", "", ""))
  }
  if (-not $Quick) { for ($r = 1; $r -le 3; $r++) { $plan.Add(@("BENCH-02", $r, "headroom", $hubScene, "", "", "")) } }
}
if ($Plan -eq "all" -or $Plan -eq "p3") {
  for ($r = 1; $r -le $reps; $r++) {
    $plan.Add(@("BENCH-01", $r, "real_use", $puzzleScene, "low", "A", "run"))
    foreach ($q in @("low", "medium")) {
      $plan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, $q, "A", "run")); $plan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, $q, "B", "run"))
    }
    $plan.Add(@("BENCH-09", $r, "real_use", $puzzleScene, "low", "A", "run")); $plan.Add(@("BENCH-09", $r, "real_use", $puzzleScene, "low", "B", "run"))
    $plan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, "low", "A", "edit")); $plan.Add(@("BENCH-09", $r, "headroom", $puzzleScene, "low", "B", "edit"))
  }
}
if ($Plan -eq "all" -or $Plan -eq "p4") {
  for ($r = 1; $r -le $reps; $r++) { $plan.Add(@("BENCH-05", $r, "real_use", "", "low", "", "")) }
}
if ($Plan -eq "p5") {
  # 한 줄 = bench, 회차, 측정, 장면, 품질, 방식, 구간, 월드, 모듈 묶음, 워밍업 s, 창 s(run_bench.sh --plan p5와 같은 순서)
  $p5Worlds = @("adventure_island", "robo_factory", "mystery_forest", "space_adventure")
  for ($r = 1; $r -le $reps; $r++) {
    foreach ($w in $p5Worlds) { $plan.Add(@("BENCH-05", $r, "real_use", "", "low", "", "", $w, "real", "3", "10")) }
    $plan.Add(@("BENCH-05", $r, "real_use", "", "low", "", "", "sky_garden", "rehearsal", "3", "10"))
    $plan.Add(@("BENCH-08", $r, "real_use", "", "low", "", "", "", "real", "1", "5"))
    $plan.Add(@("BENCH-08", $r, "real_use", "", "low", "", "", "", "rehearsal", "1", "5"))
    if ($r -le 3) { $plan.Add(@("BENCH-03", $r, "real_use", "", "low", "", "", "", "map", "3", "30")) }
  }
}
Write-Json ([ordered]@{ format = "boko.bench_plan"; schema_version = 1; launcher = "tests/performance/launcher/run_bench.ps1";
                        plan = $Plan; reps = [ordered]@{ real_use = $reps; headroom = $(if ($Quick) { 0 } else { 3 }); pt_ab = $reps; transition = $reps };
                        contract = [ordered]@{ real_use = 5; headroom = 3; sweep = 3; cold = 5; warm1 = 5; pt_ab = 5 };
                        runs_planned = $plan.Count; mc = [ordered]@{ wait_s = $McWaitS; poll_s = $McPollS; load_max_pct = $LoadMaxPct };
                        quick = [bool]$Quick; device_id = $DeviceId; device_class = $DeviceClass;
                        started_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") }) (Join-Path $session "plan.json")
$lines = New-Object System.Collections.Generic.List[string]
$i = 0
foreach ($step in $plan) {
  $i++
  Write-Host ("[{0}/{1}] {2} {3}회차 ({4}) 측정 중…" -f $i, $plan.Count, $step[0], $step[1], $step[2])
  $timeoutS = if ($step[0] -eq "BENCH-05") { 600 } else { 120 }
  $p5 = if ($step.Count -ge 11) { $step[7..10] } else { @("", "", "", "") }
  $line = Invoke-BenchRun $step[0] $step[1] $step[2] $timeoutS $step[3] $step[4] $step[5] $step[6] $p5[0] $p5[1] $p5[2] $p5[3]
  $lines.Add($line)
  Write-Host ("        → " + $line)
  if ($i -lt $plan.Count) { Start-Sleep -Seconds 10 }
}
[System.IO.File]::WriteAllLines((Join-Path $session "summary.txt"), $lines, (New-Object System.Text.UTF8Encoding($false)))
$zip = Join-Path $outRoot ("BoKo_bench_results_" + $stamp + ".zip")
Compress-Archive -Path $session -DestinationPath $zip -Force
Write-Host ""
Write-Host "끝났어요! 아래 파일 하나를 개발자에게 보내 주세요:"
Write-Host ("    " + $zip)
Write-Host ""

# BoKo 벤치 실행기 — Windows (PERFORMANCE_PLAN §2.3 T-4 run_bench.ps1, §3 측정 규칙, §7 BENCH). Windows PowerShell 5.1 이상.
# 하는 일: 측정 조건 기록(conditions.json) · 기기 사양(device.json — 컴퓨터 이름·사용자 이름은 적지 않는다) · BoKo_bench.exe 실행 ·
#   1초마다 바깥 표본(rss.csv = WorkingSet64, cpu.csv = TotalProcessorTime 차분, gpu_util.csv = 프로세스별 GPU 3D 엔진 사용률) ·
#   외부 시간 제한(넘으면 강제 종료 = TIMEOUT) · 실행 사이 10초 쉼(MC-4) · 끝나면 결과 폴더를 zip 하나로.
# GPU 사용률은 WMI 클래스 Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine로 읽는다(성능 카운터 이름이 한국어 Windows에서
#   번역되므로 Get-Counter 경로 대신 — 클래스 이름은 번역되지 않는다). 못 읽으면 빈 칸("미측정").
# 사용: run_bench.cmd 더블클릭(이 스크립트를 부른다) 또는
#   powershell -NoProfile -ExecutionPolicy Bypass -File run_bench.ps1 [-Rep 5] [-Quick] [-DeviceId RD-LOW-01] [-DeviceClass low]
# 계획(P2-D): BENCH-00 1회 → (BENCH-02 허브 = 조립된 시험 허브 실제 장면 · BENCH-01 대리 · BENCH-02 대리) × Rep → BENCH-02 허브 여유 측정 3회.
# 이 파일은 UTF-8(BOM 있음)이어야 한다 — Windows PowerShell 5.1은 BOM이 없으면 한국어를 깨뜨린다.
param(
  [int]$Rep = 5,
  [switch]$Quick,
  [string]$DeviceId = "RD-LOW-01",
  [string]$DeviceClass = "low",
  [string]$Quality = "low",
  [string]$Commit = "",
  [string]$Dirty = "false"
)
$ErrorActionPreference = "Stop"
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $here "BoKo_bench.exe"
if (-not (Test-Path $exe)) { Write-Host "BoKo_bench.exe 를 찾지 못했어요. 압축을 푼 폴더 안에서 실행해 주세요."; exit 2 }
if ($Commit -eq "" -and (Test-Path (Join-Path $here "build_info.json"))) {
  try {
    $bi = Get-Content -Raw -Encoding UTF8 (Join-Path $here "build_info.json") | ConvertFrom-Json
    $Commit = [string]$bi.git_commit
    $Dirty = ([string]$bi.git_dirty).ToLower()
  } catch { }
}
$stamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")
$outRoot = Join-Path $here "results"
$session = Join-Path $outRoot $stamp
New-Item -ItemType Directory -Force -Path $session | Out-Null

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
    recorded_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    note = "computer name and user name are intentionally not recorded"
  }
}

function Get-Conditions {
  $others = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like "BoKo*" -or $_.ProcessName -like "Godot*" }).Count
  $loads = @()
  for ($i = 0; $i -lt 10; $i++) {
    try {
      $loads += [double](Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
    } catch { }
    Start-Sleep -Milliseconds 1000
  }
  $avg = if ($loads.Count -gt 0) { ($loads | Measure-Object -Average).Average } else { -1 }
  $power = "unknown"
  $bat = @(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
  if ($bat.Count -eq 0) { $power = "ac(desktop)" } elseif ($bat[0].BatteryStatus -eq 2) { $power = "ac" } else { $power = "battery" }
  return @{ other_godot_processes = $others; cpu_load_pct_10s_before = [math]::Round($avg, 1); load_ok = ($avg -ge 0 -and $avg -le 15);
            power = $power; recorded_at_utc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") }
}

function Get-GpuUtil([int]$procId) {
  try {
    $rows = @(Get-CimInstance -ClassName Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -Filter ("Name LIKE 'pid_{0}_%engtype_3D'" -f $procId))
    if ($rows.Count -eq 0) { return "" }
    return [string](($rows | Measure-Object -Property UtilizationPercentage -Sum).Sum)
  } catch { return "" }
}

$hubScene = "res://tests/performance/bench/bench_hub.tscn"

function Invoke-BenchRun($bench, [int]$rep, $measurement, [int]$timeoutS, $scene) {
  $kind = if ($scene) { "hub" } else { "" }
  $runId = "{0}-{1}{2}-r{3}-{4}" -f $stamp, $bench, $kind, $rep, $measurement
  $dir = Join-Path $session $runId
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  Write-Json (Get-Conditions) (Join-Path $dir "conditions.json")
  # 시작 씬은 실행 파일 옆 override.cfg가 정한다(공식 릴리스 템플릿은 명령줄 씬 경로를 거부한다)
  $argList = @("--fullscreen", "--", ("--bench=" + $bench), ("--rep=" + $rep),
               ("--quality=" + $Quality), ("--measurement=" + $measurement), ('"--bench-out=' + $dir + '"'), ("--run-id=" + $runId),
               ("--device-id=" + $DeviceId), ("--device-class=" + $DeviceClass), ("--build-commit=" + $Commit), ("--build-dirty=" + $Dirty))
  if ($scene) { $argList += ("--scene=" + $scene) }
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
  return ("{0}{1}`t{2}`t{3}`texit={4}`tresult={5}`tfps_avg={6}`tgpu_timer_supported={7}" -f $bench, $kind, $rep, $measurement, $exit, $status, $fps, $gpuTimer)
}

Write-Host ""
Write-Host "BoKo 성능 측정을 시작해요. 화면이 몇 번 바뀌어도 그대로 두세요(약 20분 — -Quick이면 약 4분)."
Write-Host "그동안 다른 프로그램은 닫아 두고, 노트북이면 전원선을 꽂아 주세요."
Write-Host ""
Write-Json (Get-DeviceInfo) (Join-Path $session "device.json")
$plan = New-Object System.Collections.Generic.List[object]
if ($Quick) {
  $plan.Add(@("BENCH-00", 1, "real_use", "")); $plan.Add(@("BENCH-02", 1, "real_use", $hubScene)); $plan.Add(@("BENCH-01", 1, "real_use", ""))
} else {
  $plan.Add(@("BENCH-00", 1, "real_use", ""))
  for ($r = 1; $r -le $Rep; $r++) {
    $plan.Add(@("BENCH-02", $r, "real_use", $hubScene)); $plan.Add(@("BENCH-01", $r, "real_use", "")); $plan.Add(@("BENCH-02", $r, "real_use", ""))
  }
  for ($r = 1; $r -le 3; $r++) { $plan.Add(@("BENCH-02", $r, "headroom", $hubScene)) }
}
$lines = New-Object System.Collections.Generic.List[string]
$i = 0
foreach ($step in $plan) {
  $i++
  Write-Host ("[{0}/{1}] {2} {3}회차 ({4}) 측정 중…" -f $i, $plan.Count, $step[0], $step[1], $step[2])
  $line = Invoke-BenchRun $step[0] $step[1] $step[2] 120 $step[3]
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

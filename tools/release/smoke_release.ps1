# BoKo 릴리스 스모크 — Windows **초안**(P8-P, TEST_PLAN 6.2절 REQ-PROC-182 · D-166 결정 12). Windows PowerShell 5.1 이상.
# !! 이 스크립트는 아직 한 번도 돌려 보지 않았다(D-165 ① — Windows 실행 확인은 미룸). 결과를 증거로 쓰기 전에 실제 Windows에서 먼저 확인할 것 !!
# macOS·Linux용 smoke_release.sh와 같은 뜻: 받은 zip을 새 폴더에 풀어 게임을 켜고 게임 로그를 읽는다. BoKo.exe는 GUI 프로그램이라 화면 출력이 없다 —
# 판정은 로그 파일(%APPDATA%\BoKo\logs\boko.log)로만 한다. 아이의 진짜 저장 폴더를 건드리지 않게 자식 프로세스의 APPDATA를 임시 폴더로 바꾼다
# (게임이 APPDATA를 따르는지는 추정 — 임시 폴더에 로그가 없으면 FAIL로 끝난다).
# 창이 몇 초 떴다가 스스로 닫힌다(--quit-after). 창 닫기 길을 지나지 않으므로 남은 인스턴스 잠금은 임시 폴더와 함께 지운다.
# 사용: powershell.exe -NoProfile -ExecutionPolicy Bypass -File smoke_release.ps1 -Package <BoKo-…-windows-x86_64.zip> -Sha256 <64자> [-Modules 4] [-KeepWork]
#   -Sha256 = 함께 받은 BoKo-…-SHA256SUMS.txt의 그 파일 줄(64자). 다르면 풀지 않고 끝난다.
# 마지막 줄: RELEASE_SMOKE RESULT: PASS|FAIL os=windows … (종료 0 | 1). 이 파일은 UTF-8(BOM 있음)이어야 한다 — PowerShell 5.1은 BOM이 없으면 한국어를 깨뜨린다.
param(
  [Parameter(Mandatory = $true)][string]$Package,
  [Parameter(Mandatory = $true)][string]$Sha256,
  [int]$Modules = 4,
  [int]$QuitAfter = 480,
  [int]$TimeoutS = 90,
  [switch]$KeepWork
)
$ErrorActionPreference = "Stop"
$reasons = New-Object System.Collections.Generic.List[string]
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("boko_smoke_" + [System.Guid]::NewGuid().ToString("N"))
$oldAppData = $env:APPDATA
$loaded = -1; $quarantined = -1; $errors = -1

function Finish([string]$verdict) {
  $env:APPDATA = $oldAppData
  if (-not $KeepWork -and (Test-Path -LiteralPath $work)) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
  $why = if ($reasons.Count -gt 0) { $reasons -join "," } else { "-" }
  Write-Output ("RELEASE_SMOKE RESULT: {0} os=windows loaded={1} quarantined={2} errors={3} reasons={4} draft=never_verified" -f $verdict, $loaded, $quarantined, $errors, $why)
  if ($verdict -eq "PASS") { exit 0 } else { exit 1 }
}

function Read-LogData([string[]]$lines, [string]$mark) {
  $found = @($lines | Where-Object { $_.Contains($mark) })
  if ($found.Count -ne 1) { return $null }
  $at = $found[0].IndexOf("{", $found[0].IndexOf($mark))
  if ($at -lt 0) { return $null }
  try { return ($found[0].Substring($at) | ConvertFrom-Json) } catch { return $null }
}

try {
  $got = (Get-FileHash -LiteralPath $Package -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($got -ne $Sha256.ToLowerInvariant()) { $reasons.Add("package_hash"); Finish "FAIL" }
  New-Item -ItemType Directory -Path $work | Out-Null
  $appData = Join-Path $work "appdata"
  New-Item -ItemType Directory -Path $appData | Out-Null
  Expand-Archive -LiteralPath $Package -DestinationPath (Join-Path $work "game")
  $dir = Join-Path (Join-Path $work "game") "BoKo"
  $exe = Join-Path $dir "BoKo.exe"
  $pck = Join-Path $dir "BoKo.pck"
  if (-not (Test-Path -LiteralPath $exe) -or -not (Test-Path -LiteralPath $pck)) { $reasons.Add("exe_or_pck_missing"); Finish "FAIL" }
  if (Test-Path -LiteralPath (Join-Path $dir "override.cfg")) { $reasons.Add("override_in_package") }
  $before = (Get-FileHash -LiteralPath $exe).Hash + (Get-FileHash -LiteralPath $pck).Hash

  $env:APPDATA = $appData
  $p = Start-Process -FilePath $exe -ArgumentList @("--quit-after", "$QuitAfter") -WorkingDirectory $dir -PassThru
  $null = $p.Handle   # 끝난 뒤 ExitCode를 읽으려면 핸들을 먼저 잡아야 한다(PowerShell 5.1)
  if (-not $p.WaitForExit($TimeoutS * 1000)) { $p.Kill(); $p.WaitForExit(); $reasons.Add("timeout") }
  elseif ($p.ExitCode -ne 0) { $reasons.Add("exit_" + $p.ExitCode) }
  $env:APPDATA = $oldAppData

  $log = Join-Path $appData "BoKo\logs\boko.log"
  if (-not (Test-Path -LiteralPath $log)) { $reasons.Add("log_not_in_isolated_folder"); Finish "FAIL" }
  $lines = @(Get-Content -LiteralPath $log -Encoding UTF8)
  $built = Read-LogData $lines " boot services assembled "
  if ($null -eq $built -or $built.profile -ne "release" -or $built.boot_errors -ne 0 -or $built.lock -ne "acquired") { $reasons.Add("assembled_line") }
  $mods = Read-LogData $lines " module modules discovered "
  if ($null -eq $mods) { $reasons.Add("modules_line") } else { $loaded = $mods.loaded; $quarantined = $mods.quarantined }
  if ($loaded -ne $Modules) { $reasons.Add("loaded") }
  if ($quarantined -ne 0) { $reasons.Add("quarantined") }
  if (@($lines | Where-Object { $_.Contains(" boot boot finished ") }).Count -ne 1) { $reasons.Add("boot_finished_line") }
  $errors = @($lines | Where-Object { $_ -cmatch "ERROR|CRITICAL" }).Count
  if ($errors -ne 0) { $reasons.Add("error_lines") }
  $after = (Get-FileHash -LiteralPath $exe).Hash + (Get-FileHash -LiteralPath $pck).Hash
  if ($after -ne $before) { $reasons.Add("game_files_changed") }
} catch {
  $reasons.Add("script_error:" + $_.Exception.GetType().Name)
}
if ($reasons.Count -eq 0) { Finish "PASS" } else { Finish "FAIL" }

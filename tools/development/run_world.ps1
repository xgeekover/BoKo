# 개발용 월드 런처(Windows — run_world.sh와 같은 인수, MODULE_SYSTEM §8.1 · OD-14 ⑥ — P4-G 단계 3). 디버그 빌드(편집기 실행 파일) 전용.
#   .\tools\development\run_world.ps1 <module_id> [<stage_id> | -Map] [-UnlockAll] [-Solve] [-NoDeps] [-ModuleRoot res://…] [-Headless]
# 저장 = 개발 저장(user://dev/). Godot = $env:GODOT_BIN 또는 PATH의 godot(4.7.2). 실기기 확인은 P8(Windows 기기 — 사람 몫).
param(
    [Parameter(Mandatory = $true, Position = 0)][ValidatePattern('^[a-z0-9_]+$')][string]$Module,
    [Parameter(Position = 1)][string]$Stage = "",
    [switch]$Map,
    [switch]$UnlockAll,
    [switch]$Solve,
    [switch]$NoDeps,
    [string]$ModuleRoot = "",
    [switch]$Headless
)
$ErrorActionPreference = "Stop"
$Repo = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$Godot = if ($env:GODOT_BIN) { $env:GODOT_BIN } else { (Get-Command godot -ErrorAction SilentlyContinue).Source }
if (-not $Godot) { Write-Error "Godot 4.7.2를 찾지 못했어요(GODOT_BIN 또는 PATH의 godot)."; exit 1 }
$Version = (& $Godot --version | Select-Object -First 1)
if (-not $Version.StartsWith("4.7.2.")) { Write-Error "Godot 버전이 4.7.2가 아니에요(지금: $Version)."; exit 1 }
$Start = "--start=hub"
if ($Map) { $Start = "--start=world_map" }
elseif ($Stage -ne "") { $Start = "--start=stage:$Stage" }
$UserArgs = @("--only-module=$Module", $Start, "--dev-save")
if ($UnlockAll) { $UserArgs += "--unlock-all" }
if ($Solve) { $UserArgs += "--dev-solve" }
if ($NoDeps) { $UserArgs += "--no-deps" }
if ($ModuleRoot -ne "") { $UserArgs += "--module-root=$ModuleRoot" }
Set-Location $Repo
& $Godot --headless --path . --import | Out-Null
$EngineArgs = @()
if ($Headless) { $EngineArgs += "--headless" }
Write-Host "모듈 $Module 만 켜고 엽니다: $Start"
& $Godot @EngineArgs --path . -- @UserArgs

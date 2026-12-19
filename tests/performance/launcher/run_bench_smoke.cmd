@echo off
rem BoKo bench launcher (Windows) - Phase 7 SMOKE plan: each scene once (about 10-15 minutes). PERFORMANCE_PLAN section 2.4.
rem Double-click this file. It runs run_bench.ps1 -Plan smoke next to it (same plan as run_matrix.sh --plan smoke).
rem Results: results\<date>_<device>_P7_smoke_<commit7>\ and the same name .zip. The last line RD_RESULT is the summary.
rem Extra options are passed through, e.g.: run_bench_smoke.cmd -DeviceId RD-LOW-01 -Screenshots
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_bench.ps1" -Plan smoke %*
echo.
pause

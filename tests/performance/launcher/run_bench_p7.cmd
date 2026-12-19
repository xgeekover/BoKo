@echo off
rem BoKo bench launcher (Windows) - Phase 7 main plan p7: 140 runs (about 3-4 hours, puzzle card open and closed in steps 1 and 4). PERFORMANCE_PLAN section 2.4.
rem Double-click this file. It runs run_bench.ps1 -Plan p7 next to it (same plan as run_matrix.sh --plan p7).
rem Do not use the computer while it runs. Keep the power cable plugged in.
rem Results: results\<date>_<device>_P7_p7_<commit7>\ and the same name .zip. The last line RD_RESULT is the summary.
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_bench.ps1" -Plan p7 %*
echo.
pause

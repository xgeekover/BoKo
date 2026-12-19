@echo off
rem BoKo bench launcher (Windows) - Phase 7 long run soak: BENCH-06 for 2 hours (about 2 hours 10 minutes). PERFORMANCE_PLAN section 2.4.
rem Before starting: turn off sleep, screen saver and screen lock, pause Windows Update, plug in the power cable.
rem Double-click this file. It runs run_bench.ps1 -Plan soak next to it (same plan as run_matrix.sh --plan soak).
rem Length: bench argument --soak-s=7200 (2 hours, at least 20 laps). The 44-stage memory pass is a separate run: -Plan soak -SoakPass stages (only when asked).
rem Results: results\<date>_<device>_P7_soak_<commit7>\ and the same name .zip. The last line RD_RESULT is the summary.
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_bench.ps1" -Plan soak %*
echo.
pause

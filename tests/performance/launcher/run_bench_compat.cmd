@echo off
rem BoKo bench launcher (Windows) - Phase 7 optional plan compat: ANGLE and plain OpenGL graphics paths in turn (about 20 minutes).
rem Double-click this file. It runs run_bench.ps1 -Plan compat next to it (same plan as run_matrix.sh --plan compat).
rem Results: results\<date>_<device>_P7_compat_<commit7>\ and the same name .zip. The last line RD_RESULT is the summary.
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_bench.ps1" -Plan compat %*
echo.
pause

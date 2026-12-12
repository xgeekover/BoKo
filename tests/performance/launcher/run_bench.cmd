@echo off
rem BoKo bench launcher (Windows) - double-click this file. It runs run_bench.ps1 next to it.
rem PERFORMANCE_PLAN section 2.3 (run_bench.ps1). Results: results\BoKo_bench_results_<time>.zip
rem Extra options are passed through, e.g.: run_bench.cmd -Quick   or   run_bench.cmd -Plan p5 (P5 worlds/boot/world map)
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_bench.ps1" %*
echo.
pause

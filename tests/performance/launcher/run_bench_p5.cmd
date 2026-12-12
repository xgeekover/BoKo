@echo off
rem BoKo bench launcher (Windows) - P5 plan: four worlds + rehearsal module, boot/module discovery, world map (about 40 minutes).
rem Double-click this file. It runs run_bench.ps1 -Plan p5 next to it (same plan as run_bench.sh --plan p5).
rem Results: results\BoKo_bench_results_<time>.zip
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_bench.ps1" -Plan p5 %*
echo.
pause

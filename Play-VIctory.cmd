@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem ============================================================
rem  Quality toggles. 0 = full quality, 1 = speed shortcut.
rem  Rings were fixed with all three at 0. If FPS dips, set ONE
rem  back to 1 at a time, delete nothing, and retest.
rem ============================================================
set "Q_THIN=0"
set "Q_LEVELS_ON_DEMAND=0"
set "Q_TEXTURE_NO_WAIT=0"
set "Q_CACHE_NAME=cache-quality"

if not "%~1"=="" if /i not "%~1"=="pareto-residency" (
  echo Usage: Play-VIctory.cmd pareto-residency 1>&2
  exit /b 2
)
if not defined VICTORY_GAME_DIR set "VICTORY_GAME_DIR=%~dp0..\GTA6.Xbox.v1.0.2.1"
if not "%~1"=="" if /i not "%~1"=="pareto-residency" (
  echo Usage: Play-VIctory.cmd pareto-residency 1>&2
  exit /b 2
)
set "runner=%~dp0victory-3d-rtx-pareto-residency.exe"
if not exist "%runner%" set "runner=%~dp0target\release\victory.exe"
if not exist "%runner%" (
  echo Extract the Windows release or run cargo build --release --locked -p victory. 1>&2
  exit /b 2
)

if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=1.5"
if not defined VICTORY_CACHE_DIR set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\VIctory\%Q_CACHE_NAME%"
if not exist "%VICTORY_CACHE_DIR%" mkdir "%VICTORY_CACHE_DIR%"
if not exist "%VICTORY_CACHE_DIR%" (
  echo Could not create cache folder: %VICTORY_CACHE_DIR% 1>&2
  exit /b 2
)
if not defined VICTORY_TEXTURE_NO_WAIT set "VICTORY_TEXTURE_NO_WAIT=%Q_TEXTURE_NO_WAIT%"
if not defined VICTORY_RELAY set "VICTORY_RELAY=2"
if not defined VICTORY_WIDE_BACK set "VICTORY_WIDE_BACK=1"
if not defined VICTORY_CARD_REHASH_RUNS set "VICTORY_CARD_REHASH_RUNS=1"
if not defined VICTORY_JOIN_COPIES set "VICTORY_JOIN_COPIES=1"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=1"
if not defined VICTORY_CARD_STEPS set "VICTORY_CARD_STEPS=2"
if not defined VICTORY_INDIRECT_BATCH set "VICTORY_INDIRECT_BATCH=2"
if not defined VICTORY_MAP_THREADS set "VICTORY_MAP_THREADS=1"
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=1"
if not defined VICTORY_SHOW_AFTER set "VICTORY_SHOW_AFTER=1"
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=0.8"
if not defined VICTORY_THIN set "VICTORY_THIN=%Q_THIN%"
if not defined VICTORY_JOIN_PARTS set "VICTORY_JOIN_PARTS=8"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=1"
if not defined VICTORY_LEVELS_ON_DEMAND set "VICTORY_LEVELS_ON_DEMAND=%Q_LEVELS_ON_DEMAND%"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=64"
if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=warn"

set "logfile=%~dp0victory-launcher.log"
>>"%logfile%" echo ---- %DATE% %TIME% ----
>>"%logfile%" echo GAME_DIR=%VICTORY_GAME_DIR%
>>"%logfile%" echo CACHE_DIR=%VICTORY_CACHE_DIR%
>>"%logfile%" echo THIN=%VICTORY_THIN% LEVELS_ON_DEMAND=%VICTORY_LEVELS_ON_DEMAND% TEXTURE_NO_WAIT=%VICTORY_TEXTURE_NO_WAIT%
>>"%logfile%" echo RUNNER=%runner%

"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-s --execute
set "rc=%errorlevel%"
>>"%logfile%" echo
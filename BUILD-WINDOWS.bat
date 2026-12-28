@echo off
setlocal
cd /d "%~dp0"
echo == LiteSur builder for Windows ==
echo This builds the ISO inside a Debian container. Nothing Linux gets installed as your OS.
echo.
where docker >nul 2>nul
if errorlevel 1 (
  echo Docker is not installed / not in PATH.
  echo Two options:
  echo   1. Install Docker Desktop, open it once, then double-click this file again.
  echo   2. No-install route: upload this folder to a GitHub repo, go to Actions,
  echo      run "Build LiteSur ISO", download the artifact when it finishes.
  echo.
  pause
  exit /b 1
)
docker info >nul 2>nul
if errorlevel 1 (
  echo Docker is installed but not running. Open Docker Desktop, wait for it to say Running, try again.
  pause
  exit /b 1
)
echo Building... this takes a while, leave this window open.
docker run --rm --privileged -v "%CD%:/src" debian:trixie bash /src/build-inside.sh
if errorlevel 1 (
  echo.
  echo BUILD FAILED. Send the last lines of build.log
  pause
  exit /b 1
)
echo.
echo DONE. LiteSur-1.0-amd64.iso is in this folder.
dir LiteSur-1.0-amd64.iso
pause

@echo off
setlocal

cd /d "%~dp0"

set "PYTHON_EXE="
set "PYTHON_ARGS="

where py >nul 2>nul
if not errorlevel 1 (
  set "PYTHON_EXE=py"
  set "PYTHON_ARGS=-3"
)

if not defined PYTHON_EXE (
  where python >nul 2>nul
  if not errorlevel 1 (
    set "PYTHON_EXE=python"
    set "PYTHON_ARGS="
  )
)

if not defined PYTHON_EXE (
  echo Python was not found in PATH.
  echo Opening index.html directly instead.
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~dp0index.html'"
  exit /b 0
)

for /f "delims=" %%P in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "$listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0); $listener.Start(); $port = $listener.LocalEndpoint.Port; $listener.Stop(); Write-Output $port"') do set "PORT=%%P"

echo %PORT%| findstr /r "^[0-9][0-9]*$" >nul
if errorlevel 1 (
  echo Could not choose a valid local port.
  echo Opening index.html directly instead.
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~dp0index.html'"
  exit /b 0
)

echo Starting Mostar site at http://127.0.0.1:%PORT%/
if defined PYTHON_ARGS (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -WindowStyle Minimized -FilePath '%PYTHON_EXE%' -ArgumentList '-3','-m','http.server','%PORT%','--bind','127.0.0.1'"
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -WindowStyle Minimized -FilePath '%PYTHON_EXE%' -ArgumentList '-m','http.server','%PORT%','--bind','127.0.0.1'"
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Sleep -Seconds 2; Start-Process -FilePath 'http://127.0.0.1:%PORT%/'"

echo.
echo Site opened in your browser.
echo The server is running in a separate minimized window.
echo Close the minimized server window to stop the site.
exit /b 0

@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Rode primeiro o configurar-notebook.cmd
  pause
  exit /b 1
)
".venv\Scripts\python.exe" tools\publicar_tcc.py %*
pause

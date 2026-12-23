@echo off
setlocal
cd /d "%~dp0"

where py >nul 2>nul
if errorlevel 1 goto TryPython
py -3 -c "import tkinter" >nul 2>nul
if errorlevel 1 goto TryPython
py -3 "%~dp0gui.py"
exit /b %errorlevel%

:TryPython
where python >nul 2>nul
if errorlevel 1 goto TryLocalPython
python -c "import tkinter" >nul 2>nul
if errorlevel 1 goto TryLocalPython
python "%~dp0gui.py"
exit /b %errorlevel%

:TryLocalPython
if not exist "C:\msys64\ucrt64\bin\python.exe" goto MissingPython
"C:\msys64\ucrt64\bin\python.exe" -c "import tkinter" >nul 2>nul
if errorlevel 1 goto MissingPython
"C:\msys64\ucrt64\bin\python.exe" "%~dp0gui.py"
exit /b %errorlevel%

:MissingPython
echo Could not find Python 3 with Tkinter.
echo Install Python 3 with Tcl/Tk support, then run this task again.
pause
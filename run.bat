@echo off
setlocal
cd /d "%~dp0"
title India House Price Predictor

rem Python: installed if missing. The app itself runs on R, so carry on either way.
call :find_python
if defined PY goto r
echo Python is not installed. Installing it now with winget.
where winget >nul 2>nul
if errorlevel 1 goto no_python
winget install --exact --id Python.Python.3.13 --source winget
call :find_python
if defined PY goto r
:no_python
echo Python could not be installed automatically. You can get it from https://www.python.org/downloads/
echo Carrying on, because this app only needs R.
echo.

:r
if defined PY echo Python found: %PY%
call :find_r
if defined RS goto start

echo R is not installed. Installing it now with winget.
echo If Windows asks for permission, choose Yes.
echo.
where winget >nul 2>nul
if errorlevel 1 goto manual
winget install --exact --id RProject.R --source winget
call :find_r
if defined RS goto start

:manual
echo.
echo R could not be installed automatically. Opening the download page.
echo Install R from there, then double-click run.bat again.
start "" "https://cran.r-project.org/bin/windows/base/"
pause
exit /b 1

:start
echo Using "%RS%"
echo Starting. The first run installs R packages, which can take a few minutes.
"%RS%" run.R
pause
exit /b

rem Look for R on the PATH first, then in the usual install folders.
:find_r
set "RS="
where Rscript >nul 2>nul && set "RS=Rscript"
if defined RS exit /b
for /d %%D in ("%ProgramFiles%\R\R-*" "%LOCALAPPDATA%\Programs\R\R-*") do if exist "%%~D\bin\Rscript.exe" set "RS=%%~D\bin\Rscript.exe"
exit /b

rem The Microsoft Store placeholder also answers to "python", so test that it really runs.
:find_python
set "PY="
for %%P in (python.exe py.exe "%LOCALAPPDATA%\Programs\Python\Python313\python.exe" "%ProgramFiles%\Python313\python.exe" "%USERPROFILE%\miniforge3\python.exe") do if not defined PY call :try_python %%P
exit /b

:try_python
%1 -c "exit(0)" >nul 2>nul
if not errorlevel 1 set PY=%1
exit /b

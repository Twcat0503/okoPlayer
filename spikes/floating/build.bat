@echo off
setlocal
set "HERE=%~dp0"
for %%i in ("%HERE%..\..\target") do set "TARGET=%%~fi"
set "OUT=%TARGET%\spike-floating"
set "R=%TARGET%\bern-winrt"
set "F=%R%\packages\microsoft.windowsappsdk.foundation.2.3.12"
set "W=%R%\packages\microsoft.windowsappsdk.winui.2.3.9"
set "X=%R%\packages\microsoft.windowsappsdk.interactiveexperiences.2.1.9"
if not exist "%F%" echo Build okoPlayer once first: its packages are used here.& exit /b 1
for /f "usebackq delims=" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS=%%i"
call "%VS%\VC\Auxiliary\Build\vcvarsall.bat" x64 >nul || exit /b 1
if not exist "%OUT%" mkdir "%OUT%"
set FLAGS=/nologo /std:c++20 /EHsc /MD /O1 /bigobj /permissive- /utf-8 /W3 /D_CRT_SECURE_NO_WARNINGS /DUNICODE /D_UNICODE /DNOMINMAX /DWIN32_LEAN_AND_MEAN /I"%R%\winrt-10.0.26100.0-2.3.9" /I"%F%\include" /I"%W%\include" /I"%X%\include" /Fo"%OUT%\\" /Fp"%OUT%\pch.pch"
if not exist "%OUT%\pch.pch" cl %FLAGS% /c /Yc"pch.h" "%HERE%pch.cpp" || exit /b 1
cl %FLAGS% /Yu"pch.h" "%HERE%spike.cpp" "%OUT%\pch.obj" /link /OUT:"%OUT%\spike.exe" /SUBSYSTEM:CONSOLE /MANIFEST:EMBED /MANIFESTINPUT:"%HERE%app.manifest" "%F%\lib\native\x64\Microsoft.WindowsAppRuntime.Bootstrap.lib" windowsapp.lib user32.lib gdi32.lib dwmapi.lib ole32.lib dxguid.lib uuid.lib || exit /b 1
copy /y "%F%\runtimes\win-x64\native\Microsoft.WindowsAppRuntime.Bootstrap.dll" "%OUT%\" >nul

@echo off
REM Traduzione Windows di iPlug2/Dependencies/IPlug/download-vst3-sdk.sh
REM Arg 1 = tag (default: master)   Arg 2 = "build-validator" per compilare il vst3 validator
setlocal enabledelayedexpansion

set TAG=%~1
if "%TAG%"=="" set TAG=master

if "%~2"=="build-validator" (set BUILD_VALIDATOR=1) else (set BUILD_VALIDATOR=0)

echo [download-vst3-sdk] TAG=%TAG%  build-validator=%BUILD_VALIDATOR%
echo ------------------------------------------------------------------

if exist VST3_SDK (
  echo Rimuovo VST3_SDK precedente...
  rmdir /s /q VST3_SDK
)

git clone https://github.com/steinbergmedia/vst3sdk.git --branch %TAG% --single-branch --depth=1 VST3_SDK
if errorlevel 1 (echo [ERRORE] clone fallito & exit /b 1)

cd VST3_SDK
for %%S in (pluginterfaces base public.sdk cmake vstgui4) do (
  echo Submodule: %%S
  git submodule update --init %%S
  if errorlevel 1 (echo [ERRORE] submodule %%S fallito & cd .. & exit /b 1)
)

if %BUILD_VALIDATOR%==1 (
  echo Compilo il validator...
  mkdir VST3_BUILD
  cd VST3_BUILD
  cmake ..
  cmake --build . --target validator -j --config=Release
  if exist .\bin\Release (move .\bin\Release\validator ..\validator) else (move .\bin\validator ..\validator)
  cd ..
  rmdir /s /q VST3_BUILD
)

echo Pulizia...
if exist public.sdk\samples rmdir /s /q public.sdk\samples
if exist vstgui4 rmdir /s /q vstgui4
for /d %%D in (*) do (if exist "%%D\.git" rmdir /s /q "%%D\.git")
git checkout README.md
del /q .gitattributes .gitignore .gitmodules 2>nul
if exist .git rmdir /s /q .git

cd ..
echo ------------------------------------------------------------------
echo [OK] VST3_SDK pronto in %CD%\iPlug2\Dependencies\IPlug\VST3_SDK
endlocal

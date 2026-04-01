@echo off
if not defined HOME set HOME=%USERPROFILE%
set OPENAI_API_KEY=ollama
set OPENAI_BASE_URL=http://localhost:11434/v1

if "%~1"=="" (
    echo Usage: run_claw_local.bat ^<model-name^> [claw args...]
    echo Example: run_claw_local.bat gpt-oss:20b
    exit /b 1
)

set MODEL_NAME=%~1
shift

.\target\release\claw.exe --model %MODEL_NAME% --dangerously-skip-permissions %1 %2 %3 %4 %5 %6 %7 %8 %9

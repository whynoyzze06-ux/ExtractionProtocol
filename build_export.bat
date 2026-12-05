@echo off
chcp 65001 >nul
echo ==========================================
echo  EXTRACTION PROTOCOL - BUILD SCRIPT
echo  WHYNOYZZE PRODUCTION
echo ==========================================
echo.

REM Check if Godot is in PATH
where godot >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Godot не найден в PATH!
    echo Установите Godot 4.x и добавьте в PATH
    echo Или укажите полный путь: set GODOT_PATH=C:\Godot\Godot_v4.x.exe
    pause
    exit /b 1
)

echo [INFO] Godot найден: %GODOT_PATH%
echo [INFO] Экспорт Windows Desktop...

REM Export using the preset "Windows Desktop"
godot --headless --export-release "Windows Desktop" builds/ExtractionProtocol_WHYNOYZZE.exe

if %errorlevel% equ 0 (
    echo.
    echo ==========================================
    echo  УСПЕХ! EXE создан:
    echo  builds\ExtractionProtocol_WHYNOYZZE.exe
    echo ==========================================
) else (
    echo.
    echo [ERROR] Ошибка при экспорте!
    echo Проверьте, что export_presets.cfg настроен правильно
)

pause
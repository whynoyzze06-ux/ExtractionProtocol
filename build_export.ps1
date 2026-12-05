<#
.SYNOPSIS
    Build script for Extraction Protocol - WHYNOYZZE PRODUCTION
.DESCRIPTION
    Exports the Godot project to Windows .exe using the export preset.
#>

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  EXTRACTION PROTOCOL - BUILD SCRIPT" -ForegroundColor Cyan
Write-Host "  WHYNOYZZE PRODUCTION" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Find Godot
$godotPath = (Get-Command godot -ErrorAction SilentlyContinue).Source
if (-not $godotPath) {
    # Try common install locations
    $possiblePaths = @(
        "$env:ProgramFiles\Godot\Godot_v4*.exe",
        "$env:LocalAppData\Godot\Godot_v4*.exe",
        "$env:UserProfile\Scoop\apps\godot\current\godot.exe",
        "C:\Godot\Godot_v4*.exe"
    )
    foreach ($path in $possiblePaths) {
        $resolved = Resolve-Path $path -ErrorAction SilentlyContinue
        if ($resolved) {
            $godotPath = $resolved.Path
            break
        }
    }
}

if (-not $godotPath) {
    Write-Host "[ERROR] Godot 4.x не найден!" -ForegroundColor Red
    Write-Host "Установите Godot 4.x с https://godotengine.org/download" -ForegroundColor Yellow
    Write-Host "И добавьте в PATH или укажите путь в переменной \$env:GODOT_PATH" -ForegroundColor Yellow
    Read-Host "Нажмите Enter для выхода"
    exit 1
}

Write-Host "[INFO] Godot найден: $godotPath" -ForegroundColor Green
Write-Host "[INFO] Экспорт Windows Desktop..." -ForegroundColor Yellow

# Change to project directory
Set-Location $PSScriptRoot

# Run export
& $godotPath --headless --export-release "Windows Desktop" builds/ExtractionProtocol_WHYNOYZZE.exe

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host "  УСПЕХ! EXE создан:" -ForegroundColor Green
    Write-Host "  builds\ExtractionProtocol_WHYNOYZZE.exe" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Green

    # Show file info
    $exe = Get-Item "builds\ExtractionProtocol_WHYNOYZZE.exe"
    Write-Host "Размер: $([math]::Round($exe.Length/1MB, 1)) MB" -ForegroundColor Cyan
    Write-Host "Дата: $($exe.LastWriteTime)" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "[ERROR] Ошибка при экспорте (код: $LASTEXITCODE)!" -ForegroundColor Red
    Write-Host "Проверьте:" -ForegroundColor Yellow
    Write-Host "  - export_presets.cfg настроен" -ForegroundColor Yellow
    Write-Host "  - Экспорт шаблоны установлены (Editor -> Manage Export Templates)" -ForegroundColor Yellow
    Write-Host "  - Ассеты (аудио) существуют или отключены" -ForegroundColor Yellow
}

Read-Host "Нажмите Enter для выхода"
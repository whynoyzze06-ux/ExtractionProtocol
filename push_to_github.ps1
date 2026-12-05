<#
.SYNOPSIS
    Push Extraction Protocol to GitHub for cloud build
#>

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  PUSH TO GITHUB FOR CLOUD BUILD" -ForegroundColor Cyan
Write-Host "  WHYNOYZZE PRODUCTION" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check git
$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) {
    Write-Host "[ERROR] Git не установлен!" -ForegroundColor Red
    Write-Host "Скачай: https://git-scm.com/download/win" -ForegroundColor Yellow
    Read-Host "Нажми Enter для выхода"
    exit 1
}

Write-Host "[1/5] Инициализация репозитория..." -ForegroundColor Green
if (-not (Test-Path ".git")) {
    git init
    git checkout -b main
} else {
    Write-Host "  Репозиторий уже инициализирован" -ForegroundColor Gray
}

Write-Host "[2/5] Добавление файлов..." -ForegroundColor Green
git add .

Write-Host "[3/5] Коммит..." -ForegroundColor Green
git commit -m "Extraction Protocol - WHYNOYZZE PRODUCTION" 2>$null || Write-Host "  Нет изменений для коммита" -ForegroundColor Gray

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  СЛЕДУЮЩИЕ ШАГИ (сделай вручную):" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Создай репозиторий на GitHub:" -ForegroundColor Yellow
Write-Host "   https://github.com/new" -ForegroundColor Gray
Write-Host "   Name: ExtractionProtocol" -ForegroundColor Gray
Write-Host "   Public/Private — на выбор" -ForegroundColor Gray
Write-Host "   НЕ ставь галочки (README, .gitignore, license)" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Скопируй URL репозитория (HTTPS), например:" -ForegroundColor Yellow
Write-Host "   https://github.com/ТВОЙ_НИК/ExtractionProtocol.git" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Выполни команды в PowerShell (замени URL на свой):" -ForegroundColor Yellow
Write-Host "   git remote add origin https://github.com/ТВОЙ_НИК/ExtractionProtocol.git" -ForegroundColor Gray
Write-Host "   git branch -M main" -ForegroundColor Gray
Write-Host "   git push -u origin main" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Жди 3-5 минут — сборка запустится автоматически" -ForegroundColor Yellow
Write-Host ""
Write-Host "5. Скачай EXE:" -ForegroundColor Yellow
Write-Host "   https://github.com/ТВОЙ_НИК/ExtractionProtocol/actions" -ForegroundColor Gray
Write-Host "   -> нажми на последний workflow -> Artifacts -> ExtractionProtocol-WHYNOYZZE-Windows" -ForegroundColor Gray
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan

# Offer to run the commands interactively
$repoUrl = Read-Host "Вставь URL репозитория (или Enter для пропуска)"
if ($repoUrl -and $repoUrl -like "https://github.com/*") {
    Write-Host "[4/5] Настройка remote..." -ForegroundColor Green
    git remote add origin $repoUrl 2>$null || git remote set-url origin $repoUrl
    git branch -M main
    Write-Host "[5/5] Push..." -ForegroundColor Green
    git push -u origin main
    Write-Host ""
    Write-Host "✅ Готово! Сборка запущена." -ForegroundColor Green
    Write-Host "Открой: https://github.com/$($repoUrl.Split('/')[-2])/$($repoUrl.Split('/')[-1].Replace('.git',''))/actions" -ForegroundColor Cyan
}

Read-Host "Нажми Enter для выхода"
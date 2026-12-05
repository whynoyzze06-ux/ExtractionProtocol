@echo off
chcp 65001 >nul
echo ==========================================
echo  PUSH TO GITHUB FOR CLOUD BUILD
echo  WHYNOYZZE PRODUCTION
echo ==========================================
echo.

REM Check git
where git >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Git не установлен!
    echo Скачай: https://git-scm.com/download/win
    pause
    exit /b 1
)

echo [1/5] Инициализация репозитория...
if not exist .git (
    git init
    git checkout -b main
)

echo [2/5] Добавление файлов...
git add .

echo [3/5] Коммит...
git commit -m "Extraction Protocol - WHYNOYZZE PRODUCTION" 2>nul || echo "Нет изменений для коммита"

echo.
echo ==========================================
echo  СЛЕДУЮЩИЕ ШАГИ (сделай вручную):
echo ==========================================
echo.
echo 1. Создай репозиторий на GitHub:
echo    https://github.com/new
echo    Name: ExtractionProtocol
echo    Public/Private — на выбор
echo    НЕ ставь галочки (README, .gitignore, license)
echo.
echo 2. Скопируй URL репозитория (HTTPS), например:
echo    https://github.com/whynoyzze06-ux/ExtractionProtocol.git
echo.
echo 3. Выполни команды (замени URL на свой):
echo    git remote add origin https://github.com/whynoyzze06-ux/ExtractionProtocol.git
echo    git branch -M main
echo    git push -u origin main
echo.
echo 4. Жди 3-5 минут — сборка запустится автоматически
echo.
echo 5. Скачай EXE:
echo    https://github.com/whynoyzze06-uxК/ExtractionProtocol/actions
echo    -> нажми на последний workflow -> Artifacts -> ExtractionProtocol-WHYNOYZZE-Windows
echo.
echo ==========================================
pause
# Extraction Protocol
**WHYNOYZZE PRODUCTION** — Extraction-driven sandbox heist game

---

## 🎮 Описание

Оригинальная extraction-песочница в духе ROB RUN:
- **3 роли**: Гражданский / Полиция / Криминальный
- **Цикл**: Налёт → взлом/кража → сдача закупщику → побег до локдауна
- **Риск**: Криминалы теряют весь рюкзак при смерти
- **Прогрессия**: Отмывание денег → апгрейд убежища → быстрее конвертация, больше слотов

---

## 🎯 Управление

| Клавиша | Действие |
|---------|----------|
| `WASD` | Движение |
| `Shift` | Бег (тратит выносливость) |
| `E` | Взаимодействие (взлом, сдача лута, вход в убежище) |
| `Tab` | Смена роли (Гражданский → Полиция → Криминальный) |
| `Q` | Выбросить последний предмет из рюкзака |
| `Esc` | Пауза / Меню |
| `I` | Инвентарь (в меню паузы) |

---

## 🏗 Сборка .exe (Windows)

### Требования
- **Godot 4.2+** (Standard, не .NET версия)
- Export Templates для Windows (Editor → Manage Export Templates → Download)

### Способ 1: PowerShell (рекомендуен)
```powershell
# В папке проекта
.\build_export.ps1
```

### Способ 2: Batch
```cmd
build_export.bat
```

### Способ 3: Вручную через Godot
1. Откройте проект в Godot 4
2. `Project` → `Export...`
3. Выберите `Windows Desktop`
4. Нажмите `Export Project...`
5. Сохраните как `builds/ExtractionProtocol_WHYNOYZZE.exe`

### Результат
```
builds/ExtractionProtocol_WHYNOYZZE.exe
```
Готовый к запуску одиночный .exe файл (без установки, портативный).

---

## 📁 Структура проекта

```
ExtractionGame/
├── project.godot           # Настройки проекта
├── export_presets.cfg      # Пресеты экспорта
├── build_export.ps1        # Сборка через PowerShell
├── build_export.bat        # Сборка через CMD
├── assets/
│   └── icon.svg            # Иконка приложения
├── scripts/
│   ├── core/               # GameManager, SaveSystem, AudioManager, UIManager
│   ├── player/             # Player movement, stamina, interaction
│   ├── world/              # WorldItem, HeistTarget, Hideout
│   ├── ui/                 # HUD, PauseMenu, HeistUI, InventoryUI, HideoutUI
│   └── main/               # Main scene logic
└── scenes/
    ├── main/Main.tscn      # Главная сцена
    ├── player/Player.tscn  # Игрок
    ├── world/              # Объекты мира
    └── ui/                 # UI сцены
```

---

## 🔧 Настройка под себя

### Добавить новый район
В `scripts/main/Main.gd` → `_get_district_at()` добавьте границы.

### Изменить выплаты за налёты
В `scenes/main/Main.tscn` найдите ноды `HeistTarget` и измените `base_payout`.

### Добавить новые предметы
Создайте словарь:
```gdscript
{
    "name": "Золотые слитки",
    "value": 5000,
    "color": Color(1, 0.8, 0),
    "type": "loot"
}
```
И добавьте через `GameManager.add_to_backpack(item)`.

### Настроить баланс
В `GameManager.gd`:
- `backpack_capacity` — размер рюкзака
- `laundry_speed` — скорость отмывания
- `heat_gain` в налётах — риск
- `max_heat` — максимальный розыск

---

## 🎨 Ассеты (Placeholder)

Текущий проект использует **программную генерацию** графики (ColorRect, GradientTexture).
Для продакшена замените на спрайты:

1. **Player** — `scenes/player/Player.tscn` → AnimatedSprite2D → SpriteFrames
2. **HeistTargets** — `scenes/world/HeistTarget.tscn` → Sprite2D → texture
3. **WorldItems** — `scenes/world/WorldItem.tscn` → Sprite2D
4. **Hideout** — `scenes/world/Hideout.tscn` → Sprite2D
5. **Icon** — `assets/icon.svg` (уже векторная)
6. **Audio** — создайте папку `assets/audio/` с `.ogg` файлами:
   - `music/ambient.ogg` — фоновая музыка
   - `sfx/pickup.ogg`, `heist_complete.ogg`, `cash_register.ogg`, `lockdown.ogg`, `upgrade.ogg`, `hideout_enter.ogg`

---

## 💾 Сохранения

Автоматически в:
```
%APPDATA%\Godot\app_userdata\Extraction Protocol\extraction_protocol_save.json
```

Содержит: роль, деньги, рюкзак, уровень убежища, репутацию, розыск.

---

## 🐛 Известные проблемы

| Проблема | Решение |
|----------|---------|
| Нет звука | Добавьте `.ogg` файлы в `assets/audio/` или закомментируйте `AudioManager` вызовы |
| Экспорт выдает ошибку | Установите Export Templates: Editor → Manage Export Templates → Download |
| Игра не запускается | Проверьте, что Godot 4.2+, не 3.x и не .NET версия |

---

## 📜 Лицензия

MIT License — делай что хочешь, но сохраняй заголовок WHYNOYZZE PRODUCTION.

---

## 🤝 WHYNOYZZE PRODUCTION

```
    ██╗    ██╗ █████╗ ██████╗ ██████╗ ███████╗██████╗ 
    ██║    ██║██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗
    ██║ █╗ ██║███████║██████╔╝██████╔╝█████╗  ██████╔╝
    ██║███╗██║██╔══██║██╔═══╝ ██╔═══╝ ██╔══╝  ██╔══██╗
    ╚███╔███╔╝██║  ██║██║     ██║     ███████╗██║  ██║
     ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝     ╚═╝     ╚══════╝╚═╝  ╚═╝
```

**Extraction Protocol** — сделано с ❤️ для WHYNOYZZE PRODUCTION
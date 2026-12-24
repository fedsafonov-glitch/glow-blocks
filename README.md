# Glow Blocks v2

Честный клон жанра Block Blast на Godot 4: поле 8×8, по три фигуры за ход,
очистка строк и столбцов, комбо. **Без рекламы, без аналитики, полностью
офлайн.** Свой дизайн, свои звуки, семь скинов блоков.

![Classic](docs/classic.png)

Скин `Classic` — тёмно-синее поле и разноцветные блоки, ближе всего к
оригинальному Block Blast. Остальные скины — авторские:

![Amber](docs/game.png)

| Главное меню | Настройки |
| --- | --- |
| ![Меню](docs/menu.png) | ![Настройки](docs/settings.png) |

Эффекты очистки и вызовы (`Good`, `Great`, `Excellent`, `Unbelievable`):

![Эффект очистки](docs/fx.png)

## Что есть

- **Главное меню** с анимированным фоном, логотипом и кнопками `PLAY` /
  `SETTINGS`, рекорд с короной сверху слева.
- **Две бесплатные жизни** за забег: сверху в игре — два сердца. При первом
  проигрыше появляется окно «NO MOVES LEFT» с выбором `USE A LIFE` (после
  этого сверху остаётся одно сердце) или `GIVE UP`. Когда жизни кончились —
  экран `GAME OVER` с кнопками `PLAY AGAIN` и `MAIN MENU`. Рекламы нет.
- **Настройки**: громкость музыки, громкость эффектов, переключатель
  вибрации и выбор скина блоков. Всё сохраняется автоматически.
- **Семь скинов**: Amber, Ocean, Berry, Mint, Gold, Lavender и Classic.
  Скин меняет блоки, фон и акцентные цвета. В `Classic` — шесть разных
  цветов блоков на тёмно-синем поле.
- **Пустые клетки почти сливаются с полем**: никаких рамок и «сетки»,
  которые раньше портили вид. Видны только блоки.
- **Красивые вызовы** за очистку: 1 линия — `Good`, 2 — `Great`,
  3 — `Excellent`, 4+ — `Unbelievable`; серия очисток показывает
  `COMBO xN`.
- **Плавные анимации**: появление фигур, «пружинка» при установке, вспышка
  и уменьшение линий, частицы, кольца от очистки, лёгкая тряска доски,
  счёт с плавным увеличением, разбивание сердца при использовании жизни,
  плавные переходы между экранами, hover-увеличение кнопок.
- **Честный дилер** (`scripts/dealer.gd`): каждая тройка фигур строится так,
  что существует порядок, в котором все три можно поставить на поле.
  «Смертельных рук» не бывает по построению. 37 форм, крупные фигуры
  выпадают реже.
- **Свои ассеты**: глянцевые блоки, кнопки, иконки и логотип генерируются
  `tools/make_assets.py` (Pillow/numpy), звуки — `tools/make_audio.py`.
  Шрифт — Fredoka (OFL, лежит в `assets/fonts`).

## Управление

- Перетаскивание фигур мышью или пальцем.
- Клик по шестерёнке (или `SETTINGS` в меню) открывает настройки.
- В настройках флажки/слайдеры перетаскиваются мышью.

## Запуск

Открыть `project.godot` в Godot 4.7+ (Steam-версия подходит) и нажать F5.

```powershell
& "$env:ProgramFiles(x86)\Steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" --path .
```

## Проверки

Честность дилера (120 случайных плотных полей, brute-force проверка каждой
тройки):

```powershell
& $godot --headless --path . -- --selftest
# SELFTEST waves=120 fails=0 shapes=37
```

Автопрогон игры: сотни установок, очистки линий, два возрождения и финал.

```powershell
& $godot --headless --path . -- --machinetest
# MACHINETEST drag=ok
# MACHINETEST result=finished placed=157 revives=2 score=7190 lives=0
```

Скриншоты интерфейса без ручного тыканья (флаги работают вместе с
`--shot=файл.png`):

```powershell
& $godot --path . -- --best=12840 --shot=menu.png
& $godot --path . -- --demo --shot=game.png
& $godot --path . -- --demo --skin=6 --shot=classic.png
& $godot --path . -- --settings --shot=settings.png
& $godot --path . -- --demo --over --shot=life.png
& $godot --path . -- --demo --over2 --shot=gameover.png
& $godot --path . -- --fx --shot=fx.png --shot-delay=0.35
& $godot --path . -- --demo --skin=1 --shot=ocean.png
```

## Сборка

Export Templates и Android SDK на этой машине пока не установлены, поэтому
готовых `.exe`/`.apk` нет — проект к экспорту готов.

1. **Windows**: в Godot `Editor → Manage Export Templates` установить
   шаблоны 4.7.2, затем `Project → Export → Add… → Windows Desktop`.
2. **Android**: Android Studio/SDK (platform-tools, build-tools, JDK 17),
   пути в `Editor Settings → Export → Android`, затем `Add… → Android`.
   В проекте уже включены портретная ориентация и растяжение `canvas_items`.
3. Сетевые разрешения игре не нужны.

## Структура

```
project.godot          настройки (720×1280, портрет)
main.tscn              главная сцена
scripts/game.gd        меню, игра, настройки, жизни, анимации, звук
scripts/dealer.gd      формы, честный генератор троек, проверка решаемости
tools/make_assets.py   генерация блоков, кнопок, иконок, логотипа
tools/make_audio.py    синтез SFX и музыкального цикла
assets/ui/             сгенерированные UI-ассеты
assets/blocks/         7 скинов × 6 цветов + пустые клетки
assets/fonts/          Fredoka (OFL) + лицензия
assets/sounds/         сгенерированные звуки
docs/                  скриншоты для README
```

## Авторские права

Звук, графика и название проекта — собственные. Вдохновение жанром и
настроением, но никакие чужие спрайты, звуки, шрифты или ресурсы не
используются. Fredoka распространяется по SIL Open Font License.

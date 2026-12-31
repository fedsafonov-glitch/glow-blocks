extends Node2D

const DealerClass := preload("res://scripts/dealer.gd")
const LevelsData := preload("res://scripts/levels.gd")

enum Screen { MENU, GAME, SETTINGS, LEVELS }

var W := 720.0
var H := 1280.0
const BASE_BOARD_CELL := 66.0
const BASE_BOARD_ORIGIN := Vector2(96, 250)
const BASE_TRAY_CELL := 66.0
const BASE_TRAY_SLOT_WIDTH := 198.0
const BASE_TRAY_MAX_HEIGHT := 240.0
const BASE_TRAY_Y := 1014.0
var BOARD_CELL := BASE_BOARD_CELL
var BOARD_ORIGIN := BASE_BOARD_ORIGIN
var TRAY_CELL := BASE_TRAY_CELL
var TRAY_SLOT_WIDTH := BASE_TRAY_SLOT_WIDTH
var TRAY_MAX_HEIGHT := BASE_TRAY_MAX_HEIGHT
var TRAY_Y := BASE_TRAY_Y
var SLOT_Y: Array[float] = [BASE_TRAY_Y, BASE_TRAY_Y, BASE_TRAY_Y]
const DRAG_CLEARANCE := 70.0
var SLOT_X: Array[float] = [120.0, 360.0, 600.0]
const MAX_LIVES := 2
const MAX_UNDOS := 2
const MAX_REROLLS := 2
const COLOR_COUNT := 6
const CFG_PATH := "user://glowblocks.cfg"
var cfg_path: String = CFG_PATH
var run_path := "user://glowblocks_run.cfg"
var level_run_path := "user://glowblocks_level_run.cfg"
const CLOUD_META_PATH := "user://glowblocks_cloud.cfg"
const API_BASE_DEFAULT := "https://109-248-161-218.sslip.io:8443/glow-api"
const UPDATE_URL_DEFAULT := "https://109-248-161-218.sslip.io:8443/glow-blocks/latest.json"
const UPDATE_APK_PATH := "user://update.apk"
const UPDATE_WIN_PATH := "user://update_win.exe"
const UPDATE_WIN_SCRIPT_PATH := "user://update_win_apply.ps1"
const REPO_URL := "https://github.com/fedsafonov-glitch/glow-blocks"
const LEVEL_COUNT := 68
const AUTO_SYNC_DEBOUNCE := 1.2
const AUTO_SYNC_RETRY := 5.0
const AUTO_SYNC_MAX_DELAY := 6.0
const AUTO_SYNC_POLL := 20.0
const GEM_COUNT := 4
const GEM_EMERALD := 0
const GEM_RUBY := 1
const GEM_DIAMOND := 2
const GEM_GOLD := 3
var LEVEL_GRID_COLS := 6
var LEVEL_GRID_ORIGIN := Vector2(57, 238)
var LEVEL_TILE_SIZE := Vector2(96, 130)
var LEVEL_TILE_STEP := Vector2(102, 138)
var levels_scroll: float = 0.0
var levels_scroll_max: float = 0.0
var _levels_drag_active: bool = false
var _levels_drag_start_y: float = 0.0
var _levels_drag_start_scroll: float = 0.0
var _levels_drag_moved: bool = false
var _levels_press_index: int = -1
const BOSS_INTRO_DURATION := 2.3
const MONSTER_EVENT_DURATION := 4.8
const MONSTER_RISE_START := 0.30
const MONSTER_RISE_END := 1.30
const MONSTER_HIT_TIME := 1.95
const MONSTER_FALL_START := 2.45
const MONSTER_FALL_END := 3.15
const MONSTER_HUD_HIDE := 0.70
const CANNON_AIM_TIME := 0.55
const CANNON_FIRE_TIME := 0.68
const CANNON_IMPACT_TIME := 0.95
const GEM_CHARS := {"E": 0, "R": 1, "D": 2, "G": 3}
const GEM_KEYS := ["gem_emerald", "gem_ruby", "gem_diamond", "gem_gold"]
const PICTURE_COLOR_COUNT := 8
const PICTURE_COLORS := [
	Color(0.90, 0.22, 0.27),
	Color(0.97, 0.50, 0.00),
	Color(1.00, 0.82, 0.25),
	Color(0.26, 0.67, 0.55),
	Color(0.23, 0.53, 1.00),
	Color(0.61, 0.36, 0.90),
	Color(1.00, 0.95, 0.82),
	Color(0.24, 0.17, 0.12),
]
const BOSS_COLORS := {
	"blue": {"color": Color(0.20, 0.55, 1.0), "label": "color_blue", "rainbow": false},
	"red": {"color": Color(1.0, 0.27, 0.27), "label": "color_red", "rainbow": false},
	"green": {"color": Color(0.25, 0.82, 0.38), "label": "color_green", "rainbow": false},
	"purple": {"color": Color(0.66, 0.42, 1.0), "label": "color_purple", "rainbow": false},
	"gold": {"color": Color(1.0, 0.78, 0.22), "label": "color_gold", "rainbow": false},
	"rainbow": {"color": Color(1.0, 0.78, 0.22), "label": "color_rainbow", "rainbow": true},
}
const BOSS_FACE_ROWS := ["11111", "12121", "11111", "13331"]
const CUSTOM_SKIN_PATH := "user://custom_skin.png"
const CUSTOM_MUSIC_BASE := "user://custom_music"
const CUSTOM_MUSIC_EXTS := ["ogg", "mp3", "wav"]
const MUSIC_DEFS := [
	{"id": "glow", "name": "Glow", "name_ru": "Свечение", "path": "res://assets/sounds/music.wav"},
	{"id": "morning", "name": "Morning", "name_ru": "Утро", "path": "res://assets/sounds/music_morning.ogg"},
	{"id": "night", "name": "Night", "name_ru": "Ночь", "path": "res://assets/sounds/music_night.ogg"},
	{"id": "space", "name": "Space", "name_ru": "Космос", "path": "res://assets/sounds/music_space.ogg"},
	{"id": "retro", "name": "Retro", "name_ru": "Ретро", "path": "res://assets/sounds/music_retro.ogg"},
	{"id": "rain", "name": "Rain", "name_ru": "Дождь", "path": "res://assets/sounds/music_rain.ogg"},
]
const BOSS_MUSIC_PATH := "res://assets/sounds/music_boss.ogg"

var R_GEAR := Rect2(636, 10, 76, 76)
var R_UNDO := Rect2(24, 82, 60, 60)
var R_REROLL := Rect2(648, 830, 56, 56)
var R_LEVEL_BACK := Rect2(24, 10, 76, 76)
var R_LEVEL_UNDO := Rect2(24, 830, 60, 60)
var R_UPDATE_REMINDER := Rect2(8, 470, 46, 176)
var R_MENU_PLAY := Rect2(160, 610, 400, 120)
var R_MENU_TASKS := Rect2(190, 760, 340, 92)
var R_MENU_SETTINGS := Rect2(190, 878, 340, 92)
var R_MENU_NEW := Rect2(190, 760, 340, 92)
var R_LEVELS_BACK := Rect2(170, 1080, 380, 96)
var R_SETTINGS_BACK := Rect2(170, 930, 380, 96)
var R_SETTINGS_TASKS := Rect2(265, 960, 190, 96)
var R_SETTINGS_MENU := Rect2(170, 1050, 380, 96)
var R_TAB_AUDIO := Rect2(64, 184, 112, 64)
var R_TAB_SKINS := Rect2(184, 184, 112, 64)
var R_TAB_ACCOUNT := Rect2(304, 184, 112, 64)
var R_TAB_DEALER := Rect2(424, 184, 112, 64)
var R_TAB_LANGUAGE := Rect2(544, 184, 112, 64)
var R_SKIN_LEFT := Rect2(96, 486, 76, 110)
var R_SKIN_RIGHT := Rect2(548, 486, 76, 110)
var R_VIBRATION := Rect2(540, 738, 100, 56)
var R_NARRATOR := Rect2(540, 654, 100, 56)
var R_MUSIC_TRACK := Rect2(100, 344, 520, 18)
var R_SFX_TRACK := Rect2(100, 624, 520, 18)
var R_MUSIC_PREV := Rect2(100, 408, 64, 64)
var R_MUSIC_NEXT := Rect2(556, 408, 64, 64)
var R_MUSIC_CUSTOM := Rect2(210, 486, 300, 58)
var R_SKIN_UPLOAD := Rect2(190, 676, 340, 64)
var R_AUTH_GOOGLE := Rect2(140, 432, 440, 96)
var R_AUTH_GITHUB := Rect2(140, 544, 440, 96)
var R_AUTH_OPEN := Rect2(140, 566, 440, 96)
var R_AUTH_CANCEL := Rect2(220, 678, 280, 64)
var R_ACCOUNT_LOGOUT := Rect2(200, 556, 320, 68)
var R_ACCOUNT_REPO := Rect2(150, 788, 420, 56)
var R_DEALER_CLASSIC := Rect2(95, 390, 530, 150)
var R_DEALER_OLD := Rect2(95, 560, 530, 150)
var R_DEALER_INFO_CLASSIC := Rect2(566, 441, 48, 48)
var R_DEALER_INFO_OLD := Rect2(566, 611, 48, 48)
var R_DEALER_INFO_PANEL := Rect2(50, 220, 620, 790)
var R_DEALER_INFO_CLOSE := Rect2(220, 910, 280, 64)
var R_LANG_AUTO := Rect2(95, 398, 530, 124)
var R_LANG_RU := Rect2(95, 536, 530, 124)
var R_LANG_EN := Rect2(95, 674, 530, 124)
var R_OVER_PRIMARY_FINAL := Rect2(160, 694, 400, 104)
var R_OVER_SECONDARY_FINAL := Rect2(245, 816, 230, 72)
var R_OVER_PRIMARY_LOSS := Rect2(160, 632, 400, 100)
var R_OVER_SECONDARY_LOSS := Rect2(245, 742, 230, 70)
var R_OVER_REPORT := Rect2(190, 824, 340, 64)
var R_OVER_REPORT_BACK := Rect2(190, 1022, 340, 76)
var R_UPDATE_PRIMARY := Rect2(160, 660, 400, 100)
var R_UPDATE_SECONDARY := Rect2(180, 790, 360, 72)
var R_UPDATE_CANCEL := Rect2(220, 760, 280, 72)
const MOVE_LOG_LIMIT := 64

const C_CREAM := Color(1.0, 0.96, 0.86)
const C_DARK := Color(0.20, 0.06, 0.03)
const C_OUTLINE := Color(0.17, 0.05, 0.02, 0.92)
const C_SNOW := Color(0.90, 0.95, 1.0, 0.96)
const C_SNOW_HIGHLIGHT := Color(1.0, 1.0, 1.0, 0.72)
const C_SNOW_SHADE := Color(0.52, 0.70, 0.96, 0.44)
const C_SNOW_SHADE_DEEP := Color(0.30, 0.48, 0.80, 0.16)

const LOCALE_TEXT := {
	"en": {
		"play": "PLAY",
		"continue_game": "CONTINUE",
		"continue_level": "CONTINUE LEVEL",
		"free_play": "FREE PLAY",
		"new_game": "NEW GAME",
		"settings": "SETTINGS",
		"tab_audio": "SOUND",
		"tab_skins": "BLOCKS",
		"tab_account": "ACCOUNT",
		"tab_dealer": "DEALER",
		"tab_language": "LANGUAGE",
		"language_title": "INTERFACE LANGUAGE",
		"language_hint": "Applies immediately and is saved automatically",
		"language_system": "Follow system",
		"language_system_desc": "Uses your device language: %s",
		"language_russian": "Русский",
		"language_russian_desc": "Russian interface",
		"language_english": "English",
		"language_english_desc": "English interface",
		"language_changed": "Interface language changed",
		"dealer_title": "DEALER MODE",
		"dealer_hint": "How the dealer chooses pieces",
		"dealer_classic": "CLASSIC",
		"dealer_classic_short": "Smart: combos, gaps and a score ramp",
		"dealer_old": "OLD DEALER",
		"dealer_old_short": "Original honest dealer, no hints",
		"dealer_scope_1": "Takes effect from the next hand.",
		"dealer_scope_2": "Tasks always use the original dealer.",
		"close": "CLOSE",
		"dealer_info_classic_title": "CLASSIC DEALER",
		"dealer_info_classic": "The smart dealer looks at the board and tries\nto give a piece that clears 2–4 lines or fills\na gap. In the easy phase it also looks 1–2\nmoves ahead.\n\nUp to 1000 points help is always on.\n1000–1500 — it fades, 1500–2000 — rarer.\nFrom 2000 to 3000 the old dealer returns,\nafter 3000 — always the old dealer.\n\nEvery hand is honest: it always has at least\none solvable placement order.",
		"dealer_info_old_title": "OLD DEALER",
		"dealer_info_old": "Original honest dealer: pieces are chosen\nwith the usual weights, without hints for\ncombos or gaps.\n\nEvery hand is still solvable, but difficulty\ndoes not depend on the score. This is how the\ngame worked before the smart dealer.\n\nTasks always use this mode.",
		"best": "BEST %d",
		"music": "MUSIC",
		"track": "TRACK",
		"load_music": "LOAD YOUR OWN",
		"sfx": "SOUND EFFECTS",
		"narrator": "VOICE",
		"vibration": "VIBRATION",
		"skin": "BLOCK SKIN",
		"skin_hint": "tap arrows to change",
		"skin_upload": "LOAD IMAGE",
		"back": "BACK",
		"settings_saved": "Changes are saved automatically",
		"no_moves": "NO MOVES LEFT",
		"use_life_q": "Use a life to keep going?",
		"score": "SCORE",
		"use_life": "USE A LIFE",
		"give_up": "GIVE UP",
		"game_over": "GAME OVER",
		"your_score": "YOUR SCORE",
		"play_again": "PLAY AGAIN",
		"main_menu": "MAIN MENU",
		"report_btn": "VIEW REPORT",
		"report_title": "MISTAKE REPORT",
		"report_subtitle": "AI move review · offline",
		"report_back": "BACK",
		"report_legend_error": "MISTAKE",
		"report_legend_safe": "SAFER",
		"report_actual": "Your move: %s at row %d, column %d.",
		"report_mistake_last": "After it, the remaining pieces no longer all fit.",
		"report_mistake_earlier": "This move later left no safe continuation.",
		"report_safe": "Safer: %s at row %d, column %d.",
		"report_safe_room": "That leaves %d free cells and room for all remaining pieces.",
		"report_picture_actual": "The piece went to row %d, column %d.",
		"report_picture_mistake": "The picture can no longer be completed from there.",
		"report_picture_safe": "It had to go to row %d, column %d.",
		"report_cannon_actual": "Your last move: %s at row %d, column %d, with no moves left.",
		"report_cannon_mistake": "The cannon destroyed the board.",
		"report_cannon_safe": "Safer: %s at row %d, column %d. It clears lines: %d and leaves moves: %d.",
		"report_no_history": "Could not restore the last move. Leave more open space for the next pieces.",
		"report_unavailable": "No move history for this game yet. Play a few moves and try again.",
		"piece_single": "single block",
		"piece_line": "line of %d",
		"piece_square": "%d×%d square",
		"piece_shape": "%d×%d shape",
		"good": "Good",
		"great": "Great",
		"excellent": "Excellent",
		"unbelievable": "Unbelievable",
		"monster": "You Are Just A MONSTER!",
		"pick_music": "Choose music",
		"pick_image": "Choose image",
		"music_loaded": "Your music has been added",
		"music_error": "Could not load this audio file",
		"skin_loaded": "Image loaded",
		"skin_error": "Could not load this image",
		"custom_skin": "Custom image",
		"custom_music": "My music",
		"formats_audio": "OGG · MP3 · WAV",
		"formats_image": "PNG · JPG · WEBP · BMP",
		"account_intro": "Sign in to sync your best score, task progress and current game between devices.",
		"account_intro_1": "Sign in to sync your best score, tasks",
		"account_intro_2": "and current game between devices.",
		"login_google": "Sign in with Google",
		"login_github": "Sign in with GitHub",
		"login_title": "SIGN IN WITH %s",
		"login_hint": "Enter this code in your browser:",
		"login_wait": "Waiting for confirmation...",
		"login_open": "OPEN BROWSER",
		"login_cancel": "CANCEL",
		"login_copied": "Code copied to clipboard",
		"login_success": "Signed in",
		"login_error": "Could not sign in",
		"login_expired": "Code expired — try again",
		"login_denied": "Sign-in was cancelled",
		"login_unavailable": "Sign-in with %s is not configured yet",
		"login_no_server": "Sign-in server is unavailable",
		"login_no_providers": "Sign-in is not configured on the server yet",
		"account_optional": "Sign-in is optional — the game works offline without it.",
		"signed_in": "SIGNED IN",
		"signed_in_via": "Signed in via %s",
		"server_best": "ACCOUNT: BEST %s · LEVELS %s",
		"local_best": "THIS DEVICE: BEST %d · LEVELS %d",
		"syncing": "Syncing...",
		"auto_sync": "AUTO-SYNC IS ON",
		"auto_sync_offline": "No connection — will retry automatically",
		"sync_ok": "Progress synced",
		"sync_error": "Could not sync",
		"logout": "SIGN OUT",
		"logout_done": "Signed out",
		"repo_link": "SOURCE CODE ON GITHUB",
		"repo_heading": "Source code",
		"session_expired": "Session expired — sign in again",
		"tasks": "TASKS",
		"level": "LEVEL %d",
		"levels_progress": "COMPLETED %d / %d",
		"level_unlock_hint": "Complete the previous level first",
		"gem_emerald": "EMERALD",
		"gem_ruby": "RUBY",
		"gem_diamond": "DIAMOND",
		"gem_gold": "GOLD",
		"gem_mixed": "GEMS",
		"level_type_boss": "BOSS",
		"level_type_cannon": "CANNON",
		"level_type_picture": "PICTURE",
		"level_collect": "COLLECT",
		"level_moves": "MOVES LEFT: %d",
		"boss_lines": "LINES LEFT: %d",
		"boss_stunned": "STUNNED",
		"level_win": "LEVEL COMPLETE",
		"level_lose": "LEVEL FAILED",
		"level_win_boss": "Boss defeated",
		"level_win_gems": "All gems collected",
		"level_win_cannon": "All emeralds collected",
		"level_win_picture": "Picture complete",
		"level_fail_cannon": "The cannon destroyed the board",
		"level_fail_picture": "The picture can no longer be completed",
		"level_life_q": "Use a life to continue this level?",
		"picture_fixed_deck": "This level uses a fixed deck",
		"level_picture_hint": "FINISH THE PICTURE",
		"picture_cells_left": "CELLS LEFT: %d · DECK: %d",
		"next_level": "NEXT LEVEL",
		"to_tasks": "TO TASKS",
		"all_levels_done": "ALL LEVELS COMPLETE",
		"color_blue": "BLUE",
		"color_red": "RED",
		"color_green": "GREEN",
		"color_purple": "PURPLE",
		"color_gold": "GOLD",
		"color_rainbow": "RAINBOW",
		"update_available_title": "UPDATE AVAILABLE",
		"update_title": "UPDATE",
		"update_current": "Installed version %s",
		"update_new": "Version %s is available",
		"update_prompt_hint": "Download and install the new version?",
		"update_install_hint": "Android may ask for permission to install.",
		"update_install_hint_windows": "The game will close and restart automatically.",
		"update_install": "UPDATE",
		"update_stay": "KEEP OLD VERSION",
		"update_downloading": "Downloading update…",
		"update_failed_title": "UPDATE FAILED",
		"update_failed_text": "Could not download the update.",
		"update_failed_hint": "Check your connection and try again.",
		"update_installer_failed": "Could not start the update.",
		"update_installer_hint": "Allow installing from this app.",
		"update_installer_hint_windows": "Try downloading the update again.",
		"update_retry": "RETRY",
		"update_cancel": "CANCEL",
		"update_reminder": "UPDATE",
	},
	"ru": {
		"play": "ИГРАТЬ",
		"continue_game": "ПРОДОЛЖИТЬ ИГРУ",
		"continue_level": "ПРОДОЛЖИТЬ ЗАДАНИЕ",
		"free_play": "СВОБОДНАЯ ИГРА",
		"new_game": "НАЧАТЬ НОВУЮ ИГРУ",
		"settings": "НАСТРОЙКИ",
		"tab_audio": "ЗВУК",
		"tab_skins": "БЛОКИ",
		"tab_account": "АККАУНТ",
		"tab_dealer": "ДИЛЕР",
		"tab_language": "ЯЗЫК",
		"language_title": "ЯЗЫК ИНТЕРФЕЙСА",
		"language_hint": "Применяется сразу и сохраняется автоматически",
		"language_system": "Как в системе",
		"language_system_desc": "Язык берётся из системы: %s",
		"language_russian": "Русский",
		"language_russian_desc": "Русский интерфейс",
		"language_english": "English",
		"language_english_desc": "Английский интерфейс",
		"language_changed": "Язык изменён",
		"dealer_title": "РЕЖИМ ДИЛЕРА",
		"dealer_hint": "Как дилер подбирает фигуры",
		"dealer_classic": "КЛАССИЧЕСКИЙ",
		"dealer_classic_short": "Умный: комбо, выемки и рост сложности",
		"dealer_old": "СТАРЫЙ ДИЛЕР",
		"dealer_old_short": "Оригинальный честный дилер без подсказок",
		"dealer_scope_1": "Применится к следующей тройке.",
		"dealer_scope_2": "В заданиях всегда работает старый дилер.",
		"close": "ЗАКРЫТЬ",
		"dealer_info_classic_title": "КЛАССИЧЕСКИЙ ДИЛЕР",
		"dealer_info_classic": "Умный дилер смотрит на поле и старается\nдать фигуру, которая собирает 2–4 линии\nили закрывает выемку. В лёгкой фазе\nон заглядывает на 1–2 хода вперёд.\n\nДо 1000 очков помощь действует всегда.\n1000–1500 — слабеет, 1500–2000 — реже.\nС 2000 до 3000 возвращается старый дилер,\nпосле 3000 — всегда старый.\n\nКаждая тройка честная: в ней есть хотя бы\nодин решаемый порядок постановки.",
		"dealer_info_old_title": "СТАРЫЙ ДИЛЕР",
		"dealer_info_old": "Оригинальный честный дилер: фигуры\nвыбираются по обычным весам, без\nподсказок под комбо и выемки.\n\nКаждая тройка так же решаема, но\nсложность не зависит от счёта. Так игра\nработала до добавления умного дилера.\n\nЗадания всегда используют этот режим.",
		"best": "РЕКОРД %d",
		"music": "МУЗЫКА",
		"track": "ТРЕК",
		"load_music": "ЗАГРУЗИТЬ СВОЮ",
		"sfx": "ЗВУКИ",
		"narrator": "ДИКТОР",
		"vibration": "ВИБРАЦИЯ",
		"skin": "СКИН БЛОКОВ",
		"skin_hint": "листайте стрелками",
		"skin_upload": "ЗАГРУЗИТЬ КАРТИНКУ",
		"back": "НАЗАД",
		"settings_saved": "Настройки сохраняются автоматически",
		"no_moves": "ХОДОВ НЕТ",
		"use_life_q": "Потратить жизнь и продолжить?",
		"score": "СЧЁТ",
		"use_life": "ИСПОЛЬЗОВАТЬ ЖИЗНЬ",
		"give_up": "СДАТЬСЯ",
		"game_over": "ИГРА ОКОНЧЕНА",
		"your_score": "ВАШ СЧЁТ",
		"play_again": "ИГРАТЬ СНОВА",
		"main_menu": "В МЕНЮ",
		"report_btn": "ПОСМОТРЕТЬ ОТЧЁТ",
		"report_title": "РАЗБОР ОШИБКИ",
		"report_subtitle": "ИИ-разбор ходов · без интернета",
		"report_back": "НАЗАД",
		"report_legend_error": "ОШИБКА",
		"report_legend_safe": "БЕЗОПАСНО",
		"report_actual": "Ваш ход: %s в строку %d, столбец %d.",
		"report_mistake_last": "После него все оставшиеся фигуры уже не помещаются.",
		"report_mistake_earlier": "Из-за этого хода позже не осталось безопасного продолжения.",
		"report_safe": "Безопаснее: %s в строку %d, столбец %d.",
		"report_safe_room": "После него свободно клеток: %d, и все оставшиеся фигуры помещаются.",
		"report_picture_actual": "Деталь встала в строку %d, столбец %d.",
		"report_picture_mistake": "С этого места рисунок уже не собрать.",
		"report_picture_safe": "Её нужно было поставить в строку %d, столбец %d.",
		"report_cannon_actual": "Последний ход: %s в строку %d, столбец %d, когда ходы уже заканчивались.",
		"report_cannon_mistake": "Пушка разнесла доску.",
		"report_cannon_safe": "Безопаснее: %s в строку %d, столбец %d. Этот ход сжигает линий: %d и оставляет ходов: %d.",
		"report_no_history": "Не удалось восстановить прошлый ход. Старайтесь оставлять больше свободного места для следующих фигур.",
		"report_unavailable": "Истории ходов для этого забега пока нет. Сделайте несколько ходов и попробуйте снова.",
		"piece_single": "кубик",
		"piece_line": "линия из %d",
		"piece_square": "квадрат %d×%d",
		"piece_shape": "фигура %d×%d",
		"good": "Хорошо",
		"great": "Отлично",
		"excellent": "Превосходно",
		"unbelievable": "Потрясающе",
		"monster": "Ты просто монстр!",
		"pick_music": "Выберите музыку",
		"pick_image": "Выберите картинку",
		"music_loaded": "Своя музыка добавлена",
		"music_error": "Не удалось загрузить аудио",
		"skin_loaded": "Картинка загружена",
		"skin_error": "Не удалось загрузить картинку",
		"custom_skin": "Своя картинка",
		"custom_music": "Своя музыка",
		"formats_audio": "OGG · MP3 · WAV",
		"formats_image": "PNG · JPG · WEBP · BMP",
		"account_intro": "Войдите, чтобы синхронизировать рекорд, задания и текущую игру между устройствами.",
		"account_intro_1": "Войдите, чтобы синхронизировать рекорд,",
		"account_intro_2": "задания и текущую игру между устройствами.",
		"login_google": "Войти через Google",
		"login_github": "Войти через GitHub",
		"login_title": "ВХОД ЧЕРЕЗ %s",
		"login_hint": "Введите этот код в браузере:",
		"login_wait": "Ожидание подтверждения…",
		"login_open": "ОТКРЫТЬ БРАУЗЕР",
		"login_cancel": "ОТМЕНА",
		"login_copied": "Код скопирован в буфер обмена",
		"login_success": "Вход выполнен",
		"login_error": "Не удалось войти",
		"login_expired": "Код устарел — начните вход заново",
		"login_denied": "Вход отменён",
		"login_unavailable": "Вход через %s пока не настроен",
		"login_no_server": "Сервер входа недоступен",
		"login_no_providers": "Вход пока не настроен на сервере",
		"account_optional": "Вход необязателен — игра работает и без него.",
		"signed_in": "ВЫ ВОШЛИ",
		"signed_in_via": "Вход через %s",
		"server_best": "В АККАУНТЕ: РЕКОРД %s · ЗАДАНИЯ %s",
		"local_best": "НА УСТРОЙСТВЕ: РЕКОРД %d · ЗАДАНИЯ %d",
		"syncing": "Синхронизация…",
		"auto_sync": "АВТОСИНХРОНИЗАЦИЯ ВКЛЮЧЕНА",
		"auto_sync_offline": "Нет связи — повторим автоматически",
		"sync_ok": "Прогресс синхронизирован",
		"sync_error": "Не удалось синхронизировать",
		"logout": "ВЫЙТИ",
		"logout_done": "Вы вышли из аккаунта",
		"repo_link": "ИСХОДНЫЙ КОД НА GITHUB",
		"repo_heading": "Исходный код",
		"session_expired": "Сессия истекла — войдите снова",
		"tasks": "ЗАДАНИЯ",
		"level": "УРОВЕНЬ %d",
		"levels_progress": "ПРОЙДЕНО %d / %d",
		"level_unlock_hint": "Сначала пройдите предыдущий уровень",
		"gem_emerald": "ИЗУМРУД",
		"gem_ruby": "РУБИН",
		"gem_diamond": "АЛМАЗ",
		"gem_gold": "ЗОЛОТО",
		"gem_mixed": "САМОЦВЕТЫ",
		"level_type_boss": "БОСС",
		"level_type_cannon": "ПУШКА",
		"level_type_picture": "РИСУНОК",
		"level_collect": "СОБЕРИТЕ",
		"level_moves": "ОСТАЛОСЬ ХОДОВ: %d",
		"boss_lines": "ОСТАЛОСЬ ЛИНИЙ: %d",
		"boss_stunned": "ОГЛУШЁН",
		"level_win": "УРОВЕНЬ ПРОЙДЕН",
		"level_lose": "УРОВЕНЬ ПРОВАЛЕН",
		"level_win_boss": "Босс повержен",
		"level_win_gems": "Все самоцветы собраны",
		"level_win_cannon": "Все изумруды собраны",
		"level_win_picture": "Рисунок завершён",
		"level_fail_cannon": "Пушка разнесла доску",
		"level_fail_picture": "Рисунок уже не собрать",
		"level_life_q": "Потратить жизнь и продолжить уровень?",
		"picture_fixed_deck": "В этом задании фиксированная колода",
		"level_picture_hint": "ДОРИСУЙТЕ КАРТИНКУ",
		"picture_cells_left": "ОСТАЛОСЬ КЛЕТОК: %d · КОЛОДА: %d",
		"next_level": "СЛЕДУЮЩИЙ УРОВЕНЬ",
		"to_tasks": "К ЗАДАНИЯМ",
		"all_levels_done": "ВСЕ ЗАДАНИЯ ПРОЙДЕНЫ",
		"color_blue": "СИНИЙ",
		"color_red": "КРАСНЫЙ",
		"color_green": "ЗЕЛЁНЫЙ",
		"color_purple": "ФИОЛЕТОВЫЙ",
		"color_gold": "ЗОЛОТОЙ",
		"color_rainbow": "РАДУЖНЫЙ",
		"update_available_title": "ДОСТУПНО ОБНОВЛЕНИЕ",
		"update_title": "ОБНОВЛЕНИЕ",
		"update_current": "Установлена версия %s",
		"update_new": "Доступна версия %s",
		"update_prompt_hint": "Скачать и установить новую версию?",
		"update_install_hint": "Android может запросить разрешение на установку.",
		"update_install_hint_windows": "Игра закроется и запустится заново.",
		"update_install": "ОБНОВИТЬ",
		"update_stay": "ОСТАТЬСЯ КАК ЕСТЬ",
		"update_downloading": "Загрузка обновления…",
		"update_failed_title": "НЕ УДАЛОСЬ ОБНОВИТЬ",
		"update_failed_text": "Не удалось скачать обновление.",
		"update_failed_hint": "Проверьте подключение и попробуйте ещё раз.",
		"update_installer_failed": "Не удалось запустить обновление.",
		"update_installer_hint": "Разрешите установку из этого приложения.",
		"update_installer_hint_windows": "Попробуйте скачать обновление ещё раз.",
		"update_retry": "ПОВТОРИТЬ",
		"update_cancel": "ОТМЕНА",
		"update_reminder": "ОБНОВИТЬ",
	},
}

var SKINS: Array = []
var _lang: String = "en"
var _lang_fixed: String = ""
var language_setting: String = "auto"

var screen: int = Screen.MENU
var transitioning: bool = true
var trans_alpha: float = 1.0
var enter_t: float = 1.0
var settings_return: int = Screen.MENU
var level_progress: int = 0
var _has_saved_run: bool = false
var _has_saved_level: bool = false
var _saved_level_index: int = -1
var _free_run_active: bool = false
var level_mode: bool = false
var current_level: int = -1
var level_type: String = ""
var level_picture_fill: int = 0
var level_picture_strict: bool = false
var level_picture_deck: Array = []
var level_picture_wrong_mask: int = 0
var level_gems: Array = []
var level_targets: Array = [0, 0, 0, 0]
var level_collected: Array = [0, 0, 0, 0]
var level_moves: int = 0
var level_moves_max: int = 0
var level_boss_hp: int = 0
var level_boss_max_hp: int = 0
var level_boss_color: String = ""
var level_boss_throw: int = 1
var level_boss_stun: int = 0
var level_boss_hit_t: float = 0.0
var level_boss_cast_t: float = 0.0
var level_boss_pain_t: float = 0.0
var level_boss_knock_vec: Vector2 = Vector2.ZERO
var level_boss_knock_t: float = 0.0
var level_boss_knock_total: float = 0.62
var level_boss_active: bool = false
var level_boss_intro_active: bool = false
var level_boss_intro_t: float = 0.0
var level_boss_intro_after: int = 3
var level_boss_intro_moves: int = 0
var level_boss_flyers: Array = []
var level_boss_slam_done: bool = false
var boss_cells: int = 0
var boss_bombs: Array = []
var boss_projectiles: Array = []
var boss_piece_throws: Array = []
var boss_pending_mask: int = 0
var boss_impact_rings: Array = []
var level_gem_pops: Array = []
var level_ending: bool = false
var level_end_win: bool = false
var level_end_reason: String = ""
var level_end_delay: float = 0.0
var level_cannon_fire_t: float = 0.0
var level_fail_reason: String = ""
var level_seed_override: int = 0
var _base_position: Vector2 = Vector2.ZERO
var _base_visible_rect: Rect2 = Rect2(0, 0, W, H)
var update_check_url: String = UPDATE_URL_DEFAULT
var update_checking: bool = false
var update_checked: bool = false
var update_available: bool = false
var update_current: String = ""
var update_version: String = ""
var update_package_url: String = ""
var update_package_size: int = 0
var update_package_sha256: String = ""
var update_dialog: String = ""
var update_reminder_visible: bool = false
var update_progress: float = 0.0
var update_error: String = ""
var update_download_request: HTTPRequest
var update_downloading: bool = false
var update_prompt_pending: bool = false
var update_local_override: String = ""
var update_force_check: bool = false
var update_debug_stay: bool = false
var update_debug_download: bool = false
var update_debug_download_only: bool = false

var dealer: DealerClass
var board: int = 0
var colors: Array = []
var hand: Array = []
var hand_used: Array = [false, false, false]
var lives: int = MAX_LIVES
var undo_left: int = MAX_UNDOS
var undo_history: Array = []
var reroll_left: int = MAX_REROLLS
var reroll_phase: String = ""
var reroll_t: float = 0.0
var reroll_old_hand: Array = []
var reroll_old_used: Array = []
var score: int = 0
var display_score: float = 0.0
var best: int = 0
var combo: int = 0
var game_over: bool = false
var overlay_mode: String = ""
var overlay_t: float = 0.0
var report_return_mode: String = "final"
var move_log: Array = []
var picture_mistake_info: Dictionary = {}
var loss_report: Dictionary = {}
var drag_index: int = -1
var drag_pick: Vector2 = Vector2.ZERO
var mouse_pos: Vector2 = Vector2.ZERO
var game_time: float = 0.0
var bg_time: float = 0.0

var music_volume: float = 0.65
var sfx_volume: float = 0.85
var voice_enabled: bool = true
var voice_anim: float = 1.0
var MUSIC_TRACKS: Array = []
var music_track_index: int = 0
var _saved_music_id: String = ""
var _saved_skin_id: String = ""
var settings_tab: int = 0
var dealer_mode: String = "classic"
var dealer_info_mode: String = ""
var api_base: String = API_BASE_DEFAULT
var auth_token: String = ""
var auth_provider: String = ""
var auth_name: String = ""
var auth_login: String = ""
var auth_account_id: int = 0
var auth_providers: Array = []
var auth_providers_loaded: bool = false
var auth_server_ok: bool = false
var auth_remote_best: int = -1
var auth_remote_level: int = -1
var auth_login_active: bool = false
var auth_login_id: String = ""
var auth_user_code: String = ""
var auth_verification_uri: String = ""
var auth_login_provider: String = ""
var auth_login_interval: float = 5.0
var auth_login_expires_at: float = 0.0
var auth_login_generation: int = 0
var _levels_structure_dirty: bool = false
var auth_loading: bool = false
var auth_syncing: bool = false
var auth_me_running: bool = false
var auth_sync_failed: bool = false
var auth_progress_dirty: bool = false
var cloud_meta_path: String = CLOUD_META_PATH
var cloud_run_saved_at: float = 0.0
var cloud_run_dirty: bool = false
var _auto_sync_debounce: float = 0.0
var _auto_sync_dirty_age: float = 0.0
var _auto_sync_poll_timer: float = 0.0
var _file_dialog: FileDialog
var _notice_text: String = ""
var _notice_t: float = 0.0
var skin_index: int = 0
var vibration: bool = true
var dragging_slider: int = -1
var vib_anim: float = 0.0

var skin_tex: Dictionary = {}
var empty_tex: Dictionary = {}
var tex_logo: Texture2D
var tex_diamond: Texture2D
var tex_spark: Texture2D
var tex_white: Texture2D
var tex_app_icon: Texture2D
var tex_github_mark: Texture2D
var tex_google_g: Texture2D
var tex_cannon: Texture2D
var gem_tex: Array = []
var tile_tex: Dictionary = {}
var font_regular: Font
var font_bold: Font
var emoji_font: Font
var _panel_sb: StyleBoxFlat
var _hud_sb: StyleBoxFlat
var _track_sb: StyleBoxFlat
var _fill_sb: StyleBoxFlat
var _bg_tex: GradientTexture2D

var decor: Array = []
var menu_snow: Array = []
var chips: Array = []
var sparks: Array = []
var clear_anims: Array = []
var cell_pop: Dictionary = {}
var heart_break: Dictionary = {}
var callout: Dictionary = {}
var line_fx: Array = []
var flash_t: float = 0.0
var flash_dur: float = 0.0
var flash_col: Color = Color(1, 1, 1, 1)
var flash_rainbow: bool = false
var rainbow_fx_t: float = 0.0
var rainbow_fx_dur: float = 0.0
var rainbow_fx_spawn_t: float = 0.0
var wave_t: float = 0.0
var fever_t: float = 0.0
var fever_spawn_t: float = 0.0
var fever_pieces: Array = []
var score_pulse: float = 0.0
var shake: float = 0.0
var screen_shake_t: float = 0.0
var screen_shake_total: float = 0.0
var screen_shake_amp: float = 0.0
var score_flyers: Array = []
var monster_event_active: bool = false
var monster_event_t: float = 0.0
var monster_event_hit_done: bool = false
var monster_event_flyers: Array = []
var monster_event_hitter: Dictionary = {}
var level_cannon_fired: bool = false
var level_cannon_impact_done: bool = false
var cannon_life_snapshot: Dictionary = {}
var skin_pop_t: float = 1.0
var hover_anim: Dictionary = {}
var sfx_players: Dictionary = {}
var music_player: AudioStreamPlayer
var boss_music_player: AudioStreamPlayer
var boss_music_stream: AudioStream = null
var boss_music_on: bool = false
var voice_player: AudioStreamPlayer
var voice_streams: Dictionary = {}
var _shot_mode: bool = false
var _no_persist: bool = false
var _touch_index: int = -1
var _force_mobile_layout: bool = false
var _layout_scale: float = 1.0
var _layout_mode: String = "phone"
var _visible_stage_rect: Rect2 = Rect2(0, 0, W, H)
var _tray_hit_grow: float = 14.0
var _best_icon_center: Vector2 = Vector2(43, 47)
var _best_text_x: float = 74.0
var _menu_logo_center: Vector2 = Vector2(360, 208)
var _menu_logo_size: Vector2 = Vector2(600, 396)
var _menu_center_x: float = 360.0
var _score_center: Vector2 = Vector2(360, 152)
var _score_font: int = 80
var _score_diamond: float = 176.0
var _callout_center: Vector2 = Vector2(360, 878)
var _hearts_x: float = 312.0
var _notice_y: float = 1216.0
var _level_ui_left: float = 0.0
var _level_ui_w: float = 720.0
var _level_hud_dy: float = 0.0
var _level_title_y: float = 58.0
var _levels_title_y: float = 148.0
var _levels_progress_y: float = 196.0
var _settings_title_y: float = 148.0
var _settings_notice_y: float = 1216.0
var _settings_content_dx: float = 0.0
var _settings_content_dy: float = 0.0
var _settings_panel_rect: Rect2 = Rect2(60, 270, 600, 610)
var _overlay_center: Vector2 = Vector2(360, 630)
var _overlay_scale: float = 1.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_init_skins()
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--shot="):
			_shot_mode = true
	_force_mobile_layout = args.has("--mobile") or args.has("--mobiletest")
	var has_seedsearch := false
	for a in args:
		if a.begins_with("--seedsearch="):
			has_seedsearch = true
	_no_persist = _shot_mode or args.has("--selftest") or args.has("--machinetest") or args.has("--mobiletest") or args.has("--layouttest") or args.has("--scrolltest") or args.has("--leveltest") or args.has("--runtest") or args.has("--reporttest") or args.has("--updatetest") or args.has("--updatetestapply") or has_seedsearch
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	for a in args:
		if a.begins_with("--lang="):
			var wanted_lang := a.substr(7).to_lower()
			if wanted_lang == "ru" or wanted_lang == "en":
				_lang_fixed = wanted_lang
		elif a.begins_with("--api="):
			api_base = a.substr(6).strip_edges().trim_suffix("/")
		elif a.begins_with("--updateurl="):
			update_check_url = a.substr(12).strip_edges()
		elif a.begins_with("--updatelocal="):
			update_local_override = a.substr(14).strip_edges()
		elif a == "--updatecheck":
			update_force_check = true
		elif a == "--updatestay":
			update_debug_stay = true
		elif a == "--updatetestdownload":
			update_debug_download = true
			update_debug_download_only = true
		elif a == "--updatetestapply":
			update_debug_download = true
	if not _no_persist:
		_load_progress()
		_load_saved_run_info()
		_load_cloud_meta()
	_lang = _resolve_language()
	_auto_sync_poll_timer = AUTO_SYNC_POLL
	if _levels_structure_dirty:
		call_deferred("_save_progress")
	_load_textures()
	_make_fonts()
	_load_custom_skin_from_disk()
	_restore_skin_selection()
	_init_music_tracks()
	_init_decor()
	_init_menu_snow()
	_apply_skin()
	_setup_audio()
	_apply_audio()
	voice_anim = 1.0 if voice_enabled else 0.0
	_track_sb = StyleBoxFlat.new()
	_track_sb.bg_color = Color(0.14, 0.05, 0.03, 0.65)
	_track_sb.set_corner_radius_all(10)
	for k in ["play", "new_game", "new_run", "tasks", "settings", "back", "settings_menu", "settings_tasks", "levels_back", "level_back", "gear", "undo", "reroll", "skin_l", "skin_r", "vibrate", "ove_primary", "ove_secondary", "ove_report", "ove_report_back", "tab_audio", "tab_skins", "tab_account", "tab_dealer", "tab_language", "music_prev", "music_next", "music_custom", "narrator", "skin_upload", "auth_google", "auth_github", "auth_open", "auth_cancel", "account_logout", "account_repo", "dealer_classic", "dealer_old", "dealer_info_classic", "dealer_info_old", "dealer_info_close", "lang_auto", "lang_ru", "lang_en", "update_primary", "update_secondary", "update_cancel", "update_reminder"]:
		hover_anim[k] = 0.0
	for i in LEVEL_COUNT:
		hover_anim["level_%d" % i] = 0.0
	if args.has("--selftest"):
		_run_selftest()
		return
	if args.has("--machinetest"):
		_run_machinetest()
		return
	if args.has("--mobiletest"):
		call_deferred("_run_mobiletest")
		return
	if args.has("--layouttest"):
		call_deferred("_run_layouttest")
		return
	if args.has("--scrolltest"):
		call_deferred("_run_scrolltest")
		return
	if args.has("--leveltest"):
		_run_leveltest()
		return
	if args.has("--updatetest"):
		_run_update_selftest()
		return
	if args.has("--reporttest"):
		var report_ok := _test_loss_report()
		print("REPORTTEST %s" % ("ok" if report_ok else "fail"))
		get_tree().quit(0 if report_ok else 1)
		return
	for a in args:
		if a.begins_with("--seedsearch="):
			_run_seedsearch(clampi(int(a.substr(13)) - 1, 0, LEVEL_COUNT - 1))
			return
	if _shot_mode:
		_apply_mobile_layout()
		get_viewport().size_changed.connect(_apply_mobile_layout)
		_setup_shot_state(args)
		if update_force_check:
			call_deferred("_update_check_start")
		call_deferred("_auto_shot")
	else:
		if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
			if tex_app_icon != null:
				DisplayServer.set_icon(tex_app_icon.get_image())
			get_window().min_size = Vector2i(640, 480)
			_fit_window()
		_apply_mobile_layout()
		get_viewport().size_changed.connect(_apply_mobile_layout)
		trans_alpha = 1.0
		transitioning = true
		enter_t = 0.0
		var tw := create_tween()
		tw.tween_property(self, "trans_alpha", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(self, "enter_t", 1.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_callback(_on_transition_done)
		call_deferred("_account_bootstrap")
		if (not _no_persist and _update_platform_supported()) or update_force_check:
			call_deferred("_update_check_start")
	if args.has("--runtest"):
		call_deferred("_run_run_save_test")


func _init_skins() -> void:
	SKINS = [
		{
			"id": "amber", "name": "Amber", "name_ru": "Янтарь",
			"bg_top": Color(0.769, 0.278, 0.149), "bg_bot": Color(0.47, 0.12, 0.06),
			"panel": Color(0.38, 0.10, 0.06, 0.90), "empty": Color(0.349, 0.094, 0.055),
			"accent": Color(0.81, 0.95, 0.37),
			"blocks": [Color(1.0, 0.588, 0.078), Color(1.0, 0.667, 0.173), Color(0.925, 0.486, 0.039), Color(1.0, 0.745, 0.306), Color(1.0, 0.824, 0.510), Color(0.855, 0.408, 0.031)],
		},
		{
			"id": "ocean", "name": "Ocean", "name_ru": "Океан",
			"bg_top": Color(0.063, 0.424, 0.549), "bg_bot": Color(0.02, 0.17, 0.24),
			"panel": Color(0.028, 0.20, 0.29, 0.90), "empty": Color(0.024, 0.184, 0.267),
			"accent": Color(0.84, 0.97, 1.0),
			"blocks": [Color(0.204, 0.722, 0.878), Color(0.322, 0.824, 0.933), Color(0.118, 0.580, 0.745), Color(0.502, 0.902, 0.965), Color(0.627, 0.925, 0.980), Color(0.063, 0.439, 0.620)],
		},
		{
			"id": "berry", "name": "Berry", "name_ru": "Ягода",
			"bg_top": Color(0.588, 0.141, 0.361), "bg_bot": Color(0.26, 0.05, 0.18),
			"panel": Color(0.30, 0.06, 0.20, 0.90), "empty": Color(0.278, 0.055, 0.184),
			"accent": Color(1.0, 0.86, 0.90),
			"blocks": [Color(0.941, 0.322, 0.565), Color(0.980, 0.478, 0.706), Color(0.784, 0.251, 0.682), Color(0.659, 0.361, 0.878), Color(0.988, 0.627, 0.776), Color(0.439, 0.235, 0.792)],
		},
		{
			"id": "mint", "name": "Mint", "name_ru": "Мята",
			"bg_top": Color(0.102, 0.463, 0.345), "bg_bot": Color(0.03, 0.20, 0.15),
			"panel": Color(0.04, 0.23, 0.17, 0.90), "empty": Color(0.035, 0.212, 0.157),
			"accent": Color(0.82, 1.0, 0.80),
			"blocks": [Color(0.204, 0.784, 0.565), Color(0.353, 0.878, 0.667), Color(0.102, 0.620, 0.447), Color(0.549, 0.922, 0.729), Color(0.690, 0.965, 0.800), Color(0.071, 0.502, 0.353)],
		},
		{
			"id": "gold", "name": "Gold", "name_ru": "Золото",
			"bg_top": Color(0.306, 0.212, 0.086), "bg_bot": Color(0.10, 0.065, 0.025),
			"panel": Color(0.17, 0.115, 0.045, 0.90), "empty": Color(0.157, 0.106, 0.039),
			"accent": Color(1.0, 0.93, 0.65),
			"blocks": [Color(0.957, 0.745, 0.251), Color(1.0, 0.847, 0.424), Color(0.839, 0.620, 0.157), Color(1.0, 0.902, 0.604), Color(1.0, 0.949, 0.769), Color(0.792, 0.549, 0.118)],
		},
		{
			"id": "lavender", "name": "Lavender", "name_ru": "Лаванда",
			"bg_top": Color(0.369, 0.235, 0.557), "bg_bot": Color(0.16, 0.09, 0.28),
			"panel": Color(0.20, 0.12, 0.34, 0.90), "empty": Color(0.184, 0.114, 0.314),
			"accent": Color(0.93, 0.88, 1.0),
			"blocks": [Color(0.659, 0.502, 0.949), Color(0.776, 0.620, 1.0), Color(0.533, 0.376, 0.847), Color(0.863, 0.737, 1.0), Color(0.918, 0.824, 1.0), Color(0.439, 0.322, 0.761)],
		},
		{
			"id": "classic", "name": "Classic", "name_ru": "Классика",
			"bg_top": Color(0.176, 0.282, 0.510), "bg_bot": Color(0.09, 0.14, 0.30),
			"panel": Color(0.11, 0.157, 0.318, 0.90), "empty": Color(0.102, 0.149, 0.294),
			"accent": Color(0.98, 0.98, 1.0),
			"blocks": [Color(0.176, 0.722, 0.902), Color(0.949, 0.549, 0.165), Color(0.612, 0.396, 0.925), Color(0.973, 0.769, 0.243), Color(0.298, 0.753, 0.408), Color(0.918, 0.290, 0.329)],
		},
	]

func _load_textures() -> void:
	for sk in SKINS:
		var sid: String = sk.id
		var arr: Array = []
		for i in COLOR_COUNT:
			arr.append(load("res://assets/blocks/%s_%d.png" % [sid, i]))
		skin_tex[sid] = arr
		empty_tex[sid] = load("res://assets/blocks/%s_empty.png" % sid)
	tex_logo = load("res://assets/ui/logo.png")
	tex_diamond = load("res://assets/ui/diamond.png")
	tex_spark = load("res://assets/ui/spark.png")
	tex_white = load("res://assets/ui/block_white.png")
	tex_app_icon = load("res://assets/icon.png")
	tex_github_mark = load("res://assets/ui/github-mark-white.png")
	tex_google_g = load("res://assets/ui/google-g.png")
	tex_cannon = load("res://assets/ui/cannon.png")
	gem_tex = [
		load("res://assets/ui/gem_emerald.png"),
		load("res://assets/ui/gem_ruby.png"),
		load("res://assets/ui/gem_diamond.png"),
		load("res://assets/ui/gem_gold.png"),
	]
	for n in ["green", "orange", "dark", "blue", "pink", "red"]:
		tile_tex[n] = load("res://assets/ui/tile_%s.png" % n)

func _load_custom_skin_from_disk() -> void:
	if not FileAccess.file_exists(CUSTOM_SKIN_PATH):
		return
	var bytes := FileAccess.get_file_as_bytes(CUSTOM_SKIN_PATH)
	if bytes.is_empty():
		return
	var img := _load_image_from_bytes(bytes, "png")
	if img != null:
		_install_custom_skin(img, 256, false, false)

func _restore_skin_selection() -> void:
	if _saved_skin_id != "":
		for i in SKINS.size():
			if str(SKINS[i].id) == _saved_skin_id:
				skin_index = i
				return
	skin_index = clampi(skin_index, 0, SKINS.size() - 1)

func _load_image_from_bytes(bytes: PackedByteArray, hint_ext := "") -> Image:
	if bytes.is_empty():
		return null
	var ext := hint_ext.to_lower().trim_prefix(".")
	var loaders: Array = []
	if ext == "png":
		loaders = ["load_png_from_buffer"]
	elif ext == "jpg" or ext == "jpeg":
		loaders = ["load_jpg_from_buffer"]
	elif ext == "webp":
		loaders = ["load_webp_from_buffer"]
	elif ext == "bmp":
		loaders = ["load_bmp_from_buffer"]
	else:
		loaders = ["load_png_from_buffer", "load_jpg_from_buffer", "load_webp_from_buffer", "load_bmp_from_buffer"]
	for method in loaders:
		var img := Image.new()
		var err := ERR_UNAVAILABLE
		match method:
			"load_png_from_buffer":
				err = img.load_png_from_buffer(bytes)
			"load_jpg_from_buffer":
				err = img.load_jpg_from_buffer(bytes)
			"load_webp_from_buffer":
				err = img.load_webp_from_buffer(bytes)
			"load_bmp_from_buffer":
				err = img.load_bmp_from_buffer(bytes)
		if err == OK and img.get_width() > 0 and img.get_height() > 0:
			return img
	return null

func _center_square(img: Image, size: int) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var side := mini(w, h)
	var region := Rect2i((w - side) / 2, (h - side) / 2, side, side)
	var out := img.get_region(region)
	out.convert(Image.FORMAT_RGBA8)
	out.resize(size, size, Image.INTERPOLATE_LANCZOS)
	return out

func _image_average(img: Image) -> Color:
	var w := img.get_width()
	var h := img.get_height()
	if w <= 0 or h <= 0:
		return Color(0.3, 0.3, 0.3)
	var r := 0.0
	var g := 0.0
	var b := 0.0
	var count := 0.0
	var step := 8
	for y in range(0, h, step):
		for x in range(0, w, step):
			var c := img.get_pixel(x, y)
			if c.a < 0.15:
				continue
			r += c.r
			g += c.g
			b += c.b
			count += 1.0
	if count <= 0.0:
		return Color(0.3, 0.3, 0.3)
	return Color(r / count, g / count, b / count, 1.0)

func _install_custom_skin(img: Image, _storage_size: int, select := true, persist := true) -> bool:
	var source := _center_square(img, 256)
	var tile_source := _center_square(source, 128)
	var white_img: Image = tex_white.get_image()
	var tile_base: Image = skin_tex["amber"][0].get_image()
	var empty_base: Image = empty_tex["amber"].get_image()
	if white_img == null or tile_base == null or empty_base == null:
		return false
	var average := _image_average(source)
	var tiles: Array = []
	var palette: Array = []
	for i in COLOR_COUNT:
		var variant: Image = tile_source.duplicate()
		variant.adjust_bcs(1.0 + (float(i) - 2.5) * 0.035, 1.0, 1.0)
		var tile := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 128:
				var c := variant.get_pixel(x, y)
				var shade := white_img.get_pixel(x, y)
				var mask := tile_base.get_pixel(x, y)
				var mix := 0.22 * shade.a
				tile.set_pixel(x, y, Color(
					lerpf(c.r, shade.r, mix),
					lerpf(c.g, shade.g, mix),
					lerpf(c.b, shade.b, mix),
					mask.a
				))
		tile.generate_mipmaps()
		tiles.append(ImageTexture.create_from_image(tile))
		palette.append(_image_average(tile))
	var dark := average.darkened(0.78)
	var empty_img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var shade2 := white_img.get_pixel(x, y)
			var mask2 := empty_base.get_pixel(x, y)
			var mix2 := 0.10 * shade2.a
			empty_img.set_pixel(x, y, Color(
				lerpf(dark.r, shade2.r, mix2),
				lerpf(dark.g, shade2.g, mix2),
				lerpf(dark.b, shade2.b, mix2),
				mask2.a
			))
	empty_img.generate_mipmaps()
	var bg_top := average.darkened(0.60)
	var bg_bot := average.darkened(0.82)
	var panel := average.darkened(0.70)
	panel.a = 0.90
	var accent := average.lerp(Color(1, 1, 1), 0.55)
	var skin := {
		"id": "custom",
		"name": "Custom image",
		"name_ru": "Своя картинка",
		"bg_top": bg_top,
		"bg_bot": bg_bot,
		"panel": panel,
		"empty": dark,
		"accent": accent,
		"blocks": palette,
	}
	var idx := -1
	for i in SKINS.size():
		if str(SKINS[i].id) == "custom":
			idx = i
			break
	if idx < 0:
		SKINS.append(skin)
		idx = SKINS.size() - 1
	else:
		SKINS[idx] = skin
	skin_tex["custom"] = tiles
	empty_tex["custom"] = ImageTexture.create_from_image(empty_img)
	if select:
		skin_index = idx
		_apply_skin()
		skin_pop_t = 0.0
	if persist:
		source.save_png(CUSTOM_SKIN_PATH)
	return true

func _make_fonts() -> void:
	var base: Font = load("res://assets/fonts/Fredoka.ttf")
	var fr := FontVariation.new()
	fr.base_font = base
	fr.variation_opentype = {2003265652: 520}
	font_regular = fr
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {2003265652: 700}
	font_bold = fv
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Segoe UI Emoji", "Apple Color Emoji", "Noto Color Emoji", "Noto Emoji", "Segoe UI Symbol"])
	sf.allow_system_fallback = true
	emoji_font = sf

func _apply_skin() -> void:
	var sk: Dictionary = SKINS[skin_index]
	_panel_sb = StyleBoxFlat.new()
	_panel_sb.bg_color = sk.panel
	_panel_sb.set_corner_radius_all(28)
	_panel_sb.border_color = Color(1, 1, 1, 0.10)
	_panel_sb.set_border_width_all(2)
	_panel_sb.shadow_color = Color(0, 0, 0, 0.32)
	_panel_sb.shadow_size = 16
	_panel_sb.shadow_offset = Vector2(0, 8)
	_hud_sb = StyleBoxFlat.new()
	_hud_sb.bg_color = Color(sk.panel.r, sk.panel.g, sk.panel.b, 0.96)
	_hud_sb.set_corner_radius_all(24)
	_hud_sb.border_color = Color(1, 1, 1, 0.10)
	_hud_sb.set_border_width_all(2)
	_hud_sb.shadow_color = Color(0, 0, 0, 0.28)
	_hud_sb.shadow_size = 10
	_hud_sb.shadow_offset = Vector2(0, 4)
	_fill_sb = StyleBoxFlat.new()
	_fill_sb.bg_color = sk.accent
	_fill_sb.set_corner_radius_all(10)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([sk.bg_top, sk.bg_bot])
	_bg_tex = GradientTexture2D.new()
	_bg_tex.gradient = g
	_bg_tex.width = 16
	_bg_tex.height = 256
	_bg_tex.fill_from = Vector2(0, 0)
	_bg_tex.fill_to = Vector2(0, 1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		_refresh_auto_language()
		if not _no_persist and auth_token != "":
			_auto_sync_poll_timer = 0.0
			_auto_sync_debounce = 0.0
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not _no_persist:
			if _free_run_active and not level_mode:
				_persist_free_run(false)
			elif level_mode:
				_persist_level_run()
			_save_progress()
			if auth_token != "":
				_auto_sync_debounce = 0.0
				_auto_sync_poll_timer = 0.0


func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(cfg_path) == OK:
		best = int(cfg.get_value("game", "best", 0))
		music_volume = clampf(float(cfg.get_value("audio", "music", 0.65)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("audio", "sfx", 0.85)), 0.0, 1.0)
		voice_enabled = bool(cfg.get_value("audio", "voice", true))
		skin_index = clampi(int(cfg.get_value("game", "skin", 0)), 0, SKINS.size() - 1)
		vibration = bool(cfg.get_value("game", "vibration", true))
		dealer_mode = str(cfg.get_value("game", "dealer_mode", "classic"))
		if dealer_mode != "classic" and dealer_mode != "old":
			dealer_mode = "classic"
		language_setting = str(cfg.get_value("game", "language", "auto"))
		if language_setting != "auto" and language_setting != "ru" and language_setting != "en":
			language_setting = "auto"
		_saved_skin_id = str(cfg.get_value("game", "skin_id", ""))
		_saved_music_id = str(cfg.get_value("audio", "track_id", ""))
		auth_token = str(cfg.get_value("account", "token", ""))
		auth_provider = str(cfg.get_value("account", "provider", ""))
		auth_name = str(cfg.get_value("account", "name", ""))
		auth_login = str(cfg.get_value("account", "login", ""))
		level_progress = clampi(int(cfg.get_value("levels", "progress", 0)), 0, LEVEL_COUNT)
		var structure := int(cfg.get_value("levels", "structure", 1))
		var migrated := _migrate_level_progress(level_progress, structure)
		if structure < 4 or migrated != level_progress:
			level_progress = migrated
			_levels_structure_dirty = true

func _migrate_level_progress(progress: int, structure: int) -> int:
	if structure < 2 and progress > 0:
		progress = clampi(progress + 10, 0, LEVEL_COUNT)
	if structure < 3 and progress > 0:
		progress = clampi(progress + 3, 0, LEVEL_COUNT)
	if structure < 4 and progress > 0:
		if progress > 13:
			if progress <= 33:
				progress = 28 + 2 * (progress - 13)
			else:
				progress = LEVEL_COUNT
		progress = clampi(progress, 0, LEVEL_COUNT)
	return progress

func _save_progress() -> void:
	if _no_persist:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("game", "best", best)
	cfg.set_value("game", "skin", skin_index)
	cfg.set_value("game", "skin_id", str(SKINS[skin_index].id) if skin_index >= 0 and skin_index < SKINS.size() else "amber")
	cfg.set_value("game", "vibration", vibration)
	cfg.set_value("game", "dealer_mode", dealer_mode)
	cfg.set_value("game", "language", language_setting)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "voice", voice_enabled)
	cfg.set_value("audio", "track_id", _current_music_id())
	cfg.set_value("account", "token", auth_token)
	cfg.set_value("account", "provider", auth_provider)
	cfg.set_value("account", "name", auth_name)
	cfg.set_value("account", "login", auth_login)
	cfg.set_value("levels", "progress", level_progress)
	cfg.set_value("levels", "structure", 4)
	cfg.save(cfg_path)

func _read_run_cfg():
	if not FileAccess.file_exists(run_path):
		return null
	var cfg := ConfigFile.new()
	if cfg.load(run_path) != OK:
		return null
	if int(cfg.get_value("run", "version", 0)) != 1:
		return null
	var colors_value = cfg.get_value("run", "colors", [])
	var hand_value = cfg.get_value("run", "hand_ids", [])
	if not (colors_value is Array) or colors_value.size() != 64:
		return null
	if not (hand_value is Array) or hand_value.is_empty():
		return null
	return cfg

func _int_array(value, expected_size := -1) -> Array:
	if not (value is Array):
		return []
	if expected_size >= 0 and value.size() != expected_size:
		return []
	var out: Array = []
	for v in value:
		if v is int or v is float or v is bool:
			out.append(int(v))
		else:
			return []
	return out

func _run_state_from_cfg(cfg: ConfigFile) -> Dictionary:
	var colors_value = cfg.get_value("run", "colors", [])
	if not (colors_value is Array):
		colors_value = []
	var hand_value = cfg.get_value("run", "hand_ids", [])
	if not (hand_value is Array):
		hand_value = []
	var used_value = cfg.get_value("run", "hand_used", [])
	if not (used_value is Array):
		used_value = []
	var history_value = cfg.get_value("run", "undo_history", [])
	if not (history_value is Array):
		history_value = []
	return {
		"version": 1,
		"board": int(cfg.get_value("run", "board", 0)),
		"colors": colors_value.duplicate(),
		"score": int(cfg.get_value("run", "score", 0)),
		"pending_score": int(cfg.get_value("run", "pending_score", 0)),
		"combo": int(cfg.get_value("run", "combo", 0)),
		"lives": int(cfg.get_value("run", "lives", MAX_LIVES)),
		"undo_left": int(cfg.get_value("run", "undo_left", MAX_UNDOS)),
		"reroll_left": int(cfg.get_value("run", "reroll_left", MAX_REROLLS)),
		"hand_ids": hand_value.duplicate(),
		"hand_used": used_value.duplicate(),
		"rng_state": int(cfg.get_value("run", "rng_state", 0)),
		"undo_history": history_value.duplicate(true),
	}

func _normalize_remote_run_state(raw) -> Dictionary:
	if not (raw is Dictionary):
		return {}
	if int(raw.get("version", 1)) != 1:
		return {}
	var colors_value := _int_array(raw.get("colors", []), 64)
	if colors_value.is_empty():
		return {}
	var hand_ids := _int_array(raw.get("hand_ids", []))
	if hand_ids.is_empty() or hand_ids.size() > 4:
		return {}
	var shape_count := DealerClass.new(0).shapes.size()
	for shape_id in hand_ids:
		if int(shape_id) < 0 or int(shape_id) >= shape_count:
			return {}
	var used_raw = raw.get("hand_used", [])
	if not (used_raw is Array):
		return {}
	var hand_used: Array = []
	for v in used_raw:
		hand_used.append(bool(v))
	var history_out: Array = []
	var history_raw = raw.get("undo_history", [])
	if history_raw is Array:
		for item in history_raw:
			if not (item is Dictionary):
				continue
			var item_ids := _int_array(item.get("hand_ids", []))
			if item_ids.size() > 4:
				continue
			var item_valid := true
			for shape_id in item_ids:
				if int(shape_id) < 0 or int(shape_id) >= shape_count:
					item_valid = false
					break
			if not item_valid:
				continue
			var item_colors := _int_array(item.get("colors", []), 64)
			if item_colors.is_empty():
				continue
			var item_used_raw = item.get("hand_used", [])
			if not (item_used_raw is Array):
				continue
			var item_used: Array = []
			for v in item_used_raw:
				item_used.append(bool(v))
			history_out.append({
				"board": int(item.get("board", 0)),
				"colors": item_colors,
				"score": int(item.get("score", 0)),
				"combo": int(item.get("combo", 0)),
				"hand_ids": item_ids,
				"hand_used": item_used,
				"wave_t": float(item.get("wave_t", 1.0)),
				"rng_state": int(item.get("rng_state", 0)),
			})
	return {
		"version": 1,
		"board": int(raw.get("board", 0)),
		"colors": colors_value,
		"score": maxi(0, int(raw.get("score", 0))),
		"pending_score": maxi(0, int(raw.get("pending_score", 0))),
		"combo": maxi(0, int(raw.get("combo", 0))),
		"lives": clampi(int(raw.get("lives", MAX_LIVES)), 0, MAX_LIVES),
		"undo_left": clampi(int(raw.get("undo_left", MAX_UNDOS)), 0, MAX_UNDOS),
		"reroll_left": clampi(int(raw.get("reroll_left", MAX_REROLLS)), 0, MAX_REROLLS),
		"hand_ids": hand_ids,
		"hand_used": hand_used,
		"rng_state": int(raw.get("rng_state", 0)),
		"undo_history": history_out,
	}

func _write_run_state_cfg(state: Dictionary) -> bool:
	var cfg := ConfigFile.new()
	for key in state.keys():
		cfg.set_value("run", key, state[key])
	return cfg.save(run_path) == OK

func _delete_run_file() -> void:
	if _no_persist:
		return
	if FileAccess.file_exists(run_path):
		var dir := DirAccess.open("user://")
		if dir != null:
			dir.remove(run_path.get_file())

func _level_piece_valid(piece) -> bool:
	if not (piece is Dictionary):
		return false
	for key in ["cells", "w", "h", "ci", "count"]:
		if not piece.has(key):
			return false
	var cells_value = piece.get("cells", [])
	return cells_value is Array and not cells_value.is_empty()

func _level_run_state_valid(state) -> bool:
	if not (state is Dictionary):
		return false
	if int(state.get("version", 0)) != 1:
		return false
	var level_index := int(state.get("level", -1))
	if level_index < 0 or level_index >= LEVEL_COUNT:
		return false
	var colors_value = state.get("colors", [])
	if not (colors_value is Array) or colors_value.size() != 64:
		return false
	var hand_value = state.get("hand", [])
	if not (hand_value is Array) or hand_value.is_empty() or hand_value.size() > 7:
		return false
	for piece in hand_value:
		if not _level_piece_valid(piece):
			return false
	var used_value = state.get("hand_used", [])
	if not (used_value is Array) or used_value.size() != hand_value.size():
		return false
	var deck_value = state.get("level_picture_deck", [])
	if not (deck_value is Array):
		return false
	for entry in deck_value:
		if not (entry is Dictionary) or not entry.has("shape") or not entry.has("anchor"):
			return false
	var gems_value = state.get("level_gems", [])
	if not (gems_value is Array) or gems_value.size() != 64:
		return false
	for key in ["level_targets", "level_collected"]:
		var values = state.get(key, [])
		if not (values is Array) or values.size() != 4:
			return false
	var history_value = state.get("undo_history", [])
	if not (history_value is Array):
		return false
	for snapshot in history_value:
		if not (snapshot is Dictionary):
			return false
		var snap_colors = snapshot.get("colors", [])
		if not (snap_colors is Array) or snap_colors.size() != 64:
			return false
		var snap_hand = snapshot.get("hand", [])
		var snap_used = snapshot.get("hand_used", [])
		if not (snap_hand is Array) or not (snap_used is Array) or snap_used.size() != snap_hand.size():
			return false
		for piece in snap_hand:
			if not _level_piece_valid(piece):
				return false
	return true

func _read_level_run_state() -> Dictionary:
	if not FileAccess.file_exists(level_run_path):
		return {}
	var cfg := ConfigFile.new()
	if cfg.load(level_run_path) != OK:
		return {}
	var value = cfg.get_value("level_run", "state", {})
	if not _level_run_state_valid(value):
		return {}
	return (value as Dictionary).duplicate(true)

func _persist_level_run() -> void:
	if _no_persist or not level_mode or current_level < 0:
		return
	if game_over or level_ending or level_boss_intro_active:
		return
	if hand.is_empty() or colors.size() != 64:
		return
	var state := {
		"version": 1,
		"level": current_level,
		"board": board,
		"colors": colors.duplicate(),
		"score": score,
		"combo": combo,
		"hand": hand.duplicate(true),
		"hand_used": hand_used.duplicate(),
		"rng_state": int(dealer.rng.state),
		"lives": lives,
		"undo_left": undo_left,
		"reroll_left": reroll_left,
		"level_type": level_type,
		"level_picture_deck": level_picture_deck.duplicate(true),
		"level_picture_strict": level_picture_strict,
		"level_picture_fill": level_picture_fill,
		"level_picture_wrong_mask": level_picture_wrong_mask,
		"level_gems": level_gems.duplicate(),
		"level_targets": level_targets.duplicate(),
		"level_collected": level_collected.duplicate(),
		"level_moves": level_moves,
		"level_moves_max": level_moves_max,
		"level_boss_hp": level_boss_hp,
		"level_boss_max_hp": level_boss_max_hp,
		"level_boss_color": level_boss_color,
		"level_boss_throw": level_boss_throw,
		"level_boss_stun": level_boss_stun,
		"level_boss_active": level_boss_active,
		"level_boss_intro_after": level_boss_intro_after,
		"level_boss_intro_moves": level_boss_intro_moves,
		"boss_cells": boss_cells,
		"undo_history": undo_history.duplicate(true),
	}
	var cfg := ConfigFile.new()
	cfg.set_value("level_run", "state", state)
	if cfg.save(level_run_path) == OK:
		_has_saved_level = true
		_saved_level_index = current_level

func _clear_saved_level() -> void:
	_has_saved_level = false
	_saved_level_index = -1
	if _no_persist:
		return
	if FileAccess.file_exists(level_run_path):
		var dir := DirAccess.open("user://")
		if dir != null:
			dir.remove(level_run_path.get_file())

func _local_cloud_run_state():
	var cfg = _read_run_cfg()
	if cfg == null:
		return null
	var state := _normalize_remote_run_state(_run_state_from_cfg(cfg))
	if state.is_empty():
		return null
	return state

func _encode_cloud_run_state(state: Dictionary) -> Dictionary:
	var out: Dictionary = state.duplicate(true)
	out["board"] = str(int(out.get("board", 0)))
	out["rng_state"] = str(int(out.get("rng_state", 0)))
	var history_value = out.get("undo_history", [])
	if history_value is Array:
		for item in history_value:
			if item is Dictionary:
				item["board"] = str(int(item.get("board", 0)))
				item["rng_state"] = str(int(item.get("rng_state", 0)))
	return out

func _local_cloud_run_matches(remote_run) -> bool:
	var local_run = _local_cloud_run_state()
	var normalized_remote = null
	if remote_run != null:
		normalized_remote = _normalize_remote_run_state(remote_run)
		if normalized_remote.is_empty():
			return false
	return local_run == normalized_remote

func _load_cloud_meta() -> void:
	var cfg := ConfigFile.new()
	var loaded := cfg.load(cloud_meta_path) == OK
	if loaded:
		cloud_run_saved_at = maxf(0.0, float(cfg.get_value("cloud", "saved_at", 0.0)))
		cloud_run_dirty = bool(cfg.get_value("cloud", "dirty", false))
	if _has_saved_run and cloud_run_saved_at <= 0.0:
		cloud_run_saved_at = maxf(0.0, float(FileAccess.get_modified_time(run_path)))
		cloud_run_dirty = true
	if _has_saved_run:
		var run_cfg = _read_run_cfg()
		if run_cfg != null:
			var file_saved_at := float(run_cfg.get_value("run", "saved_at", 0.0))
			if file_saved_at > cloud_run_saved_at + 0.0005:
				cloud_run_saved_at = file_saved_at
				cloud_run_dirty = true
	if not loaded and _has_saved_run:
		_save_cloud_meta()

func _save_cloud_meta() -> void:
	if _no_persist:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("cloud", "saved_at", cloud_run_saved_at)
	cfg.set_value("cloud", "dirty", cloud_run_dirty)
	cfg.save(cloud_meta_path)

func _next_run_saved_at() -> float:
	return maxf(Time.get_unix_time_from_system(), cloud_run_saved_at + 0.001)

func _mark_run_dirty(saved_at := -1.0) -> void:
	if _no_persist:
		return
	if saved_at < 0.0:
		saved_at = _next_run_saved_at()
	cloud_run_saved_at = maxf(saved_at, cloud_run_saved_at)
	cloud_run_dirty = true
	_auto_sync_debounce = AUTO_SYNC_DEBOUNCE
	_auto_sync_dirty_age = 0.0
	auth_sync_failed = false
	_save_cloud_meta()

func _load_saved_run_info() -> void:
	if _no_persist:
		_has_saved_run = false
		_has_saved_level = false
		_saved_level_index = -1
		return
	_has_saved_run = _read_run_cfg() != null
	var level_state := _read_level_run_state()
	_has_saved_level = not level_state.is_empty()
	_saved_level_index = int(level_state.get("level", -1)) if _has_saved_level else -1

func _shape_index_for(piece: Dictionary) -> int:
	for i in dealer.shapes.size():
		var shape: Dictionary = dealer.shapes[i]
		if int(shape.rel) == int(piece.rel) and int(shape.w) == int(piece.w) and int(shape.h) == int(piece.h):
			return i
	return -1

func _serialize_piece_ids(pieces: Array) -> Array:
	var ids: Array = []
	for piece in pieces:
		var shape_index := _shape_index_for(piece)
		if shape_index < 0:
			return []
		ids.append(shape_index)
	return ids

func _serialize_undo_history() -> Array:
	var out: Array = []
	for snap in undo_history:
		var hand_ids := _serialize_piece_ids(snap.hand)
		if hand_ids.is_empty() and not snap.hand.is_empty():
			continue
		out.append({
			"board": int(snap.board),
			"colors": snap.colors.duplicate(),
			"score": int(snap.score),
			"combo": int(snap.combo),
			"hand_ids": hand_ids,
			"hand_used": snap.hand_used.duplicate(),
			"wave_t": float(snap.wave_t),
			"rng_state": int(snap.rng_state),
		})
	return out

func _save_saved_run(mark_dirty := true) -> void:
	if _no_persist or not _free_run_active or level_mode or game_over:
		return
	if board == 0 and score == 0:
		return
	var hand_ids := _serialize_piece_ids(hand)
	if hand_ids.is_empty():
		return
	var pending_score := 0
	for flyer in score_flyers:
		pending_score += int(flyer.value)
	var saved_at := _next_run_saved_at() if mark_dirty else cloud_run_saved_at
	var state := {
		"version": 1,
		"saved_at": saved_at,
		"board": board,
		"colors": colors.duplicate(),
		"score": score,
		"pending_score": pending_score,
		"combo": combo,
		"lives": lives,
		"undo_left": undo_left,
		"reroll_left": reroll_left,
		"hand_ids": hand_ids,
		"hand_used": hand_used.duplicate(),
		"rng_state": int(dealer.rng.state),
		"undo_history": _serialize_undo_history(),
	}
	if _write_run_state_cfg(state):
		_has_saved_run = true
		if mark_dirty:
			_mark_run_dirty(saved_at)

func _clear_saved_run(mark_dirty := true, force_dirty := false) -> void:
	var existed := _has_saved_run or FileAccess.file_exists(run_path)
	_has_saved_run = false
	if _no_persist:
		return
	_delete_run_file()
	if mark_dirty and (existed or force_dirty):
		_mark_run_dirty()

func _persist_free_run(mark_cloud := true) -> void:
	if _no_persist:
		return
	if not _free_run_active or level_mode:
		return
	if game_over:
		_clear_saved_run()
		return
	if board == 0 and score == 0:
		_clear_saved_run()
		return
	_save_saved_run(mark_cloud)
	_levels_structure_dirty = false

func _init_music_tracks() -> void:
	MUSIC_TRACKS.clear()
	for d in MUSIC_DEFS:
		if not ResourceLoader.exists(d.path):
			continue
		var st = load(d.path)
		if st == null:
			continue
		_configure_music_loop(st)
		MUSIC_TRACKS.append({
			"id": d.id,
			"name": d.name,
			"name_ru": d.name_ru,
			"stream": st,
		})
	var custom := _load_custom_music_from_disk()
	if not custom.is_empty():
		MUSIC_TRACKS.append(custom)
	music_track_index = 0
	if _saved_music_id != "":
		for i in MUSIC_TRACKS.size():
			if str(MUSIC_TRACKS[i].id) == _saved_music_id:
				music_track_index = i
				break

func _configure_music_loop(stream) -> void:
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	elif stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamMP3:
		stream.loop = true

func _load_audio_from_bytes(bytes: PackedByteArray, hint_ext := "") -> Dictionary:
	if bytes.is_empty():
		return {}
	var ext := hint_ext.to_lower().trim_prefix(".")
	var tries: Array = []
	if ext == "ogg" or ext == "oga":
		tries = ["ogg", "mp3", "wav"]
	elif ext == "mp3":
		tries = ["mp3", "ogg", "wav"]
	elif ext == "wav":
		tries = ["wav", "ogg", "mp3"]
	else:
		tries = ["ogg", "mp3", "wav"]
	for kind in tries:
		var st = null
		if kind == "ogg":
			st = AudioStreamOggVorbis.load_from_buffer(bytes)
		elif kind == "mp3":
			st = AudioStreamMP3.load_from_buffer(bytes)
		else:
			st = AudioStreamWAV.load_from_buffer(bytes)
		if st != null and st.get_length() > 0.05:
			_configure_music_loop(st)
			return {"stream": st, "ext": kind}
	return {}

func _load_custom_music_from_disk() -> Dictionary:
	for ext in CUSTOM_MUSIC_EXTS:
		var path := "%s.%s" % [CUSTOM_MUSIC_BASE, ext]
		if not FileAccess.file_exists(path):
			continue
		var bytes := FileAccess.get_file_as_bytes(path)
		var loaded := _load_audio_from_bytes(bytes, ext)
		if not loaded.is_empty():
			return {
				"id": "custom",
				"name": "My music",
				"name_ru": "Своя музыка",
				"stream": loaded.stream,
			}
	return {}

func _current_music_id() -> String:
	if MUSIC_TRACKS.is_empty() or music_track_index < 0 or music_track_index >= MUSIC_TRACKS.size():
		return ""
	return str(MUSIC_TRACKS[music_track_index].id)

func _current_music_name() -> String:
	if MUSIC_TRACKS.is_empty() or music_track_index < 0 or music_track_index >= MUSIC_TRACKS.size():
		return "—"
	var track: Dictionary = MUSIC_TRACKS[music_track_index]
	if _lang == "ru":
		return str(track.get("name_ru", track.name))
	return str(track.get("name", "—"))

func _set_music_track(index: int, save := true) -> void:
	if MUSIC_TRACKS.is_empty():
		return
	var n := MUSIC_TRACKS.size()
	music_track_index = ((index % n) + n) % n
	if music_player:
		music_player.stream = MUSIC_TRACKS[music_track_index].stream
		_apply_audio()
	if save:
		_save_progress()
	queue_redraw()

func _cycle_music_track(dir: int) -> void:
	if MUSIC_TRACKS.is_empty():
		return
	_set_music_track(music_track_index + dir)
	_sfx("pick")

func _setup_audio() -> void:
	for n in ["pick", "place", "clear", "combo", "gameover", "revive", "boss_enter", "boss_slam", "boss_throw", "boss_hit", "cannon_fire"]:
		var path := "res://assets/sounds/%s.%s" % [n, "ogg" if n == "place" else "wav"]
		if n == "place" and not ResourceLoader.exists(path):
			path = "res://assets/sounds/place.wav"
		if ResourceLoader.exists(path):
			var p := AudioStreamPlayer.new()
			p.stream = load(path)
			add_child(p)
			sfx_players[n] = p
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	if not MUSIC_TRACKS.is_empty():
		music_player.stream = MUSIC_TRACKS[music_track_index].stream
	boss_music_player = AudioStreamPlayer.new()
	add_child(boss_music_player)
	if ResourceLoader.exists(BOSS_MUSIC_PATH):
		var loaded_boss = load(BOSS_MUSIC_PATH)
		if loaded_boss != null:
			_configure_music_loop(loaded_boss)
			boss_music_stream = loaded_boss
			boss_music_player.stream = loaded_boss
	voice_player = AudioStreamPlayer.new()
	add_child(voice_player)
	for lg in ["en", "ru"]:
		for key in ["good", "great", "excellent", "unbelievable", "monster"]:
			var vpath := "res://assets/voices/%s_%s.ogg" % [lg, key]
			if ResourceLoader.exists(vpath):
				voice_streams["%s_%s" % [lg, key]] = load(vpath)

func _apply_audio() -> void:
	for key in sfx_players:
		var p: AudioStreamPlayer = sfx_players[key]
		p.volume_db = linear_to_db(maxf(sfx_volume, 0.0001))
	if music_player:
		if boss_music_on and boss_music_stream != null:
			if music_player.playing:
				music_player.stream_paused = true
		elif music_volume <= 0.001 or music_player.stream == null:
			music_player.stop()
			music_player.stream_paused = false
		else:
			music_player.volume_db = linear_to_db(maxf(music_volume * 0.5, 0.0001))
			if music_player.stream_paused:
				music_player.stream_paused = false
			if not music_player.playing:
				music_player.play()
	if boss_music_player:
		if boss_music_on and boss_music_stream != null and music_volume > 0.001:
			boss_music_player.volume_db = linear_to_db(maxf(music_volume * 0.5, 0.0001))
			if not boss_music_player.playing:
				boss_music_player.play()
		elif boss_music_player.playing:
			boss_music_player.stop()
	if voice_player:
		voice_player.volume_db = linear_to_db(maxf(sfx_volume, 0.0001))
		if sfx_volume <= 0.001 or not voice_enabled:
			voice_player.stop()

func _update_boss_music() -> void:
	var want := boss_music_stream != null and screen == Screen.GAME and level_mode and level_type == "boss" and level_boss_hp > 0 and (level_boss_active or level_boss_intro_active) and not game_over and not level_ending
	if want == boss_music_on:
		return
	boss_music_on = want
	_apply_audio()

func _sfx(name: String) -> void:
	if sfx_volume <= 0.001:
		return
	if sfx_players.has(name):
		sfx_players[name].play()

func _say(key: String) -> void:
	if voice_player == null or sfx_volume <= 0.001 or not voice_enabled:
		return
	var vid := "%s_%s" % [_lang, key]
	if voice_streams.has(vid):
		voice_player.stream = voice_streams[vid]
		voice_player.play()

func _vibrate(ms: int) -> void:
	if vibration and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)


func _init_decor() -> void:
	decor.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261224
	var count := 14 + int(maxf(0.0, W - 720.0) / 100.0)
	for i in count:
		decor.append({
			"x": rng.randf_range(-40.0, W + 40.0),
			"y": rng.randf_range(20.0, H - 20.0),
			"size": rng.randf_range(48.0, 124.0),
			"ci": rng.randi_range(0, COLOR_COUNT - 1),
			"alpha": rng.randf_range(0.07, 0.18),
			"speed": rng.randf_range(0.25, 0.7),
			"phase": rng.randf_range(0.0, TAU),
			"bob": rng.randf_range(8.0, 28.0),
			"rot": rng.randf_range(-0.5, 0.5),
			"spin": rng.randf_range(-0.08, 0.08),
		})


func _init_menu_snow() -> void:
	menu_snow.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261226
	var layers := [
		{"count": 18, "size_min": 1.5, "size_max": 3.8, "alpha_min": 0.22, "alpha_max": 0.40, "speed_min": 12.0, "speed_max": 26.0, "sway_min": 6.0, "sway_max": 16.0, "detail": 0, "spin_min": 0.0, "spin_max": 0.5},
		{"count": 16, "size_min": 5.0, "size_max": 10.0, "alpha_min": 0.46, "alpha_max": 0.72, "speed_min": 24.0, "speed_max": 42.0, "sway_min": 10.0, "sway_max": 26.0, "detail": 1, "spin_min": -0.7, "spin_max": 0.7},
		{"count": 8, "size_min": 12.0, "size_max": 22.0, "alpha_min": 0.64, "alpha_max": 0.90, "speed_min": 42.0, "speed_max": 64.0, "sway_min": 18.0, "sway_max": 38.0, "detail": 2, "spin_min": -0.5, "spin_max": 0.5},
	]
	for layer in layers:
		for i in int(layer["count"]):
			var size := rng.randf_range(float(layer["size_min"]), float(layer["size_max"]))
			menu_snow.append({
				"x": rng.randf_range(-24.0, W + 24.0),
				"y": rng.randf_range(-20.0, H),
				"size": size,
				"alpha": rng.randf_range(float(layer["alpha_min"]), float(layer["alpha_max"])),
				"speed": rng.randf_range(float(layer["speed_min"]), float(layer["speed_max"])),
				"sway": rng.randf_range(float(layer["sway_min"]), float(layer["sway_max"])),
				"phase": rng.randf_range(0.0, TAU),
				"sway_speed": rng.randf_range(0.35, 0.95),
				"rot": rng.randf_range(0.0, TAU),
				"spin": rng.randf_range(float(layer["spin_min"]), float(layer["spin_max"])),
				"detail": int(layer["detail"]),
			})


func _tick_menu_snow(delta: float) -> void:
	var bottom := maxf(H, _visible_stage_rect.end.y) + 48.0
	for f in menu_snow:
		var y := float(f["y"]) + float(f["speed"]) * delta
		if y > bottom:
			y = -float(f["size"]) * 2.0 - 8.0
		f["y"] = y
		f["rot"] = float(f["rot"]) + float(f["spin"]) * delta


func _start_run(level_index: int = -1, cloud_reset := true, persist_level := true) -> void:
	board = 0
	colors = []
	colors.resize(64)
	colors.fill(-1)
	score = 0
	display_score = 0.0
	combo = 0
	lives = MAX_LIVES
	undo_left = MAX_UNDOS
	undo_history.clear()
	reroll_left = MAX_REROLLS
	reroll_phase = ""
	reroll_t = 0.0
	reroll_old_hand.clear()
	reroll_old_used.clear()
	game_over = false
	overlay_mode = ""
	overlay_t = 0.0
	report_return_mode = "final"
	move_log.clear()
	picture_mistake_info = {}
	loss_report = {}
	drag_index = -1
	dragging_slider = -1
	chips.clear()
	sparks.clear()
	clear_anims.clear()
	cell_pop.clear()
	heart_break.clear()
	callout = {}
	if voice_player:
		voice_player.stop()
	wave_t = 0.0
	fever_t = 0.0
	fever_spawn_t = 0.0
	fever_pieces.clear()
	monster_event_active = false
	monster_event_t = 0.0
	monster_event_hit_done = false
	monster_event_flyers.clear()
	monster_event_hitter = {}
	score_flyers.clear()
	screen_shake_t = 0.0
	screen_shake_total = 0.0
	screen_shake_amp = 0.0
	score_pulse = 0.0
	shake = 0.0
	level_mode = level_index >= 0
	if level_mode:
		_free_run_active = false
	else:
		_free_run_active = true
		if cloud_reset:
			_clear_saved_run(true, true)
	_reset_level_state()
	if level_mode:
		current_level = clampi(level_index, 0, LEVEL_COUNT - 1)
		_setup_level(current_level)
	else:
		current_level = -1
		dealer = DealerClass.new(int(Time.get_ticks_usec()) & 0x7FFFFFFF)
	_new_hand()
	if level_mode and persist_level:
		_persist_level_run()

func _reset_level_state() -> void:
	level_type = ""
	level_picture_fill = 0
	level_picture_strict = false
	level_picture_deck.clear()
	level_picture_wrong_mask = 0
	level_gems.clear()
	level_gems.resize(64)
	level_gems.fill(-1)
	level_targets = [0, 0, 0, 0]
	level_collected = [0, 0, 0, 0]
	level_moves = 0
	level_moves_max = 0
	level_boss_hp = 0
	level_boss_max_hp = 0
	level_boss_color = ""
	level_boss_throw = 1
	level_boss_stun = 0
	level_boss_hit_t = 0.0
	level_boss_cast_t = 0.0
	level_boss_pain_t = 0.0
	level_boss_knock_vec = Vector2.ZERO
	level_boss_knock_t = 0.0
	level_boss_active = false
	level_boss_intro_active = false
	level_boss_intro_t = 0.0
	level_boss_intro_after = 3
	level_boss_intro_moves = 0
	level_boss_flyers.clear()
	level_boss_slam_done = false
	boss_cells = 0
	boss_bombs.clear()
	boss_projectiles.clear()
	boss_piece_throws.clear()
	boss_pending_mask = 0
	boss_impact_rings.clear()
	level_gem_pops.clear()
	level_ending = false
	level_end_win = false
	level_end_reason = ""
	level_end_delay = 0.0
	level_cannon_fire_t = 0.0
	level_cannon_fired = false
	level_cannon_impact_done = false
	cannon_life_snapshot.clear()
	level_fail_reason = ""
	line_fx.clear()
	flash_t = 0.0
	flash_dur = 0.0
	flash_rainbow = false
	rainbow_fx_t = 0.0
	rainbow_fx_dur = 0.0
	rainbow_fx_spawn_t = 0.0

func _setup_level(index: int) -> void:
	if index < 0 or index >= LevelsData.LEVELS.size():
		return
	var def: Dictionary = LevelsData.LEVELS[index]
	level_type = str(def.get("type", "gems"))
	var rows: Array = def.get("board", [])
	for y in 8:
		if y >= rows.size():
			break
		var row := str(rows[y])
		for x in 8:
			if x >= row.length():
				break
			var ch := row.substr(x, 1)
			if ch == "." or ch == "":
				continue
			var ci: int = y * 8 + x
			board |= 1 << ci
			if level_type == "picture":
				colors[ci] = clampi(int(ch), 0, PICTURE_COLOR_COUNT - 1)
			else:
				colors[ci] = int(ch) % COLOR_COUNT
	var gem_rows: Array = def.get("gems", [])
	for y in 8:
		if y >= gem_rows.size():
			break
		var grow := str(gem_rows[y])
		for x in 8:
			if x >= grow.length():
				break
			var gch := grow.substr(x, 1)
			if not GEM_CHARS.has(gch):
				continue
			var ci: int = y * 8 + x
			if board & (1 << ci):
				level_gems[ci] = int(GEM_CHARS[gch])
	var raw_targets: Array = def.get("targets", [0, 0, 0, 0])
	for g in GEM_COUNT:
		level_targets[g] = int(raw_targets[g]) if g < raw_targets.size() else 0
	level_collected = [0, 0, 0, 0]
	level_moves = int(def.get("moves", 0))
	level_moves_max = level_moves
	level_picture_fill = clampi(int(def.get("fill", 0)), 0, PICTURE_COLOR_COUNT - 1)
	if level_type == "boss":
		var boss: Dictionary = def.get("boss", {})
		level_boss_hp = int(boss.get("hp", 0))
		level_boss_max_hp = level_boss_hp
		level_boss_color = str(boss.get("color", "blue"))
		level_boss_throw = maxi(1, int(boss.get("throw", 1)))
		level_boss_stun = 0
		level_boss_intro_after = maxi(1, int(def.get("intro_after", 3)))
	var seed_value := int(def.get("seed", 1000 + index))
	if level_seed_override != 0:
		seed_value = level_seed_override
	dealer = DealerClass.new(seed_value)
	if level_type == "picture":
		var raw_deck: Array = def.get("deck", [])
		for entry in raw_deck:
			if not (entry is Array) or entry.size() < 3:
				continue
			var shape_index := int(entry[0])
			if shape_index < 0 or shape_index >= dealer.shapes.size():
				continue
			level_picture_deck.append({
				"shape": shape_index,
				"anchor": Vector2i(int(entry[1]), int(entry[2])),
			})
		level_picture_strict = not level_picture_deck.is_empty()

func _deal_free_hand() -> Array:
	if dealer_mode == "old":
		return dealer.generate_wave(board)
	return dealer.generate_wave_adaptive(board, score)

func _new_hand() -> void:
	if level_mode and level_type == "picture" and level_picture_strict:
		hand.clear()
		hand_used = []
		for entry in level_picture_deck:
			var shape_index := int(entry.shape)
			var queued: Dictionary = dealer.shapes[shape_index].duplicate()
			queued.ci = level_picture_fill
			queued.deck_shape = shape_index
			hand.append(queued)
			hand_used.append(false)
		wave_t = 0.0
		return
	if level_mode and level_type == "picture":
		hand = dealer.generate_wave_no_clear(board)
		for i in hand.size():
			hand[i] = hand[i].duplicate()
			hand[i].ci = level_picture_fill
	elif not level_mode:
		hand = _deal_free_hand()
	else:
		hand = dealer.generate_wave(board)
	hand_used = [false, false, false]
	wave_t = 0.0

func _demo_board() -> void:
	score = 37523
	display_score = 37523.0
	best = 51342
	var pattern := [
		"........",
		".XX..X..",
		"XXX.XXX.",
		"XXXXX.XX",
		"XX.XXXX.",
		".XXXXX..",
		"..XX.X..",
		"........",
	]
	for y in 8:
		var row: String = pattern[y]
		for x in 8:
			if row.substr(x, 1) == "X":
				var ci: int = y * 8 + x
				board |= 1 << ci
				colors[ci] = (x + y * 2) % COLOR_COUNT
	hand = _deal_free_hand()
	hand_used = [false, false, false]
	wave_t = 1.0

func _full_lines(mask: int) -> int:
	var full := 0
	for y in 8:
		var row: int = 0xFF << (y * 8)
		if (mask & row) == row:
			full |= row
	for x in 8:
		var col: int = DealerClass.COL0 << x
		if (mask & col) == col:
			full |= col
	return full

func _board_is_full() -> bool:
	for i in 64:
		if not (board & (1 << i)):
			return false
	return true

func _mask_is_full(mask: int) -> bool:
	for i in 64:
		if not (mask & (1 << i)):
			return false
	return true

func _empty_cell_count() -> int:
	var n := 0
	for i in 64:
		if not (board & (1 << i)):
			n += 1
	return n

func _placement_mask(piece: Dictionary, anchor: Vector2i) -> int:
	var m := 0
	for c in piece.cells:
		m |= 1 << ((anchor.y + c.y) * 8 + anchor.x + c.x)
	return m

func _can_place(piece: Dictionary, anchor: Vector2i) -> bool:
	if anchor.x < 0 or anchor.y < 0 or anchor.x + piece.w > 8 or anchor.y + piece.h > 8:
		return false
	return (board & _placement_mask(piece, anchor)) == 0

func _any_piece_fits() -> bool:
	for i in hand.size():
		if not hand_used[i] and dealer.can_place(hand[i], board):
			return true
	return false

func _all_hand_used() -> bool:
	if hand_used.is_empty():
		return false
	for used in hand_used:
		if not used:
			return false
	return true

func _add_score(n: int) -> void:
	score += n
	score_pulse = 1.0
	if not level_mode and score > best:
		best = score

func _log_move(idx: int, anchor: Vector2i, piece: Dictionary, mask: int) -> void:
	move_log.append({
		"board": board,
		"colors": colors.duplicate(),
		"hand": hand.duplicate(true),
		"hand_used": hand_used.duplicate(),
		"idx": idx,
		"anchor": anchor,
		"mask": mask,
		"piece": piece.duplicate(true),
		"rng_state": dealer.rng.state,
		"level_mode": level_mode,
		"level_type": level_type,
		"current_level": current_level,
		"level_moves": level_moves,
		"level_moves_max": level_moves_max,
		"level_gems": level_gems.duplicate(),
		"level_targets": level_targets.duplicate(),
		"level_collected": level_collected.duplicate(),
		"level_boss_active": level_boss_active,
		"level_boss_hp": level_boss_hp,
		"level_boss_stun": level_boss_stun,
		"level_boss_throw": level_boss_throw,
	})
	while move_log.size() > MOVE_LOG_LIMIT:
		move_log.pop_front()

func _place_piece(idx: int, anchor: Vector2i) -> void:
	_push_undo_snapshot()
	var piece: Dictionary = hand[idx]
	if not _can_place(piece, anchor):
		return
	var mask := _placement_mask(piece, anchor)
	var deck_index := -1
	if level_mode and level_type == "picture" and level_picture_strict:
		var piece_shape := int(piece.get("deck_shape", -1))
		for deck_i in level_picture_deck.size():
			if int(level_picture_deck[deck_i].shape) == piece_shape:
				deck_index = deck_i
				break
		if deck_index < 0:
			_picture_mistake(piece, anchor, idx)
			return
		var remaining_shapes := _picture_shapes_without(piece_shape)
		if not _picture_remaining_solvable(board | mask, remaining_shapes):
			_picture_mistake(piece, anchor, idx)
			return
	_log_move(idx, anchor, piece, mask)
	for c in piece.cells:
		var ci: int = (anchor.y + c.y) * 8 + anchor.x + c.x
		colors[ci] = int(piece.ci)
		cell_pop[ci] = 0.0
	board |= mask
	hand_used[idx] = true
	if level_mode and level_type == "picture" and level_picture_strict:
		level_picture_deck.remove_at(deck_index)
	_add_score(int(piece.count))
	_sfx("place")
	_vibrate(6)
	var full := 0 if (level_mode and level_type == "picture") else _full_lines(board)
	var lines := 0
	var cleared: Array = []
	if full != 0:
		var cis: Array = []
		for i in 64:
			if full & (1 << i):
				cleared.append(i)
				cis.append(colors[i])
		lines = _count_lines(full)
		if level_mode:
			_level_collect_gems(cleared)
		_burst(cleared, cis)
		board &= ~full
		if level_mode:
			boss_cells &= ~full
			if boss_pending_mask != 0:
				boss_pending_mask &= ~full
				for i in range(boss_piece_throws.size() - 1, -1, -1):
					var boss_throw: Dictionary = boss_piece_throws[i]
					var kept_mask := int(boss_throw.mask) & ~full
					if kept_mask == 0:
						boss_piece_throws.remove_at(i)
						continue
					boss_throw.mask = kept_mask
					var kept_cells: Array = []
					for boss_ci in boss_throw.cells:
						if (full & (1 << int(boss_ci))) == 0:
							kept_cells.append(boss_ci)
					boss_throw.cells = kept_cells
		for i in cleared:
			colors[i] = -1
			if level_mode:
				level_gems[i] = -1
		combo += 1
		var gained := lines * 10 * combo
		var board_cleared := board == 0
		if level_mode:
			_add_score(gained)
		else:
			_queue_score_flyers(full, gained, lines)
		_show_callout(lines, board_cleared)
		if not level_mode:
			if board_cleared:
				_start_fever()
			elif lines >= 6:
				_start_monster_event()
		clear_anims.append({"cells": cleared, "cis": cis, "t": 0.0, "dur": 0.44})
		shake = maxf(shake, minf(10.0, 2.5 + float(lines) * 1.5))
		_start_screen_shake(minf(4.5 + float(lines) * 1.25, 15.0), 0.24 + float(lines) * 0.03)
		_spawn_line_fx(full)
		flash_t = 0.20 + float(lines) * 0.025
		flash_dur = flash_t
		flash_col = Color(1.0, 0.94, 0.72)
		flash_rainbow = false
		_sfx("clear")
		if combo >= 2:
			_sfx("combo")
		_vibrate(12 + lines * 6)
	else:
		combo = 0
	if level_mode:
		if level_type == "cannon":
			level_moves -= 1
			if lines > 0:
				level_moves += lines * 2
		if level_type == "boss" and lines > 0:
			_level_damage_boss(lines, full)
		if _level_objective_complete():
			_level_begin_end(true, "win", 0.8 if level_type == "boss" else 0.35)
		elif level_type == "cannon" and level_moves <= 0:
			_level_cannon_fail()
		if level_ending or game_over:
			return
	if level_mode and level_type == "picture":
		if level_picture_strict:
			_new_hand()
			_persist_level_run()
			return
		if _all_hand_used():
			_new_hand()
		for attempt in 12:
			if _any_piece_fits():
				break
			_new_hand()
		_persist_level_run()
		return
	if _all_hand_used():
		_new_hand()
	if level_mode:
		if level_type == "boss" and not level_boss_active and not level_boss_intro_active and not level_ending and not game_over:
			level_boss_intro_moves += 1
			if level_boss_intro_moves >= level_boss_intro_after:
				_persist_level_run()
				_start_boss_intro()
				return
		_level_enemy_turn(lines)
		if level_ending or game_over:
			return
		if not _any_piece_fits():
			if level_type == "cannon":
				_level_cannon_fail()
			else:
				_level_begin_end(false, "no_moves", 0.05)
	elif not _any_piece_fits():
		_game_over()
	if level_mode:
		_persist_level_run()
	else:
		_persist_free_run()

func _level_collect_gems(cells: Array) -> void:
	for ci in cells:
		var g: int = int(level_gems[ci])
		if g < 0:
			continue
		if g < GEM_COUNT and int(level_targets[g]) > 0:
			level_collected[g] = mini(int(level_collected[g]) + 1, int(level_targets[g]))
		level_gems[ci] = -1
		var pos := BOARD_ORIGIN + Vector2(ci % 8 + 0.5, ci / 8 + 0.5) * BOARD_CELL
		level_gem_pops.append({"gem": g, "p": pos, "t": 0.0})

func _level_damage_boss(lines: int, full: int) -> void:
	if not level_boss_active or level_boss_hp <= 0:
		return
	level_boss_hp = maxi(0, level_boss_hp - lines)
	level_boss_stun = maxi(level_boss_stun, lines)
	var centers: Array = []
	for y in 8:
		var row: int = 0xFF << (y * 8)
		if (full & row) == row:
			centers.append(BOARD_ORIGIN + Vector2(3.5, y + 0.5) * BOARD_CELL)
	for x in 8:
		var col: int = DealerClass.COL0 << x
		if (full & col) == col:
			centers.append(BOARD_ORIGIN + Vector2(x + 0.5, 3.5) * BOARD_CELL)
	var order := 0
	for ci in centers:
		boss_bombs.append({
			"start": ci,
			"t": 0.0,
			"dur": 0.52,
			"delay": float(order) * 0.07,
			"lines": lines,
			"impacted": false,
			"explode_t": 0.0,
			"order": order,
			"rot": randf_range(-0.35, 0.35),
			"spin": randf_range(-7.0, 7.0),
		})
		for k in 4:
			var ang := randf() * TAU
			sparks.append({
				"p": ci + Vector2(randf_range(-18.0, 18.0), randf_range(-18.0, 18.0)),
				"v": Vector2(cos(ang), sin(ang)) * randf_range(70.0, 200.0) + Vector2(0, -120.0),
				"c": Color(1.0, 0.82, 0.42),
				"life": randf_range(0.25, 0.45),
				"max": 0.45,
				"size": randf_range(7.0, 13.0),
			})
		order += 1

func _boss_bomb_impact(b: Dictionary) -> void:
	var center := _level_boss_center()
	var dir: Vector2 = center - Vector2(b.start)
	if dir.length() < 1.0:
		dir = Vector2.UP
	dir = dir.normalized()
	# Knock the boss away from the blast, alternating the lateral flinch so
	# repeated bombs visibly toss it from side to side.
	var side := 1.0 if (int(b.get("order", 0)) % 2) == 0 else -1.0
	dir = (dir + Vector2(side * 0.55, 0.0)).normalized()
	var amp := 38.0 + 7.0 * clampf(float(b.get("lines", 1)), 1.0, 4.0)
	level_boss_knock_vec = dir * amp
	level_boss_knock_t = 0.70
	level_boss_knock_total = 0.70
	level_boss_pain_t = 0.75
	level_boss_hit_t = 0.50
	_sfx("boss_hit")
	_vibrate(40)
	shake = maxf(shake, 6.5)
	_start_screen_shake(7.5, 0.30)
	boss_impact_rings.append({"pos": center, "t": 0.0, "dur": 0.34, "col": _boss_color_for(level_boss_color, randi() % 64)})
	var ring_col := _boss_color_for(level_boss_color, randi() % 64)
	for k in 14:
		var ang := randf() * TAU
		var spd := randf_range(140.0, 460.0)
		sparks.append({
			"p": center + Vector2(randf_range(-46.0, 46.0), randf_range(-36.0, 36.0)),
			"v": Vector2(cos(ang), sin(ang)) * spd + Vector2(0, -90.0),
			"c": ring_col.lightened(randf_range(0.05, 0.45)),
			"life": randf_range(0.35, 0.65),
			"max": 0.65,
			"size": randf_range(8.0, 18.0),
		})

func _boss_pick_cell() -> int:
	var best := -1
	var best_score := 1000000
	for ci in 64:
		if board & (1 << ci):
			continue
		var cand := board | (1 << ci)
		if _full_lines(cand) != 0:
			continue
		var score := 0
		for i in 3:
			if i < hand.size() and not hand_used[i]:
				score += dealer.placements(hand[i], cand).size()
		if score < best_score:
			best_score = score
			best = ci
	return best

func _boss_throw_blocks(count: int) -> int:
	var placed := 0
	for k in count:
		if _boss_throw_piece(k):
			placed += 1
			continue
		var ci := _boss_pick_cell()
		if ci < 0:
			break
		board |= 1 << ci
		colors[ci] = 0
		boss_cells |= 1 << ci
		cell_pop[ci] = 0.0
		boss_projectiles.append({
			"start": _level_boss_center(),
			"target": BOARD_ORIGIN + Vector2(ci % 8 + 0.5, ci / 8 + 0.5) * BOARD_CELL,
			"t": 0.0,
			"dur": 0.24,
			"piece": {"cells": [Vector2i.ZERO], "w": 1, "h": 1, "ci": 0, "count": 1},
			"delay": float(k) * 0.24,
		})
		placed += 1
	if placed > 0:
		level_boss_cast_t = 0.45
		_sfx("boss_throw")
	return placed

func _boss_throw_piece(ordinal: int) -> bool:
	var best := {}
	var best_score := 1000000000
	for i in hand.size():
		if i < hand_used.size() and bool(hand_used[i]):
			continue
		var piece: Dictionary = hand[i]
		for mask_value in dealer.placements(piece, board):
			var mask := int(mask_value)
			var merged: int = board | mask
			if _full_lines(merged) != 0:
				continue
			var score := 0
			for j in hand.size():
				if j == i or (j < hand_used.size() and bool(hand_used[j])):
					continue
				score += dealer.placements(hand[j], merged).size()
			if score < best_score:
				best_score = score
				best = {"idx": i, "mask": mask, "piece": piece}
	if best.is_empty():
		return false
	var idx := int(best.idx)
	var piece: Dictionary = best.piece
	var mask := int(best.mask)
	var anchor := _anchor_from_mask(piece, mask)
	if anchor.x < 0:
		return false
	var start := _hand_slot_pos(idx)
	var start_cell := _tray_cell_for_hand(hand)
	hand_used[idx] = true
	board |= mask
	boss_cells |= mask
	boss_pending_mask |= mask
	var cells: Array = []
	for c in piece.cells:
		var ci: int = (anchor.y + int(c.y)) * 8 + anchor.x + int(c.x)
		colors[ci] = 0
		boss_cells |= 1 << ci
		cells.append(ci)
	var target := BOARD_ORIGIN + Vector2(float(anchor.x) + float(piece.w) * 0.5, float(anchor.y) + float(piece.h) * 0.5) * BOARD_CELL
	boss_piece_throws.append({
		"piece": piece,
		"cells": cells,
		"mask": mask,
		"start": start,
		"start_cell": start_cell,
		"target": target,
		"t": -0.56 * float(ordinal),
		"grab": 0.28,
		"hold": 0.10,
		"throw": 0.38,
	})
	if _all_hand_used():
		_new_hand()
	elif not _any_piece_fits():
		# The boss stole the only piece that still fit: deal a fresh hand so a
		# single boss throw can never end the level by itself.
		_new_hand()
	return true

func _level_enemy_turn(lines: int) -> void:
	if level_ending or game_over:
		return
	if level_type == "boss" and level_boss_active and level_boss_hp > 0:
		if lines == 0:
			if level_boss_stun > 0:
				level_boss_stun -= 1
			else:
				_boss_throw_blocks(level_boss_throw)

func _start_boss_intro() -> void:
	if game_over or level_boss_active or level_boss_intro_active:
		return
	level_boss_intro_active = true
	level_boss_intro_t = 0.0
	level_boss_slam_done = false
	level_boss_intro_moves = 0
	drag_index = -1
	callout = {}
	level_boss_flyers.clear()
	clear_anims.clear()
	cell_pop.clear()
	var shapes: Array = []
	for i in hand.size():
		shapes.append(hand[i])
	for k in 5:
		if dealer.shapes.is_empty():
			break
		shapes.append(dealer.shapes[randi_range(0, dealer.shapes.size() - 1)])
	for i in shapes.size():
		var shape: Dictionary = shapes[i]
		var from_tray := i < hand.size()
		var pos := Vector2(randf_range(150.0, 570.0), randf_range(330.0, 930.0))
		var angle := randf_range(0.0, TAU)
		var speed := randf_range(120.0, 360.0)
		if from_tray:
			pos = _hand_slot_pos(i)
			angle = randf_range(-PI * 0.88, -PI * 0.12)
			speed = randf_range(260.0, 560.0)
		var cell := randf_range(30.0, 44.0) if int(shape.count) <= 4 else randf_range(24.0, 36.0)
		level_boss_flyers.append({
			"piece": shape,
			"pos": pos,
			"vel": Vector2(cos(angle), sin(angle)) * speed,
			"rot": randf_range(-PI, PI),
			"spin": randf_range(-3.2, 3.2),
			"cell": cell,
		})
	for idx in 64:
		if not (board & (1 << idx)):
			continue
		var cell_center := BOARD_ORIGIN + Vector2(float(idx % 8) + 0.5, float(idx / 8) + 0.5) * BOARD_CELL
		var out := cell_center - Vector2(360.0, 515.0)
		var ang := randf_range(0.0, TAU) if out.length() < 4.0 else out.angle() + randf_range(-0.45, 0.45)
		var speed := randf_range(220.0, 520.0)
		level_boss_flyers.append({
			"piece": {"cells": [Vector2i.ZERO], "w": 1, "h": 1, "ci": int(colors[idx]), "count": 1},
			"pos": cell_center,
			"vel": Vector2(cos(ang), sin(ang)) * speed,
			"rot": randf_range(-PI, PI),
			"spin": randf_range(-3.2, 3.2),
			"cell": randf_range(54.0, 62.0),
		})
	hand_used = [true, true, true]
	_sfx("boss_enter")
	_vibrate(120)
	shake = maxf(shake, 2.5)

func _update_boss_flyers(delta: float) -> void:
	var bounds := Rect2(16.0, 60.0, W - 32.0, 1140.0)
	for f in level_boss_flyers:
		var pos: Vector2 = f.pos
		var vel: Vector2 = f.vel
		vel.y += 140.0 * delta
		pos += vel * delta
		if pos.x < bounds.position.x and vel.x < 0.0:
			vel.x = absf(vel.x)
		elif pos.x > bounds.end.x and vel.x > 0.0:
			vel.x = -absf(vel.x)
		if pos.y < bounds.position.y and vel.y < 0.0:
			vel.y = absf(vel.y)
		elif pos.y > bounds.end.y and vel.y > 0.0:
			vel.y = -absf(vel.y)
		f.pos = pos
		f.vel = vel
		f.rot = float(f.rot) + float(f.spin) * delta

func _level_objective_complete() -> bool:
	if level_type == "picture":
		return _board_is_full()
	if level_type == "boss":
		return level_boss_active and level_boss_hp <= 0
	var has_target := false
	for g in GEM_COUNT:
		if int(level_targets[g]) <= 0:
			continue
		has_target = true
		if int(level_collected[g]) < int(level_targets[g]):
			return false
	return has_target

func _level_begin_end(win: bool, reason: String, delay: float) -> void:
	if game_over or level_ending:
		return
	level_ending = true
	level_end_win = win
	level_end_reason = reason
	level_end_delay = maxf(0.0, delay)

func _level_cannon_fail() -> void:
	if game_over or level_ending:
		return
	if lives > 0:
		cannon_life_snapshot = {
			"board": board,
			"colors": colors.duplicate(),
			"level_gems": level_gems.duplicate(),
			"level_collected": level_collected.duplicate(),
			"level_moves": level_moves,
			"score": score,
			"combo": combo,
		}
	level_cannon_fire_t = 0.0
	level_cannon_fired = false
	level_cannon_impact_done = false
	_level_begin_end(false, "cannon", 1.75)
	_vibrate(20)

func _picture_mistake(piece: Dictionary, anchor: Vector2i, idx: int = -1) -> void:
	if game_over or level_ending:
		return
	level_picture_wrong_mask = _placement_mask(piece, anchor)
	picture_mistake_info = {
		"board": board,
		"colors": colors.duplicate(),
		"piece": piece.duplicate(true),
		"anchor": anchor,
		"idx": idx,
		"mask": level_picture_wrong_mask,
		"deck_shape": int(piece.get("deck_shape", -1)),
		"level_picture_deck": level_picture_deck.duplicate(true),
	}
	drag_index = -1
	_level_begin_end(false, "picture_mistake", 0.62)
	_sfx("boss_hit")
	_vibrate(45)
	_start_screen_shake(3.2, 0.22)

func _mask_bit_count(mask: int) -> int:
	var count := 0
	for i in 64:
		if mask & (1 << i):
			count += 1
	return count

func _picture_shapes_without(shape_id: int) -> Array:
	var out: Array = []
	var skipped := false
	for entry in level_picture_deck:
		if not skipped and int(entry.shape) == shape_id:
			skipped = true
			continue
		out.append(int(entry.shape))
	return out

func _picture_remaining_solvable(after_board: int, shape_ids: Array) -> bool:
	var empty := 0
	for i in 64:
		if not (after_board & (1 << i)):
			empty |= 1 << i
	var total := 0
	for shape_id in shape_ids:
		total += int(dealer.shapes[int(shape_id)].count)
	if total != _mask_bit_count(empty):
		return false
	return _picture_tile_search(empty, shape_ids, 0, {})

func _picture_tile_search(empty: int, shape_ids: Array, used: int, memo: Dictionary) -> bool:
	var full_used := (1 << shape_ids.size()) - 1
	if used == full_used:
		return empty == 0
	var key := "%d:%d" % [empty, used]
	if memo.has(key):
		return bool(memo[key])
	var best_idx := -1
	var best_masks: Array = []
	for idx in shape_ids.size():
		if used & (1 << idx):
			continue
		var piece: Dictionary = dealer.shapes[int(shape_ids[idx])]
		var masks: Array = []
		for y in range(0, 9 - int(piece.h)):
			for x in range(0, 9 - int(piece.w)):
				var mask: int = int(piece.rel) << (y * 8 + x)
				if (mask & empty) == mask:
					masks.append(mask)
		if masks.is_empty():
			memo[key] = false
			return false
		if best_idx < 0 or masks.size() < best_masks.size():
			best_idx = idx
			best_masks = masks
	for mask in best_masks:
		if _picture_tile_search(empty & ~int(mask), shape_ids, used | (1 << best_idx), memo):
			memo[key] = true
			return true
	memo[key] = false
	return false

func _cannon_impact() -> void:
	var cells: Array = []
	var cis: Array = []
	for i in 64:
		if board & (1 << i):
			cells.append(i)
			cis.append(colors[i])
	if not cells.is_empty():
		_burst(cells, cis)
	board = 0
	colors.fill(-1)
	boss_cells = 0
	level_gems.fill(-1)
	shake = 4.0
	_start_screen_shake(5.0, 0.28)
	_vibrate(70)

func _level_win() -> void:
	if game_over:
		return
	game_over = true
	level_ending = false
	level_fail_reason = ""
	undo_history.clear()
	drag_index = -1
	_clear_saved_level()
	level_progress = maxi(level_progress, current_level + 1)
	_save_progress()
	if auth_token != "":
		_sync_progress(false)
	_sfx("combo")
	_vibrate(40)
	loss_report = {}
	picture_mistake_info = {}
	overlay_mode = "level_win"
	overlay_t = 0.0
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _level_fail(reason: String) -> void:
	if game_over:
		return
	game_over = true
	level_ending = false
	level_fail_reason = reason
	undo_history.clear()
	drag_index = -1
	_sfx("gameover")
	_vibrate(45)
	loss_report = _build_loss_report(reason)
	overlay_mode = "level_life" if lives > 0 else "level_lose"
	if lives <= 0:
		_clear_saved_level()
	overlay_t = 0.0
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _level_tick(delta: float) -> void:
	if not level_mode or screen != Screen.GAME:
		return
	level_boss_hit_t = maxf(0.0, level_boss_hit_t - delta)
	level_boss_cast_t = maxf(0.0, level_boss_cast_t - delta)
	level_boss_pain_t = maxf(0.0, level_boss_pain_t - delta)
	level_boss_knock_t = maxf(0.0, level_boss_knock_t - delta)
	for i in range(boss_bombs.size() - 1, -1, -1):
		var b: Dictionary = boss_bombs[i]
		b.delay = float(b.delay) - delta
		if float(b.delay) > 0.0:
			continue
		if not bool(b.get("impacted", false)):
			b.t = float(b.t) + delta
			if float(b.t) >= float(b.dur):
				b.impacted = true
				b.explode_t = 0.0
				_boss_bomb_impact(b)
		else:
			b.explode_t = float(b.explode_t) + delta
			if float(b.explode_t) >= 0.34:
				boss_bombs.remove_at(i)
	for i in range(boss_projectiles.size() - 1, -1, -1):
		var proj: Dictionary = boss_projectiles[i]
		if float(proj.get("delay", 0.0)) > 0.0:
			proj.delay = float(proj.delay) - delta
			continue
		proj.t = float(proj.t) + delta
		if float(proj.t) >= float(proj.dur):
			boss_projectiles.remove_at(i)
	for i in range(boss_piece_throws.size() - 1, -1, -1):
		var tr: Dictionary = boss_piece_throws[i]
		tr.t = float(tr.t) + delta
		var total := float(tr.grab) + float(tr.hold) + float(tr.throw)
		if float(tr.t) < total:
			continue
		var mask := int(tr.mask)
		boss_pending_mask &= ~mask
		var col := _boss_color_for(level_boss_color, 0)
		for ci in tr.cells:
			cell_pop[int(ci)] = 0.0
			boss_cells |= 1 << int(ci)
			colors[int(ci)] = 0
		var target: Vector2 = tr.target
		for k in 10:
			var ang := randf() * TAU
			sparks.append({
				"p": target + Vector2(randf_range(-34.0, 34.0), randf_range(-34.0, 34.0)),
				"v": Vector2(cos(ang), sin(ang)) * randf_range(90.0, 320.0) + Vector2(0, -80.0),
				"c": col.lightened(randf_range(0.05, 0.4)),
				"life": randf_range(0.3, 0.55),
				"max": 0.55,
				"size": randf_range(8.0, 16.0),
			})
		boss_impact_rings.append({"pos": target, "t": 0.0, "dur": 0.3, "col": col})
		shake = maxf(shake, 7.0)
		_start_screen_shake(8.0, 0.30)
		_sfx("boss_slam")
		_vibrate(40)
		boss_piece_throws.remove_at(i)
	for i in range(boss_impact_rings.size() - 1, -1, -1):
		var ring: Dictionary = boss_impact_rings[i]
		ring.t = float(ring.t) + delta
		if float(ring.t) >= float(ring.dur):
			boss_impact_rings.remove_at(i)
	for i in range(level_gem_pops.size() - 1, -1, -1):
		var gp: Dictionary = level_gem_pops[i]
		gp.t = float(gp.t) + delta
		if float(gp.t) >= 0.62:
			level_gem_pops.remove_at(i)
	if level_boss_intro_active:
		level_boss_intro_t += delta
		_update_boss_flyers(delta)
		if not level_boss_slam_done and level_boss_intro_t >= 1.05:
			level_boss_slam_done = true
			_sfx("boss_slam")
			_vibrate(220)
			shake = maxf(shake, 5.5)
		if level_boss_intro_t >= BOSS_INTRO_DURATION:
			level_boss_intro_active = false
			level_boss_intro_t = 0.0
			level_boss_intro_moves = 0
			level_boss_flyers.clear()
			for idx in 64:
				if board & (1 << idx):
					cell_pop[idx] = 0.0
			level_boss_active = true
			_new_hand()
			if not _any_piece_fits():
				_level_begin_end(false, "no_moves", 0.05)
			if not level_ending:
				_persist_level_run()
	if level_ending and not game_over:
		if level_end_reason == "cannon":
			level_cannon_fire_t += delta
			if not level_cannon_fired and level_cannon_fire_t >= CANNON_FIRE_TIME:
				level_cannon_fired = true
				_sfx("cannon_fire")
				_vibrate(35)
			if not level_cannon_impact_done and level_cannon_fire_t >= CANNON_IMPACT_TIME:
				level_cannon_impact_done = true
				_cannon_impact()
		level_end_delay -= delta
		if level_end_delay <= 0.0:
			if level_end_win:
				_level_win()
			else:
				_level_fail(level_end_reason)

func _count_lines(full: int) -> int:
	var n := 0
	for y in 8:
		var row := 0xFF << (y * 8)
		if (full & row) == row:
			n += 1
	for x in 8:
		var col := DealerClass.COL0 << x
		if (full & col) == col:
			n += 1
	return n

func _show_callout(lines: int, board_cleared := false) -> void:
	var key := "good"
	var col := C_CREAM
	var size := 70
	var dur := 1.1
	if board_cleared:
		key = "unbelievable"
		col = Color(1.0, 0.58, 0.80)
		size = 84
		dur = 1.65
	elif lines >= 6:
		key = "monster"
		col = Color(1.0, 0.48, 0.36)
		size = 50
		dur = 1.7
	elif lines < 2:
		return
	elif lines == 2:
		key = "good"
		col = Color(0.98, 0.96, 0.82)
	elif lines == 3:
		key = "great"
		col = Color(0.76, 1.0, 0.46)
	elif lines < 6:
		key = "excellent"
		col = Color(1.0, 0.84, 0.32)
	else:
		return
	callout = {"text": _t(key), "col": col, "t": 0.0, "dur": dur, "size": size, "key": key}
	if key == "unbelievable":
		shake = maxf(shake, 10.0)
		_start_screen_shake(15.0, 1.0)
		flash_t = 0.55
		flash_dur = 0.55
		flash_col = Color(1.0, 0.95, 0.80)
		flash_rainbow = true
		rainbow_fx_dur = 1.7
		rainbow_fx_t = rainbow_fx_dur
		rainbow_fx_spawn_t = 0.0
		var center := BOARD_ORIGIN + Vector2(4.0, 4.0) * BOARD_CELL
		for k in 36:
			var ang := randf() * TAU
			var col2 := Color.from_hsv(randf(), 0.82, 1.0)
			sparks.append({
				"p": center + Vector2(randf_range(-180.0, 180.0), randf_range(-180.0, 180.0)),
				"v": Vector2(cos(ang), sin(ang)) * randf_range(140.0, 520.0) + Vector2(0, -170.0),
				"c": col2,
				"life": randf_range(0.45, 0.95),
				"max": 0.95,
				"size": randf_range(12.0, 26.0),
			})
	_say(key)

func _start_fever() -> void:
	fever_t = 5.0
	fever_spawn_t = 0.0
	fever_pieces.clear()

func _start_screen_shake(amp: float, dur: float) -> void:
	if screen_shake_t <= 0.0:
		screen_shake_amp = amp
		screen_shake_total = maxf(dur, 0.01)
		screen_shake_t = screen_shake_total
	else:
		screen_shake_amp = maxf(screen_shake_amp, amp)
		screen_shake_total = maxf(screen_shake_total, dur)
		screen_shake_t = maxf(screen_shake_t, dur)

func _queue_score_flyers(full: int, gained: int, lines: int) -> void:
	var per_line := gained / maxi(lines, 1)
	if per_line <= 0:
		return
	for y in 8:
		var row := 0xFF << (y * 8)
		if (full & row) == row:
			score_flyers.append({
				"start": BOARD_ORIGIN + Vector2(4.5, float(y) + 0.5) * BOARD_CELL,
				"value": per_line,
				"t": 0.0,
				"dur": 0.52 + float(y) * 0.012,
			})
	for x in 8:
		var col := DealerClass.COL0 << x
		if (full & col) == col:
			score_flyers.append({
				"start": BOARD_ORIGIN + Vector2(float(x) + 0.5, 4.5) * BOARD_CELL,
				"value": per_line,
				"t": 0.0,
				"dur": 0.52 + float(x) * 0.012,
			})

func _flush_score_flyers() -> void:
	for f in score_flyers:
		_add_score(int(f.value))
	score_flyers.clear()

func _start_monster_event() -> void:
	if level_mode or monster_event_active or fever_t > 0.0:
		return
	monster_event_active = true
	monster_event_t = 0.0
	monster_event_hit_done = false
	monster_event_flyers.clear()
	monster_event_hitter = {}
	level_boss_hit_t = 0.0
	level_boss_cast_t = 0.0
	drag_index = -1
	_spawn_monster_flyers()
	_spawn_monster_hitter()

func _spawn_monster_flyers() -> void:
	var shapes: Array = []
	for i in hand.size():
		shapes.append(hand[i])
	for k in 3:
		if dealer.shapes.is_empty():
			break
		shapes.append(dealer.shapes[randi_range(0, dealer.shapes.size() - 1)])
	for i in shapes.size():
		var shape: Dictionary = shapes[i]
		var from_tray := i < hand.size()
		var pos := Vector2(randf_range(150.0, 570.0), randf_range(330.0, 930.0))
		var angle := randf_range(0.0, TAU)
		var speed := randf_range(140.0, 360.0)
		if from_tray:
			pos = _hand_slot_pos(i)
			angle = randf_range(-PI * 0.88, -PI * 0.12)
			speed = randf_range(280.0, 560.0)
		var cell := randf_range(30.0, 44.0) if int(shape.count) <= 4 else randf_range(24.0, 36.0)
		monster_event_flyers.append({
			"piece": shape,
			"pos": pos,
			"vel": Vector2(cos(angle), sin(angle)) * speed,
			"rot": randf_range(-PI, PI),
			"spin": randf_range(-3.2, 3.2),
			"cell": cell,
		})
	for idx in 64:
		if not (board & (1 << idx)):
			continue
		var cell_center := BOARD_ORIGIN + Vector2(float(idx % 8) + 0.5, float(idx / 8) + 0.5) * BOARD_CELL
		var out := cell_center - Vector2(360.0, 515.0)
		var ang := randf_range(0.0, TAU) if out.length() < 4.0 else out.angle() + randf_range(-0.45, 0.45)
		var speed := randf_range(220.0, 520.0)
		monster_event_flyers.append({
			"piece": {"cells": [Vector2i.ZERO], "w": 1, "h": 1, "ci": int(colors[idx]), "count": 1},
			"pos": cell_center,
			"vel": Vector2(cos(ang), sin(ang)) * speed,
			"rot": randf_range(-PI, PI),
			"spin": randf_range(-3.2, 3.2),
			"cell": randf_range(54.0, 62.0),
		})

func _spawn_monster_hitter() -> void:
	if dealer == null or dealer.shapes.is_empty():
		return
	var choices: Array = []
	for s in dealer.shapes:
		if int(s.count) >= 2 and int(s.count) <= 5:
			choices.append(s)
	if choices.is_empty():
		choices = dealer.shapes
	var base: Dictionary = choices[randi() % choices.size()]
	var piece: Dictionary = base.duplicate()
	piece.ci = randi() % COLOR_COUNT
	var start := Vector2(randf_range(620.0, 690.0), randf_range(500.0, 660.0))
	var target := _monster_event_head()
	monster_event_hitter = {
		"piece": piece,
		"start": start,
		"target": target,
		"pos": start,
		"vel": Vector2.ZERO,
		"rot": randf_range(-0.5, 0.5),
		"base_rot": randf_range(-0.5, 0.5),
		"spin": randf_range(1.5, 3.2),
		"cell": randf_range(34.0, 44.0),
		"mode": "aim",
	}

func _monster_event_head() -> Vector2:
	return _level_boss_center() + Vector2(0.0, -30.0)

func _monster_event_center() -> Vector2:
	var p := clampf((monster_event_t - MONSTER_RISE_START) / (MONSTER_RISE_END - MONSTER_RISE_START), 0.0, 1.0)
	var e := p * p * (3.0 - 2.0 * p)
	var center := _level_boss_center() + Vector2(0.0, (1.0 - e) * 310.0)
	if monster_event_t >= MONSTER_FALL_START:
		var fp := clampf((monster_event_t - MONSTER_FALL_START) / (MONSTER_FALL_END - MONSTER_FALL_START), 0.0, 1.0)
		center.y += fp * fp * 310.0
	return center

func _draw_monster_event_behind() -> void:
	if not monster_event_active or monster_event_t >= MONSTER_FALL_END:
		return
	var center := _monster_event_center()
	var stunned := 1 if monster_event_hit_done else 0
	var tilt := 0.0
	if monster_event_t >= MONSTER_FALL_START:
		var fp := clampf((monster_event_t - MONSTER_FALL_START) / (MONSTER_FALL_END - MONSTER_FALL_START), 0.0, 1.0)
		tilt = fp * 0.30
	if tilt > 0.0:
		draw_set_transform(center, tilt, Vector2.ONE)
		_draw_boss_monster(Vector2.ZERO, 23.0, "rainbow", stunned, 1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_draw_boss_monster(center, 23.0, "rainbow", stunned, 1.0, true)

func _update_monster_flyers(delta: float) -> void:
	var bounds := Rect2(16.0, 60.0, W - 32.0, 1140.0)
	for f in monster_event_flyers:
		var pos: Vector2 = f.pos
		var vel: Vector2 = f.vel
		vel.y += 140.0 * delta
		pos += vel * delta
		if pos.x < bounds.position.x and vel.x < 0.0:
			vel.x = absf(vel.x)
		elif pos.x > bounds.end.x and vel.x > 0.0:
			vel.x = -absf(vel.x)
		if pos.y < bounds.position.y and vel.y < 0.0:
			vel.y = absf(vel.y)
		elif pos.y > bounds.end.y and vel.y > 0.0:
			vel.y = -absf(vel.y)
		f.pos = pos
		f.vel = vel
		f.rot = float(f.rot) + float(f.spin) * delta

func _update_monster_hitter(delta: float) -> void:
	if monster_event_hitter.is_empty():
		return
	var h := monster_event_hitter
	if str(h.mode) == "aim":
		if monster_event_t < 0.45:
			h.pos = h.start
			return
		var p := clampf((monster_event_t - 0.45) / (MONSTER_HIT_TIME - 0.45), 0.0, 1.0)
		var e := p * p
		var pos: Vector2 = Vector2(h.start).lerp(Vector2(h.target), e)
		pos.y -= sin(e * PI) * 70.0
		h.pos = pos
		h.rot = float(h.base_rot) + p * 7.0
	else:
		var pos: Vector2 = h.pos
		var vel: Vector2 = h.vel
		vel.y += 1000.0 * delta
		pos += vel * delta
		h.pos = pos
		h.vel = vel
		h.rot = float(h.rot) + float(h.spin) * delta

func _start_monster_hit() -> void:
	monster_event_hit_done = true
	level_boss_hit_t = 0.35
	_sfx("boss_hit")
	_vibrate(45)
	_start_screen_shake(6.0, 0.30)
	if not monster_event_hitter.is_empty():
		var h := monster_event_hitter
		h.mode = "bounce"
		h.pos = h.target
		h.vel = Vector2(randf_range(180.0, 330.0), randf_range(-430.0, -300.0))
		h.spin = randf_range(3.0, 7.0)

func _end_monster_event() -> void:
	monster_event_active = false
	monster_event_t = 0.0
	monster_event_hit_done = false
	monster_event_flyers.clear()
	monster_event_hitter = {}
	level_boss_hit_t = 0.0
	level_boss_cast_t = 0.0
	for idx in 64:
		if board & (1 << idx):
			cell_pop[idx] = 0.0

func _update_monster_event(delta: float) -> void:
	if not monster_event_active:
		return
	monster_event_t += delta
	_update_monster_flyers(delta)
	_update_monster_hitter(delta)
	level_boss_hit_t = maxf(0.0, level_boss_hit_t - delta)
	if not monster_event_hit_done and monster_event_t >= MONSTER_HIT_TIME:
		_start_monster_hit()
	if monster_event_t >= MONSTER_EVENT_DURATION:
		_end_monster_event()

func _push_undo_snapshot() -> void:
	var snap := {
		"board": board,
		"colors": colors.duplicate(),
		"score": score,
		"combo": combo,
		"hand": hand.duplicate(),
		"hand_used": hand_used.duplicate(),
		"wave_t": wave_t,
		"rng_state": dealer.rng.state,
		"lives": lives,
	}
	if level_mode:
		snap["level_picture_deck"] = level_picture_deck.duplicate(true)
		snap["level_picture_wrong_mask"] = level_picture_wrong_mask
		snap["level_gems"] = level_gems.duplicate()
		snap["level_collected"] = level_collected.duplicate()
		snap["level_moves"] = level_moves
		snap["level_boss_hp"] = level_boss_hp
		snap["level_boss_stun"] = level_boss_stun
		snap["level_boss_active"] = level_boss_active
		snap["level_boss_intro_active"] = level_boss_intro_active
		snap["level_boss_intro_t"] = level_boss_intro_t
		snap["level_boss_intro_moves"] = level_boss_intro_moves
		snap["level_boss_slam_done"] = level_boss_slam_done
		snap["level_boss_cast_t"] = level_boss_cast_t
		snap["level_boss_hit_t"] = level_boss_hit_t
		snap["boss_cells"] = boss_cells
	undo_history.append(snap)
	if undo_history.size() > 32:
		undo_history.pop_front()

func _try_undo() -> void:
	if undo_left <= 0 or undo_history.is_empty() or game_over or overlay_mode != "" or fever_t > 0.0 or monster_event_active:
		return
	if level_mode and (level_ending or level_boss_intro_active):
		return
	var snap: Dictionary = undo_history.pop_back()
	board = int(snap.board)
	colors = snap.colors.duplicate()
	score = int(snap.score)
	display_score = float(score)
	score_pulse = 0.0
	combo = int(snap.combo)
	hand = snap.hand.duplicate()
	hand_used = snap.hand_used.duplicate()
	wave_t = float(snap.wave_t)
	dealer.rng.state = int(snap.rng_state)
	lives = int(snap.get("lives", lives))
	level_boss_active = bool(snap.get("level_boss_active", level_boss_active))
	if level_mode and snap.has("level_picture_deck"):
		level_picture_deck = snap.level_picture_deck.duplicate(true)
		level_picture_wrong_mask = int(snap.get("level_picture_wrong_mask", 0))
		level_gems = snap.level_gems.duplicate()
		level_collected = snap.level_collected.duplicate()
		level_moves = int(snap.level_moves)
		level_boss_hp = int(snap.level_boss_hp)
		level_boss_stun = int(snap.level_boss_stun)
		level_boss_intro_active = bool(snap.get("level_boss_intro_active", false))
		level_boss_intro_t = float(snap.get("level_boss_intro_t", 0.0))
		level_boss_intro_moves = int(snap.get("level_boss_intro_moves", 0))
		level_boss_slam_done = bool(snap.get("level_boss_slam_done", false))
		level_boss_cast_t = float(snap.get("level_boss_cast_t", 0.0))
		level_boss_hit_t = float(snap.get("level_boss_hit_t", 0.0))
		boss_cells = int(snap.get("boss_cells", 0))
		boss_bombs.clear()
		boss_projectiles.clear()
		boss_piece_throws.clear()
		boss_pending_mask = 0
		boss_impact_rings.clear()
		level_boss_pain_t = 0.0
		level_boss_knock_vec = Vector2.ZERO
		level_boss_knock_t = 0.0
		level_boss_flyers.clear()
		level_gem_pops.clear()
		level_ending = false
		level_end_win = false
		level_end_reason = ""
		level_end_delay = 0.0
		level_fail_reason = ""
	undo_left -= 1
	game_over = false
	overlay_mode = ""
	overlay_t = 0.0
	fever_t = 0.0
	fever_spawn_t = 0.0
	fever_pieces.clear()
	score_flyers.clear()
	screen_shake_t = 0.0
	callout = {}
	line_fx.clear()
	flash_t = 0.0
	flash_dur = 0.0
	flash_rainbow = false
	rainbow_fx_t = 0.0
	rainbow_fx_dur = 0.0
	rainbow_fx_spawn_t = 0.0
	if voice_player:
		voice_player.stop()
	clear_anims.clear()
	chips.clear()
	sparks.clear()
	cell_pop.clear()
	shake = 0.0
	drag_index = -1
	picture_mistake_info = {}
	loss_report = {}
	if not move_log.is_empty():
		move_log.pop_back()
	_sfx("pick")
	if level_mode:
		_persist_level_run()
	else:
		_persist_free_run()

func _try_reroll() -> void:
	if reroll_left <= 0 or reroll_phase != "" or game_over or overlay_mode != "" or fever_t > 0.0 or monster_event_active:
		return
	if level_mode and (level_ending or level_boss_intro_active):
		return
	if level_mode and level_type == "picture" and level_picture_strict:
		_show_notice(_t("picture_fixed_deck"))
		return
	reroll_old_hand = hand.duplicate()
	reroll_old_used = hand_used.duplicate()
	wave_t = 1.0
	if level_mode:
		hand = dealer.generate_wave(board)
	else:
		hand = _deal_free_hand()
	hand_used = [false, false, false]
	reroll_left -= 1
	undo_history.clear()
	move_log.clear()
	loss_report = {}
	reroll_phase = "out"
	reroll_t = 0.0
	drag_index = -1
	callout = {}
	if voice_player:
		voice_player.stop()
	_sfx("pick")
	if level_mode:
		_persist_level_run()
	else:
		_persist_free_run()

func _game_over() -> void:
	if game_over:
		return
	_flush_score_flyers()
	game_over = true
	_clear_saved_run(true, true)
	undo_history.clear()
	drag_index = -1
	combo = 0
	if score > best:
		best = score
	_save_progress()
	if auth_token != "":
		_sync_progress(false)
	_sfx("gameover")
	_vibrate(40)
	loss_report = _build_loss_report("")
	overlay_mode = "life" if lives > 0 else "final"
	overlay_t = 0.0
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _use_life() -> void:
	if lives <= 0 or not game_over:
		return
	var used_idx := lives - 1
	lives -= 1
	heart_break[used_idx] = 0.0
	game_over = false
	move_log.clear()
	loss_report = {}
	var cleared: Array = []
	var cis: Array = []
	for y in range(6, 8):
		for x in 8:
			var ci: int = y * 8 + x
			if board & (1 << ci):
				cleared.append(ci)
				cis.append(colors[ci])
	if not cleared.is_empty():
		_burst(cleared, cis)
		for ci in cleared:
			board &= ~(1 << ci)
			colors[ci] = -1
	combo = 0
	_new_hand()
	_persist_free_run()
	_sfx("revive")
	_vibrate(25)
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_clear_overlay)
	if not _any_piece_fits():
		_game_over()

func _open_final_overlay() -> void:
	overlay_mode = "final"
	overlay_t = 0.0
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _use_level_life() -> void:
	if not level_mode or lives <= 0 or not game_over or overlay_mode != "level_life":
		return
	var remaining := lives - 1
	var level_index := current_level
	var fail_reason := level_fail_reason
	game_over = false
	_clear_overlay()
	drag_index = -1
	dragging_slider = -1
	level_ending = false
	level_end_win = false
	level_end_reason = ""
	level_end_delay = 0.0
	level_fail_reason = ""
	level_cannon_fire_t = 0.0
	level_cannon_fired = false
	level_cannon_impact_done = false
	level_picture_wrong_mask = 0
	level_gem_pops.clear()
	move_log.clear()
	picture_mistake_info = {}
	loss_report = {}
	_sfx("revive")
	_vibrate(30)
	if fail_reason == "cannon" and not cannon_life_snapshot.is_empty():
		board = int(cannon_life_snapshot.get("board", board))
		colors = cannon_life_snapshot.get("colors", colors).duplicate()
		level_gems = cannon_life_snapshot.get("level_gems", level_gems).duplicate()
		level_collected = cannon_life_snapshot.get("level_collected", level_collected).duplicate()
		level_moves = int(cannon_life_snapshot.get("level_moves", level_moves))
		if level_moves <= 0:
			level_moves = maxi(1, level_moves_max)
		score = float(cannon_life_snapshot.get("score", score))
		display_score = score
		combo = int(cannon_life_snapshot.get("combo", combo))
		cannon_life_snapshot.clear()
	elif fail_reason == "cannon":
		_start_run(level_index)
	_new_hand()
	lives = remaining
	if remaining >= 0 and remaining < MAX_LIVES:
		heart_break[remaining] = 0.0
	_persist_level_run()

func _open_level_lose_from_life() -> void:
	if overlay_mode != "level_life":
		return
	_clear_saved_level()
	overlay_mode = "level_lose"
	overlay_t = 0.0
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _open_report() -> void:
	if not game_over or overlay_mode not in ["final", "level_lose", "life", "level_life"]:
		return
	if loss_report.is_empty():
		loss_report = _build_loss_report(level_fail_reason if level_mode else "")
	report_return_mode = overlay_mode
	overlay_mode = "report"
	overlay_t = 0.0
	drag_index = -1
	_sfx("pick")
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _close_report() -> void:
	if overlay_mode != "report":
		return
	overlay_mode = report_return_mode if report_return_mode in ["final", "level_lose", "life", "level_life"] else "final"
	overlay_t = 0.0
	_sfx("pick")
	var tw := create_tween()
	tw.tween_property(self, "overlay_t", 1.0, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _clear_overlay() -> void:
	overlay_mode = ""
	overlay_t = 0.0

func _restart_run() -> void:
	_sfx("pick")
	_clear_overlay()
	game_over = false
	_start_run(current_level if level_mode else -1)

func _next_level_pressed() -> void:
	if transitioning:
		return
	var next_level := current_level + 1
	if next_level >= LEVEL_COUNT:
		return
	_sfx("pick")
	_clear_overlay()
	game_over = false
	_transition_to(Screen.GAME, Callable(_start_run).bind(next_level))

func _leave_game() -> void:
	_sfx("pick")
	if _free_run_active and not level_mode:
		_persist_free_run(false)
	elif level_mode:
		_persist_level_run()
	game_over = false
	_clear_overlay()
	drag_index = -1
	if voice_player:
		voice_player.stop()
	_flush_score_flyers()
	_save_progress()
	_free_run_active = false
	level_mode = false
	current_level = -1
	level_ending = false
	if auth_token != "":
		_auto_sync_poll_timer = 0.0
		if cloud_run_dirty or auth_progress_dirty:
			_auto_sync_debounce = minf(_auto_sync_debounce, 0.2)


func _transition_to(target: int, action: Callable = Callable()) -> void:
	if transitioning:
		return
	transitioning = true
	drag_index = -1
	dragging_slider = -1
	_levels_drag_active = false
	_levels_press_index = -1
	var tw := create_tween()
	tw.tween_property(self, "trans_alpha", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_perform_switch.bind(target, action))
	tw.tween_property(self, "trans_alpha", 0.0, 0.28).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_on_transition_done)

func _perform_switch(target: int, action: Callable) -> void:
	screen = target
	if action.is_valid():
		action.call()
	enter_t = 0.0
	var tw := create_tween()
	tw.tween_property(self, "enter_t", 1.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _on_transition_done() -> void:
	transitioning = false

func _fit_window() -> void:
	var usable := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var target := Vector2(720.0, 1280.0)
	if usable.size.x >= usable.size.y:
		target = Vector2(1440.0, 900.0)
	var s := minf((usable.size.x - 80.0) / target.x, (usable.size.y - 90.0) / target.y)
	s = minf(s, 1.0)
	if s <= 0.1:
		return
	var win := Vector2i(roundi(target.x * s), roundi(target.y * s))
	get_window().size = win
	get_window().position = usable.position + Vector2i((usable.size.x - win.x) / 2, (usable.size.y - win.y) / 2)

func _apply_mobile_layout() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var aspect := vp.x / vp.y
	var k := 1.0
	if aspect >= 1.2:
		_layout_mode = "wide"
		H = 960.0
		k = vp.y / H
		W = vp.x / k
		scale = Vector2(k, k)
		position = Vector2.ZERO
	elif aspect >= 0.66:
		_layout_mode = "compact"
		H = 960.0
		W = 720.0
		k = minf(vp.x / W, vp.y / H)
		if k <= 0.001:
			k = 1.0
		scale = Vector2(k, k)
		position = Vector2((vp.x - W * k) * 0.5, (vp.y - H * k) * 0.5)
	else:
		_layout_mode = "phone"
		H = 1280.0
		W = 720.0
		if vp.y > H + 40.0 and vp.x <= W + 1.0:
			k = clampf(vp.y / H, 1.0, 1.17)
		scale = Vector2(k, k)
		position = Vector2((vp.x - W * k) * 0.5, (vp.y - H * k) * 0.5)
	_layout_scale = k
	_visible_stage_rect = Rect2(-position / k, vp / k)
	_set_layout_defaults()
	var left := -position.x / k
	var right := left + vp.x / k
	if _layout_mode == "compact":
		_apply_compact_layout()
	elif _layout_mode == "wide":
		_apply_wide_layout()
	elif _is_mobile_layout() and k > 1.001:
		R_UPDATE_REMINDER = Rect2(left + 8.0, 470.0, 46.0, 176.0)
		R_LEVEL_BACK = Rect2(left + 2.0, 8.0, 96.0, 96.0)
		R_UNDO = Rect2(left + 2.0, 82.0, 84.0, 84.0)
		R_GEAR = Rect2(right - 8.0 - 96.0, 8.0, 96.0, 96.0)
		R_REROLL = Rect2(right - 8.0 - 84.0 - 12.0, 798.0, 84.0, 84.0)
		R_LEVEL_UNDO = Rect2(left + 2.0, 798.0, 84.0, 84.0)
		_best_icon_center = Vector2(left + 36.0, 47.0)
		_best_text_x = left + 70.0
		_tray_hit_grow = 4.0
		var half := 104.0
		SLOT_X = [left + half, 360.0, right - half]
	_base_position = position
	_base_visible_rect = _visible_stage_rect
	_init_decor()
	_init_menu_snow()
	_update_levels_scroll_limits()

func _set_layout_defaults() -> void:
	BOARD_CELL = BASE_BOARD_CELL
	BOARD_ORIGIN = BASE_BOARD_ORIGIN
	TRAY_CELL = BASE_TRAY_CELL
	TRAY_SLOT_WIDTH = BASE_TRAY_SLOT_WIDTH
	TRAY_MAX_HEIGHT = BASE_TRAY_MAX_HEIGHT
	TRAY_Y = BASE_TRAY_Y
	SLOT_X = [120.0, 360.0, 600.0]
	SLOT_Y = [BASE_TRAY_Y, BASE_TRAY_Y, BASE_TRAY_Y]
	_tray_hit_grow = 14.0
	_best_icon_center = Vector2(43, 47)
	_best_text_x = 74.0
	_menu_logo_center = Vector2(360, 208)
	_menu_logo_size = Vector2(600, 396)
	_menu_center_x = 360.0
	_score_center = Vector2(360, 152)
	_score_font = 80
	_score_diamond = 176.0
	_callout_center = Vector2(360, 878)
	_hearts_x = 312.0
	_notice_y = 1216.0
	_level_ui_left = 0.0
	_level_ui_w = 720.0
	_level_hud_dy = 0.0
	_level_title_y = 58.0
	_levels_title_y = 148.0
	_levels_progress_y = 196.0
	_settings_title_y = 148.0
	_settings_notice_y = 1216.0
	_settings_content_dx = 0.0
	_settings_content_dy = 0.0
	_settings_panel_rect = Rect2(60, 270, 600, 610)
	_overlay_center = Vector2(360, 630)
	_overlay_scale = 1.0
	R_GEAR = Rect2(636, 10, 76, 76)
	R_LEVEL_BACK = Rect2(24, 10, 76, 76)
	R_UNDO = Rect2(24, 82, 60, 60)
	R_REROLL = Rect2(648, 830, 56, 56)
	R_LEVEL_UNDO = Rect2(24, 830, 60, 60)
	R_UPDATE_REMINDER = Rect2(8, 470, 46, 176)
	R_MENU_PLAY = Rect2(160, 610, 400, 120)
	R_MENU_TASKS = Rect2(190, 760, 340, 92)
	R_MENU_SETTINGS = Rect2(190, 878, 340, 92)
	R_MENU_NEW = Rect2(190, 760, 340, 92)
	R_LEVELS_BACK = Rect2(170, 1080, 380, 96)
	R_SETTINGS_BACK = Rect2(61, 960, 190, 96)
	R_SETTINGS_TASKS = Rect2(265, 960, 190, 96)
	R_SETTINGS_MENU = Rect2(469, 960, 190, 96)
	R_TAB_AUDIO = Rect2(64, 184, 112, 64)
	R_TAB_SKINS = Rect2(184, 184, 112, 64)
	R_TAB_ACCOUNT = Rect2(304, 184, 112, 64)
	R_TAB_DEALER = Rect2(424, 184, 112, 64)
	R_TAB_LANGUAGE = Rect2(544, 184, 112, 64)
	R_SKIN_LEFT = Rect2(96, 486, 76, 110)
	R_SKIN_RIGHT = Rect2(548, 486, 76, 110)
	R_VIBRATION = Rect2(540, 738, 100, 56)
	R_NARRATOR = Rect2(540, 654, 100, 56)
	R_MUSIC_TRACK = Rect2(100, 344, 520, 18)
	R_SFX_TRACK = Rect2(100, 624, 520, 18)
	R_MUSIC_PREV = Rect2(100, 408, 64, 64)
	R_MUSIC_NEXT = Rect2(556, 408, 64, 64)
	R_MUSIC_CUSTOM = Rect2(210, 486, 300, 58)
	R_SKIN_UPLOAD = Rect2(190, 676, 340, 64)
	R_AUTH_GOOGLE = Rect2(140, 432, 440, 96)
	R_AUTH_GITHUB = Rect2(140, 544, 440, 96)
	R_AUTH_OPEN = Rect2(140, 566, 440, 96)
	R_AUTH_CANCEL = Rect2(220, 678, 280, 64)
	R_ACCOUNT_LOGOUT = Rect2(200, 556, 320, 68)
	R_ACCOUNT_REPO = Rect2(150, 788, 420, 56)
	R_DEALER_CLASSIC = Rect2(95, 390, 530, 150)
	R_DEALER_OLD = Rect2(95, 560, 530, 150)
	R_DEALER_INFO_CLASSIC = Rect2(566, 441, 48, 48)
	R_DEALER_INFO_OLD = Rect2(566, 611, 48, 48)
	R_DEALER_INFO_PANEL = Rect2(50, 220, 620, 790)
	R_DEALER_INFO_CLOSE = Rect2(220, 910, 280, 64)
	R_LANG_AUTO = Rect2(95, 398, 530, 124)
	R_LANG_RU = Rect2(95, 536, 530, 124)
	R_LANG_EN = Rect2(95, 674, 530, 124)
	R_OVER_PRIMARY_FINAL = Rect2(160, 694, 400, 104)
	R_OVER_SECONDARY_FINAL = Rect2(245, 816, 230, 72)
	R_OVER_PRIMARY_LOSS = Rect2(160, 632, 400, 100)
	R_OVER_SECONDARY_LOSS = Rect2(245, 742, 230, 70)
	R_OVER_REPORT = Rect2(190, 824, 340, 64)
	R_OVER_REPORT_BACK = Rect2(190, 1022, 340, 76)
	R_UPDATE_PRIMARY = Rect2(160, 660, 400, 100)
	R_UPDATE_SECONDARY = Rect2(180, 790, 360, 72)
	R_UPDATE_CANCEL = Rect2(220, 760, 280, 72)
	LEVEL_GRID_COLS = 6
	LEVEL_GRID_ORIGIN = Vector2(57, 238)
	LEVEL_TILE_SIZE = Vector2(96, 130)
	LEVEL_TILE_STEP = Vector2(102, 138)

func _apply_compact_layout() -> void:
	BOARD_CELL = 66.0
	BOARD_ORIGIN = Vector2(96, 206)
	TRAY_CELL = 66.0
	TRAY_SLOT_WIDTH = 198.0
	TRAY_MAX_HEIGHT = 224.0
	TRAY_Y = 846.0
	SLOT_X = [120.0, 360.0, 600.0]
	SLOT_Y = [TRAY_Y, TRAY_Y, TRAY_Y]
	_tray_hit_grow = 8.0
	_best_icon_center = Vector2(36.0, 47.0)
	_best_text_x = 70.0
	R_GEAR = Rect2(W - 8.0 - 84.0, 8.0, 84.0, 84.0)
	R_LEVEL_BACK = Rect2(2.0, 8.0, 88.0, 88.0)
	R_UNDO = Rect2(2.0, 82.0, 84.0, 84.0)
	R_LEVEL_UNDO = Rect2(2.0, 82.0, 84.0, 84.0)
	R_REROLL = Rect2(W - 8.0 - 80.0, 646.0, 80.0, 80.0)
	R_UPDATE_REMINDER = Rect2(8.0, 470.0, 46.0, 176.0)
	_menu_logo_center = Vector2(W * 0.5, 175.0)
	_menu_logo_size = Vector2(520.0, 343.0)
	_menu_center_x = W * 0.5
	R_MENU_PLAY = Rect2(_menu_center_x - 200.0, 380.0, 400.0, 110.0)
	R_MENU_NEW = Rect2(_menu_center_x - 170.0, 510.0, 340.0, 92.0)
	R_MENU_TASKS = Rect2(_menu_center_x - 170.0, 520.0, 340.0, 92.0)
	R_MENU_SETTINGS = Rect2(_menu_center_x - 170.0, 628.0, 340.0, 92.0)
	_score_center = Vector2(W * 0.5, 110.0)
	_score_font = 64
	_score_diamond = 112.0
	_callout_center = Vector2(W * 0.5, BOARD_ORIGIN.y + 4.0 * BOARD_CELL)
	_hearts_x = W * 0.5 - 48.0
	_notice_y = H - 18.0
	_level_ui_left = BOARD_ORIGIN.x + 4.0 * BOARD_CELL - 360.0
	_level_ui_w = 720.0
	_level_hud_dy = -56.0
	_level_title_y = 34.0
	LEVEL_GRID_COLS = 7
	LEVEL_TILE_SIZE = Vector2(90.0, 118.0)
	LEVEL_TILE_STEP = Vector2(96.0, 124.0)
	LEVEL_GRID_ORIGIN = Vector2((W - (7.0 * 90.0 + 6.0 * 6.0)) * 0.5, 176.0)
	_levels_title_y = 80.0
	_levels_progress_y = 126.0
	R_LEVELS_BACK = Rect2(W * 0.5 - 190.0, 838.0, 380.0, 88.0)
	_settings_title_y = 60.0
	_settings_notice_y = 912.0
	_settings_panel_rect = Rect2(60.0, 172.0, 600.0, 610.0)
	_settings_content_dx = 0.0
	_settings_content_dy = -98.0
	_apply_settings_layout()
	R_SETTINGS_BACK = Rect2(61.0, 800.0, 190.0, 72.0)
	R_SETTINGS_TASKS = Rect2(265.0, 800.0, 190.0, 72.0)
	R_SETTINGS_MENU = Rect2(469.0, 800.0, 190.0, 72.0)
	R_DEALER_INFO_PANEL = Rect2(W * 0.5 - 300.0, 140.0, 600.0, 790.0)
	R_DEALER_INFO_CLOSE = Rect2(W * 0.5 - 140.0, 840.0, 280.0, 64.0)
	_overlay_center = Vector2(W * 0.5, H * 0.5)
	_overlay_scale = 0.92
	_apply_overlay_layout()
	_apply_update_layout()

func _apply_wide_layout() -> void:
	BOARD_CELL = clampf(W * 0.06, 60.0, 86.0)
	BOARD_ORIGIN = Vector2(80.0, 220.0)
	var board_w := BOARD_CELL * 8.0
	var panel_x := BOARD_ORIGIN.x + board_w + 50.0
	var panel_w := W - panel_x - 60.0
	TRAY_CELL = 66.0
	TRAY_SLOT_WIDTH = maxf(panel_w - 16.0, 220.0)
	TRAY_MAX_HEIGHT = 220.0
	TRAY_Y = 620.0
	var panel_center := panel_x + panel_w * 0.5
	SLOT_X = [panel_center, panel_center, panel_center]
	SLOT_Y = [410.0, 620.0, 830.0]
	_tray_hit_grow = 8.0
	_best_icon_center = Vector2(36.0, 47.0)
	_best_text_x = 70.0
	R_GEAR = Rect2(W - 8.0 - 84.0, 8.0, 84.0, 84.0)
	R_LEVEL_BACK = Rect2(2.0, 8.0, 88.0, 88.0)
	R_UNDO = Rect2(2.0, 82.0, 84.0, 84.0)
	R_LEVEL_UNDO = Rect2(2.0, 82.0, 84.0, 84.0)
	R_REROLL = Rect2(W - 8.0 - 84.0, 98.0, 84.0, 84.0)
	R_UPDATE_REMINDER = Rect2(8.0, 470.0, 46.0, 176.0)
	_menu_logo_center = Vector2(W * 0.5, 175.0)
	_menu_logo_size = Vector2(520.0, 343.0)
	_menu_center_x = W * 0.5
	if W >= 1400.0:
		_menu_logo_center = Vector2(W * 0.31, 430.0)
		_menu_center_x = W * 0.68
	R_MENU_PLAY = Rect2(_menu_center_x - 200.0, 380.0, 400.0, 110.0)
	R_MENU_NEW = Rect2(_menu_center_x - 170.0, 510.0, 340.0, 92.0)
	R_MENU_TASKS = Rect2(_menu_center_x - 170.0, 520.0, 340.0, 92.0)
	R_MENU_SETTINGS = Rect2(_menu_center_x - 170.0, 628.0, 340.0, 92.0)
	_score_center = Vector2(panel_center, 145.0)
	_score_font = 72
	_score_diamond = 150.0
	_callout_center = Vector2(BOARD_ORIGIN.x + 4.0 * BOARD_CELL, BOARD_ORIGIN.y + 4.0 * BOARD_CELL)
	_hearts_x = W * 0.5 - 48.0
	_notice_y = H - 14.0
	_level_ui_left = BOARD_ORIGIN.x + 4.0 * BOARD_CELL - 360.0
	_level_ui_w = 720.0
	_level_hud_dy = -30.0
	_level_title_y = 30.0
	LEVEL_GRID_COLS = 11
	var grid_w := W - 80.0
	var tile_w := clampf((grid_w - 10.0 * 8.0) / 11.0, 80.0, 120.0)
	var tile_h := tile_w * 118.0 / 90.0
	LEVEL_TILE_SIZE = Vector2(tile_w, tile_h)
	LEVEL_TILE_STEP = Vector2(tile_w + 8.0, tile_h + 8.0)
	LEVEL_GRID_ORIGIN = Vector2((W - (11.0 * tile_w + 10.0 * 8.0)) * 0.5, 190.0)
	_levels_title_y = 80.0
	_levels_progress_y = 126.0
	R_LEVELS_BACK = Rect2(W * 0.5 - 190.0, 838.0, 380.0, 88.0)
	_settings_title_y = 60.0
	_settings_notice_y = 912.0
	_settings_panel_rect = Rect2(W * 0.5 - 300.0, 172.0, 600.0, 610.0)
	_settings_content_dx = _settings_panel_rect.position.x - 60.0
	_settings_content_dy = -98.0
	_apply_settings_layout()
	R_SETTINGS_BACK = Rect2(W * 0.5 - 299.0, 800.0, 190.0, 72.0)
	R_SETTINGS_TASKS = Rect2(W * 0.5 - 95.0, 800.0, 190.0, 72.0)
	R_SETTINGS_MENU = Rect2(W * 0.5 + 109.0, 800.0, 190.0, 72.0)
	R_DEALER_INFO_PANEL = Rect2(W * 0.5 - 300.0, 140.0, 600.0, 790.0)
	R_DEALER_INFO_CLOSE = Rect2(W * 0.5 - 140.0, 840.0, 280.0, 64.0)
	_overlay_center = Vector2(W * 0.5, H * 0.5)
	_overlay_scale = 0.92
	_apply_overlay_layout()
	_apply_update_layout()

func _apply_settings_layout() -> void:
	var dx := _settings_content_dx
	var dy := _settings_content_dy
	var tab_y := _settings_panel_rect.position.y - 72.0
	var tab_x := W * 0.5 - 296.0
	R_TAB_AUDIO = Rect2(tab_x, tab_y, 112.0, 60.0)
	R_TAB_SKINS = Rect2(tab_x + 120.0, tab_y, 112.0, 60.0)
	R_TAB_ACCOUNT = Rect2(tab_x + 240.0, tab_y, 112.0, 60.0)
	R_TAB_DEALER = Rect2(tab_x + 360.0, tab_y, 112.0, 60.0)
	R_TAB_LANGUAGE = Rect2(tab_x + 480.0, tab_y, 112.0, 60.0)
	R_MUSIC_TRACK = Rect2(100.0 + dx, 344.0 + dy, 520.0, 18.0)
	R_SFX_TRACK = Rect2(100.0 + dx, 624.0 + dy, 520.0, 18.0)
	R_MUSIC_PREV = Rect2(100.0 + dx, 408.0 + dy, 64.0, 64.0)
	R_MUSIC_NEXT = Rect2(556.0 + dx, 408.0 + dy, 64.0, 64.0)
	R_MUSIC_CUSTOM = Rect2(210.0 + dx, 486.0 + dy, 300.0, 58.0)
	R_NARRATOR = Rect2(540.0 + dx, 654.0 + dy, 100.0, 56.0)
	R_VIBRATION = Rect2(540.0 + dx, 738.0 + dy, 100.0, 56.0)
	R_SKIN_LEFT = Rect2(96.0 + dx, 486.0 + dy, 76.0, 110.0)
	R_SKIN_RIGHT = Rect2(548.0 + dx, 486.0 + dy, 76.0, 110.0)
	R_SKIN_UPLOAD = Rect2(190.0 + dx, 676.0 + dy, 340.0, 64.0)
	R_AUTH_GOOGLE = Rect2(140.0 + dx, 432.0 + dy, 440.0, 96.0)
	R_AUTH_GITHUB = Rect2(140.0 + dx, 544.0 + dy, 440.0, 96.0)
	R_AUTH_OPEN = Rect2(140.0 + dx, 566.0 + dy, 440.0, 96.0)
	R_AUTH_CANCEL = Rect2(220.0 + dx, 678.0 + dy, 280.0, 64.0)
	R_ACCOUNT_LOGOUT = Rect2(200.0 + dx, 556.0 + dy, 320.0, 68.0)
	R_ACCOUNT_REPO = Rect2(150.0 + dx, 788.0 + dy, 420.0, 56.0)
	R_DEALER_CLASSIC = Rect2(95.0 + dx, 390.0 + dy, 530.0, 150.0)
	R_DEALER_OLD = Rect2(95.0 + dx, 560.0 + dy, 530.0, 150.0)
	R_DEALER_INFO_CLASSIC = Rect2(566.0 + dx, 441.0 + dy, 48.0, 48.0)
	R_DEALER_INFO_OLD = Rect2(566.0 + dx, 611.0 + dy, 48.0, 48.0)
	R_LANG_AUTO = Rect2(95.0 + dx, 398.0 + dy, 530.0, 124.0)
	R_LANG_RU = Rect2(95.0 + dx, 536.0 + dy, 530.0, 124.0)
	R_LANG_EN = Rect2(95.0 + dx, 674.0 + dy, 530.0, 124.0)

func _overlay_rect(base: Rect2, s: float) -> Rect2:
	return Rect2(_overlay_center + (base.position - Vector2(360.0, 630.0)) * s, base.size * s)

func _apply_overlay_layout() -> void:
	var s := _overlay_scale
	R_OVER_PRIMARY_FINAL = _overlay_rect(Rect2(160, 694, 400, 104), s)
	R_OVER_SECONDARY_FINAL = _overlay_rect(Rect2(245, 816, 230, 72), s)
	R_OVER_PRIMARY_LOSS = _overlay_rect(Rect2(160, 632, 400, 100), s)
	R_OVER_SECONDARY_LOSS = _overlay_rect(Rect2(245, 742, 230, 70), s)
	R_OVER_REPORT = _overlay_rect(Rect2(190, 824, 340, 64), s)
	R_OVER_REPORT_BACK = _overlay_rect(Rect2(190, 1022, 340, 76), s)

func _apply_update_layout() -> void:
	if _layout_mode == "phone":
		return
	R_UPDATE_PRIMARY = Rect2(W * 0.5 - 200.0, 500.0, 400.0, 100.0)
	R_UPDATE_SECONDARY = Rect2(W * 0.5 - 180.0, 630.0, 360.0, 72.0)
	R_UPDATE_CANCEL = Rect2(W * 0.5 - 140.0, 600.0, 280.0, 72.0)

func _is_mobile_layout() -> bool:
	return OS.has_feature("mobile") or _force_mobile_layout

func _stage_pos(screen_pos: Vector2) -> Vector2:
	return (screen_pos - position) / scale

func _drag_lift(piece: Dictionary) -> float:
	if not _is_mobile_layout():
		return 26.0
	return DRAG_CLEARANCE + float(piece.h) * BOARD_CELL * 0.5 * 1.06

func _tray_cell_for_hand(pieces: Array) -> float:
	var cell := TRAY_CELL
	var slot_width := TRAY_SLOT_WIDTH
	var max_height := TRAY_MAX_HEIGHT
	if level_mode and level_type == "picture" and level_picture_strict and not pieces.is_empty():
		var metrics := _picture_hand_metrics(pieces.size())
		slot_width = float(metrics.slot_width)
		max_height = float(metrics.max_height)
	for piece in pieces:
		cell = minf(cell, minf(slot_width / maxf(float(piece.w), 1.0), max_height / maxf(float(piece.h), 1.0)))
	return cell

func _hand_slot_x(index: int) -> float:
	if index < SLOT_X.size():
		return SLOT_X[index]
	return SLOT_X[SLOT_X.size() - 1]

func _hand_slot_pos(index: int) -> Vector2:
	if level_mode and level_type == "picture" and level_picture_strict and not hand.is_empty():
		var positions: Array = _picture_hand_metrics(hand.size()).positions
		if index >= 0 and index < positions.size():
			return positions[index]
	var y := SLOT_Y[clampi(index, 0, SLOT_Y.size() - 1)]
	return Vector2(_hand_slot_x(index), y)

func _picture_hand_metrics(count: int) -> Dictionary:
	var n := maxi(count, 1)
	var positions: Array = []
	var cols := n
	var rows := 1
	var slot_width := TRAY_SLOT_WIDTH
	var max_height := TRAY_MAX_HEIGHT
	if _layout_mode == "wide":
		if n <= 3:
			cols = 1
			rows = n
			if n == 3:
				slot_width = 198.0
			if n >= 2:
				max_height = 200.0
			for i in n:
				positions.append(Vector2(
					SLOT_X[clampi(i, 0, SLOT_X.size() - 1)],
					SLOT_Y[clampi(i, 0, SLOT_Y.size() - 1)]
				))
		else:
			rows = 2
			cols = int(ceil(float(n) * 0.5))
			var panel_left := BOARD_ORIGIN.x + BOARD_CELL * 8.0 + 50.0
			var panel_w := maxf(W - panel_left - 60.0, 220.0)
			var step_x := panel_w / float(cols)
			slot_width = clampf(step_x - 18.0, 72.0, 150.0)
			var ys := [500.0, 760.0]
			for i in n:
				var row := i / cols
				var in_row := mini(cols, n - row * cols)
				var col_i := i - row * cols
				positions.append(Vector2(
					panel_left + panel_w * 0.5 + (float(col_i) - float(in_row - 1) * 0.5) * step_x,
					float(ys[row])
				))
	else:
		if n <= 4:
			cols = n
			rows = 1
			var center_x := BOARD_ORIGIN.x + 4.0 * BOARD_CELL
			var spacing := 166.0
			slot_width = 150.0
			if n == 1:
				spacing = 0.0
				slot_width = TRAY_SLOT_WIDTH
			elif n == 2:
				spacing = 230.0
				slot_width = TRAY_SLOT_WIDTH
			elif n == 3:
				spacing = 192.0
				slot_width = 180.0
			for i in n:
				positions.append(Vector2(
					center_x + (float(i) - float(n - 1) * 0.5) * spacing,
					float(SLOT_Y[0])
				))
		else:
			rows = 2
			cols = int(ceil(float(n) * 0.5))
			var left := 24.0
			var right := W - 24.0
			var step_x := (right - left) / float(cols)
			slot_width = clampf(step_x - 14.0, 72.0, 150.0)
			var board_bottom := BOARD_ORIGIN.y + BOARD_CELL * 8.0
			var top := board_bottom + 14.0
			if _layout_mode == "phone":
				top = maxf(top, 900.0)
			var bottom := H - 16.0
			var row_h := maxf((bottom - top) * 0.5, 70.0)
			max_height = clampf(row_h - 14.0, 56.0, TRAY_MAX_HEIGHT)
			var ys := [top + row_h * 0.5, top + row_h * 1.5]
			for i in n:
				var row := i / cols
				var in_row := mini(cols, n - row * cols)
				var col_i := i - row * cols
				positions.append(Vector2(
					W * 0.5 + (float(col_i) - float(in_row - 1) * 0.5) * step_x,
					float(ys[row])
				))
	return {
		"positions": positions,
		"slot_width": slot_width,
		"max_height": max_height,
		"cols": cols,
		"rows": rows,
	}

func _play_pressed() -> void:
	_sfx("pick")
	_transition_to(Screen.GAME, Callable(_start_run))

func _continue_pressed() -> void:
	if not _has_saved_run:
		_play_pressed()
		return
	_sfx("pick")
	_transition_to(Screen.GAME, Callable(_restore_saved_run))

func _continue_level_pressed() -> void:
	if not _has_saved_level:
		_open_levels()
		return
	_sfx("pick")
	_transition_to(Screen.GAME, Callable(_restore_level_run))

func _menu_both_saves() -> bool:
	return _has_saved_level and _has_saved_run

func _menu_secondary_rect() -> Rect2:
	if _layout_mode == "phone":
		return Rect2(190, 760, 340, 92)
	return Rect2(_menu_center_x - 170.0, 510.0, 340.0, 92.0)

func _menu_tertiary_rect() -> Rect2:
	if _layout_mode == "phone":
		return Rect2(190, 866, 340, 84)
	return Rect2(_menu_center_x - 170.0, 614.0, 340.0, 76.0)

func _menu_tasks_rect() -> Rect2:
	if _menu_both_saves():
		if _layout_mode == "phone":
			return Rect2(190, 964, 340, 84)
		return Rect2(_menu_center_x - 170.0, 702.0, 340.0, 80.0)
	if _has_saved_run or _has_saved_level:
		if _layout_mode == "phone":
			return Rect2(190, 878, 340, 92)
		return Rect2(_menu_center_x - 170.0, 614.0, 340.0, 92.0)
	return R_MENU_TASKS

func _menu_settings_rect() -> Rect2:
	if _menu_both_saves():
		if _layout_mode == "phone":
			return Rect2(190, 1062, 340, 84)
		return Rect2(_menu_center_x - 170.0, 794.0, 340.0, 80.0)
	if _has_saved_run or _has_saved_level:
		if _layout_mode == "phone":
			return Rect2(190, 996, 340, 92)
		return Rect2(_menu_center_x - 170.0, 718.0, 340.0, 92.0)
	return R_MENU_SETTINGS

func _menu_visible_rects() -> Array:
	var rects: Array = [R_MENU_PLAY]
	if _has_saved_level or _has_saved_run:
		rects.append(_menu_secondary_rect())
	if _menu_both_saves():
		rects.append(_menu_tertiary_rect())
	rects.append(_menu_tasks_rect())
	rects.append(_menu_settings_rect())
	return rects

func _restore_saved_run() -> void:
	var cfg = _read_run_cfg()
	if cfg == null:
		_restore_failed()
		return
	var hand_ids: Array = cfg.get_value("run", "hand_ids", [])
	var colors_value: Array = cfg.get_value("run", "colors", [])
	var history_value = cfg.get_value("run", "undo_history", [])
	var restored_dealer = DealerClass.new(0)
	for shape_id in hand_ids:
		if int(shape_id) < 0 or int(shape_id) >= restored_dealer.shapes.size():
			_restore_failed()
			return
	if colors_value.size() != 64:
		_restore_failed()
		return
	restored_dealer.rng.state = int(cfg.get_value("run", "rng_state", 0))
	var saved_board := int(cfg.get_value("run", "board", 0))
	var saved_score := int(cfg.get_value("run", "score", 0))
	var pending_score := int(cfg.get_value("run", "pending_score", 0))
	var saved_combo := int(cfg.get_value("run", "combo", 0))
	var saved_lives := clampi(int(cfg.get_value("run", "lives", MAX_LIVES)), 0, MAX_LIVES)
	var saved_undos := clampi(int(cfg.get_value("run", "undo_left", MAX_UNDOS)), 0, MAX_UNDOS)
	var saved_rerolls := clampi(int(cfg.get_value("run", "reroll_left", MAX_REROLLS)), 0, MAX_REROLLS)
	var saved_hand_used = cfg.get_value("run", "hand_used", [])
	_start_run(-1, false)
	dealer = restored_dealer
	board = saved_board
	colors = colors_value.duplicate()
	score = saved_score + pending_score
	display_score = float(score)
	combo = saved_combo
	lives = saved_lives
	undo_left = saved_undos
	reroll_left = saved_rerolls
	hand.clear()
	for shape_id in hand_ids:
		hand.append(dealer.shapes[int(shape_id)])
	hand_used = []
	for i in hand.size():
		hand_used.append(bool(saved_hand_used[i]) if saved_hand_used is Array and i < saved_hand_used.size() else false)
	undo_history.clear()
	if history_value is Array:
		for item in history_value:
			if not (item is Dictionary):
				continue
			var item_ids = item.get("hand_ids", [])
			if not (item_ids is Array):
				continue
			var restored_hand: Array = []
			var valid := true
			for shape_id in item_ids:
				if int(shape_id) < 0 or int(shape_id) >= dealer.shapes.size():
					valid = false
					break
				restored_hand.append(dealer.shapes[int(shape_id)])
			if not valid:
				continue
			var item_colors = item.get("colors", [])
			var item_used = item.get("hand_used", [])
			if not (item_colors is Array) or item_colors.size() != 64 or not (item_used is Array):
				continue
			undo_history.append({
				"board": int(item.get("board", 0)),
				"colors": item_colors.duplicate(),
				"score": int(item.get("score", 0)),
				"combo": int(item.get("combo", 0)),
				"hand": restored_hand,
				"hand_used": item_used.duplicate(),
				"wave_t": float(item.get("wave_t", 1.0)),
				"rng_state": int(item.get("rng_state", 0)),
			})
	wave_t = 1.0
	game_over = false
	overlay_mode = ""
	overlay_t = 0.0
	level_mode = false
	current_level = -1
	_free_run_active = true
	_has_saved_run = true
	if score > best:
		best = score
	_save_progress()
	_save_saved_run(false)

func _restore_level_run() -> void:
	var state := _read_level_run_state()
	if state.is_empty():
		_has_saved_level = false
		_saved_level_index = -1
		_start_run(0, false, false)
		return
	var level_index := int(state.get("level", 0))
	_start_run(level_index, false, false)
	board = int(state.get("board", 0))
	colors = (state.get("colors", []) as Array).duplicate()
	score = int(state.get("score", 0))
	display_score = float(score)
	combo = int(state.get("combo", 0))
	hand = (state.get("hand", []) as Array).duplicate(true)
	hand_used = (state.get("hand_used", []) as Array).duplicate()
	dealer.rng.state = int(state.get("rng_state", 0))
	lives = clampi(int(state.get("lives", MAX_LIVES)), 0, MAX_LIVES)
	undo_left = clampi(int(state.get("undo_left", MAX_UNDOS)), 0, MAX_UNDOS)
	reroll_left = clampi(int(state.get("reroll_left", MAX_REROLLS)), 0, MAX_REROLLS)
	level_type = str(state.get("level_type", level_type))
	level_picture_deck = (state.get("level_picture_deck", []) as Array).duplicate(true)
	level_picture_strict = bool(state.get("level_picture_strict", level_picture_strict))
	level_picture_fill = int(state.get("level_picture_fill", level_picture_fill))
	level_picture_wrong_mask = int(state.get("level_picture_wrong_mask", 0))
	level_gems = (state.get("level_gems", []) as Array).duplicate()
	level_targets = (state.get("level_targets", []) as Array).duplicate()
	level_collected = (state.get("level_collected", []) as Array).duplicate()
	level_moves = int(state.get("level_moves", 0))
	level_moves_max = int(state.get("level_moves_max", level_moves))
	level_boss_hp = int(state.get("level_boss_hp", 0))
	level_boss_max_hp = int(state.get("level_boss_max_hp", level_boss_hp))
	level_boss_color = str(state.get("level_boss_color", ""))
	level_boss_throw = maxi(1, int(state.get("level_boss_throw", 1)))
	level_boss_stun = int(state.get("level_boss_stun", 0))
	level_boss_active = bool(state.get("level_boss_active", false))
	level_boss_intro_after = maxi(1, int(state.get("level_boss_intro_after", 3)))
	level_boss_intro_moves = int(state.get("level_boss_intro_moves", 0))
	boss_cells = int(state.get("boss_cells", 0))
	undo_history = (state.get("undo_history", []) as Array).duplicate(true)
	level_boss_intro_active = false
	level_boss_intro_t = 0.0
	level_boss_slam_done = false
	level_boss_cast_t = 0.0
	level_boss_hit_t = 0.0
	level_boss_pain_t = 0.0
	level_boss_knock_vec = Vector2.ZERO
	level_boss_knock_t = 0.0
	boss_pending_mask = 0
	wave_t = 1.0
	game_over = false
	overlay_mode = ""
	overlay_t = 0.0
	level_ending = false
	level_end_win = false
	level_end_reason = ""
	level_end_delay = 0.0
	level_fail_reason = ""
	drag_index = -1
	_has_saved_level = true
	_saved_level_index = level_index
	_free_run_active = false

func _restore_failed() -> void:
	_clear_saved_run(false)
	_start_run(-1, false)

func _open_levels() -> void:
	_sfx("pick")
	levels_scroll = 0.0
	_levels_drag_active = false
	_levels_press_index = -1
	_update_levels_scroll_limits()
	_transition_to(Screen.LEVELS)

func _level_tile_rect(index: int) -> Rect2:
	return Rect2(
		LEVEL_GRID_ORIGIN + Vector2(index % LEVEL_GRID_COLS, index / LEVEL_GRID_COLS) * LEVEL_TILE_STEP - Vector2(0.0, levels_scroll),
		LEVEL_TILE_SIZE
	)

func _levels_viewport_rect() -> Rect2:
	var top := LEVEL_GRID_ORIGIN.y - 4.0
	var bottom := H
	if R_LEVELS_BACK.size.y > 0.0:
		bottom = minf(bottom, R_LEVELS_BACK.position.y - 10.0)
	return Rect2(0.0, top, W, maxf(1.0, bottom - top))

func _levels_content_bottom() -> float:
	var rows := int(ceil(float(LEVEL_COUNT) / float(maxi(LEVEL_GRID_COLS, 1))))
	return LEVEL_GRID_ORIGIN.y + float(maxi(rows - 1, 0)) * LEVEL_TILE_STEP.y + LEVEL_TILE_SIZE.y

func _update_levels_scroll_limits() -> void:
	levels_scroll_max = maxf(0.0, _levels_content_bottom() - _levels_viewport_rect().end.y)
	levels_scroll = clampf(levels_scroll, 0.0, levels_scroll_max)

func _levels_tile_at(pos: Vector2) -> int:
	for i in LEVEL_COUNT:
		if _level_tile_rect(i).has_point(pos):
			return i
	return -1

func _levels_drag_to(y: float) -> void:
	_update_levels_scroll_limits()
	var dy := y - _levels_drag_start_y
	if not _levels_drag_moved:
		if absf(dy) <= 10.0:
			return
		_levels_drag_moved = true
	levels_scroll = clampf(_levels_drag_start_scroll - dy, 0.0, levels_scroll_max)
	queue_redraw()

func _levels_wheel(dir: int) -> void:
	if screen != Screen.LEVELS:
		return
	_update_levels_scroll_limits()
	levels_scroll = clampf(levels_scroll + float(dir) * 140.0, 0.0, levels_scroll_max)
	queue_redraw()

func _level_start_pressed(index: int) -> void:
	if transitioning:
		return
	if index < 0 or index >= LEVEL_COUNT:
		return
	if index > level_progress:
		_sfx("pick")
		_show_notice(_t("level_unlock_hint"))
		return
	if _has_saved_level and _saved_level_index == index:
		_continue_level_pressed()
		return
	_sfx("pick")
	_transition_to(Screen.GAME, Callable(_start_run).bind(index))

func _open_settings() -> void:
	_sfx("pick")
	settings_return = screen
	dealer_info_mode = ""
	_save_progress()
	_transition_to(Screen.SETTINGS)

func _close_settings() -> void:
	_sfx("pick")
	dealer_info_mode = ""
	if auth_login_active:
		_auth_cancel_login()
	_save_progress()
	_transition_to(settings_return)

func _to_menu() -> void:
	_sfx("pick")
	if auth_login_active:
		_auth_cancel_login()
	_transition_to(Screen.MENU, Callable(_leave_game))

func _to_levels() -> void:
	_sfx("pick")
	if auth_login_active:
		_auth_cancel_login()
	levels_scroll = 0.0
	_levels_drag_active = false
	_levels_press_index = -1
	_update_levels_scroll_limits()
	_transition_to(Screen.LEVELS, Callable(_leave_game))


func _input(event: InputEvent) -> void:
	if _shot_mode:
		return
	if event is InputEventScreenTouch:
		var tap := _stage_pos(event.position)
		if event.pressed:
			if _touch_index == -1:
				_touch_index = event.index
				mouse_pos = tap
				_on_press(mouse_pos)
		elif event.index == _touch_index:
			_touch_index = -1
			mouse_pos = tap
			_on_release(mouse_pos)
		return
	if event is InputEventScreenDrag:
		if event.index == _touch_index:
			var drag_pos := _stage_pos(event.position)
			mouse_pos = drag_pos
			if dragging_slider >= 0:
				_drag_slider(drag_pos.x)
			elif screen == Screen.LEVELS and _levels_drag_active:
				_levels_drag_to(drag_pos.y)
		return
	if event is InputEventMouseMotion:
		var move_pos := _stage_pos(event.position)
		mouse_pos = move_pos
		if dragging_slider >= 0:
			_drag_slider(move_pos.x)
		elif screen == Screen.LEVELS and _levels_drag_active and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_levels_drag_to(move_pos.y)
		return
	if event is InputEventMouseButton:
		if event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_DOWN or event.button_index == MOUSE_BUTTON_WHEEL_UP):
			_levels_wheel(1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			mouse_pos = _stage_pos(event.position)
			if event.pressed:
				_on_press(mouse_pos)
			else:
				_on_release(mouse_pos)
			return
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var window := get_window()
		if window.mode == Window.MODE_FULLSCREEN or window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
			window.mode = Window.MODE_WINDOWED
		else:
			window.mode = Window.MODE_FULLSCREEN

func _on_press(pos: Vector2) -> void:
	if update_dialog != "":
		_update_dialog_press(pos)
		return
	if _update_reminder_can_show() and R_UPDATE_REMINDER.has_point(pos):
		_sfx("pick")
		_update_open_prompt()
		return
	if transitioning:
		return
	if screen == Screen.MENU:
		if R_MENU_PLAY.has_point(pos):
			if _has_saved_level:
				_continue_level_pressed()
			elif _has_saved_run:
				_continue_pressed()
			else:
				_play_pressed()
		elif (_has_saved_level or _has_saved_run) and _menu_secondary_rect().has_point(pos):
			if _menu_both_saves():
				_continue_pressed()
			else:
				_play_pressed()
		elif _menu_both_saves() and _menu_tertiary_rect().has_point(pos):
			_play_pressed()
		elif _menu_tasks_rect().has_point(pos):
			_open_levels()
		elif _menu_settings_rect().has_point(pos) or R_GEAR.has_point(pos):
			_open_settings()
		return
	if screen == Screen.LEVELS:
		if R_LEVELS_BACK.has_point(pos):
			_to_menu()
			return
		if _levels_viewport_rect().has_point(pos):
			_levels_drag_active = true
			_levels_drag_moved = false
			_levels_drag_start_y = pos.y
			_levels_drag_start_scroll = levels_scroll
			_levels_press_index = _levels_tile_at(pos)
		return
	if screen == Screen.SETTINGS:
		if dealer_info_mode != "":
			if R_DEALER_INFO_CLOSE.has_point(pos) or not R_DEALER_INFO_PANEL.has_point(pos):
				dealer_info_mode = ""
				_sfx("pick")
			return
		if R_SETTINGS_BACK.has_point(pos):
			_close_settings()
		elif R_SETTINGS_TASKS.has_point(pos):
			_to_levels()
		elif R_SETTINGS_MENU.has_point(pos):
			_to_menu()
		elif R_TAB_AUDIO.has_point(pos):
			settings_tab = 0
			_sfx("pick")
		elif R_TAB_SKINS.has_point(pos):
			settings_tab = 1
			_sfx("pick")
		elif R_TAB_ACCOUNT.has_point(pos):
			settings_tab = 2
			_sfx("pick")
			_account_open_tab()
		elif R_TAB_DEALER.has_point(pos):
			settings_tab = 3
			_sfx("pick")
		elif R_TAB_LANGUAGE.has_point(pos):
			settings_tab = 4
			_sfx("pick")
		elif settings_tab == 0:
			if R_MUSIC_PREV.has_point(pos):
				_cycle_music_track(-1)
			elif R_MUSIC_NEXT.has_point(pos):
				_cycle_music_track(1)
			elif R_MUSIC_CUSTOM.has_point(pos):
				_sfx("pick")
				_pick_music_file()
			elif R_NARRATOR.has_point(pos):
				_toggle_narrator()
			elif R_VIBRATION.has_point(pos):
				_toggle_vibration()
			elif R_MUSIC_TRACK.grow(24).has_point(pos):
				dragging_slider = 0
				_drag_slider(pos.x)
				_sfx("pick")
			elif R_SFX_TRACK.grow(24).has_point(pos):
				dragging_slider = 1
				_drag_slider(pos.x)
				_sfx("pick")
		elif settings_tab == 1:
			if R_SKIN_LEFT.has_point(pos):
				_cycle_skin(-1)
			elif R_SKIN_RIGHT.has_point(pos):
				_cycle_skin(1)
			elif R_SKIN_UPLOAD.has_point(pos):
				_sfx("pick")
				_pick_skin_file()
		elif settings_tab == 2:
			if auth_login_active:
				if R_AUTH_OPEN.has_point(pos):
					_sfx("pick")
					_open_auth_browser()
				elif R_AUTH_CANCEL.has_point(pos):
					_sfx("pick")
					_auth_cancel_login()
			elif auth_token != "":
				if R_ACCOUNT_LOGOUT.has_point(pos):
					_sfx("pick")
					_auth_logout()
			else:
				if R_AUTH_GOOGLE.has_point(pos):
					_sfx("pick")
					_auth_login_start("google")
				elif R_AUTH_GITHUB.has_point(pos):
					_sfx("pick")
					_auth_login_start("github")
			if R_ACCOUNT_REPO.has_point(pos):
				_sfx("pick")
				_open_repo()
		elif settings_tab == 3:
			if R_DEALER_INFO_CLASSIC.has_point(pos):
				dealer_info_mode = "classic"
				_sfx("pick")
			elif R_DEALER_INFO_OLD.has_point(pos):
				dealer_info_mode = "old"
				_sfx("pick")
			elif R_DEALER_CLASSIC.has_point(pos):
				_set_dealer_mode("classic")
			elif R_DEALER_OLD.has_point(pos):
				_set_dealer_mode("old")
		elif settings_tab == 4:
			if R_LANG_AUTO.has_point(pos):
				_sfx("pick")
				_set_language_setting("auto")
			elif R_LANG_RU.has_point(pos):
				_sfx("pick")
				_set_language_setting("ru")
			elif R_LANG_EN.has_point(pos):
				_sfx("pick")
				_set_language_setting("en")
		return
	if level_mode and (level_ending or level_boss_intro_active):
		return
	if overlay_mode != "":
		if not game_over or overlay_t < 0.8:
			return
		if overlay_mode == "life":
			if R_OVER_PRIMARY_LOSS.has_point(pos):
				_sfx("pick")
				_use_life()
			elif R_OVER_SECONDARY_LOSS.has_point(pos):
				_sfx("pick")
				_open_final_overlay()
			elif R_OVER_REPORT.has_point(pos):
				_sfx("pick")
				_open_report()
		elif overlay_mode == "level_life":
			if R_OVER_PRIMARY_LOSS.has_point(pos):
				_sfx("pick")
				_use_level_life()
			elif R_OVER_SECONDARY_LOSS.has_point(pos):
				_sfx("pick")
				_open_level_lose_from_life()
			elif R_OVER_REPORT.has_point(pos):
				_sfx("pick")
				_open_report()
		elif overlay_mode == "level_win":
			if current_level >= LEVEL_COUNT - 1:
				if R_OVER_PRIMARY_FINAL.has_point(pos):
					_to_levels()
				elif R_OVER_SECONDARY_FINAL.has_point(pos):
					_to_menu()
			else:
				if R_OVER_PRIMARY_FINAL.has_point(pos):
					_next_level_pressed()
				elif R_OVER_SECONDARY_FINAL.has_point(pos):
					_to_levels()
		elif overlay_mode == "level_lose":
			if R_OVER_PRIMARY_LOSS.has_point(pos):
				_restart_run()
			elif R_OVER_SECONDARY_LOSS.has_point(pos):
				_to_levels()
			elif R_OVER_REPORT.has_point(pos):
				_sfx("pick")
				_open_report()
		elif overlay_mode == "report":
			if R_OVER_REPORT_BACK.has_point(pos):
				_close_report()
		else:
			if R_OVER_PRIMARY_LOSS.has_point(pos):
				_restart_run()
			elif R_OVER_SECONDARY_LOSS.has_point(pos):
				_to_menu()
			elif R_OVER_REPORT.has_point(pos):
				_sfx("pick")
				_open_report()
		return
	if fever_t > 0.0 or monster_event_active:
		return
	if reroll_phase != "":
		return
	if level_mode:
		if R_LEVEL_UNDO.has_point(pos):
			_try_undo()
			return
	else:
		if R_UNDO.has_point(pos):
			_try_undo()
			return
	if R_REROLL.has_point(pos):
		_try_reroll()
		return
	if R_GEAR.has_point(pos):
		_open_settings()
		return
	if drag_index >= 0:
		return
	for i in hand.size():
		if hand_used[i]:
			continue
		var p: Dictionary = hand[i]
		var center := _hand_slot_pos(i)
		var cell := _tray_cell_for_hand(hand)
		var rect := Rect2(center - Vector2(p.w, p.h) * cell * 0.5, Vector2(p.w, p.h) * cell).grow(_tray_hit_grow)
		if rect.has_point(pos):
			drag_index = i
			drag_pick = pos - center
			_sfx("pick")
			break

func _on_release(pos: Vector2) -> void:
	if update_dialog != "":
		return
	if dragging_slider >= 0:
		dragging_slider = -1
		_save_progress()
		return
	if screen == Screen.LEVELS:
		if _levels_drag_active:
			var idx := _levels_press_index
			var moved := _levels_drag_moved
			_levels_drag_active = false
			_levels_press_index = -1
			if not moved and idx >= 0 and _levels_viewport_rect().has_point(pos) and _level_tile_rect(idx).has_point(pos):
				_level_start_pressed(idx)
		return
	if screen != Screen.GAME or overlay_mode != "":
		return
	if level_mode and (level_ending or game_over or level_boss_intro_active):
		return
	if fever_t > 0.0 or monster_event_active:
		return
	if reroll_phase != "":
		return
	if drag_index < 0:
		return
	var idx := drag_index
	drag_index = -1
	var p: Dictionary = hand[idx]
	var center := pos - drag_pick + Vector2(0, -_drag_lift(p))
	var anchor := _drag_anchor(p, center)
	if _can_place(p, anchor):
		_place_piece(idx, anchor)

func _drag_anchor(piece: Dictionary, center: Vector2) -> Vector2i:
	var top_left := center - Vector2(piece.w, piece.h) * BOARD_CELL * 0.5
	var rel := (top_left - BOARD_ORIGIN) / BOARD_CELL
	return Vector2i(roundi(rel.x), roundi(rel.y))

func _drag_slider(x: float) -> void:
	var track := R_MUSIC_TRACK if dragging_slider == 0 else R_SFX_TRACK
	var v := clampf((x - track.position.x) / track.size.x, 0.0, 1.0)
	if dragging_slider == 0:
		music_volume = v
	else:
		sfx_volume = v
	_apply_audio()

func _cycle_skin(dir: int) -> void:
	skin_index = (skin_index + dir + SKINS.size()) % SKINS.size()
	_apply_skin()
	skin_pop_t = 0.0
	_sfx("pick")
	_save_progress()

func _toggle_vibration() -> void:
	vibration = not vibration
	_sfx("pick")
	_vibrate(15)
	_save_progress()

func _toggle_narrator() -> void:
	voice_enabled = not voice_enabled
	if not voice_enabled and voice_player:
		voice_player.stop()
	_sfx("pick")
	_save_progress()

func _set_dealer_mode(mode: String) -> void:
	if mode != "classic" and mode != "old":
		return
	if dealer_mode == mode:
		return
	dealer_mode = mode
	_sfx("pick")
	_save_progress()

func _show_notice(text: String) -> void:
	_notice_text = text
	_notice_t = 3.0
	queue_redraw()

func _ensure_picker_permissions() -> void:
	if OS.get_name() == "Android" and not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		await OS.request_permissions()

func _pick_music_file() -> void:
	if _file_dialog != null and is_instance_valid(_file_dialog):
		return
	await _ensure_picker_permissions()
	_show_file_dialog(true)

func _pick_skin_file() -> void:
	if _file_dialog != null and is_instance_valid(_file_dialog):
		return
	await _ensure_picker_permissions()
	_show_file_dialog(false)

func _show_file_dialog(for_music: bool) -> void:
	if _file_dialog != null and is_instance_valid(_file_dialog):
		return
	var dlg := FileDialog.new()
	_file_dialog = dlg
	dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.use_native_dialog = DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)
	dlg.title = _t("pick_music") if for_music else _t("pick_image")
	if for_music:
		dlg.filters = PackedStringArray(["*.ogg,*.mp3,*.wav;Audio;audio/ogg,audio/mpeg,audio/wav"])
		var music_dir := OS.get_system_dir(OS.SYSTEM_DIR_MUSIC)
		if music_dir != "":
			dlg.current_dir = music_dir
		dlg.file_selected.connect(_on_music_file_selected)
	else:
		dlg.filters = PackedStringArray(["*.png,*.jpg,*.jpeg,*.webp,*.bmp;Images;image/png,image/jpeg,image/webp,image/bmp"])
		var picture_dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
		if picture_dir != "":
			dlg.current_dir = picture_dir
		dlg.file_selected.connect(_on_image_file_selected)
	dlg.canceled.connect(_close_file_dialog)
	get_tree().root.add_child(dlg)
	dlg.popup_centered(Vector2i(920, 620))

func _close_file_dialog() -> void:
	if _file_dialog != null and is_instance_valid(_file_dialog):
		_file_dialog.queue_free()
	_file_dialog = null

func _save_custom_music(bytes: PackedByteArray, ext: String) -> bool:
	if not CUSTOM_MUSIC_EXTS.has(ext):
		return false
	var dir := DirAccess.open("user://")
	if dir != null:
		for e in CUSTOM_MUSIC_EXTS:
			dir.remove("custom_music.%s" % e)
	var f := FileAccess.open("%s.%s" % [CUSTOM_MUSIC_BASE, ext], FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bytes)
	f.close()
	return true

func _on_music_file_selected(path: String) -> void:
	var bytes := FileAccess.get_file_as_bytes(path)
	var loaded := _load_audio_from_bytes(bytes, path.get_extension())
	if loaded.is_empty() or not _save_custom_music(bytes, str(loaded.ext)):
		_show_notice(_t("music_error"))
		_close_file_dialog()
		return
	var track := {
		"id": "custom",
		"name": "My music",
		"name_ru": "Своя музыка",
		"stream": loaded.stream,
	}
	var idx := -1
	for i in MUSIC_TRACKS.size():
		if str(MUSIC_TRACKS[i].id) == "custom":
			idx = i
			break
	if idx < 0:
		MUSIC_TRACKS.append(track)
		idx = MUSIC_TRACKS.size() - 1
	else:
		MUSIC_TRACKS[idx] = track
	_set_music_track(idx)
	_show_notice(_t("music_loaded"))
	_close_file_dialog()

func _on_image_file_selected(path: String) -> void:
	var bytes := FileAccess.get_file_as_bytes(path)
	var img := _load_image_from_bytes(bytes, path.get_extension())
	if img == null or not _install_custom_skin(img, 256, true, true):
		_show_notice(_t("skin_error"))
		_close_file_dialog()
		return
	_save_progress()
	_show_notice(_t("skin_loaded"))
	_close_file_dialog()

func _provider_label(provider: String) -> String:
	if provider == "github":
		return "GitHub"
	if provider == "google":
		return "Google"
	return provider.capitalize()

func _api_request(method: int, path: String, payload = null, use_auth := true) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 15.0
	add_child(req)
	var headers := PackedStringArray(["Accept: application/json", "User-Agent: GlowBlocksGame/2.0"])
	if use_auth and auth_token != "":
		headers.append("Authorization: Bearer " + auth_token)
	var body := ""
	if payload != null:
		headers.append("Content-Type: application/json")
		body = JSON.stringify(payload)
	var err := req.request(api_base + path, headers, method, body)
	if err != OK:
		req.queue_free()
		return {"ok": false, "http_status": 0, "error": "local_request"}
	var result = await req.request_completed
	req.queue_free()
	var result_code: int = int(result[0])
	var status: int = int(result[1])
	var response_body: PackedByteArray = result[3]
	if result_code != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "http_status": 0, "error": "network"}
	var parsed = JSON.parse_string(response_body.get_string_from_utf8())
	if not (parsed is Dictionary):
		return {"ok": false, "http_status": status, "error": "bad_response"}
	if status < 200 or status >= 300:
		return {"ok": false, "http_status": status, "error": str(parsed.get("error", "http_error")), "data": parsed}
	parsed["ok"] = true
	parsed["http_status"] = status
	return parsed

func _version_is_newer(latest: String, current: String) -> bool:
	var a := latest.strip_edges().trim_prefix("v").split(".")
	var b := current.strip_edges().trim_prefix("v").split(".")
	for i in maxi(a.size(), b.size()):
		var av := int(a[i]) if i < a.size() else 0
		var bv := int(b[i]) if i < b.size() else 0
		if av != bv:
			return av > bv
	return false

func _update_platform() -> String:
	match OS.get_name():
		"Android":
			return "android"
		"Windows":
			return "windows"
	return ""

func _update_platform_supported() -> bool:
	return _update_platform() != ""

func _update_package_path() -> String:
	if _update_platform() == "android":
		return UPDATE_APK_PATH
	return UPDATE_WIN_PATH

func _update_package_for_platform(parsed: Dictionary, platform: String) -> Dictionary:
	if platform == "windows":
		return {
			"version": str(parsed.get("version", "")).strip_edges(),
			"url": str(parsed.get("windows_url", "")).strip_edges(),
			"size": int(parsed.get("windows_size", 0)),
			"sha256": str(parsed.get("windows_sha256", "")).strip_edges().to_lower(),
		}
	if platform == "android":
		return {
			"version": str(parsed.get("version", "")).strip_edges(),
			"url": str(parsed.get("apk_url", "")).strip_edges(),
			"size": int(parsed.get("size", parsed.get("apk_size", 0))),
			"sha256": str(parsed.get("sha256", parsed.get("apk_sha256", ""))).strip_edges().to_lower(),
		}
	return {}

func _update_check_start() -> void:
	if update_checked or update_checking:
		return
	var platform := _update_platform()
	if platform == "" and not update_force_check:
		return
	if platform == "windows" and OS.has_feature("editor") and not update_force_check:
		return
	update_checked = true
	update_checking = true
	update_current = str(ProjectSettings.get_setting("application/config/version", "0"))
	if update_local_override != "":
		update_current = update_local_override
	var req := HTTPRequest.new()
	req.timeout = 12.0
	add_child(req)
	var headers := PackedStringArray(["Accept: application/json", "Cache-Control: no-cache", "User-Agent: GlowBlocksGame/3.2"])
	var err := req.request(update_check_url, headers)
	if err != OK:
		req.queue_free()
		update_checking = false
		return
	var result = await req.request_completed
	req.queue_free()
	update_checking = false
	if int(result[0]) != HTTPRequest.RESULT_SUCCESS:
		return
	var status := int(result[1])
	if status < 200 or status >= 300:
		return
	var response_body: PackedByteArray = result[3]
	var parsed = JSON.parse_string(response_body.get_string_from_utf8())
	if not (parsed is Dictionary):
		return
	var selected := _update_package_for_platform(parsed, platform if platform != "" else "android")
	var latest := str(selected.get("version", ""))
	var package_url := str(selected.get("url", ""))
	var sha := str(selected.get("sha256", ""))
	if latest == "" or package_url == "" or sha == "":
		return
	if not _version_is_newer(latest, update_current):
		return
	if not package_url.begins_with("https://") and not update_force_check:
		return
	update_available = true
	update_version = latest
	update_package_url = package_url
	update_package_size = int(selected.get("size", 0))
	update_package_sha256 = sha
	_update_show_prompt_or_queue()

func _update_prompt_safe() -> bool:
	if transitioning:
		return false
	if screen == Screen.GAME:
		if game_over or overlay_mode != "" or level_boss_intro_active or level_ending or monster_event_active or fever_t > 0.0:
			return false
	return true

func _update_show_prompt_or_queue() -> void:
	if _update_prompt_safe():
		update_prompt_pending = false
		_update_open_prompt()
	else:
		update_prompt_pending = true

func _update_open_prompt() -> void:
	if not update_available:
		return
	update_prompt_pending = false
	update_dialog = "prompt"
	update_reminder_visible = true
	update_error = ""
	drag_index = -1
	dragging_slider = -1
	queue_redraw()
	if update_debug_stay:
		_update_stay()
	elif update_debug_download:
		_update_start_download()

func _update_stay() -> void:
	update_dialog = ""
	update_prompt_pending = false
	update_reminder_visible = update_available
	update_progress = 0.0
	update_error = ""
	queue_redraw()

func _update_reminder_can_show() -> bool:
	if not update_available or not update_reminder_visible or update_dialog != "":
		return false
	if monster_event_active or fever_t > 0.0:
		return false
	if transitioning:
		return false
	if screen == Screen.GAME:
		if game_over or overlay_mode != "" or level_boss_intro_active or level_ending:
			return false
	return true

func _update_package_abs_path() -> String:
	return ProjectSettings.globalize_path(_update_package_path())

func _update_remove_package() -> void:
	var path := _update_package_abs_path()
	if FileAccess.file_exists(_update_package_path()):
		DirAccess.remove_absolute(path)

func _update_drop_request(cancel: bool = false) -> void:
	if update_download_request != null:
		if is_instance_valid(update_download_request):
			if cancel:
				update_download_request.cancel_request()
			update_download_request.queue_free()
		update_download_request = null
	update_downloading = false

func _update_start_download() -> void:
	if not update_available or update_package_url == "" or update_downloading:
		return
	_update_remove_package()
	update_dialog = "downloading"
	update_progress = 0.0
	update_error = ""
	var req := HTTPRequest.new()
	req.timeout = 0.0
	req.download_chunk_size = 65536
	req.download_file = _update_package_abs_path()
	add_child(req)
	update_download_request = req
	update_downloading = true
	req.request_completed.connect(_on_update_download_completed)
	var err := req.request(update_package_url)
	if err != OK:
		_update_drop_request()
		_update_fail("request")
		return
	queue_redraw()

func _update_sha256_file(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var ctx := HashingContext.new()
	if ctx.start(HashingContext.HASH_SHA256) != OK:
		f.close()
		return ""
	while not f.eof_reached():
		var chunk := f.get_buffer(262144)
		if chunk.size() == 0:
			break
		ctx.update(chunk)
	f.close()
	return ctx.finish().hex_encode()

func _update_file_size(path: String) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var size := f.get_length()
	f.close()
	return size

func _on_update_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	if not update_downloading:
		return
	_update_drop_request()
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		_update_fail("network")
		return
	var path := _update_package_abs_path()
	var size := _update_file_size(path)
	if size <= 0:
		_update_fail("file")
		return
	if update_package_size > 0 and size != update_package_size:
		_update_fail("size")
		return
	var sha := _update_sha256_file(path)
	if sha == "" or sha != update_package_sha256:
		_update_fail("hash")
		return
	update_progress = 1.0
	_update_launch_installer()

func _update_fail(reason: String = "") -> void:
	update_error = reason
	update_dialog = "failed"
	update_downloading = false
	update_progress = 0.0
	_update_remove_package()
	queue_redraw()

func _update_cancel_download() -> void:
	_update_drop_request(true)
	_update_remove_package()
	update_dialog = ""
	update_progress = 0.0
	update_error = ""
	update_reminder_visible = update_available
	queue_redraw()

func _update_launch_installer() -> void:
	var path := _update_package_abs_path()
	if not FileAccess.file_exists(_update_package_path()):
		_update_fail("file")
		return
	if update_debug_download_only:
		var verified_size := _update_file_size(path)
		print("UPDATETEST download ok size=%d" % verified_size)
		update_dialog = ""
		update_progress = 0.0
		update_reminder_visible = update_available
		queue_redraw()
		return
	if OS.get_name() == "Windows":
		if _update_start_windows_apply(path):
			update_dialog = ""
			update_progress = 0.0
			queue_redraw()
			if not _no_persist:
				_notification(NOTIFICATION_WM_CLOSE_REQUEST)
			get_tree().quit()
			return
		var win_fallback := OS.shell_open(update_package_url)
		if win_fallback == OK:
			update_dialog = ""
			update_progress = 0.0
			update_reminder_visible = update_available
			queue_redraw()
			return
		_update_fail("installer")
		return
	var err := OS.shell_open(path)
	if err == OK:
		update_dialog = ""
		update_progress = 0.0
		update_reminder_visible = update_available
		queue_redraw()
		return
	var fallback := OS.shell_open(update_package_url)
	if fallback == OK:
		update_dialog = ""
		update_progress = 0.0
		update_reminder_visible = update_available
		queue_redraw()
		return
	_update_fail("installer")

func _update_start_windows_apply(download_path: String) -> bool:
	if OS.has_feature("editor"):
		return false
	var target := OS.get_executable_path()
	if target == "" or download_path == "":
		return false
	var lines := PackedStringArray([
		"param(",
		"    [int]$GamePid,",
		"    [string]$Source,",
		"    [string]$Target",
		")",
		"$tries = 0",
		"while ((Get-Process -Id $GamePid -ErrorAction SilentlyContinue) -and ($tries -lt 300)) {",
		"    Start-Sleep -Milliseconds 200",
		"    $tries++",
		"}",
		"$copied = $false",
		"for ($i = 0; $i -lt 40; $i++) {",
		"    try {",
		"        Copy-Item -LiteralPath $Source -Destination $Target -Force -ErrorAction Stop",
		"        $copied = $true",
		"        break",
		"    } catch {",
		"        Start-Sleep -Milliseconds 500",
		"    }",
		"}",
		"if ($copied) {",
		"    Start-Process -FilePath $Target",
		"    Remove-Item -LiteralPath $Source -Force -ErrorAction SilentlyContinue",
		"} else {",
		"    Start-Process -FilePath $Source",
		"}",
		"Remove-Item -LiteralPath $MyInvocation.MyCommand.Path -Force -ErrorAction SilentlyContinue",
	])
	var f := FileAccess.open(UPDATE_WIN_SCRIPT_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string("\n".join(lines))
	f.close()
	var args := PackedStringArray([
		"-NoProfile",
		"-ExecutionPolicy", "Bypass",
		"-WindowStyle", "Hidden",
		"-File", ProjectSettings.globalize_path(UPDATE_WIN_SCRIPT_PATH),
		"-GamePid", str(OS.get_process_id()),
		"-Source", download_path,
		"-Target", target,
	])
	var pid := OS.create_process("powershell.exe", args)
	return pid > 0

func _update_dialog_press(pos: Vector2) -> void:
	if update_dialog == "downloading":
		if R_UPDATE_CANCEL.has_point(pos):
			_sfx("pick")
			_update_cancel_download()
		return
	if update_dialog == "prompt" or update_dialog == "failed":
		if R_UPDATE_PRIMARY.has_point(pos):
			_sfx("pick")
			_update_start_download()
		elif R_UPDATE_SECONDARY.has_point(pos):
			_sfx("pick")
			_update_stay()

func _auth_refresh_providers() -> void:
	var res = await _api_request(HTTPClient.METHOD_GET, "/auth/providers", null, false)
	if res.ok:
		var listed = res.get("providers", [])
		auth_providers = listed if listed is Array else []
		auth_providers_loaded = true
		auth_server_ok = true
	else:
		auth_providers_loaded = true
		auth_server_ok = false
	queue_redraw()

func _account_bootstrap() -> void:
	if _no_persist:
		return
	_auth_refresh_providers()
	if auth_token != "":
		_auth_me()

func _account_open_tab() -> void:
	if _no_persist:
		return
	_auth_refresh_providers()
	if auth_token != "":
		_auth_me(false)

func _apply_account(account: Dictionary) -> void:
	auth_provider = str(account.get("provider", ""))
	auth_login = str(account.get("login", ""))
	auth_name = str(account.get("display_name", auth_login))
	auth_account_id = int(account.get("id", 0))

func _auth_me(sync_after := true) -> void:
	if auth_token == "" or auth_me_running:
		return
	auth_me_running = true
	var res = await _api_request(HTTPClient.METHOD_GET, "/auth/me")
	auth_me_running = false
	if res.ok:
		_apply_account(res.get("account", {}))
		_apply_remote_progress(res)
		_reconcile_cloud_run(res)
		auth_sync_failed = false
		_save_progress()
		queue_redraw()
		if sync_after or cloud_run_dirty or auth_progress_dirty:
			_sync_progress(false)
	elif int(res.get("http_status", 0)) == 401:
		_clear_auth()
		_show_notice(_t("session_expired"))
	else:
		auth_sync_failed = true
	queue_redraw()

func _clear_auth() -> void:
	auth_token = ""
	auth_provider = ""
	auth_name = ""
	auth_login = ""
	auth_account_id = 0
	auth_remote_best = -1
	auth_remote_level = -1
	auth_loading = false
	auth_sync_failed = false
	_save_progress()
	queue_redraw()

func _auth_login_start(provider: String) -> void:
	if auth_login_active or auth_loading or auth_token != "":
		return
	if auth_providers_loaded:
		if not auth_server_ok:
			_show_notice(_t("login_no_server"))
			return
		if not auth_providers.has(provider):
			_show_notice(_t("login_unavailable") % _provider_label(provider))
			return
	auth_loading = true
	queue_redraw()
	var res = await _api_request(HTTPClient.METHOD_POST, "/auth/%s/start" % provider, {}, false)
	auth_loading = false
	if not res.ok:
		if str(res.get("error", "")) == "provider_not_configured":
			_show_notice(_t("login_unavailable") % _provider_label(provider))
		elif int(res.get("http_status", 0)) == 0:
			_show_notice(_t("login_no_server"))
		else:
			_show_notice(_t("login_error"))
		_auth_refresh_providers()
		queue_redraw()
		return
	auth_login_active = true
	auth_login_provider = provider
	auth_login_id = str(res.get("login_id", ""))
	auth_user_code = str(res.get("user_code", ""))
	auth_verification_uri = str(res.get("verification_uri", ""))
	auth_login_interval = maxf(1.0, float(res.get("interval", 5)))
	auth_login_expires_at = Time.get_unix_time_from_system() + float(res.get("expires_in", 900))
	auth_login_generation += 1
	DisplayServer.clipboard_set(auth_user_code)
	queue_redraw()
	_open_auth_browser()
	_show_notice(_t("login_copied"))
	_poll_auth_login(auth_login_generation)

func _open_auth_browser() -> void:
	if auth_verification_uri != "":
		OS.shell_open(auth_verification_uri)

func _poll_auth_login(generation: int) -> void:
	while auth_login_active and generation == auth_login_generation:
		if Time.get_unix_time_from_system() >= auth_login_expires_at:
			_fail_auth_login(_t("login_expired"))
			return
		await get_tree().create_timer(maxf(1.0, auth_login_interval)).timeout
		if not auth_login_active or generation != auth_login_generation:
			return
		var res = await _api_request(HTTPClient.METHOD_GET, "/auth/poll/" + auth_login_id, null, false)
		if not auth_login_active or generation != auth_login_generation:
			return
		if not res.ok:
			if int(res.get("http_status", 0)) == 0:
				_fail_auth_login(_t("login_no_server"))
			else:
				_fail_auth_login(_t("login_error"))
			return
		var status := str(res.get("status", ""))
		if status == "pending":
			if res.has("interval"):
				auth_login_interval = maxf(1.0, float(res.get("interval", auth_login_interval)))
			queue_redraw()
			continue
		if status == "ok":
			var token_value := str(res.get("token", ""))
			if token_value == "":
				_fail_auth_login(_t("login_error"))
				return
			auth_login_generation += 1
			auth_login_active = false
			auth_token = token_value
			auth_loading = false
			_apply_account(res.get("account", {}))
			_clear_login_code()
			_save_progress()
			_show_notice(_t("login_success"))
			_sync_progress(false)
			queue_redraw()
			return
		var error := str(res.get("error", ""))
		var message := _t("login_error")
		if error == "expired_token":
			message = _t("login_expired")
		elif error == "access_denied":
			message = _t("login_denied")
		elif error == "provider_not_configured":
			message = _t("login_no_providers")
		_fail_auth_login(message)
		return

func _clear_login_code() -> void:
	auth_login_id = ""
	auth_user_code = ""
	auth_verification_uri = ""
	auth_login_provider = ""

func _fail_auth_login(message: String) -> void:
	auth_login_generation += 1
	auth_login_active = false
	auth_loading = false
	_clear_login_code()
	_show_notice(message)
	queue_redraw()

func _auth_cancel_login() -> void:
	if not auth_login_active and not auth_loading:
		return
	auth_login_generation += 1
	auth_login_active = false
	auth_loading = false
	_clear_login_code()
	queue_redraw()

func _auth_logout() -> void:
	if auth_token == "" or auth_loading:
		return
	auth_loading = true
	queue_redraw()
	await _api_request(HTTPClient.METHOD_POST, "/auth/logout", {}, true)
	auth_loading = false
	_clear_auth()
	_show_notice(_t("logout_done"))
	queue_redraw()

func _apply_remote_progress(res: Dictionary) -> bool:
	var changed := false
	if res.has("best"):
		auth_remote_best = int(res.get("best", auth_remote_best))
		if auth_remote_best > best:
			best = auth_remote_best
			changed = true
	if res.has("level_progress"):
		var remote_level := clampi(int(res.get("level_progress", level_progress)), 0, LEVEL_COUNT)
		remote_level = _migrate_level_progress(remote_level, int(res.get("level_structure", 3)))
		remote_level = clampi(remote_level, 0, LEVEL_COUNT)
		auth_remote_level = remote_level
		if remote_level > level_progress:
			level_progress = remote_level
			changed = true
	return changed

func _can_apply_cloud_run() -> bool:
	return not (_free_run_active and not level_mode and not game_over)

func _apply_cloud_run_state(raw_run, saved_at: float) -> bool:
	if _no_persist:
		return false
	var no_run: bool = raw_run == null or (raw_run is Dictionary and raw_run.is_empty())
	if no_run:
		_delete_run_file()
		_has_saved_run = false
	else:
		var state := _normalize_remote_run_state(raw_run)
		if state.is_empty():
			return false
		state["saved_at"] = saved_at
		if not _write_run_state_cfg(state):
			return false
		_has_saved_run = true
	cloud_run_saved_at = maxf(saved_at, cloud_run_saved_at)
	cloud_run_dirty = false
	_auto_sync_debounce = 0.0
	_auto_sync_dirty_age = 0.0
	_save_cloud_meta()
	queue_redraw()
	return true

func _queue_run_upload(delay := 0.2) -> void:
	cloud_run_dirty = true
	_auto_sync_debounce = minf(_auto_sync_debounce, delay)
	_auto_sync_dirty_age = 0.0
	_save_cloud_meta()

func _reconcile_cloud_run(res: Dictionary, sent_run := false, sent_saved_at := 0.0) -> void:
	var remote_at := maxf(0.0, float(res.get("run_saved_at", 0.0)))
	var remote_run = res.get("run", null)
	var applied := sent_run and bool(res.get("run_applied", false))
	var local_changed_during := sent_run and cloud_run_saved_at > sent_saved_at + 0.0005
	if applied and not local_changed_during:
		cloud_run_saved_at = maxf(cloud_run_saved_at, remote_at)
		cloud_run_dirty = false
		_auto_sync_debounce = 0.0
		_auto_sync_dirty_age = 0.0
		_save_cloud_meta()
		return
	if local_changed_during:
		return
	var eps := 0.0005
	if remote_at > cloud_run_saved_at + eps:
		if _can_apply_cloud_run():
			_apply_cloud_run_state(remote_run, remote_at)
		return
	if remote_at < cloud_run_saved_at - eps:
		if _has_saved_run or cloud_run_dirty:
			_queue_run_upload(0.2)
		return
	if _local_cloud_run_matches(remote_run):
		cloud_run_saved_at = maxf(cloud_run_saved_at, remote_at)
		cloud_run_dirty = false
		_auto_sync_debounce = 0.0
		_auto_sync_dirty_age = 0.0
		_save_cloud_meta()
		return
	if _can_apply_cloud_run():
		_apply_cloud_run_state(remote_run, remote_at)

func _auto_sync_tick(delta: float) -> void:
	if _no_persist or auth_token == "" or auth_login_active or auth_loading:
		return
	if auth_syncing or auth_me_running:
		return
	if cloud_run_dirty or auth_progress_dirty:
		_auto_sync_debounce = maxf(0.0, _auto_sync_debounce - delta)
		_auto_sync_dirty_age += delta
		_auto_sync_poll_timer = AUTO_SYNC_POLL
		if _auto_sync_debounce <= 0.0 or _auto_sync_dirty_age >= AUTO_SYNC_MAX_DELAY:
			_auto_sync_dirty_age = 0.0
			_sync_progress(false)
		return
	_auto_sync_poll_timer = maxf(0.0, _auto_sync_poll_timer - delta)
	if _auto_sync_poll_timer <= 0.0:
		_auto_sync_poll_timer = AUTO_SYNC_POLL
		_auth_me(false)

func _sync_progress(show_notice := true) -> bool:
	if auth_token == "":
		return false
	auth_progress_dirty = true
	if auth_syncing:
		_auto_sync_debounce = minf(_auto_sync_debounce, 0.4)
		return false
	auth_syncing = true
	auth_progress_dirty = false
	_auto_sync_dirty_age = 0.0
	var sent_best := best
	var sent_level := level_progress
	var sent_run := cloud_run_dirty
	var sent_run_at := cloud_run_saved_at
	var payload := {
		"best": sent_best,
		"level_progress": sent_level,
		"level_structure": 4,
	}
	if sent_run:
		var run_value = _local_cloud_run_state()
		if run_value != null:
			run_value = _encode_cloud_run_state(run_value)
		payload["run"] = run_value
		payload["run_saved_at"] = sent_run_at
	queue_redraw()
	var res = await _api_request(HTTPClient.METHOD_POST, "/sync", payload)
	auth_syncing = false
	if res.ok:
		var local_progress_changed := best != sent_best or level_progress != sent_level
		var progress_changed := _apply_remote_progress(res)
		_reconcile_cloud_run(res, sent_run, sent_run_at)
		auth_progress_dirty = local_progress_changed
		auth_sync_failed = false
		if progress_changed or local_progress_changed:
			_save_progress()
		if show_notice:
			_show_notice(_t("sync_ok"))
	else:
		auth_progress_dirty = true
		auth_sync_failed = true
		if int(res.get("http_status", 0)) == 401:
			_clear_auth()
			_show_notice(_t("session_expired"))
		elif show_notice:
			_show_notice(_t("sync_error"))
	_auto_sync_poll_timer = AUTO_SYNC_POLL
	if auth_progress_dirty or cloud_run_dirty:
		if not res.ok:
			_auto_sync_debounce = AUTO_SYNC_RETRY
		else:
			_auto_sync_debounce = minf(_auto_sync_debounce, 0.4)
	queue_redraw()
	return bool(res.ok)

func _open_repo() -> void:
	OS.shell_open(REPO_URL)


func _burst(cells: Array, cis: Array) -> void:
	var sk: Dictionary = SKINS[skin_index]
	for k in cells.size():
		var idx: int = cells[k]
		var ci: int = int(cis[k]) % COLOR_COUNT
		var col: Color = sk.blocks[ci]
		var center := BOARD_ORIGIN + Vector2(float(idx % 8) + 0.5, float(idx / 8) + 0.5) * BOARD_CELL
		for j in 5:
			var ang := -PI * 0.5 + randf_range(-1.25, 1.25)
			var spd := randf_range(120.0, 330.0)
			chips.append({
				"p": center + Vector2(randf_range(-16.0, 16.0), randf_range(-16.0, 16.0)),
				"v": Vector2(cos(ang), sin(ang)) * spd,
				"ci": ci,
				"size": randf_range(15.0, 27.0),
				"rot": randf() * TAU,
				"spin": randf_range(-7.0, 7.0),
				"life": randf_range(0.55, 0.9),
				"max": 0.9,
			})
		for j in 4:
			var ang2 := randf() * TAU
			var spd2 := randf_range(50.0, 180.0)
			sparks.append({
				"p": center + Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0)),
				"v": Vector2(cos(ang2), sin(ang2)) * spd2 + Vector2(0, -40),
				"c": col.lightened(randf_range(0.0, 0.35)),
				"life": randf_range(0.3, 0.55),
				"max": 0.55,
				"size": randf_range(6.0, 12.0),
			})

func _spawn_line_fx(full: int) -> void:
	for y in 8:
		var row: int = 0xFF << (y * 8)
		if (full & row) == row:
			line_fx.append({"row": y, "col": -1, "t": 0.0, "dur": 0.46})
	for x in 8:
		var col: int = DealerClass.COL0 << x
		if (full & col) == col:
			line_fx.append({"row": -1, "col": x, "t": 0.0, "dur": 0.46})

func _spawn_rainbow_spark() -> void:
	var center := _callout_center
	if screen == Screen.GAME:
		var board_center := BOARD_ORIGIN + Vector2(4.0, 4.0) * BOARD_CELL
		var from_board := randf() < 0.65
		center = board_center if from_board else _callout_center
	else:
		center = Vector2(360.0, 600.0)
	var spread := randf_range(120.0, 320.0)
	var ang := randf() * TAU
	var col := Color.from_hsv(randf(), 0.82, 1.0)
	sparks.append({
		"p": center + Vector2(cos(ang), sin(ang)) * randf_range(10.0, spread),
		"v": Vector2(cos(ang), sin(ang)) * randf_range(80.0, 340.0) + Vector2(0, -130.0),
		"c": col,
		"life": randf_range(0.5, 1.0),
		"max": 1.0,
		"size": randf_range(10.0, 24.0),
	})

func _ease_out_cubic(t: float) -> float:
	var x := clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - x, 3.0)

func _ease_out_back(t: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var x := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + c3 * x * x * x + c1 * x * x

func _a(col: Color, alpha: float) -> Color:
	return Color(col.r, col.g, col.b, col.a * alpha)

func _t(key: String) -> String:
	return LOCALE_TEXT[_lang].get(key, key)

func _skin_name(sk: Dictionary) -> String:
	if _lang == "ru":
		return str(sk.get("name_ru", sk.name))
	return str(sk.name)

func _lives_text(n: int) -> String:
	if _lang == "ru":
		if n == 1:
			return "ОСТАЛАСЬ 1 ЖИЗНЬ"
		if n == 2:
			return "ОСТАЛОСЬ 2 ЖИЗНИ"
		return "ЖИЗНЕЙ НЕ ОСТАЛОСЬ"
	if n == 1:
		return "1 LIFE LEFT"
	if n == 2:
		return "2 LIVES LEFT"
	return "NO LIVES LEFT"

func _detect_language() -> String:
	return "ru" if OS.get_locale_language() == "ru" else "en"

func _resolve_language() -> String:
	if _lang_fixed != "":
		return _lang_fixed
	if language_setting == "ru" or language_setting == "en":
		return language_setting
	return _detect_language()

func _refresh_auto_language() -> void:
	if _lang_fixed != "" or language_setting != "auto":
		return
	var detected := _detect_language()
	if detected != _lang:
		_lang = detected

func _set_language_setting(value: String) -> void:
	if value != "auto" and value != "ru" and value != "en":
		return
	if language_setting == value:
		return
	language_setting = value
	_lang = _resolve_language()
	_show_notice(_t("language_changed"))
	_save_progress()


func _process(delta: float) -> void:
	game_time += delta
	bg_time += delta
	if update_prompt_pending and _update_prompt_safe():
		_update_open_prompt()
	if update_downloading and update_download_request != null:
		var total := update_download_request.get_body_size()
		if total <= 0:
			total = update_package_size
		var got := update_download_request.get_downloaded_bytes()
		if total > 0:
			update_progress = clampf(float(got) / float(total), 0.0, 1.0)
		queue_redraw()
	_auto_sync_tick(delta)
	_level_tick(delta)
	_update_boss_music()
	var intro_amp := 0.0
	if level_mode and level_boss_intro_active and screen == Screen.GAME:
		var it := level_boss_intro_t
		if it < 0.55:
			intro_amp = 5.0 + 9.0 * (it / 0.55)
		elif it < 1.25:
			intro_amp = 14.0 + 8.0 * ((it - 0.55) / 0.7)
		elif it < 2.05:
			intro_amp = 22.0 * (1.0 - (it - 1.25) / 0.8)
	var screen_amp := 0.0
	if screen_shake_t > 0.0:
		screen_shake_t = maxf(0.0, screen_shake_t - delta)
		screen_amp = screen_shake_amp * clampf(screen_shake_t / maxf(screen_shake_total, 0.001), 0.0, 1.0)
	var total_amp := intro_amp + screen_amp
	if total_amp > 0.05:
		position = _base_position + Vector2(sin(bg_time * 75.0), cos(bg_time * 61.0)) * total_amp
		_visible_stage_rect = _base_visible_rect.grow(maxf(70.0 if intro_amp > 0.0 else 0.0, 18.0 + total_amp * 2.0))
	else:
		position = _base_position
		_visible_stage_rect = _base_visible_rect
	if fever_t > 0.0:
		fever_t = maxf(0.0, fever_t - delta)
		if fever_t > 0.0:
			fever_spawn_t -= delta
			if fever_spawn_t <= 0.0:
				_spawn_fever_piece()
				fever_spawn_t = randf_range(0.28, 0.42)
			for i in range(fever_pieces.size() - 1, -1, -1):
				var fp: Dictionary = fever_pieces[i]
				var fv: Vector2 = fp.v
				fv.y += 260.0 * delta
				fp.v = fv
				var fpos: Vector2 = fp.p
				fp.p = fpos + fv * delta
				fp.rot = float(fp.rot) + float(fp.spin) * delta
				if float(fp.p.y) > H + 220.0:
					fever_pieces.remove_at(i)
		else:
			fever_pieces.clear()
	if monster_event_active:
		_update_monster_event(delta)
	for i in range(score_flyers.size() - 1, -1, -1):
		var sf: Dictionary = score_flyers[i]
		sf.t = float(sf.t) + delta
		if float(sf.t) >= float(sf.dur):
			_add_score(int(sf.value))
			score_flyers.remove_at(i)
	if reroll_phase != "":
		reroll_t += delta
		if reroll_phase == "out" and reroll_t >= 0.36:
			reroll_phase = "in"
			reroll_t = 0.0
			reroll_old_hand.clear()
			reroll_old_used.clear()
		elif reroll_phase == "in" and reroll_t >= 0.54:
			reroll_phase = ""
			reroll_t = 0.0
	if absf(display_score - float(score)) > 0.4:
		display_score = lerpf(display_score, float(score), 1.0 - exp(-delta * 9.0))
	else:
		display_score = float(score)
	score_pulse = maxf(0.0, score_pulse - delta * 4.5)
	shake = maxf(0.0, shake - delta * 18.0)
	if flash_t > 0.0:
		flash_t = maxf(0.0, flash_t - delta)
	if rainbow_fx_t > 0.0:
		rainbow_fx_t = maxf(0.0, rainbow_fx_t - delta)
		rainbow_fx_spawn_t -= delta
		if rainbow_fx_t > 0.0 and rainbow_fx_spawn_t <= 0.0:
			rainbow_fx_spawn_t = 0.03
			_spawn_rainbow_spark()
	skin_pop_t += delta
	wave_t += delta
	_tick_menu_snow(delta)
	for key in cell_pop.keys():
		cell_pop[key] = float(cell_pop[key]) + delta / 0.24
		if float(cell_pop[key]) >= 1.0:
			cell_pop.erase(key)
	for i in range(clear_anims.size() - 1, -1, -1):
		var ca: Dictionary = clear_anims[i]
		ca.t = float(ca.t) + delta
		if float(ca.t) > float(ca.dur):
			clear_anims.remove_at(i)
	for i in range(line_fx.size() - 1, -1, -1):
		var lf: Dictionary = line_fx[i]
		lf.t = float(lf.t) + delta
		if float(lf.t) > float(lf.dur):
			line_fx.remove_at(i)
	for i in range(sparks.size() - 1, -1, -1):
		var s: Dictionary = sparks[i]
		s.life = float(s.life) - delta
		if float(s.life) <= 0.0:
			sparks.remove_at(i)
			continue
		var vel: Vector2 = s.v
		vel.y += 900.0 * delta
		s.v = vel
		var pp: Vector2 = s.p
		s.p = pp + vel * delta
	for i in range(chips.size() - 1, -1, -1):
		var c: Dictionary = chips[i]
		c.life = float(c.life) - delta
		if float(c.life) <= 0.0:
			chips.remove_at(i)
			continue
		var cv: Vector2 = c.v
		cv.y += 1500.0 * delta
		c.v = cv
		var cp: Vector2 = c.p
		c.p = cp + cv * delta
		c.rot = float(c.rot) + float(c.spin) * delta
	if not callout.is_empty():
		callout.t = float(callout.t) + delta
		if float(callout.t) > float(callout.dur):
			callout = {}
	for key in heart_break.keys():
		heart_break[key] = float(heart_break[key]) + delta
		if float(heart_break[key]) > 0.55:
			heart_break.erase(key)
	vib_anim = lerpf(vib_anim, 1.0 if vibration else 0.0, 1.0 - exp(-delta * 16.0))
	voice_anim = lerpf(voice_anim, 1.0 if voice_enabled else 0.0, 1.0 - exp(-delta * 16.0))
	_notice_t = maxf(0.0, _notice_t - delta)
	for k in hover_anim.keys():
		hover_anim[k] = lerpf(float(hover_anim[k]), 0.0, 1.0 - exp(-delta * 14.0))
	var active: Array = []
	if screen == Screen.MENU and not transitioning:
		active = [["play", R_MENU_PLAY]]
		if _has_saved_level or _has_saved_run:
			active.append(["new_game", _menu_secondary_rect()])
		if _menu_both_saves():
			active.append(["new_run", _menu_tertiary_rect()])
		active.append(["tasks", _menu_tasks_rect()])
		active.append(["settings", _menu_settings_rect()])
		active.append(["gear", R_GEAR])
	elif screen == Screen.LEVELS and not transitioning:
		active = [["levels_back", R_LEVELS_BACK]]
		var vp := _levels_viewport_rect()
		for i in LEVEL_COUNT:
			var tile_rect := _level_tile_rect(i)
			if vp.intersects(tile_rect):
				active.append(["level_%d" % i, tile_rect])
	elif screen == Screen.SETTINGS and not transitioning:
		active = [
			["back", R_SETTINGS_BACK], ["settings_tasks", R_SETTINGS_TASKS],
			["settings_menu", R_SETTINGS_MENU],
			["tab_audio", R_TAB_AUDIO], ["tab_skins", R_TAB_SKINS], ["tab_account", R_TAB_ACCOUNT],
			["tab_dealer", R_TAB_DEALER], ["tab_language", R_TAB_LANGUAGE],
			["music_prev", R_MUSIC_PREV], ["music_next", R_MUSIC_NEXT],
			["music_custom", R_MUSIC_CUSTOM], ["narrator", R_NARRATOR],
			["vibrate", R_VIBRATION], ["skin_l", R_SKIN_LEFT],
			["skin_r", R_SKIN_RIGHT], ["skin_upload", R_SKIN_UPLOAD],
			["auth_google", R_AUTH_GOOGLE], ["auth_github", R_AUTH_GITHUB],
			["auth_open", R_AUTH_OPEN], ["auth_cancel", R_AUTH_CANCEL],
			["account_logout", R_ACCOUNT_LOGOUT],
			["account_repo", R_ACCOUNT_REPO],
			["dealer_classic", R_DEALER_CLASSIC], ["dealer_old", R_DEALER_OLD],
			["dealer_info_classic", R_DEALER_INFO_CLASSIC], ["dealer_info_old", R_DEALER_INFO_OLD],
			["dealer_info_close", R_DEALER_INFO_CLOSE],
			["lang_auto", R_LANG_AUTO], ["lang_ru", R_LANG_RU], ["lang_en", R_LANG_EN],
		]
	elif screen == Screen.GAME and not transitioning:
		if overlay_mode != "" and game_over:
			if overlay_mode == "life" or overlay_mode == "level_life":
				active = [["ove_primary", R_OVER_PRIMARY_LOSS], ["ove_secondary", R_OVER_SECONDARY_LOSS], ["ove_report", R_OVER_REPORT]]
			elif overlay_mode == "level_win":
				active = [["ove_primary", R_OVER_PRIMARY_FINAL], ["ove_secondary", R_OVER_SECONDARY_FINAL]]
			elif overlay_mode == "report":
				active = [["ove_report_back", R_OVER_REPORT_BACK]]
			else:
				active = [["ove_primary", R_OVER_PRIMARY_LOSS], ["ove_secondary", R_OVER_SECONDARY_LOSS], ["ove_report", R_OVER_REPORT]]
		elif overlay_mode == "":
			active = [["gear", R_GEAR]]
	if screen == Screen.GAME and not transitioning and overlay_mode == "" and fever_t <= 0.0 and not monster_event_active and undo_left > 0 and not undo_history.is_empty() and not (level_mode and (level_ending or level_boss_intro_active)):
		active.append(["undo", R_LEVEL_UNDO if level_mode else R_UNDO])
	if screen == Screen.GAME and not transitioning and overlay_mode == "" and fever_t <= 0.0 and not monster_event_active and reroll_phase == "" and reroll_left > 0 and not (level_mode and (level_ending or level_boss_intro_active)):
		active.append(["reroll", R_REROLL])
	if update_dialog != "":
		if update_dialog == "downloading":
			active = [["update_cancel", R_UPDATE_CANCEL]]
		else:
			active = [["update_primary", R_UPDATE_PRIMARY], ["update_secondary", R_UPDATE_SECONDARY]]
	elif _update_reminder_can_show():
		active.append(["update_reminder", R_UPDATE_REMINDER])
	for item in active:
		var key: String = item[0]
		var rect: Rect2 = item[1]
		if rect.has_point(mouse_pos):
			hover_anim[key] = lerpf(float(hover_anim.get(key, 0.0)), 1.0, 1.0 - exp(-delta * 14.0))
	queue_redraw()


func _text(align: int, x: float, width: float, baseline: float, text: String, size: int, col: Color, bold := false, outline := 0) -> void:
	var f: Font = font_bold if bold else font_regular
	if outline > 0:
		draw_string_outline(f, Vector2(x, baseline), text, align, width, size, outline, C_OUTLINE)
	draw_string(f, Vector2(x, baseline), text, align, width, size, col)

func _text_local(baseline: float, text: String, size: int, col: Color, bold: bool, outline: int, alpha: float) -> void:
	var f: Font = font_bold if bold else font_regular
	var cc := _a(col, alpha)
	var pos := Vector2(-290, baseline)
	if outline > 0:
		draw_string_outline(f, pos, text, HORIZONTAL_ALIGNMENT_CENTER, 580, size, outline, _a(C_OUTLINE, alpha))
	draw_string(f, pos, text, HORIZONTAL_ALIGNMENT_CENTER, 580, size, cc)

func _draw_emoji(emoji: String, center: Vector2, size: int, alpha := 1.0, scale := 1.0, rot := 0.0) -> void:
	if emoji_font == null:
		return
	var ts := emoji_font.get_string_size(emoji, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	var asc := emoji_font.get_ascent(size)
	var desc := emoji_font.get_descent(size)
	var base := Vector2(-ts.x * 0.5, (asc - desc) * 0.5)
	draw_set_transform(center, rot, Vector2(scale, scale))
	draw_string(emoji_font, base, emoji, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_rainbow_cell(r: Rect2, hue: float, alpha: float) -> void:
	var c := Color.from_hsv(hue, 0.82, 1.0)
	c.a = alpha
	draw_texture_rect(tex_white, r, false, c)

func _draw_rainbow_line(full: int, boff: Vector2, t: float) -> void:
	var alpha := 0.58 + 0.10 * sin(t * 7.0)
	for y in 8:
		if (full & (0xFF << (y * 8))) == (0xFF << (y * 8)):
			for x in 8:
				var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
				_draw_rainbow_cell(r, fposmod(t * 1.1 + float(x) * 0.11 + float(y) * 0.03, 1.0), alpha)
	for x in 8:
		if (full & (DealerClass.COL0 << x)) == (DealerClass.COL0 << x):
			for y in 8:
				var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
				_draw_rainbow_cell(r, fposmod(t * 1.1 + float(y) * 0.11 + float(x) * 0.03, 1.0), alpha)

func _spawn_fever_piece() -> void:
	if dealer == null or dealer.shapes.is_empty():
		return
	var base: Dictionary = dealer.shapes[randi() % dealer.shapes.size()]
	var piece: Dictionary = base.duplicate()
	piece.ci = randi() % COLOR_COUNT
	var cell := randf_range(44.0, 58.0)
	var h := float(piece.h) * cell
	fever_pieces.append({
		"piece": piece,
		"p": Vector2(randf_range(110.0, 610.0), -h * 0.5 - randf_range(10.0, 140.0)),
		"v": Vector2(randf_range(-35.0, 35.0), randf_range(360.0, 480.0)),
		"rot": randf_range(-0.5, 0.5),
		"spin": randf_range(-1.4, 1.4),
		"cell": cell,
	})

func _draw_fever_board(boff: Vector2, alpha: float) -> void:
	var t := game_time
	for y in 8:
		for x in 8:
			var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
			var hue := fposmod(t * 0.85 + float(x) * 0.07 + float(y) * 0.05, 1.0)
			var a := (0.34 + 0.10 * sin(t * 6.0 + float(x + y) * 0.5)) * alpha
			_draw_rainbow_cell(r, hue, a)
	for k in 3:
		var hue2 := fposmod(t * 0.9 + float(k) / 3.0, 1.0)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		sb.border_color = Color.from_hsv(hue2, 0.85, 1.0, 0.60 * alpha)
		sb.set_border_width_all(4 + k * 2)
		sb.set_corner_radius_all(30 + k * 3)
		sb.anti_aliasing = true
		var board_px := BOARD_CELL * 8.0 + 32.0
		draw_style_box(sb, Rect2(BOARD_ORIGIN + boff - Vector2(16, 16), Vector2(board_px, board_px)).grow(6.0 + float(k) * 4.0))

func _draw_fever_pieces(alpha: float) -> void:
	for fp in fever_pieces:
		draw_set_transform(fp.p, float(fp.rot), Vector2.ONE)
		_draw_piece(fp.piece, Vector2.ZERO, float(fp.cell), 0.95 * alpha)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_score_flyers() -> void:
	if level_mode:
		return
	var target := _score_center
	for sf in score_flyers:
		var p := clampf(float(sf.t) / maxf(float(sf.dur), 0.001), 0.0, 1.0)
		var e := p * p
		var pos: Vector2 = Vector2(sf.start).lerp(target, e)
		pos.y -= sin(e * PI) * 92.0
		var a := clampf((1.0 - p) * 3.0, 0.0, 1.0)
		var sc := 1.18 - 0.30 * e
		var txt := "+%d" % int(sf.value)
		var fs := 30
		var tw := font_bold.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_set_transform(pos, 0.0, Vector2(sc, sc))
		draw_string_outline(font_bold, Vector2(-tw * 0.5, 0.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 7, _a(C_OUTLINE, a))
		draw_string(font_bold, Vector2(-tw * 0.5, 0.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.90, 0.46, a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _button_segments(width: float) -> int:
	if width >= 300.0:
		return 4
	if width >= 200.0:
		return 3
	return 2

func _draw_block_button(rect: Rect2, key: String, color_name: String, label: String, size: int, text_col: Color, alpha := 1.0, outline := 0) -> void:
	var h := float(hover_anim.get(key, 0.0))
	var n := _button_segments(rect.size.x)
	var seg := minf(rect.size.x / float(n), rect.size.y)
	var total_w := seg * float(n)
	var start_x := rect.position.x + (rect.size.x - total_w) * 0.5
	var cy := rect.position.y + rect.size.y * 0.5
	var tex: Texture2D = tile_tex[color_name]
	for i in n:
		var p := clampf(enter_t * 1.7 - float(i) * 0.12, 0.0, 1.0)
		var e := _ease_out_back(p)
		var y_off := -72.0 * (1.0 - p)
		var bob := sin(bg_time * 3.2 + float(i) * 0.65) * 1.6
		var lift := -(3.0 + 2.0 * sin(bg_time * 6.0 + float(i) * 1.1)) * h
		var sc := (0.72 + 0.28 * e) * (1.0 + 0.05 * h)
		var cx := start_x + seg * (float(i) + 0.5)
		draw_set_transform(Vector2(cx, cy + y_off + bob + lift), 0.0, Vector2(sc, sc))
		draw_texture_rect(tex, Rect2(-seg * 0.56, -seg * 0.56, seg * 1.12, seg * 1.12), false, Color(1, 1, 1, alpha * clampf(p * 1.4 + 0.2, 0.0, 1.0)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var ta := clampf(enter_t * 2.2 - 0.25, 0.0, 1.0) * alpha
	var ts := 1.0 + 0.03 * h
	draw_set_transform(Vector2(rect.get_center().x, cy), 0.0, Vector2(ts, ts))
	_text(HORIZONTAL_ALIGNMENT_CENTER, -rect.size.x * 0.5, rect.size.x, size * 0.34, label, size, _a(text_col, ta), true, outline)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_overlay_block_button(rect: Rect2, key: String, color_name: String, label: String, size: int, text_col: Color, alpha: float, outline := 0) -> void:
	var h := float(hover_anim.get(key, 0.0))
	var n := _button_segments(rect.size.x)
	var seg := minf(rect.size.x / float(n), rect.size.y)
	var total_w := seg * float(n)
	var start_x := rect.position.x + (rect.size.x - total_w) * 0.5
	var cy := rect.position.y + rect.size.y * 0.5
	var tex: Texture2D = tile_tex[color_name]
	for i in n:
		var cx := start_x + seg * (float(i) + 0.5)
		var bob := sin(bg_time * 3.2 + float(i) * 0.65) * 1.2
		var s := seg * 1.12 * (1.0 + 0.04 * h)
		draw_texture_rect(tex, Rect2(cx - s * 0.5, cy + bob - s * 0.5, s, s), false, Color(1, 1, 1, alpha))
	var ts := 1.0 + 0.03 * h
	var w := rect.size.x * ts
	var center := Vector2(rect.get_center().x, cy)
	var baseline := center.y + size * 0.34 * ts
	if outline > 0:
		draw_string_outline(font_bold, Vector2(center.x - w * 0.5, baseline), label, HORIZONTAL_ALIGNMENT_CENTER, w, size, outline, _a(C_OUTLINE, alpha))
	draw_string(font_bold, Vector2(center.x - w * 0.5, baseline), label, HORIZONTAL_ALIGNMENT_CENTER, w, size, _a(text_col, alpha))

func _draw_best_badge() -> void:
	_draw_emoji("👑", _best_icon_center, 40)
	_text(HORIZONTAL_ALIGNMENT_LEFT, _best_text_x, -1, 62, _t("best") % best, 24, C_CREAM, true, 4)

func _draw_gear() -> void:
	var h := float(hover_anim.get("gear", 0.0))
	var c := R_GEAR.get_center()
	var s := 1.0 + 0.10 * h
	_draw_emoji("⚙️", c, R_GEAR.size.x * 42.0 / 76.0, 1.0, s, 0.12 * sin(bg_time * 1.3))

func _draw_undo_button(rect: Rect2) -> void:
	var enabled := undo_left > 0 and not undo_history.is_empty() and not game_over and overlay_mode == "" and fever_t <= 0.0 and not monster_event_active and not (level_mode and (level_ending or level_boss_intro_active))
	var h := float(hover_anim.get("undo", 0.0)) if enabled else 0.0
	var s := 1.0 + 0.06 * h
	var c := rect.get_center()
	var a := 1.0 if enabled else 0.35
	var bs := rect.size.x / 60.0
	_draw_emoji("⬅️", c, 44.0 * bs, a, s)
	var bc := rect.position + Vector2(rect.size.x - 4.0 * bs, 4.0 * bs)
	draw_circle(bc + Vector2(0, 2.0 * bs), 12.5 * bs, Color(0, 0, 0, 0.35))
	draw_circle(bc, 12.0 * bs, SKINS[skin_index].accent)
	draw_string(font_bold, Vector2(bc.x - 30.0 * bs, bc.y + 7.0 * bs), str(undo_left), HORIZONTAL_ALIGNMENT_CENTER, 60.0 * bs, int(round(18.0 * bs)), C_DARK)

func _draw_reroll_button(rect: Rect2) -> void:
	var enabled := reroll_left > 0 and reroll_phase == "" and not game_over and overlay_mode == "" and fever_t <= 0.0 and not monster_event_active and not (level_mode and (level_ending or level_boss_intro_active))
	var h := float(hover_anim.get("reroll", 0.0)) if enabled else 0.0
	var s := 1.0 + 0.06 * h
	var c := rect.get_center()
	var a := 1.0 if enabled else 0.35
	var bs := rect.size.x / 56.0
	_draw_emoji("🔄", c, 42.0 * bs, a, s)
	var bc := rect.position + Vector2(rect.size.x - 4.0 * bs, 4.0 * bs)
	draw_circle(bc + Vector2(0, 2.0 * bs), 12.5 * bs, Color(0, 0, 0, 0.35))
	draw_circle(bc, 12.0 * bs, SKINS[skin_index].accent)
	draw_string(font_bold, Vector2(bc.x - 30.0 * bs, bc.y + 7.0 * bs), str(reroll_left), HORIZONTAL_ALIGNMENT_CENTER, 60.0 * bs, int(round(18.0 * bs)), C_DARK)

func _draw_hearts(offset: Vector2 = Vector2.ZERO) -> void:
	for i in MAX_LIVES:
		var rect := Rect2(_hearts_x + i * 54.0 + offset.x, 26.0 + offset.y, 46.0, 46.0)
		if i < lives:
			var sc := 1.0 + 0.04 * sin(game_time * 3.0 + i * 1.7)
			_draw_emoji("❤️", rect.get_center(), 40, 1.0, sc)
		else:
			_draw_emoji("🤍", rect.get_center(), 40, 0.9)
		if heart_break.has(i):
			var age := float(heart_break[i])
			if age < 0.55:
				var p := age / 0.55
				var sc2 := 1.0 + 0.55 * sin(p * PI)
				_draw_emoji("❤️", rect.get_center() + Vector2(0, -36.0 * p), 40, 1.0 - p, sc2, 0.5 * p)

func _draw_piece(piece: Dictionary, center: Vector2, cell: float, alpha := 1.0) -> void:
	var origin := center - Vector2(piece.w, piece.h) * cell * 0.5
	var sid: String = SKINS[skin_index].id
	var tex: Texture2D = null
	var tint := Color(1, 1, 1, alpha)
	if level_mode and level_type == "picture":
		tex = tex_white
		var pc: Color = PICTURE_COLORS[clampi(int(piece.ci), 0, PICTURE_COLOR_COUNT - 1)]
		tint = Color(pc.r, pc.g, pc.b, alpha)
	else:
		tex = skin_tex[sid][int(piece.ci)]
	for c in piece.cells:
		var r := Rect2(origin + Vector2(c.x, c.y) * cell, Vector2(cell, cell)).grow(-1)
		draw_texture_rect(tex, r, false, tint)


func _draw() -> void:
	_draw_background()
	if screen == Screen.MENU:
		_draw_menu()
	elif screen == Screen.LEVELS:
		_draw_levels()
	elif screen == Screen.SETTINGS:
		_draw_settings()
	else:
		_draw_game()
	if trans_alpha > 0.001:
		var sk: Dictionary = SKINS[skin_index]
		draw_rect(_visible_stage_rect, Color(sk.bg_bot.r, sk.bg_bot.g, sk.bg_bot.b, clampf(trans_alpha, 0.0, 1.0)))
	_draw_update_reminder()
	_draw_update_dialog()

func _draw_update_reminder() -> void:
	if not _update_reminder_can_show():
		return
	var rect := R_UPDATE_REMINDER
	var accent: Color = SKINS[skin_index].accent
	var hov := float(hover_anim.get("update_reminder", 0.0))
	var sb := StyleBoxFlat.new()
	sb.bg_color = accent.lerp(Color(1, 1, 1), 0.12 * hov)
	sb.set_corner_radius_all(16)
	sb.border_color = Color(0, 0, 0, 0.24)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.28)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	draw_style_box(sb, rect)
	_draw_emoji("⬆️", Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y + 23.0), 22, 1.0, 1.0, 0.0)
	var label := _t("update_reminder")
	var fs := 18
	var tw := font_bold.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_set_transform(Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y + 104.0), -PI * 0.5, Vector2.ONE)
	draw_string(font_bold, Vector2(-tw * 0.5, fs * 0.34), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, C_DARK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_update_dialog() -> void:
	if update_dialog == "":
		return
	draw_rect(_visible_stage_rect, Color(0, 0, 0, 0.64))
	var sk: Dictionary = SKINS[skin_index]
	var accent: Color = sk.accent
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(sk.panel.r, sk.panel.g, sk.panel.b, 0.98)
	panel.set_corner_radius_all(28)
	panel.border_color = Color(accent.r, accent.g, accent.b, 0.46)
	panel.set_border_width_all(2)
	panel.shadow_color = Color(0, 0, 0, 0.38)
	panel.shadow_size = 18
	panel.shadow_offset = Vector2(0, 10)
	var panel_rect := Rect2(70, 340, 580, 600)
	var dx := 0.0
	var dy := 0.0
	if _layout_mode != "phone":
		panel_rect = Rect2(W * 0.5 - 290.0, 170.0, 580.0, 600.0)
		dx = W * 0.5 - 360.0
		dy = -170.0
	draw_style_box(panel, panel_rect)
	if update_dialog == "downloading":
		_draw_emoji("⬇️", Vector2(360.0 + dx, 388.0 + dy), 44, 1.0, 1.0, 0.0)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 446.0 + dy, _t("update_title"), 34, C_CREAM, true, 8)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 500.0 + dy, _t("update_current") % update_current, 21, _a(C_CREAM, 0.8), false, 0)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 538.0 + dy, _t("update_new") % update_version, 26, accent, true, 0)
		var bar := Rect2(160.0 + dx, 580.0 + dy, 400, 24)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.10, 0.04, 0.03, 0.92)
		bg.set_corner_radius_all(12)
		draw_style_box(bg, bar)
		var ratio := clampf(update_progress, 0.0, 1.0)
		if ratio > 0.0:
			var fill := StyleBoxFlat.new()
			fill.bg_color = accent
			fill.set_corner_radius_all(12)
			draw_style_box(fill, Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)))
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 640.0 + dy, "%d%%" % roundi(ratio * 100.0), 28, C_CREAM, true, 0)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 686.0 + dy, _t("update_downloading"), 20, _a(C_CREAM, 0.85), false, 0)
		_draw_block_button(R_UPDATE_CANCEL, "update_cancel", "red", _t("update_cancel"), 24, C_CREAM, 1.0, 0)
		return
	var failed := update_dialog == "failed"
	var windows_platform := OS.get_name() == "Windows"
	_draw_emoji("⚠️" if failed else "⬇️", Vector2(360.0 + dx, 388.0 + dy), 44, 1.0, 1.0, 0.0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 446.0 + dy, _t("update_failed_title") if failed else _t("update_available_title"), 32, C_CREAM, true, 8)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 500.0 + dy, _t("update_current") % update_current, 21, _a(C_CREAM, 0.8), false, 0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 538.0 + dy, _t("update_new") % update_version, 26, accent, true, 0)
	if failed:
		var installer_error := update_error == "installer"
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 594.0 + dy, _t("update_installer_failed") if installer_error else _t("update_failed_text"), 20, _a(C_CREAM, 0.9), false, 0)
		var installer_hint := _t("update_installer_hint_windows") if windows_platform else _t("update_installer_hint")
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 624.0 + dy, installer_hint if installer_error else _t("update_failed_hint"), 17, _a(C_CREAM, 0.6), false, 0)
		_draw_block_button(R_UPDATE_PRIMARY, "update_primary", "green", _t("update_retry"), 30, C_DARK, 1.0, 0)
	else:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 594.0 + dy, _t("update_prompt_hint"), 20, _a(C_CREAM, 0.9), false, 0)
		var install_hint := _t("update_install_hint_windows") if windows_platform else _t("update_install_hint")
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 624.0 + dy, install_hint, 17, _a(C_CREAM, 0.6), false, 0)
		_draw_block_button(R_UPDATE_PRIMARY, "update_primary", "green", _t("update_install"), 30, C_DARK, 1.0, 0)
	_draw_block_button(R_UPDATE_SECONDARY, "update_secondary", "dark", _t("update_stay"), 20, C_CREAM, 1.0, 0)

func _draw_background() -> void:
	var sk: Dictionary = SKINS[skin_index]
	draw_texture_rect(_bg_tex, _visible_stage_rect, false)
	draw_circle(Vector2(120, 90), 400, Color(1.0, 0.86, 0.6, 0.055))
	draw_circle(Vector2(650, 1190), 430, Color(0.0, 0.0, 0.0, 0.10))
	var sid: String = sk.id
	for d in decor:
		var bob := sin(bg_time * float(d.speed) + float(d.phase)) * float(d.bob)
		var c := Vector2(float(d.x), float(d.y) + bob)
		var s := float(d.size)
		draw_set_transform(c, float(d.rot) + bg_time * float(d.spin), Vector2.ONE)
		draw_texture_rect(skin_tex[sid][int(d.ci)], Rect2(-s * 0.5, -s * 0.5, s, s), false, Color(1, 1, 1, float(d.alpha)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_menu() -> void:
	var e := _ease_out_cubic(enter_t)
	_draw_winter_weather()
	_draw_best_badge()
	_draw_gear()
	var logo_size := _menu_logo_size
	var logo_center := _menu_logo_center - Vector2(0.0, 28.0 * (1.0 - e))
	var ls := 0.92 + 0.08 * e
	draw_set_transform(logo_center, 0.0, Vector2(ls, ls))
	draw_texture_rect(tex_logo, Rect2(-logo_size * 0.5, logo_size), false, Color(1, 1, 1, e))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _has_saved_level:
		_draw_block_button(R_MENU_PLAY, "play", "green", _t("continue_level"), 30, C_DARK, e, 0)
	elif _has_saved_run:
		_draw_block_button(R_MENU_PLAY, "play", "green", _t("continue_game"), 36, C_DARK, e, 0)
	else:
		_draw_block_button(R_MENU_PLAY, "play", "green", _t("play"), 48, C_DARK, e, 0)
	if _has_saved_level:
		var secondary_key := "continue_game" if _has_saved_run else "free_play"
		_draw_block_button(_menu_secondary_rect(), "new_game", "orange", _t(secondary_key), 26, C_CREAM, e, 4)
	elif _has_saved_run:
		_draw_block_button(_menu_secondary_rect(), "new_game", "orange", _t("new_game"), 26, C_CREAM, e, 4)
	if _menu_both_saves():
		_draw_block_button(_menu_tertiary_rect(), "new_run", "dark", _t("new_game"), 22, C_CREAM, e, 4)
	_draw_block_button(_menu_tasks_rect(), "tasks", "orange", _t("tasks"), 30, C_CREAM, e, 4)
	_draw_block_button(_menu_settings_rect(), "settings", "dark", _t("settings"), 30, C_CREAM, e, 4)


func _draw_winter_weather(height_scale: float = 1.0) -> void:
	var vr := _visible_stage_rect
	var bottom := maxf(vr.end.y, H)
	_draw_menu_snowflakes(vr)
	_draw_menu_snowdrifts(vr, bottom, height_scale)


func _draw_menu_snowflakes(vr: Rect2) -> void:
	var bounds := vr.grow(36.0)
	for f in menu_snow:
		var pos := Vector2(
			float(f["x"]) + sin(bg_time * float(f["sway_speed"]) + float(f["phase"])) * float(f["sway"]),
			float(f["y"])
		)
		if not bounds.has_point(pos):
			continue
		var twinkle := 0.88 + 0.12 * sin(bg_time * 1.6 + float(f["phase"]) * 1.7)
		_draw_snowflake(pos, float(f["size"]), float(f["alpha"]) * twinkle, float(f["rot"]), int(f["detail"]))


func _draw_snowflake(center: Vector2, size: float, alpha: float, rot: float, detail: int) -> void:
	if detail <= 0:
		draw_circle(center, size, Color(0.92, 0.97, 1.0, alpha * 0.82))
		return
	var white := Color(0.97, 0.99, 1.0, alpha)
	draw_circle(center, size * 1.35, Color(0.78, 0.90, 1.0, alpha * 0.10))
	var line_w := maxf(1.15, size * 0.085)
	if detail >= 2:
		line_w = maxf(1.5, size * 0.072)
	for i in 6:
		var a := rot + TAU * float(i) / 6.0
		var dir := Vector2(cos(a), sin(a))
		draw_line(center, center + dir * size, white, line_w, true)
		if detail == 1:
			if size >= 7.5:
				var base := center + dir * (size * 0.64)
				var branch := size * 0.22
				for side in [-1.0, 1.0]:
					var ba: float = a + float(side) * PI / 3.0
					draw_line(base, base + Vector2(cos(ba), sin(ba)) * branch, white, line_w * 0.72, true)
		elif detail >= 2:
			for frac in [0.42, 0.68]:
				var base := center + dir * (size * float(frac))
				var branch := size * (0.28 if float(frac) < 0.5 else 0.20)
				for side in [-1.0, 1.0]:
					var ba: float = a + float(side) * PI / 3.0
					draw_line(base, base + Vector2(cos(ba), sin(ba)) * branch, white, line_w * 0.70, true)
			if size >= 14.0:
				var hex := PackedVector2Array()
				for j in 6:
					var ha := rot + TAU * float(j) / 6.0
					hex.append(center + Vector2(cos(ha), sin(ha)) * size * 0.32)
				hex.append(hex[0])
				draw_polyline(hex, Color(0.88, 0.95, 1.0, alpha * 0.75), maxf(1.0, line_w * 0.62), true)
	draw_circle(center, maxf(1.0, size * 0.10), white)


func _draw_menu_snowdrifts(vr: Rect2, bottom: float, height_scale: float = 1.0) -> void:
	var left := vr.position.x
	var width := maxf(vr.size.x, W)
	var drift_scale := clampf(width / W, 1.0, 1.22)
	var h := height_scale
	_draw_ellipse(Vector2(left + width * 0.50, bottom + 32.0 * h), width * 0.62, 112.0 * drift_scale * h, C_SNOW_SHADE_DEEP)
	draw_rect(Rect2(left - 60.0, bottom - 14.0 * drift_scale * h, width + 120.0, 30.0 * drift_scale * h), C_SNOW)
	var rims := [
		[0.07, 34.0, 0.23, 128.0],
		[0.34, 44.0, 0.20, 96.0],
		[0.67, 32.0, 0.25, 138.0],
		[0.95, 38.0, 0.21, 112.0],
	]
	for d in rims:
		_draw_ellipse(
			Vector2(left + width * float(d[0]), bottom + float(d[1]) * h),
			width * float(d[2]),
			float(d[3]) * drift_scale * h,
			C_SNOW_SHADE
		)
	var fronts := [
		[0.06, 47.0, 0.205, 110.0],
		[0.34, 55.0, 0.175, 82.0],
		[0.66, 45.0, 0.225, 120.0],
		[0.94, 51.0, 0.185, 96.0],
	]
	for d in fronts:
		var cx := left + width * float(d[0])
		var rx := width * float(d[2])
		var ry := float(d[3]) * drift_scale * h
		_draw_ellipse(Vector2(cx, bottom + float(d[1]) * h), rx, ry, C_SNOW)
		_draw_ellipse(
			Vector2(cx - rx * 0.18, bottom + float(d[1]) * h - ry * 0.30),
			rx * 0.58,
			ry * 0.42,
			C_SNOW_HIGHLIGHT
		)
	var glints := [
		[0.10, 58.0, 0.55],
		[0.28, 18.0, 0.35],
		[0.48, 24.0, 0.40],
		[0.72, 64.0, 0.55],
		[0.90, 38.0, 0.36],
	]
	for g in glints:
		var twinkle := 0.55 + 0.45 * sin(bg_time * 1.8 + float(g[0]) * 37.0)
		_draw_snow_glint(
			Vector2(left + width * float(g[0]), bottom - float(g[1]) * drift_scale * h),
			4.5 * drift_scale,
			float(g[2]) * clampf(twinkle, 0.0, 1.0)
		)


func _draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	draw_set_transform(center, 0.0, Vector2(1.0, ry / rx))
	draw_circle(Vector2.ZERO, rx, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_snow_glint(center: Vector2, size: float, alpha: float) -> void:
	if alpha <= 0.01:
		return
	var col := Color(1.0, 1.0, 1.0, clampf(alpha, 0.0, 1.0))
	draw_line(center - Vector2(size * 1.8, 0.0), center + Vector2(size * 1.8, 0.0), col, 1.2, true)
	draw_line(center - Vector2(0.0, size * 0.75), center + Vector2(0.0, size * 0.75), col, 1.2, true)
	draw_circle(center, maxf(1.0, size * 0.24), col)


func _level_def(index: int) -> Dictionary:
	if index < 0 or index >= LevelsData.LEVELS.size():
		return {}
	return LevelsData.LEVELS[index]

func _level_active_targets(def: Dictionary) -> Array:
	var out: Array = []
	var targets: Array = def.get("targets", [])
	for g in GEM_COUNT:
		if g < targets.size() and int(targets[g]) > 0:
			out.append(g)
	return out

func _level_type_label(index: int) -> String:
	var def := _level_def(index)
	var tp := str(def.get("type", "gems"))
	if tp == "picture":
		return _t("level_type_picture")
	if tp == "boss":
		return _t("level_type_boss")
	if tp == "cannon":
		return _t("level_type_cannon")
	var active := _level_active_targets(def)
	if active.size() == 1:
		return _t(str(GEM_KEYS[int(active[0])]))
	return _t("gem_mixed")

func _level_type_color(index: int) -> Color:
	var def := _level_def(index)
	var tp := str(def.get("type", "gems"))
	if tp == "picture":
		return Color(0.98, 0.78, 0.30)
	if tp == "boss":
		var boss: Dictionary = def.get("boss", {})
		return _boss_color_info(str(boss.get("color", "blue"))).color
	if tp == "cannon":
		return Color(0.26, 0.58, 0.95)
	var active := _level_active_targets(def)
	if active.size() == 1:
		match int(active[0]):
			0:
				return Color(0.24, 0.76, 0.36)
			1:
				return Color(0.92, 0.28, 0.31)
			2:
				return Color(0.30, 0.70, 0.98)
			3:
				return Color(0.96, 0.73, 0.22)
	return Color(0.95, 0.63, 0.24)

func _picture_color_at(def: Dictionary, idx: int) -> int:
	var rows: Array = def.get("board", [])
	var y := idx / 8
	var x := idx % 8
	if y < rows.size():
		var row := str(rows[y])
		if x < row.length():
			var ch := row.substr(x, 1)
			if ch != "." and ch != "":
				return clampi(int(ch), 0, PICTURE_COLOR_COUNT - 1)
	return clampi(int(def.get("fill", 0)), 0, PICTURE_COLOR_COUNT - 1)

func _draw_picture_icon(def: Dictionary, center: Vector2, cell: float, alpha := 1.0) -> void:
	var origin := center - Vector2(8.0, 8.0) * cell * 0.5
	for idx in 64:
		var pc: Color = PICTURE_COLORS[_picture_color_at(def, idx)]
		var x := idx % 8
		var y := idx / 8
		var r := Rect2(origin + Vector2(x, y) * cell, Vector2(cell, cell)).grow(-maxf(0.35, cell * 0.08))
		draw_rect(r, Color(pc.r, pc.g, pc.b, alpha))
		draw_rect(Rect2(r.position, Vector2(r.size.x, maxf(1.0, r.size.y * 0.25))), Color(1, 1, 1, 0.16 * alpha))

func _boss_color_info(color_name: String) -> Dictionary:
	return BOSS_COLORS.get(color_name, BOSS_COLORS["blue"])

func _boss_color_for(color_name: String, cell_index: int) -> Color:
	var info := _boss_color_info(color_name)
	if bool(info.get("rainbow", false)):
		return Color.from_hsv(fposmod(game_time * 0.26 + float(cell_index) * 0.13, 1.0), 0.70, 1.0, 1.0)
	return info.color

func _boss_block_color(cell_index: int) -> Color:
	return _boss_color_for(level_boss_color, cell_index)

func _level_boss_center() -> Vector2:
	return Vector2(BOARD_ORIGIN.x + 4.0 * BOARD_CELL, maxf(BOARD_ORIGIN.y - 108.0, 110.0))

func _draw_gem_icon(g: int, center: Vector2, size: float, alpha := 1.0) -> void:
	if g < 0 or g >= gem_tex.size() or gem_tex[g] == null:
		return
	var bob := sin(game_time * 2.2 + float(g) * 1.1) * 1.2
	draw_circle(center + Vector2(0, 2.0), size * 0.55, Color(0, 0, 0, 0.28 * alpha))
	draw_texture_rect(gem_tex[g], Rect2(center - Vector2(size, size) * 0.5 + Vector2(0, bob), Vector2(size, size)), false, Color(1, 1, 1, alpha))

func _draw_gem_objectives(center_y: float, icon_size: float, text_size: int, gap: float) -> void:
	var active: Array = []
	for g in GEM_COUNT:
		if int(level_targets[g]) > 0:
			active.append(g)
	if active.is_empty():
		return
	var parts: Array = []
	var total := 0.0
	for g in active:
		var txt := "%d/%d" % [int(level_collected[g]), int(level_targets[g])]
		var tw := font_bold.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
		parts.append({"g": g, "txt": txt, "w": tw})
		total += icon_size + 4.0 + tw
	total += gap * float(active.size() - 1)
	var x := _level_ui_left + (_level_ui_w - total) * 0.5
	for part in parts:
		var g: int = int(part.g)
		_draw_gem_icon(g, Vector2(x + icon_size * 0.5, center_y), icon_size)
		var done := int(level_collected[g]) >= int(level_targets[g])
		var col: Color = SKINS[skin_index].accent if done else C_CREAM
		draw_string(font_bold, Vector2(x + icon_size + 4.0, center_y + text_size * 0.34), str(part.txt), HORIZONTAL_ALIGNMENT_LEFT, -1, text_size, col)
		x += icon_size + 4.0 + float(part.w) + gap

func _draw_boss_block(rect: Rect2, col: Color) -> void:
	draw_texture_rect(tex_white, rect, false, col)

func _draw_boss_monster(center: Vector2, block_size: float, color_name: String, stunned: int, alpha := 1.0, animate := false) -> void:
	var gap := maxf(1.2, block_size * 0.14)
	var cols := 5
	var rows := BOSS_FACE_ROWS.size()
	var grid := Vector2(cols * block_size + (cols - 1) * gap, rows * block_size + (rows - 1) * gap)
	var origin := center - grid * 0.5
	var info := _boss_color_info(color_name)
	var base_col: Color = info.color
	var cast := 0.0
	var hit := 0.0
	if animate:
		cast = clampf(level_boss_cast_t / 0.45, 0.0, 1.0)
		hit = clampf(level_boss_hit_t / 0.5, 0.0, 1.0)
	# Aura and a soft shadow under the creature.
	draw_circle(center + Vector2(0, block_size * 0.35), grid.x * 0.80, Color(base_col.r, base_col.g, base_col.b, 0.075 * alpha))
	draw_circle(center + Vector2(0, block_size * 2.1), grid.x * 0.95, Color(0, 0, 0, 0.18 * alpha))
	if animate:
		for k in 4:
			var ang := bg_time * 1.05 + float(k) * PI * 0.5
			var p := center + Vector2(cos(ang) * grid.x * 0.64, sin(ang) * grid.y * 0.52 - block_size * 0.55)
			draw_circle(p, maxf(1.6, block_size * 0.055), Color(1.0, 0.86, 0.55, 0.34))
	# Arms are behind the head.
	var arm_sway := 0.0
	var arm_drop := 0.0
	if animate:
		arm_sway = sin(bg_time * 2.4) * block_size * 0.05
		if stunned > 0:
			arm_drop = block_size * 0.38
		elif cast > 0.0:
			arm_drop = -sin(cast * PI) * block_size * 0.38
	var arm_col := _boss_color_for(color_name, 71)
	if hit > 0.0:
		arm_col = arm_col.lerp(Color.WHITE, 0.45 * hit)
	arm_col.a = alpha
	for side_v in [-1.0, 1.0]:
		var side: float = float(side_v)
		var ax := center.x + side * (grid.x * 0.5 + block_size * 0.42)
		var ay := center.y + block_size * 0.25 + arm_sway + arm_drop
		_draw_boss_block(Rect2(ax - block_size * 0.5, ay - block_size * 0.5, block_size, block_size), arm_col)
		_draw_boss_block(Rect2(ax - block_size * 0.45 + side * block_size * 0.28, ay + block_size * 0.65, block_size * 0.90, block_size * 0.90), arm_col)
		var claw_col := Color(1.0, 0.93, 0.75, alpha)
		for ci in 3:
			var cw := block_size * 0.16
			var cx := ax + side * block_size * 0.18 + float(ci - 1) * block_size * 0.23
			draw_rect(Rect2(cx - cw * 0.5, ay + block_size * 1.30, cw, block_size * 0.25), claw_col)
	# Horns.
	var horn_col := base_col.lerp(Color(1.0, 0.90, 0.62), 0.55)
	if hit > 0.0:
		horn_col = horn_col.lerp(Color.WHITE, 0.5 * hit)
	horn_col.a = alpha
	var horn_edge := Color(0.06, 0.025, 0.015, alpha)
	var left_horn := PackedVector2Array([
		origin + Vector2(block_size * 0.20, block_size * 0.20),
		origin + Vector2(-block_size * 0.48, -block_size * 0.85),
		origin + Vector2(block_size * 0.90, -block_size * 0.05),
	])
	var right_horn := PackedVector2Array()
	for p in left_horn:
		right_horn.append(Vector2(center.x * 2.0 - p.x, p.y))
	for horn in [left_horn, right_horn]:
		draw_colored_polygon(horn, horn_col)
		var outline := PackedVector2Array([horn[0], horn[1], horn[2], horn[0]])
		draw_polyline(outline, horn_edge, maxf(1.5, block_size * 0.14), true)
	# Dark rounded backing gives the face a readable silhouette.
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color(0.065, 0.03, 0.02, 0.94 * alpha)
	backing.set_corner_radius_all(block_size * 0.34)
	draw_style_box(backing, Rect2(origin - Vector2(block_size * 0.16, block_size * 0.16), grid + Vector2(block_size * 0.32, block_size * 0.32)))
	# Head built from blocks.
	var eye_positions: Array = []
	for y in rows:
		var row := str(BOSS_FACE_ROWS[y])
		for x in cols:
			var ch := row.substr(x, 1)
			if ch == "0":
				continue
			var r := Rect2(origin + Vector2(x, y) * (block_size + gap), Vector2(block_size, block_size))
			var cell_col := Color(0.055, 0.025, 0.02, alpha)
			if ch == "2":
				cell_col = Color(1.0, 0.96, 0.86, alpha)
				eye_positions.append(r.get_center())
			elif ch == "1":
				cell_col = _boss_color_for(color_name, y * cols + x)
				if hit > 0.0:
					cell_col = cell_col.lerp(Color.WHITE, 0.35 * hit)
				cell_col.a = alpha
			draw_texture_rect(tex_white, r, false, cell_col)
	# Eyes, pupils, eyebrows.
	var blink := animate and stunned == 0 and cast <= 0.1 and fmod(bg_time + 1.3, 4.6) < 0.14
	var eye_dark := Color(0.055, 0.025, 0.02, alpha)
	var inner_eye := block_size * 0.25
	for ei in eye_positions.size():
		var ep: Vector2 = eye_positions[ei]
		var eye_pain := not blink and hit > 0.12
		if eye_pain:
			var eside := signf(ep.x - center.x)
			if eside == 0.0:
				eside = 1.0
			draw_line(ep + Vector2(-eside * block_size * 0.22, -block_size * 0.18), ep + Vector2(eside * block_size * 0.20, 0), eye_dark, block_size * 0.14, true)
			draw_line(ep + Vector2(-eside * block_size * 0.22, block_size * 0.18), ep + Vector2(eside * block_size * 0.20, 0), eye_dark, block_size * 0.14, true)
		elif stunned > 0:
			var xr := block_size * 0.20
			draw_line(ep - Vector2(xr, xr), ep + Vector2(xr, xr), eye_dark, block_size * 0.13, true)
			draw_line(ep + Vector2(-xr, xr), ep + Vector2(xr, -xr), eye_dark, block_size * 0.13, true)
		elif blink:
			draw_line(ep - Vector2(block_size * 0.28, 0), ep + Vector2(block_size * 0.28, 0), eye_dark, block_size * 0.11, true)
		else:
			var look := Vector2(sin(bg_time * 1.5 + float(ei) * 1.7) * block_size * 0.09, block_size * 0.10)
			if cast > 0.0:
				look = Vector2(0, block_size * (0.12 + 0.08 * cast))
			draw_circle(ep + look, inner_eye, eye_dark)
			draw_circle(ep + look - Vector2(block_size * 0.07, block_size * 0.07), block_size * 0.06, Color(1, 1, 1, alpha))
			if cast > 0.0:
				draw_circle(ep + look, inner_eye * 1.9, Color(1.0, 0.25, 0.15, 0.16 * cast))
		if stunned == 0 and not blink and not eye_pain:
			var side := signf(ep.x - center.x)
			if side == 0.0:
				side = 1.0
			var outer := ep + Vector2(side * block_size * 0.34, -block_size * 0.64)
			var inner := ep + Vector2(-side * block_size * 0.27, -block_size * 0.50)
			draw_line(outer, inner, eye_dark, block_size * 0.13, true)
	if hit > 0.0:
		for k in 2:
			var sgn := -1.0 if k == 0 else 1.0
			var drop := Vector2(center.x + sgn * grid.x * 0.64, center.y - grid.y * 0.30 - block_size * (0.25 + 0.55 * hit))
			draw_circle(drop, maxf(2.0, block_size * 0.10), Color(0.62, 0.86, 1.0, 0.85 * hit * alpha))
	# Mouth.
	var mouth_rect := Rect2(origin + Vector2(1, 3) * (block_size + gap), Vector2(3 * block_size + 2 * gap, block_size))
	if cast > 0.0:
		mouth_rect.size.y += block_size * 0.22 * cast
		mouth_rect.position.y -= block_size * 0.05 * cast
	if hit > 0.0:
		mouth_rect.size.y += block_size * 0.30 * hit
		mouth_rect.position.y -= block_size * 0.06 * hit
	var mouth := StyleBoxFlat.new()
	mouth.bg_color = Color(0.045, 0.018, 0.012, alpha)
	mouth.set_corner_radius_all(block_size * 0.20)
	draw_style_box(mouth, mouth_rect)
	var tooth_col := Color(1.0, 0.94, 0.78, alpha)
	var tooth_count := 4
	var tooth_w := block_size * 0.22
	var tooth_h := block_size * 0.19
	for ti in tooth_count:
		var tx := mouth_rect.position.x + mouth_rect.size.x * (float(ti) + 0.5) / float(tooth_count) - tooth_w * 0.5
		draw_rect(Rect2(tx, mouth_rect.position.y + block_size * 0.04, tooth_w, tooth_h), tooth_col)
		draw_rect(Rect2(tx, mouth_rect.end.y - block_size * 0.04 - tooth_h, tooth_w, tooth_h), tooth_col)
	if stunned > 0:
		for k in 3:
			var ang := bg_time * 2.0 + float(k) * TAU / 3.0
			_draw_emoji("💫", center + Vector2(cos(ang) * grid.x * 0.66, sin(ang) * grid.y * 0.30 - grid.y * 0.60), maxf(14.0, block_size * 0.9), 0.9)

func _draw_level_back() -> void:
	var h := float(hover_anim.get("level_back", 0.0))
	var c := R_LEVEL_BACK.get_center()
	var bs := R_LEVEL_BACK.size.x / 76.0
	draw_circle(c, 32.0 * bs, Color(0, 0, 0, 0.19))
	_draw_emoji("⬅️", c, 44.0 * bs, 1.0, 1.0 + 0.08 * h)

func _draw_gem_hud() -> void:
	var dy := _level_hud_dy
	_text(HORIZONTAL_ALIGNMENT_CENTER, _level_ui_left, _level_ui_w, 134.0 + dy, _t("level_collect"), 16, _a(C_CREAM, 0.55), false, 0)
	_draw_gem_objectives(176.0 + dy, 34.0, 22, 16.0)

func _draw_cannon_hud() -> void:
	var cannon_t := level_cannon_fire_t if level_ending and level_end_reason == "cannon" else 0.0
	var dy := _level_hud_dy
	var pivot_local := Vector2(75.0, 150.0)
	var sc := 0.5
	var pivot_world := Vector2(88.0, 124.0 + dy) + pivot_local * sc
	var muzzle_local := Vector2(226.0, 43.0)
	var muzzle_vec := muzzle_local - pivot_local
	var base_ang := muzzle_vec.angle()
	var target := BOARD_ORIGIN + Vector2(4.0, 4.0) * BOARD_CELL
	var target_ang := (target - pivot_world).angle()
	var aim_rot := wrapf(target_ang - base_ang, -PI, PI)
	var turn := clampf(cannon_t / CANNON_AIM_TIME, 0.0, 1.0)
	var rot := aim_rot * (turn * turn * (3.0 - 2.0 * turn))
	var draw_pivot := pivot_world
	if cannon_t >= CANNON_FIRE_TIME:
		var rec := clampf((cannon_t - CANNON_FIRE_TIME) / 0.20, 0.0, 1.0)
		draw_pivot -= Vector2(cos(target_ang), sin(target_ang)) * 7.0 * sin(rec * PI)
	draw_set_transform(draw_pivot, rot, Vector2(sc, sc))
	draw_texture_rect(tex_cannon, Rect2(-pivot_local, Vector2(256, 192)), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var muzzle_world := draw_pivot + muzzle_vec.rotated(rot) * sc
	if level_ending and level_end_reason == "cannon":
		if cannon_t > 0.05:
			draw_line(muzzle_world, target, Color(1.0, 0.75, 0.30, 0.22 * clampf(cannon_t / CANNON_AIM_TIME, 0.0, 1.0)), 2.0, true)
		if cannon_t >= CANNON_FIRE_TIME and cannon_t < CANNON_FIRE_TIME + 0.20:
			var fp := (cannon_t - CANNON_FIRE_TIME) / 0.20
			_draw_emoji("💥", muzzle_world, int(56 + fp * 32.0), 1.0 - fp * 0.4, 1.0, 0.0)
		if cannon_t >= CANNON_FIRE_TIME and cannon_t < CANNON_IMPACT_TIME:
			var pp := clampf((cannon_t - CANNON_FIRE_TIME) / (CANNON_IMPACT_TIME - CANNON_FIRE_TIME), 0.0, 1.0)
			var proj := muzzle_world.lerp(target, pp)
			draw_line(muzzle_world.lerp(target, maxf(0.0, pp - 0.25)), proj, Color(1.0, 0.65, 0.25, 0.42), 4.0, true)
			draw_circle(proj, 14.0, Color(0.12, 0.08, 0.07, 1.0))
			draw_circle(proj + Vector2(-4.0, -4.0), 5.0, Color(1.0, 1.0, 1.0, 0.35))
		if cannon_t >= CANNON_IMPACT_TIME and cannon_t < CANNON_IMPACT_TIME + 0.35:
			var ip := (cannon_t - CANNON_IMPACT_TIME) / 0.35
			_draw_emoji("💥", target, int(80 + ip * 120.0), 1.0 - ip, 1.0, 0.0)
	var moves_col := C_CREAM
	if level_moves <= 3:
		moves_col = Color(1.0, 0.46, 0.36)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 220.0 + _level_ui_left, 380, 150.0 + dy, _t("level_moves") % maxi(level_moves, 0), 26, moves_col, true, 4)
	_draw_gem_objectives(196.0 + dy, 30.0, 20, 10.0)

func _draw_picture_hud() -> void:
	var def := _level_def(current_level)
	var dy := _level_hud_dy
	_draw_picture_icon(def, Vector2(122.0 + _level_ui_left, 167.0 + dy), 8.0, 1.0)
	_text(HORIZONTAL_ALIGNMENT_LEFT, 180.0 + _level_ui_left, -1, 164.0 + dy, _t("level_picture_hint"), 24, C_CREAM, true, 0)
	_text(HORIZONTAL_ALIGNMENT_LEFT, 180.0 + _level_ui_left, -1, 198.0 + dy, _t("picture_cells_left") % [_empty_cell_count(), level_picture_deck.size()], 18, _a(C_CREAM, 0.70), false, 0)

func _draw_picture_mistake(boff: Vector2) -> void:
	if level_picture_wrong_mask == 0:
		return
	var pulse := 0.58 + 0.18 * sin(game_time * 18.0)
	var sx := 0.0
	var sy := 0.0
	var n := 0
	for idx in 64:
		if not (level_picture_wrong_mask & (1 << idx)):
			continue
		var r := Rect2(BOARD_ORIGIN + Vector2(idx % 8, idx / 8) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
		draw_texture_rect(tex_white, r, false, Color(1.0, 0.18, 0.12, pulse))
		draw_rect(r.grow(-3.0), Color(1.0, 0.90, 0.80, 0.90), false, 3.0)
		sx += float(idx % 8) + 0.5
		sy += float(idx / 8) + 0.5
		n += 1
	if n > 0:
		var center := BOARD_ORIGIN + Vector2(sx / float(n), sy / float(n)) * BOARD_CELL + boff
		_draw_emoji("❌", center, 96, 1.0)

func _boss_intro_center() -> Vector2:
	var p := clampf((level_boss_intro_t - 0.15) / 0.90, 0.0, 1.0)
	var e := p * p * (3.0 - 2.0 * p)
	return _level_boss_center() + Vector2(0.0, (1.0 - e) * 310.0)

func _draw_boss_intro_behind() -> void:
	if level_boss_intro_t < 1.05:
		if level_boss_intro_t > 0.15:
			_draw_boss_monster(_boss_intro_center(), 23.0, level_boss_color, level_boss_stun, 1.0, true)
		return
	_draw_boss_panel()
	_draw_boss_hud()

func _draw_boss_panel() -> void:
	var boss_sb := StyleBoxFlat.new()
	boss_sb.bg_color = Color(0.075, 0.03, 0.025, 0.96)
	boss_sb.set_corner_radius_all(26)
	var boss_info := _boss_color_info(level_boss_color)
	var bcol: Color = boss_info.color
	boss_sb.border_color = Color(bcol.r, bcol.g, bcol.b, 0.55)
	boss_sb.set_border_width_all(2)
	boss_sb.shadow_color = Color(0, 0, 0, 0.34)
	boss_sb.shadow_size = 14
	boss_sb.shadow_offset = Vector2(0, 8)
	var dy := _level_hud_dy
	var panel_x := 56.0
	var panel_w := 608.0
	if _layout_mode != "phone":
		panel_x = 92.0
		panel_w = 536.0
	draw_style_box(boss_sb, Rect2(_level_ui_left + panel_x, 88.0 + dy, panel_w, 144))

func _draw_boss_hud() -> void:
	if not level_boss_active and not level_boss_intro_active:
		return
	var intro := level_boss_intro_active and not level_boss_active
	var center := _level_boss_center()
	var off := Vector2.ZERO
	var tilt := 0.0
	var squash := Vector2.ONE
	var pain := clampf(level_boss_pain_t / 0.75, 0.0, 1.0)
	if level_boss_knock_t > 0.0:
		var kp := clampf(level_boss_knock_t / maxf(level_boss_knock_total, 0.001), 0.0, 1.0)
		var wobble := 0.6 + 0.4 * cos((1.0 - kp) * PI * 3.0)
		off += level_boss_knock_vec * kp * wobble
		tilt = clampf(level_boss_knock_vec.x * 0.012, -0.45, 0.45) * kp + sin(game_time * 30.0) * 0.07 * kp
	if pain > 0.0:
		off += Vector2(sin(game_time * 88.0), cos(game_time * 73.0)) * 5.5 * pain
		squash = Vector2(1.0 + 0.12 * pain, 1.0 - 0.11 * pain)
	if level_boss_hit_t > 0.0:
		off.x += sin(game_time * 65.0) * 4.0 * clampf(level_boss_hit_t / 0.5, 0.0, 1.0)
	if level_boss_cast_t > 0.0:
		off.y -= sin(clampf(level_boss_cast_t / 0.45, 0.0, 1.0) * PI) * 8.0
	if intro:
		draw_set_transform(_boss_intro_center() + off, 0.0, Vector2.ONE)
		_draw_boss_monster(Vector2.ZERO, 23.0, level_boss_color, level_boss_stun, 1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		var draw_center := center + off
		draw_center.y += sin(bg_time * 2.3) * 2.0
		var boss_size := 23.0 * (1.0 + 0.012 * sin(bg_time * 3.1))
		draw_set_transform(draw_center, tilt, squash)
		_draw_boss_monster(Vector2.ZERO, boss_size, level_boss_color, level_boss_stun, 1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var label_x := _level_ui_left + (88.0 if _layout_mode == "phone" else 120.0)
	if level_boss_stun > 0:
		_text(HORIZONTAL_ALIGNMENT_LEFT, label_x, -1, 120.0 + _level_hud_dy, _t("boss_stunned"), 17, SKINS[skin_index].accent, true, 0)
	else:
		var color_label := _t(str(_boss_color_info(level_boss_color).get("label", "color_blue")))
		_text(HORIZONTAL_ALIGNMENT_LEFT, label_x, -1, 120.0 + _level_hud_dy, "%s: %s" % [_t("level_type_boss"), color_label], 17, _a(C_CREAM, 0.55), false, 0)
	var stats_a := 1.0 if level_boss_active else clampf((level_boss_intro_t - 1.0) / 0.3, 0.0, 1.0)
	if stats_a <= 0.0:
		return
	var bar := Rect2(_level_ui_left + 210.0, 198.0 + _level_hud_dy, 300, 12)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.04, 0.03, 0.92 * stats_a)
	bg.set_corner_radius_all(6)
	draw_style_box(bg, bar)
	var ratio := clampf(float(level_boss_hp) / maxf(1.0, float(level_boss_max_hp)), 0.0, 1.0)
	if ratio > 0.0:
		var fill := StyleBoxFlat.new()
		var info := _boss_color_info(level_boss_color)
		var fcol: Color = info.color
		if bool(info.get("rainbow", false)):
			fcol = Color.from_hsv(fposmod(bg_time * 0.18, 1.0), 0.66, 1.0, 1.0)
		fill.bg_color = Color(fcol.r, fcol.g, fcol.b, stats_a)
		fill.set_corner_radius_all(6)
		draw_style_box(fill, Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)))
	_text(HORIZONTAL_ALIGNMENT_CENTER, _level_ui_left, _level_ui_w, 227.0 + _level_hud_dy, _t("boss_lines") % maxi(level_boss_hp, 0), 18, _a(C_CREAM, stats_a), true, 0)

func _draw_level_hud() -> void:
	var dy := _level_hud_dy
	var panel_x := 60.0
	var panel_w := 600.0
	if _layout_mode != "phone":
		panel_x = 92.0
		panel_w = 536.0
	_text(HORIZONTAL_ALIGNMENT_CENTER, _level_ui_left, _level_ui_w, _level_title_y, _t("level") % (current_level + 1), 30, C_CREAM, true, 6)
	if level_type == "boss":
		if not level_boss_active and not level_boss_intro_active:
			return
		if level_boss_intro_active:
			return
		_draw_boss_panel()
		_draw_boss_hud()
		return
	draw_style_box(_hud_sb, Rect2(_level_ui_left + panel_x, 106.0 + dy, panel_w, 122))
	if level_type == "gems":
		_draw_gem_hud()
	elif level_type == "cannon":
		_draw_cannon_hud()
	elif level_type == "picture":
		_draw_picture_hud()

func _draw_level_effects() -> void:
	for gp in level_gem_pops:
		var age := clampf(float(gp.t) / 0.62, 0.0, 1.0)
		var pos: Vector2 = gp.p + Vector2(0, -56.0 * _ease_out_cubic(age))
		_draw_gem_icon(int(gp.gem), pos, 38.0 + 6.0 * (1.0 - age), 1.0 - age)
	var target := _level_boss_center()
	for b in boss_bombs:
		if float(b.delay) > 0.0:
			continue
		if not bool(b.get("impacted", false)):
			var p := clampf(float(b.t) / maxf(float(b.dur), 0.001), 0.0, 1.0)
			var e := _ease_out_cubic(p)
			var start: Vector2 = b.start
			var pos: Vector2 = start.lerp(target, e)
			pos.y -= sin(e * PI) * 190.0
			for k in 4:
				var tp_p := clampf(p - float(k) * 0.075, 0.0, 1.0)
				if tp_p <= 0.0:
					continue
				var te := _ease_out_cubic(tp_p)
				var tp: Vector2 = start.lerp(target, te)
				tp.y -= sin(te * PI) * 190.0
				draw_circle(tp, 12.0 - float(k) * 2.4, Color(1.0, 0.80, 0.38, 0.30 - float(k) * 0.065))
			var pop := _ease_out_back(clampf(p * 4.0, 0.0, 1.0))
			var bomb_scale := 0.35 + 0.65 * pop
			var rot := float(b.get("rot", 0.0)) + float(b.get("spin", 0.0)) * float(b.t)
			draw_circle(pos, 26.0 * bomb_scale, Color(1.0, 0.72, 0.28, 0.16))
			_draw_emoji("💣", pos, 56, 1.0, bomb_scale, rot)
			var fuse := pos + Vector2(sin(rot) * 18.0, -cos(rot) * 18.0)
			draw_circle(fuse, 4.0 + 2.5 * absf(sin(game_time * 26.0)), Color(1.0, 0.86, 0.35, 0.9))
		else:
			var ep := clampf(float(b.explode_t) / 0.34, 0.0, 1.0)
			var ea := 1.0 - ep
			_draw_emoji("💥", target, int(66 + 100.0 * ep), ea * 0.95 + 0.05, 1.0, ep * 0.7)
			draw_arc(target, 28.0 + 140.0 * ep, 0.0, TAU, 48, Color(1.0, 0.86, 0.4, 0.75 * ea), 7.0 * ea + 1.0, true)
	for proj in boss_projectiles:
		if float(proj.get("delay", 0.0)) > 0.0:
			continue
		var p := clampf(float(proj.t) / maxf(float(proj.dur), 0.001), 0.0, 1.0)
		var e := _ease_out_cubic(p)
		var pos: Vector2 = Vector2(proj.start).lerp(Vector2(proj.target), e)
		pos.y -= sin(e * PI) * 95.0
		var sz := 34.0 * (1.0 - 0.18 * p)
		var pcol := _boss_color_for(level_boss_color, 0)
		draw_circle(pos + Vector2(0, 3), sz * 0.62, Color(0, 0, 0, 0.18))
		draw_texture_rect(tex_white, Rect2(pos - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), false, pcol)
	for tr in boss_piece_throws:
		var t := float(tr.t)
		if t < 0.0:
			continue
		var grab := float(tr.grab)
		var hold := float(tr.hold)
		var throw_d := float(tr.throw)
		var piece: Dictionary = tr.piece
		var boss_pos := _level_boss_center() + Vector2(0.0, 2.0)
		var start_pos: Vector2 = tr.start
		var target_pos: Vector2 = tr.target
		_draw_boss_piece(piece, target_pos, BOARD_CELL, tr.cells, 0.14, 0.0)
		if t < grab:
			var e3 := _ease_out_cubic(clampf(t / grab, 0.0, 1.0))
			var pos3 := start_pos.lerp(boss_pos, e3)
			pos3.y -= sin(e3 * PI) * 55.0
			var cell3 := lerpf(float(tr.start_cell), 17.0, e3)
			_draw_flying_shadow(pos3, piece, cell3, 0.55)
			draw_arc(start_pos, 18.0 + 30.0 * e3, 0.0, TAU, 24, Color(1, 1, 1, 0.4 * (1.0 - e3)), 3.0, true)
			_draw_piece(piece, pos3, cell3, 1.0)
		elif t < grab + hold:
			var hp := clampf((t - grab) / hold, 0.0, 1.0)
			var pos4 := boss_pos + Vector2(0.0, -8.0 * sin(hp * PI))
			var cell4 := 17.0 + 2.0 * sin(hp * PI)
			_draw_flying_shadow(pos4, piece, cell4, 0.6)
			_draw_boss_piece(piece, pos4, cell4, tr.cells, 1.0, 1.0 - hp * 0.55)
		else:
			var p3 := clampf((t - grab - hold) / throw_d, 0.0, 1.0)
			var e4 := p3 * p3
			var pos5 := boss_pos.lerp(target_pos, e4)
			pos5.y -= sin(e4 * PI) * 70.0
			var cell5 := lerpf(19.0, BOARD_CELL, e4)
			for k in 3:
				var pp := clampf(p3 - float(k + 1) * 0.09, 0.0, 1.0)
				var pe := pp * pp
				var ghost := boss_pos.lerp(target_pos, pe)
				ghost.y -= sin(pe * PI) * 70.0
				_draw_boss_piece(piece, ghost, lerpf(19.0, BOARD_CELL, pe), tr.cells, 0.16 - float(k) * 0.04, 0.0)
			_draw_flying_shadow(pos5, piece, cell5, 1.0)
			_draw_boss_piece(piece, pos5, cell5, tr.cells, 1.0, 0.0)
	for ring in boss_impact_rings:
		var rp := clampf(float(ring.t) / maxf(float(ring.dur), 0.001), 0.0, 1.0)
		var rc: Color = ring.col
		draw_arc(Vector2(ring.pos), 34.0 + 150.0 * _ease_out_cubic(rp), 0.0, TAU, 48, Color(rc.r, rc.g, rc.b, (1.0 - rp) * 0.8), 8.0 * (1.0 - rp) + 1.5, true)

func _draw_boss_piece(piece: Dictionary, center: Vector2, cell: float, cells: Array, alpha := 1.0, flash := 0.0) -> void:
	var origin := center - Vector2(float(piece.w), float(piece.h)) * cell * 0.5
	var idx := 0
	for c in piece.cells:
		var r := Rect2(origin + Vector2(float(c.x), float(c.y)) * cell, Vector2(cell, cell)).grow(-1.0)
		var ci := int(cells[idx]) if idx < cells.size() else 0
		idx += 1
		var col := _boss_color_for(level_boss_color, ci)
		draw_rect(r.grow(4.0 + cell * 0.12), Color(col.r, col.g, col.b, 0.22 * alpha))
		if flash > 0.0:
			col = col.lerp(Color.WHITE, clampf(flash, 0.0, 1.0))
		draw_texture_rect(tex_white, r, false, Color(col.r, col.g, col.b, alpha))

func _draw_flying_shadow(center: Vector2, piece: Dictionary, cell: float, alpha: float) -> void:
	var w := maxf(26.0, float(piece.w) * cell * 0.9)
	draw_circle(center + Vector2(0.0, float(piece.h) * cell * 0.55 + 22.0), w * 0.5, Color(0, 0, 0, 0.16 * alpha))

func _draw_boss_flyers() -> void:
	if level_boss_flyers.is_empty():
		return
	var fade := 1.0
	if level_boss_intro_active:
		fade = clampf((BOSS_INTRO_DURATION - level_boss_intro_t) / 0.35, 0.0, 1.0)
	for f in level_boss_flyers:
		var piece: Dictionary = f.piece
		draw_set_transform(f.pos, float(f.rot), Vector2.ONE)
		_draw_piece(piece, Vector2.ZERO, float(f.cell), fade)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_monster_event_flyers() -> void:
	var fade := clampf((MONSTER_EVENT_DURATION - monster_event_t) / 0.4, 0.0, 1.0)
	for f in monster_event_flyers:
		var piece: Dictionary = f.piece
		draw_set_transform(f.pos, float(f.rot), Vector2.ONE)
		_draw_piece(piece, Vector2.ZERO, float(f.cell), fade)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not monster_event_hitter.is_empty() and (monster_event_t >= 0.45 or str(monster_event_hitter.mode) == "bounce"):
		var h := monster_event_hitter
		if str(h.mode) == "aim":
			var dir: Vector2 = (Vector2(h.target) - Vector2(h.start)).normalized()
			draw_line(Vector2(h.pos) - dir * 82.0, Vector2(h.pos), Color(1.0, 0.86, 0.40, 0.22 * fade), 10.0, true)
			draw_circle(Vector2(h.pos), 44.0, Color(1.0, 0.86, 0.40, 0.14 * fade))
		draw_set_transform(h.pos, float(h.rot), Vector2.ONE)
		_draw_piece(h.piece, Vector2.ZERO, float(h.cell), fade)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var age := monster_event_t - MONSTER_HIT_TIME
	if age >= 0.0 and age < 0.32:
		var a := 1.0 - age / 0.32
		_draw_emoji("💥", _monster_event_head(), 62 + int(age * 180.0), a, 1.0, 0.0)

func _draw_boss_intro_flash() -> void:
	if not level_mode or not level_boss_intro_active or screen != Screen.GAME:
		return
	var t := level_boss_intro_t
	var a := 0.0
	if t < 0.18:
		a = (1.0 - t / 0.18) * 0.34
	if t >= 0.95 and t < 1.35:
		a = maxf(a, (1.0 - absf(t - 1.15) / 0.20) * 0.42)
	if a > 0.0:
		draw_rect(Rect2(-160, -160, W + 320, H + 320), Color(1.0, 0.90, 0.74, a))
	if t >= 1.05 and t < 1.60:
		var p := (t - 1.05) / 0.55
		draw_arc(_level_boss_center(), 78.0 + 235.0 * p, 0.0, TAU, 64, Color(1.0, 0.83, 0.5, (1.0 - p) * 0.62), 7.0)

func _draw_level_tile(index: int) -> void:
	var rect := _level_tile_rect(index)
	var locked := index > level_progress
	var completed := index < level_progress
	var current := index == level_progress
	var h := float(hover_anim.get("level_%d" % index, 0.0))
	var tcol := _level_type_color(index)
	var base := Color(0.20, 0.075, 0.05, 0.88)
	if locked:
		base = Color(0.15, 0.065, 0.045, 0.72)
	elif completed:
		base = base.lerp(tcol, 0.18 + 0.04 * h)
	else:
		base = base.lerp(tcol, 0.25 + 0.08 * h)
	var border := Color(1, 1, 1, 0.08)
	if completed:
		border = Color(0.58, 1.0, 0.55, 0.52)
	elif current:
		border = SKINS[skin_index].accent
	elif not locked:
		border = Color(tcol.r, tcol.g, tcol.b, 0.45)
	var sb := StyleBoxFlat.new()
	sb.bg_color = base
	sb.set_corner_radius_all(22)
	sb.border_color = border
	sb.set_border_width_all(2 if not current else 3)
	sb.shadow_color = Color(0, 0, 0, 0.22 if not locked else 0.10)
	sb.shadow_size = 8 if not locked else 4
	sb.shadow_offset = Vector2(0, 4)
	draw_style_box(sb, rect)
	var number_col := C_CREAM if not locked else _a(C_CREAM, 0.25)
	if current:
		number_col = C_CREAM
	var number_y := rect.position.y + rect.size.y * 0.35
	var icon_y := rect.position.y + rect.size.y * 0.62
	var label_y := rect.position.y + rect.size.y * 0.93
	_text(HORIZONTAL_ALIGNMENT_CENTER, rect.position.x, rect.size.x, number_y, str(index + 1), 40, number_col, true, 0)
	var center_x := rect.position.x + rect.size.x * 0.5
	if locked:
		_draw_emoji("🔒", Vector2(center_x, icon_y), 28, 0.70)
	else:
		var def := _level_def(index)
		var tp := str(def.get("type", "gems"))
		if tp == "picture":
			_draw_picture_icon(def, Vector2(center_x, icon_y), 5.0, 1.0)
		elif tp == "boss":
			var boss: Dictionary = def.get("boss", {})
			_draw_boss_monster(Vector2(center_x, icon_y), 8.0, str(boss.get("color", "blue")), 0, 1.0, false)
		elif tp == "cannon":
			draw_texture_rect(tex_cannon, Rect2(center_x - 32.0, icon_y - 25.0, 64.0, 48.0), false)
		else:
			var active := _level_active_targets(def)
			var icon_size := 24.0
			var gap := 5.0
			if active.size() == 2:
				icon_size = 22.0
			elif active.size() >= 3:
				icon_size = 18.0
				gap = 3.5
			var total := float(active.size()) * icon_size + float(maxi(0, active.size() - 1)) * gap
			var x := center_x - total * 0.5
			for g in active:
				_draw_gem_icon(int(g), Vector2(x + icon_size * 0.5, icon_y), icon_size)
				x += icon_size + gap
		if completed:
			_draw_emoji("✅", Vector2(rect.position.x + rect.size.x - 18.0, rect.position.y + 20.0), 18)
	var label_col := C_CREAM if not locked else _a(C_CREAM, 0.28)
	_text(HORIZONTAL_ALIGNMENT_CENTER, rect.position.x, rect.size.x, label_y, _level_type_label(index), 13, label_col, false, 0)

func _draw_levels() -> void:
	_draw_levels_grid()
	_draw_levels_bands()
	_draw_winter_weather(0.5)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, _levels_title_y, _t("tasks"), 52, C_CREAM, true, 10)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, _levels_progress_y, _t("levels_progress") % [mini(level_progress, LEVEL_COUNT), LEVEL_COUNT], 22, _a(C_CREAM, 0.65), false, 0)
	_draw_levels_scrollbar()
	_draw_block_button(R_LEVELS_BACK, "levels_back", "orange", _t("back"), 30, C_CREAM, 1.0, 4)
	var notice_y := 1224.0 if _layout_mode == "phone" else H - 20.0
	if _notice_t > 0.0:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, notice_y, _notice_text, 20, SKINS[skin_index].accent, true, 4)
	elif level_progress >= LEVEL_COUNT:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, notice_y, _t("all_levels_done"), 20, SKINS[skin_index].accent, true, 4)

func _draw_levels_grid() -> void:
	var vp := _levels_viewport_rect()
	for i in LEVEL_COUNT:
		var rect := _level_tile_rect(i)
		if rect.end.y < vp.position.y or rect.position.y > vp.end.y:
			continue
		_draw_level_tile(i)

func _draw_levels_bands() -> void:
	if _bg_tex == null:
		return
	var stage := _visible_stage_rect
	if stage.size.x <= 0.0 or stage.size.y <= 0.0:
		return
	var tex_size := _bg_tex.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return
	var vp := _levels_viewport_rect()
	var top_band := Rect2(0.0, -60.0, W, vp.position.y + 60.0)
	var bottom_top := vp.end.y
	var bottom_h := maxf(H + 80.0, stage.end.y + 80.0) - bottom_top
	var bottom_band := Rect2(0.0, bottom_top, W, bottom_h)
	for band in [top_band, bottom_band]:
		if band.size.y <= 0.0:
			continue
		var src := Rect2(
			(band.position - stage.position) / stage.size * tex_size,
			band.size / stage.size * tex_size
		)
		draw_texture_rect_region(_bg_tex, band, src, Color(1, 1, 1, 1))

func _draw_levels_scrollbar() -> void:
	if levels_scroll_max <= 0.5:
		return
	var vp := _levels_viewport_rect()
	var content_h := _levels_content_bottom() - LEVEL_GRID_ORIGIN.y
	if content_h <= 0.0 or vp.size.y <= 0.0:
		return
	var track_h := vp.size.y
	var thumb_h := clampf(track_h * (vp.size.y / content_h), 36.0, track_h)
	var t := clampf(levels_scroll / levels_scroll_max, 0.0, 1.0)
	var track_x := LEVEL_GRID_ORIGIN.x + float(LEVEL_GRID_COLS - 1) * LEVEL_TILE_STEP.x + LEVEL_TILE_SIZE.x + 10.0
	if track_x + 8.0 > W - 6.0:
		track_x = W - 14.0
	draw_rect(Rect2(track_x, vp.position.y, 5.0, track_h), Color(1, 1, 1, 0.10))
	draw_rect(Rect2(track_x, vp.position.y + (track_h - thumb_h) * t, 5.0, thumb_h), Color(1, 1, 1, 0.55))

func _draw_callout_text(text: String, size: int, alpha: float, energy := 1.0) -> void:
	var chars: Array = []
	var widths: Array = []
	var total := 0.0
	for i in text.length():
		var ch := text.substr(i, 1)
		var w := font_bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		chars.append(ch)
		widths.append(w)
		total += w
	var x := -total * 0.5
	for i in chars.size():
		var ch: String = chars[i]
		if ch != " ":
			var hue := fposmod(game_time * 1.4 * energy + float(i) * 0.14, 1.0)
			var cc := Color.from_hsv(hue, 0.78, 1.0, alpha)
			var yoff := sin(game_time * 9.0 * energy + float(i) * 0.55) * 2.5 * energy
			if energy > 1.5:
				var hue2 := fposmod(hue + 0.5, 1.0)
				draw_string_outline(font_bold, Vector2(x, yoff), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 24, Color.from_hsv(hue2, 0.9, 1.0, alpha * 0.55))
			draw_string_outline(font_bold, Vector2(x, yoff), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 14, _a(C_OUTLINE, alpha))
			draw_string(font_bold, Vector2(x, yoff), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size, cc)
		x += float(widths[i])

func _draw_line_fx(boff: Vector2) -> void:
	for lf in line_fx:
		var p := clampf(float(lf.t) / maxf(float(lf.dur), 0.001), 0.0, 1.0)
		var e := _ease_out_cubic(p)
		var a := 1.0 - p
		var row := int(lf.row)
		var col := int(lf.col)
		var rect: Rect2
		if col < 0:
			rect = Rect2(BOARD_ORIGIN + Vector2(0.0, float(row)) * BOARD_CELL + boff, Vector2(8.0, 1.0) * BOARD_CELL)
		else:
			rect = Rect2(BOARD_ORIGIN + Vector2(float(col), 0.0) * BOARD_CELL + boff, Vector2(1.0, 8.0) * BOARD_CELL)
		var hue := fposmod(game_time * 1.1 + float(row + col) * 0.09, 1.0)
		var shrink := rect.size * 0.35 * e
		draw_rect(Rect2(rect.position + shrink, rect.size - shrink * 2.0), Color(1, 1, 1, 0.52 * a))
		draw_rect(rect.grow(2.0 + 16.0 * e), Color.from_hsv(hue, 0.85, 1.0, 0.50 * a), false, 3.0 + 4.0 * a)
		draw_arc(rect.get_center(), 30.0 + 230.0 * e, 0.0, TAU, 48, Color.from_hsv(fposmod(hue + 0.35, 1.0), 0.85, 1.0, 0.65 * a), 5.0 * a + 1.0, true)

func _draw_rainbow_fx() -> void:
	if rainbow_fx_t <= 0.0 or rainbow_fx_dur <= 0.0:
		return
	var p := clampf(1.0 - rainbow_fx_t / rainbow_fx_dur, 0.0, 1.0)
	var center := _callout_center
	if screen == Screen.GAME:
		center = BOARD_ORIGIN + Vector2(4.0, 4.0) * BOARD_CELL
	for i in 4:
		var rp := clampf((p - float(i) * 0.07) / 0.66, 0.0, 1.0)
		if rp <= 0.0 or rp >= 1.0:
			continue
		var radius := 60.0 + 420.0 * _ease_out_cubic(rp)
		draw_arc(center, radius, 0.0, TAU, 64, Color.from_hsv(fposmod(game_time * 1.3 + float(i) * 0.14, 1.0), 0.85, 1.0, (1.0 - rp) * 0.72), 10.0 * (1.0 - rp) + 2.0, true)
	var ray_fade := clampf((1.0 - p) * 1.6, 0.0, 1.0)
	for k in 14:
		var ang := game_time * 1.8 + float(k) * TAU / 14.0
		var dir := Vector2(cos(ang), sin(ang))
		var col := Color.from_hsv(fposmod(game_time * 1.5 + float(k) / 14.0, 1.0), 0.82, 1.0, 0.55 * ray_fade)
		draw_line(center + dir * 80.0, center + dir * (250.0 + 70.0 * sin(game_time * 5.0 + float(k))), col, 7.0 * ray_fade + 1.0, true)

func _draw_screen_flash(fa: float) -> void:
	if flash_rainbow:
		for i in 4:
			var col := Color.from_hsv(fposmod(game_time * 2.4 + float(i) * 0.25, 1.0), 0.85, 1.0, 0.10 * fa)
			draw_rect(_visible_stage_rect, col)
		draw_rect(_visible_stage_rect, Color(1, 1, 1, 0.16 * fa * fa))
	else:
		draw_rect(_visible_stage_rect, Color(flash_col.r, flash_col.g, flash_col.b, 0.18 * fa * fa))

func _draw_game() -> void:
	var sk: Dictionary = SKINS[skin_index]
	var sid: String = sk.id
	var boff := Vector2(sin(game_time * 90.0), cos(game_time * 77.0)) * shake
	var boss_shake_p := 0.0
	if level_mode and level_boss_pain_t > 0.0:
		boss_shake_p = clampf(level_boss_pain_t / 0.7, 0.0, 1.0)
	if level_mode and level_type == "boss" and level_boss_intro_active:
		_draw_boss_intro_behind()
	if monster_event_active:
		_draw_monster_event_behind()
	if (level_mode and level_type == "boss" and level_boss_intro_active) or monster_event_active:
		var opaque_board := StyleBoxFlat.new()
		opaque_board.bg_color = Color(sk.panel.r, sk.panel.g, sk.panel.b, 1.0)
		opaque_board.set_corner_radius_all(28)
		var board_px := BOARD_CELL * 8.0 + 32.0
		draw_style_box(opaque_board, Rect2(BOARD_ORIGIN + boff - Vector2(16, 16), Vector2(board_px, board_px)))
	var board_px := BOARD_CELL * 8.0 + 32.0
	draw_style_box(_panel_sb, Rect2(BOARD_ORIGIN + boff - Vector2(16, 16), Vector2(board_px, board_px)))
	for y in 8:
		for x in 8:
			var idx: int = y * 8 + x
			if board & (1 << idx):
				continue
			var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
			if level_mode and level_type == "picture":
				var ghost: Color = PICTURE_COLORS[clampi(level_picture_fill, 0, PICTURE_COLOR_COUNT - 1)]
				var ghost_a := 0.34 + 0.04 * sin(bg_time * 2.0 + float(x + y) * 0.4)
				draw_texture_rect(tex_white, r, false, Color(ghost.r, ghost.g, ghost.b, ghost_a))
			else:
				draw_texture_rect(empty_tex[sid], r, false)
	for y in 8:
		for x in 8:
			var idx: int = y * 8 + x
			if not (board & (1 << idx)):
				continue
			if monster_event_active or (level_mode and level_boss_intro_active):
				continue
			if level_mode and (boss_pending_mask & (1 << idx)) != 0:
				continue
			var cell_off := boff
			if boss_shake_p > 0.0:
				cell_off += Vector2(sin(game_time * 92.0 + float(idx) * 2.17), cos(game_time * 81.0 + float(idx) * 1.63)) * 3.8 * boss_shake_p
			var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * BOARD_CELL + cell_off, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
			var use_boss_block := level_mode and (boss_cells & (1 << idx)) != 0
			var block_tex: Texture2D = skin_tex[sid][int(colors[idx]) % COLOR_COUNT]
			var block_tint := Color(1, 1, 1, 1)
			if level_mode and level_type == "picture":
				block_tex = tex_white
				block_tint = PICTURE_COLORS[clampi(int(colors[idx]), 0, PICTURE_COLOR_COUNT - 1)]
			if use_boss_block:
				block_tex = tex_white
				block_tint = _boss_block_color(idx)
			var pop := float(cell_pop.get(idx, 1.0))
			if pop < 1.0:
				var sc := 0.55 + 0.45 * _ease_out_back(pop)
				draw_set_transform(r.get_center(), 0.0, Vector2(sc, sc))
				draw_texture_rect(block_tex, Rect2(-r.size * 0.5, r.size), false, block_tint)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_texture_rect(block_tex, r, false, block_tint)
			if level_mode and int(level_gems[idx]) >= 0:
				_draw_gem_icon(int(level_gems[idx]), r.get_center(), 38.0)
	for ca in clear_anims:
		var cells: Array = ca.cells
		var cis: Array = ca.cis
		for k in cells.size():
			var age := float(ca.t) - k * 0.008
			if age < 0.0 or age > float(ca.dur):
				continue
			var idx: int = cells[k]
			var r := Rect2(BOARD_ORIGIN + Vector2(idx % 8, idx / 8) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
			var tex: Texture2D = skin_tex[sid][int(cis[k]) % COLOR_COUNT]
			if age < 0.12:
				draw_texture_rect(tex, r, false)
				var x := idx % 8
				var y := idx / 8
				var hue := fposmod(game_time * 1.2 + float(x + y) * 0.10, 1.0)
				var ra := 0.62 + 0.12 * sin(game_time * 9.0 + float(x + y) * 0.7)
				_draw_rainbow_cell(r, hue, ra)
			else:
				var p := clampf((age - 0.12) / (float(ca.dur) - 0.12), 0.0, 1.0)
				var sc3 := 1.06 * (1.0 - _ease_out_cubic(p))
				draw_set_transform(r.get_center(), 0.0, Vector2(sc3, sc3))
				draw_texture_rect(tex, Rect2(-r.size * 0.5, r.size), false, Color(1, 1, 1, 1.0 - p))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_line_fx(boff)
	if fever_t > 0.0 or monster_event_active:
		var fever_alpha := clampf(fever_t / 0.5, 0.0, 1.0) if fever_t > 0.0 else clampf((MONSTER_EVENT_DURATION - monster_event_t) / 0.5, 0.0, 1.0)
		_draw_fever_board(boff, fever_alpha)
	if level_mode and level_type == "picture" and level_picture_wrong_mask != 0:
		_draw_picture_mistake(boff)
	if reroll_phase == "out" and not monster_event_active:
		for i in 3:
			if i >= reroll_old_hand.size() or reroll_old_used[i]:
				continue
			var p: Dictionary = reroll_old_hand[i]
			var raw := clampf((reroll_t - float(i) * 0.035) / 0.28, 0.0, 1.0)
			var e := _ease_out_cubic(raw)
			var center := Vector2(SLOT_X[i], SLOT_Y[i] - 230.0 * e)
			var ws := 1.0 - 0.15 * raw
			draw_set_transform(center, 0.0, Vector2(ws, ws))
			_draw_piece(p, Vector2.ZERO, _tray_cell_for_hand(reroll_old_hand), 1.0 - raw)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif reroll_phase == "in" and not monster_event_active:
		for i in 3:
			if i >= hand.size() or hand_used[i]:
				continue
			var p: Dictionary = hand[i]
			var raw := clampf((reroll_t - float(i) * 0.06) / 0.40, 0.0, 1.0)
			if raw <= 0.0:
				continue
			var e := _ease_out_cubic(raw)
			var center := Vector2(SLOT_X[i], SLOT_Y[i] + (1.0 - e) * 260.0)
			var ws := 0.85 + 0.15 * e
			draw_set_transform(center, 0.0, Vector2(ws, ws))
			_draw_piece(p, Vector2.ZERO, _tray_cell_for_hand(hand), raw)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif not monster_event_active:
		for i in hand.size():
			if hand_used[i] or drag_index == i:
				continue
			var p: Dictionary = hand[i]
			var wd := i * 0.07
			var wp := clampf((wave_t - wd) / 0.24, 0.0, 1.0)
			if wp <= 0.0:
				continue
			var we := _ease_out_cubic(wp)
			var center := _hand_slot_pos(i) + Vector2(0.0, (1.0 - we) * 44.0)
			var ws := 0.82 + 0.18 * we
			draw_set_transform(center, 0.0, Vector2(ws, ws))
			_draw_piece(p, Vector2.ZERO, _tray_cell_for_hand(hand), we)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if drag_index >= 0 and drag_index < hand.size():
		var p: Dictionary = hand[drag_index]
		var center := mouse_pos - drag_pick + Vector2(0, -_drag_lift(p))
		var anchor := _drag_anchor(p, center)
		if _can_place(p, anchor):
			var full := _full_lines(board | _placement_mask(p, anchor))
			var picture_level := level_mode and level_type == "picture"
			for c in p.cells:
				var r := Rect2(BOARD_ORIGIN + Vector2(anchor.x + c.x, anchor.y + c.y) * BOARD_CELL + boff, Vector2(BOARD_CELL, BOARD_CELL)).grow(-1)
				if picture_level:
					var pcol: Color = PICTURE_COLORS[clampi(int(p.ci), 0, PICTURE_COLOR_COUNT - 1)]
					draw_texture_rect(tex_white, r, false, Color(pcol.r, pcol.g, pcol.b, 0.38))
				else:
					draw_texture_rect(skin_tex[sid][int(p.ci) % COLOR_COUNT], r, false, Color(1, 1, 1, 0.38))
			if full != 0 and not picture_level:
				_draw_rainbow_line(full, boff, game_time)
		draw_set_transform(center, 0.0, Vector2(1.06, 1.06))
		_draw_piece(p, Vector2.ZERO, BOARD_CELL, 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for s in sparks:
		var p := clampf(float(s.life) / float(s.max), 0.0, 1.0)
		var size := float(s.size) * (0.4 + 0.6 * p)
		var col: Color = s.c
		draw_texture_rect(tex_spark, Rect2(float(s.p.x) - size, float(s.p.y) - size, size * 2.0, size * 2.0), false, Color(col.r, col.g, col.b, p))
	for c in chips:
		var lp := clampf(float(c.life) / float(c.max), 0.0, 1.0)
		var alpha := clampf(lp * 3.0, 0.0, 1.0)
		var size := float(c.size) * (0.7 + 0.3 * lp)
		draw_set_transform(c.p, float(c.rot), Vector2.ONE)
		draw_texture_rect(skin_tex[sid][int(c.ci) % COLOR_COUNT], Rect2(-size * 0.5, -size * 0.5, size, size), false, Color(1, 1, 1, alpha))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if level_mode:
		_draw_boss_flyers()
	if monster_event_active:
		_draw_monster_event_flyers()
	if fever_t > 0.0:
		_draw_fever_pieces(clampf(fever_t / 0.5, 0.0, 1.0))
	if level_mode:
		_draw_level_hud()
		_draw_hearts(Vector2(-170, 0))
		_draw_undo_button(R_LEVEL_UNDO)
		_draw_reroll_button(R_REROLL)
		_draw_gear()
		_draw_level_effects()
		_draw_boss_intro_flash()
	else:
		if not monster_event_active or monster_event_t < MONSTER_HUD_HIDE:
			_draw_best_badge()
			_draw_undo_button(R_UNDO)
			_draw_reroll_button(R_REROLL)
			_draw_hearts()
			_draw_gear()
			var diamond_rect := Rect2(_score_center - Vector2(_score_diamond, _score_diamond) * 0.5, Vector2(_score_diamond, _score_diamond))
			draw_texture_rect(tex_diamond, diamond_rect, false, Color(1, 1, 1, 0.24 + 0.05 * sin(game_time * 2.2)))
			var sp := 1.0 + 0.06 * score_pulse
			draw_set_transform(_score_center, 0.0, Vector2(sp, sp))
			var score_dy := _score_font * 0.35
			_text(HORIZONTAL_ALIGNMENT_CENTER, -_level_ui_w * 0.5, _level_ui_w, score_dy, str(roundi(display_score)), _score_font, sk.accent, true, 10)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not level_mode:
		_draw_score_flyers()
	_draw_rainbow_fx()
	if not callout.is_empty():
		var t := float(callout.t)
		var dur := float(callout.dur)
		if t <= dur:
			var s: float
			if t < 0.16:
				s = 0.5 + 0.75 * _ease_out_cubic(t / 0.16)
			elif t < 0.30:
				s = 1.25 - 0.25 * _ease_out_cubic((t - 0.16) / 0.14)
			else:
				s = 1.0 + 0.02 * sin(t * 21.0)
			var a := 1.0 if t < dur - 0.32 else clampf((dur - t) / 0.32, 0.0, 1.0)
			var glow_hue := fposmod(game_time * 0.8 + t * 0.6, 1.0)
			var glow_col := Color.from_hsv(glow_hue, 0.75, 1.0, 0.16 * a)
			var is_unbelievable := str(callout.get("key", "")) == "unbelievable"
			var callout_pos := _callout_center - Vector2(0.0, 18.0 * t)
			if is_unbelievable:
				s *= 1.0 + 0.10 * sin(t * 24.0)
				var jitter_fade := clampf(1.0 - t / maxf(dur, 0.001), 0.0, 1.0)
				callout_pos += Vector2(sin(t * 96.0), cos(t * 83.0)) * 7.0 * jitter_fade
				glow_col = Color.from_hsv(fposmod(game_time * 2.2 + t * 0.8, 1.0), 0.85, 1.0, 0.34 * a)
			draw_set_transform(callout_pos, 0.0, Vector2(s, s))
			draw_texture_rect(tex_spark, Rect2(-330, -120, 660, 240), false, glow_col)
			if is_unbelievable:
				draw_texture_rect(tex_spark, Rect2(-420, -170, 840, 340), false, Color.from_hsv(fposmod(game_time * 1.8 + 0.4, 1.0), 0.85, 1.0, 0.18 * a))
			_draw_callout_text(str(callout.text), int(callout.get("size", 70)), a, 2.4 if is_unbelievable else 1.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if flash_t > 0.0 and flash_dur > 0.0:
		var fa := clampf(flash_t / flash_dur, 0.0, 1.0)
		_draw_screen_flash(fa)
	if _notice_t > 0.0:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, _notice_y, _notice_text, 20, SKINS[skin_index].accent, true, 4)
	if overlay_mode != "":
		_draw_overlay()

func _draw_overlay() -> void:
	var a := clampf(overlay_t, 0.0, 1.0)
	draw_rect(_visible_stage_rect, Color(0, 0, 0, 0.55 * a))
	if a <= 0.0:
		return
	var sk: Dictionary = SKINS[skin_index]
	var s := _overlay_scale * (0.9 + 0.1 * _ease_out_cubic(a))
	draw_set_transform(_overlay_center, 0.0, Vector2(s, s))
	var sb := StyleBoxFlat.new()
	sb.bg_color = _a(sk.panel, 0.97)
	sb.set_corner_radius_all(30)
	sb.border_color = Color(1, 1, 1, 0.12 * a)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.40 * a)
	sb.shadow_size = 22
	sb.shadow_offset = Vector2(0, 10)
	var panel_rect := Rect2(-290, -300, 580, 600)
	if overlay_mode == "report":
		panel_rect = Rect2(-330, -500, 660, 1000)
	draw_style_box(sb, panel_rect)
	if overlay_mode == "life":
		_text_local(-238, _t("no_moves"), 44, C_CREAM, true, 8, a)
		_text_local(-188, _t("use_life_q"), 24, _a(C_CREAM, 0.80), false, 0, a)
		_text_local(-146, _t("score"), 18, _a(C_CREAM, 0.55), false, 0, a)
		_text_local(-80, str(roundi(display_score)), 72, sk.accent, true, 10, a)
		_text_local(-28, _lives_text(lives), 18, _a(C_CREAM, 0.65), false, 0, a)
		_draw_overlay_block_button(Rect2(-200, 2, 400, 100), "ove_primary", "green", _t("use_life"), 30, C_DARK, a, 0)
		_draw_overlay_block_button(Rect2(-115, 112, 230, 70), "ove_secondary", "dark", _t("give_up"), 24, C_CREAM, a, 4)
		_draw_overlay_block_button(Rect2(-170, 194, 340, 64), "ove_report", "blue", _t("report_btn"), 21, C_CREAM, a, 4)
	elif overlay_mode == "level_life":
		_text_local(-238, _t("level") % (current_level + 1), 40, C_CREAM, true, 8, a)
		_text_local(-188, _t("level_life_q"), 24, _a(C_CREAM, 0.80), false, 0, a)
		_text_local(-132, _lives_text(lives), 20, _a(C_CREAM, 0.65), false, 0, a)
		_draw_overlay_block_button(Rect2(-200, 2, 400, 100), "ove_primary", "green", _t("use_life"), 30, C_DARK, a, 0)
		_draw_overlay_block_button(Rect2(-115, 112, 230, 70), "ove_secondary", "dark", _t("give_up"), 24, C_CREAM, a, 4)
		_draw_overlay_block_button(Rect2(-170, 194, 340, 64), "ove_report", "blue", _t("report_btn"), 21, C_CREAM, a, 4)
	elif overlay_mode == "report":
		_draw_report(loss_report, a)
	elif overlay_mode == "level_win" or overlay_mode == "level_lose":
		var is_win := overlay_mode == "level_win"
		var final_level := current_level >= LEVEL_COUNT - 1
		_text_local(-232, _t("level") % (current_level + 1), 20, _a(C_CREAM, 0.60), false, 0, a)
		if is_win and final_level:
			_text_local(-170, _t("all_levels_done"), 38, C_CREAM, true, 8, a)
		elif is_win:
			_text_local(-170, _t("level_win"), 44, C_CREAM, true, 8, a)
		else:
			_text_local(-184, _t("level_lose"), 44, C_CREAM, true, 8, a)
		if is_win:
			var sub_key := "level_win"
			if level_type == "boss":
				sub_key = "level_win_boss"
			elif level_type == "gems":
				sub_key = "level_win_gems"
			elif level_type == "cannon":
				sub_key = "level_win_cannon"
			elif level_type == "picture":
				sub_key = "level_win_picture"
			_text_local(-112, _t(sub_key), 22, _a(C_CREAM, 0.80), false, 0, a)
			if final_level:
				_draw_overlay_block_button(Rect2(-200, 64, 400, 104), "ove_primary", "green", _t("to_tasks"), 30, C_DARK, a, 0)
				_draw_overlay_block_button(Rect2(-115, 186, 230, 72), "ove_secondary", "dark", _t("main_menu"), 22, C_CREAM, a, 4)
			else:
				_draw_overlay_block_button(Rect2(-200, 64, 400, 104), "ove_primary", "green", _t("next_level"), 27, C_DARK, a, 0)
				_draw_overlay_block_button(Rect2(-115, 186, 230, 72), "ove_secondary", "dark", _t("to_tasks"), 22, C_CREAM, a, 4)
		else:
			var fail_text := _t("no_moves")
			if level_fail_reason == "cannon":
				fail_text = _t("level_fail_cannon")
			elif level_fail_reason == "picture_mistake":
				fail_text = _t("level_fail_picture")
			_text_local(-124, fail_text, 22, _a(C_CREAM, 0.80), false, 0, a)
			_draw_overlay_block_button(Rect2(-200, 2, 400, 100), "ove_primary", "green", _t("play_again"), 30, C_DARK, a, 0)
			_draw_overlay_block_button(Rect2(-115, 112, 230, 70), "ove_secondary", "dark", _t("to_tasks"), 22, C_CREAM, a, 4)
			_draw_overlay_block_button(Rect2(-170, 194, 340, 64), "ove_report", "blue", _t("report_btn"), 21, C_CREAM, a, 4)
	else:
		_text_local(-238, _t("game_over"), 50, C_CREAM, true, 10, a)
		_text_local(-180, _t("your_score"), 20, _a(C_CREAM, 0.60), false, 0, a)
		_text_local(-106, str(roundi(display_score)), 76, sk.accent, true, 10, a)
		_text_local(-38, _t("best") % best, 24, _a(C_CREAM, 0.78), false, 0, a)
		_draw_overlay_block_button(Rect2(-200, 2, 400, 100), "ove_primary", "green", _t("play_again"), 32, C_DARK, a, 0)
		_draw_overlay_block_button(Rect2(-115, 112, 230, 70), "ove_secondary", "dark", _t("main_menu"), 24, C_CREAM, a, 4)
		_draw_overlay_block_button(Rect2(-170, 194, 340, 64), "ove_report", "blue", _t("report_btn"), 21, C_CREAM, a, 4)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_settings() -> void:
	_draw_winter_weather(0.5)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, _settings_title_y, _t("settings"), 54, C_CREAM, true, 10)
	_draw_pill(R_TAB_AUDIO, _t("tab_audio"), settings_tab == 0, "tab_audio", 18)
	_draw_pill(R_TAB_SKINS, _t("tab_skins"), settings_tab == 1, "tab_skins", 18)
	_draw_pill(R_TAB_ACCOUNT, _t("tab_account"), settings_tab == 2, "tab_account", 18)
	_draw_pill(R_TAB_DEALER, _t("tab_dealer"), settings_tab == 3, "tab_dealer", 18)
	_draw_pill(R_TAB_LANGUAGE, _t("tab_language"), settings_tab == 4, "tab_language", 18)
	draw_style_box(_panel_sb, _settings_panel_rect)
	if settings_tab == 0:
		_draw_settings_audio()
	elif settings_tab == 1:
		_draw_settings_skins()
	elif settings_tab == 2:
		_draw_settings_account()
	elif settings_tab == 3:
		_draw_settings_dealer()
	else:
		_draw_settings_language()
	var settings_button_font := 26 if _layout_mode == "phone" else 22
	_draw_block_button(R_SETTINGS_BACK, "back", "orange", _t("back"), settings_button_font, C_CREAM, 1.0, 4)
	_draw_block_button(R_SETTINGS_TASKS, "settings_tasks", "green", _t("to_tasks"), settings_button_font, C_CREAM, 1.0, 4)
	_draw_block_button(R_SETTINGS_MENU, "settings_menu", "red", _t("main_menu"), settings_button_font, C_CREAM, 1.0, 4)
	if _notice_t > 0.0:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, _settings_notice_y, _notice_text, 20, SKINS[skin_index].accent, true, 4)
	else:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, _settings_notice_y, _t("settings_saved"), 18, _a(C_CREAM, 0.4), false, 0)
	if dealer_info_mode != "":
		_draw_dealer_info_modal()

func _draw_settings_audio() -> void:
	var dx := _settings_content_dx
	var dy := _settings_content_dy
	_text(HORIZONTAL_ALIGNMENT_LEFT, 100.0 + dx, -1, 326.0 + dy, _t("music"), 26, C_CREAM, true, 0)
	_text(HORIZONTAL_ALIGNMENT_RIGHT, 220.0 + dx, 400, 326.0 + dy, "%d%%" % roundi(music_volume * 100.0), 20, _a(C_CREAM, 0.6), false, 0)
	_draw_slider(R_MUSIC_TRACK, music_volume)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 398.0 + dy, _t("track"), 18, _a(C_CREAM, 0.55), false, 0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 164.0 + dx, 392, 456.0 + dy, _current_music_name(), 30, C_CREAM, true, 6)
	_draw_arrow(R_MUSIC_PREV, true, "music_prev")
	_draw_arrow(R_MUSIC_NEXT, false, "music_next")
	_draw_pill(R_MUSIC_CUSTOM, _t("load_music"), false, "music_custom", 22)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 574.0 + dy, _t("formats_audio"), 16, _a(C_CREAM, 0.35), false, 0)
	_text(HORIZONTAL_ALIGNMENT_LEFT, 100.0 + dx, -1, 606.0 + dy, _t("sfx"), 26, C_CREAM, true, 0)
	_text(HORIZONTAL_ALIGNMENT_RIGHT, 220.0 + dx, 400, 606.0 + dy, "%d%%" % roundi(sfx_volume * 100.0), 20, _a(C_CREAM, 0.6), false, 0)
	_draw_slider(R_SFX_TRACK, sfx_volume)
	_text(HORIZONTAL_ALIGNMENT_LEFT, 100.0 + dx, -1, 692.0 + dy, _t("narrator"), 26, C_CREAM, true, 0)
	_draw_switch(R_NARRATOR, voice_anim)
	_text(HORIZONTAL_ALIGNMENT_LEFT, 100.0 + dx, -1, 776.0 + dy, _t("vibration"), 26, C_CREAM, true, 0)
	_draw_switch(R_VIBRATION, vib_anim)

func _draw_settings_skins() -> void:
	var sk: Dictionary = SKINS[skin_index]
	var sid: String = sk.id
	var dx := _settings_content_dx
	var dy := _settings_content_dy
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 330.0 + dy, _t("skin"), 22, _a(C_CREAM, 0.65), false, 0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 402.0 + dy, _skin_name(sk).to_upper(), 38, C_CREAM, true, 8)
	var pop := 0.0
	if skin_pop_t < 0.3:
		pop = sin(skin_pop_t / 0.3 * PI) * 0.12
	draw_set_transform(Vector2(360.0 + dx, 544.0 + dy), 0.0, Vector2(1.0 + pop, 1.0 + pop))
	for i in COLOR_COUNT:
		var rx := -96.0 + float(i % 3) * 64.0
		var ry := -64.0 + float(i / 3) * 64.0
		draw_texture_rect(skin_tex[sid][i % COLOR_COUNT], Rect2(rx, ry, 64, 64), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_arrow(R_SKIN_LEFT, true, "skin_l")
	_draw_arrow(R_SKIN_RIGHT, false, "skin_r")
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 638.0 + dy, _t("skin_hint"), 18, _a(C_CREAM, 0.4), false, 0)
	_draw_pill(R_SKIN_UPLOAD, _t("skin_upload"), false, "skin_upload", 24)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 782.0 + dy, _t("formats_image"), 16, _a(C_CREAM, 0.35), false, 0)

func _draw_settings_account() -> void:
	var dy := _settings_content_dy
	if auth_login_active:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 322.0 + dy, _t("login_title") % _provider_label(auth_login_provider), 22, _a(C_CREAM, 0.65), false, 0)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 378.0 + dy, _t("login_hint"), 22, C_CREAM, true, 4)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 474.0 + dy, auth_user_code, 64, SKINS[skin_index].accent, true, 12)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 522.0 + dy, _t("login_wait"), 18, _a(C_CREAM, 0.6), false, 0)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 544.0 + dy, _t("login_copied"), 16, _a(C_CREAM, 0.4), false, 0)
		_draw_block_button(R_AUTH_OPEN, "auth_open", "blue", _t("login_open"), 28, C_CREAM, 1.0, 4)
		_draw_pill(R_AUTH_CANCEL, _t("login_cancel"), false, "auth_cancel", 24)
	elif auth_token != "":
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 322.0 + dy, _t("signed_in"), 20, _a(C_CREAM, 0.6), false, 0)
		var display := auth_name if auth_name != "" else auth_login
		if display.length() > 28:
			display = display.substr(0, 27) + "…"
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 378.0 + dy, display, 36, C_CREAM, true, 8)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 416.0 + dy, _t("signed_in_via") % _provider_label(auth_provider), 20, _a(C_CREAM, 0.6), false, 0)
		var remote_text := str(auth_remote_best) if auth_remote_best >= 0 else "—"
		var remote_level_text := str(auth_remote_level) if auth_remote_level >= 0 else "—"
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 460.0 + dy, _t("server_best") % [remote_text, remote_level_text], 20, C_CREAM, true, 4)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 492.0 + dy, _t("local_best") % [best, level_progress], 20, C_CREAM, true, 4)
		var status_text := _t("auto_sync")
		if auth_syncing:
			status_text = _t("syncing")
		elif auth_sync_failed:
			status_text = _t("auto_sync_offline")
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 524.0 + dy, status_text, 18, _a(C_CREAM, 0.55), false, 0)
		_draw_block_button(R_ACCOUNT_LOGOUT, "account_logout", "red", _t("logout"), 26, C_CREAM, 1.0, 4)
	else:
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 328.0 + dy, _t("tab_account"), 22, _a(C_CREAM, 0.65), false, 0)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 374.0 + dy, _t("account_intro_1"), 20, C_CREAM, true, 4)
		_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 400.0 + dy, _t("account_intro_2"), 20, C_CREAM, true, 4)
		_draw_provider_button("google", R_AUTH_GOOGLE, _t("login_google"), "auth_google")
		_draw_provider_button("github", R_AUTH_GITHUB, _t("login_github"), "auth_github")
		if auth_providers_loaded and not auth_server_ok:
			_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 676.0 + dy, _t("login_no_server"), 18, _a(C_CREAM, 0.55), false, 0)
		elif auth_providers_loaded and auth_providers.is_empty():
			_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 676.0 + dy, _t("login_no_providers"), 18, _a(C_CREAM, 0.55), false, 0)
		elif auth_providers_loaded and not auth_providers.has("google"):
			_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 676.0 + dy, _t("login_unavailable") % "Google", 18, _a(C_CREAM, 0.55), false, 0)
		elif auth_providers_loaded and not auth_providers.has("github"):
			_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 676.0 + dy, _t("login_unavailable") % "GitHub", 18, _a(C_CREAM, 0.55), false, 0)
		else:
			_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 676.0 + dy, _t("account_optional"), 18, _a(C_CREAM, 0.45), false, 0)
	_draw_repo_link()

func _draw_settings_dealer() -> void:
	var dy := _settings_content_dy
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 330.0 + dy, _t("dealer_title"), 22, _a(C_CREAM, 0.65), false, 0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 366.0 + dy, _t("dealer_hint"), 18, _a(C_CREAM, 0.4), false, 0)
	_draw_option_card(R_DEALER_CLASSIC, "dealer_classic", _t("dealer_classic"), _t("dealer_classic_short"), dealer_mode == "classic")
	_draw_option_card(R_DEALER_OLD, "dealer_old", _t("dealer_old"), _t("dealer_old_short"), dealer_mode == "old")
	_draw_dealer_info_icon(R_DEALER_INFO_CLASSIC, "dealer_info_classic")
	_draw_dealer_info_icon(R_DEALER_INFO_OLD, "dealer_info_old")
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 752.0 + dy, _t("dealer_scope_1"), 16, _a(C_CREAM, 0.42), false, 0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 778.0 + dy, _t("dealer_scope_2"), 16, _a(C_CREAM, 0.42), false, 0)

func _draw_settings_language() -> void:
	var dx := _settings_content_dx
	var dy := _settings_content_dy
	var system_language := _t("language_russian") if _detect_language() == "ru" else _t("language_english")
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 330.0 + dy, _t("language_title"), 22, _a(C_CREAM, 0.65), false, 0)
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 366.0 + dy, _t("language_hint"), 18, _a(C_CREAM, 0.4), false, 0)
	_draw_option_card(R_LANG_AUTO, "lang_auto", _t("language_system"), _t("language_system_desc") % system_language, language_setting == "auto")
	_draw_option_card(R_LANG_RU, "lang_ru", _t("language_russian"), _t("language_russian_desc"), language_setting == "ru")
	_draw_option_card(R_LANG_EN, "lang_en", _t("language_english"), _t("language_english_desc"), language_setting == "en")

func _draw_option_card(rect: Rect2, key: String, title: String, subtitle: String, selected: bool) -> void:
	var sk: Dictionary = SKINS[skin_index]
	var h := float(hover_anim.get(key, 0.0))
	var bg := Color(0.10, 0.035, 0.025, 0.55).lerp(Color(sk.accent.r, sk.accent.g, sk.accent.b, 0.14), 0.18 + 0.16 * h)
	if selected:
		bg = Color(sk.accent.r * 0.25 + 0.06, sk.accent.g * 0.25 + 0.02, sk.accent.b * 0.25 + 0.01, 0.88)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(24)
	sb.border_color = sk.accent if selected else Color(1, 1, 1, 0.12 + 0.12 * h)
	sb.set_border_width_all(3 if selected else 2)
	sb.shadow_color = Color(0, 0, 0, 0.18)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	draw_style_box(sb, rect)
	var cy := rect.position.y + rect.size.y * 0.5
	var rc := Vector2(rect.position.x + 42.0, cy)
	draw_circle(rc + Vector2(0, 2), 20.0, Color(0, 0, 0, 0.25))
	draw_circle(rc, 18.0, Color(0.10, 0.03, 0.02, 0.55))
	draw_arc(rc, 16.0, 0.0, TAU, 32, Color(1, 1, 1, 0.32), 3.0, true)
	if selected:
		draw_circle(rc, 9.0, sk.accent)
		draw_circle(rc + Vector2(-2, -2), 3.0, Color(1, 1, 1, 0.55))
	var tx := rect.position.x + 78.0
	var tw := rect.size.x - 150.0
	_text(HORIZONTAL_ALIGNMENT_LEFT, tx, tw, cy - 13.0, title, 27, C_CREAM, true, 4)
	_text(HORIZONTAL_ALIGNMENT_LEFT, tx, tw, cy + 24.0, subtitle, 16, _a(C_CREAM, 0.62), false, 0)

func _draw_dealer_info_icon(rect: Rect2, key: String) -> void:
	var sk: Dictionary = SKINS[skin_index]
	var h := float(hover_anim.get(key, 0.0))
	var c := rect.get_center()
	var r := 21.0 * (1.0 + 0.08 * h)
	draw_circle(c + Vector2(0, 3), r + 2.0, Color(0, 0, 0, 0.25))
	draw_circle(c, r, Color(0.10, 0.03, 0.02, 0.78).lerp(Color(sk.accent.r, sk.accent.g, sk.accent.b, 0.55), 0.25 + 0.25 * h))
	draw_arc(c, r, 0.0, TAU, 32, Color(1, 1, 1, 0.34), 2.0, true)
	_text(HORIZONTAL_ALIGNMENT_CENTER, rect.position.x, rect.size.x, c.y + 9.0, "i", 25, C_CREAM, true, 0)

func _draw_dealer_info_modal() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.62))
	draw_style_box(_panel_sb, R_DEALER_INFO_PANEL)
	var title_key := "dealer_info_classic_title" if dealer_info_mode == "classic" else "dealer_info_old_title"
	var body_key := "dealer_info_classic" if dealer_info_mode == "classic" else "dealer_info_old"
	var dy := 0.0 if _layout_mode == "phone" else -80.0
	var dx := 0.0 if _layout_mode == "phone" else W * 0.5 - 360.0
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 300.0 + dy, _t(title_key), 30, SKINS[skin_index].accent, true, 6)
	var lines: PackedStringArray = _t(body_key).split("\n")
	var y := 360.0 + dy
	for line in lines:
		if line != "":
			_text(HORIZONTAL_ALIGNMENT_LEFT, 110.0 + dx, 500, y, line, 18, _a(C_CREAM, 0.9), false, 0)
		y += 27.0
	_draw_block_button(R_DEALER_INFO_CLOSE, "dealer_info_close", "orange", _t("close"), 26, C_CREAM, 1.0, 4)

func _draw_provider_button(provider: String, rect: Rect2, label: String, key: String) -> void:
	var h := float(hover_anim.get(key, 0.0))
	var bg := Color(0.086, 0.086, 0.086).lerp(Color(0.16, 0.16, 0.16), h)
	if provider == "google":
		bg = Color(0.259, 0.522, 0.957).lerp(Color(0.32, 0.58, 1.0), h)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(14)
	sb.border_color = Color(1, 1, 1, 0.16)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.28)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	draw_style_box(sb, rect)
	var icon_size := rect.size.y * (52.0 / 96.0)
	var icon_center := Vector2(rect.position.x + 58.0, rect.position.y + rect.size.y * 0.5)
	if provider == "google":
		var box_size := rect.size.y * (74.0 / 96.0)
		var box_sb := StyleBoxFlat.new()
		box_sb.bg_color = Color(1, 1, 1, 1)
		box_sb.set_corner_radius_all(10)
		draw_style_box(box_sb, Rect2(icon_center - Vector2(box_size, box_size) * 0.5, Vector2(box_size, box_size)))
		draw_texture_rect(tex_google_g, Rect2(icon_center - Vector2(icon_size, icon_size) * 0.5, Vector2(icon_size, icon_size)), false)
	else:
		draw_texture_rect(tex_github_mark, Rect2(icon_center - Vector2(icon_size, icon_size) * 0.5, Vector2(icon_size, icon_size)), false)
	var text_size := 28
	_text(HORIZONTAL_ALIGNMENT_CENTER, rect.position.x + 98.0, rect.size.x - 118.0, rect.position.y + rect.size.y * 0.5 + text_size * 0.34, label, text_size, Color(1, 1, 1, 0.98), true, 0)

func _draw_repo_link() -> void:
	var dy := _settings_content_dy
	_text(HORIZONTAL_ALIGNMENT_CENTER, 0, W, 768.0 + dy, _t("repo_heading"), 20, _a(C_CREAM, 0.62), false, 0)
	var link_text := REPO_URL.trim_prefix("https://github.com/")
	var link_size := 20
	var text_width := font_bold.get_string_size(link_text, HORIZONTAL_ALIGNMENT_LEFT, -1, link_size).x
	var icon_size := 30.0
	var gap := 10.0
	var total := icon_size + gap + text_width
	var x0 := (W - total) * 0.5
	var cy := 810.0 + dy
	var h := float(hover_anim.get("account_repo", 0.0))
	var link_color := Color(0.76, 0.88, 1.0).lerp(Color(1, 1, 1), 0.55 * h)
	draw_texture_rect(tex_github_mark, Rect2(x0, cy - icon_size * 0.5, icon_size, icon_size), false)
	var baseline := cy + link_size * 0.34
	var tx := x0 + icon_size + gap
	draw_string(font_bold, Vector2(tx, baseline), link_text, HORIZONTAL_ALIGNMENT_LEFT, -1, link_size, link_color)
	draw_line(Vector2(tx, baseline + 4.0), Vector2(tx + text_width, baseline + 4.0), Color(link_color.r, link_color.g, link_color.b, 0.4 + 0.4 * h), 2.0)

func _draw_pill(rect: Rect2, label: String, selected: bool, key: String, size: int) -> void:
	var h := float(hover_anim.get(key, 0.0))
	var sk: Dictionary = SKINS[skin_index]
	var sb := StyleBoxFlat.new()
	if selected:
		sb.bg_color = sk.accent
	else:
		sb.bg_color = Color(0.12, 0.04, 0.03, 0.75).lerp(Color(sk.accent.r, sk.accent.g, sk.accent.b, 0.65), 0.25 + 0.35 * h)
	sb.set_corner_radius_all(24)
	sb.border_color = Color(1, 1, 1, 0.16)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.20)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	draw_style_box(sb, rect)
	var col := C_DARK if selected else C_CREAM
	_text(HORIZONTAL_ALIGNMENT_CENTER, rect.position.x, rect.size.x, rect.position.y + rect.size.y * 0.5 + size * 0.34, label, size, col, true, 0)

func _draw_slider(track: Rect2, value: float) -> void:
	draw_style_box(_track_sb, track)
	var fw := track.size.x * clampf(value, 0.0, 1.0)
	if fw > 2.0:
		draw_style_box(_fill_sb, Rect2(track.position, Vector2(fw, track.size.y)))
	var cx := track.position.x + track.size.x * clampf(value, 0.0, 1.0)
	var cy := track.position.y + track.size.y * 0.5
	draw_circle(Vector2(cx, cy + 4), 22.0, Color(0.1, 0.03, 0.02, 0.45))
	draw_circle(Vector2(cx, cy), 22.0, C_CREAM)
	draw_circle(Vector2(cx - 7, cy - 7), 7.0, Color(1, 1, 1, 0.55))

func _draw_switch(rect: Rect2, on_value: float) -> void:
	var sk: Dictionary = SKINS[skin_index]
	var on := clampf(on_value, 0.0, 1.0)
	var sb := StyleBoxFlat.new()
	var c := Color(0.16, 0.06, 0.04, 0.75).lerp(Color(sk.accent.r, sk.accent.g, sk.accent.b, 0.90), on)
	sb.bg_color = c
	sb.set_corner_radius_all(28)
	draw_style_box(sb, rect)
	var kx := rect.position.x + 28.0 + (rect.size.x - 56.0) * on
	var ky := rect.position.y + rect.size.y * 0.5
	draw_circle(Vector2(kx, ky + 3), 21.0, Color(0, 0, 0, 0.30))
	draw_circle(Vector2(kx, ky), 21.0, C_CREAM)
	draw_circle(Vector2(kx - 6, ky - 6), 6.0, Color(1, 1, 1, 0.6))

func _draw_arrow(rect: Rect2, left: bool, key: String) -> void:
	var h := float(hover_anim.get(key, 0.0))
	var c := rect.get_center()
	var s := 1.0 + 0.12 * h
	draw_set_transform(c, 0.0, Vector2(s, s))
	var pts := PackedVector2Array([Vector2(13, -24), Vector2(-14, 0), Vector2(13, 24)])
	if not left:
		pts = PackedVector2Array([Vector2(-13, -24), Vector2(14, 0), Vector2(-13, 24)])
	draw_polyline(pts, Color(0.18, 0.06, 0.03, 0.35), 9.0, true)
	draw_polyline(pts, C_CREAM, 7.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _build_loss_report(fail_reason: String = "") -> Dictionary:
	if level_mode and fail_reason == "picture_mistake" and not picture_mistake_info.is_empty():
		var picture_report := _build_picture_loss_report()
		if not picture_report.is_empty():
			return picture_report
	var attempts := mini(move_log.size(), 6)
	for offset in attempts:
		var entry: Dictionary = move_log[move_log.size() - 1 - offset]
		var found := _report_for_entry(entry, offset == 0, fail_reason)
		if not found.is_empty():
			return found
	return _empty_loss_report(fail_reason)

func _empty_loss_report(fail_reason: String) -> Dictionary:
	return {
		"found": false,
		"kind": "none",
		"board": board,
		"colors": colors.duplicate(),
		"actual_mask": 0,
		"safe_mask": 0,
		"actual_idx": -1,
		"safe_idx": -1,
		"actual_anchor": Vector2i.ZERO,
		"safe_anchor": Vector2i.ZERO,
		"actual_piece": {},
		"safe_piece": {},
		"actual_color": 0,
		"safe_color": 0,
		"empty_after": 0,
		"lines": 0,
		"moves_after": 0,
		"is_last": false,
		"has_history": not move_log.is_empty(),
		"reason": fail_reason,
		"level_type": level_type,
	}

func _build_picture_loss_report() -> Dictionary:
	var info := picture_mistake_info
	var piece_value = info.get("piece", {})
	if not (piece_value is Dictionary) or piece_value.is_empty():
		return {}
	var piece: Dictionary = piece_value
	var pre_board := int(info.get("board", 0))
	var shape_id := int(info.get("deck_shape", -1))
	var deck_value = info.get("level_picture_deck", [])
	var safe_anchor := Vector2i(-1, -1)
	var safe_mask := 0
	if deck_value is Array:
		for item in deck_value:
			if not (item is Dictionary):
				continue
			if int(item.get("shape", -1)) != shape_id:
				continue
			var item_anchor: Vector2i = item.get("anchor", Vector2i.ZERO)
			var candidate := Vector2i(item_anchor.x, item_anchor.y)
			var candidate_mask := _placement_mask(piece, candidate)
			if (pre_board & candidate_mask) == 0:
				safe_anchor = candidate
				safe_mask = candidate_mask
				break
	if safe_mask == 0:
		return {}
	var colors_value = info.get("colors", [])
	if not (colors_value is Array):
		return {}
	var color_value := int(piece.get("ci", 0))
	var actual_anchor_value = info.get("anchor", Vector2i.ZERO)
	var actual_anchor := Vector2i(int(actual_anchor_value.x), int(actual_anchor_value.y))
	return {
		"found": true,
		"kind": "picture",
		"board": pre_board,
		"colors": colors_value.duplicate(),
		"actual_mask": int(info.get("mask", 0)),
		"safe_mask": safe_mask,
		"actual_idx": int(info.get("idx", -1)),
		"safe_idx": -1,
		"actual_anchor": actual_anchor,
		"safe_anchor": safe_anchor,
		"actual_piece": piece.duplicate(true),
		"safe_piece": piece.duplicate(true),
		"actual_color": color_value,
		"safe_color": color_value,
		"empty_after": _report_empty_cells(pre_board | safe_mask),
		"lines": 0,
		"moves_after": int(info.get("level_moves", 0)),
		"is_last": true,
		"has_history": true,
		"reason": "picture_mistake",
		"level_type": "picture",
	}

func _report_for_entry(entry: Dictionary, is_last: bool, fail_reason: String) -> Dictionary:
	var hand_value = entry.get("hand", [])
	var used_value = entry.get("hand_used", [])
	var colors_value = entry.get("colors", [])
	if not (hand_value is Array) or not (used_value is Array) or not (colors_value is Array):
		return {}
	if hand_value.is_empty():
		return {}
	var safe := _find_safe_report_move(entry, fail_reason)
	if safe.is_empty():
		return {}
	var safe_idx := int(safe.get("idx", -1))
	var safe_piece: Dictionary = hand_value[safe_idx]
	var actual_piece_value = entry.get("piece", {})
	if not (actual_piece_value is Dictionary):
		return {}
	var actual_piece: Dictionary = actual_piece_value
	var actual_anchor_value = entry.get("anchor", Vector2i.ZERO)
	var safe_anchor_value: Vector2i = safe.get("anchor", Vector2i.ZERO)
	return {
		"found": true,
		"kind": "move",
		"board": int(entry.get("board", 0)),
		"colors": colors_value.duplicate(),
		"actual_mask": int(entry.get("mask", 0)),
		"safe_mask": int(safe.get("mask", 0)),
		"actual_idx": int(entry.get("idx", -1)),
		"safe_idx": safe_idx,
		"actual_anchor": Vector2i(int(actual_anchor_value.x), int(actual_anchor_value.y)),
		"safe_anchor": Vector2i(int(safe_anchor_value.x), int(safe_anchor_value.y)),
		"actual_piece": actual_piece.duplicate(true),
		"safe_piece": safe_piece.duplicate(true),
		"actual_color": int(actual_piece.get("ci", 0)),
		"safe_color": int(safe_piece.get("ci", 0)),
		"empty_after": int(safe.get("empty_after", 0)),
		"lines": int(safe.get("lines", 0)),
		"moves_after": int(safe.get("moves_after", 0)),
		"is_last": is_last,
		"has_history": true,
		"reason": fail_reason,
		"level_type": str(entry.get("level_type", "")),
	}

func _find_safe_report_move(entry: Dictionary, fail_reason: String) -> Dictionary:
	var hand_value = entry.get("hand", [])
	var used_value = entry.get("hand_used", [])
	if not (hand_value is Array) or not (used_value is Array):
		return {}
	var pre_board := int(entry.get("board", 0))
	var actual_idx := int(entry.get("idx", -1))
	var actual_mask := int(entry.get("mask", 0))
	var best := {}
	var best_score := -1.0e30
	for i in hand_value.size():
		if i >= used_value.size() or bool(used_value[i]):
			continue
		var piece: Dictionary = hand_value[i]
		for mask_value in dealer.placements(piece, pre_board):
			var mask := int(mask_value)
			if i == actual_idx and mask == actual_mask:
				continue
			var merged := pre_board | mask
			var full := _full_lines(merged)
			var lines := _count_lines(full)
			var after := merged & ~full
			var used_after: Array = used_value.duplicate()
			used_after[i] = true
			if not _report_candidate_is_safe(entry, after, hand_value, used_after, lines, full):
				continue
			var empty_after := _report_empty_cells(after)
			var gems_value = entry.get("level_gems", [])
			var gain := _report_candidate_reward(entry, full)
			var level_kind := str(entry.get("level_type", ""))
			var moves_after := int(entry.get("level_moves", 0))
			var score := float(empty_after) * 6.0 + _report_board_potential(after, gems_value) * 0.5 + float(lines) * 140.0 + float(gain) * 3000.0
			if level_kind == "cannon":
				moves_after = moves_after - 1 + lines * 2
				score += float(maxi(0, moves_after)) * 300.0
			if level_kind == "boss" and lines > 0:
				score += 4000.0
			if score > best_score:
				best_score = score
				best = {
					"idx": i,
					"mask": mask,
					"anchor": _anchor_from_mask(piece, mask),
					"piece": piece,
					"empty_after": empty_after,
					"lines": lines,
					"moves_after": moves_after,
				}
	return best

func _report_candidate_is_safe(entry: Dictionary, after_board: int, hand: Array, used_after: Array, lines: int, full_mask: int) -> bool:
	var level_kind := str(entry.get("level_type", ""))
	if level_kind == "cannon":
		var moves_after := int(entry.get("level_moves", 0)) - 1 + lines * 2
		if moves_after <= 0 and not _report_level_complete(entry, full_mask, lines):
			return false
	if level_kind == "boss" and _report_boss_active(entry) and not _report_level_complete(entry, full_mask, lines):
		after_board = _report_boss_after_throw(entry, after_board, hand, used_after, lines)
		if after_board < 0:
			return false
	return _report_hand_remaining_safe(after_board, hand, used_after)

func _report_boss_active(entry: Dictionary) -> bool:
	return bool(entry.get("level_boss_active", false)) and int(entry.get("level_boss_hp", 0)) > 0

func _report_boss_after_throw(entry: Dictionary, board_after: int, hand: Array, used_after: Array, lines: int) -> int:
	if lines > 0:
		return board_after
	var stun := int(entry.get("level_boss_stun", 0))
	if stun > 0:
		return board_after
	var throws := maxi(1, int(entry.get("level_boss_throw", 1)))
	var next_board := board_after
	for _i in throws:
		var pick := _report_boss_pick_piece(next_board, hand, used_after)
		if not pick.is_empty():
			used_after[int(pick.idx)] = true
			next_board |= int(pick.mask)
			continue
		var cell := _report_boss_pick_cell(next_board, hand, used_after)
		if cell < 0:
			break
		next_board |= 1 << cell
	var any_fit := false
	for i in hand.size():
		if i < used_after.size() and bool(used_after[i]):
			continue
		if not dealer.placements(hand[i], next_board).is_empty():
			any_fit = true
			break
	if not any_fit:
		# The real boss turn deals a fresh hand when nothing fits any more.
		for i in used_after.size():
			used_after[i] = true
	return next_board

func _report_boss_pick_piece(board_now: int, hand: Array, used_after: Array) -> Dictionary:
	var best := {}
	var best_score := 1000000000
	for i in hand.size():
		if i < used_after.size() and bool(used_after[i]):
			continue
		var piece: Dictionary = hand[i]
		for mask_value in dealer.placements(piece, board_now):
			var mask := int(mask_value)
			var merged: int = board_now | mask
			if _full_lines(merged) != 0:
				continue
			var score := 0
			for j in hand.size():
				if j == i or (j < used_after.size() and bool(used_after[j])):
					continue
				score += dealer.placements(hand[j], merged).size()
			if score < best_score:
				best_score = score
				best = {"idx": i, "mask": mask}
	return best

func _report_boss_pick_cell(board_now: int, hand: Array, used_after: Array) -> int:
	var best := -1
	var best_score := 1000000
	for ci in 64:
		if board_now & (1 << ci):
			continue
		var cand := board_now | (1 << ci)
		if _full_lines(cand) != 0:
			continue
		var score := 0
		for i in hand.size():
			if i < used_after.size() and bool(used_after[i]):
				continue
			score += dealer.placements(hand[i], cand).size()
		if score < best_score:
			best_score = score
			best = ci
	return best

func _report_hand_remaining_safe(board_now: int, hand: Array, used: Array) -> bool:
	var remaining: Array = []
	for i in hand.size():
		if i >= used.size() or not bool(used[i]):
			remaining.append(i)
	if remaining.is_empty():
		return _report_empty_cells(board_now) > 0
	var memo := {}
	return _report_place_remaining(board_now, hand, remaining, 0, memo)

func _report_place_remaining(board_now: int, hand: Array, remaining: Array, used_bits: int, memo: Dictionary) -> bool:
	var full_bits := (1 << remaining.size()) - 1
	if used_bits == full_bits:
		return _report_empty_cells(board_now) > 0
	var key := "%d:%d" % [board_now, used_bits]
	if memo.has(key):
		return bool(memo[key])
	for j in remaining.size():
		if used_bits & (1 << j):
			continue
		var piece: Dictionary = hand[int(remaining[j])]
		for mask_value in dealer.placements(piece, board_now):
			var next_board: int = DealerClass.clear_lines(board_now | int(mask_value))
			if _report_place_remaining(next_board, hand, remaining, used_bits | (1 << j), memo):
				memo[key] = true
				return true
	memo[key] = false
	return false

func _report_empty_cells(mask: int) -> int:
	var count := 0
	for i in 64:
		if not (mask & (1 << i)):
			count += 1
	return count

func _report_board_potential(mask: int, gems_value) -> float:
	var score := 0.0
	var has_gems: bool = gems_value is Array and gems_value.size() >= 64
	for y in 8:
		var count := 0
		var gems := 0
		for x in 8:
			var ci: int = y * 8 + x
			if mask & (1 << ci):
				count += 1
				if has_gems and int(gems_value[ci]) >= 0:
					gems += 1
		if count > 0:
			score += float(count * count) + float(gems) * float(count) * 4.0
	for x in 8:
		var count := 0
		var gems := 0
		for y in 8:
			var ci: int = y * 8 + x
			if mask & (1 << ci):
				count += 1
				if has_gems and int(gems_value[ci]) >= 0:
					gems += 1
		if count > 0:
			score += float(count * count) + float(gems) * float(count) * 4.0
	return score

func _report_candidate_reward(entry: Dictionary, full_mask: int) -> int:
	if full_mask == 0:
		return 0
	var gems_value = entry.get("level_gems", [])
	if not (gems_value is Array) or gems_value.size() < 64:
		return 0
	var targets_value = entry.get("level_targets", [0, 0, 0, 0])
	var collected_value = entry.get("level_collected", [0, 0, 0, 0])
	var reward := 0
	for ci in 64:
		if not (full_mask & (1 << ci)):
			continue
		var gem := int(gems_value[ci])
		if gem < 0 or gem >= GEM_COUNT:
			continue
		reward += 1
		if targets_value is Array and collected_value is Array and gem < targets_value.size() and gem < collected_value.size() and int(collected_value[gem]) < int(targets_value[gem]):
			reward += 5
	return reward

func _report_level_complete(entry: Dictionary, full_mask: int, lines: int) -> bool:
	var level_kind := str(entry.get("level_type", ""))
	if level_kind == "boss":
		return bool(entry.get("level_boss_active", false)) and int(entry.get("level_boss_hp", 0)) - lines <= 0
	if level_kind == "picture":
		return false
	var targets_value = entry.get("level_targets", [0, 0, 0, 0])
	var collected_value = entry.get("level_collected", [0, 0, 0, 0])
	if not (targets_value is Array) or not (collected_value is Array):
		return false
	var gems_value = entry.get("level_gems", [])
	if not (gems_value is Array) or gems_value.size() < 64:
		return false
	var collected_after: Array = [0, 0, 0, 0]
	for g in GEM_COUNT:
		collected_after[g] = int(collected_value[g]) if g < collected_value.size() else 0
	for ci in 64:
		if not (full_mask & (1 << ci)):
			continue
		var gem := int(gems_value[ci])
		if gem >= 0 and gem < GEM_COUNT:
			collected_after[gem] = int(collected_after[gem]) + 1
	var has_target := false
	for g in GEM_COUNT:
		var target := int(targets_value[g]) if g < targets_value.size() else 0
		if target <= 0:
			continue
		has_target = true
		if int(collected_after[g]) < target:
			return false
	return has_target

func _piece_name(piece: Dictionary) -> String:
	var w := int(piece.get("w", 1))
	var h := int(piece.get("h", 1))
	var cell_count := int(piece.get("count", w * h))
	if cell_count <= 1:
		return _t("piece_single")
	if w == 1 or h == 1:
		return _t("piece_line") % cell_count
	if (w == 2 and h == 2) or (w == 3 and h == 3):
		return _t("piece_square") % [w, h]
	return _t("piece_shape") % [w, h]

func _report_body(report: Dictionary) -> String:
	if not bool(report.get("found", false)):
		if bool(report.get("has_history", false)):
			return _t("report_no_history")
		return _t("report_unavailable")
	var kind := str(report.get("kind", "move"))
	var reason := str(report.get("reason", ""))
	var actual_piece_value = report.get("actual_piece", {})
	var safe_piece_value = report.get("safe_piece", {})
	var actual_piece: Dictionary = actual_piece_value if actual_piece_value is Dictionary else {}
	var safe_piece: Dictionary = safe_piece_value if safe_piece_value is Dictionary else {}
	var actual_anchor_value = report.get("actual_anchor", Vector2i.ZERO)
	var safe_anchor_value = report.get("safe_anchor", Vector2i.ZERO)
	var actual_anchor := Vector2i(int(actual_anchor_value.x), int(actual_anchor_value.y))
	var safe_anchor := Vector2i(int(safe_anchor_value.x), int(safe_anchor_value.y))
	var text := ""
	if kind == "picture":
		text = _t("report_picture_actual") % [actual_anchor.y + 1, actual_anchor.x + 1]
		text += " " + _t("report_picture_mistake")
		text += " " + _t("report_picture_safe") % [safe_anchor.y + 1, safe_anchor.x + 1]
		return text
	var actual_name := _piece_name(actual_piece)
	var safe_name := _piece_name(safe_piece)
	if reason == "cannon":
		text = _t("report_cannon_actual") % [actual_name, actual_anchor.y + 1, actual_anchor.x + 1]
		text += " " + _t("report_cannon_mistake")
		text += " " + _t("report_cannon_safe") % [safe_name, safe_anchor.y + 1, safe_anchor.x + 1, int(report.get("lines", 0)), int(report.get("moves_after", 0))]
		text += " " + _t("report_safe_room") % int(report.get("empty_after", 0))
		return text
	text = _t("report_actual") % [actual_name, actual_anchor.y + 1, actual_anchor.x + 1]
	text += " " + (_t("report_mistake_last") if bool(report.get("is_last", false)) else _t("report_mistake_earlier"))
	text += " " + _t("report_safe") % [safe_name, safe_anchor.y + 1, safe_anchor.x + 1]
	text += " " + _t("report_safe_room") % int(report.get("empty_after", 0))
	return text

func _wrap_report_text(text: String, size: int, max_width: float, bold := false) -> Array:
	var f: Font = font_bold if bold else font_regular
	var lines: Array = []
	for paragraph in text.split("\n"):
		var words := paragraph.split(" ", false)
		var line := ""
		for word in words:
			var candidate := word if line == "" else line + " " + word
			if f.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= max_width:
				line = candidate
			else:
				if line != "":
					lines.append(line)
				line = word
		if line != "":
			lines.append(line)
	return lines

func _draw_report(report: Dictionary, alpha: float) -> void:
	var sk: Dictionary = SKINS[skin_index]
	_text_local(-432, _t("report_title"), 38, C_CREAM, true, 8, alpha)
	_text_local(-392, _t("report_subtitle"), 18, _a(C_CREAM, 0.58), false, 0, alpha)
	_draw_report_board(report, alpha)
	if bool(report.get("found", false)):
		_draw_report_legend(alpha)
	_draw_report_body(report, alpha)
	_draw_overlay_block_button(Rect2(-170, 392, 340, 76), "ove_report_back", "orange", _t("report_back"), 26, C_CREAM, alpha, 4)
	# Small accent line keeps the report visually tied to the active skin.
	draw_line(Vector2(-44, 352), Vector2(44, 352), _a(sk.accent, alpha * 0.55), 4.0, true)

func _draw_report_board(report: Dictionary, alpha: float) -> void:
	var sk: Dictionary = SKINS[skin_index]
	var sid: String = sk.id
	var board_value := int(report.get("board", 0))
	var colors_value = report.get("colors", [])
	var cell := 49.0
	var origin := Vector2(-196, -344)
	for ci in 64:
		var x: int = ci % 8
		var y: int = ci / 8
		var rect := Rect2(origin.x + float(x) * cell, origin.y + float(y) * cell, cell, cell)
		draw_rect(rect.grow(-1.5), Color(1, 1, 1, 0.045 * alpha))
		if board_value & (1 << ci):
			var color_value := 0
			if colors_value is Array and ci < colors_value.size():
				color_value = int(colors_value[ci])
			color_value = posmod(color_value, COLOR_COUNT)
			draw_texture_rect(skin_tex[sid][color_value], rect.grow(-1.0), false, Color(1, 1, 1, alpha * 0.96))
		# Tiny row and column guides make the coordinates easy to read.
		if x == 0:
			draw_string(font_bold, Vector2(origin.x - 32.0, rect.position.y + 31.0), str(y + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, _a(C_CREAM, alpha * 0.42))
		if y == 0:
			draw_string(font_bold, Vector2(rect.position.x + 17.0, origin.y - 9.0), str(x + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, _a(C_CREAM, alpha * 0.42))
	_draw_report_mask(int(report.get("actual_mask", 0)), int(report.get("actual_color", 0)), Color(1.0, 0.27, 0.30), alpha, origin, cell, false)
	_draw_report_mask(int(report.get("safe_mask", 0)), int(report.get("safe_color", 0)), Color(0.28, 0.93, 0.48), alpha, origin, cell, true)
	_draw_report_mask_outline(int(report.get("actual_mask", 0)), Color(1.0, 0.27, 0.30), alpha, origin, cell)

func _draw_report_mask(mask: int, color_value: int, edge: Color, alpha: float, origin: Vector2, cell: float, on_top: bool) -> void:
	if mask == 0:
		return
	var sk: Dictionary = SKINS[skin_index]
	var sid: String = sk.id
	for ci in 64:
		if not (mask & (1 << ci)):
			continue
		var x: int = ci % 8
		var y: int = ci / 8
		var rect := Rect2(origin.x + float(x) * cell, origin.y + float(y) * cell, cell, cell)
		var inset := rect.grow(-1.0)
		var tile_alpha := alpha * (0.88 if on_top else 0.60)
		draw_texture_rect(skin_tex[sid][posmod(color_value, COLOR_COUNT)], inset, false, Color(1, 1, 1, tile_alpha))
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(edge.r, edge.g, edge.b, 0.18 * alpha)
		fill.border_color = Color(edge.r, edge.g, edge.b, alpha)
		fill.set_border_width_all(3)
		fill.set_corner_radius_all(7)
		draw_style_box(fill, inset)

func _draw_report_mask_outline(mask: int, edge: Color, alpha: float, origin: Vector2, cell: float) -> void:
	if mask == 0:
		return
	for ci in 64:
		if not (mask & (1 << ci)):
			continue
		var x: int = ci % 8
		var y: int = ci / 8
		var inset := Rect2(origin.x + float(x) * cell, origin.y + float(y) * cell, cell, cell).grow(-1.0)
		var outline := StyleBoxFlat.new()
		outline.bg_color = Color(0, 0, 0, 0)
		outline.border_color = Color(edge.r, edge.g, edge.b, alpha)
		outline.set_border_width_all(3)
		outline.set_corner_radius_all(7)
		draw_style_box(outline, inset)

func _draw_report_legend(alpha: float) -> void:
	var error_color := Color(1.0, 0.27, 0.30)
	var safe_color := Color(0.28, 0.93, 0.48)
	var error_text := _t("report_legend_error")
	var safe_text := _t("report_legend_safe")
	var size := 18
	var dot_radius := 8.0
	var gap := 10.0
	var error_width := font_bold.get_string_size(error_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var safe_width := font_bold.get_string_size(safe_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var total_width := dot_radius * 2.0 + gap + error_width + gap * 2.0 + dot_radius * 2.0 + gap + safe_width
	var x := -total_width * 0.5
	draw_circle(Vector2(x + dot_radius, 78), dot_radius, _a(error_color, alpha))
	x += dot_radius * 2.0 + gap
	draw_string(font_bold, Vector2(x, 85), error_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, _a(C_CREAM, alpha * 0.85))
	x += error_width + gap * 2.0
	draw_circle(Vector2(x + dot_radius, 78), dot_radius, _a(safe_color, alpha))
	x += dot_radius * 2.0 + gap
	draw_string(font_bold, Vector2(x, 85), safe_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, _a(C_CREAM, alpha * 0.85))

func _draw_report_body(report: Dictionary, alpha: float) -> void:
	var lines := _wrap_report_text(_report_body(report), 19, 572.0, false)
	var max_lines := 6
	var baseline := 128.0
	for i in mini(lines.size(), max_lines):
		_text_local(baseline, str(lines[i]), 19, _a(C_CREAM, 0.88), false, 0, alpha)
		baseline += 27.0

func _bot_potential(mask: int) -> float:
	var score := 0.0
	for y in 8:
		var count := 0
		var gems := 0
		for x in 8:
			var ci: int = y * 8 + x
			if mask & (1 << ci):
				count += 1
				if int(level_gems[ci]) >= 0:
					gems += 1
		if count > 0:
			score += float(count * count) + float(gems) * float(count) * 4.0
	for x in 8:
		var count := 0
		var gems := 0
		for y in 8:
			var ci: int = y * 8 + x
			if mask & (1 << ci):
				count += 1
				if int(level_gems[ci]) >= 0:
					gems += 1
		if count > 0:
			score += float(count * count) + float(gems) * float(count) * 4.0
	return score

func _bot_choose_move() -> Dictionary:
	var best := {}
	var best_score := -1.0e18
	if level_type == "picture" and level_picture_strict:
		if not hand.is_empty() and not level_picture_deck.is_empty():
			var entry: Dictionary = level_picture_deck[0]
			var shape_index := int(entry.shape)
			var target_anchor: Vector2i = entry.anchor
			for i in hand.size():
				if hand_used[i]:
					continue
				if int(hand[i].get("deck_shape", -1)) == shape_index and _can_place(hand[i], target_anchor):
					return {"idx": i, "anchor": target_anchor}
		return {}
	if level_type == "picture":
		for i in hand.size():
			if hand_used[i]:
				continue
			var piece: Dictionary = hand[i]
			for mask in dealer.placements(piece, board):
				var anchor := _anchor_from_mask(piece, mask)
				if anchor.x < 0:
					continue
				var merged := board | int(mask)
				var score := _bot_potential(merged) * 4.0 + float(piece.count)
				if _mask_is_full(merged):
					score += 1000000000.0
				if score > best_score:
					best_score = score
					best = {"idx": i, "anchor": anchor}
		return best
	for i in hand.size():
		if hand_used[i]:
			continue
		var piece: Dictionary = hand[i]
		for mask in dealer.placements(piece, board):
			var anchor := _anchor_from_mask(piece, mask)
			if anchor.x < 0:
				continue
			var merged: int = board | int(mask)
			var full := _full_lines(merged)
			var lines := _count_lines(full)
			var after: int = merged & ~full
			var cleared_gems: Array = [0, 0, 0, 0]
			var gain := 0
			if full != 0:
				for ci in 64:
					if full & (1 << ci):
						var g: int = int(level_gems[ci])
						if g >= 0 and g < GEM_COUNT:
							cleared_gems[g] += 1
							gain += 1
			var completed := false
			if level_type == "boss":
				completed = level_boss_hp - lines <= 0
			else:
				completed = true
				var has_target := false
				for g in GEM_COUNT:
					if int(level_targets[g]) > 0:
						has_target = true
						if int(level_collected[g]) + int(cleared_gems[g]) < int(level_targets[g]):
							completed = false
							break
				if not has_target:
					completed = false
			var potential := _bot_potential(after)
			var score := 0.0
			if level_type == "boss":
				score = float(lines) * 10000.0 + float(gain) * 100.0 + potential * 1.5
			elif level_type == "cannon":
				score = float(gain) * 12000.0 + float(lines) * 700.0 + potential * 2.0
				if level_moves - 1 + lines * 2 <= 0:
					score -= 1000000.0
			else:
				score = float(gain) * 12000.0 + float(lines) * 500.0 + potential * 2.0
			if completed:
				score += 1000000000.0
			if score > best_score:
				best_score = score
				best = {"idx": i, "anchor": anchor}
	return best

func _simulate_level(index: int) -> Dictionary:
	screen = Screen.GAME
	transitioning = false
	_start_run(index)
	for step in 2500:
		if level_ending:
			return {"win": level_end_win, "reason": level_end_reason, "steps": step}
		if game_over:
			return {"win": overlay_mode == "level_win", "reason": overlay_mode, "steps": step}
		if level_boss_intro_active:
			_level_tick(0.5)
			continue
		var move := _bot_choose_move()
		if move.is_empty():
			return {"win": false, "reason": "no_move", "steps": step}
		_place_piece(int(move.idx), Vector2i(move.anchor))
	return {"win": false, "reason": "timeout", "steps": 2500}

func _run_leveltest() -> void:
	var fails := 0
	for i in LEVEL_COUNT:
		var result := _simulate_level(i)
		var def := _level_def(i)
		print("LEVELTEST %d type=%s win=%s steps=%d reason=%s" % [i + 1, str(def.get("type", "")), str(bool(result.get("win", false))), int(result.get("steps", 0)), str(result.get("reason", ""))])
		if not bool(result.get("win", false)):
			fails += 1
	fails += _level_rules_selftest()
	print("LEVELTEST total=%d fails=%d" % [LEVEL_COUNT, fails])
	get_tree().quit(1 if fails > 0 else 0)

func _level_rules_selftest() -> int:
	var fails := 0
	if _migrate_level_progress(20, 1) != 68 or _migrate_level_progress(17, 2) != 42 or _migrate_level_progress(30, 2) != 68 or _migrate_level_progress(17, 3) != 36 or _migrate_level_progress(10, 3) != 10 or _migrate_level_progress(14, 3) != 30 or _migrate_level_progress(33, 3) != 68 or _migrate_level_progress(40, 3) != 68 or _migrate_level_progress(20, 4) != 20:
		fails += 1
		print("LEVELRULES FAIL: progress migration")
	var gem_index := -1
	var boss_index := -1
	var cannon_index := -1
	var picture_index := -1
	for i in LEVEL_COUNT:
		var tp := str(_level_def(i).get("type", ""))
		if tp == "gems" and gem_index < 0:
			gem_index = i
		elif tp == "boss" and boss_index < 0:
			boss_index = i
		elif tp == "cannon" and cannon_index < 0:
			cannon_index = i
		elif tp == "picture" and picture_index < 0:
			picture_index = i
	# A gem is credited only when a cleared-line cell containing it is passed in.
	_start_run(gem_index)
	var gem_cell := -1
	for i in 64:
		if int(level_gems[i]) >= 0:
			gem_cell = i
			break
	if gem_cell >= 0:
		_level_collect_gems([gem_cell])
		if int(level_collected[0]) != 1:
			fails += 1
			print("LEVELRULES FAIL: gem collect")
	else:
		fails += 1
		print("LEVELRULES FAIL: no gem on level 1")
	# Completing a level updates and unlocks the next one.
	level_progress = 0
	_start_run(gem_index)
	_level_win()
	if level_progress != gem_index + 1 or overlay_mode != "level_win":
		fails += 1
		print("LEVELRULES FAIL: level win progress")
	game_over = false
	_clear_overlay()
	# Boss damage also stuns and drops bombs.
	_start_run(boss_index)
	level_boss_active = true
	var hp_before := level_boss_hp
	_level_damage_boss(2, 0xFF)
	if level_boss_hp != hp_before - 2 or level_boss_stun < 2 or boss_bombs.is_empty():
		fails += 1
		print("LEVELRULES FAIL: boss damage")
	screen = Screen.GAME
	_level_tick(0.6)
	if level_boss_pain_t <= 0.0 or level_boss_knock_t <= 0.0:
		fails += 1
		print("LEVELRULES FAIL: boss bomb impact")
	_start_run(boss_index)
	level_boss_active = true
	board = 0
	colors.fill(-1)
	boss_cells = 0
	level_boss_stun = 0
	_level_enemy_turn(0)
	var boss_used := 0
	for u in hand_used:
		if bool(u):
			boss_used += 1
	if boss_cells == 0 or boss_piece_throws.is_empty() or boss_used != 1:
		fails += 1
		print("LEVELRULES FAIL: boss throw piece")
	_start_run(boss_index)
	level_boss_active = true
	board = 0
	colors.fill(-1)
	boss_cells = 0
	level_boss_stun = 1
	_level_enemy_turn(0)
	if boss_cells != 0 or level_boss_stun != 0:
		fails += 1
		print("LEVELRULES FAIL: boss stun")
	# A non-line cannon placement spends exactly one move.
	_start_run(cannon_index)
	screen = Screen.GAME
	var moves_before := level_moves
	var placed_no_line := false
	for pi in 3:
		if placed_no_line:
			break
		var piece: Dictionary = hand[pi]
		for mask in dealer.placements(piece, board):
			if _full_lines(board | int(mask)) != 0:
				continue
			var anchor := _anchor_from_mask(piece, mask)
			if anchor.x < 0:
				continue
			_place_piece(pi, anchor)
			placed_no_line = true
			break
	if not placed_no_line:
		fails += 1
		print("LEVELRULES FAIL: no non-line cannon move")
	elif level_moves != moves_before - 1 or level_ending:
		fails += 1
		print("LEVELRULES FAIL: cannon move cost")
	# Running out of moves fires the cannon and loses the level.
	_start_run(cannon_index)
	screen = Screen.GAME
	lives = 0
	_level_cannon_fail()
	if not level_ending or board == 0:
		fails += 1
		print("LEVELRULES FAIL: cannon fire state")
	_level_tick(2.0)
	if not game_over or overlay_mode != "level_lose" or level_fail_reason != "cannon" or board != 0:
		fails += 1
		print("LEVELRULES FAIL: cannon fail overlay")
	game_over = false
	_clear_overlay()
	if picture_index >= 0:
		# Each picture level has a fixed deck that covers exactly the empty cells.
		for level_i in LEVEL_COUNT:
			if str(_level_def(level_i).get("type", "")) != "picture":
				continue
			_start_run(level_i)
			screen = Screen.GAME
			if not level_picture_strict:
				fails += 1
				print("LEVELRULES FAIL: picture deck missing")
				continue
			if hand.size() != level_picture_deck.size():
				fails += 1
				print("LEVELRULES FAIL: picture hand size")
			for i in hand.size():
				_on_press(_hand_slot_pos(i))
				if drag_index != i:
					fails += 1
					print("LEVELRULES FAIL: picture piece not selectable")
				drag_index = -1
			var covered := 0
			for entry in level_picture_deck:
				var shape_index := int(entry.shape)
				if shape_index < 0 or shape_index >= dealer.shapes.size():
					fails += 1
					print("LEVELRULES FAIL: picture deck shape")
					continue
				var deck_piece: Dictionary = dealer.shapes[shape_index]
				var deck_mask := _placement_mask(deck_piece, entry.anchor)
				if (board & deck_mask) != 0 or (covered & deck_mask) != 0:
					fails += 1
					print("LEVELRULES FAIL: picture deck overlap")
				covered |= deck_mask
			if not _mask_is_full(board | covered):
				fails += 1
				print("LEVELRULES FAIL: picture deck coverage")
		# The first deck piece placed at its target is accepted.
		_start_run(picture_index)
		screen = Screen.GAME
		var first_entry: Dictionary = level_picture_deck[0]
		var first_shape := int(first_entry.shape)
		var first_idx := -1
		for i in hand.size():
			if not hand_used[i] and int(hand[i].get("deck_shape", -1)) == first_shape:
				first_idx = i
				break
		var first_anchor: Vector2i = first_entry.anchor
		var first_board := board
		var first_deck_size := level_picture_deck.size()
		if first_idx < 0:
			fails += 1
			print("LEVELRULES FAIL: picture hand missing shape")
		else:
			_place_piece(first_idx, first_anchor)
			if board == first_board or level_ending or level_picture_deck.size() != first_deck_size - 1:
				fails += 1
				print("LEVELRULES FAIL: picture correct move")
		# An alternative placement that still allows completion must be accepted.
		var alt_level := -1
		var alt_idx := -1
		var alt_anchor := Vector2i(-1, -1)
		for level_i in LEVEL_COUNT:
			if str(_level_def(level_i).get("type", "")) != "picture":
				continue
			_start_run(level_i)
			screen = Screen.GAME
			for i in hand.size():
				var hand_shape := int(hand[i].get("deck_shape", -1))
				var remaining_shapes := _picture_shapes_without(hand_shape)
				for mask in dealer.placements(hand[i], board):
					var candidate_anchor := _anchor_from_mask(hand[i], mask)
					if candidate_anchor.x < 0:
						continue
					var predefined := false
					for entry in level_picture_deck:
						if int(entry.shape) == hand_shape and Vector2i(entry.anchor) == candidate_anchor:
							predefined = true
							break
					if predefined:
						continue
					if _picture_remaining_solvable(board | int(mask), remaining_shapes):
						alt_level = level_i
						alt_idx = i
						alt_anchor = candidate_anchor
						break
				if alt_level >= 0:
					break
			if alt_level >= 0:
				break
		if alt_level < 0:
			fails += 1
			print("LEVELRULES FAIL: picture alternative missing")
		else:
			_start_run(alt_level)
			screen = Screen.GAME
			var alt_board := board
			var alt_deck_size := level_picture_deck.size()
			_place_piece(alt_idx, alt_anchor)
			if board == alt_board or level_ending or level_picture_deck.size() != alt_deck_size - 1:
				fails += 1
				print("LEVELRULES FAIL: picture alternative rejected")
		# A placement that makes the picture impossible to complete loses immediately.
		var dead_level := -1
		var dead_idx := -1
		var dead_anchor := Vector2i(-1, -1)
		for level_i in LEVEL_COUNT:
			if str(_level_def(level_i).get("type", "")) != "picture":
				continue
			_start_run(level_i)
			screen = Screen.GAME
			for i in hand.size():
				var hand_shape := int(hand[i].get("deck_shape", -1))
				var remaining_shapes := _picture_shapes_without(hand_shape)
				for mask in dealer.placements(hand[i], board):
					var candidate_anchor := _anchor_from_mask(hand[i], mask)
					if candidate_anchor.x < 0:
						continue
					if not _picture_remaining_solvable(board | int(mask), remaining_shapes):
						dead_level = level_i
						dead_idx = i
						dead_anchor = candidate_anchor
						break
				if dead_level >= 0:
					break
			if dead_level >= 0:
				break
		if dead_level < 0:
			fails += 1
			print("LEVELRULES FAIL: picture dead move missing")
		else:
			_start_run(dead_level)
			screen = Screen.GAME
			lives = 0
			var dead_board := board
			var dead_deck_size := level_picture_deck.size()
			_place_piece(dead_idx, dead_anchor)
			if not level_ending or level_end_win or level_end_reason != "picture_mistake" or board != dead_board or level_picture_deck.size() != dead_deck_size:
				fails += 1
				print("LEVELRULES FAIL: picture dead move state")
			_level_tick(1.0)
			if not game_over or overlay_mode != "level_lose" or level_fail_reason != "picture_mistake":
				fails += 1
				print("LEVELRULES FAIL: picture dead move overlay")
			game_over = false
			_clear_overlay()
		# A task life continues the level instead of wiping its progress.
		_start_run(picture_index)
		screen = Screen.GAME
		lives = 2
		var life_board := board
		var life_deck := level_picture_deck.size()
		_level_fail("picture_mistake")
		if not game_over or overlay_mode != "level_life":
			fails += 1
			print("LEVELRULES FAIL: level life prompt")
		_use_level_life()
		if game_over or overlay_mode != "" or lives != 1 or not level_mode or current_level != picture_index or board != life_board or level_picture_deck.size() != life_deck or not _any_piece_fits():
			fails += 1
			print("LEVELRULES FAIL: picture life continue")
		# A gem task keeps collected gems and the board on a life.
		_start_run(gem_index)
		screen = Screen.GAME
		var gem_life_cell := -1
		for i in 64:
			var gem_type := int(level_gems[i])
			if gem_type >= 0 and int(level_targets[gem_type]) > 0:
				gem_life_cell = i
				break
		if gem_life_cell < 0:
			fails += 1
			print("LEVELRULES FAIL: gem life missing gem")
		else:
			_level_collect_gems([gem_life_cell])
			var gem_life_board := board
			var gem_life_gems := level_gems.duplicate()
			var gem_life_collected := level_collected.duplicate()
			_level_fail("no_moves")
			_use_level_life()
			if game_over or overlay_mode != "" or board != gem_life_board or level_gems != gem_life_gems or level_collected != gem_life_collected or not _any_piece_fits():
				fails += 1
				print("LEVELRULES FAIL: gem life continue")
		# A cannon task restores the pre-shot board and gems on a life.
		_start_run(cannon_index)
		screen = Screen.GAME
		var cannon_life_board := board
		var cannon_life_gems := level_gems.duplicate()
		var cannon_life_collected := level_collected.duplicate()
		level_moves = 0
		_level_cannon_fail()
		_level_tick(3.0)
		if overlay_mode != "level_life":
			fails += 1
			print("LEVELRULES FAIL: cannon life prompt")
		_use_level_life()
		if game_over or overlay_mode != "" or board != cannon_life_board or level_gems != cannon_life_gems or level_collected != cannon_life_collected or level_moves <= 0 or not _any_piece_fits():
			fails += 1
			print("LEVELRULES FAIL: cannon life continue")
		# Undo works in a task and restores its level-specific state.
		_start_run(picture_index)
		screen = Screen.GAME
		var undo_board := board
		var undo_deck := level_picture_deck.size()
		var undo_steps := undo_left
		var undo_first: Dictionary = level_picture_deck[0]
		var undo_idx := -1
		for i in hand.size():
			if int(hand[i].get("deck_shape", -1)) == int(undo_first.shape):
				undo_idx = i
				break
		if undo_idx < 0:
			fails += 1
			print("LEVELRULES FAIL: task undo hand")
		else:
			_place_piece(undo_idx, undo_first.anchor)
			_try_undo()
			if board != undo_board or level_picture_deck.size() != undo_deck or undo_left != undo_steps - 1 or level_ending or game_over:
				fails += 1
				print("LEVELRULES FAIL: task undo")
		# Reroll works in a normal task without changing its objective state.
		_start_run(gem_index)
		screen = Screen.GAME
		var reroll_board := board
		var reroll_moves := level_moves
		var reroll_collected := level_collected.duplicate()
		var reroll_steps := reroll_left
		_try_reroll()
		if reroll_left != reroll_steps - 1 or hand.size() != 3 or board != reroll_board or level_moves != reroll_moves or level_collected != reroll_collected or reroll_phase == "":
			fails += 1
			print("LEVELRULES FAIL: task reroll")
		# The fixed picture deck is not reshuffled by the reroll button.
		_start_run(picture_index)
		screen = Screen.GAME
		var fixed_deck := level_picture_deck.size()
		var fixed_board := board
		var fixed_rerolls := reroll_left
		_try_reroll()
		if reroll_left != fixed_rerolls or level_picture_deck.size() != fixed_deck or board != fixed_board or reroll_phase != "":
			fails += 1
			print("LEVELRULES FAIL: picture reroll")
		# Task undo restores boss state as well.
		_start_run(boss_index)
		screen = Screen.GAME
		level_boss_active = true
		level_boss_hp = 7
		level_boss_stun = 3
		_push_undo_snapshot()
		level_boss_hp = 2
		level_boss_stun = 0
		_try_undo()
		if level_boss_hp != 7 or level_boss_stun != 3 or not level_boss_active:
			fails += 1
			print("LEVELRULES FAIL: boss task undo")
	print("LEVELRULES fails=%d" % fails)
	return fails

func _run_seedsearch(index: int) -> void:
	var wins := 0
	for seed_value in range(1, 5001):
		level_seed_override = seed_value
		var result := _simulate_level(index)
		if bool(result.get("win", false)):
			wins += 1
			print("SEEDFOUND level=%d seed=%d steps=%d" % [index + 1, seed_value, int(result.get("steps", 0))])
			if wins >= 3:
				break
	level_seed_override = 0
	print("SEEDSEARCH level=%d found=%d" % [index + 1, wins])
	get_tree().quit(0 if wins > 0 else 1)

func _random_test_board(d: DealerClass, seed_value: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var b := 0
	var steps := rng.randi_range(6, 30)
	for i in steps:
		var p: Dictionary = d.shapes[rng.randi_range(0, d.shapes.size() - 1)]
		var ps := d.placements(p, b)
		if ps.is_empty():
			break
		b |= ps[rng.randi_range(0, ps.size() - 1)]
		b = DealerClass.clear_lines(b)
	return b

func _run_selftest() -> void:
	var d := DealerClass.new(424242)
	var full_row := 0
	for x in 8:
		full_row |= 1 << x
	if DealerClass.clear_lines(full_row) != 0:
		print("SELFTEST FAIL: row clear")
		get_tree().quit(1)
		return
	var fails := 0
	var waves := 120
	for i in waves:
		var b := _random_test_board(d, i + 3)
		var h: Array = d.generate_wave(b)
		if h.size() != 3:
			fails += 1
			continue
		if not d.wave_solvable(b, h):
			fails += 1
		if not (d.can_place(h[0], b) or d.can_place(h[1], b) or d.can_place(h[2], b)):
			fails += 1
		var hc: Array = d.generate_wave_combo(b)
		if hc.size() != 3:
			fails += 1
		elif not d.wave_solvable(b, hc):
			fails += 1
		elif not (d.can_place(hc[0], b) or d.can_place(hc[1], b) or d.can_place(hc[2], b)):
			fails += 1
		var ha: Array = d.generate_wave_adaptive(b, 500)
		if ha.size() != 3:
			fails += 1
		elif not d.wave_solvable(b, ha):
			fails += 1
		elif not (d.can_place(ha[0], b) or d.can_place(ha[1], b) or d.can_place(ha[2], b)):
			fails += 1
	print("SELFTEST waves=%d fails=%d shapes=%d" % [waves, fails, d.shapes.size()])
	get_tree().quit(1 if fails > 0 else 0)

func _run_update_selftest() -> void:
	var fails := 0
	var payload := {
		"version": "9.9.9",
		"version_code": 99,
		"apk_url": "https://example.test/GlowBlocks.apk",
		"size": 111,
		"sha256": "aa",
		"windows_url": "https://example.test/GlowBlocks.exe",
		"windows_size": 222,
		"windows_sha256": "bb",
	}
	var windows_pkg := _update_package_for_platform(payload, "windows")
	if str(windows_pkg.get("version", "")) != "9.9.9":
		fails += 1
	if str(windows_pkg.get("url", "")) != "https://example.test/GlowBlocks.exe":
		fails += 1
	if int(windows_pkg.get("size", 0)) != 222:
		fails += 1
	if str(windows_pkg.get("sha256", "")) != "bb":
		fails += 1
	var android_pkg := _update_package_for_platform(payload, "android")
	if str(android_pkg.get("url", "")) != "https://example.test/GlowBlocks.apk":
		fails += 1
	if int(android_pkg.get("size", 0)) != 111:
		fails += 1
	if str(android_pkg.get("sha256", "")) != "aa":
		fails += 1
	var missing_windows := _update_package_for_platform({"version": "9.9.9", "apk_url": "https://example.test/a.apk", "sha256": "aa"}, "windows")
	if str(missing_windows.get("url", "")) != "" or str(missing_windows.get("sha256", "")) != "":
		fails += 1
	if not _version_is_newer("9.9.9", "3.11.0"):
		fails += 1
	if _version_is_newer("3.11.0", "3.11.0"):
		fails += 1
	print("UPDATETEST fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)

func _anchor_from_mask(piece: Dictionary, mask: int) -> Vector2i:
	for y in range(0, 9 - piece.h):
		for x in range(0, 9 - piece.w):
			var a := Vector2i(x, y)
			if _placement_mask(piece, a) == mask:
				return a
	return Vector2i(-1, -1)

func _run_mobiletest() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_apply_mobile_layout()
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	_touch_index = -1
	var ok := false
	for i in 3:
		var ps := dealer.placements(hand[i], board)
		if ps.is_empty():
			continue
		var p: Dictionary = hand[i]
		var anchor := _anchor_from_mask(p, ps[0])
		if anchor.x < 0:
			continue
		var tray_center := _hand_slot_pos(i)
		var desired := BOARD_ORIGIN + Vector2(anchor.x, anchor.y) * BOARD_CELL + Vector2(p.w, p.h) * BOARD_CELL * 0.5
		var press_screen := position + tray_center * scale
		var release_stage := desired + Vector2(0, _drag_lift(p))
		var release_screen := position + release_stage * scale
		var press := InputEventScreenTouch.new()
		press.index = 0
		press.pressed = true
		press.position = press_screen
		_input(press)
		if drag_index != i:
			continue
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = release_screen
		_input(drag)
		var release := InputEventScreenTouch.new()
		release.index = 0
		release.pressed = false
		release.position = release_screen
		_input(release)
		ok = hand_used[i]
		break
	print("MOBILETEST scale=%.2f touch=%s" % [_layout_scale, "ok" if ok else "fail"])
	get_tree().quit(0 if ok else 1)

func _layout_inside(rect: Rect2) -> bool:
	return rect.position.x >= -0.6 and rect.position.y >= -0.6 and rect.end.x <= W + 0.6 and rect.end.y <= H + 0.6

func _layout_hash_ok() -> bool:
	var ok := true
	if not _layout_inside(Rect2(BOARD_ORIGIN, Vector2(BOARD_CELL * 8.0, BOARD_CELL * 8.0))):
		ok = false
	for i in 3:
		var center := _hand_slot_pos(i)
		if not _layout_inside(Rect2(center - Vector2(TRAY_SLOT_WIDTH, TRAY_MAX_HEIGHT) * 0.5, Vector2(TRAY_SLOT_WIDTH, TRAY_MAX_HEIGHT))):
			ok = false
	for rect in [R_GEAR, R_LEVEL_BACK, R_UNDO, R_LEVEL_UNDO, R_REROLL]:
		if not _layout_inside(rect):
			ok = false
	var logo_rect := Rect2(_menu_logo_center - _menu_logo_size * 0.5, _menu_logo_size)
	if not _layout_inside(logo_rect):
		ok = false
	var saved_level := _has_saved_level
	var saved_run := _has_saved_run
	for level_save in [false, true]:
		for free_save in [false, true]:
			_has_saved_level = level_save
			_has_saved_run = free_save
			var menu_rects := _menu_visible_rects()
			for rect in menu_rects:
				if not _layout_inside(rect) or logo_rect.intersects(rect):
					ok = false
			for a in menu_rects.size():
				for b in range(a + 1, menu_rects.size()):
					if (menu_rects[a] as Rect2).grow(-0.5).intersects((menu_rects[b] as Rect2).grow(-0.5)):
						ok = false
	_has_saved_level = saved_level
	_has_saved_run = saved_run
	if not _layout_inside(_level_tile_rect(0)):
		ok = false
	if _levels_viewport_rect().size.y < LEVEL_TILE_SIZE.y:
		ok = false
	if not _layout_inside(R_LEVELS_BACK):
		ok = false
	for rect in [R_SETTINGS_BACK, R_SETTINGS_TASKS, R_SETTINGS_MENU, _settings_panel_rect, R_TAB_AUDIO, R_TAB_SKINS, R_TAB_ACCOUNT, R_TAB_DEALER, R_TAB_LANGUAGE,
			R_MUSIC_TRACK, R_SFX_TRACK, R_MUSIC_PREV, R_MUSIC_NEXT, R_MUSIC_CUSTOM, R_NARRATOR, R_VIBRATION,
			R_SKIN_LEFT, R_SKIN_RIGHT, R_SKIN_UPLOAD, R_AUTH_GOOGLE, R_AUTH_GITHUB, R_AUTH_OPEN, R_AUTH_CANCEL,
			R_ACCOUNT_LOGOUT, R_ACCOUNT_REPO, R_DEALER_CLASSIC, R_DEALER_OLD, R_DEALER_INFO_CLASSIC, R_DEALER_INFO_OLD,
			R_LANG_AUTO, R_LANG_RU, R_LANG_EN]:
		if not _layout_inside(rect):
			ok = false
	for rect in [R_OVER_PRIMARY_FINAL, R_OVER_SECONDARY_FINAL, R_OVER_PRIMARY_LOSS, R_OVER_SECONDARY_LOSS,
			R_OVER_REPORT, R_OVER_REPORT_BACK, R_UPDATE_PRIMARY, R_UPDATE_SECONDARY, R_UPDATE_CANCEL,
			R_DEALER_INFO_PANEL, R_DEALER_INFO_CLOSE, R_UPDATE_REMINDER]:
		if not _layout_inside(rect):
			ok = false
	if _layout_mode != "phone":
		var panel_left := _level_ui_left + 92.0
		if R_LEVEL_BACK.end.x > panel_left + 0.6 or R_UNDO.end.x > panel_left + 0.6:
			ok = false
	return ok

func _picture_tray_layout_ok() -> bool:
	var ok := true
	var candidates: Array = []
	var widest_level := -1
	var widest_deck := 0
	for i in LevelsData.LEVELS.size():
		var def: Dictionary = LevelsData.LEVELS[i]
		if str(def.get("type", "")) != "picture":
			continue
		var deck_count: int = (def.get("deck", []) as Array).size()
		if deck_count > widest_deck:
			widest_deck = deck_count
			widest_level = i
	if widest_level >= 0:
		candidates.append(widest_level)
	if 48 < LevelsData.LEVELS.size() and not candidates.has(48):
		candidates.append(48)
	for level_idx in candidates:
		var def: Dictionary = LevelsData.LEVELS[level_idx]
		var max_keep: int = (def.get("deck", []) as Array).size()
		for keep in range(max_keep, 0, -1):
			_start_run(level_idx)
			screen = Screen.GAME
			transitioning = false
			overlay_mode = ""
			while level_picture_deck.size() > keep:
				level_picture_deck.pop_back()
			_new_hand()
			if hand.size() != keep:
				ok = false
				print("PICTURETRAY FAIL: hand size level=%d keep=%d hand=%d" % [level_idx + 1, keep, hand.size()])
				continue
			var cell := _tray_cell_for_hand(hand)
			var piece_rects: Array = []
			for i in hand.size():
				var piece: Dictionary = hand[i]
				var center := _hand_slot_pos(i)
				var piece_rect := Rect2(
					center - Vector2(float(piece.w), float(piece.h)) * cell * 0.5,
					Vector2(float(piece.w), float(piece.h)) * cell
				)
				if not _layout_inside(piece_rect):
					ok = false
					print("PICTURETRAY FAIL: outside screen level=%d keep=%d i=%d" % [level_idx + 1, keep, i])
				if _layout_mode == "wide":
					if piece_rect.position.x < BOARD_ORIGIN.x + BOARD_CELL * 8.0 - 0.6:
						ok = false
						print("PICTURETRAY FAIL: not right of board level=%d keep=%d i=%d" % [level_idx + 1, keep, i])
				elif piece_rect.position.y < BOARD_ORIGIN.y + BOARD_CELL * 8.0 - 0.6:
					ok = false
					print("PICTURETRAY FAIL: overlaps board level=%d keep=%d i=%d" % [level_idx + 1, keep, i])
				for other_rect in piece_rects:
					if piece_rect.grow(-0.5).intersects((other_rect as Rect2).grow(-0.5)):
						ok = false
						print("PICTURETRAY FAIL: pieces overlap level=%d keep=%d i=%d" % [level_idx + 1, keep, i])
				piece_rects.append(piece_rect)
				drag_index = -1
				_on_press(center)
				if drag_index != i:
					ok = false
					print("PICTURETRAY FAIL: piece not grabbable level=%d keep=%d i=%d" % [level_idx + 1, keep, i])
				drag_index = -1
				mouse_pos = Vector2.ZERO
	print("PICTURETRAY %s max_deck=%d" % ["ok" if ok else "fail", widest_deck])
	return ok

func _run_layouttest() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_apply_mobile_layout()
	var layout_ok := _layout_hash_ok()
	var tray_ok := _picture_tray_layout_ok()
	var ok := layout_ok and tray_ok
	print("LAYOUTTEST mode=%s scale=%.2f design=%dx%d %s" % [_layout_mode, _layout_scale, roundi(W), roundi(H), "ok" if ok else "fail"])
	get_tree().quit(0 if ok else 1)

func _run_scrolltest() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_apply_mobile_layout()
	screen = Screen.LEVELS
	level_progress = LEVEL_COUNT
	transitioning = false
	enter_t = 1.0
	levels_scroll = 0.0
	_update_levels_scroll_limits()
	var ok := true
	if levels_scroll_max <= 1.0:
		ok = false
		print("SCROLLTEST FAIL: no scroll range")
	var p := _level_tile_rect(0).get_center()
	if not _levels_viewport_rect().has_point(p):
		ok = false
		print("SCROLLTEST FAIL: first tile not in viewport")
	_on_press(p)
	_levels_drag_to(p.y - 160.0)
	if levels_scroll <= 1.0:
		ok = false
		print("SCROLLTEST FAIL: drag did not scroll")
	_on_release(p - Vector2(0.0, 160.0))
	if transitioning or screen != Screen.LEVELS:
		ok = false
		print("SCROLLTEST FAIL: drag opened a level")
	levels_scroll = 0.0
	_update_levels_scroll_limits()
	_on_press(p)
	_on_release(p)
	if not transitioning:
		ok = false
		print("SCROLLTEST FAIL: tap did not start a level")
	transitioning = false
	print("SCROLLTEST %s range=%.1f" % ["ok" if ok else "fail", levels_scroll_max])
	get_tree().quit(0 if ok else 1)

func _run_run_save_test() -> void:
	var old_path := run_path
	var old_cloud_path := cloud_meta_path
	var old_no_persist := _no_persist
	var old_has_saved := _has_saved_run
	var old_free_active := _free_run_active
	var old_cloud_saved_at := cloud_run_saved_at
	var old_cloud_dirty := cloud_run_dirty
	run_path = "user://run_selftest.cfg"
	cloud_meta_path = "user://cloud_selftest.cfg"
	_no_persist = false
	var dir := DirAccess.open("user://")
	if dir != null:
		dir.remove(run_path.get_file())
		dir.remove(cloud_meta_path.get_file())
	_start_run()
	var move := _bot_choose_move()
	var placed := not move.is_empty()
	if placed:
		_place_piece(int(move.idx), Vector2i(move.anchor))
	_flush_score_flyers()
	var expected_board := board
	var expected_score := score
	var expected_combo := combo
	var expected_lives := lives
	var expected_hand_size := hand.size()
	var expected_hand_used := hand_used.duplicate()
	var expected_undo_left := undo_left
	var expected_undo_count := undo_history.size()
	var expected_rng := int(dealer.rng.state)
	var expected_level := level_mode
	_persist_free_run()
	_has_saved_run = false
	_load_saved_run_info()
	var info_ok := _has_saved_run
	_no_persist = true
	_restore_saved_run()
	var ok := placed and info_ok and not level_mode and not expected_level and board == expected_board and score == expected_score and combo == expected_combo and lives == expected_lives and hand.size() == expected_hand_size and hand_used == expected_hand_used and undo_left == expected_undo_left and undo_history.size() == expected_undo_count and int(dealer.rng.state) == expected_rng
	var cloud_state = _local_cloud_run_state()
	var cloud_ok := cloud_state != null and _local_cloud_run_matches(cloud_state)
	if cloud_state != null:
		var big_state: Dictionary = cloud_state.duplicate(true)
		big_state["board"] = 9223372036854775000
		big_state["rng_state"] = 9007199254740993
		var encoded_big := _encode_cloud_run_state(big_state)
		var decoded_big = _normalize_remote_run_state(JSON.parse_string(JSON.stringify(encoded_big)))
		cloud_ok = cloud_ok and int(decoded_big.get("board", 0)) == 9223372036854775000
		cloud_ok = cloud_ok and int(decoded_big.get("rng_state", 0)) == 9007199254740993
	_no_persist = false
	var apply_at := cloud_run_saved_at + 1.0
	cloud_ok = cloud_ok and _apply_cloud_run_state(cloud_state, apply_at)
	cloud_ok = cloud_ok and _has_saved_run and not cloud_run_dirty and _local_cloud_run_matches(cloud_state)
	_free_run_active = true
	_reconcile_cloud_run({"run": null, "run_saved_at": apply_at + 5.0})
	cloud_ok = cloud_ok and _has_saved_run and not cloud_run_dirty
	_free_run_active = false
	_reconcile_cloud_run({"run": null, "run_saved_at": apply_at + 5.0})
	cloud_ok = cloud_ok and not _has_saved_run and not cloud_run_dirty and not FileAccess.file_exists(run_path)
	cloud_ok = cloud_ok and _normalize_remote_run_state({"version": 1, "colors": [0], "hand_ids": [0]}).is_empty()
	var log_board := board
	var log_score := score
	var log_hand := hand.size()
	var log_undo := undo_history.size()
	var log_lives := lives
	ok = ok and _run_level_resume_test()
	print("RUNSAVETEST %s board=%d score=%d hand=%d undo=%d lives=%d" % ["ok" if ok else "fail", log_board, log_score, log_hand, log_undo, log_lives])
	print("CLOUDSYNCTEST %s" % ("ok" if cloud_ok else "fail"))
	ok = ok and cloud_ok
	_no_persist = false
	_clear_saved_run()
	if dir != null:
		dir.remove(cloud_meta_path.get_file())
	run_path = old_path
	cloud_meta_path = old_cloud_path
	_no_persist = old_no_persist
	_has_saved_run = old_has_saved
	_free_run_active = old_free_active
	cloud_run_saved_at = old_cloud_saved_at
	cloud_run_dirty = old_cloud_dirty
	get_tree().quit(0 if ok else 1)

func _level_resume_signature() -> Dictionary:
	return {
		"level": current_level,
		"board": board,
		"colors": colors.duplicate(),
		"score": score,
		"combo": combo,
		"hand_ids": _serialize_piece_ids(hand),
		"hand_used": hand_used.duplicate(),
		"rng": int(dealer.rng.state),
		"lives": lives,
		"undo_left": undo_left,
		"reroll_left": reroll_left,
		"level_type": level_type,
		"deck": level_picture_deck.duplicate(true),
		"picture_strict": level_picture_strict,
		"picture_fill": level_picture_fill,
		"gems": level_gems.duplicate(),
		"targets": level_targets.duplicate(),
		"collected": level_collected.duplicate(),
		"moves": level_moves,
		"moves_max": level_moves_max,
		"boss_hp": level_boss_hp,
		"boss_max_hp": level_boss_max_hp,
		"boss_color": level_boss_color,
		"boss_stun": level_boss_stun,
		"boss_active": level_boss_active,
		"boss_cells": boss_cells,
		"undo_count": undo_history.size(),
	}

func _run_level_resume_test() -> bool:
	var old_level_path := level_run_path
	var old_no_persist := _no_persist
	var old_has_saved_level := _has_saved_level
	var old_saved_level_index := _saved_level_index
	level_run_path = "user://level_run_selftest.cfg"
	_no_persist = false
	var dir := DirAccess.open("user://")
	if dir != null:
		dir.remove(level_run_path.get_file())
	_has_saved_level = false
	_saved_level_index = -1
	var ok := true

	_start_run(48)
	var move := _bot_choose_move()
	if move.is_empty():
		ok = false
		print("LEVELRESUMETEST FAIL: picture move")
	else:
		_place_piece(int(move.idx), Vector2i(move.anchor))
	var picture_signature := _level_resume_signature()
	var picture_state := _read_level_run_state()
	if picture_state.is_empty() or int(picture_state.get("level", -1)) != 48:
		ok = false
		print("LEVELRESUMETEST FAIL: picture save")
	var saved_free_flag := _has_saved_run
	_has_saved_level = false
	_saved_level_index = -1
	_load_saved_run_info()
	if not _has_saved_level or _saved_level_index != 48:
		ok = false
		print("LEVELRESUMETEST FAIL: startup detection")
	_has_saved_run = saved_free_flag
	_restore_level_run()
	if _level_resume_signature() != picture_signature:
		ok = false
		print("LEVELRESUMETEST FAIL: picture restore")

	_start_run(37)
	level_boss_active = true
	level_boss_hp = 4
	level_boss_max_hp = 6
	level_boss_color = "blue"
	level_boss_stun = 2
	level_boss_intro_moves = 2
	boss_cells = 3
	board = 3
	colors[0] = 0
	colors[1] = 0
	_persist_level_run()
	var boss_signature := _level_resume_signature()
	_restore_level_run()
	if _level_resume_signature() != boss_signature:
		ok = false
		print("LEVELRESUMETEST FAIL: boss restore")

	_start_run(33)
	level_moves = 4
	hand_used[1] = true
	_persist_level_run()
	var cannon_signature := _level_resume_signature()
	_restore_level_run()
	if _level_resume_signature() != cannon_signature:
		ok = false
		print("LEVELRESUMETEST FAIL: cannon restore")

	lives = 0
	_level_fail("no_moves")
	if _has_saved_level or FileAccess.file_exists(level_run_path):
		ok = false
		print("LEVELRESUMETEST FAIL: final fail did not clear save")
	if dir != null:
		dir.remove(level_run_path.get_file())
	level_run_path = old_level_path
	_no_persist = old_no_persist
	_has_saved_level = old_has_saved_level
	_saved_level_index = old_saved_level_index
	print("LEVELRESUMETEST %s" % ("ok" if ok else "fail"))
	return ok

func _test_loss_report() -> bool:
	_debug_report_shot()
	if overlay_mode != "report":
		print("REPORTTEST FAIL: free report did not open")
		return false
	if not bool(loss_report.get("found", false)):
		print("REPORTTEST FAIL: free report not found")
		return false
	if move_log.is_empty():
		print("REPORTTEST FAIL: free move log empty")
		return false
	if int(loss_report.get("safe_mask", 0)) == 0 or int(loss_report.get("safe_mask", 0)) == int(loss_report.get("actual_mask", 0)):
		print("REPORTTEST FAIL: free safe move missing")
		return false
	var entry: Dictionary = move_log[move_log.size() - 1]
	var hand_value = entry.get("hand", [])
	var used_value = entry.get("hand_used", [])
	var actual_idx := int(loss_report.get("actual_idx", -1))
	var safe_idx := int(loss_report.get("safe_idx", -1))
	if actual_idx < 0 or safe_idx < 0 or actual_idx >= hand_value.size() or safe_idx >= hand_value.size():
		print("REPORTTEST FAIL: free report indices")
		return false
	var actual_used: Array = used_value.duplicate()
	actual_used[actual_idx] = true
	var actual_merged := int(entry.board) | int(loss_report.actual_mask)
	var actual_after := actual_merged & ~_full_lines(actual_merged)
	if _report_hand_remaining_safe(actual_after, hand_value, actual_used):
		print("REPORTTEST FAIL: actual move should be unsafe")
		return false
	var safe_used: Array = used_value.duplicate()
	safe_used[safe_idx] = true
	var safe_merged := int(entry.board) | int(loss_report.safe_mask)
	var safe_after := safe_merged & ~_full_lines(safe_merged)
	if not _report_hand_remaining_safe(safe_after, hand_value, safe_used):
		print("REPORTTEST FAIL: suggested move is not safe")
		return false
	if _report_body(loss_report).strip_edges() == "":
		print("REPORTTEST FAIL: free report body")
		return false
	_close_report()
	if overlay_mode != "final":
		print("REPORTTEST FAIL: report back")
		return false
	var saved_report := loss_report.duplicate(true)
	screen = Screen.GAME
	transitioning = false
	game_over = true
	overlay_mode = "life"
	overlay_t = 1.0
	loss_report = saved_report
	_on_press(R_OVER_REPORT.get_center())
	if overlay_mode != "report" or report_return_mode != "life":
		print("REPORTTEST FAIL: life report button")
		return false
	_close_report()
	if overlay_mode != "life":
		print("REPORTTEST FAIL: life report back")
		return false

	var picture_ok := false
	for level_index in LEVEL_COUNT:
		var level_def := _level_def(level_index)
		if str(level_def.get("type", "")) != "picture":
			continue
		_start_run(level_index)
		screen = Screen.GAME
		transitioning = false
		game_over = false
		overlay_mode = ""
		lives = 0
		var found_wrong := false
		for i in hand.size():
			var piece: Dictionary = hand[i]
			var shape_id := int(piece.get("deck_shape", -1))
			for mask_value in dealer.placements(piece, board):
				var anchor := _anchor_from_mask(piece, int(mask_value))
				if anchor.x < 0:
					continue
				var is_target := false
				for item in level_picture_deck:
					var target_anchor: Vector2i = item.get("anchor", Vector2i.ZERO)
					if int(item.get("shape", -1)) == shape_id and target_anchor == anchor:
						is_target = true
						break
				if is_target:
					continue
				_picture_mistake(piece, anchor, i)
				_level_fail("picture_mistake")
				found_wrong = true
				break
			if found_wrong:
				break
		if not found_wrong:
			continue
		var safe_anchor: Vector2i = loss_report.get("safe_anchor", Vector2i.ZERO)
		var actual_anchor: Vector2i = loss_report.get("actual_anchor", Vector2i.ZERO)
		if bool(loss_report.get("found", false)) and str(loss_report.get("kind", "")) == "picture" and int(loss_report.get("safe_mask", 0)) != 0 and safe_anchor != actual_anchor:
			picture_ok = true
			break
	if not picture_ok:
		print("REPORTTEST FAIL: picture report")
		return false
	print("REPORTTEST free=ok picture=ok")
	return true

func _run_machinetest() -> void:
	if not _test_voice_assets():
		print("MACHINETEST FAIL: voice assets")
		get_tree().quit(1)
		return
	print("MACHINETEST voice=ok")
	if not _test_callouts():
		print("MACHINETEST FAIL: callouts")
		get_tree().quit(1)
		return
	print("MACHINETEST callouts=ok")
	if not _test_reroll():
		print("MACHINETEST FAIL: reroll")
		get_tree().quit(1)
		return
	print("MACHINETEST reroll=ok")
	if not _test_undo():
		print("MACHINETEST FAIL: undo")
		get_tree().quit(1)
		return
	print("MACHINETEST undo=ok")
	if not _test_drag():
		print("MACHINETEST FAIL: drag/drop")
		get_tree().quit(1)
		return
	print("MACHINETEST drag=ok")
	if not _test_touch():
		print("MACHINETEST FAIL: touch")
		get_tree().quit(1)
		return
	print("MACHINETEST touch=ok")
	if MUSIC_TRACKS.size() < 6:
		print("MACHINETEST FAIL: music tracks=%d" % MUSIC_TRACKS.size())
		get_tree().quit(1)
		return
	for track in MUSIC_TRACKS:
		var music_stream = track.stream
		if music_stream.get_length() < 1.0:
			print("MACHINETEST FAIL: music length")
			get_tree().quit(1)
			return
		if music_stream is AudioStreamWAV and music_stream.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			print("MACHINETEST FAIL: wav loop")
			get_tree().quit(1)
			return
		if music_stream is AudioStreamOggVorbis and not music_stream.loop:
			print("MACHINETEST FAIL: ogg loop")
			get_tree().quit(1)
			return
	if not _test_custom_assets():
		print("MACHINETEST FAIL: custom assets")
		get_tree().quit(1)
		return
	var wide_cell := _tray_cell_for_hand([{"w": 5, "h": 1}, {"w": 3, "h": 3}])
	if wide_cell * 5.0 > TRAY_SLOT_WIDTH + 0.01:
		print("MACHINETEST FAIL: tray fit")
		get_tree().quit(1)
		return
	if not _test_settings():
		print("MACHINETEST FAIL: settings")
		get_tree().quit(1)
		return
	if not _test_language_persistence():
		print("MACHINETEST FAIL: language save")
		get_tree().quit(1)
		return
	print("MACHINETEST language=ok")
	print("MACHINETEST music=%d custom_assets=ok trayfit=ok settings=ok" % MUSIC_TRACKS.size())
	if not _test_boss_music():
		print("MACHINETEST FAIL: boss music")
		get_tree().quit(1)
		return
	print("MACHINETEST boss_music=ok")
	if not _test_loss_report():
		print("MACHINETEST FAIL: loss report")
		get_tree().quit(1)
		return
	print("MACHINETEST report=ok")
	_start_run()
	var placed := 0
	var revives := 0
	var last_score := 0
	var result := "timeout"
	for step in 4000:
		if game_over:
			if lives > 0 and overlay_mode == "life":
				revives += 1
				_use_life()
				_clear_overlay()
				continue
			result = "finished"
			break
		var did := false
		for i in 3:
			if hand_used[i]:
				continue
			var ps := dealer.placements(hand[i], board)
			if ps.is_empty():
				continue
			var anchor := _anchor_from_mask(hand[i], ps[0])
			if anchor.x < 0:
				continue
			_place_piece(i, anchor)
			placed += 1
			did = true
			break
		if not did:
			_game_over()
		if score < last_score:
			print("MACHINETEST FAIL: score went down")
			get_tree().quit(1)
			return
		last_score = score
	print("MACHINETEST result=%s placed=%d revives=%d score=%d lives=%d" % [result, placed, revives, score, lives])
	get_tree().quit(0)

func _test_drag() -> bool:
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	for i in 3:
		var ps := dealer.placements(hand[i], board)
		if ps.is_empty():
			continue
		var p: Dictionary = hand[i]
		var anchor := _anchor_from_mask(p, ps[0])
		if anchor.x < 0:
			continue
		var tray_center := _hand_slot_pos(i)
		var desired := BOARD_ORIGIN + Vector2(anchor.x, anchor.y) * BOARD_CELL + Vector2(p.w, p.h) * BOARD_CELL * 0.5
		mouse_pos = tray_center
		_on_press(tray_center)
		if drag_index != i:
			continue
		var release_pos := desired + Vector2(0, _drag_lift(p))
		mouse_pos = release_pos
		_on_release(release_pos)
		return hand_used[i]
	return false

func _test_touch() -> bool:
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	_touch_index = -1
	for i in 3:
		var ps := dealer.placements(hand[i], board)
		if ps.is_empty():
			continue
		var p: Dictionary = hand[i]
		var anchor := _anchor_from_mask(p, ps[0])
		if anchor.x < 0:
			continue
		var tray_center := _hand_slot_pos(i)
		var desired := BOARD_ORIGIN + Vector2(anchor.x, anchor.y) * BOARD_CELL + Vector2(p.w, p.h) * BOARD_CELL * 0.5
		var press := InputEventScreenTouch.new()
		press.index = 0
		press.pressed = true
		press.position = tray_center
		_input(press)
		if drag_index != i:
			continue
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = desired + Vector2(0, _drag_lift(p))
		_input(drag)
		var release := InputEventScreenTouch.new()
		release.index = 0
		release.pressed = false
		release.position = desired + Vector2(0, _drag_lift(p))
		_input(release)
		return hand_used[i]
	return false

func _test_custom_assets() -> bool:
	if FileAccess.file_exists("res://assets/sounds/music.wav"):
		var wav_bytes := FileAccess.get_file_as_bytes("res://assets/sounds/music.wav")
		if _load_audio_from_bytes(wav_bytes, "wav").is_empty():
			return false
	if FileAccess.file_exists("res://assets/sounds/music_morning.ogg"):
		var ogg_bytes := FileAccess.get_file_as_bytes("res://assets/sounds/music_morning.ogg")
		if _load_audio_from_bytes(ogg_bytes, "ogg").is_empty():
			return false
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.85, 0.4, 0.2, 1.0))
	var png_bytes := img.save_png_to_buffer()
	var test_img := _load_image_from_bytes(png_bytes, "png")
	return test_img != null and _install_custom_skin(test_img, 256, false, false)

func _test_boss_music() -> bool:
	if boss_music_stream == null or boss_music_player == null:
		return false
	if boss_music_stream.get_length() < 8.0:
		return false
	if boss_music_stream is AudioStreamOggVorbis and not boss_music_stream.loop:
		return false
	if boss_music_stream is AudioStreamWAV and boss_music_stream.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		return false
	var old_screen := screen
	var old_level_mode := level_mode
	var old_level_type := level_type
	var old_boss_hp := level_boss_hp
	var old_boss_active := level_boss_active
	var old_boss_intro := level_boss_intro_active
	var old_level_ending := level_ending
	var old_game_over := game_over
	screen = Screen.GAME
	level_mode = true
	level_type = "boss"
	level_boss_hp = 5
	level_boss_active = true
	level_boss_intro_active = false
	level_ending = false
	game_over = false
	_update_boss_music()
	var ok := boss_music_on
	level_boss_hp = 0
	_update_boss_music()
	ok = ok and not boss_music_on
	screen = old_screen
	level_mode = old_level_mode
	level_type = old_level_type
	level_boss_hp = old_boss_hp
	level_boss_active = old_boss_active
	level_boss_intro_active = old_boss_intro
	level_ending = old_level_ending
	game_over = old_game_over
	_update_boss_music()
	return ok

func _test_settings() -> bool:
	screen = Screen.SETTINGS
	transitioning = false
	settings_tab = 0
	var before_track := music_track_index
	_on_press(R_MUSIC_NEXT.get_center())
	if music_track_index == before_track:
		return false
	var before_voice := voice_enabled
	_on_press(R_NARRATOR.get_center())
	if voice_enabled == before_voice:
		return false
	_on_press(R_NARRATOR.get_center())
	if voice_enabled != before_voice:
		return false
	_on_press(R_TAB_SKINS.get_center())
	if settings_tab != 1:
		return false
	var before_skin := skin_index
	_on_press(R_SKIN_RIGHT.get_center())
	if skin_index == before_skin:
		return false
	_on_press(R_SKIN_LEFT.get_center())
	_on_press(R_TAB_ACCOUNT.get_center())
	if settings_tab != 2:
		return false
	_on_press(R_TAB_DEALER.get_center())
	if settings_tab != 3:
		return false
	var before_mode := dealer_mode
	_on_press(R_DEALER_OLD.get_center())
	if dealer_mode == before_mode:
		return false
	_on_press(R_DEALER_CLASSIC.get_center())
	if dealer_mode != before_mode:
		return false
	_on_press(R_DEALER_INFO_CLASSIC.get_center())
	if dealer_info_mode != "classic":
		return false
	_on_press(R_DEALER_INFO_CLOSE.get_center())
	if dealer_info_mode != "":
		return false
	_on_press(R_DEALER_INFO_OLD.get_center())
	if dealer_info_mode != "old":
		return false
	_on_press(R_DEALER_INFO_CLOSE.get_center())
	if dealer_info_mode != "":
		return false
	var old_language := _lang
	var old_language_setting := language_setting
	var old_notice_text := _notice_text
	var old_notice_t := _notice_t
	_on_press(R_TAB_LANGUAGE.get_center())
	if settings_tab != 4:
		return false
	_on_press(R_LANG_RU.get_center())
	if language_setting != "ru" or (_lang_fixed == "" and _lang != "ru"):
		return false
	_on_press(R_LANG_EN.get_center())
	if language_setting != "en" or (_lang_fixed == "" and _lang != "en"):
		return false
	_on_press(R_LANG_AUTO.get_center())
	if language_setting != "auto" or (_lang_fixed == "" and _lang != _detect_language()):
		return false
	_lang = old_language
	language_setting = old_language_setting
	_notice_text = old_notice_text
	_notice_t = old_notice_t
	_on_press(R_TAB_AUDIO.get_center())
	return settings_tab == 0

func _test_language_persistence() -> bool:
	var old_path := cfg_path
	var old_no_persist := _no_persist
	var old_setting := language_setting
	var old_lang := _lang
	cfg_path = OS.get_temp_dir().path_join("glow_blocks_language_selftest.cfg")
	var dir := DirAccess.open(OS.get_temp_dir())
	if dir != null:
		dir.remove(cfg_path.get_file())
	_no_persist = false
	language_setting = "en"
	_save_progress()
	language_setting = "auto"
	_load_progress()
	_lang = _resolve_language()
	var ok := language_setting == "en"
	if _lang_fixed == "":
		ok = ok and _lang == "en"
	if dir != null:
		dir.remove(cfg_path.get_file())
	cfg_path = old_path
	_no_persist = old_no_persist
	language_setting = old_setting
	_lang = old_lang
	return ok

func _test_undo() -> bool:
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	var before_board := board
	var before_score := score
	var before_used := hand_used.duplicate()
	for i in 3:
		var ps := dealer.placements(hand[i], board)
		if ps.is_empty():
			continue
		var anchor := _anchor_from_mask(hand[i], ps[0])
		if anchor.x < 0:
			continue
		_place_piece(i, anchor)
		var moved := board != before_board or score != before_score
		_try_undo()
		var same_used: bool = hand_used[0] == before_used[0] and hand_used[1] == before_used[1] and hand_used[2] == before_used[2]
		return moved and board == before_board and score == before_score and same_used and undo_left == MAX_UNDOS - 1
	return false

func _test_reroll() -> bool:
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	_try_reroll()
	return reroll_left == MAX_REROLLS - 1 and reroll_phase == "out" and reroll_old_hand.size() == 3 and hand.size() == 3 and not hand_used[0] and undo_history.is_empty()

func _test_callouts() -> bool:
	for n in [2, 3, 4, 5]:
		_start_run()
		screen = Screen.GAME
		transitioning = false
		overlay_mode = ""
		board = 0
		colors.fill(-1)
		for y in n:
			for x in 8:
				if x != 0:
					board |= 1 << (y * 8 + x)
					colors[y * 8 + x] = 0
		board |= 1 << (7 * 8 + 7)
		colors[7 * 8 + 7] = 0
		var piece: Dictionary = {}
		var one: Dictionary = {}
		for s in dealer.shapes:
			if s.w == 1 and s.h == n and s.count == n:
				piece = s
			if s.count == 1:
				one = s
		hand = [piece, one, one]
		hand_used = [false, false, true]
		_place_piece(0, Vector2i(0, 0))
		var expected: String = _t("good" if n == 2 else ("great" if n == 3 else "excellent"))
		if callout.is_empty() or str(callout.get("text", "")) != expected:
			print("CALLTEXT n=%d got=%s want=%s" % [n, str(callout.get("text", "")), expected])
			return false
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	board = 0
	colors.fill(-1)
	for y in 3:
		for x in range(3, 8):
			board |= 1 << (y * 8 + x)
			colors[y * 8 + x] = 0
	for y in range(3, 8):
		for x in 3:
			board |= 1 << (y * 8 + x)
			colors[y * 8 + x] = 0
	board |= 1 << (3 * 8 + 3)
	colors[3 * 8 + 3] = 0
	var square: Dictionary = {}
	var one: Dictionary = {}
	for s in dealer.shapes:
		if s.w == 3 and s.h == 3 and s.count == 9:
			square = s
		if s.count == 1:
			one = s
	hand = [square, one, one]
	hand_used = [false, false, true]
	_place_piece(0, Vector2i(0, 0))
	if callout.is_empty() or str(callout.get("text", "")) != _t("monster") or not monster_event_active:
		print("CALLTEXT n=6 got=%s event=%s" % [str(callout.get("text", "")), str(monster_event_active)])
		return false
	_start_run()
	screen = Screen.GAME
	transitioning = false
	overlay_mode = ""
	board = 0
	colors.fill(-1)
	for x in range(1, 8):
		board |= 1 << x
		colors[x] = 0
	var single: Dictionary = {}
	for s in dealer.shapes:
		if s.count == 1:
			single = s
			break
	hand = [single, single, single]
	hand_used = [false, false, true]
	_place_piece(0, Vector2i(0, 0))
	if callout.is_empty() or str(callout.get("text", "")) != _t("unbelievable") or fever_t <= 0.0:
		print("CALLTEXT full-clear got=%s fever=%.2f" % [str(callout.get("text", "")), fever_t])
		return false
	return true

func _test_voice_assets() -> bool:
	for lg in ["en", "ru"]:
		for key in ["good", "great", "excellent", "unbelievable", "monster"]:
			if not voice_streams.has("%s_%s" % [lg, key]):
				return false
	return true

func _debug_report_shot() -> void:
	_start_run()
	screen = Screen.GAME
	transitioning = false
	enter_t = 1.0
	var line_piece: Dictionary = {}
	var square_piece: Dictionary = {}
	for shape in dealer.shapes:
		if line_piece.is_empty() and int(shape.w) == 3 and int(shape.h) == 1 and int(shape.count) == 3:
			line_piece = shape.duplicate(true)
		if square_piece.is_empty() and int(shape.w) == 3 and int(shape.h) == 3 and int(shape.count) == 9:
			square_piece = shape.duplicate(true)
	if line_piece.is_empty() or square_piece.is_empty():
		return
	dealer = DealerClass.new(424242)
	board = 0
	colors.fill(-1)
	for y in 8:
		for x in 8:
			var empty_cell := (y >= 1 and y <= 3 and x >= 1 and x <= 3)
			empty_cell = empty_cell or (y == 5 and x <= 2)
			empty_cell = empty_cell or (y == 1 and x == 5)
			empty_cell = empty_cell or (y == 7 and x == 7)
			empty_cell = empty_cell or (y == 0 and x == 0)
			empty_cell = empty_cell or (y == 4 and x == 4)
			empty_cell = empty_cell or (y == 6 and x == 6)
			if empty_cell:
				continue
			var ci: int = y * 8 + x
			board |= 1 << ci
			colors[ci] = (x + y) % COLOR_COUNT
	hand = [line_piece.duplicate(true), square_piece.duplicate(true), line_piece.duplicate(true)]
	hand_used = [false, false, true]
	wave_t = 1.0
	score = 1240
	display_score = 1240.0
	best = maxi(best, 1240)
	lives = 0
	game_over = false
	overlay_mode = ""
	overlay_t = 0.0
	move_log.clear()
	picture_mistake_info = {}
	loss_report = {}
	_place_piece(0, Vector2i(1, 1))
	if overlay_mode == "final":
		_open_report()

func _debug_picture_report_shot() -> void:
	for level_index in LEVEL_COUNT:
		var level_def := _level_def(level_index)
		if str(level_def.get("type", "")) != "picture":
			continue
		_start_run(level_index)
		screen = Screen.GAME
		transitioning = false
		enter_t = 1.0
		game_over = false
		overlay_mode = ""
		lives = 0
		for i in hand.size():
			var piece: Dictionary = hand[i]
			var shape_id := int(piece.get("deck_shape", -1))
			for mask_value in dealer.placements(piece, board):
				var anchor := _anchor_from_mask(piece, int(mask_value))
				if anchor.x < 0:
					continue
				var is_target := false
				for item in level_picture_deck:
					var target_anchor: Vector2i = item.get("anchor", Vector2i.ZERO)
					if int(item.get("shape", -1)) == shape_id and target_anchor == anchor:
						is_target = true
						break
				if is_target:
					continue
				_picture_mistake(piece, anchor, i)
				_level_fail("picture_mistake")
				if overlay_mode == "level_lose":
					_open_report()
				return

func _setup_shot_state(args: PackedStringArray) -> void:
	trans_alpha = 0.0
	transitioning = false
	enter_t = 1.0
	screen = Screen.MENU
	var shot_level := -1
	var shot_bot_moves := 0
	for a in args:
		if a.begins_with("--skin="):
			skin_index = clampi(int(a.substr(7)), 0, SKINS.size() - 1)
			_apply_skin()
		elif a.begins_with("--best="):
			best = int(a.substr(7))
		elif a.begins_with("--customskin="):
			var skin_path := a.substr(13)
			var skin_bytes := FileAccess.get_file_as_bytes(skin_path)
			var skin_img := _load_image_from_bytes(skin_bytes, skin_path.get_extension())
			if skin_img != null:
				_install_custom_skin(skin_img, 256, true, false)
		elif a.begins_with("--tab="):
			settings_tab = clampi(int(a.substr(6)), 0, 4)
		elif a.begins_with("--dealermode="):
			var mode_value := a.substr(13)
			if mode_value == "classic" or mode_value == "old":
				dealer_mode = mode_value
		elif a.begins_with("--dealerinfo="):
			var info_value := a.substr(13)
			if info_value == "classic" or info_value == "old":
				dealer_info_mode = info_value
		elif a.begins_with("--authproviders="):
			auth_providers = Array(a.substr(16).split(",", false))
			auth_providers_loaded = true
			auth_server_ok = true
		elif a.begins_with("--fakeaccount="):
			var account_value := a.substr(14)
			var parts := account_value.split(":", true, 1)
			auth_token = "debug"
			auth_provider = parts[0]
			auth_name = parts[1] if parts.size() > 1 else parts[0].capitalize()
			auth_login = auth_name
		elif a.begins_with("--authremote="):
			auth_remote_best = int(a.substr(13))
		elif a.begins_with("--authremotelevel="):
			auth_remote_level = int(a.substr(18))
		elif a.begins_with("--fakelogin="):
			auth_login_active = true
			auth_login_provider = a.substr(12)
			auth_user_code = "ABCD-1234"
			auth_verification_uri = "https://github.com/login/device"
			auth_login_interval = 5.0
			auth_login_expires_at = Time.get_unix_time_from_system() + 900.0
		elif a.begins_with("--level="):
			shot_level = clampi(int(a.substr(8)) - 1, 0, LEVEL_COUNT - 1)
		elif a == "--menusave":
			_has_saved_run = true
		elif a == "--menulevelsave":
			_has_saved_level = true
			_saved_level_index = 0
		elif a.begins_with("--progress="):
			level_progress = clampi(int(a.substr(11)), 0, LEVEL_COUNT)
		elif a == "--unlockall":
			level_progress = LEVEL_COUNT
		elif a.begins_with("--levelbot="):
			shot_bot_moves = maxi(0, int(a.substr(11)))
		elif a.begins_with("--levelscroll="):
			levels_scroll = maxf(0.0, float(a.substr(14)))
	if args.has("--levels"):
		screen = Screen.LEVELS
		enter_t = 1.0
		_update_levels_scroll_limits()
	elif shot_level >= 0:
		screen = Screen.GAME
		_start_run(shot_level)
		enter_t = 1.0
		for k in shot_bot_moves:
			if level_ending or game_over:
				break
			var bot_move := _bot_choose_move()
			if bot_move.is_empty():
				break
			_place_piece(int(bot_move.idx), Vector2i(bot_move.anchor))
		if level_type == "picture" and level_picture_strict:
			if args.has("--picturewrong") and not hand.is_empty():
				var bad_idx := -1
				var bad_anchor := Vector2i(-1, -1)
				for i in hand.size():
					var hand_shape := int(hand[i].get("deck_shape", -1))
					for mask in dealer.placements(hand[i], board):
						var candidate_anchor := _anchor_from_mask(hand[i], mask)
						if candidate_anchor.x < 0:
							continue
						var is_target := false
						for entry in level_picture_deck:
							if int(entry.shape) == hand_shape and Vector2i(entry.anchor) == candidate_anchor:
								is_target = true
								break
						if not is_target:
							bad_idx = i
							bad_anchor = candidate_anchor
							break
					if bad_idx >= 0:
						break
				if bad_idx >= 0:
					_place_piece(bad_idx, bad_anchor)
	if args.has("--demo") or args.has("--over") or args.has("--over2") or args.has("--fx") or args.has("--hover") or args.has("--fever") or args.has("--monsterevent") or args.has("--scorefx") or args.has("--reroll") or args.has("--traytest"):
		screen = Screen.GAME
		_start_run()
		_demo_board()
		if args.has("--traytest"):
			var row5: Dictionary = {}
			var square3: Dictionary = {}
			for shape in dealer.shapes:
				if row5.is_empty() and int(shape.w) == 5 and int(shape.h) == 1:
					row5 = shape
				if square3.is_empty() and int(shape.w) == 3 and int(shape.h) == 3:
					square3 = shape
			if not row5.is_empty() and not square3.is_empty():
				hand = [row5, square3, row5]
				hand_used = [false, false, false]
				wave_t = 1.0
		if args.has("--hover"):
			board = 0
			colors.fill(-1)
			for x in range(0, 7):
				var ci3: int = 3 * 8 + x
				board |= 1 << ci3
				colors[ci3] = x % COLOR_COUNT
			for piece in dealer.shapes:
				if int(piece.count) == 1:
					hand = [piece, piece, piece]
					break
			hand_used = [false, false, false]
			drag_index = 0
			drag_pick = Vector2.ZERO
			var hover_center := BOARD_ORIGIN + Vector2(7, 3) * BOARD_CELL + Vector2(BOARD_CELL, BOARD_CELL) * 0.5
			mouse_pos = hover_center + Vector2(0, _drag_lift(hand[0]))
			score = 1280
			display_score = 1280.0
			wave_t = 1.0
		if args.has("--fever"):
			board = 0
			colors.fill(-1)
			score = 37523
			display_score = 37523.0
			wave_t = 1.0
			_show_callout(8, true)
			_start_fever()
		if args.has("--monsterevent"):
			_show_callout(6, false)
			_start_monster_event()
		if args.has("--scorefx"):
			board = 0
			colors.fill(-1)
			for y in 2:
				for x in 8:
					if x != 0:
						board |= 1 << (y * 8 + x)
						colors[y * 8 + x] = 0
			board |= 1 << (7 * 8 + 7)
			colors[7 * 8 + 7] = 0
			var line_piece: Dictionary = {}
			var junk: Dictionary = {}
			for s in dealer.shapes:
				if s.w == 1 and s.h == 2 and s.count == 2:
					line_piece = s
				if s.count == 1:
					junk = s
			hand = [line_piece, junk, junk]
			hand_used = [false, false, true]
			score = 0
			display_score = 0.0
			_place_piece(0, Vector2i(0, 0))
		if args.has("--reroll"):
			_try_reroll()
		if args.has("--fx"):
			var cells: Array = []
			var cis: Array = []
			for y in 8:
				for x in 8:
					var ci2: int = y * 8 + x
					if board & (1 << ci2):
						cells.append(ci2)
						cis.append(colors[ci2])
					if cells.size() >= 10:
						break
				if cells.size() >= 10:
					break
			_burst(cells, cis)
			for ci2 in cells:
				board &= ~(1 << ci2)
				colors[ci2] = -1
			clear_anims.append({"cells": cells, "cis": cis, "t": 0.06, "dur": 0.32})
			combo = 3
			_show_callout(4)
			score_pulse = 1.0
			shake = 2.5
		if args.has("--over"):
			_game_over()
		elif args.has("--over2"):
			lives = 0
			_game_over()
		if args.has("--settings"):
			screen = Screen.SETTINGS
			settings_return = Screen.GAME
			enter_t = 1.0
	elif args.has("--settings"):
		screen = Screen.SETTINGS
		settings_return = Screen.MENU
	if shot_level >= 0:
		if args.has("--zerolives"):
			lives = 0
		if args.has("--levelwin"):
			_level_win()
		if args.has("--levelbossintro"):
			_start_boss_intro()
		if args.has("--levelbossactive"):
			level_boss_active = true
			level_boss_intro_active = false
			level_boss_intro_t = 0.0
			level_boss_flyers.clear()
		if args.has("--levelbossthrow"):
			_boss_throw_blocks(level_boss_throw)
		if args.has("--levelbossdamage"):
			_level_damage_boss(2, 0xFF)
		if args.has("--unbelievable"):
			_show_callout(8, true)
		if args.has("--levelcannonfire"):
			_level_cannon_fail()
		if args.has("--levellose"):
			_level_fail("cannon" if level_type == "cannon" else "no_moves")
	if args.has("--report"):
		_debug_report_shot()
	if args.has("--reportpicture"):
		_debug_picture_report_shot()

func _auto_shot() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var delay := 1.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot-delay="):
			delay = float(a.substr(13))
	await get_tree().create_timer(delay).timeout
	var path := "res://shot.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			path = a.substr(7)
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT_SAVED ", path)
	get_tree().quit()

extends Node2D
## Glow Blocks — a fair, ad-free block puzzle.

const DealerClass := preload("res://scripts/dealer.gd")

const W := 720
const H := 1280
const N := 8
const BOARD_CELL := 70.0
const BOARD_ORIGIN := Vector2(80, 222)
const TRAY_CELL := 42.0
const TRAY_Y := 1000.0
const SLOT_X: Array[float] = [120.0, 360.0, 600.0]
const CFG_PATH := "user://glowblocks.cfg"
const OVERLAY_BTN := Rect2(160, 650, 400, 96)
const MUTE_RECT := Rect2(520, 16, 180, 44)

const C_BG := Color(0.055, 0.06, 0.15)
const C_PANEL := Color(0.085, 0.10, 0.22, 0.92)
const C_EMPTY := Color(0.13, 0.16, 0.31, 0.95)
const C_TEXT := Color(0.94, 0.96, 1.0)
const C_ACCENT := Color(1.0, 0.84, 0.42)
const C_GOOD := Color(0.55, 1.0, 0.78)

var dealer: DealerClass
var board: int = 0
var colors: Array = []
var hand: Array = []
var hand_used: Array = [false, false, false]
var score: int = 0
var best: int = 0
var combo: int = 0
var combo_timer: float = 0.0
var revive_used: bool = false
var game_over: bool = false
var drag_index: int = -1
var drag_pick: Vector2 = Vector2.ZERO
var mouse_pos: Vector2 = Vector2.ZERO
var particles: Array = []
var floaties: Array = []
var sound_on: bool = true
var time: float = 0.0
var sfx_players: Dictionary = {}
var music_player: AudioStreamPlayer
var _sb_cache: Dictionary = {}
var _empty_sb: StyleBoxFlat
var _panel_sb: StyleBoxFlat
var _slot_sb: StyleBoxFlat
var _hl_sb: StyleBoxFlat
var _shade_sb: StyleBoxFlat
var _shot_mode: bool = false

func _ready() -> void:
	_build_styles()
	_load_progress()
	_setup_audio()
	if OS.get_cmdline_user_args().has("--selftest"):
		_run_selftest()
		return
	_shot_mode = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot_mode = true
	_start_run()
	if OS.get_cmdline_user_args().has("--demo"):
		_demo_board()
	if _shot_mode:
		call_deferred("_auto_shot")

# ---------------------------------------------------------------- setup

func _build_styles() -> void:
	_empty_sb = StyleBoxFlat.new()
	_empty_sb.bg_color = C_EMPTY
	_empty_sb.set_corner_radius_all(10)
	_empty_sb.border_color = Color(1, 1, 1, 0.06)
	_empty_sb.set_border_width_all(2)

	_panel_sb = StyleBoxFlat.new()
	_panel_sb.bg_color = C_PANEL
	_panel_sb.set_corner_radius_all(28)
	_panel_sb.border_color = Color(1, 1, 1, 0.08)
	_panel_sb.set_border_width_all(2)

	_slot_sb = StyleBoxFlat.new()
	_slot_sb.bg_color = Color(1, 1, 1, 0.035)
	_slot_sb.set_corner_radius_all(24)
	_slot_sb.border_color = Color(1, 1, 1, 0.05)
	_slot_sb.set_border_width_all(2)

	_hl_sb = StyleBoxFlat.new()
	_hl_sb.bg_color = Color(1, 1, 1, 0.20)
	_hl_sb.set_corner_radius_all(8)

	_shade_sb = StyleBoxFlat.new()
	_shade_sb.bg_color = Color(0, 0, 0, 0.18)
	_shade_sb.set_corner_radius_all(8)

func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) == OK:
		best = int(cfg.get_value("game", "best", 0))
		sound_on = bool(cfg.get_value("game", "sound", true))

func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "best", best)
	cfg.set_value("game", "sound", sound_on)
	cfg.save(CFG_PATH)

func _setup_audio() -> void:
	for n in ["pick", "place", "clear", "combo", "gameover", "revive"]:
		var path := "res://assets/sounds/%s.wav" % n
		if ResourceLoader.exists(path):
			var p := AudioStreamPlayer.new()
			p.stream = load(path)
			add_child(p)
			sfx_players[n] = p
	var mpath := "res://assets/sounds/music.wav"
	if ResourceLoader.exists(mpath):
		var st = load(mpath)
		if st is AudioStreamWAV:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_begin = 0
			st.loop_end = int(st.get_length() * st.mix_rate)
		music_player = AudioStreamPlayer.new()
		music_player.stream = st
		music_player.volume_db = -22.0
		add_child(music_player)
		if sound_on:
			music_player.play()

func _sfx(name: String) -> void:
	if not sound_on:
		return
	if sfx_players.has(name):
		sfx_players[name].play()

# ---------------------------------------------------------------- run state

func _start_run() -> void:
	board = 0
	colors = []
	colors.resize(64)
	colors.fill(Color(0, 0, 0, 0))
	score = 0
	combo = 0
	combo_timer = 0.0
	revive_used = false
	game_over = false
	drag_index = -1
	particles.clear()
	floaties.clear()
	dealer = DealerClass.new(int(Time.get_ticks_usec()) & 0x7FFFFFFF)
	hand = dealer.generate_wave(board)
	hand_used = [false, false, false]

func _demo_board() -> void:
	score = 1280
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
				var ci := y * 8 + x
				board |= 1 << ci
				colors[ci] = DealerClass.PALETTE[(x + y * 2) % DealerClass.PALETTE.size()]
	hand = dealer.generate_wave(board)
	hand_used = [false, false, false]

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
	for i in 3:
		if not hand_used[i] and dealer.can_place(hand[i], board):
			return true
	return false

func _place_piece(idx: int, anchor: Vector2i) -> void:
	var piece: Dictionary = hand[idx]
	var mask := _placement_mask(piece, anchor)
	for c in piece.cells:
		colors[(anchor.y + c.y) * 8 + anchor.x + c.x] = piece.col
	board |= mask
	hand_used[idx] = true
	score += int(piece.count)
	_sfx("place")
	var full := _full_lines(board)
	if full != 0:
		var cleared: Array = []
		for i in 64:
			if full & (1 << i):
				cleared.append(i)
		var lines := _count_lines(full)
		_burst(cleared)
		board &= ~full
		for i in cleared:
			colors[i] = Color(0, 0, 0, 0)
		combo += 1
		var gained := lines * 10 * combo
		score += gained
		combo_timer = 1.1
		_add_floaty(Vector2(360, 570), "+%d" % gained, C_ACCENT)
		_sfx("clear")
		if combo >= 2:
			_sfx("combo")
	else:
		combo = 0
	if hand_used[0] and hand_used[1] and hand_used[2]:
		hand = dealer.generate_wave(board)
		hand_used = [false, false, false]
		if not _any_piece_fits():
			_game_over()
	elif not _any_piece_fits():
		_game_over()

func _count_lines(full: int) -> int:
	var n := 0
	for y in 8:
		if full & (0xFF << (y * 8)):
			n += 1
	for x in 8:
		if full & (DealerClass.COL0 << x):
			n += 1
	return n

func _game_over() -> void:
	if game_over:
		return
	game_over = true
	drag_index = -1
	combo = 0
	if score > best:
		best = score
		_save_progress()
	_sfx("gameover")

func _use_revive() -> void:
	if revive_used:
		return
	revive_used = true
	game_over = false
	for y in range(6, 8):
		for x in 8:
			var ci: int = y * 8 + x
			if board & (1 << ci):
				board &= ~(1 << ci)
				colors[ci] = Color(0, 0, 0, 0)
	combo = 0
	combo_timer = 0.0
	hand = dealer.generate_wave(board)
	hand_used = [false, false, false]
	drag_index = -1
	_sfx("revive")
	_add_floaty(Vector2(360, 620), "SECOND WIND!", C_GOOD)
	if not _any_piece_fits():
		_game_over()

func _restart() -> void:
	_start_run()

# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse_pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_pos = event.position
		if event.pressed:
			_on_press(mouse_pos)
		else:
			_on_release(mouse_pos)
		queue_redraw()

func _on_press(pos: Vector2) -> void:
	if MUTE_RECT.has_point(pos):
		_toggle_sound()
		return
	if game_over:
		if OVERLAY_BTN.has_point(pos):
			if revive_used:
				_restart()
			else:
				_use_revive()
		return
	for i in 3:
		if hand_used[i] or i >= hand.size():
			continue
		var p: Dictionary = hand[i]
		var center := Vector2(SLOT_X[i], TRAY_Y)
		var rect := Rect2(center - Vector2(p.w, p.h) * TRAY_CELL * 0.5, Vector2(p.w, p.h) * TRAY_CELL).grow(16)
		if rect.has_point(pos):
			drag_index = i
			drag_pick = pos - center
			_sfx("pick")
			break

func _on_release(pos: Vector2) -> void:
	if drag_index < 0:
		return
	var idx := drag_index
	drag_index = -1
	var p: Dictionary = hand[idx]
	var center := pos - drag_pick
	var anchor := _drag_anchor(p, center)
	if _can_place(p, anchor):
		_place_piece(idx, anchor)

func _drag_anchor(piece: Dictionary, center: Vector2) -> Vector2i:
	var top_left := center - Vector2(piece.w, piece.h) * BOARD_CELL * 0.5
	var rel := (top_left - BOARD_ORIGIN) / BOARD_CELL
	return Vector2i(roundi(rel.x), roundi(rel.y))

func _toggle_sound() -> void:
	sound_on = not sound_on
	if music_player:
		if sound_on:
			music_player.play()
		else:
			music_player.stop()
	_save_progress()

# ---------------------------------------------------------------- fx

func _add_floaty(pos: Vector2, text: String, col: Color) -> void:
	floaties.append({"p": pos, "text": text, "c": col, "life": 1.2, "max": 1.2})

func _burst(cells: Array) -> void:
	for ci in cells:
		var col: Color = colors[ci]
		if col.a < 0.05:
			col = Color(1, 1, 1)
		var center := BOARD_ORIGIN + Vector2(float(ci % 8) + 0.5, float(ci / 8) + 0.5) * BOARD_CELL
		for k in 5:
			var ang := randf() * TAU
			var spd := randf_range(80.0, 420.0)
			particles.append({
				"p": center + Vector2(randf_range(-18, 18), randf_range(-18, 18)),
				"v": Vector2(cos(ang), sin(ang)) * spd + Vector2(0, -110),
				"c": col.lightened(randf_range(0.0, 0.4)),
				"life": randf_range(0.45, 0.9),
				"max": 0.9,
				"size": randf_range(3.0, 9.0),
			})

func _process(delta: float) -> void:
	time += delta
	if combo_timer > 0.0:
		combo_timer -= delta
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p.life -= delta
		if p.life <= 0.0:
			particles.remove_at(i)
			continue
		p.v.y += 1250.0 * delta
		p.p += p.v * delta
	for i in range(floaties.size() - 1, -1, -1):
		var f: Dictionary = floaties[i]
		f.life -= delta
		if f.life <= 0.0:
			floaties.remove_at(i)
			continue
		f.p.y -= 45.0 * delta
	queue_redraw()

# ---------------------------------------------------------------- drawing

func _sb(col: Color, alpha: float) -> StyleBoxFlat:
	var key := "%s|%.2f" % [col.to_html(), alpha]
	if _sb_cache.has(key):
		return _sb_cache[key]
	var s := StyleBoxFlat.new()
	s.bg_color = Color(col.r, col.g, col.b, col.a * alpha)
	s.set_corner_radius_all(12)
	_sb_cache[key] = s
	return s

func _draw_block(rect: Rect2, col: Color, alpha: float = 1.0, glow: bool = true) -> void:
	if glow and alpha > 0.5:
		draw_style_box(_sb(col, 0.10 + 0.03 * sin(time * 2.2 + rect.position.x * 0.02)), rect.grow(7))
	draw_style_box(_sb(col, alpha), rect.grow(-2))
	draw_style_box(_hl_sb, Rect2(rect.position + Vector2(7, 6), Vector2(rect.size.x - 14, rect.size.y * 0.26)))
	draw_style_box(_shade_sb, Rect2(rect.position + Vector2(7, rect.size.y - 15), Vector2(rect.size.x - 14, 8)))

func _draw_piece(piece: Dictionary, center: Vector2, cell: float, alpha: float = 1.0, glow: bool = true) -> void:
	var origin := center - Vector2(piece.w, piece.h) * cell * 0.5
	for c in piece.cells:
		var r := Rect2(origin + Vector2(c.x * cell, c.y * cell), Vector2(cell, cell))
		_draw_block(r, piece.col, alpha, glow)

func _text_centered(baseline: float, text: String, size: int, col: Color, outline: int = 0) -> void:
	var font: Font = ThemeDB.fallback_font
	if outline > 0:
		draw_string_outline(font, Vector2(0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, W, size, outline, Color(0.03, 0.03, 0.12, 0.85))
	draw_string(font, Vector2(0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, W, size, col)

func _text_left(baseline: float, x: float, text: String, size: int, col: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _text_right(baseline: float, right_x: float, text: String, size: int, col: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(right_x - 400, baseline), text, HORIZONTAL_ALIGNMENT_RIGHT, 400, size, col)

func _draw() -> void:
	# background
	draw_rect(Rect2(0, 0, W, H), C_BG)
	draw_circle(Vector2(110, 120), 300, Color(0.25, 0.35, 0.95, 0.10))
	draw_circle(Vector2(640, 420), 280, Color(0.95, 0.30, 0.70, 0.07))
	draw_circle(Vector2(360, 1240), 430, Color(0.30, 0.90, 0.80, 0.06))

	# header
	_text_left(48, 24, "FREE LIFE: %d" % (0 if revive_used else 1), 18, C_ACCENT)
	_text_right(48, 696, "SOUND: %s" % ("ON" if sound_on else "OFF"), 18, Color(0.75, 0.8, 0.95, 0.8))
	_text_centered(99, "GLOW BLOCKS", 40, C_TEXT, 8)
	_text_right(99, 696, "BEST %d" % best, 18, Color(0.75, 0.8, 0.95, 0.75))
	_text_centered(134, "SCORE", 16, Color(0.75, 0.8, 0.95, 0.55))
	_text_centered(196, str(score), 62, C_TEXT, 8)

	# board
	draw_style_box(_panel_sb, Rect2(BOARD_ORIGIN - Vector2(18, 18), Vector2(560, 560) + Vector2(36, 36)))
	for y in 8:
		for x in 8:
			var idx := y * 8 + x
			var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * BOARD_CELL, Vector2(BOARD_CELL, BOARD_CELL)).grow(-3)
			if board & (1 << idx):
				_draw_block(r, colors[idx])
			else:
				draw_style_box(_empty_sb, r)

	# combo
	if combo >= 2 and combo_timer > 0.0:
		_text_centered(816, "COMBO x%d" % combo, 28, C_ACCENT, 6)

	# tray
	draw_style_box(_panel_sb, Rect2(28, 824, 664, 340))
	_text_centered(860, "DRAG A PIECE ONTO THE BOARD", 16, Color(0.75, 0.8, 0.95, 0.45))
	for i in 3:
		draw_style_box(_slot_sb, Rect2(Vector2(SLOT_X[i], TRAY_Y) - Vector2(100, 100), Vector2(200, 200)))
	for i in 3:
		if hand_used[i] or i >= hand.size():
			continue
		if drag_index == i:
			continue
		_draw_piece(hand[i], Vector2(SLOT_X[i], TRAY_Y), TRAY_CELL)

	# dragging piece + ghost preview
	if drag_index >= 0 and drag_index < hand.size():
		var p: Dictionary = hand[drag_index]
		var center := mouse_pos - drag_pick
		var anchor := _drag_anchor(p, center)
		if _can_place(p, anchor):
			var new_board := board | _placement_mask(p, anchor)
			var full := _full_lines(new_board)
			if full != 0:
				for y in 8:
					if full & (0xFF << (y * 8)):
						draw_rect(Rect2(BOARD_ORIGIN + Vector2(0, y * BOARD_CELL), Vector2(560, BOARD_CELL)), Color(1, 1, 1, 0.14))
				for x in 8:
					if full & (DealerClass.COL0 << x):
						draw_rect(Rect2(BOARD_ORIGIN + Vector2(x * BOARD_CELL, 0), Vector2(BOARD_CELL, 560)), Color(1, 1, 1, 0.14))
			for c in p.cells:
				var r := Rect2(BOARD_ORIGIN + Vector2(anchor.x + c.x, anchor.y + c.y) * BOARD_CELL, Vector2(BOARD_CELL, BOARD_CELL)).grow(-3)
				draw_style_box(_sb(p.col, 0.32), r)
		_draw_piece(p, center, BOARD_CELL, 0.97)

	# particles
	for part in particles:
		var a := clampf(part.life / part.max, 0.0, 1.0)
		draw_circle(part.p, part.size * (0.4 + 0.6 * a), Color(part.c.r, part.c.g, part.c.b, a))

	# floaties
	for f in floaties:
		var a := clampf(f.life / f.max * 1.4, 0.0, 1.0)
		draw_string_outline(ThemeDB.fallback_font, Vector2(0, f.p.y), f.text, HORIZONTAL_ALIGNMENT_CENTER, W, 34, 6, Color(0.03, 0.03, 0.12, a * 0.8))
		draw_string(ThemeDB.fallback_font, Vector2(0, f.p.y), f.text, HORIZONTAL_ALIGNMENT_CENTER, W, 34, Color(f.c.r, f.c.g, f.c.b, a))

	# footer
	_text_centered(1220, "Fair dealer: every wave has a solution. No ads, ever.", 16, Color(0.75, 0.8, 0.95, 0.4))

	if game_over:
		_draw_overlay()

func _draw_overlay() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.58))
	draw_style_box(_panel_sb, Rect2(70, 336, 580, 600))
	if not revive_used:
		_text_centered(432, "NO MOVES LEFT", 38, C_TEXT, 8)
		_text_centered(486, "Your free life is ready", 22, C_GOOD)
		_text_centered(560, "SCORE  %d" % score, 30, C_TEXT)
		_text_centered(602, "BEST  %d" % best, 20, Color(0.75, 0.8, 0.95, 0.7))
		_draw_button("USE FREE LIFE", Color(0.98, 0.38, 0.66))
		_text_centered(808, "One free revive per run. No ads, no tricks.", 16, Color(0.75, 0.8, 0.95, 0.5))
	else:
		_text_centered(432, "GAME OVER", 40, C_TEXT, 8)
		_text_centered(486, "No moves left. Good run!", 22, Color(0.75, 0.8, 0.95, 0.75))
		_text_centered(560, "SCORE  %d" % score, 34, C_TEXT)
		_text_centered(608, "BEST  %d" % best, 22, C_ACCENT)
		_draw_button("PLAY AGAIN", Color(0.25, 0.85, 0.98))
		_text_centered(808, "Fair dealer. No ads. One free life per run.", 16, Color(0.75, 0.8, 0.95, 0.5))

func _draw_button(label: String, col: Color) -> void:
	var hovered := OVERLAY_BTN.has_point(mouse_pos)
	var sb := StyleBoxFlat.new()
	var c := col
	if hovered:
		c = col.lightened(0.18)
	sb.bg_color = c
	sb.set_corner_radius_all(26)
	draw_style_box(sb, OVERLAY_BTN)
	draw_string(ThemeDB.fallback_font, Vector2(OVERLAY_BTN.position.x, OVERLAY_BTN.position.y + 60), label, HORIZONTAL_ALIGNMENT_CENTER, OVERLAY_BTN.size.x, 26, Color(0.05, 0.06, 0.15))

# ---------------------------------------------------------------- self test / shots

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
	print("SELFTEST waves=%d fails=%d shapes=%d" % [waves, fails, d.shapes.size()])
	get_tree().quit(1 if fails > 0 else 0)

func _auto_shot() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.7).timeout
	var path := "res://shot.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			path = a.substr(7)
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT_SAVED ", path)
	get_tree().quit()

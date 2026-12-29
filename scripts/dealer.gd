class_name Dealer
extends RefCounted

const N := 8
const COL0 := 0x0101010101010101

const COLOR_VARIANTS := 6
# Combo-friendly dealer for the free game. Tune these chances to change how
# often 2/3/4-line moves appear without touching shape weights.
const COMBO_CANDIDATES := 4
const COMBO_CHANCE_2 := 0.15
const COMBO_CHANCE_3 := 0.15
const COMBO_CHANCE_4 := 1.0
const COMBO_SETUP_WEIGHT := 0.05
# Very easy early game, then a soft ramp back to the original dealer.
const EASY_SETUP_WEIGHT := 0.25
const EASE_AT_1500 := 0.7
const SCORE_EASY_END := 1000
const SCORE_SOFT_END := 1500
const SCORE_COMBO_END := 2000
const SCORE_OLD_END := 3000

var rng := RandomNumberGenerator.new()
var shapes: Array = []
var _total_weight := 0.0
var _pop8_table: PackedInt32Array = PackedInt32Array()

func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	_build_shapes()
	_build_pop8()

func _build_shapes() -> void:
	var bases := [
		[Vector2i(0, 0)],
		[Vector2i(0, 0), Vector2i(1, 0)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 2)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2)],
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2)],
	]
	var seen := {}
	for base in bases:
		for variant in _variants(base):
			var key := _cells_key(variant)
			if seen.has(key):
				continue
			seen[key] = true
			var piece := _make_shape(variant)
			shapes.append(piece)
			_total_weight += piece.weight

func _variants(cells: Array) -> Array:
	var out: Array = []
	for mirror in [false, true]:
		var c: Array = cells.duplicate()
		if mirror:
			for i in c.size():
				c[i] = Vector2i(-c[i].x, c[i].y)
		for r in 4:
			c = _normalize(c)
			out.append(c)
			c = _rotate(c)
	return out

func _normalize(cells: Array) -> Array:
	var min_x := 999
	var min_y := 999
	for c in cells:
		min_x = mini(min_x, c.x)
		min_y = mini(min_y, c.y)
	var out: Array = []
	for c in cells:
		out.append(Vector2i(c.x - min_x, c.y - min_y))
	out.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	return out

func _rotate(cells: Array) -> Array:
	var h := 0
	for c in cells:
		h = maxi(h, c.y + 1)
	var out: Array = []
	for c in cells:
		out.append(Vector2i(h - 1 - c.y, c.x))
	return _normalize(out)

func _cells_key(cells: Array) -> String:
	var parts: PackedStringArray = []
	for c in cells:
		parts.append("%d,%d" % [c.x, c.y])
	return ";".join(parts)

func _make_shape(cells: Array) -> Dictionary:
	var w := 0
	var h := 0
	var rel := 0
	for c in cells:
		w = maxi(w, c.x + 1)
		h = maxi(h, c.y + 1)
		rel |= 1 << (c.y * 8 + c.x)
	var count := cells.size()
	var weight := 1.0
	if count == 5:
		weight = 0.55
	elif count == 6:
		weight = 0.35
	elif count == 9:
		weight = 0.12
	return {
		"cells": cells,
		"w": w,
		"h": h,
		"rel": rel,
		"ci": shapes.size() % COLOR_VARIANTS,
		"count": count,
		"weight": weight,
	}

func _build_pop8() -> void:
	_pop8_table.resize(256)
	for i in 256:
		var v := i
		var n := 0
		while v > 0:
			n += v & 1
			v >>= 1
		_pop8_table[i] = n

func _random_piece() -> Dictionary:
	var roll := rng.randf() * _total_weight
	for p in shapes:
		roll -= p.weight
		if roll <= 0.0:
			return p
	return shapes[shapes.size() - 1]

func placements(piece: Dictionary, board: int) -> Array:
	var out: Array = []
	var w: int = piece.w
	var h: int = piece.h
	var rel: int = piece.rel
	for y in range(0, N - h + 1):
		for x in range(0, N - w + 1):
			var m: int = rel << (y * 8 + x)
			if (board & m) == 0:
				out.append(m)
	return out

func can_place(piece: Dictionary, board: int) -> bool:
	return not placements(piece, board).is_empty()

static func clear_lines(mask: int) -> int:
	var full := 0
	for y in 8:
		var row: int = 0xFF << (y * 8)
		if (mask & row) == row:
			full |= row
	for x in 8:
		var col: int = COL0 << x
		if (mask & col) == col:
			full |= col
	return mask & ~full

static func full_lines_mask(mask: int) -> int:
	var full := 0
	for y in 8:
		var row: int = 0xFF << (y * 8)
		if (mask & row) == row:
			full |= row
	for x in 8:
		var col: int = COL0 << x
		if (mask & col) == col:
			full |= col
	return full

static func count_lines_mask(full: int) -> int:
	var n := 0
	for y in 8:
		var row: int = 0xFF << (y * 8)
		if (full & row) == row:
			n += 1
	for x in 8:
		var col: int = COL0 << x
		if (full & col) == col:
			n += 1
	return n

static func _combo_bonus(lines: int) -> float:
	if lines == 2:
		return 8.0
	if lines == 3:
		return 20.0
	if lines >= 4:
		return 40.0 + 20.0 * float(lines - 4)
	return 0.0

func generate_wave(board: int) -> Array:
	for attempt in 160:
		var hand: Array = []
		var temp := board
		var ok := true
		for k in 3:
			var p := _random_piece()
			var ps := placements(p, temp)
			if ps.is_empty():
				ok = false
				break
			temp = clear_lines(temp | ps[rng.randi_range(0, ps.size() - 1)])
			hand.append(p)
		if ok:
			return hand
	var safe: Array = []
	for attempt in 400:
		var p := _random_piece()
		if not placements(p, board).is_empty():
			safe.append(p)
			break
	if safe.is_empty():
		for p in shapes:
			if p.count == 1:
				safe.append(p)
				break
	while safe.size() < 3:
		safe.append(_random_piece())
	return safe

func generate_wave_no_clear(board: int) -> Array:
	for attempt in 300:
		var hand: Array = []
		var temp := board
		var ok := true
		for k in 3:
			var p := _random_piece()
			var ps := placements(p, temp)
			if ps.is_empty():
				ok = false
				break
			temp |= ps[rng.randi_range(0, ps.size() - 1)]
			hand.append(p)
		if ok:
			return hand
	var safe: Array = []
	for p in shapes:
		if not placements(p, board).is_empty():
			safe.append(p)
			break
	if safe.is_empty():
		for p in shapes:
			if p.count == 1:
				safe.append(p)
				break
	while safe.size() < 3:
		safe.append(_random_piece())
	return safe

func generate_wave_combo(board: int, ease: float = 0.0) -> Array:
	# Option 1: if a multi-line move is available, sometimes include its piece
	# in the hand (more often for a 4-line move, which is much rarer).
	var e := clampf(ease, 0.0, 1.0)
	var chance2 := lerpf(COMBO_CHANCE_2, 1.0, e)
	var chance3 := lerpf(COMBO_CHANCE_3, 1.0, e)
	var chance4 := lerpf(COMBO_CHANCE_4, 1.0, e)
	var setup_weight := lerpf(COMBO_SETUP_WEIGHT, EASY_SETUP_WEIGHT, e)
	var combo := _best_combo_choices(board)
	var combo_lines := int(combo.get("lines", 0))
	if combo_lines >= 2:
		var chance := chance2
		if combo_lines == 3:
			chance = chance3
		elif combo_lines >= 4:
			chance = chance4
		if rng.randf() < chance:
			var choices: Array = combo.get("choices", [])
			if not choices.is_empty():
				var entry: Dictionary = choices[rng.randi_range(0, choices.size() - 1)]
				if e > 0.0 and rng.randf() < e:
					var fit_hand := _fit_hand(board)
					if not fit_hand.is_empty():
						var combo_fit := _build_combo_fit_hand(board, combo, fit_hand, entry)
						if not combo_fit.is_empty():
							return combo_fit
				var hand := _construct_combo_hand(entry, e)
				if not hand.is_empty():
					return hand
	if e > 0.0 and rng.randf() < e:
		var smart_hand := _smart_combo_hand(board, e)
		if not smart_hand.is_empty():
			return smart_hand
		var fit_hand := _fit_hand(board)
		if not fit_hand.is_empty():
			return fit_hand
	# Options 1 + 3: generate several honest candidate hands whose witness
	# placements keep near-full lines alive, then pick the best combo hand.
	var hands: Array = []
	var weights: Array = []
	var total_weight := 0.0
	for k in COMBO_CANDIDATES:
		var candidate := _generate_wave_guided(board, setup_weight)
		hands.append(candidate)
		var weight := 1.0 + _combo_bonus(_best_hand_lines(board, candidate))
		weights.append(weight)
		total_weight += weight
	var roll := rng.randf() * total_weight
	for i in hands.size():
		roll -= float(weights[i])
		if roll <= 0.0:
			return hands[i]
	return hands[hands.size() - 1]

func generate_wave_adaptive(board: int, score: int) -> Array:
	# 0-1000: very easy combo dealer; 1000-1500: ease fades slightly;
	# 1500-2000: fade to the normal combo dealer; 2000-3000: mix in the
	# original dealer; after 3000 always use the original dealer.
	var ease := 0.0
	var old_share := 0.0
	if score <= SCORE_EASY_END:
		ease = 1.0
	elif score <= SCORE_SOFT_END:
		ease = lerpf(1.0, EASE_AT_1500, float(score - SCORE_EASY_END) / float(SCORE_SOFT_END - SCORE_EASY_END))
	elif score <= SCORE_COMBO_END:
		ease = lerpf(EASE_AT_1500, 0.0, float(score - SCORE_SOFT_END) / float(SCORE_COMBO_END - SCORE_SOFT_END))
	elif score < SCORE_OLD_END:
		old_share = float(score - SCORE_COMBO_END) / float(SCORE_OLD_END - SCORE_COMBO_END)
	else:
		old_share = 1.0
	if old_share >= 1.0:
		return generate_wave(board)
	if old_share > 0.0 and rng.randf() < old_share:
		return generate_wave(board)
	return generate_wave_combo(board, ease)

func _best_combo_choices(board: int) -> Dictionary:
	var best_lines := 0
	var choices: Array = []
	for piece in shapes:
		for mask_value in placements(piece, board):
			var merged: int = board | int(mask_value)
			var full := full_lines_mask(merged)
			var lines := count_lines_mask(full)
			if lines < 2:
				continue
			if lines > best_lines:
				best_lines = lines
				choices.clear()
			if lines == best_lines:
				choices.append({"piece": piece, "after": merged & ~full})
	return {"lines": best_lines, "choices": choices}

func _construct_combo_hand(entry: Dictionary, fit_chance: float = 0.0) -> Array:
	var hand: Array = [entry.piece]
	if not _fill_hand(hand, int(entry.after), 2, fit_chance):
		return []
	return hand

func _build_combo_fit_hand(board: int, combo: Dictionary, fit_hand: Array, first_entry: Dictionary) -> Array:
	var choices: Array = combo.get("choices", [])
	var ordered: Array = [first_entry]
	for choice in choices:
		if choice != first_entry:
			ordered.append(choice)
	for entry in ordered:
		for i in fit_hand.size():
			for j in range(i + 1, fit_hand.size()):
				var hand: Array = [entry.piece, fit_hand[i], fit_hand[j]]
				if wave_solvable(board, hand):
					return hand
	return []

func _fill_hand(hand: Array, after: int, count: int, fit_chance: float = 0.0) -> bool:
	var temp := after
	for k in count:
		if fit_chance > 0.0 and rng.randf() < fit_chance:
			var fit := _best_fit_choice(temp)
			if not fit.is_empty():
				hand.append(fit.piece)
				temp = clear_lines(temp | int(fit.mask))
				continue
		var placed := false
		for attempt in 160:
			var q := _random_piece()
			var qs := placements(q, temp)
			if qs.is_empty():
				continue
			temp = clear_lines(temp | int(qs[rng.randi_range(0, qs.size() - 1)]))
			hand.append(q)
			placed = true
			break
		if not placed:
			return false
	return true

func _smart_combo_hand(board: int, fit_chance: float = 0.0) -> Array:
	var best_lines := 0
	var best_depth := 99
	var best_choices: Array = []
	var best_setup: Array = []
	for st1 in _setup_states(board, 3):
		var after1 := int(st1.after)
		var combo2 := _best_combo_choices(after1)
		var lines2 := int(combo2.get("lines", 0))
		if lines2 >= 2 and (lines2 > best_lines or (lines2 == best_lines and 1 < best_depth)):
			best_lines = lines2
			best_depth = 1
			best_choices = combo2.get("choices", [])
			best_setup = [st1.piece]
		for st2 in _setup_states(after1, 3):
			var combo3 := _best_combo_choices(int(st2.after))
			var lines3 := int(combo3.get("lines", 0))
			if lines3 >= 2 and (lines3 > best_lines or (lines3 == best_lines and 2 < best_depth)):
				best_lines = lines3
				best_depth = 2
				best_choices = combo3.get("choices", [])
				best_setup = [st1.piece, st2.piece]
	if best_choices.is_empty():
		return []
	var entry: Dictionary = best_choices[rng.randi_range(0, best_choices.size() - 1)]
	if best_depth == 1:
		var hand: Array = [best_setup[0], entry.piece]
		if not _fill_hand(hand, int(entry.after), 1, fit_chance):
			return []
		return hand
	return [best_setup[0], best_setup[1], entry.piece]

func _setup_states(board: int, limit: int) -> Array:
	var top: Array = []
	if limit <= 0:
		return top
	for piece in shapes:
		for mask_value in placements(piece, board):
			var merged: int = board | int(mask_value)
			if full_lines_mask(merged) != 0:
				continue
			var entry := {"piece": piece, "after": merged, "score": _setup_value(merged)}
			if top.size() < limit:
				top.append(entry)
				top.sort_custom(func(a, b): return float(a.score) > float(b.score))
			elif float(entry.score) > float(top[limit - 1].score):
				top[limit - 1] = entry
				top.sort_custom(func(a, b): return float(a.score) > float(b.score))
	return top

func _fit_hand(board: int) -> Array:
	var hand: Array = []
	var temp := board
	for k in 3:
		var choice := _best_fit_choice(temp)
		if choice.is_empty():
			return []
		hand.append(choice.piece)
		temp = clear_lines(temp | int(choice.mask))
	return hand

func _best_fit_choice(board: int) -> Dictionary:
	var touch := _cell_touch(board)
	var best := {}
	var best_score := -1.0
	for piece in shapes:
		var cells: Array = piece.cells
		var w: int = piece.w
		var h: int = piece.h
		var rel: int = piece.rel
		var rows := 0
		var cols := 0
		for c in cells:
			rows |= 1 << c.y
			cols |= 1 << c.x
		for y in range(0, N - h + 1):
			for x in range(0, N - w + 1):
				var mask: int = rel << (y * 8 + x)
				if (board & mask) != 0:
					continue
				var merged: int = board | mask
				var lines := 0
				for ry in 8:
					if rows & (1 << ry):
						var row: int = 0xFF << ((y + ry) * 8)
						if (merged & row) == row:
							lines += 1
				for cx in 8:
					if cols & (1 << cx):
						var col: int = COL0 << (x + cx)
						if (merged & col) == col:
							lines += 1
				var score := float(lines) * 100.0 + float(piece.count) * 0.001
				for c in cells:
					score += float(touch[(y + c.y) * 8 + x + c.x])
				if score > best_score:
					best_score = score
					best = {"piece": piece, "mask": mask}
	return best

func _cell_touch(board: int) -> PackedInt32Array:
	var touch := PackedInt32Array()
	touch.resize(64)
	for i in 64:
		var x := i & 7
		var y := i >> 3
		var count := 0
		if x == 0:
			count += 1
		if x == 7:
			count += 1
		if y == 0:
			count += 1
		if y == 7:
			count += 1
		if x > 0 and (board & (1 << (i - 1))) != 0:
			count += 1
		if x < 7 and (board & (1 << (i + 1))) != 0:
			count += 1
		if y > 0 and (board & (1 << (i - 8))) != 0:
			count += 1
		if y < 7 and (board & (1 << (i + 8))) != 0:
			count += 1
		touch[i] = count
	return touch

func _generate_wave_guided(board: int, setup_weight: float = COMBO_SETUP_WEIGHT) -> Array:
	for attempt in 160:
		var hand: Array = []
		var temp := board
		var ok := true
		for k in 3:
			var piece := _random_piece()
			var ps := placements(piece, temp)
			if ps.is_empty():
				ok = false
				break
			var chosen := _pick_guided_placement(temp, ps, setup_weight)
			temp = clear_lines(temp | chosen)
			hand.append(piece)
		if ok:
			return hand
	return generate_wave(board)

func _pick_guided_placement(board: int, ps: Array, setup_weight: float) -> int:
	var weights: Array = []
	var total := 0.0
	for mask_value in ps:
		var merged: int = board | int(mask_value)
		var full := full_lines_mask(merged)
		var lines := count_lines_mask(full)
		var after: int = merged & ~full
		var score := _combo_bonus(lines) + setup_weight * _setup_value(after)
		var weight := 1.0 + maxf(0.0, score)
		weights.append(weight)
		total += weight
	var roll := rng.randf() * total
	for i in ps.size():
		roll -= float(weights[i])
		if roll <= 0.0:
			return int(ps[i])
	return int(ps[ps.size() - 1])

func _best_hand_lines(board: int, hand: Array) -> int:
	var best := 0
	for piece in hand:
		for mask_value in placements(piece, board):
			var merged: int = board | int(mask_value)
			var lines := count_lines_mask(full_lines_mask(merged))
			if lines > best:
				best = lines
	return best

func _setup_value(mask: int) -> float:
	var one := 0
	var two := 0
	var row_holes: Array = [-1, -1, -1, -1, -1, -1, -1, -1]
	var col_holes: Array = [-1, -1, -1, -1, -1, -1, -1, -1]
	for y in 8:
		var row_bits: int = (mask >> (y * 8)) & 0xFF
		var holes := 8 - int(_pop8_table[row_bits])
		if holes == 1:
			one += 1
			var zero_bits: int = row_bits ^ 0xFF
			var hx := 0
			while (zero_bits & (1 << hx)) == 0:
				hx += 1
			row_holes[y] = hx
		elif holes == 2:
			two += 1
	for x in 8:
		var col_bits := 0
		for y in 8:
			if mask & (1 << (y * 8 + x)):
				col_bits |= 1 << y
		var holes := 8 - int(_pop8_table[col_bits])
		if holes == 1:
			one += 1
			var zero_bits: int = col_bits ^ 0xFF
			var hy := 0
			while (zero_bits & (1 << hy)) == 0:
				hy += 1
			col_holes[x] = hy
		elif holes == 2:
			two += 1
	var crossings := 0
	for y in 8:
		var hx := int(row_holes[y])
		if hx >= 0 and int(col_holes[hx]) == y:
			crossings += 1
	return float(one) * 8.0 + float(two) * 2.0 + float(crossings) * 30.0

func wave_solvable(board: int, hand: Array) -> bool:
	return _solve(board, hand, 0)

func _solve(board: int, hand: Array, used: int) -> bool:
	if used == 7:
		return true
	for i in 3:
		if used & (1 << i):
			continue
		var ps := placements(hand[i], board)
		for m in ps:
			var next_board := clear_lines(board | m)
			if _solve(next_board, hand, used | (1 << i)):
				return true
	return false

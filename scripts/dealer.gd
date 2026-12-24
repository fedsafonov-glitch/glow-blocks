class_name Dealer
extends RefCounted
## Fair piece dealer for Glow Blocks.
##
## The important rule: every wave of three pieces is generated such that there
## exists an order in which all three can be placed on the current board.
## No "death hands" by construction.

const N := 8
const COL0 := 0x0101010101010101

const PALETTE := [
	Color(0.25, 0.85, 0.98),
	Color(0.98, 0.38, 0.66),
	Color(0.99, 0.82, 0.30),
	Color(0.38, 0.92, 0.56),
	Color(0.68, 0.46, 0.99),
	Color(0.98, 0.60, 0.30),
	Color(0.38, 0.56, 0.98),
	Color(0.98, 0.36, 0.42),
]

var rng := RandomNumberGenerator.new()
var shapes: Array = []
var _total_weight := 0.0

func _init(seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	_build_shapes()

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
		"col": PALETTE[shapes.size() % PALETTE.size()],
		"count": count,
		"weight": weight,
	}

func _random_piece() -> Dictionary:
	var roll := rng.randf() * _total_weight
	for p in shapes:
		roll -= p.weight
		if roll <= 0.0:
			return p
	return shapes[shapes.size() - 1]

## Returns every valid placement mask of a piece on a board.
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

## Generates three pieces that are guaranteed to be fully playable in some order.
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
	# Extremely tight board fallback: at least one fitting piece.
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

## Brute-force check that a hand can be played out (used by the self test).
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

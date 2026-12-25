class_name CatchSim
extends RefCounted
## Giằng co sau khi lao trúng: giữ nút để kéo con vật về, thả ra khi nó vùng vẫy kẻo đứt dây.
## Không dính node nên test được.

enum Result { ONGOING, CAUGHT, SNAPPED, ESCAPED }

var progress := 0.3  # 1 là kéo về tới tay, 0 là sổng
var tension := 0.0  # 1 là đứt dây
var thrash := false  # đang vùng vẫy: kéo lúc này dây căng rất nhanh
var result: Result = Result.ONGOING
var power := 1.0
var line_lvl := 0

var _timer := 1.2
var _rng := RandomNumberGenerator.new()


func _init(p_power: float = 1.0, p_line_lvl: int = 0, p_seed: int = -1) -> void:
	power = p_power
	line_lvl = p_line_lvl
	if p_seed >= 0:
		_rng.seed = p_seed
	else:
		_rng.randomize()


func update(dt: float, holding: bool) -> void:
	if result != Result.ONGOING:
		return
	_timer -= dt
	if _timer <= 0.0:
		thrash = not thrash
		_timer = _rng.randf_range(0.6, 1.3) if thrash else _rng.randf_range(1.0, 2.4) / sqrt(power)
	if holding:
		var pull := 0.42 / (0.6 + 0.4 * power) * (1.0 + 0.15 * line_lvl)
		progress += pull * (0.5 if thrash else 1.0) * dt
		var gain := 0.30 + ((0.8 + 0.35 * power) if thrash else 0.0)
		tension += gain / (1.0 + 0.18 * line_lvl) * dt
	else:
		tension = maxf(0.0, tension - 0.7 * dt)
		progress -= (0.05 + 0.05 * power) * (1.6 if thrash else 0.5) * dt
	if tension >= 1.0:
		tension = 1.0
		result = Result.SNAPPED
	elif progress >= 1.0:
		progress = 1.0
		result = Result.CAUGHT
	elif progress <= 0.0:
		progress = 0.0
		result = Result.ESCAPED

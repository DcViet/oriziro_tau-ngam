class_name FightSim
extends RefCounted
## Giằng co với con vật hiếm: giữ nút thì thanh dài ra, thả thì ngắn lại. Giữ đầu thanh trong ô đích
## (ô này trôi qua lại) để kéo con vật về. Ra ngoài ô lâu thì dây căng dần và đứt.

enum Result { ONGOING, CAUGHT, SNAPPED }

var bar := 0.3  # đầu thanh, 0..1
var target := 0.5  # tâm ô đích
var width := 0.26  # bề rộng ô đích
var progress := 0.0  # 1 là bắt được
var strain := 0.0  # 1 là đứt dây
var result: Result = Result.ONGOING

var _t := 0.0
var _speed := 1.5
var _gain := 0.24
var _phase := 0.0
var _gun := 0


func _init(rarity: int = 1, gun_lvl: int = 0, p_seed: int = -1) -> void:
	var rng := RandomNumberGenerator.new()
	if p_seed >= 0:
		rng.seed = p_seed
	else:
		rng.randomize()
	_phase = rng.randf() * TAU
	_gun = gun_lvl
	if rarity >= 2:
		width = 0.19
		_speed = 2.3
		_gain = 0.17
	_move_target()


func _move_target() -> void:
	target = 0.5 + 0.30 * sin(_t * _speed + _phase) + 0.08 * sin(_t * _speed * 2.7 + _phase * 2.0)


func in_box() -> bool:
	return absf(bar - target) <= width / 2.0


func update(dt: float, holding: bool) -> void:
	if result != Result.ONGOING:
		return
	_t += dt
	_move_target()
	bar = clampf(bar + (0.9 if holding else -0.7) * dt, 0.0, 1.0)
	if in_box():
		progress += _gain * (1.0 + 0.12 * _gun) * dt
		strain = maxf(0.0, strain - 0.3 * dt)
	else:
		strain += 0.55 / (1.0 + 0.2 * _gun) * dt
	if strain >= 1.0:
		strain = 1.0
		result = Result.SNAPPED
	elif progress >= 1.0:
		progress = 1.0
		result = Result.CAUGHT

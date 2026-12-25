extends SceneTree
## Chạy: godot --headless --path godot --script res://tests/test_catch_sim.gd

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL: ", msg)


## policy: "smart" giữ khi con vật không vùng vẫy, "always" luôn giữ, "never" không giữ.
func _run(power: float, line_lvl: int, policy: String, p_seed: int) -> CatchSim.Result:
	var c := CatchSim.new(power, line_lvl, p_seed)
	for k in range(60 * 120):
		var hold := policy == "always" or (policy == "smart" and not c.thrash)
		c.update(1.0 / 60.0, hold)
		if c.result != CatchSim.Result.ONGOING:
			break
	return c.result


func _init() -> void:
	for sd in range(5):
		_check(_run(0.6, 0, "smart", sd) == CatchSim.Result.CAUGHT, "cá nhỏ: chơi đúng thì bắt được (seed %d)" % sd)
		_check(_run(2.6, 0, "always", sd) == CatchSim.Result.SNAPPED, "cá mập: giữ lì thì đứt dây (seed %d)" % sd)
		_check(_run(1.0, 0, "never", sd) == CatchSim.Result.ESCAPED, "không kéo thì sổng (seed %d)" % sd)
		_check(_run(2.6, 4, "smart", sd) == CatchSim.Result.CAUGHT, "cá mập rạn: dây cấp 4 chơi đúng thì bắt được (seed %d)" % sd)
	var weak := 0
	for sd in range(20):
		if _run(4.0, 0, "smart", sd) == CatchSim.Result.CAUGHT:
			weak += 1
	_check(weak <= 4, "cá mập trắng: dây cấp 0 gần như không bắt nổi (bắt được %d/20)" % weak)

	if _fails == 0:
		print("OK: tất cả test CatchSim qua")
	quit(1 if _fails > 0 else 0)

extends SceneTree
## Chạy: godot --headless --path godot --script res://tests/test_progress.gd

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL: ", msg)


func _init() -> void:
	Progress.path = "user://test_tau_ngam.json"
	DirAccess.remove_absolute(Progress.path)
	Progress.load_game()
	_check(Progress.scrap == 0 and Progress.level("o2") == 0, "bắt đầu từ 0")
	_check(not Progress.buy("o2"), "không đủ ốc vít thì không mua được")

	var s := DiveSim.new(Progress.o2_max())
	s.catch_fish("shark")
	s.catch_fish("ca_vang")
	s.max_depth_m = 100.0
	s.state = DiveSim.State.SURFACED
	Progress.bank(s)
	_check(Progress.fish == 2 and Progress.scrap == 6, "bank cộng cá và ốc vít")
	_check(Progress.best_depth == 100, "ghi sâu nhất")
	_check(int(Progress.species.get("shark", 0)) == 1, "ghi loài đã bắt")

	_check(Progress.buy("o2"), "mua bình O2 cấp 1 (giá 5)")
	_check(Progress.scrap == 1 and Progress.level("o2") == 1, "trừ ốc vít, tăng cấp")
	_check(is_equal_approx(Progress.o2_max(), 120.0), "O2 tối đa tăng 20")

	Progress.load_game()
	_check(Progress.level("o2") == 1 and Progress.scrap == 1, "lưu rồi nạp lại khớp")

	var d := DiveSim.new(Progress.o2_max())
	d.catch_fish("shark")
	d.catch_fish("shark")
	d.state = DiveSim.State.DEAD
	Progress.bank(d)
	_check(Progress.scrap == 1 + 5 and Progress.fish == 3, "chết chỉ giữ một nửa")

	for k in range(10):
		Progress.scrap = 999
		Progress.buy("gun")
	_check(Progress.level("gun") == Progress.MAX_LEVEL and Progress.cost("gun") == -1, "cấp tối đa")

	DirAccess.remove_absolute(Progress.path)
	if _fails == 0:
		print("OK: tất cả test Progress qua")
	quit(1 if _fails > 0 else 0)

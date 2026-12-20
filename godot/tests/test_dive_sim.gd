extends SceneTree
## Chạy: godot --headless --path godot --script res://tests/test_dive_sim.gd

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL: ", msg)


func _init() -> void:
	var s := DiveSim.new()
	s.update(1.0, 100.0)
	_check(s.o2 < DiveSim.O2_MAX, "O2 phải giảm khi lặn")
	_check(s.state == DiveSim.State.DIVING, "đang lặn")

	s.update(1.0, 0.5)
	_check(s.state == DiveSim.State.SURFACED, "lên mặt sau khi đã lặn sâu")
	_check(s.banked_fish() == s.fish, "lên mặt giữ hết cá")

	var a := DiveSim.new()
	a.update(0.1, 0.5)
	_check(a.state == DiveSim.State.DIVING, "ở mặt nước lúc mới bắt đầu thì chưa kết thúc")

	var d := DiveSim.new()
	d.catch_fish("ca_vang")
	d.catch_fish("shark")
	d.catch_fish("ca_nho")
	d.catch_fish("ca_nho")
	_check(d.fish == 4 and d.scrap == 6, "đếm cá và ốc vít")
	d.o2 = 0.0
	for k in range(100):
		d.update(0.2, 120.0)
	_check(d.state == DiveSim.State.DEAD, "hết O2 lâu thì chết")
	_check(d.banked_fish() == 2 and d.banked_scrap() == 3, "chết mất một nửa")

	var h := DiveSim.new()
	h.hit(30.0)
	_check(is_equal_approx(h.hp, 70.0), "trúng đòn mất máu")
	h.hit(100.0)
	_check(h.state == DiveSim.State.DEAD, "hết máu thì chết")

	if _fails == 0:
		print("OK: tất cả test DiveSim qua")
	quit(1 if _fails > 0 else 0)

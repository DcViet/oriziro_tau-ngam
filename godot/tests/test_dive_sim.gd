extends SceneTree
## Chạy: godot --headless --path godot --script res://tests/test_dive_sim.gd

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL: ", msg)


func _init() -> void:
	var site: Dictionary = Sites.LIST[0]
	var sp: Dictionary = site.species[0]

	var s := DiveSim.new(site)
	s.update(1.0, 100.0)
	_check(s.o2 < DiveSim.O2_MAX, "O2 phải giảm khi lặn")
	s.update(1.0, 9999.0)
	_check(is_equal_approx(s.depth_m, float(site.depth)), "độ sâu bị chặn ở đáy điểm lặn")
	s.update(1.0, 0.5)
	_check(s.state == DiveSim.State.SURFACED, "lên mặt sau khi đã lặn sâu")

	var a := DiveSim.new(site)
	a.update(0.1, 0.5)
	_check(a.state == DiveSim.State.DIVING, "ở mặt nước lúc mới bắt đầu thì chưa kết thúc")

	var lo := DiveSim.make_catch(sp, 0.0)
	var hi := DiveSim.make_catch(sp, 1.0)
	_check(lo.stars == 1 and hi.stars == 3, "sao theo cân nặng")
	_check(is_equal_approx(lo.kg, float(sp.kg[0])) and is_equal_approx(hi.kg, float(sp.kg[1])), "cân nặng trong khoảng của loài")
	_check(hi.value > lo.value and lo.value >= 1, "con nặng, nhiều sao thì đắt hơn")

	var d := DiveSim.new(site, 100.0, 4)
	for k in range(4):
		d.add_catch(sp, 0.5)
	_check(d.bag_full(), "túi đầy khi đủ sức chứa")
	_check(d.bag_value() == 4 * int(DiveSim.make_catch(sp, 0.5).value), "giá trị túi")
	d.o2 = 0.0
	for k in range(100):
		d.update(0.2, 50.0)
	_check(d.state == DiveSim.State.DEAD, "hết O2 lâu thì kiệt sức")
	_check(d.kept().size() == 2, "kiệt sức chỉ giữ nửa túi")

	var h := DiveSim.new(site)
	h.hit(30.0)
	_check(is_equal_approx(h.hp, 70.0), "trúng đòn mất máu")
	h.hit(100.0)
	_check(h.state == DiveSim.State.DEAD, "hết máu thì kiệt sức")

	for i in range(Sites.LIST.size()):
		if Sites.playable(i):
			for x in Sites.LIST[i].species:
				_check(float(x.min_m) < float(Sites.LIST[i].depth), "loài %s nằm trong độ sâu điểm lặn" % x.id)

	if _fails == 0:
		print("OK: tất cả test DiveSim qua")
	quit(1 if _fails > 0 else 0)

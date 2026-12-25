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
	_check(Progress.coins == 0 and Progress.level("o2") == 0, "bắt đầu từ 0")
	_check(Progress.site_open(0) and not Progress.site_open(1), "chỉ điểm lặn đầu mở sẵn")
	_check(not Progress.buy("o2") and not Progress.buy_site(1), "không đủ vàng thì không mua được")

	var site: Dictionary = Sites.LIST[0]
	var s := DiveSim.new(site)
	var c1 := s.add_catch(site.species[0], 0.2)
	var c2 := s.add_catch(site.species[0], 0.9)
	s.max_depth_m = 100.0
	s.state = DiveSim.State.SURFACED
	var res := Progress.bank(s)
	_check(res.coins == int(c1.value) + int(c2.value) and Progress.coins == res.coins, "bán cả túi lấy vàng")
	_check(res.count == 2 and Progress.best_depth == 100, "đếm số con, ghi sâu nhất")
	var e: Dictionary = Progress.collection[site.species[0].id]
	_check(int(e.n) == 2 and is_equal_approx(float(e.best), float(c2.kg)), "sưu tầm ghi số con và kỷ lục")
	_check(res.records.size() == 2, "hai lần phá kỷ lục liên tiếp")

	Progress.coins = 1000
	_check(Progress.buy("bag") and Progress.coins == 940 and Progress.bag_cap() == 8, "mua túi đựng")
	_check(Progress.buy_site(1) and Progress.coins == 540 and Progress.site_open(1), "mở Vanikoro")
	_check(not Progress.buy_site(1), "không mua lại điểm đã mở")
	_check(not Progress.buy_site(3), "điểm sắp có thì chưa mua được")

	Progress.current_site = 1
	Progress.save_game()
	Progress.load_game()
	_check(Progress.coins == 540 and Progress.level("bag") == 1 and Progress.site_open(1) and Progress.current_site == 1, "lưu rồi nạp lại khớp")
	_check(Progress.collection.has(site.species[0].id), "sưu tầm còn sau khi nạp lại")

	var d := DiveSim.new(site)
	d.add_catch(site.species[1], 0.5)
	d.add_catch(site.species[1], 0.5)
	d.state = DiveSim.State.DEAD
	var before := Progress.coins
	var res2 := Progress.bank(d)
	_check(res2.count == 1 and Progress.coins == before + int(d.bag[0].value), "kiệt sức chỉ bán được nửa túi")

	for k in range(10):
		Progress.coins = 9999
		Progress.buy("line")
	_check(Progress.level("line") == Progress.MAX_LEVEL and Progress.cost("line") == -1, "cấp tối đa")

	DirAccess.remove_absolute(Progress.path)
	if _fails == 0:
		print("OK: tất cả test Progress qua")
	quit(1 if _fails > 0 else 0)

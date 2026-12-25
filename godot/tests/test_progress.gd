extends SceneTree
## Chạy: godot --headless --path godot --script res://tests/test_progress.gd

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL: ", msg)


func _catch(id: String, roll: float) -> Dictionary:
	return Regions.make_catch(id, Regions.LIST[0].species[id], roll)


func _init() -> void:
	Progress.path = "user://test_tau_ngam.json"
	DirAccess.remove_absolute(Progress.path)
	Progress.load_game()
	_check(Progress.gold == 0 and Progress.hold.is_empty(), "bắt đầu từ 0")
	_check(Progress.region_open(0) and not Progress.region_open(1), "chỉ vùng đầu mở sẵn")
	_check(not Progress.buy("gun") and not Progress.buy_region(1), "không đủ vàng thì không mua được")

	var c1 := _catch("ca_he", 0.2)
	var c2 := _catch("ca_he", 0.9)
	_check(Progress.add_catch(c1), "con đầu tiên là kỷ lục")
	_check(Progress.add_catch(c2), "con nặng hơn phá kỷ lục")
	_check(not Progress.add_catch(_catch("ca_he", 0.1)), "con nhẹ hơn không phá kỷ lục")
	_check(int(Progress.book["ca_he"].n) == 3 and is_equal_approx(float(Progress.book["ca_he"].best), float(c2.kg)), "sổ ghi số con và kỷ lục")

	# Nhiệm vụ đầu: giao 3 cá hề.
	var q := Progress.current_quest()
	_check(q.id == "ca_he" and int(q.n) == 3, "nhiệm vụ đầu của vùng 1")
	Progress.add_catch(_catch("ca_buom", 0.5))
	_check(Progress.turn_in_quest(), "đủ hàng thì giao được")
	_check(Progress.gold == int(q.reward) and Progress.count_in_hold("ca_he") == 0 and Progress.hold.size() == 1, "giao xong: nhận thưởng, hàng rời khoang, con khác còn nguyên")
	_check(Progress.current_quest().id == "banh_rang", "sang nhiệm vụ kế")
	_check(not Progress.turn_in_quest(), "thiếu hàng thì không giao được")

	var before := Progress.gold
	var v := Progress.sell_all()
	_check(v > 0 and Progress.gold == before + v and Progress.hold.is_empty(), "bán hết khoang")

	Progress.gold = 3000
	_check(Progress.buy("hold") and Progress.gold == 2850 and Progress.hold_cap() == 12, "nâng khoang chứa")
	_check(Progress.buy_region(1) and Progress.gold == 850 and Progress.region_open(1), "mở Vanikoro")
	_check(not Progress.buy_region(1) and not Progress.buy_region(99), "không mua lại, không mua vùng không có")

	Progress.region = 1
	Progress.add_catch(_catch("ca_noc", 0.5))
	Progress.load_game()
	_check(Progress.gold == 850 and Progress.level("hold") == 1 and Progress.region == 1 and Progress.region_open(1), "lưu rồi nạp lại khớp")
	_check(Progress.hold.size() == 1 and Progress.hold[0].id == "ca_noc", "khoang chứa còn sau khi nạp lại")
	_check(Progress.book.has("ca_he") and int(Progress.quest_idx["0"]) == 1, "sổ và nhiệm vụ còn sau khi nạp lại")

	for k in range(Progress.hold_cap()):
		Progress.hold.append(_catch("ca_he", 0.5))
	_check(Progress.hold_full(), "khoang đầy")

	for k in range(10):
		Progress.gold = 99999
		Progress.buy("gun")
	_check(Progress.level("gun") == Progress.MAX_LEVEL and Progress.cost("gun") == -1, "cấp tối đa")

	DirAccess.remove_absolute(Progress.path)
	if _fails == 0:
		print("OK: tất cả test Progress qua")
	quit(1 if _fails > 0 else 0)

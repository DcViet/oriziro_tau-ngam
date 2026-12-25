extends SceneTree
## Chạy: godot --headless --path godot --script res://tests/test_rules.gd

var _fails := 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		_fails += 1
		printerr("FAIL: ", msg)


func _bite(bobs: int, rarity: int, tap_at: float) -> BiteSim.Result:
	var b := BiteSim.new(bobs, rarity)
	var time := 0.0
	while b.phase != BiteSim.Phase.DONE and time < 30.0:
		if time >= tap_at:
			b.tap()
		else:
			b.update(1.0 / 60.0)
		time += 1.0 / 60.0
	return b.result


## policy: "smart" giữ khi đầu thanh ở dưới tâm ô, "always" luôn giữ, "never" không giữ.
func _fight(rarity: int, gun: int, policy: String, p_seed: int) -> FightSim.Result:
	var f := FightSim.new(rarity, gun, p_seed)
	for k in range(60 * 120):
		f.update(1.0 / 60.0, policy == "always" or (policy == "smart" and f.bar < f.target))
		if f.result != FightSim.Result.ONGOING:
			break
	return f.result


func _init() -> void:
	# Canh phao: 3 lần nhấp nháy mất 1,65 giây, rồi được giật trong 1 giây.
	_check(_bite(3, 0, 0.5) == BiteSim.Result.SCARED, "giật lúc phao còn nhấp nháy thì con vật sợ")
	_check(_bite(3, 0, 2.0) == BiteSim.Result.HOOKED, "giật lúc phao chìm thì trúng")
	_check(_bite(3, 0, 99.0) == BiteSim.Result.MISSED, "không giật thì nó nhả ra")
	_check(_bite(0, 0, 0.3) == BiteSim.Result.HOOKED, "đồ vớt không nhấp nháy, giật là được")
	_check(_bite(3, 2, 2.45) == BiteSim.Result.MISSED, "con cực hiếm cho ít thời gian hơn (0,7 giây)")
	_check(_bite(3, 0, 2.45) == BiteSim.Result.HOOKED, "con thường cho 1 giây")

	# Giằng co.
	var epic0 := 0
	for sd in range(10):
		_check(_fight(1, 0, "smart", sd) == FightSim.Result.CAUGHT, "con hiếm: bám theo ô thì bắt được (seed %d)" % sd)
		_check(_fight(1, 0, "always", sd) == FightSim.Result.SNAPPED, "giữ lì thì đứt dây (seed %d)" % sd)
		_check(_fight(1, 0, "never", sd) == FightSim.Result.SNAPPED, "không kéo thì đứt dây (seed %d)" % sd)
		_check(_fight(2, 5, "smart", sd) == FightSim.Result.CAUGHT, "con cực hiếm: súng cấp 5 bám theo ô thì bắt được (seed %d)" % sd)
		if _fight(2, 0, "smart", sd) == FightSim.Result.CAUGHT:
			epic0 += 1
	print("con cực hiếm với súng cấp 0, bot bám hoàn hảo: bắt được %d/10" % epic0)

	# Dữ liệu vùng biển.
	for i in range(Regions.LIST.size()):
		var r: Dictionary = Regions.LIST[i]
		_check(r.zones.size() == Regions.ZONE_RECTS.size(), "vùng %s đủ khu" % r.name)
		for z in range(r.zones.size()):
			for id in r.zones[z].table:
				_check(r.species.has(id), "khu %s dùng loài có thật: %s" % [r.zones[z].name, id])
			for k in range(20):
				_check(r.species.has(Regions.roll_species(r, z, k / 20.0)), "roll ra loài có thật")
		for q in r.quests:
			_check(r.species.has(q.id), "nhiệm vụ của %s đòi loài có thật: %s" % [r.name, q.id])
		for isl in r.islands:
			_check(Vector2(isl[0], isl[1]).distance_to(Regions.PORT) > isl[2] + 200.0, "đảo không đè lên cảng")
			_check(Vector2(isl[0], isl[1]).distance_to(Regions.NPC) > isl[2] + 80.0, "đảo không đè lên thuyền nhờ việc")
	_check(Regions.zone_at(Regions.PORT) == 0, "cảng nằm ở khu đầu")
	var sp: Dictionary = Regions.LIST[0].species["ca_he"]
	var lo := Regions.make_catch("ca_he", sp, 0.0)
	var hi := Regions.make_catch("ca_he", sp, 1.0)
	_check(lo.stars == 1 and hi.stars == 3 and hi.value > lo.value, "con nặng nhiều sao hơn, đắt hơn")
	_check(Regions.make_catch("banh_rang", Regions.LIST[0].species["banh_rang"], 0.99).stars == 1, "đồ vớt không có sao")

	if _fails == 0:
		print("OK: tất cả test luật chơi qua")
	quit(1 if _fails > 0 else 0)

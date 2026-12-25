class_name Progress
## Tiến trình: vàng, khoang chứa, đồ nghề, vùng biển đã mở, sổ loài, nhiệm vụ. Lưu JSON ở user://.

const MAX_LEVEL := 5
const COSTS := [150, 400, 900, 1800, 3500]
const UPGRADES := {
	"gun": {"name": "Súng lao", "desc": "Giằng co dễ hơn: kéo nhanh, dây lâu đứt"},
	"hold": {"name": "Khoang chứa", "desc": "+4 chỗ mỗi cấp"},
	"engine": {"name": "Động cơ", "desc": "+12% tốc độ tàu mỗi cấp"},
	"sonar": {"name": "Máy dò", "desc": "Dụ sinh vật từ xa hơn, chờ ngắn hơn"},
}

static var path := "user://tau_ngam.json"
static var gold := 0
static var region := 0
static var levels := {}
static var regions_open: Array = [0]
static var hold: Array = []  # các con đang chở, mỗi con {id, label, kind, kg, stars, value}
static var book := {}  # id loài -> {n, best}
static var quest_idx := {}  # chỉ số vùng (chuỗi) -> số nhiệm vụ đã xong
static var _loaded := false


static func reset() -> void:
	gold = 0
	region = 0
	levels = {"gun": 0, "hold": 0, "engine": 0, "sonar": 0}
	regions_open = [0]
	hold = []
	book = {}
	quest_idx = {}


static func ensure_loaded() -> void:
	if not _loaded:
		load_game()


static func load_game() -> void:
	_loaded = true
	reset()
	if not FileAccess.file_exists(path):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(d) != TYPE_DICTIONARY or int(d.get("v", 0)) != 2:
		return
	gold = int(d.get("gold", 0))
	var lv = d.get("levels", {})
	for k in levels:
		levels[k] = clampi(int(lv.get(k, 0)), 0, MAX_LEVEL)
	for r in d.get("regions_open", []):
		var i := int(r)
		if i > 0 and i < Regions.LIST.size() and not regions_open.has(i):
			regions_open.append(i)
	region = int(d.get("region", 0))
	if not regions_open.has(region):
		region = 0
	for c in d.get("hold", []):
		hold.append({"id": str(c.id), "label": str(c.label), "kind": str(c.kind), "kg": float(c.kg), "stars": int(c.stars), "value": int(c.value)})
	var b = d.get("book", {})
	for k in b:
		book[k] = {"n": int(b[k].get("n", 0)), "best": float(b[k].get("best", 0.0))}
	var q = d.get("quest_idx", {})
	for k in q:
		quest_idx[k] = int(q[k])


static func save_game() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"v": 2, "gold": gold, "region": region, "levels": levels, "regions_open": regions_open,
			"hold": hold, "book": book, "quest_idx": quest_idx,
		}))


static func level(key: String) -> int:
	return int(levels[key])


## Giá lên cấp kế tiếp, -1 nếu đã tối đa.
static func cost(key: String) -> int:
	var l := level(key)
	return -1 if l >= MAX_LEVEL else int(COSTS[l])


static func buy(key: String) -> bool:
	var c := cost(key)
	if c < 0 or gold < c:
		return false
	gold -= c
	levels[key] = level(key) + 1
	save_game()
	return true


static func region_open(i: int) -> bool:
	return regions_open.has(i)


static func buy_region(i: int) -> bool:
	if i < 0 or i >= Regions.LIST.size() or region_open(i):
		return false
	var c := int(Regions.LIST[i].cost)
	if gold < c:
		return false
	gold -= c
	regions_open.append(i)
	save_game()
	return true


static func hold_cap() -> int:
	return 8 + 4 * level("hold")


static func hold_full() -> bool:
	return hold.size() >= hold_cap()


static func hold_value() -> int:
	var v := 0
	for c in hold:
		v += int(c.value)
	return v


## Cho con vừa bắt vào khoang và ghi sổ. Trả về true nếu là kỷ lục cân nặng mới của loài.
static func add_catch(c: Dictionary) -> bool:
	hold.append(c)
	var e: Dictionary = book.get(c.id, {"n": 0, "best": 0.0})
	e.n = int(e.n) + 1
	var record: bool = float(c.kg) > float(e.best)
	if record:
		e.best = float(c.kg)
	book[c.id] = e
	save_game()
	return record


## Bán hết khoang ở cảng. Trả về số vàng thu được.
static func sell_all() -> int:
	var v := hold_value()
	gold += v
	hold = []
	save_game()
	return v


static func count_in_hold(id: String) -> int:
	var n := 0
	for c in hold:
		if c.id == id:
			n += 1
	return n


## Nhiệm vụ đang chờ của vùng hiện tại; rỗng nếu đã xong hết.
static func current_quest() -> Dictionary:
	var quests: Array = Regions.LIST[region].quests
	var i := int(quest_idx.get(str(region), 0))
	return quests[i] if i < quests.size() else {}


## Giao đủ hàng trong khoang cho người nhờ việc. Trả về true nếu giao được.
static func turn_in_quest() -> bool:
	var q := current_quest()
	if q.is_empty() or count_in_hold(q.id) < int(q.n):
		return false
	var left := int(q.n)
	for i in range(hold.size() - 1, -1, -1):
		if left > 0 and hold[i].id == q.id:
			hold.remove_at(i)
			left -= 1
	gold += int(q.reward)
	quest_idx[str(region)] = int(quest_idx.get(str(region), 0)) + 1
	save_game()
	return true

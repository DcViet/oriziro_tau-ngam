class_name Progress
## Tiến trình lưu giữa các lượt lặn: vàng, nâng cấp, điểm lặn đã mở, bộ sưu tầm. Lưu JSON ở user://.

const MAX_LEVEL := 5
const COSTS := [60, 150, 300, 550, 900]
const UPGRADES := {
	"o2": {"name": "Bình O2", "desc": "+20 O2 mỗi cấp"},
	"swim": {"name": "Vây bơi", "desc": "+8% tốc độ bơi mỗi cấp"},
	"line": {"name": "Dây lao", "desc": "Kéo khỏe hơn, dây lâu đứt hơn"},
	"bag": {"name": "Túi đựng", "desc": "+2 chỗ mỗi cấp"},
}

static var path := "user://tau_ngam.json"
static var coins := 0
static var best_depth := 0
static var current_site := 0
static var levels := {}
static var sites_open: Array = [0]
static var collection := {}  # id loài -> {n, best}
static var _loaded := false


static func reset() -> void:
	coins = 0
	best_depth = 0
	current_site = 0
	levels = {"o2": 0, "swim": 0, "line": 0, "bag": 0}
	sites_open = [0]
	collection = {}


static func ensure_loaded() -> void:
	if not _loaded:
		load_game()


static func load_game() -> void:
	_loaded = true
	reset()
	if not FileAccess.file_exists(path):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(d) != TYPE_DICTIONARY:
		return
	coins = int(d.get("coins", 0))
	best_depth = int(d.get("best_depth", 0))
	var lv = d.get("levels", {})
	for k in levels:
		levels[k] = clampi(int(lv.get(k, 0)), 0, MAX_LEVEL)
	for s in d.get("sites_open", []):
		if Sites.playable(int(s)) and not sites_open.has(int(s)):
			sites_open.append(int(s))
	var col = d.get("collection", {})
	for k in col:
		collection[k] = {"n": int(col[k].get("n", 0)), "best": float(col[k].get("best", 0.0))}
	current_site = int(d.get("site", 0))
	if not sites_open.has(current_site):
		current_site = 0


static func save_game() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"coins": coins, "best_depth": best_depth, "levels": levels,
			"sites_open": sites_open, "collection": collection, "site": current_site,
		}))


static func level(key: String) -> int:
	return int(levels[key])


## Giá lên cấp kế tiếp, -1 nếu đã tối đa.
static func cost(key: String) -> int:
	var l := level(key)
	return -1 if l >= MAX_LEVEL else int(COSTS[l])


static func buy(key: String) -> bool:
	var c := cost(key)
	if c < 0 or coins < c:
		return false
	coins -= c
	levels[key] = level(key) + 1
	save_game()
	return true


static func site_open(i: int) -> bool:
	return sites_open.has(i)


static func buy_site(i: int) -> bool:
	if not Sites.playable(i) or site_open(i):
		return false
	var c := int(Sites.LIST[i].cost)
	if coins < c:
		return false
	coins -= c
	sites_open.append(i)
	save_game()
	return true


static func o2_max() -> float:
	return DiveSim.O2_MAX + 20.0 * level("o2")


static func swim_mult() -> float:
	return 1.0 + 0.08 * level("swim")


static func bag_cap() -> int:
	return 6 + 2 * level("bag")


## Bán những gì mang về được, ghi sưu tầm. Trả về {coins, count, records: [chuỗi]}.
static func bank(sim: DiveSim) -> Dictionary:
	var earned := 0
	var records: Array[String] = []
	var kept := sim.kept()
	for c in kept:
		earned += int(c.value)
		var e: Dictionary = collection.get(c.id, {"n": 0, "best": 0.0})
		e.n = int(e.n) + 1
		if float(c.kg) > float(e.best):
			e.best = float(c.kg)
			var line := "%s %.1f kg" % [c.label, c.kg]
			if not records.has(line):
				records.append(line)
		collection[c.id] = e
	coins += earned
	best_depth = maxi(best_depth, int(sim.max_depth_m))
	save_game()
	return {"coins": earned, "count": kept.size(), "records": records}

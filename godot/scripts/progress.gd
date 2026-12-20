class_name Progress
## Tiến trình lưu giữa các lượt lặn: cá, ốc vít, cấp nâng cấp, loài đã gặp. Lưu JSON ở user://.

const MAX_LEVEL := 5
## costs[i] là giá (ốc vít) để lên cấp i+1.
const UPGRADES := {
	"o2": {"name": "Bình O2", "desc": "+20 O2 mỗi cấp", "costs": [5, 10, 18, 30, 50]},
	"swim": {"name": "Vây bơi", "desc": "+8% tốc độ bơi mỗi cấp", "costs": [4, 8, 15, 25, 40]},
	"gun": {"name": "Súng lao", "desc": "Bắn nhanh hơn 10% mỗi cấp", "costs": [6, 12, 20, 32, 55]},
}

static var path := "user://tau_ngam.json"
static var fish := 0
static var scrap := 0
static var best_depth := 0
static var levels := {"o2": 0, "swim": 0, "gun": 0}
static var species := {}
static var _loaded := false


static func reset() -> void:
	fish = 0
	scrap = 0
	best_depth = 0
	levels = {"o2": 0, "swim": 0, "gun": 0}
	species = {}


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
	fish = int(d.get("fish", 0))
	scrap = int(d.get("scrap", 0))
	best_depth = int(d.get("best_depth", 0))
	for k in levels:
		levels[k] = clampi(int(d.get("levels", {}).get(k, 0)), 0, MAX_LEVEL)
	for k in d.get("species", {}):
		species[k] = int(d.species[k])


static func save_game() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"fish": fish, "scrap": scrap, "best_depth": best_depth,
			"levels": levels, "species": species,
		}))


static func level(key: String) -> int:
	return int(levels[key])


## Giá lên cấp kế tiếp, -1 nếu đã tối đa.
static func cost(key: String) -> int:
	var l := level(key)
	return -1 if l >= MAX_LEVEL else int(UPGRADES[key].costs[l])


static func buy(key: String) -> bool:
	var c := cost(key)
	if c < 0 or scrap < c:
		return false
	scrap -= c
	levels[key] = level(key) + 1
	save_game()
	return true


static func o2_max() -> float:
	return DiveSim.O2_MAX + 20.0 * level("o2")


static func swim_mult() -> float:
	return 1.0 + 0.08 * level("swim")


static func fire_cd_mult() -> float:
	return 1.0 - 0.10 * level("gun")


## Cộng kết quả một lượt lặn đã kết thúc vào tiến trình.
static func bank(sim: DiveSim) -> void:
	fish += sim.banked_fish()
	scrap += sim.banked_scrap()
	best_depth = maxi(best_depth, int(sim.max_depth_m))
	if sim.state == DiveSim.State.SURFACED:
		for k in sim.caught:
			species[k] = int(species.get(k, 0)) + int(sim.caught[k])
	save_game()

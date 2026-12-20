class_name DiveSim
extends RefCounted
## Luật một lượt lặn: O2, máu, cá bắt được, kết thúc. Không đụng tới node nên test được.

enum State { DIVING, SURFACED, DEAD }

const MAX_DEPTH_M := 250.0
const PX_PER_M := 32.0
const O2_MAX := 100.0
const HP_MAX := 100.0
const O2_DRAIN := 1.6  # mỗi giây ở mặt nước sâu 0
const O2_DEPTH_EXTRA := 0.006  # thêm mỗi mét sâu, mỗi giây
const O2_REFILL := 40.0  # mỗi giây khi ở gần mặt nước
const SUFFOCATE_DPS := 12.0  # máu mất mỗi giây khi hết O2
const SURFACE_M := 1.5  # trên mức này là ở mặt nước
const MIN_DIVE_M := 8.0  # phải xuống ít nhất mức này thì lên mặt mới tính là kết thúc lượt

## min_m: độ sâu xuất hiện đầu tiên (cũng là mốc trên thước đo), count: số con rải ra.
const FISH_TYPES := {
	"ca_nho": {"label": "Cá nhỏ", "min_m": 15.0, "count": 28, "hp": 1, "speed": 50.0, "dmg": 0.0, "scrap": 0, "chase": false},
	"ca_vang": {"label": "Cá vàng", "min_m": 70.0, "count": 18, "hp": 1, "speed": 70.0, "dmg": 0.0, "scrap": 1, "chase": false},
	"ca_nhim": {"label": "Cá nhím", "min_m": 130.0, "count": 12, "hp": 2, "speed": 40.0, "dmg": 8.0, "scrap": 1, "chase": false},
	"sua": {"label": "Sứa", "min_m": 190.0, "count": 10, "hp": 2, "speed": 25.0, "dmg": 12.0, "scrap": 2, "chase": false},
	"shark": {"label": "Cá mập", "min_m": 230.0, "count": 2, "hp": 6, "speed": 110.0, "dmg": 25.0, "scrap": 5, "chase": true},
}

var state: State = State.DIVING
var o2_max := O2_MAX
var o2 := O2_MAX
var caught := {}  # loài -> số con
var hp := HP_MAX
var fish := 0
var scrap := 0
var max_depth_m := 0.0
var depth_m := 0.0


func _init(o2_cap: float = O2_MAX) -> void:
	o2_max = o2_cap
	o2 = o2_cap


func update(dt: float, new_depth_m: float) -> void:
	if state != State.DIVING:
		return
	depth_m = clampf(new_depth_m, 0.0, MAX_DEPTH_M)
	max_depth_m = maxf(max_depth_m, depth_m)
	if depth_m <= SURFACE_M:
		o2 = minf(o2_max, o2 + O2_REFILL * dt)
	else:
		o2 = maxf(0.0, o2 - (O2_DRAIN + depth_m * O2_DEPTH_EXTRA) * dt)
	if o2 <= 0.0:
		hp -= SUFFOCATE_DPS * dt
	if hp <= 0.0:
		hp = 0.0
		state = State.DEAD
	elif depth_m <= SURFACE_M and max_depth_m >= MIN_DIVE_M:
		state = State.SURFACED


func hit(dmg: float) -> void:
	if state != State.DIVING:
		return
	hp = maxf(0.0, hp - dmg)
	if hp <= 0.0:
		state = State.DEAD


func catch_fish(type: String) -> void:
	fish += 1
	caught[type] = int(caught.get(type, 0)) + 1
	scrap += int(FISH_TYPES[type]["scrap"])


## Lên mặt nước thì giữ hết; chết thì mất một nửa.
func banked_fish() -> int:
	return fish if state == State.SURFACED else fish / 2


func banked_scrap() -> int:
	return scrap if state == State.SURFACED else scrap / 2

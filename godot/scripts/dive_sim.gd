class_name DiveSim
extends RefCounted
## Luật một lượt lặn: O2, máu, túi đựng, kết thúc. Không đụng tới node nên test được.

enum State { DIVING, SURFACED, DEAD }

const PX_PER_M := 32.0
const O2_MAX := 100.0
const HP_MAX := 100.0
const O2_DRAIN := 1.6  # mỗi giây
const O2_DEPTH_EXTRA := 0.006  # thêm mỗi mét sâu, mỗi giây
const O2_REFILL := 40.0  # mỗi giây khi ở gần mặt nước
const SUFFOCATE_DPS := 12.0  # máu mất mỗi giây khi hết O2
const SURFACE_M := 1.5  # trên mức này là ở mặt nước
const MIN_DIVE_M := 8.0  # phải xuống ít nhất mức này thì lên mặt mới tính là kết thúc lượt
const STAR_MULT := [1.0, 1.5, 2.5]

var site: Dictionary
var state: State = State.DIVING
var o2_max := O2_MAX
var o2 := O2_MAX
var hp := HP_MAX
var max_depth_m := 0.0
var depth_m := 0.0
var bag: Array[Dictionary] = []  # {id, label, kg, stars, value}
var bag_cap := 6


func _init(p_site: Dictionary = Sites.LIST[0], o2_cap: float = O2_MAX, p_bag_cap: int = 6) -> void:
	site = p_site
	o2_max = o2_cap
	o2 = o2_cap
	bag_cap = p_bag_cap


func update(dt: float, new_depth_m: float) -> void:
	if state != State.DIVING:
		return
	depth_m = clampf(new_depth_m, 0.0, float(site.depth))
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


func bag_full() -> bool:
	return bag.size() >= bag_cap


## roll trong [0, 1]: càng cao con vật càng nặng. Trên 0,5 là 2 sao, trên 0,85 là 3 sao.
static func make_catch(sp: Dictionary, roll: float) -> Dictionary:
	var kg := snappedf(lerpf(float(sp.kg[0]), float(sp.kg[1]), clampf(roll, 0.0, 1.0)), 0.1)
	var stars := 3 if roll > 0.85 else (2 if roll > 0.5 else 1)
	var value := maxi(1, roundi(kg * float(sp.price) * float(STAR_MULT[stars - 1])))
	return {"id": sp.id, "label": sp.label, "kg": kg, "stars": stars, "value": value}


func add_catch(sp: Dictionary, roll: float) -> Dictionary:
	var c := make_catch(sp, roll)
	bag.append(c)
	return c


## Lên tàu thì giữ cả túi; kiệt sức thì chỉ còn nửa đầu túi.
func kept() -> Array[Dictionary]:
	if state == State.SURFACED:
		return bag
	return bag.slice(0, bag.size() / 2)


func bag_value() -> int:
	var v := 0
	for c in bag:
		v += int(c.value)
	return v

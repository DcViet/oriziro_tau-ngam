class_name BiteSim
extends RefCounted
## Canh phao: phao nhấp nháy vài lần (chưa được giật), rồi chìm hẳn. Giật trong lúc phao chìm thì
## trúng; giật sớm thì con vật sợ bỏ đi; để lâu quá thì nó nhả ra.

enum Phase { NIBBLE, STRIKE, DONE }
enum Result { NONE, HOOKED, SCARED, MISSED }

const BOB_TIME := 0.55
const WINDOW := [1.0, 0.85, 0.7]  # giây được phép giật, theo độ hiếm

var phase: Phase = Phase.NIBBLE
var result: Result = Result.NONE
var bobs_left := 0
var window := 1.0
var _timer := 0.0


func _init(bobs: int = 1, rarity: int = 0) -> void:
	window = float(WINDOW[clampi(rarity, 0, 2)])
	bobs_left = bobs
	if bobs <= 0:
		phase = Phase.STRIKE
		_timer = window
	else:
		_timer = BOB_TIME


func update(dt: float) -> void:
	if phase == Phase.DONE:
		return
	_timer -= dt
	if _timer > 0.0:
		return
	if phase == Phase.NIBBLE:
		bobs_left -= 1
		if bobs_left <= 0:
			phase = Phase.STRIKE
			_timer = window
		else:
			_timer = BOB_TIME
	else:
		phase = Phase.DONE
		result = Result.MISSED


func tap() -> void:
	if phase == Phase.DONE:
		return
	result = Result.HOOKED if phase == Phase.STRIKE else Result.SCARED
	phase = Phase.DONE


## 0..1, lên rồi xuống trong mỗi lần nhấp nháy; dùng cho hoạt hình phao.
func bob_amount() -> float:
	if phase != Phase.NIBBLE:
		return 0.0
	return sin(PI * (1.0 - _timer / BOB_TIME))

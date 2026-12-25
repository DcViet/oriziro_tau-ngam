class_name Regions
## Các vùng biển trên hải trình của Nautilus. Mỗi vùng là một bản đồ mặt biển nhìn từ trên xuống,
## chia thành các khu có bảng loài riêng.
## Loài: label, tex (tên hình), tint (nhuộm hình tạm, "" là giữ nguyên), kind ("ca", "sinh_vat", "rac"),
## rarity (0 thường, 1 hiếm, 2 cực hiếm), kg [nhỏ nhất, lớn nhất], price (vàng mỗi kg),
## bobs (số lần phao nhấp nháy trước khi chìm).

const WORLD := Vector2(1400.0, 2200.0)
## Ba khu xếp từ cảng (dưới) ra khơi (trên): [x, y, rộng, cao].
const ZONE_RECTS := [[60.0, 1400.0, 1280.0, 740.0], [60.0, 720.0, 1280.0, 680.0], [60.0, 60.0, 1280.0, 660.0]]
const PORT := Vector2(700.0, 2010.0)
const NPC := Vector2(300.0, 1640.0)
const STAR_MULT := [1.0, 1.5, 2.5]

const LIST := [
	{
		"name": "Đảo Crespo", "cost": 0, "npc": "Ned Land",
		"islands": [[1060.0, 1560.0, 90.0], [360.0, 980.0, 110.0], [920.0, 420.0, 80.0]],
		"zones": [
			{"name": "Vịnh Cảng", "color": "2bb7d9", "table": {"ca_he": 45, "ca_buom": 25, "banh_rang": 15, "thung_muc": 10, "ca_noc": 5}},
			{"name": "Rừng Tảo", "color": "1f9aa8", "table": {"ca_buom": 25, "ca_noc": 30, "sua_tim": 20, "ca_ngu": 10, "banh_rang": 15}},
			{"name": "Vực Tối", "color": "14607f", "table": {"ca_noc": 20, "sua_tim": 25, "ca_ngu": 30, "map_ran": 15, "thung_muc": 10}},
		],
		"species": {
			"ca_he": {"label": "Cá hề san hô", "tex": "ca_nho", "tint": "", "kind": "ca", "rarity": 0, "kg": [0.2, 0.8], "price": 40.0, "bobs": 1},
			"ca_buom": {"label": "Cá bướm vàng", "tex": "ca_vang", "tint": "", "kind": "ca", "rarity": 0, "kg": [0.5, 2.0], "price": 30.0, "bobs": 2},
			"ca_noc": {"label": "Cá nóc gai", "tex": "ca_nhim", "tint": "", "kind": "ca", "rarity": 0, "kg": [1.0, 4.0], "price": 25.0, "bobs": 2},
			"sua_tim": {"label": "Sứa tím", "tex": "sua", "tint": "", "kind": "sinh_vat", "rarity": 1, "kg": [0.5, 3.0], "price": 90.0, "bobs": 3},
			"ca_ngu": {"label": "Cá ngừ vây xanh", "tex": "ca_vang", "tint": "6fa8dc", "kind": "ca", "rarity": 1, "kg": [20.0, 80.0], "price": 6.0, "bobs": 4},
			"map_ran": {"label": "Cá mập rạn", "tex": "shark", "tint": "", "kind": "ca", "rarity": 2, "kg": [60.0, 180.0], "price": 8.0, "bobs": 5},
			"banh_rang": {"label": "Bánh răng gỉ", "tex": "bolt", "tint": "9a7a5a", "kind": "rac", "rarity": 0, "kg": [1.0, 1.0], "price": 15.0, "bobs": 0},
			"thung_muc": {"label": "Thùng gỗ mục", "tex": "crate", "tint": "8a7a6a", "kind": "rac", "rarity": 0, "kg": [1.0, 1.0], "price": 25.0, "bobs": 0},
		},
		"quests": [
			{"text": "Tôi thèm cá tươi. Mang cho tôi 3 con cá hề san hô.", "id": "ca_he", "n": 3, "reward": 150},
			{"text": "Máy bơm hỏng rồi. Vớt giúp tôi 2 cái bánh răng gỉ.", "id": "banh_rang", "n": 2, "reward": 250},
			{"text": "Nghe nói ngoài Vực Tối có cá ngừ vây xanh. Bắt một con xem nào!", "id": "ca_ngu", "n": 1, "reward": 600},
		],
	},
	{
		"name": "Vanikoro", "cost": 2000, "npc": "Conseil",
		"islands": [[1080.0, 1620.0, 100.0], [400.0, 1050.0, 120.0], [460.0, 380.0, 90.0]],
		"zones": [
			{"name": "Bãi Tàu Đắm", "color": "2fc8a8", "table": {"ca_ngoc": 40, "ca_thien_than": 25, "mo_neo": 15, "ruong_cu": 10, "ca_noc_lua": 10}},
			{"name": "Rạn San Hô", "color": "23a08c", "table": {"ca_thien_than": 25, "ca_noc_lua": 30, "sua_den": 20, "ca_kiem": 10, "mo_neo": 15}},
			{"name": "Khe Sâu", "color": "155f6a", "table": {"ca_noc_lua": 20, "sua_den": 25, "ca_kiem": 30, "map_ho": 15, "ruong_cu": 10}},
		],
		"species": {
			"ca_ngoc": {"label": "Cá ngọc lam", "tex": "ca_nho", "tint": "7fd8ff", "kind": "ca", "rarity": 0, "kg": [0.3, 1.2], "price": 70.0, "bobs": 1},
			"ca_thien_than": {"label": "Cá thiên thần hồng", "tex": "ca_vang", "tint": "ff9ad0", "kind": "ca", "rarity": 0, "kg": [0.8, 3.0], "price": 50.0, "bobs": 2},
			"ca_noc_lua": {"label": "Cá nóc lửa", "tex": "ca_nhim", "tint": "ff8a6a", "kind": "ca", "rarity": 0, "kg": [1.5, 6.0], "price": 40.0, "bobs": 2},
			"sua_den": {"label": "Sứa đèn lồng", "tex": "sua", "tint": "ffd070", "kind": "sinh_vat", "rarity": 1, "kg": [1.0, 5.0], "price": 130.0, "bobs": 3},
			"ca_kiem": {"label": "Cá kiếm", "tex": "shark", "tint": "8fc0e8", "kind": "ca", "rarity": 1, "kg": [40.0, 150.0], "price": 7.0, "bobs": 4},
			"map_ho": {"label": "Cá mập hổ", "tex": "shark", "tint": "e0c080", "kind": "ca", "rarity": 2, "kg": [150.0, 400.0], "price": 8.0, "bobs": 5},
			"mo_neo": {"label": "Mỏ neo con", "tex": "bolt", "tint": "708090", "kind": "rac", "rarity": 0, "kg": [1.0, 1.0], "price": 40.0, "bobs": 0},
			"ruong_cu": {"label": "Rương cũ", "tex": "crate", "tint": "c0a060", "kind": "rac", "rarity": 0, "kg": [1.0, 1.0], "price": 70.0, "bobs": 0},
		},
		"quests": [
			{"text": "Thưa giáo sư, tôi cần 3 con cá ngọc lam để phân loại.", "id": "ca_ngoc", "n": 3, "reward": 400},
			{"text": "Hai chiếc rương cũ dưới bãi tàu đắm có thể chứa nhật ký tàu.", "id": "ruong_cu", "n": 2, "reward": 700},
			{"text": "Một con cá kiếm sẽ hoàn tất bộ ghi chép của tôi.", "id": "ca_kiem", "n": 1, "reward": 1500},
		],
	},
	{
		"name": "Biển Ngọc Trai", "cost": 6000, "npc": "Thuyền trưởng Nemo",
		"islands": [[1040.0, 1700.0, 85.0], [380.0, 1150.0, 100.0], [800.0, 360.0, 110.0]],
		"zones": [
			{"name": "Bãi Trai", "color": "3aa0e8", "table": {"ca_bac": 40, "ca_hoang_de": 25, "vo_trai": 15, "den_dong": 10, "ca_noc_sat": 10}},
			{"name": "Đồng Cỏ Biển", "color": "2878c0", "table": {"ca_hoang_de": 25, "ca_noc_sat": 30, "sua_bang": 20, "ca_duoi": 10, "vo_trai": 15}},
			{"name": "Hố Đen", "color": "123a70", "table": {"ca_noc_sat": 20, "sua_bang": 25, "ca_duoi": 30, "map_trang": 15, "den_dong": 10}},
		],
		"species": {
			"ca_bac": {"label": "Cá bạc đêm", "tex": "ca_nho", "tint": "d8e6f0", "kind": "ca", "rarity": 0, "kg": [0.4, 1.6], "price": 110.0, "bobs": 1},
			"ca_hoang_de": {"label": "Cá hoàng đế tím", "tex": "ca_vang", "tint": "9a8cff", "kind": "ca", "rarity": 0, "kg": [1.0, 4.0], "price": 80.0, "bobs": 2},
			"ca_noc_sat": {"label": "Cá nóc sắt", "tex": "ca_nhim", "tint": "8a9ab0", "kind": "ca", "rarity": 0, "kg": [2.0, 8.0], "price": 60.0, "bobs": 2},
			"sua_bang": {"label": "Sứa băng", "tex": "sua", "tint": "a0f0ff", "kind": "sinh_vat", "rarity": 1, "kg": [1.5, 7.0], "price": 190.0, "bobs": 3},
			"ca_duoi": {"label": "Cá đuối khổng lồ", "tex": "ca_vang", "tint": "5a6a8a", "kind": "ca", "rarity": 1, "kg": [80.0, 300.0], "price": 6.0, "bobs": 4},
			"map_trang": {"label": "Cá mập trắng lớn", "tex": "shark", "tint": "f2f6fa", "kind": "ca", "rarity": 2, "kg": [400.0, 1100.0], "price": 6.0, "bobs": 5},
			"vo_trai": {"label": "Vỏ trai rỗng", "tex": "bolt", "tint": "e8d8f0", "kind": "rac", "rarity": 0, "kg": [1.0, 1.0], "price": 80.0, "bobs": 0},
			"den_dong": {"label": "Đèn đồng cổ", "tex": "crate", "tint": "d09a3f", "kind": "rac", "rarity": 0, "kg": [1.0, 1.0], "price": 140.0, "bobs": 0},
		},
		"quests": [
			{"text": "Kho lương của tàu cần 3 con cá bạc đêm.", "id": "ca_bac", "n": 3, "reward": 900},
			{"text": "Tìm cho ta 2 chiếc đèn đồng cổ. Chúng thuộc về biển, và về ta.", "id": "den_dong", "n": 2, "reward": 1600},
			{"text": "Con cá đuối khổng lồ ở Hố Đen. Hãy cho ta thấy bản lĩnh của giáo sư.", "id": "ca_duoi", "n": 1, "reward": 3500},
		],
	},
]


static func zone_rect(i: int) -> Rect2:
	var r: Array = ZONE_RECTS[i]
	return Rect2(r[0], r[1], r[2], r[3])


static func zone_at(p: Vector2) -> int:
	for i in range(ZONE_RECTS.size()):
		if zone_rect(i).has_point(p):
			return i
	return 0


## Chọn một loài theo trọng số trong bảng của khu. roll trong [0, 1).
static func roll_species(region: Dictionary, zone_i: int, roll: float) -> String:
	var table: Dictionary = region.zones[zone_i].table
	var total := 0.0
	for id in table:
		total += float(table[id])
	var x := roll * total
	for id in table:
		x -= float(table[id])
		if x < 0.0:
			return id
	return table.keys()[-1]


## roll trong [0, 1]: càng cao con vật càng nặng. Trên 0,5 là 2 sao, trên 0,85 là 3 sao.
static func make_catch(id: String, sp: Dictionary, roll: float) -> Dictionary:
	var kg := snappedf(lerpf(float(sp.kg[0]), float(sp.kg[1]), clampf(roll, 0.0, 1.0)), 0.1)
	var stars := 1
	if sp.kind != "rac":
		stars = 3 if roll > 0.85 else (2 if roll > 0.5 else 1)
	var value := maxi(1, roundi(kg * float(sp.price) * float(STAR_MULT[stars - 1])))
	return {"id": id, "label": sp.label, "kind": sp.kind, "kg": kg, "stars": stars, "value": value}

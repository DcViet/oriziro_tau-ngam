class_name Sites
## Các điểm lặn trên hải trình của Nautilus. Mỗi điểm có độ sâu, màu nước và bảng loài riêng.
## Loài: id (khóa sưu tầm), tex (tên hình), tint (nhuộm màu hình tạm, "" là giữ nguyên),
## min_m (độ sâu xuất hiện), count, speed, dmg (chạm vào mất máu), chase (đuổi theo),
## power (độ khó giằng co), kg [nhỏ nhất, lớn nhất], price (vàng mỗi kg).

const LIST := [
	{
		"name": "Đảo Crespo", "cost": 0, "depth": 120.0, "top": "27c5e8", "bottom": "0a3550",
		"brief": "Rừng tảo quanh đảo Crespo. Nước nông, cá hiền, hợp để làm quen với súng lao và bình O2.",
		"species": [
			{"id": "ca_he", "tex": "ca_nho", "tint": "", "label": "Cá hề san hô", "min_m": 8.0, "count": 16, "speed": 50.0, "dmg": 0.0, "chase": false, "power": 0.6, "kg": [0.2, 0.8], "price": 40.0},
			{"id": "ca_buom", "tex": "ca_vang", "tint": "", "label": "Cá bướm vàng", "min_m": 30.0, "count": 10, "speed": 70.0, "dmg": 0.0, "chase": false, "power": 1.0, "kg": [0.5, 2.0], "price": 30.0},
			{"id": "ca_noc", "tex": "ca_nhim", "tint": "", "label": "Cá nóc gai", "min_m": 60.0, "count": 7, "speed": 40.0, "dmg": 8.0, "chase": false, "power": 1.4, "kg": [1.0, 4.0], "price": 25.0},
			{"id": "sua_tim", "tex": "sua", "tint": "", "label": "Sứa tím", "min_m": 85.0, "count": 5, "speed": 25.0, "dmg": 12.0, "chase": false, "power": 1.2, "kg": [0.5, 3.0], "price": 40.0},
			{"id": "map_ran", "tex": "shark", "tint": "", "label": "Cá mập rạn", "min_m": 105.0, "count": 1, "speed": 100.0, "dmg": 25.0, "chase": true, "power": 2.6, "kg": [60.0, 180.0], "price": 3.0},
		],
	},
	{
		"name": "Vanikoro", "cost": 400, "depth": 180.0, "top": "2fd0b0", "bottom": "06283a",
		"brief": "Rạn san hô Vanikoro, nơi những con tàu đắm nằm lại. Cá to hơn, khỏe hơn.",
		"species": [
			{"id": "ca_ngoc", "tex": "ca_nho", "tint": "7fd8ff", "label": "Cá ngọc lam", "min_m": 10.0, "count": 14, "speed": 60.0, "dmg": 0.0, "chase": false, "power": 0.9, "kg": [0.3, 1.2], "price": 60.0},
			{"id": "ca_thien_than", "tex": "ca_vang", "tint": "ff9ad0", "label": "Cá thiên thần hồng", "min_m": 45.0, "count": 10, "speed": 80.0, "dmg": 0.0, "chase": false, "power": 1.4, "kg": [0.8, 3.0], "price": 45.0},
			{"id": "ca_noc_do", "tex": "ca_nhim", "tint": "ff8a6a", "label": "Cá nóc lửa", "min_m": 90.0, "count": 8, "speed": 50.0, "dmg": 12.0, "chase": false, "power": 1.8, "kg": [1.5, 6.0], "price": 35.0},
			{"id": "sua_lua", "tex": "sua", "tint": "ffd070", "label": "Sứa đèn lồng", "min_m": 130.0, "count": 6, "speed": 30.0, "dmg": 16.0, "chase": false, "power": 1.6, "kg": [1.0, 5.0], "price": 55.0},
			{"id": "map_ho", "tex": "shark", "tint": "e0c080", "label": "Cá mập hổ", "min_m": 160.0, "count": 1, "speed": 115.0, "dmg": 30.0, "chase": true, "power": 3.2, "kg": [150.0, 400.0], "price": 3.0},
		],
	},
	{
		"name": "Biển Ngọc Trai", "cost": 1500, "depth": 250.0, "top": "3aa0e8", "bottom": "020b1c",
		"brief": "Bãi ngọc trai Ấn Độ Dương. Sâu, tối, và có chủ.",
		"species": [
			{"id": "ca_bac", "tex": "ca_nho", "tint": "d8e6f0", "label": "Cá bạc đêm", "min_m": 15.0, "count": 14, "speed": 70.0, "dmg": 0.0, "chase": false, "power": 1.2, "kg": [0.4, 1.6], "price": 90.0},
			{"id": "ca_hoang_de", "tex": "ca_vang", "tint": "9a8cff", "label": "Cá hoàng đế tím", "min_m": 70.0, "count": 10, "speed": 85.0, "dmg": 0.0, "chase": false, "power": 1.8, "kg": [1.0, 4.0], "price": 70.0},
			{"id": "ca_noc_den", "tex": "ca_nhim", "tint": "8a9ab0", "label": "Cá nóc sắt", "min_m": 130.0, "count": 8, "speed": 55.0, "dmg": 16.0, "chase": false, "power": 2.2, "kg": [2.0, 8.0], "price": 55.0},
			{"id": "sua_bang", "tex": "sua", "tint": "a0f0ff", "label": "Sứa băng", "min_m": 185.0, "count": 6, "speed": 35.0, "dmg": 20.0, "chase": false, "power": 2.0, "kg": [1.5, 7.0], "price": 80.0},
			{"id": "map_trang", "tex": "shark", "tint": "f2f6fa", "label": "Cá mập trắng lớn", "min_m": 228.0, "count": 1, "speed": 130.0, "dmg": 35.0, "chase": true, "power": 4.0, "kg": [400.0, 1100.0], "price": 3.0},
		],
	},
	{"name": "Đường hầm Ả Rập", "soon": true},
	{"name": "Atlantis", "soon": true},
	{"name": "Cực Nam", "soon": true},
]


static func playable(i: int) -> bool:
	return i >= 0 and i < LIST.size() and not LIST[i].get("soon", false)

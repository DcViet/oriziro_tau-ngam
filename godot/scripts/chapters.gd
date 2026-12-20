class_name Chapters
## Các chương theo "Hai vạn dặm dưới đáy biển". Chỉ chương `playable` mới vào được.

const LIST := [
	{"name": "Săn quái vật biển", "playable": true,
		"brief": "Giáo sư Aronnax lên tàu Nautilus. Xuống biển thử súng lao và bình O2, rồi trở về tàu an toàn."},
	{"name": "Rừng đảo Crespo", "playable": false, "brief": "Rừng tảo dưới đáy, thú dữ và cá mập."},
	{"name": "Đảo Vanikoro", "playable": false, "brief": "Hang san hô và bí ẩn những con tàu đắm."},
	{"name": "Eo biển Torres", "playable": false, "brief": "Bị tấn công khi lặn gần bờ."},
	{"name": "Biển Ngọc Trai", "playable": false, "brief": "Mò ngọc trai, cá mập đuổi theo."},
	{"name": "Đường hầm Ả Rập", "playable": false, "brief": "Hang hẹp, dòng chảy mạnh."},
	{"name": "Atlantis", "playable": false, "brief": "Đền đài chìm dưới đáy, chỉ khám phá."},
	{"name": "Cực Nam", "playable": false, "brief": "Kẹt dưới băng, O2 khan hiếm."},
	{"name": "Bạch tuộc khổng lồ", "playable": false, "brief": "Trận đánh với bạch tuộc."},
	{"name": "Maelstrom", "playable": false, "brief": "Thoát khỏi xoáy nước."},
]


static func is_open(i: int) -> bool:
	return i >= 0 and i < LIST.size() and LIST[i].playable

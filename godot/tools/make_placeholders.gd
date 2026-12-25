extends SceneTree
## Sinh bộ hình tạm (hình gốc của dự án) vào res://art/tam/.
## Họa sĩ thay bằng file cùng tên trong res://art/.
## Chạy: godot --headless --path godot --script res://tools/make_placeholders.gd
##
## Mỗi hình là một danh sách khối (elip, tam giác, chữ nhật). Vẽ ở độ phân giải gấp S lần rồi thu nhỏ
## cho mịn; khối có viền được tô một lớp viền tối trước, rồi mới tô màu.

const OUT := "res://art/tam/"
const S := 4
const OUTLINE := Color("1a2230")
const OL := 1.6  # bề dày viền theo điểm ảnh của hình cuối


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_ca_nho()
	_ca_vang()
	_ca_nhim()
	_sua()
	_shark()
	_diver()
	_nautilus()
	_bolt()
	_harpoon()
	_seaweed()
	_coral()
	_bubble()
	_sub_top()
	_buoy()
	_crate()
	_port()
	_boat()
	_rock()
	print("Đã sinh hình tạm vào ", OUT)
	quit()


# ---------- khối ----------

func E(cx: float, cy: float, rx: float, ry: float, c: Color, ol := true) -> Dictionary:
	return {"k": "e", "cx": cx, "cy": cy, "rx": rx, "ry": ry, "c": c, "ol": ol}


func T(a: Vector2, b: Vector2, c: Vector2, col: Color, ol := true) -> Dictionary:
	return {"k": "t", "a": a, "b": b, "p": c, "c": col, "ol": ol}


func R(x: float, y: float, w: float, h: float, c: Color, ol := true) -> Dictionary:
	return {"k": "r", "x": x, "y": y, "w": w, "h": h, "c": c, "ol": ol}


func _render(name: String, w: int, h: int, shapes: Array) -> void:
	var img := Image.create(w * S, h * S, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for pass_i in range(2):
		for s in shapes:
			if pass_i == 0 and not s.ol:
				continue
			var grow := OL if pass_i == 0 else 0.0
			var col: Color = OUTLINE if pass_i == 0 else s.c
			match s.k:
				"e":
					_ellipse(img, s.cx * S, s.cy * S, (s.rx + grow) * S, (s.ry + grow) * S, col)
				"r":
					_rect(img, (s.x - grow) * S, (s.y - grow) * S, (s.w + grow * 2.0) * S, (s.h + grow * 2.0) * S, col)
				"t":
					var g: Vector2 = (s.a + s.b + s.p) / 3.0
					var a: Vector2 = s.a + (s.a - g).normalized() * grow * 1.7
					var b: Vector2 = s.b + (s.b - g).normalized() * grow * 1.7
					var p: Vector2 = s.p + (s.p - g).normalized() * grow * 1.7
					_tri(img, a * S, b * S, p * S, col)
	img.resize(w, h, Image.INTERPOLATE_LANCZOS)
	img.save_png(OUT + name + ".png")


func _ellipse(i: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(maxi(0, int(cy - ry)), mini(i.get_height(), int(cy + ry) + 1)):
		for x in range(maxi(0, int(cx - rx)), mini(i.get_width(), int(cx + rx) + 1)):
			var dx := (x + 0.5 - cx) / rx
			var dy := (y + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				i.set_pixel(x, y, c)


func _rect(i: Image, x: float, y: float, w: float, h: float, c: Color) -> void:
	for yy in range(maxi(0, int(y)), mini(i.get_height(), int(y + h))):
		for xx in range(maxi(0, int(x)), mini(i.get_width(), int(x + w))):
			i.set_pixel(xx, yy, c)


func _sgn(p: Vector2, a: Vector2, b: Vector2) -> float:
	return (p.x - b.x) * (a.y - b.y) - (a.x - b.x) * (p.y - b.y)


func _tri(i: Image, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	var x0 := int(minf(a.x, minf(b.x, c.x)))
	var x1 := int(maxf(a.x, maxf(b.x, c.x)))
	var y0 := int(minf(a.y, minf(b.y, c.y)))
	var y1 := int(maxf(a.y, maxf(b.y, c.y)))
	for y in range(maxi(0, y0), mini(i.get_height(), y1 + 1)):
		for x in range(maxi(0, x0), mini(i.get_width(), x1 + 1)):
			var p := Vector2(x + 0.5, y + 0.5)
			var d1 := _sgn(p, a, b)
			var d2 := _sgn(p, b, c)
			var d3 := _sgn(p, c, a)
			var neg := d1 < 0 or d2 < 0 or d3 < 0
			var pos := d1 > 0 or d2 > 0 or d3 > 0
			if not (neg and pos):
				i.set_pixel(x, y, col)


func _eye(x: float, y: float, r: float) -> Array:
	return [E(x, y, r, r, Color.WHITE), E(x + r * 0.3, y, r * 0.5, r * 0.5, Color("10131a"), false),
		E(x + r * 0.1, y - r * 0.3, r * 0.2, r * 0.2, Color.WHITE, false)]


# ---------- sinh vật (quay mặt sang phải) ----------

func _ca_nho() -> void:
	var body := Color("ef8a4c")
	var fin := Color("c95f2a")
	var sh := [
		T(Vector2(4, 5), Vector2(4, 25), Vector2(17, 15), fin),
		T(Vector2(20, 7), Vector2(32, 7), Vector2(24, 1), fin),
		E(26, 15, 15, 9.5, body),
		E(27, 19, 11, 4, Color("fbd7a8"), false),
		R(21, 7, 2.5, 15, Color("fff3df"), false),
		R(28, 6.5, 2.5, 16, Color("fff3df"), false),
		T(Vector2(22, 17), Vector2(29, 17), Vector2(23, 23), fin, false),
	]
	sh.append_array(_eye(35, 12.5, 2.8))
	_render("ca_nho", 44, 30, sh)


func _ca_vang() -> void:
	var body := Color("f6c945")
	var fin := Color("e09a1a")
	var sh := [
		T(Vector2(3, 8), Vector2(3, 34), Vector2(18, 21), fin),
		T(Vector2(20, 9), Vector2(44, 9), Vector2(30, 0), fin),
		T(Vector2(22, 33), Vector2(42, 33), Vector2(30, 42), fin),
		E(34, 21, 19, 14, body),
		E(35, 26, 14, 6, Color("fde9a0"), false),
		R(40, 8, 3, 26, Color("2d6f8e"), false),
		T(Vector2(27, 22), Vector2(36, 22), Vector2(28, 30), fin, false),
	]
	sh.append_array(_eye(46, 17, 3.4))
	_render("ca_vang", 58, 42, sh)


func _ca_nhim() -> void:
	var body := Color("8fb04a")
	var spike := Color("56702a")
	var sh := []
	for k in range(12):
		var a := TAU * k / 12.0
		var d := Vector2(cos(a), sin(a))
		var n := Vector2(-d.y, d.x)
		var c := Vector2(30, 26)
		sh.append(T(c + d * 15.0 + n * 4.0, c + d * 15.0 - n * 4.0, c + d * 25.0, spike))
	sh.append(T(Vector2(2, 18), Vector2(2, 34), Vector2(14, 26), spike))
	sh.append(E(30, 26, 17, 16, body))
	sh.append(E(31, 32, 12, 7, Color("e9f0c2"), false))
	for p: Vector2 in [Vector2(22, 18), Vector2(30, 15), Vector2(25, 26)]:
		sh.append(E(p.x, p.y, 1.6, 1.6, spike, false))
	sh.append_array(_eye(39, 21, 3.6))
	sh.append(E(45, 28, 2.2, 1.6, Color("3a2a1a"), false))
	_render("ca_nhim", 60, 52, sh)


func _sua() -> void:
	var dome := Color("d6a8e8")
	var dark := Color("9a6cc0")
	var sh := []
	for k in range(5):
		var x := 9.0 + k * 8.0
		for seg in range(4):
			var off := 2.0 if (seg + k) % 2 == 0 else -2.0
			sh.append(R(x + off, 26.0 + seg * 8.0, 3.0, 9.0, dark))
	sh.append(E(26, 20, 22, 17, dome))
	sh.append(R(2, 24, 48, 14, Color(0, 0, 0, 0), false))
	sh.append(E(26, 23, 22, 5, dark))
	sh.append(E(20, 12, 8, 4, Color("f3ddfb"), false))
	sh.append(E(18, 18, 2.4, 2.4, Color("3a2250"), false))
	sh.append(E(34, 18, 2.4, 2.4, Color("3a2250"), false))
	_render("sua", 52, 60, sh)


func _shark() -> void:
	var body := Color("6f8196")
	var dark := Color("4d5d70")
	var sh := [
		T(Vector2(4, 4), Vector2(18, 34), Vector2(36, 34), dark),
		T(Vector2(6, 62), Vector2(18, 34), Vector2(34, 36), dark),
		T(Vector2(72, 20), Vector2(104, 20), Vector2(82, 0), dark),
		T(Vector2(84, 50), Vector2(108, 50), Vector2(88, 68), dark),
		E(96, 36, 64, 21, body),
		E(102, 45, 54, 10, Color("e8eef3"), false),
		R(112, 26, 2, 14, dark, false),
		R(118, 26, 2, 14, dark, false),
		R(124, 27, 2, 13, dark, false),
		E(146, 46, 12, 4, Color("7a1d24"), false),
	]
	for k in range(5):
		var x := 135.0 + k * 4.6
		sh.append(T(Vector2(x, 43), Vector2(x + 4.2, 43), Vector2(x + 2.1, 48.5), Color.WHITE, false))
	sh.append_array(_eye(140, 30, 3.6))
	_render("shark", 164, 70, sh)


func _diver() -> void:
	# Thợ lặn mặc bộ đồ lặn mũ đồng, bơi ngang, mặt sang phải.
	var suit := Color("c9b48a")
	var brass := Color("c8913a")
	var sh := [
		T(Vector2(2, 28), Vector2(2, 44), Vector2(14, 36), Color("5a4630")),
		R(10, 32, 16, 8, suit),
		E(20, 22, 9, 6, Color("7f8a96")),
		E(32, 36, 17, 10, suit),
		R(22, 31, 4, 10, Color("7a5a2c"), false),
		R(38, 40, 16, 5, suit),
		E(50, 30, 12, 12, brass),
		E(53, 30, 7, 7, Color("5a3d14"), false),
		E(53, 30, 5.6, 5.6, Color("9fe0ee"), false),
		E(51.5, 28, 2, 1.4, Color.WHITE, false),
		R(52, 40, 18, 3.5, Color("3b4654")),
		T(Vector2(68, 38), Vector2(68, 45), Vector2(75, 41.5), Color("d8dde2")),
	]
	_render("diver", 76, 60, sh)


func _nautilus() -> void:
	# Thân tàu ngầm sắt nổi trên mặt nước, có tháp chỉ huy và cửa sổ tròn.
	var iron := Color("3e4b59")
	var brass := Color("c8913a")
	var sh := [
		R(98, 6, 38, 30, iron),
		R(94, 2, 46, 7, brass),
		R(114, -6, 4, 10, brass),
		E(120, 56, 112, 26, iron),
		T(Vector2(2, 34), Vector2(2, 78), Vector2(26, 56), brass),
		E(120, 46, 100, 8, Color("56677a"), false),
	]
	for k in range(5):
		var x := 60.0 + k * 30.0
		sh.append(E(x, 58, 7, 7, brass))
		sh.append(E(x, 58, 4.6, 4.6, Color("ffe6a3"), false))
	sh.append(E(117, 20, 6, 6, brass))
	sh.append(E(117, 20, 3.8, 3.8, Color("ffe6a3"), false))
	_render("nautilus", 240, 86, sh)


# ---------- vật phẩm ----------

func _bolt() -> void:
	var brass := Color("d09a3f")
	var sh := []
	for k in range(6):
		var a := TAU * k / 6.0
		var b := TAU * (k + 1) / 6.0
		sh.append(T(Vector2(14, 14), Vector2(14, 14) + Vector2(cos(a), sin(a)) * 11.0, Vector2(14, 14) + Vector2(cos(b), sin(b)) * 11.0, brass))
	sh.append(E(14, 14, 5, 5, Color("5a3d14"), false))
	sh.append(E(14, 14, 3.4, 3.4, Color("2a1c0a"), false))
	sh.append(E(10, 8, 3, 1.6, Color("f6dc9a"), false))
	_render("bolt", 28, 28, sh)


func _harpoon() -> void:
	_render("harpoon", 36, 12, [
		R(2, 5, 24, 2.4, Color("b9c2cb")),
		T(Vector2(24, 1.5), Vector2(24, 10.5), Vector2(35, 6), Color("e9eef2")),
		T(Vector2(18, 6), Vector2(24, 2), Vector2(24, 6), Color("e9eef2")),
	])


func _seaweed() -> void:
	var sh := []
	for blade in range(3):
		var bx := 8.0 + blade * 9.0
		var col := Color("2f9a6a") if blade != 1 else Color("44b37f")
		for seg in range(7):
			var off := sin(seg * 0.9 + blade) * 3.0
			sh.append(E(bx + off, 82.0 - seg * 11.0 - blade * 4.0, 4.2, 7.5, col))
	_render("seaweed", 36, 90, sh)


func _coral() -> void:
	var c := Color("f0707f")
	var sh := [R(26, 26, 8, 22, c), R(12, 16, 7, 20, c), R(42, 12, 7, 24, c), R(12, 30, 40, 7, c)]
	for p: Vector2 in [Vector2(30, 24), Vector2(15.5, 14), Vector2(45.5, 10), Vector2(22, 8), Vector2(37, 18)]:
		sh.append(E(p.x, p.y, 5.5, 5.5, c))
	sh.append(R(21, 10, 3, 22, c))
	sh.append(E(29, 22, 2, 2, Color("ffc0c8"), false))
	sh.append(E(44.5, 9, 2, 2, Color("ffc0c8"), false))
	_render("coral", 60, 50, sh)


func _bubble() -> void:
	_render("bubble", 14, 14, [
		E(7, 7, 5.6, 5.6, Color(0.85, 0.97, 1.0, 0.9), false),
		E(7, 7, 4.2, 4.2, Color(0.55, 0.85, 0.95, 0.35), false),
		E(5.4, 5.2, 1.4, 1.4, Color.WHITE, false),
	])


# ---------- đá lát lặp ----------

func _rock() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var n := 128
	var img := Image.create(n * 2, n * 2, false, Image.FORMAT_RGBA8)
	img.fill(Color("2f4046"))
	for row in range(4):
		var shift := 0.0 if row % 2 == 0 else 32.0
		for col in range(2):
			var s := rng.randf_range(-0.05, 0.05)
			var base := Color(0.40 + s, 0.52 + s, 0.50 + s)
			# Vẽ thêm bản lệch -128 để mép trái phải khớp nhau khi lát lặp.
			for wrap: float in [0.0, -128.0]:
				var x := col * 64.0 + shift + wrap + 2.0
				var y := row * 32.0 + 2.0
				_rect(img, x * 2, y * 2, 60 * 2, 28 * 2, base)
				_rect(img, x * 2, y * 2, 60 * 2, 4 * 2, base.lightened(0.18))
				_rect(img, x * 2, (y + 24) * 2, 60 * 2, 4 * 2, base.darkened(0.18))
	img.resize(n, n, Image.INTERPOLATE_LANCZOS)
	img.save_png(OUT + "rock.png")


# ---------- biển mở, nhìn từ trên xuống ----------

func _sub_top() -> void:
	# Tàu Nautilus nhìn từ trên, mũi hướng sang phải.
	var iron := Color("3e4b59")
	var brass := Color("c8913a")
	_render("sub_top", 116, 52, [
		T(Vector2(4, 12), Vector2(4, 40), Vector2(22, 26), brass),
		E(60, 26, 50, 17, iron),
		E(60, 26, 40, 9, Color("56677a"), false),
		E(52, 26, 11, 9, brass),
		E(52, 26, 6.5, 5.5, Color("ffe6a3"), false),
		E(84, 26, 4, 4, brass),
		R(26, 24.5, 14, 3, brass, false),
		T(Vector2(104, 20), Vector2(104, 32), Vector2(113, 26), brass),
	])


func _buoy() -> void:
	_render("buoy", 32, 32, [
		E(16, 16, 12, 12, Color("e23b3b")),
		E(16, 16, 8, 8, Color("ffffff"), false),
		E(16, 16, 4.5, 4.5, Color("e23b3b"), false),
		E(12, 11, 2.2, 1.6, Color("ffd0d0"), false),
	])


func _crate() -> void:
	var wood := Color("b07a3c")
	var dark := Color("7a5222")
	_render("crate", 40, 40, [
		R(5, 5, 30, 30, wood),
		R(5, 5, 30, 4, dark, false),
		R(5, 31, 30, 4, dark, false),
		R(5, 5, 4, 30, dark, false),
		R(31, 5, 4, 30, dark, false),
		T(Vector2(9, 9), Vector2(13, 9), Vector2(31, 31), dark, false),
		T(Vector2(9, 9), Vector2(31, 27), Vector2(31, 31), dark, false),
	])


func _port() -> void:
	# Bến cảng nhìn từ trên: cầu gỗ chữ T, chòi mái đỏ, cọc neo.
	var plank := Color("b98a4e")
	var dark := Color("7a5222")
	var sh := [R(20, 96, 180, 40, plank), R(92, 20, 36, 80, plank)]
	for k in range(9):
		sh.append(R(20.0 + k * 20.0, 96, 2, 40, dark, false))
	for k in range(4):
		sh.append(R(92, 20.0 + k * 20.0, 36, 2, dark, false))
	sh.append(R(132, 100, 58, 32, Color("c9453a")))
	sh.append(R(132, 114, 58, 3, Color("8a2a22"), false))
	for p: Vector2 in [Vector2(22, 98), Vector2(198, 98), Vector2(94, 22), Vector2(126, 22)]:
		sh.append(E(p.x, p.y, 5, 5, dark))
	sh.append(E(50, 116, 9, 9, Color("d09a3f")))
	sh.append(E(50, 116, 5, 5, Color("7a5222"), false))
	_render("port", 220, 150, sh)


func _boat() -> void:
	# Thuyền con của người nhờ việc, nhìn từ trên.
	var hull := Color("d8c7a0")
	_render("boat", 84, 48, [
		T(Vector2(60, 8), Vector2(60, 40), Vector2(80, 24), hull),
		R(10, 8, 52, 32, hull),
		R(14, 12, 46, 24, Color("8a6a3a"), false),
		R(30, 12, 4, 24, hull, false),
		E(46, 24, 8, 8, Color("3f7fbf")),
		E(46, 24, 4.5, 4.5, Color("f0c9a0"), false),
		R(2, 22, 12, 4, Color("7a5222")),
	])

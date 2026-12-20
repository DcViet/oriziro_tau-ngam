extends SceneTree
## Sinh hình tạm vào res://art/tam/ (họa sĩ thay bằng file cùng tên trong res://art/).
## Chạy: godot --headless --path godot --script res://tools/make_placeholders.gd

const OUT := "res://art/tam/"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_ca_nho()
	_ca_vang()
	_ca_nhim()
	_sua()
	_shark()
	_diver()
	_bolt()
	_harpoon()
	_boat()
	_rock()
	print("Đã sinh hình tạm vào ", OUT)
	quit()


func _img(w: int, h: int) -> Image:
	var i := Image.create(w, h, false, Image.FORMAT_RGBA8)
	i.fill(Color(0, 0, 0, 0))
	return i


func _save(i: Image, name: String) -> void:
	i.save_png(OUT + name + ".png")


func _ellipse(i: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(maxi(0, int(cy - ry)), mini(i.get_height(), int(cy + ry) + 1)):
		for x in range(maxi(0, int(cx - rx)), mini(i.get_width(), int(cx + rx) + 1)):
			var dx := (x + 0.5 - cx) / rx
			var dy := (y + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				i.set_pixel(x, y, c)


func _rect(i: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(maxi(0, y), mini(i.get_height(), y + h)):
		for xx in range(maxi(0, x), mini(i.get_width(), x + w)):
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


# Mọi sprite vẽ quay mặt sang phải.
func _ca_nho() -> void:
	var i := _img(40, 24)
	_tri(i, Vector2(2, 3), Vector2(2, 21), Vector2(15, 12), Color("e8743b"))
	_ellipse(i, 24, 12, 14, 9, Color("f4a259"))
	_ellipse(i, 31, 10, 2.5, 2.5, Color.WHITE)
	_ellipse(i, 32, 10, 1.2, 1.2, Color.BLACK)
	_save(i, "ca_nho")


func _ca_vang() -> void:
	var i := _img(56, 32)
	_tri(i, Vector2(2, 3), Vector2(2, 29), Vector2(20, 16), Color("d98e04"))
	_tri(i, Vector2(24, 4), Vector2(40, 4), Vector2(32, 12), Color("d98e04"))
	_ellipse(i, 34, 17, 20, 12, Color("f2c14e"))
	_ellipse(i, 44, 14, 3, 3, Color.WHITE)
	_ellipse(i, 45, 14, 1.5, 1.5, Color.BLACK)
	_save(i, "ca_vang")


func _ca_nhim() -> void:
	var i := _img(56, 40)
	for k in range(6):
		var x := 16.0 + k * 6.0
		_tri(i, Vector2(x, 10), Vector2(x + 6, 10), Vector2(x + 3, 0), Color("4e6b1f"))
		_tri(i, Vector2(x, 30), Vector2(x + 6, 30), Vector2(x + 3, 40), Color("4e6b1f"))
	_tri(i, Vector2(2, 10), Vector2(2, 30), Vector2(16, 20), Color("4e6b1f"))
	_ellipse(i, 32, 20, 20, 12, Color("7a9e3b"))
	_ellipse(i, 42, 17, 3, 3, Color.WHITE)
	_ellipse(i, 43, 17, 1.5, 1.5, Color.BLACK)
	_save(i, "ca_nhim")


func _sua() -> void:
	var i := _img(48, 56)
	for k in range(5):
		_rect(i, 8 + k * 8, 26, 4, 28, Color("a77bc4"))
	_ellipse(i, 24, 22, 22, 20, Color("c9a0dc"))
	_rect(i, 0, 22, 48, 8, Color(0, 0, 0, 0))
	_ellipse(i, 24, 22, 22, 6, Color("c9a0dc"))
	_ellipse(i, 16, 16, 2.5, 2.5, Color("3a2250"))
	_ellipse(i, 32, 16, 2.5, 2.5, Color("3a2250"))
	_save(i, "sua")


func _shark() -> void:
	var i := _img(160, 64)
	_tri(i, Vector2(2, 4), Vector2(2, 60), Vector2(36, 32), Color("55657a"))
	_tri(i, Vector2(70, 18), Vector2(100, 18), Vector2(84, 0), Color("55657a"))
	_ellipse(i, 94, 34, 62, 22, Color("6b7b8c"))
	_ellipse(i, 100, 44, 52, 11, Color("e6edf2"))
	_ellipse(i, 132, 28, 4, 4, Color.WHITE)
	_ellipse(i, 133, 28, 2, 2, Color.BLACK)
	for k in range(5):
		var x := 126.0 + k * 6.0
		_tri(i, Vector2(x, 42), Vector2(x + 5, 42), Vector2(x + 2.5, 49), Color.WHITE)
	_save(i, "shark")


func _diver() -> void:
	var i := _img(64, 64)
	_rect(i, 10, 30, 12, 4, Color("e0a100"))
	_ellipse(i, 12, 32, 10, 4, Color("e0a100"))
	_ellipse(i, 30, 32, 18, 9, Color("2f3e5c"))
	_ellipse(i, 22, 24, 6, 8, Color("8a8f98"))
	_ellipse(i, 46, 28, 9, 9, Color("f0c9a0"))
	_ellipse(i, 50, 27, 6, 5, Color("e65c8a"))
	_ellipse(i, 51, 26, 3, 2, Color("bfeaf5"))
	_rect(i, 48, 36, 16, 3, Color("c7c7c7"))
	_save(i, "diver")


func _bolt() -> void:
	var i := _img(24, 24)
	_ellipse(i, 12, 12, 11, 11, Color("9aa3ad"))
	_ellipse(i, 12, 12, 5, 5, Color(0, 0, 0, 0))
	for y in range(7, 17):
		for x in range(7, 17):
			if Vector2(x - 11.5, y - 11.5).length() <= 5.0:
				i.set_pixel(x, y, Color(0, 0, 0, 0))
	_save(i, "bolt")


func _harpoon() -> void:
	var i := _img(32, 8)
	_rect(i, 0, 3, 24, 2, Color("d8d8d8"))
	_tri(i, Vector2(22, 0), Vector2(22, 8), Vector2(32, 4), Color("f0f0f0"))
	_save(i, "harpoon")


func _boat() -> void:
	var i := _img(160, 72)
	_tri(i, Vector2(0, 40), Vector2(160, 40), Vector2(136, 68), Color("e0a100"))
	_tri(i, Vector2(0, 40), Vector2(24, 68), Vector2(136, 68), Color("e0a100"))
	_rect(i, 50, 14, 56, 26, Color("f2c14e"))
	_rect(i, 60, 20, 14, 12, Color("bfeaf5"))
	_rect(i, 84, 20, 14, 12, Color("bfeaf5"))
	_rect(i, 76, 2, 4, 12, Color("c7c7c7"))
	_save(i, "boat")


func _rock() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var i := _img(128, 128)
	for cy in range(8):
		for cx in range(8):
			var s := rng.randf_range(-0.07, 0.07)
			_rect(i, cx * 16, cy * 16, 16, 16, Color(0.36 + s, 0.45 + s, 0.40 + s))
	_save(i, "rock")

extends Control
## Hub chung: mặt cắt tàu Nautilus. Từ đây chọn điểm lặn, nâng cấp, xem bộ sưu tầm, rồi xuống biển.
## Hình nền là hình tạm vẽ bằng khối màu; họa sĩ thay bằng res://art/hub_nautilus.png (540x960).

const W := 540.0
const ROOMS := [
	{"id": "map", "text": "Bản đồ biển", "color": "2f6f8f", "rect": Rect2(50, 215, 215, 170)},
	{"id": "shop", "text": "Xưởng máy", "color": "8f6a2f", "rect": Rect2(275, 215, 215, 170)},
	{"id": "lib", "text": "Thư viện\ncủa Conseil", "color": "5c4a8f", "rect": Rect2(50, 395, 215, 170)},
	{"id": "nemo", "text": "Phòng\nthuyền trưởng", "color": "8f3f4a", "rect": Rect2(275, 395, 215, 170)},
]

var status: Label
var go_btn: Button
var go_sub: Label
var overlay: Control
var panel_title: Label
var panel_body: VBoxContainer


func _ready() -> void:
	Progress.ensure_loaded()
	theme = UiTheme.make()
	status = _label(Rect2(0, 14, W, 40), 24, HORIZONTAL_ALIGNMENT_CENTER)
	_label(Rect2(0, 60, W, 60), 44, HORIZONTAL_ALIGNMENT_CENTER).text = "Nautilus"
	_label(Rect2(30, 122, W - 60, 60), 17, HORIZONTAL_ALIGNMENT_CENTER).text = "Lặn, bắt sinh vật biển, bán lấy vàng, mở vùng biển mới."
	for r in ROOMS:
		var b := _button(r.text, r.rect, 24, Color(r.color))
		b.pressed.connect(_open_panel.bind(r.id))
	go_btn = _button("Xuống biển", Rect2(40, 690, W - 80, 90), 34, UiTheme.BRASS)
	go_btn.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/dive.tscn"))
	go_sub = _label(Rect2(0, 790, W, 40), 20, HORIZONTAL_ALIGNMENT_CENTER)
	_build_overlay()
	_refresh()


func _draw() -> void:
	var bg := Art.tex("hub_nautilus")
	if bg:
		draw_texture_rect(bg, Rect2(0, 0, W, 960), false)
		return
	var strips := 48
	for k in range(strips):
		draw_rect(Rect2(0, k * 20.0, W, 21.0), Color("1fa9cf").lerp(Color("041a33"), float(k) / strips))
	for k in range(4):
		var x := 120.0 + k * 130.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 60, 0), Vector2(x - 90, 960), Vector2(x - 220, 960)]), Color(1, 1, 1, 0.05))
	draw_style_box(UiTheme.box(Color("24313f"), UiTheme.BRASS, 110, 8, 0), Rect2(16, 185, W - 32, 396))
	for k in range(11):
		var rx := 130.0 + k * 28.0
		draw_circle(Vector2(rx, 199), 3.5, UiTheme.BRASS_DARK)
		draw_circle(Vector2(rx, 567), 3.5, UiTheme.BRASS_DARK)
	draw_rect(Rect2(0, 880, W, 80), Color("0b2230"))
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for k in range(9):
		var tex := Art.tex("seaweed" if r.randf() < 0.6 else "coral")
		if tex:
			draw_texture(tex, Vector2(20.0 + k * 58.0, 886.0 - tex.get_height()))


func _refresh() -> void:
	status.text = "Vàng %d        Sâu nhất %d m" % [Progress.coins, Progress.best_depth]
	go_sub.text = "Điểm lặn: %s" % Sites.LIST[Progress.current_site].name


func _label(rect: Rect2, size: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = rect.position
	l.size = rect.size
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _button(text: String, rect: Rect2, size: int, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size", size)
	if color != UiTheme.BRASS:
		for st in ["normal", "hover", "pressed"]:
			var bgc := color.lightened(0.15) if st == "hover" else (color.darkened(0.2) if st == "pressed" else color)
			b.add_theme_stylebox_override(st, UiTheme.box(bgc, UiTheme.BRASS, 18, 4, 8))
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(c, UiTheme.PAPER)
	add_child(b)
	return b


# ---------- Bảng phủ ----------

func _build_overlay() -> void:
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(30, 80)
	panel.size = Vector2(W - 60, 800)
	overlay.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	panel_title = Label.new()
	panel_title.add_theme_font_size_override("font_size", 32)
	panel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(panel_title)
	panel_body = VBoxContainer.new()
	panel_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_body.add_theme_constant_override("separation", 8)
	col.add_child(panel_body)
	var close := Button.new()
	close.text = "Đóng"
	close.custom_minimum_size = Vector2(0, 56)
	close.add_theme_font_size_override("font_size", 24)
	close.pressed.connect(func() -> void:
		overlay.visible = false
		_refresh())
	col.add_child(close)


func _row_button(text: String, enabled: bool, on_press: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 21)
	if enabled:
		b.pressed.connect(on_press)
	panel_body.add_child(b)


func _open_panel(kind: String) -> void:
	overlay.visible = true
	for ch in panel_body.get_children():
		ch.queue_free()
	match kind:
		"map":
			panel_title.text = "Bản đồ biển"
			panel_body.add_child(_text("Vàng: %d" % Progress.coins, 22))
			for i in range(Sites.LIST.size()):
				var s: Dictionary = Sites.LIST[i]
				if not Sites.playable(i):
					_row_button("%s  (sắp có)" % s.name, false, Callable())
				elif Progress.site_open(i):
					var mark := "▶ " if i == Progress.current_site else ""
					_row_button("%s%s  (sâu %d m)" % [mark, s.name, int(s.depth)], true, func() -> void:
						Progress.current_site = i
						Progress.save_game()
						overlay.visible = false
						_refresh())
				else:
					_row_button("Mở %s: %d vàng" % [s.name, int(s.cost)], Progress.coins >= int(s.cost), func() -> void:
						Progress.buy_site(i)
						_open_panel("map"))
		"shop":
			panel_title.text = "Xưởng máy"
			panel_body.add_child(_text("Vàng: %d" % Progress.coins, 22))
			for key in Progress.UPGRADES:
				var u: Dictionary = Progress.UPGRADES[key]
				panel_body.add_child(_text("%s  (cấp %d/%d): %s" % [u.name, Progress.level(key), Progress.MAX_LEVEL, u.desc], 19))
				var cost := Progress.cost(key)
				if cost < 0:
					_row_button("Tối đa", false, Callable())
				else:
					_row_button("Nâng cấp: %d vàng" % cost, Progress.coins >= cost, func() -> void:
						Progress.buy(key)
						_open_panel("shop"))
		"lib":
			var s: Dictionary = Sites.LIST[Progress.current_site]
			panel_title.text = "Thư viện của Conseil"
			var found := 0
			for sp in s.species:
				if Progress.collection.has(sp.id):
					found += 1
			panel_body.add_child(_text("%s: đã gặp %d/%d loài" % [s.name, found, s.species.size()], 21))
			for sp in s.species:
				var e: Dictionary = Progress.collection.get(sp.id, {})
				if e.is_empty():
					panel_body.add_child(_text("???  (từ %d m)" % int(sp.min_m), 22))
				else:
					panel_body.add_child(_text("%s\n   %d con, kỷ lục %.1f kg" % [sp.label, int(e.n), float(e.best)], 22))
		"nemo":
			var s: Dictionary = Sites.LIST[Progress.current_site]
			panel_title.text = "Thuyền trưởng Nemo"
			panel_body.add_child(_text(str(s.name), 26))
			panel_body.add_child(_text(str(s.brief), 22))
			panel_body.add_child(_text("Bắn lao trúng rồi GIỮ nút để kéo về. Khi con vật vùng vẫy thì THẢ ra, kẻo đứt dây. Mang túi về tàu để bán; kiệt sức giữa chừng thì mất nửa túi.", 19))


func _text(s: String, size: int) -> Label:
	var l := Label.new()
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	return l

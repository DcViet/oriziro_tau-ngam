# Tàu Ngầm

Game phiêu lưu sưu tầm sinh vật biển của **Oriziro Studio** ([orizirostudio.com](https://orizirostudio.com)). Lái tàu Nautilus trên biển mở, tìm bóng sinh vật dưới nước, thả thợ lặn xuống bắt, chở về cảng bán, nhận việc, nâng đồ nghề và mở vùng biển mới. Bối cảnh theo "Hai vạn dặm dưới đáy biển" của Jules Verne. Thiết kế: [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md).

Godot 4.7, GDScript, GL Compatibility, **2D nhìn từ trên xuống, màn hình dọc 540x960**.

## Cách chơi

1. **Lái tàu** bằng cần ảo (máy tính: WASD hoặc mũi tên). Bóng tối dưới nước là sinh vật; bóng càng to càng hiếm.
2. **Dừng tàu**, bấm **THẢ LẶN** (Space hoặc J), rồi chạm vào một điểm trong vòng tròn quanh tàu. Thả gần bóng để dụ nó tới; thả trúng nó thì nó bơi mất. Không có bóng nào gần thì chờ, sẽ có thứ gì đó tìm tới, kể cả đồ vớt.
3. **Canh phao**: phao nhấp nháy thì khoan, giật sớm con vật sẽ sợ. Phao **chìm hẳn và tỏa sóng** thì bấm **LAO** ngay, chậm là nó nhả ra.
4. Con thường bắt được luôn. Con **hiếm** phải **giằng co**: giữ nút thì thanh dài ra, thả thì ngắn lại; giữ đầu thanh trong ô xanh đang trôi cho tới khi kéo về. Ra ngoài ô lâu thì đứt dây.
5. Khoang chứa có giới hạn. Về **cảng** để bán, nâng cấp ở Xưởng máy, xem Thư viện của Conseil, và mở vùng biển mới ở Hải trình.
6. Ghé **thuyền con** gần cảng để nhận việc: giao đủ hàng trong khoang thì được thưởng vàng.
7. Lái qua **thùng trôi** để nhặt vàng.

Hiện có 3 vùng biển: Đảo Crespo (mở sẵn), Vanikoro (2000 vàng), Biển Ngọc Trai (6000 vàng). Mỗi vùng 3 khu, 6 loài, 2 loại đồ vớt và 3 nhiệm vụ.

```
godot --path godot
```

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| `godot/scripts/regions.gd` | Dữ liệu vùng biển: khu, đảo, bảng loài, nhiệm vụ; cân và định giá con bắt được |
| `godot/scripts/bite_sim.gd` | Luật canh phao: nhấp nháy, chìm, giật sớm, giật trễ |
| `godot/scripts/fight_sim.gd` | Luật giằng co: thanh, ô đích, độ căng dây |
| `godot/scripts/progress.gd` | Vàng, khoang chứa, đồ nghề, vùng đã mở, sổ loài, nhiệm vụ; lưu `user://tau_ngam.json` |
| `godot/scripts/sea_view.gd` | Cảnh chơi: biển, tàu, bóng sinh vật, thả lặn, HUD, cảng, người nhờ việc |
| `godot/scripts/joystick.gd`, `hold_button.gd` | Cần ảo và nút giữ, nhận cảm ứng đa điểm |
| `godot/scripts/ui_theme.gd` | Giao diện tạm (sắt tối, viền đồng thau) |
| `godot/scripts/art.gd` | Nạp hình theo tên |
| `godot/art/` | Hình của họa sĩ (thắng hình tạm cùng tên) |
| `godot/art/tam/` | **Hình tạm** của dự án, sinh bằng `godot/tools/make_placeholders.gd` |
| `godot/tests/` | Test logic |

## Thay hình tạm

Họa sĩ bỏ PNG cùng tên vào `godot/art/`, không cần sửa code:

- Nhìn từ trên xuống: `sub_top.png` (tàu, mũi sang phải), `buoy.png`, `crate.png`, `port.png`, `boat.png` (thuyền người nhờ việc).
- Sinh vật (mặt sang phải, cũng dùng làm bóng dưới nước và biểu tượng): `ca_nho.png`, `ca_vang.png`, `ca_nhim.png`, `sua.png`, `shark.png`.
- Khác: `diver.png`, `bolt.png` (biểu tượng vàng), `rock.png` (viền bản đồ, lát lặp).

Hiện 24 loại dùng chung vài hình và nhuộm màu khác nhau (`tint` trong `regions.gd`). Khi có hình riêng cho từng loài, đổi `tex` của loài đó và bỏ `tint`.

## Lệnh

```
godot --headless --path godot --script res://tests/test_rules.gd
godot --headless --path godot --script res://tests/test_progress.gd
godot --headless --path godot --script res://tools/make_placeholders.gd
```

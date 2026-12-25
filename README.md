# Tàu Ngầm

Game phiêu lưu lặn biển của **Oriziro Studio** ([orizirostudio.com](https://orizirostudio.com)): lặn xuống, bắt sinh vật biển, bán lấy vàng, nâng cấp đồ lặn và mở vùng biển mới. Bối cảnh theo "Hai vạn dặm dưới đáy biển" của Jules Verne. Thiết kế: [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md).

Godot 4.7, GDScript, GL Compatibility, **2D màn hình dọc 540x960**.

## Vòng chơi

1. **Hub Nautilus**: chọn điểm lặn ở Bản đồ biển, nâng cấp ở Xưởng máy, xem loài đã bắt ở Thư viện của Conseil.
2. **Xuống biển**: bơi bằng cần ảo (máy tính: WASD hoặc mũi tên). Bấm nút **LAO** (Space hoặc J) để bắn lao vào con gần nhất.
3. **Giằng co**: trúng lao thì **giữ** nút để kéo con vật về; khi nó vùng vẫy thì **thả** ra, kẻo dây căng quá mà đứt. Không kéo thì nó sổng mất.
4. **Về tàu**: túi đựng có giới hạn; O2 cạn dần theo độ sâu, hết O2 thì mất máu. Lên tàu an toàn thì bán cả túi; kiệt sức thì mất nửa túi.
5. **Tiêu vàng**: nâng bình O2, vây bơi, dây lao, túi đựng (mỗi loại 5 cấp) và mở điểm lặn mới.

Mỗi con bắt được có cân nặng và 1 đến 3 sao; con nặng, nhiều sao bán đắt hơn. Mỗi điểm lặn có 5 loài riêng theo độ sâu, loài cuối là cá mập cần dây lao cấp cao mới kéo nổi. Hiện có 3 điểm lặn chơi được: Đảo Crespo (mở sẵn), Vanikoro (400 vàng), Biển Ngọc Trai (1500 vàng).

```
godot --path godot
```

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| `godot/scripts/sites.gd` | Dữ liệu điểm lặn và bảng loài (độ sâu, độ khó, cân nặng, giá) |
| `godot/scripts/dive_sim.gd` | Luật lượt lặn: O2, máu, túi đựng, cân và định giá con bắt được |
| `godot/scripts/catch_sim.gd` | Luật giằng co: kéo, độ căng dây, vùng vẫy |
| `godot/scripts/progress.gd` | Vàng, nâng cấp, điểm lặn đã mở, bộ sưu tầm; lưu `user://tau_ngam.json` |
| `godot/scripts/dive_view.gd` | Màn lặn: thế giới, sinh vật, bắn lao, HUD |
| `godot/scripts/hub_view.gd` | Hub Nautilus |
| `godot/scripts/joystick.gd`, `hold_button.gd` | Cần ảo và nút giữ, nhận cảm ứng đa điểm |
| `godot/scripts/ui_theme.gd` | Giao diện tạm kiểu Nautilus (sắt tối, viền đồng thau) |
| `godot/scripts/art.gd` | Nạp hình theo tên |
| `godot/art/` | Hình của họa sĩ (thắng hình tạm cùng tên) |
| `godot/art/tam/` | **Hình tạm** của dự án, sinh bằng `godot/tools/make_placeholders.gd` |
| `godot/tests/` | Test logic |

## Thay hình tạm

Họa sĩ bỏ PNG cùng tên vào `godot/art/`: `diver.png`, `ca_nho.png`, `ca_vang.png`, `ca_nhim.png`, `sua.png`, `shark.png`, `nautilus.png`, `harpoon.png`, `bolt.png`, `seaweed.png`, `coral.png`, `bubble.png`, `rock.png`, `hub_nautilus.png` (nền hub 540x960). Không cần sửa code. Sprite sinh vật quay mặt sang **phải**.

Hiện 15 loài dùng chung 5 hình và nhuộm màu khác nhau (`tint` trong `sites.gd`). Khi có hình riêng cho từng loài, đổi `tex` của loài đó và bỏ `tint`.

## Lệnh

```
godot --headless --path godot --script res://tests/test_dive_sim.gd
godot --headless --path godot --script res://tests/test_catch_sim.gd
godot --headless --path godot --script res://tests/test_progress.gd
godot --headless --path godot --script res://tools/make_placeholders.gd
```

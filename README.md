# Tàu Ngầm

Game lặn săn cá của **Oriziro Studio** ([orizirostudio.com](https://orizirostudio.com)), cốt truyện theo "Hai vạn dặm dưới đáy biển" (xem [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md)).

Godot 4.7, GDScript, GL Compatibility, **2D màn hình dọc 540x960**.

## Chơi

Từ thuyền lặn xuống, bơi bằng cần ảo (máy tính: WASD hoặc mũi tên). Súng lao tự bắn con gần nhất trong tầm. O2 cạn dần theo độ sâu; hết O2 thì mất máu. Lên mặt nước (sau khi đã xuống ít nhất 8 m) thì giữ hết cá và ốc vít; chết thì mất một nửa. Thước độ sâu bên trái chỉ mốc từng loài: cá nhỏ, cá vàng, cá nhím (gây đau), sứa (gây đau), cá mập (đuổi theo).

```
godot --path godot
```

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| `godot/scripts/dive_sim.gd` | Luật lượt lặn (O2, máu, loài cá, kết thúc), không dính node |
| `godot/scripts/dive_view.gd` | Màn lặn: thế giới, cá, súng lao, HUD |
| `godot/scripts/joystick.gd` | Cần điều khiển ảo |
| `godot/scripts/art.gd` | Nạp hình theo tên |
| `godot/art/` | Hình của họa sĩ (thắng hình tạm cùng tên) |
| `godot/art/tam/` | **Hình tạm** sinh bằng code, chờ họa sĩ thay |
| `godot/tools/make_placeholders.gd` | Sinh lại hình tạm |
| `godot/tests/` | Test logic |

## Thay hình tạm

Họa sĩ chỉ cần bỏ PNG cùng tên vào `godot/art/` (ví dụ `diver.png`, `ca_vang.png`, `shark.png`, `rock.png`, `boat.png`, `bolt.png`, `harpoon.png`, `ca_nho.png`, `ca_nhim.png`, `sua.png`). Không cần sửa code. Sprite sinh vật quay mặt sang **phải**.

## Lệnh

```
godot --headless --path godot --script res://tests/test_dive_sim.gd
godot --headless --path godot --script res://tools/make_placeholders.gd
```

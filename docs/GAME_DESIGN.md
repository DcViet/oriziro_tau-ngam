# Thiết kế: Tàu Ngầm (theo "Hai vạn dặm dưới đáy biển")

Nguồn cảm hứng: tiểu thuyết của Jules Verne (1870, đã hết bản quyền). Game bám theo chuyến đi của tàu **Nautilus** do thuyền trưởng **Nemo** chỉ huy, kể qua mắt giáo sư **Aronnax**, cùng người hầu **Conseil** và thợ lao cá **Ned Land**.

## Vòng chơi (đã có prototype)
Mỗi màn là một chuyến lặn từ Nautilus xuống đáy biển: bơi, bắn cá bằng súng lao, giữ O2 và máu, lên lại tàu. Thu cá và ốc vít (vật liệu) để nâng cấp.

## Đề xuất ánh xạ chương sách thành màn lặn
Đây là bản nháp để chốt, chưa làm.

| Màn | Khung truyện | Ý tưởng màn lặn |
|---|---|---|
| 1 | Cuộc săn "quái vật biển", lên tàu Nautilus | Làm quen: bơi, bắn, lên tàu (prototype hiện tại) |
| 2 | Rừng đảo Crespo, đi bộ dưới đáy | Rừng tảo, săn thú dưới nước, cá mập |
| 3 | Vùng san hô, đảo Vanikoro | Hang san hô, đá chặn đường, bí ẩn tàu đắm |
| 4 | Cuộc tấn công của người bản xứ ở eo Torres | Phòng thủ khi lặn, nhiều kẻ địch |
| 5 | Biển Ngọc trai, cá mập | Mò ngọc trai, cá mập đuổi |
| 6 | Đường hầm Ả Rập, đi dưới kênh | Hang hẹp, dòng chảy |
| 7 | Atlantis | Khám phá đền đài chìm, không bắn cá |
| 8 | Cực Nam, kẹt trong băng | O2 khan hiếm, mở lối qua băng |
| 9 | Bạch tuộc khổng lồ | Boss |
| 10 | Maelstrom (kết) | Thoát khỏi xoáy nước |

## Nhân vật
- **Aronnax**: nhân vật chính, thợ lặn do người chơi điều khiển.
- **Ned Land**: bắn lao giỏi, mở khóa súng lao mạnh hơn.
- **Conseil**: phân loại cá (bộ sưu tập loài).
- **Nemo**: thuyền trưởng, giao nhiệm vụ.

## Kỹ thuật & hình
- Godot 4.7, 2D dọc 540x960. Luật nằm trong `godot/scripts/dive_sim.gd`.
- Hình do họa sĩ cấp; hiện dùng hình tạm `godot/art/tam/`, thay bằng PNG cùng tên trong `godot/art/`.

## Hub chung: tàu Nautilus
Màn chính của game. Mọi chương đều xuất phát và quay về đây.
- **Bản đồ biển**: chọn chương (danh sách trong `chapters.gd`; chương chưa làm hiện "sắp có").
- **Xưởng máy**: nâng cấp bằng ốc vít: bình O2 (+20 O2), vây bơi (+8% tốc độ), súng lao (bắn nhanh hơn 10%), mỗi loại tối đa cấp 5.
- **Thư viện của Conseil**: loài đã bắt mang lên tàu an toàn (loài chưa gặp hiện "???").
- **Phòng thuyền trưởng**: lời giao nhiệm vụ của chương đang chọn.
- **Xuống biển**: vào màn lặn của chương đang chọn.
Nền hub hiện là khối màu tạm; họa sĩ thay bằng `godot/art/hub_nautilus.png`. Nút phòng có thể dời theo tranh sau khi có hình.

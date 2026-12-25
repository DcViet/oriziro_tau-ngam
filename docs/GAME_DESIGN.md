# Thiết kế: Tàu Ngầm

Game phiêu lưu sưu tầm dưới biển, cùng dòng với các game câu cá phiêu lưu trên di động, nhưng người chơi **lặn** thay vì câu. Tên, nhân vật, hình ảnh, vùng biển và số liệu đều là của riêng dự án.

Bối cảnh lấy từ "Hai vạn dặm dưới đáy biển" (Jules Verne, 1870, đã thuộc phạm vi công cộng): tàu **Nautilus** của thuyền trưởng **Nemo**, giáo sư **Aronnax** (người chơi), **Conseil** (ghi chép loài), **Ned Land** (thợ lao).

## Vòng chơi chính

Lặn → bắn lao → giằng co → cho vào túi → về tàu bán → nâng cấp, mở vùng mới → lặn sâu hơn.

| Thành phần của thể loại | Trong Tàu Ngầm |
|---|---|
| Đến một điểm, thả câu | Rời Nautilus, bơi tự do trong cột nước cuộn dọc |
| Cá cắn câu, kéo cá | Bắn lao trúng rồi giằng co: giữ để kéo, thả khi con vật vùng vẫy |
| Cá có cân nặng, độ hiếm | Mỗi con có kg và 1 đến 3 sao, quyết định giá bán |
| Bán cá lấy tiền | Về tàu an toàn thì bán cả túi lấy vàng |
| Mua cần, dây, mồi tốt hơn | Nâng bình O2, vây bơi, dây lao, túi đựng |
| Mở địa điểm mới | Mua điểm lặn mới trên Bản đồ biển |
| Sổ sưu tầm theo vùng | Thư viện của Conseil: số con và kỷ lục kg từng loài |
| Sinh vật lớn, huyền thoại | Cá mập ở đáy mỗi điểm; cần dây lao cấp cao |

Khác với câu cá: có rủi ro. O2 cạn theo độ sâu, vài loài chạm vào mất máu, cá mập đuổi theo, và kiệt sức giữa chừng thì mất nửa túi. Lặn sâu được loài đắt hơn nhưng đường về dài hơn.

## Giằng co (`catch_sim.gd`)

- Thanh **Kéo** bắt đầu ở 30%. Đầy thì bắt được, về 0 thì sổng.
- Thanh **Dây** là độ căng. Đầy thì đứt dây.
- Con vật luân phiên yên và **vùng vẫy**. Giữ nút lúc yên: kéo nhanh, dây căng chậm. Giữ lúc vùng vẫy: kéo chậm, dây căng rất nhanh. Thả ra: dây chùng lại nhưng con vật lùi dần.
- `power` của loài quyết định nó vùng vẫy dày và mạnh cỡ nào. Dây lao cấp cao kéo nhanh hơn và căng chậm hơn.

## Điểm lặn (`sites.gd`)

| Điểm | Giá mở | Sâu | Loài cuối |
|---|---|---|---|
| Đảo Crespo | mở sẵn | 120 m | Cá mập rạn |
| Vanikoro | 400 vàng | 180 m | Cá mập hổ |
| Biển Ngọc Trai | 1500 vàng | 250 m | Cá mập trắng lớn |
| Đường hầm Ả Rập, Atlantis, Cực Nam | sắp có | | |

Mỗi điểm 5 loài, xuất hiện từ độ sâu riêng (mốc trên thước đo bên trái màn lặn).

## Việc tiếp theo (chưa làm)

- Nhiệm vụ từ Nemo, Ned Land, Conseil (bắt N con loài X, đạt kỷ lục, xuống tới độ sâu).
- Vật trục vớt dưới đáy (rương, đồ tàu đắm) và rác biển để dọn.
- Sinh vật huyền thoại theo truyện (bạch tuộc khổng lồ) làm trùm.
- Thưởng hằng ngày, tiền quý, bể nuôi trên tàu.
- Âm thanh, hoạt hình sprite, hình riêng cho từng loài.

## Hình ảnh

Hình do họa sĩ cấp. Hiện dùng bộ hình tạm của dự án trong `godot/art/tam/`; thay bằng PNG cùng tên trong `godot/art/`.

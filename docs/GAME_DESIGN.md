# Thiết kế: Tàu Ngầm

Game phiêu lưu sưu tầm trên biển mở, cùng dòng với các game câu cá phiêu lưu trên di động, nhưng thay cần câu bằng **thợ lặn và súng lao**. Vòng chơi theo khuôn của thể loại; tên, nhân vật, hình ảnh, vùng biển, loài và số liệu đều là của riêng dự án.

Bối cảnh lấy từ "Hai vạn dặm dưới đáy biển" (Jules Verne, 1870, đã thuộc phạm vi công cộng): tàu **Nautilus**, thuyền trưởng **Nemo**, giáo sư **Aronnax** (người chơi), **Conseil**, **Ned Land**.

## Vòng chơi

Lái tàu → thấy bóng → dừng, thả lặn → canh phao → giật lao → (giằng co nếu hiếm) → khoang chứa → về cảng bán → nâng cấp, nhận việc, mở vùng mới.

| Khuôn của thể loại | Trong Tàu Ngầm |
|---|---|
| Lái thuyền tự do trên bản đồ, cần ảo | Lái Nautilus trên biển nhìn từ trên xuống |
| Bóng cá dưới nước, bóng to là cá hiếm | Bóng sinh vật theo từng khu; to là hiếm |
| Dừng thuyền, quăng câu vào vòng tròn | Dừng tàu, thả thợ lặn (phao đánh dấu) vào vòng tròn |
| Quăng gần bóng để dụ, quăng trúng thì cá chạy | Giống vậy |
| Quăng rồi chờ ở chỗ không có bóng | Chờ: loài ngẫu nhiên của khu tìm tới, kể cả đồ vớt |
| Phao nhấp nháy rồi chìm, giật đúng lúc | Giống vậy; con hiếm cho ít thời gian hơn |
| Cá thường kéo lên luôn, cá hiếm phải giữ thanh trong ô | Giống vậy (giằng co) |
| Rác vớt lên, dùng cho nhiệm vụ hoặc bán | Đồ vớt: bánh răng, thùng gỗ, rương, đèn đồng... |
| Bán ở cảng, mua cần tốt hơn | Bán ở cảng; nâng súng lao, khoang chứa, động cơ, máy dò |
| Thuyền NPC giao nhiệm vụ | Thuyền con của Ned Land, Conseil, Nemo |
| Thùng trôi nhặt tiền | Thùng trôi |
| Mở đảo mới bằng tiền | Mở vùng biển mới ở Hải trình |
| Sổ loài theo đảo | Thư viện của Conseil |

## Luật chi tiết

- **Canh phao** (`bite_sim.gd`): mỗi loài có số lần nhấp nháy (0 đến 5), mỗi lần 0,55 giây. Sau đó phao chìm; được giật trong 1 giây (hiếm 0,85, cực hiếm 0,7).
- **Giằng co** (`fight_sim.gd`): ô đích trôi qua lại; đầu thanh trong ô thì tiến độ tăng và dây chùng dần, ngoài ô thì dây căng. Con cực hiếm có ô hẹp hơn, trôi nhanh hơn. Súng lao cấp cao kéo nhanh hơn và dây căng chậm hơn.
- **Giá trị**: cân nặng ngẫu nhiên trong khoảng của loài; nặng hơn nửa khoảng là 2 sao (giá x1,5), trên 85% là 3 sao (x2,5).
- **Khoang chứa**: 8 chỗ, mỗi cấp thêm 4. Con bắt được ghi sổ ngay; khoang được lưu giữa các lần chơi.

## Vùng biển (`regions.gd`)

| Vùng | Giá mở | Khu | Người nhờ việc |
|---|---|---|---|
| Đảo Crespo | mở sẵn | Vịnh Cảng, Rừng Tảo, Vực Tối | Ned Land |
| Vanikoro | 2000 | Bãi Tàu Đắm, Rạn San Hô, Khe Sâu | Conseil |
| Biển Ngọc Trai | 6000 | Bãi Trai, Đồng Cỏ Biển, Hố Đen | Thuyền trưởng Nemo |

## Chưa làm

- Mồi và nhiều kiểu thả (thả rồi kéo, lưới để qua đêm).
- Quái vật biển của từng vùng (cần mồi riêng), ngày đêm, loài theo giờ.
- Nhiệm vụ hằng ngày, thành tựu, tiền quý, bể nuôi, xây cảng.
- Người chơi khác trên cùng bản đồ.
- Âm thanh, hoạt hình, hình riêng cho từng loài.

## Hình ảnh

Hình do họa sĩ cấp. Hiện dùng bộ hình tạm của dự án trong `godot/art/tam/`; thay bằng PNG cùng tên trong `godot/art/`.

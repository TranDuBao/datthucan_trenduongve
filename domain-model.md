# DOMAIN MODEL (DOMAIN CLASS DIAGRAM) — HỆ THỐNG FOODROUTE

> Tài liệu này được rà soát trực tiếp từ toàn bộ source code dự án (`backend/src/models/`, `backend/database/`, `backend/src/migrations/`, `mobile/lib/models/`, `mobile/lib/model/`, `mobile/lib/services/`).

---

## GIAI ĐOẠN 1: KIỂM KÊ TOÀN BỘ ENTITY

- **Tổng số Entity TypeORM (`@Entity`) tìm được trong `backend/src/models/`:** **37 entity**.
- **Số entity bị loại khỏi Domain Model:** **0** (tất cả 37 entity đều phục vụ nghiệp vụ hoặc quản trị/cấu hình hệ thống; không có entity kỹ thuật dạng `migrations` hay `sessions` trong `models/`).

### Bảng kiểm kê Entity (37 Entity)

| STT | Tên bảng DB | Tên class Entity | Đường dẫn file | Số cột | Module nghiệp vụ |
|---:|---|---|---|---:|---|
| 1 | `taikhoan` | `TaiKhoanModel` | `backend/src/models/tai_khoan_model.ts` | 11 | Tài khoản & Xác thực |
| 2 | `khachhang` | `KhachHangModel` | `backend/src/models/khach_hang_model.ts` | 8 | Tài khoản & Khách hàng |
| 3 | `ma_xac_thuc_otp` | `OtpModel` | `backend/src/models/otp_model.ts` | 7 | Tài khoản & Xác thực |
| 4 | `device_tokens` | `DeviceTokenModel` | `backend/src/models/device_token_model.ts` | 8 | Thông báo & Thiết bị |
| 5 | `nhatkyhoatdong` | `NhatKyHoatDongModel` | `backend/src/models/nhat_ky_hoat_dong_model.ts` | 16 | Nhật ký hệ thống (Audit Log) |
| 6 | `cuahang` | `CuaHangModel` | `backend/src/models/cua_hang_model.ts` | 28 | Cửa hàng & Đối tác |
| 7 | `nhanvien` | `NhanVienModel` | `backend/src/models/nhan_vien_model.ts` | 5 | Cửa hàng & Nhân viên |
| 8 | `loai_hinh_quan` | `LoaiHinhQuanModel` | `backend/src/models/loai_hinh_quan_model.ts` | 8 | Cửa hàng & Danh mục loại hình |
| 9 | `dondangkycuahang` | `DonDangKyCuaHangModel` | `backend/src/models/don_dang_ky_cua_hang_model.ts` | 26 | Đăng ký mở cửa hàng |
| 10 | `dieu_khoan_chinh_sach` | `DieuKhoanChinhSachModel` | `backend/src/models/dieu_khoan_chinh_sach_model.ts` | 11 | Pháp lý & Điều khoản |
| 11 | `danhmuc` | `DanhMucModel` | `backend/src/models/danh_muc_model.ts` | 5 | Thực đơn & Món ăn |
| 12 | `monan` | `MonAnModel` | `backend/src/models/mon_an_model.ts` | 14 | Thực đơn & Món ăn |
| 13 | `monan_danhmuc` | `MonAnDanhMucModel` | `backend/src/models/mon_an_danh_muc_model.ts` | 3 | Thực đơn & Món ăn (Trung gian N-N) |
| 14 | `giohang` | `GioHangModel` | `backend/src/models/gio_hang_model.ts` | 2 | Giỏ hàng |
| 15 | `chitietgiohang` | `ChiTietGioHangModel` | `backend/src/models/chi_tiet_gio_hang_model.ts` | 4 | Giỏ hàng |
| 16 | `ban` | `BanModel` | `backend/src/models/ban_model.ts` | 5 | Đặt bàn & Quản lý bàn |
| 17 | `datban` | `DatBanModel` | `backend/src/models/dat_ban_model.ts` | 14 | Đặt bàn & Quản lý bàn |
| 18 | `thongke` | `ThongKeModel` | `backend/src/models/thong_ke_model.ts` | 7 | Thống kê cửa hàng |
| 19 | `donhang` | `DonHangModel` | `backend/src/models/don_hang_model.ts` | 12 | Đơn hàng Pre-order |
| 20 | `chitietdonhang` | `ChiTietDonHangModel` | `backend/src/models/chi_tiet_don_hang_model.ts` | 8 | Đơn hàng Pre-order |
| 21 | `thanhtoan` | `ThanhToanModel` | `backend/src/models/thanh_toan_model.ts` | 9 | Thanh toán |
| 22 | `hoantien` | `HoanTienModel` | `backend/src/models/hoan_tien_model.ts` | 19 | Hoàn tiền & Khiếu nại |
| 23 | `voucher` | `VoucherModel` | `backend/src/models/voucher_model.ts` | 15 | Voucher & Khuyến mãi |
| 24 | `khachhang_voucher` | `KhachHangVoucherModel` | `backend/src/models/khach_hang_voucher_model.ts` | 4 | Voucher & Khuyến mãi (Ví voucher) |
| 25 | `danhgia` | `DanhGiaModel` | `backend/src/models/danh_gia_model.ts` | 14 | Đánh giá đơn hàng |
| 26 | `danhgia_mon` | `DanhGiaMonModel` | `backend/src/models/danh_gia_mon_model.ts` | 5 | Đánh giá từng món |
| 27 | `notifications` | `NotificationModel` | `backend/src/models/notification_model.ts` | 19 | Thông báo |
| 28 | `user_notifications` | `UserNotificationModel` | `backend/src/models/user_notification_model.ts` | 6 | Thông báo (Trạng thái đọc) |
| 29 | `banner` | `BannerModel` | `backend/src/models/banner_model.ts` | 10 | Quảng cáo & Cấu hình hệ thống |
| 30 | `app_versions` | `AppVersionModel` | `backend/src/models/app_version_model.ts` | 7 | Cấu hình phiên bản App |
| 31 | `thong_tin_he_thong` | `ThongTinHeThongModel` | `backend/src/models/thong_tin_he_thong_model.ts` | 22 | Thông tin hệ thống (About Us) |
| 32 | `ho_tro_cau_hinh` | `SupportConfigModel` | `backend/src/models/support_config_model.ts` | 5 | Hỗ trợ khách hàng |
| 33 | `ho_tro_faq_nhom` | `SupportFaqGroupModel` | `backend/src/models/support_faq_group_model.ts` | 5 | Hỗ trợ khách hàng (FAQ) |
| 34 | `ho_tro_faq_cau_hoi` | `SupportFaqModel` | `backend/src/models/support_faq_model.ts` | 8 | Hỗ trợ khách hàng (FAQ) |
| 35 | `ho_tro_gop_y` | `SupportFeedbackModel` | `backend/src/models/support_feedback_model.ts` | 11 | Hỗ trợ khách hàng (Góp ý) |
| 36 | `ho_tro_phieu` | `SupportTicketModel` | `backend/src/models/support_ticket_model.ts` | 14 | Hỗ trợ khách hàng (Ticket) |
| 37 | `ho_tro_tin_nhan` | `SupportTicketMessageModel` | `backend/src/models/support_ticket_message_model.ts` | 9 | Hỗ trợ khách hàng (Chat Ticket) |

### Đối chiếu Model phía Flutter (`mobile/lib/models/`, `mobile/lib/model/`, `mobile/lib/services/`)

| Model Flutter | File | Bảng DB tương ứng | Ghi chú |
|---|---|---|---|
| `StoreRegistrationModel` | `mobile/lib/model/store_registration_model.dart` | `dondangkycuahang` | Khớp |
| `LegalDocumentModel` | `mobile/lib/model/legal_document_model.dart` | `dieu_khoan_chinh_sach` | Khớp |
| `SupportConfigModel`, `FaqGroupModel`, `FaqQuestionModel`, `SupportTicketModel`, `SupportTicketMessageModel` | `mobile/lib/model/support_model.dart` | `ho_tro_cau_hinh`, `ho_tro_faq_nhom`, `ho_tro_faq_cau_hoi`, `ho_tro_phieu`, `ho_tro_tin_nhan` | Khớp |
| `BannerItemModel` | `mobile/lib/models/banner_item_model.dart` | `banner` | Khớp |
| `ReservationTableModel`, `ReservationRestaurantModel`, `ReservationModel` | `mobile/lib/models/reservation_model.dart` | `ban`, `cuahang`, `datban` | Khớp |
| `DishReviewModel`, `ReviewModel` | `mobile/lib/models/review_model.dart` | `danhgia_mon`, `danhgia` | Khớp |
| `CategoryModel` | `mobile/lib/services/category_service.dart` | `danhmuc` | Khớp |
| `NotificationModel` | `mobile/lib/services/notification_service.dart` | `notifications` | Khớp |
| `CartItemModel` | `mobile/lib/services/order_service.dart` | *(Không lưu DB trước khi checkout)* | Cart trên mobile quản lý qua `CartProvider` trong RAM |
| `OrderServiceModel` | `mobile/lib/services/order_service.dart` | `donhang` + `chitietdonhang` + `hoantien` | Gộp DTO từ backend |
| `VoucherModel` | `mobile/lib/services/voucher_service.dart` | `voucher` + `khachhang_voucher` | Gộp |
| `PlaceModel` | `mobile/lib/models/place_model.dart` | **Không có bảng DB** | Kết quả Geocoding/Search từ TomTom/Nominatim |
| `RouteModel` | `mobile/lib/models/route_model.dart` | **Không có bảng DB** | Polyline & thông tin tuyến đường từ TomTom/OSRM |
| `PaymentMethodModel` | `mobile/lib/services/payment_service.dart` | **Không có bảng DB** | Cấu hình phương thức thanh toán trên client |

---

## GIAI ĐOẠN 2: PHÂN TÍCH CHI TIẾT TỪNG ENTITY & BẢNG QUAN HỆ

### 2.1. Chi tiết từng Entity

#### 1. `taikhoan` (`TaiKhoanModel`)
- **PK:** `mataikhoan` (int, auto)
- **Cột:**
  - `tendangnhap` : varchar(50), NOT NULL, **UNIQUE**
  - `matkhau` : varchar(255), NOT NULL
  - `loaitaikhoan` : varchar(30), default `'KHACH_HANG'` (`LoaiTaiKhoan`: `KHACH_HANG`, `CUAN_HANG`, `NHAN_VIEN`, `ADMIN`)
  - `trangthai` : varchar(30), default `'HOAT_DONG'` (trong code dùng: `HOAT_DONG`, `KHOA_TAM_THOI`, `KHOA_VINH_VIEN`, `DA_XOA`)
  - `preferred_language` : varchar(10), default `'vi'`
  - `settings_system_notif` : boolean, default `true`
  - `settings_update_notif` : boolean, default `true`
  - `khoadenngay` : timestamp, nullable
  - `lydokhoa` : text, nullable
  - `ngaytao` : timestamp, CreateDateColumn
- **Quan hệ:** `OneToOne` với `KhachHangModel` (`khachHang.taiKhoan`).

#### 2. `khachhang` (`KhachHangModel`)
- **PK:** `makhachhang` (int, auto)
- **FK:** `mataikhoan` -> `taikhoan(mataikhoan)` (`OneToOne`)
- **Cột:** `hoten` (varchar(100)), `sdt` (varchar(15), nullable), `email` (varchar(100), nullable), `diachi` (text, nullable), `ngaysinh` (date, nullable), `avatar` (varchar(255), nullable).

#### 3. `ma_xac_thuc_otp` (`OtpModel`)
- **PK:** `id` (int, auto)
- **Cột:** `email` (varchar(150)), `otp_code` (varchar(10)), `loai` (varchar(50), default `'FORGOT_PASSWORD'`, ngoài ra dùng `'REGISTER'`), `da_su_dung` (boolean, default `false`), `het_han_luc` (timestamp), `ngay_tao` (timestamp).

#### 4. `device_tokens` (`DeviceTokenModel`)
- **PK:** `id` (int, auto)
- **Index:** `idx_device_tokens_user_id` trên `user_id`
- **FK logic:** `user_id` (int) -> `taikhoan(mataikhoan)`
- **Cột:** `token` (varchar(500), **UNIQUE**), `platform` (varchar(20), default `'android'`: `'android' | 'ios' | 'web'`), `language` (varchar(10), default `'vi'`), `app_version` (varchar(30), nullable), `last_seen_at` (timestamp), `created_at` (timestamp).

#### 5. `nhatkyhoatdong` (`NhatKyHoatDongModel`)
- **PK:** `manhatky` (int, auto)
- **FK logic:** `mataikhoan` (int, nullable) -> `taikhoan(mataikhoan)`
- **Cột:** `tennguoithuchien` (varchar(150)), `actor_email` (varchar(150), nullable), `actor_role` (varchar(50), nullable), `loaihanhdong` (varchar(100)), `mota` (text), `doituong` (varchar(100), nullable), `madoituong` (varchar(50), nullable), `changes` (jsonb, nullable), `result` (varchar(20), default `'success'`), `error_code` (varchar(100), nullable), `reason` (text, nullable), `context` (jsonb, nullable), `request_id` (varchar(100), nullable), `user_agent` (text, nullable), `ipaddress` (varchar(50), nullable), `thoigiantuyen` (timestamp).

#### 6. `cuahang` (`CuaHangModel`)
- **PK:** `maquan` (int, auto)
- **FK logic:** `mataikhoan` (int, nullable) -> `taikhoan(mataikhoan)`
- **Cột:** `tenquan` (varchar(150)), `diachi` (text), `trangthai` (varchar(50), default `'mở cửa'`; trong code: `'mở cửa'`, `'đóng cửa'`, `'ngưng kinh doanh'`, `'ĐÃ XÓA'`), `lat` (double precision, nullable), `lng` (double precision, nullable), `sdt` (varchar(15), nullable), `img` (text, nullable), `hotenchuquan` (varchar(100), nullable), `diachithuongtru` (text, nullable), `ngaysinhchuquan` (date, nullable), `socccd` (varchar(20), nullable), `tennganhang` (varchar(100), nullable), `sotaikhoannganhang` (varchar(50), nullable), `tenchutaikhoan` (varchar(100), nullable), `cccdmattruoc` (text, nullable), `cccdmatsau` (text, nullable), `mota` (text, nullable), `email` (varchar(100), nullable), `danhmuc` (varchar(100), nullable), `giohoatdong` (text, nullable), `thoigianchuanbi` (int, nullable, default `20`), `cochodattruoc` (boolean, nullable, default `true`), `tienich` (text, nullable), `danhgiatrungbinh` (decimal(3,2), default `5.00`), `soluongdanhgia` (int, default `0`), `is_deleted` (boolean, default `false` — soft delete), `loaihinhphaply` (varchar(50), nullable), `masothue` (varchar(50), nullable), `sogiayphepkinhdoanh` (varchar(100), nullable), `sogiayattp` (varchar(100), nullable).

#### 7. `nhanvien` (`NhanVienModel`)
- **PK:** `manhanvien` (int, auto)
- **FK logic:** `mataikhoan` (nullable) -> `taikhoan(mataikhoan)`, `maquan` (nullable) -> `cuahang(maquan)`
- **Cột:** `hoten` (varchar(100)), `sdt` (varchar(15), nullable).

#### 8. `loai_hinh_quan` (`LoaiHinhQuanModel`)
- **PK:** `maloai` (int, auto)
- **Cột:** `tenloai` (varchar(100), **UNIQUE**), `mota` (text, nullable), `hinhanh` (text, nullable), `icon` (varchar(50), nullable), `thutu` (int, default `0`), `trangthai` (varchar(30), default `'ACTIVE'`), `created_at` (timestamp).

#### 9. `dondangkycuahang` (`DonDangKyCuaHangModel`)
- **PK:** `madon` (int, auto)
- **FK:**
  - `mataikhoan` -> `taikhoan(mataikhoan)` (`ManyToOne`, `onDelete: CASCADE`)
  - `maphienbandieukhoan` -> `dieu_khoan_chinh_sach(maphienban)` (`ManyToOne`, `onDelete: SET NULL`, nullable)
  - `maphienbanchinhsach` -> `dieu_khoan_chinh_sach(maphienban)` (`ManyToOne`, `onDelete: SET NULL`, nullable)
  - `nguoiduyet` (nullable) -> `taikhoan(mataikhoan)` (FK logic)
- **Cột:** `tenquan` (varchar(150)), `danhmuc` (varchar(100), nullable), `diachi` (text), `lat` (double precision, nullable), `lng` (double precision, nullable), `sdt` (varchar(20)), `hotenchuquan` (varchar(150), nullable), `ngaysinhchuquan` (date, nullable), `socccd` (varchar(20)), `diachithuongtru` (text, nullable), `tennganhang` (varchar(100)), `sotaikhoannganhang` (varchar(50)), `tenchutaikhoan` (varchar(100)), `loaihinhphaply` (varchar(50), nullable), `masothue` (varchar(50), nullable), `sogiayphepkinhdoanh` (varchar(100), nullable), `sogiayattp` (varchar(100), nullable), `thoigiandongy` (timestamp, nullable), `dongydieukhoan` (boolean, default `false`), `dongychinhsachdulieu` (boolean, default `false`), `trangthai` (varchar(30), default `TrangThaiDonDangKy.CHO_DUYET`: `CHO_DUYET`, `DA_DUYET`, `TU_CHOI`), `lydotuchoi` (text, nullable), `ngaytao` (timestamp), `ngayduyet` (timestamp, nullable).

#### 10. `dieu_khoan_chinh_sach` (`DieuKhoanChinhSachModel`)
- **PK:** `maphienban` (int, auto)
- **FK:** `mataikhoantao` -> `taikhoan(mataikhoan)` (`ManyToOne`, `onDelete: SET NULL`, nullable); `mataikhoancapnhat` (nullable, FK logic)
- **Cột:** `loaitailieu` (varchar(50), `LoaiTaiLieuPhapLy`: `DIEU_KHOAN_DOI_TAC`, `CHINH_SACH_DU_LIEU`), `sophienban` (varchar(20)), `tieude` (varchar(255)), `noidung` (text), `trangthai` (varchar(30), `TrangThaiPhienBan`: `NHAP`, `DANG_HIEU_LUC`, `DA_LUU_TRU`), `ngayhieuluc` (timestamp, nullable), `ngaytao` (timestamp), `ngaycapnhat` (timestamp).

#### 11. `danhmuc` (`DanhMucModel`)
- **PK:** `madanhmuc` (int, auto)
- **FK logic:** `maquan` (nullable) -> `cuahang(maquan)`
- **Cột:** `tendanhmuc` (varchar(100)), `tendanhmuc_en` (varchar(150), nullable), `hinhanh` (text, nullable).

#### 12. `monan` (`MonAnModel`)
- **PK:** `mamonan` (int, auto)
- **FK logic:** `madanhmuc` (nullable) -> `danhmuc(madanhmuc)`, `maquan` (nullable) -> `cuahang(maquan)`
- **Cột:** `tenmonan` (varchar(150)), `tenmonan_en` (varchar(200), nullable), `giamonan` (decimal(12,2)), `soluongmon` (int, default `0`), `img` (text, nullable), `diemdanhgiatb` (numeric(3,2), default `0.0`), `soluotdanhgia` (int, default `0`), `trangthaimon` (varchar(30), default `'DANG_BAN'`, nullable; trong code: `DANG_BAN`, `HET_HANG`, `HET_MON`, `TAM_NGUNG`), `mota` (text, nullable), `mota_en` (text, nullable), `dactinh` (text, nullable), `options` (text, nullable).

#### 13. `monan_danhmuc` (`MonAnDanhMucModel` — bảng trung gian N-N)
- **PK kép:** `mamonan`, `madanhmuc`
- **FK:** `mamonan` -> `monan(mamonan)` (`ManyToOne`, `onDelete: CASCADE`), `madanhmuc` -> `danhmuc(madanhmuc)` (`ManyToOne`, `onDelete: CASCADE`)
- **Cột:** `created_at` (timestamp).

#### 14. `giohang` (`GioHangModel`)
- **PK:** `magio` (int, auto)
- **FK logic:** `makhachhang` (nullable) -> `khachhang(makhachhang)`

#### 15. `chitietgiohang` (`ChiTietGioHangModel`)
- **PK:** `machitietgio` (int, auto)
- **FK logic:** `magio` -> `giohang(magio)`, `mamonan` -> `monan(mamonan)`
- **Cột:** `soluong` (int, default `1`).

#### 16. `ban` (`BanModel`)
- **PK:** `maban` (int, auto)
- **FK logic:** `maquan` -> `cuahang(maquan)`
- **Cột:** `tenban` (varchar(50)), `succhua` (int, default `4`), `trangthai` (varchar(30), default `'TRONG'`: `TRONG`, `DANG_SU_DUNG`, `TAM_NGUNG`).

#### 17. `datban` (`DatBanModel`)
- **PK:** `madatban` (int, auto)
- **FK:**
  - `maban` -> `ban(maban)` (`ManyToOne`, `onDelete: CASCADE`)
  - `makhachhang` (nullable) -> `khachhang(makhachhang)` (`ManyToOne`, `onDelete: SET NULL`)
  - `maquan` -> `cuahang(maquan)` (`ManyToOne`, `onDelete: CASCADE`)
- **Cột:** `thoigianbatdau` (timestamp), `thoigianketthuc` (timestamp), `songuoi` (int, default `2`), `trangthai` (varchar(30), default `'CHO_XAC_NHAN'`: `CHO_XAC_NHAN`, `DA_XAC_NHAN`, `DA_DEN`, `DANG_SU_DUNG`, `DA_HOAN_TAT`, `KHACH_KHONG_DEN`, `DA_HUY`, `TU_CHOI`), `ghichu` (text, nullable), `tenkhachhang` (varchar(100), nullable), `sdtkhachhang` (varchar(20), nullable), `emailkhachhang` (varchar(100), nullable), `createdat` (timestamp), `updatedat` (timestamp).

#### 18. `thongke` (`ThongKeModel`)
- **PK:** `mathongke` (int, auto)
- **FK logic:** `maquan` -> `cuahang(maquan)`
- **Cột:** `ngaythongke` (date, default `CURRENT_DATE`), `tongdoanhthu` (decimal(15,2), default `0`), `soluongdathang` (int, default `0`), `soluongdanhgia` (int, default `0`), `diemdanhgiatb` (numeric(3,2), default `0.0`).

#### 19. `donhang` (`DonHangModel`)
- **PK:** `madonhang` (int, auto)
- **FK logic:** `makhachhang` (nullable) -> `khachhang(makhachhang)`, `maquan` (nullable) -> `cuahang(maquan)`, `mavoucher` (nullable) -> `voucher(mavoucher)`
- **Index:** `idx_donhang_thoigiandat_madonhang`, `idx_donhang_khachhang_thoigiandat` (từ migrations 004, 005)
- **Cột:** `trangthai` (varchar(50), default `'chờ xử lý'`; `OrderStatus` trong `order_service.ts`: `CHO_THANH_TOAN`, `CHO_XAC_NHAN`, `DA_XAC_NHAN`, `DANG_CHUAN_BI`, `SAN_SANG`, `HOAN_TAT`, `DA_HUY`), `tongtien` (decimal(12,2)), `thoigiandat` (timestamp), `thoigianhennhan` (timestamp, nullable), `loaidonhang` (varchar(30), default `'PRE_ORDER'`), `phuongthucthanhtoan` (varchar(50), default `'PAYOS'`), `lydohuy` (text, nullable), `ghichu` (text, nullable).

#### 20. `chitietdonhang` (`ChiTietDonHangModel`)
- **PK:** `machitietdon` (int, auto)
- **FK logic:** `madonhang` -> `donhang(madonhang)`, `mamonan` (nullable) -> `monan(mamonan)`
- **Cột:** `tenmonan` (varchar(150)), `gia` (decimal(12,2)), `soluong` (int), `trangthaimon` (varchar(50), default `'chưa làm'`), `ghichu` (text, nullable).

#### 21. `thanhtoan` (`ThanhToanModel`)
- **PK:** `mathanhtoan` (int, auto)
- **FK logic:** `madonhang` -> `donhang(madonhang)`
- **Cột:** `taikhoanthanhtoan` (varchar(100), nullable), `sotien` (decimal(12,2)), `taikhoannhan` (varchar(100), nullable), `ngaythanhtoan` (timestamp), `trangthai` (varchar(50), default `'THANH_TOAN_THANH_CONG'`; trong code có `'CHO_THANH_TOAN'`, `'THANH_TOAN_THANH_CONG'`), `noidung` (text, nullable), `loaithanhtoan` (varchar(50), nullable).

#### 22. `hoantien` (`HoanTienModel`)
- **PK:** `mahoantien` (int, auto)
- **FK:** `madonhang` -> `donhang(madonhang)` (FK logic), `mathanhtoan` (nullable) -> `thanhtoan(mathanhtoan)` (Migration 005 thêm `fk_hoantien_thanhtoan ON DELETE SET NULL`)
- **Cột:** `sotienhoan` (decimal(12,2)), `lydohoan` (text, nullable), `nguoiyeucau` (varchar(50): `'KHACH_HANG' | 'CUA_HANG' | 'ADMIN'`), `trangthaihoantien` (varchar(50), `RefundStatus`: `CHO_XU_LY`, `DANG_XU_LY`, `HOAN_TIEN_THANH_CONG`, `THAT_BAI`, `CAN_DUYET_THU_CONG`, `CHO_KHACH_XAC_NHAN`, `TRANH_CHAP`), `phuongthuchoan` (varchar(50), default `'PAYOS_PAYOUT'`), `nganhangnhan` (varchar(100), nullable), `sotaikhoannhan` (varchar(50), nullable), `tenchutaikhoannhan` (varchar(150), nullable), `magiaodichpayos` (varchar(100), nullable), `thoigianyeucau` (timestamp), `thoigianhoan` (timestamp, nullable), `ghichu` (text, nullable), `anhbienlai` (text, nullable), `magiaodichnganhang` (varchar(100), nullable), `lydokhieunai` (text, nullable), `thoigiankhieunai` (timestamp, nullable), `thoigiankhachxacnhan` (timestamp, nullable).

#### 23. `voucher` (`VoucherModel`)
- **PK:** `mavoucher` (int, auto)
- **FK logic:** `maquan` (nullable) -> `cuahang(maquan)`
- **Cột:** `macode` (varchar(50), **UNIQUE**), `tenvoucher` (varchar(100)), `mota` (text, nullable), `giamgia` (decimal(12,2)), `loaigiam` (varchar(20), default `'VND'`: `'VND' | 'PERCENT'`), `giatrigiamtoida` (decimal(12,2), nullable), `dieukiendontoithieu` (decimal(12,2), default `0`), `ngaytao` (timestamp), `ngaybatdau` (timestamp, nullable), `ngayhethan` (timestamp, nullable), `soluongtoida` (int, default `0`), `soluongdaluu` (int, default `0`), `soluongdasudung` (int, default `0`), `trangthai` (varchar(30), default `'HOAT_DONG'`: `'HOAT_DONG'`, `'TAM_TAT'`).

#### 24. `khachhang_voucher` (`KhachHangVoucherModel` — bảng trung gian N-N)
- **PK kép:** `makhachhang`, `mavoucher`
- **FK logic:** `makhachhang` -> `khachhang(makhachhang)`, `mavoucher` -> `voucher(mavoucher)`
- **Cột:** `ngayluu` (timestamp), `dasudung` (boolean, default `false`).

#### 25. `danhgia` (`DanhGiaModel`)
- **PK:** `madanhgia` (int, auto)
- **FK logic:** `madonhang` (nullable, **UNIQUE** theo Migration 001 `uq_danhgia_madonhang`) -> `donhang(madonhang)`, `maquan` (nullable) -> `cuahang(maquan)`, `machitietdon` (nullable) -> `chitietdonhang(machitietdon)`, `makhachhang` (nullable) -> `khachhang(makhachhang)`
- **Index:** `idx_danhgia_maquan_ngaynhanxet`, `idx_danhgia_makhachhang` (Migration 003)
- **Cột:** `soluongsao` (int, default `5`), `nhanxet` (text, nullable), `ngaynhanxet` (timestamp), `hinhanh` (text, nullable), `phanhoi` (text, nullable), `ngayphanhoi` (timestamp, nullable), `is_edited` (boolean, default `false`), `updated_at` (timestamp), `is_hidden` (boolean, default `false`), `ly_do_an` (text, nullable).

#### 26. `danhgia_mon` (`DanhGiaMonModel`)
- **PK:** `madanhgiamon` (int, auto)
- **FK:** `madanhgia` -> `danhgia(madanhgia)` (`ManyToOne`, `onDelete: CASCADE`), `mamon` -> `monan(mamonan)` (`ManyToOne`, `onDelete: CASCADE`)
- **Index:** `idx_danhgia_mon_mamon` (Migration 003)
- **Cột:** `soluongsao` (int, default `5`), `nhanxet` (text, nullable).

#### 27. `notifications` (`NotificationModel`)
- **PK:** `id` (int, auto)
- **Index:** `idx_notifications_recipient_read_created` trên `(recipient_id, is_read, created_at)`
- **FK logic:** `created_by` (nullable) -> `taikhoan(mataikhoan)`
- **Cột:** `recipient_id` (int, default `0`), `recipient_role` (varchar(20), default `'user'`: `'user' | 'restaurant' | 'admin'`), `type` (varchar(50), `NotificationType`: `order_ready`, `order_cancelled`, `refund`, `system`, `update`), `title` (varchar(255)), `body` (text), `title_en` (varchar(255), nullable), `body_en` (text, nullable), `data` (jsonb, nullable), `target` (varchar(50), `NotificationTarget`: `ALL`, `ROLE`, `USER`, `VERSION_LT`), `target_value` (varchar(100), nullable), `status` (varchar(20), `NotificationStatus`: `draft`, `scheduled`, `sent`, `failed`), `scheduled_at` (timestamp, nullable), `sent_at` (timestamp, nullable), `sent_count` (int, default `0`), `read_count` (int, default `0`), `failed_count` (int, default `0`), `is_read` (boolean, default `false`), `read_at` (timestamp, nullable), `created_at` (timestamp).

#### 28. `user_notifications` (`UserNotificationModel`)
- **PK:** `id` (int, auto)
- **Index:** `idx_user_notifications_user_read` trên `(user_id, is_read, created_at)`
- **FK:** `notification_id` -> `notifications(id)` (`ManyToOne`, `onDelete: CASCADE`), `user_id` -> `taikhoan(mataikhoan)` (FK logic)
- **Cột:** `is_read` (boolean, default `false`), `read_at` (timestamp, nullable), `created_at` (timestamp).

#### 29. `banner` (`BannerModel`)
- **PK:** `mabanner` (int, auto)
- **Cột:** `tieude` (varchar(255)), `phude` (varchar(255), nullable), `hinhanh` (text), `lienket` (varchar(255), nullable), `mausac` (varchar(50), default `'#FC6011'`), `thutu` (int, default `0`), `trangthai` (varchar(30), default `'HOAT_DONG'`), `loaibanner` (varchar(50), default `'TRAN_VIEN'`), `ngaytao` (timestamp).

#### 30. `app_versions` (`AppVersionModel`)
- **PK:** `id` (int, auto)
- **Cột:** `platform` (varchar(20), **UNIQUE**: `'android' | 'ios'`), `latest_version` (varchar(30)), `min_required_version` (varchar(30)), `store_url` (text), `changelog_vi` (text, nullable), `changelog_en` (text, nullable), `updated_at` (timestamp).

#### 31. `thong_tin_he_thong` (`ThongTinHeThongModel`)
- **PK:** `id` (int, auto)
- **Cột:** `tenungdung`, `slogan`, `phienban`, `banquyen`, `hotline`, `email`, `website`, `facebook`, `instagram`, `telegram`, `gmail`, `diachi`, `hinhanh`, `sumenh_tieude`, `sumenh_phude`, `sumenh_noidung`, `stat1_val`, `stat1_label`, `stat2_val`, `stat2_label`, `stat3_val`, `stat3_label`, `giatricotloi` (jsonb), `updated_at`.

#### 32. `ho_tro_cau_hinh` (`SupportConfigModel`)
- **PK:** `id` (int, `PrimaryColumn`, default `1`)
- **Cột:** `hotline` (varchar(50)), `gio_lam_viec` (varchar(150)), `email_ho_tro` (varchar(100)), `updated_at` (timestamp).

#### 33. `ho_tro_faq_nhom` (`SupportFaqGroupModel`)
- **PK:** `ma_nhom` (int, auto)
- **Cột:** `ten_nhom` (varchar(150)), `thu_tu` (int, default `1`), `kich_hoat` (boolean, default `true`), `ngay_tao` (timestamp).
- **Quan hệ:** `OneToMany` -> `SupportFaqModel` (`cauHoi`).

#### 34. `ho_tro_faq_cau_hoi` (`SupportFaqModel`)
- **PK:** `ma_faq` (int, auto)
- **FK:** `ma_nhom` -> `ho_tro_faq_nhom(ma_nhom)` (`ManyToOne`, `onDelete: CASCADE`)
- **Cột:** `cau_hoi` (text), `cau_tra_loi` (text), `thu_tu` (int, default `1`), `kich_hoat` (boolean, default `true`), `ngay_tao` (timestamp), `ngay_cap_nhat` (timestamp).

#### 35. `ho_tro_gop_y` (`SupportFeedbackModel`)
- **PK:** `ma_gop_y` (int, auto)
- **FK:** `ma_tai_khoan` (nullable) -> `taikhoan(mataikhoan)` (`ManyToOne`, `onDelete: SET NULL`)
- **Cột:** `ho_ten` (varchar(150), nullable), `sdt` (varchar(20), nullable), `loai_gop_y` (varchar(50), default `'TINH_NANG'`: `TINH_NANG`, `CHAT_LUONG_MON`, `DICH_VU`, `LOI_APP`, `KHAC`), `noi_dung` (text), `danh_gia_sao` (smallint, nullable), `danh_sach_anh` (jsonb, nullable), `trang_thai` (varchar(30), default `'CHUA_XEM'`: `CHUA_XEM`, `DA_XEM`, `DA_XU_LY`), `ghi_chu_admin` (text, nullable), `ngay_tao` (timestamp).

#### 36. `ho_tro_phieu` (`SupportTicketModel`)
- **PK:** `ma_phieu` (int, auto)
- **FK:**
  - `ma_tai_khoan` -> `taikhoan(mataikhoan)` (`ManyToOne`, `onDelete: CASCADE`)
  - `ma_don_hang` (nullable) -> `donhang(madonhang)` (`ManyToOne`, `onDelete: SET NULL`)
- **Quan hệ:** `OneToMany` -> `SupportTicketMessageModel` (`tinNhan`).
- **Cột:** `tieu_de` (varchar(255), nullable), `loai_su_co` (varchar(50)), `mo_ta` (text), `danh_sach_anh` (jsonb, nullable), `trang_thai` (varchar(30), default `'MOI'`: `MOI`, `DANG_XU_LY`, `DA_GIAI_QUYET`, `DA_DONG`), `so_tin_chua_doc_admin` (int), `so_tin_chua_doc_user` (int), `tin_nhan_cuoi` (text, nullable), `thoi_gian_tin_cuoi` (timestamp, nullable), `ngay_tao` (timestamp), `ngay_cap_nhat` (timestamp).

#### 37. `ho_tro_tin_nhan` (`SupportTicketMessageModel`)
- **PK:** `ma_tin_nhan` (int, auto)
- **FK:**
  - `ma_phieu` -> `ho_tro_phieu(ma_phieu)` (`ManyToOne`, `onDelete: CASCADE`)
  - `ma_tai_khoan_gui` -> `taikhoan(mataikhoan)` (`ManyToOne`, `onDelete: CASCADE`)
- **Cột:** `vai_tro_gui` (varchar(20), default `'USER'`: `USER`, `ADMIN`, `STORE`), `noi_dung` (text), `danh_sach_anh` (jsonb, nullable), `da_xem` (boolean, default `false`), `thoi_gian_xem` (timestamp, nullable), `ngay_tao` (timestamp).

---

### 2.2. Bảng quan hệ tổng hợp

| Entity A | Quan hệ | Entity B | Bội số A | Bội số B | Khóa ngoại nằm ở bảng |
|---|---|---|---:|---:|---|
| `TaiKhoanModel` | sở hữu hồ sơ | `KhachHangModel` | 1 | 0..1 | `khachhang.mataikhoan` |
| `TaiKhoanModel` | sở hữu | `CuaHangModel` | 0..1 | 0..* | `cuahang.mataikhoan` |
| `TaiKhoanModel` | liên kết | `NhanVienModel` | 0..1 | 0..* | `nhanvien.mataikhoan` |
| `TaiKhoanModel` | đăng ký thiết bị | `DeviceTokenModel` | 1 | 0..* | `device_tokens.user_id` |
| `TaiKhoanModel` | thực hiện | `NhatKyHoatDongModel` | 0..1 | 0..* | `nhatkyhoatdong.mataikhoan` |
| `TaiKhoanModel` | nộp đơn | `DonDangKyCuaHangModel` | 1 | 0..* | `dondangkycuahang.mataikhoan` |
| `TaiKhoanModel` | tạo | `DieuKhoanChinhSachModel` | 0..1 | 0..* | `dieu_khoan_chinh_sach.mataikhoantao` |
| `DieuKhoanChinhSachModel` | áp dụng cho | `DonDangKyCuaHangModel` | 0..1 | 0..* | `dondangkycuahang.maphienbandieukhoan`, `maphienbanchinhsach` |
| `CuaHangModel` | quản lý | `NhanVienModel` | 0..1 | 0..* | `nhanvien.maquan` |
| `CuaHangModel` | có danh mục | `DanhMucModel` | 0..1 | 0..* | `danhmuc.maquan` |
| `CuaHangModel` | bán | `MonAnModel` | 0..1 | 0..* | `monan.maquan` |
| `DanhMucModel` | chứa (chính) | `MonAnModel` | 0..1 | 0..* | `monan.madanhmuc` |
| `MonAnModel` | thuộc (N-N) | `MonAnDanhMucModel` | 1 | 0..* | `monan_danhmuc.mamonan` |
| `DanhMucModel` | gồm (N-N) | `MonAnDanhMucModel` | 1 | 0..* | `monan_danhmuc.madanhmuc` |
| `KhachHangModel` | có | `GioHangModel` | 0..1 | 0..1 | `giohang.makhachhang` |
| `GioHangModel` | chứa | `ChiTietGioHangModel` | 1 | 0..* | `chitietgiohang.magio` |
| `MonAnModel` | nằm trong | `ChiTietGioHangModel` | 1 | 0..* | `chitietgiohang.mamonan` |
| `CuaHangModel` | sở hữu | `BanModel` | 1 | 0..* | `ban.maquan` |
| `BanModel` | được đặt | `DatBanModel` | 1 | 0..* | `datban.maban` |
| `CuaHangModel` | tiếp nhận | `DatBanModel` | 1 | 0..* | `datban.maquan` |
| `KhachHangModel` | đặt | `DatBanModel` | 0..1 | 0..* | `datban.makhachhang` |
| `CuaHangModel` | tổng hợp | `ThongKeModel` | 1 | 0..* | `thongke.maquan` |
| `KhachHangModel` | đặt | `DonHangModel` | 0..1 | 0..* | `donhang.makhachhang` |
| `CuaHangModel` | nhận | `DonHangModel` | 0..1 | 0..* | `donhang.maquan` |
| `VoucherModel` | áp dụng cho | `DonHangModel` | 0..1 | 0..* | `donhang.mavoucher` |
| `DonHangModel` | bao gồm | `ChiTietDonHangModel` | 1 | 1..* | `chitietdonhang.madonhang` |
| `MonAnModel` | được đặt trong | `ChiTietDonHangModel` | 0..1 | 0..* | `chitietdonhang.mamonan` |
| `DonHangModel` | thanh toán qua | `ThanhToanModel` | 1 | 0..* | `thanhtoan.madonhang` |
| `DonHangModel` | hoàn tiền qua | `HoanTienModel` | 1 | 0..* | `hoantien.madonhang` |
| `ThanhToanModel` | phát sinh hoàn | `HoanTienModel` | 0..1 | 0..* | `hoantien.mathanhtoan` |
| `CuaHangModel` | phát hành | `VoucherModel` | 0..1 | 0..* | `voucher.maquan` |
| `KhachHangModel` | lưu | `KhachHangVoucherModel` | 1 | 0..* | `khachhang_voucher.makhachhang` |
| `VoucherModel` | được lưu bởi | `KhachHangVoucherModel` | 1 | 0..* | `khachhang_voucher.mavoucher` |
| `DonHangModel` | được đánh giá | `DanhGiaModel` | 0..1 | 0..1 | `danhgia.madonhang` (UNIQUE) |
| `CuaHangModel` | nhận | `DanhGiaModel` | 0..1 | 0..* | `danhgia.maquan` |
| `KhachHangModel` | viết | `DanhGiaModel` | 0..1 | 0..* | `danhgia.makhachhang` |
| `ChiTietDonHangModel` | liên kết | `DanhGiaModel` | 0..1 | 0..* | `danhgia.machitietdon` |
| `DanhGiaModel` | chi tiết món | `DanhGiaMonModel` | 1 | 0..* | `danhgia_mon.madanhgia` |
| `MonAnModel` | được đánh giá | `DanhGiaMonModel` | 1 | 0..* | `danhgia_mon.mamon` |
| `TaiKhoanModel` | tạo thông báo | `NotificationModel` | 0..1 | 0..* | `notifications.created_by` |
| `NotificationModel` | phân phối đến | `UserNotificationModel` | 1 | 0..* | `user_notifications.notification_id` |
| `TaiKhoanModel` | nhận | `UserNotificationModel` | 1 | 0..* | `user_notifications.user_id` |
| `SupportFaqGroupModel` | chứa | `SupportFaqModel` | 1 | 0..* | `ho_tro_faq_cau_hoi.ma_nhom` |
| `TaiKhoanModel` | gửi | `SupportFeedbackModel` | 0..1 | 0..* | `ho_tro_gop_y.ma_tai_khoan` |
| `TaiKhoanModel` | tạo | `SupportTicketModel` | 1 | 0..* | `ho_tro_phieu.ma_tai_khoan` |
| `DonHangModel` | liên quan đến | `SupportTicketModel` | 0..1 | 0..* | `ho_tro_phieu.ma_don_hang` |
| `SupportTicketModel` | chứa | `SupportTicketMessageModel` | 1 | 0..* | `ho_tro_tin_nhan.ma_phieu` |
| `TaiKhoanModel` | gửi tin nhắn | `SupportTicketMessageModel` | 1 | 0..* | `ho_tro_tin_nhan.ma_tai_khoan_gui` |

---

## GIAI ĐOẠN 3: CÁC KHỐI PROMPT CHO VISUAL PARADIGM

### DM-00: Tổng quan Domain Model toàn hệ thống (37 Entity)

```
Draw a UML Class Diagram (Overview Domain Model) named "cd [DM-00] Tong quan Domain Model".
Show ONLY class names (NO attributes, NO methods) and relationships across all 37 domain entities:

Classes:
TaiKhoan, KhachHang, Otp, DeviceToken, NhatKyHoatDong,
CuaHang, NhanVien, LoaiHinhQuan, DonDangKyCuaHang, DieuKhoanChinhSach,
DanhMuc, MonAn, MonAnDanhMuc, GioHang, ChiTietGioHang,
Ban, DatBan, ThongKe,
DonHang, ChiTietDonHang, ThanhToan, HoanTien,
Voucher, KhachHangVoucher, DanhGia, DanhGiaMon,
Notification, UserNotification, Banner, AppVersion, ThongTinHeThong,
SupportConfig, SupportFaqGroup, SupportFaq, SupportFeedback, SupportTicket, SupportTicketMessage

Relationships:
TaiKhoan "1" --- "0..1" KhachHang : so huu ho so (association)
TaiKhoan "0..1" --- "0..*" CuaHang : so huu (association)
TaiKhoan "0..1" --- "0..*" NhanVien : lien ket (association)
TaiKhoan "1" --- "0..*" DeviceToken : dang ky thiet bi (association)
TaiKhoan "0..1" --- "0..*" NhatKyHoatDong : thuc hien (association)
TaiKhoan "1" --- "0..*" DonDangKyCuaHang : nop don (association)
TaiKhoan "0..1" --- "0..*" DieuKhoanChinhSach : tao (association)
DieuKhoanChinhSach "0..1" --- "0..*" DonDangKyCuaHang : ap dung cho (association)
CuaHang "0..1" --- "0..*" NhanVien : quan ly (association)
CuaHang "0..1" --- "0..*" DanhMuc : co danh muc (aggregation)
CuaHang "0..1" --- "0..*" MonAn : ban (aggregation)
DanhMuc "0..1" --- "0..*" MonAn : phan loai chinh (association)
MonAn "1" *-- "0..*" MonAnDanhMuc : thuoc danh muc (composition)
DanhMuc "1" *-- "0..*" MonAnDanhMuc : chua mon (composition)
KhachHang "0..1" --- "0..1" GioHang : co (association)
GioHang "1" *-- "0..*" ChiTietGioHang : chua (composition)
MonAn "1" --- "0..*" ChiTietGioHang : duoc chon (association)
CuaHang "1" *-- "0..*" Ban : so huu (composition)
Ban "1" --- "0..*" DatBan : duoc dat (association)
CuaHang "1" --- "0..*" DatBan : tiep nhan (association)
KhachHang "0..1" --- "0..*" DatBan : dat ban (association)
CuaHang "1" *-- "0..*" ThongKe : tong hop (composition)
KhachHang "0..1" --- "0..*" DonHang : dat hang (association)
CuaHang "0..1" --- "0..*" DonHang : nhan don (association)
Voucher "0..1" --- "0..*" DonHang : ap dung (association)
DonHang "1" *-- "1..*" ChiTietDonHang : bao gom (composition)
MonAn "0..1" --- "0..*" ChiTietDonHang : duoc dat (association)
DonHang "1" --- "0..*" ThanhToan : thanh toan (association)
DonHang "1" --- "0..*" HoanTien : hoan tien (association)
ThanhToan "0..1" --- "0..*" HoanTien : phat sinh hoan (association)
CuaHang "0..1" --- "0..*" Voucher : phat hanh (association)
KhachHang "1" *-- "0..*" KhachHangVoucher : luu (composition)
Voucher "1" --- "0..*" KhachHangVoucher : duoc luu (association)
DonHang "0..1" --- "0..1" DanhGia : duoc danh gia (association)
CuaHang "0..1" --- "0..*" DanhGia : nhan danh gia (association)
KhachHang "0..1" --- "0..*" DanhGia : viet danh gia (association)
DanhGia "1" *-- "0..*" DanhGiaMon : chi tiet mon (composition)
MonAn "1" --- "0..*" DanhGiaMon : duoc danh gia (association)
Notification "1" *-- "0..*" UserNotification : phan phoi (composition)
TaiKhoan "1" --- "0..*" UserNotification : nhan (association)
SupportFaqGroup "1" *-- "0..*" SupportFaq : chua (composition)
TaiKhoan "0..1" --- "0..*" SupportFeedback : gui gop y (association)
TaiKhoan "1" --- "0..*" SupportTicket : tao phieu (association)
DonHang "0..1" --- "0..*" SupportTicket : lien quan don (association)
SupportTicket "1" *-- "0..*" SupportTicketMessage : chua tin nhan (composition)
TaiKhoan "1" --- "0..*" SupportTicketMessage : gui tin nhan (association)

Draw all classes in a clean overview layout without attribute compartments, and show multiplicity on both association ends.
```

---

### DM-01: Tài khoản, Khách hàng & Xác thực

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-01] Tai khoan, Khach hang va Xac thuc".

Classes:
class TaiKhoan {
  maTaiKhoan : int [PK]
  tenDangNhap : string [unique]
  matKhau : string
  loaiTaiKhoan : LoaiTaiKhoan
  trangThai : string
  preferredLanguage : string
  settingsSystemNotif : boolean
  settingsUpdateNotif : boolean
  khoaDenNgay : Date [nullable]
  lyDoKhoa : string [nullable]
  ngayTao : Date
}

class KhachHang {
  maKhachHang : int [PK]
  maTaiKhoan : int [FK -> taikhoan]
  hoTen : string
  sdt : string [nullable]
  email : string [nullable]
  diaChi : string [nullable]
  ngaySinh : Date [nullable]
  avatar : string [nullable]
}

class Otp {
  id : int [PK]
  email : string
  otpCode : string
  loai : string
  daSuDung : boolean
  hetHanLuc : Date
  ngayTao : Date
}

class DeviceToken {
  id : int [PK]
  userId : int [FK -> taikhoan]
  token : string [unique]
  platform : string
  language : string
  appVersion : string [nullable]
  lastSeenAt : Date
  createdAt : Date
}

class NhatKyHoatDong {
  maNhatKy : int [PK]
  maTaiKhoan : int [FK -> taikhoan] [nullable]
  tenNguoiThucHien : string
  actorEmail : string [nullable]
  actorRole : string [nullable]
  loaiHanhDong : string
  moTa : string
  doiTuong : string [nullable]
  maDoiTuong : string [nullable]
  changes : jsonb [nullable]
  result : string
  errorCode : string [nullable]
  reason : string [nullable]
  context : jsonb [nullable]
  requestId : string [nullable]
  userAgent : string [nullable]
  ipAddress : string [nullable]
  thoiGianTuyen : Date
}

Enums:
<<enumeration>> LoaiTaiKhoan {
  KHACH_HANG
  CUAN_HANG
  NHAN_VIEN
  ADMIN
}

<<enumeration>> TrangThaiTaiKhoan {
  HOAT_DONG
  KHOA_TAM_THOI
  KHOA_VINH_VIEN
  DA_XOA
}

Relationships:
TaiKhoan "1" --- "0..1" KhachHang : so huu ho so (association)
TaiKhoan "1" --- "0..*" DeviceToken : dang ky thiet bi (association)
TaiKhoan "0..1" --- "0..*" NhatKyHoatDong : thuc hien hanh dong (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-02: Cửa hàng, Nhân viên & Đăng ký mở cửa hàng

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-02] Cua hang, Nhan vien va Dang ky cua hang".

Classes:
class TaiKhoan {
  maTaiKhoan : int [PK] (tham chieu tu DM-01)
}

class CuaHang {
  maQuan : int [PK]
  maTaiKhoan : int [FK -> taikhoan] [nullable]
  tenQuan : string
  diaChi : string
  trangThai : string
  lat : double [nullable]
  lng : double [nullable]
  sdt : string [nullable]
  img : string [nullable]
  hoTenChuQuan : string [nullable]
  diaChiThuongTru : string [nullable]
  ngaySinhChuQuan : Date [nullable]
  soCCCD : string [nullable]
  tenNganHang : string [nullable]
  soTaiKhoanNganHang : string [nullable]
  tenChuTaiKhoan : string [nullable]
  cccdMatTruoc : string [nullable]
  cccdMatSau : string [nullable]
  moTa : string [nullable]
  email : string [nullable]
  danhMuc : string [nullable]
  gioHoatDong : string [nullable]
  thoiGianChuanBi : int [nullable]
  coChoDatTruoc : boolean [nullable]
  tienIch : string [nullable]
  danhGiaTrungBinh : decimal
  soLuongDanhGia : int
  isDeleted : boolean
  loaiHinhPhapLy : string [nullable]
  maSoThue : string [nullable]
  soGiayPhepKinhDoanh : string [nullable]
  soGiayAttp : string [nullable]
}

class NhanVien {
  maNhanVien : int [PK]
  maTaiKhoan : int [FK -> taikhoan] [nullable]
  maQuan : int [FK -> cuahang] [nullable]
  hoTen : string
  sdt : string [nullable]
}

class LoaiHinhQuan {
  maLoai : int [PK]
  tenLoai : string [unique]
  moTa : string [nullable]
  hinhAnh : string [nullable]
  icon : string [nullable]
  thuTu : int
  trangThai : string
  createdAt : Date
}

class DonDangKyCuaHang {
  maDon : int [PK]
  maTaiKhoan : int [FK -> taikhoan]
  tenQuan : string
  danhMuc : string [nullable]
  diaChi : string
  lat : double [nullable]
  lng : double [nullable]
  sdt : string
  hoTenChuQuan : string [nullable]
  ngaySinhChuQuan : Date [nullable]
  soCCCD : string
  diaChiThuongTru : string [nullable]
  tenNganHang : string
  soTaiKhoanNganHang : string
  tenChuTaiKhoan : string
  loaiHinhPhapLy : string [nullable]
  maSoThue : string [nullable]
  soGiayPhepKinhDoanh : string [nullable]
  soGiayAttp : string [nullable]
  maPhienBanDieuKhoan : int [FK -> dieu_khoan_chinh_sach] [nullable]
  maPhienBanChinhSach : int [FK -> dieu_khoan_chinh_sach] [nullable]
  thoiGianDongY : Date [nullable]
  dongYDieuKhoan : boolean
  dongYChinhSachDuLieu : boolean
  trangThai : TrangThaiDonDangKy
  lyDoTuChoi : string [nullable]
  ngayTao : Date
  ngayDuyet : Date [nullable]
  nguoiDuyet : int [FK -> taikhoan] [nullable]
}

class DieuKhoanChinhSach {
  maPhienBan : int [PK]
  loaiTaiLieu : LoaiTaiLieuPhapLy
  soPhienBan : string
  tieuDe : string
  noiDung : string
  trangThai : TrangThaiPhienBan
  ngayHieuLuc : Date [nullable]
  maTaiKhoanTao : int [FK -> taikhoan] [nullable]
  ngayTao : Date
  maTaiKhoanCapNhat : int [nullable]
  ngayCapNhat : Date
}

Enums:
<<enumeration>> TrangThaiDonDangKy {
  CHO_DUYET
  DA_DUYET
  TU_CHOI
}

<<enumeration>> LoaiTaiLieuPhapLy {
  DIEU_KHOAN_DOI_TAC
  CHINH_SACH_DU_LIEU
}

<<enumeration>> TrangThaiPhienBan {
  NHAP
  DANG_HIEU_LUC
  DA_LUU_TRU
}

Relationships:
TaiKhoan "0..1" --- "0..*" CuaHang : so huu (association)
TaiKhoan "0..1" --- "0..*" NhanVien : lien ket (association)
CuaHang "0..1" --- "0..*" NhanVien : quan ly (association)
TaiKhoan "1" --- "0..*" DonDangKyCuaHang : nop don (association)
TaiKhoan "0..1" --- "0..*" DieuKhoanChinhSach : tao (association)
DieuKhoanChinhSach "0..1" --- "0..*" DonDangKyCuaHang : ap dung dieu khoan (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-03: Thực đơn, Danh mục & Giỏ hàng

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-03] Thuc don, Danh muc va Gio hang".

Classes:
class CuaHang {
  maQuan : int [PK] (tham chieu tu DM-02)
}

class KhachHang {
  maKhachHang : int [PK] (tham chieu tu DM-01)
}

class DanhMuc {
  maDanhMuc : int [PK]
  maQuan : int [FK -> cuahang] [nullable]
  tenDanhMuc : string
  tenDanhMucEn : string [nullable]
  hinhAnh : string [nullable]
}

class MonAn {
  maMonAn : int [PK]
  maDanhMuc : int [FK -> danhmuc] [nullable]
  maQuan : int [FK -> cuahang] [nullable]
  tenMonAn : string
  tenMonAnEn : string [nullable]
  giaMonAn : decimal
  soLuongMon : int
  img : string [nullable]
  diemDanhGiaTB : numeric
  soLuotDanhGia : int
  trangThaiMon : TrangThaiMonAn [nullable]
  moTa : string [nullable]
  moTaEn : string [nullable]
  dacTinh : string [nullable]
  options : string [nullable]
}

class MonAnDanhMuc {
  maMonAn : int [PK, FK -> monan]
  maDanhMuc : int [PK, FK -> danhmuc]
  createdAt : Date
}

class GioHang {
  maGio : int [PK]
  maKhachHang : int [FK -> khachhang] [nullable]
}

class ChiTietGioHang {
  maChiTietGio : int [PK]
  maGio : int [FK -> giohang]
  maMonAn : int [FK -> monan]
  soLuong : int
}

Enums:
<<enumeration>> TrangThaiMonAn {
  DANG_BAN
  HET_HANG
  HET_MON
  TAM_NGUNG
}

Relationships:
CuaHang "0..1" --- "0..*" DanhMuc : so huu danh muc (aggregation)
CuaHang "0..1" --- "0..*" MonAn : ban mon an (aggregation)
DanhMuc "0..1" --- "0..*" MonAn : danh muc chinh (association)
MonAn "1" *-- "0..*" MonAnDanhMuc : thuoc nhieu danh muc (composition)
DanhMuc "1" *-- "0..*" MonAnDanhMuc : gom nhieu mon (composition)
KhachHang "0..1" --- "0..1" GioHang : so huu gio hang (association)
GioHang "1" *-- "0..*" ChiTietGioHang : chua (composition)
MonAn "1" --- "0..*" ChiTietGioHang : duoc them vao gio (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-04: Đặt bàn, Quản lý bàn & Thống kê cửa hàng

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-04] Dat ban, Quan ly ban va Thong ke".

Classes:
class CuaHang {
  maQuan : int [PK] (tham chieu tu DM-02)
}

class KhachHang {
  maKhachHang : int [PK] (tham chieu tu DM-01)
}

class Ban {
  maBan : int [PK]
  maQuan : int [FK -> cuahang]
  tenBan : string
  sucChua : int
  trangThai : TrangThaiBan
}

class DatBan {
  maDatBan : int [PK]
  maBan : int [FK -> ban]
  maKhachHang : int [FK -> khachhang] [nullable]
  maQuan : int [FK -> cuahang]
  thoiGianBatDau : Date
  thoiGianKetThuc : Date
  soNguoi : int
  trangThai : TrangThaiDatBan
  ghiChu : string [nullable]
  tenKhachHang : string [nullable]
  sdtKhachHang : string [nullable]
  emailKhachHang : string [nullable]
  createdAt : Date
  updatedAt : Date
}

class ThongKe {
  maThongKe : int [PK]
  maQuan : int [FK -> cuahang]
  ngayThongKe : Date
  tongDoanhThu : decimal
  soLuongDatHang : int
  soLuongDanhGia : int
  diemDanhGiaTB : numeric
}

Enums:
<<enumeration>> TrangThaiBan {
  TRONG
  DANG_SU_DUNG
  TAM_NGUNG
}

<<enumeration>> TrangThaiDatBan {
  CHO_XAC_NHAN
  DA_XAC_NHAN
  DA_DEN
  DANG_SU_DUNG
  DA_HOAN_TAT
  KHACH_KHONG_DEN
  DA_HUY
  TU_CHOI
}

Relationships:
CuaHang "1" *-- "0..*" Ban : so huu ban (composition)
Ban "1" --- "0..*" DatBan : duoc dat (association)
CuaHang "1" --- "0..*" DatBan : tiep nhan dat ban (association)
KhachHang "0..1" --- "0..*" DatBan : thuc hien dat ban (association)
CuaHang "1" *-- "0..*" ThongKe : tong hop thong ke (composition)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-05: Đơn hàng, Thanh toán & Hoàn tiền

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-05] Don hang, Thanh toan va Hoan tien".

Classes:
class KhachHang {
  maKhachHang : int [PK] (tham chieu tu DM-01)
}

class CuaHang {
  maQuan : int [PK] (tham chieu tu DM-02)
}

class MonAn {
  maMonAn : int [PK] (tham chieu tu DM-03)
}

class Voucher {
  maVoucher : int [PK] (tham chieu tu DM-06)
}

class DonHang {
  maDonHang : int [PK]
  maKhachHang : int [FK -> khachhang] [nullable]
  maQuan : int [FK -> cuahang] [nullable]
  maVoucher : int [FK -> voucher] [nullable]
  trangThai : OrderStatus
  tongTien : decimal
  thoiGianDat : Date
  thoiGianHenNhan : Date [nullable]
  loaiDonHang : string
  phuongThucThanhToan : string
  lyDoHuy : string [nullable]
  ghiChu : string [nullable]
}

class ChiTietDonHang {
  maChiTietDon : int [PK]
  maDonHang : int [FK -> donhang]
  maMonAn : int [FK -> monan] [nullable]
  tenMonAn : string
  gia : decimal
  soLuong : int
  trangThaiMon : string
  ghiChu : string [nullable]
}

class ThanhToan {
  maThanhToan : int [PK]
  maDonHang : int [FK -> donhang]
  taiKhoanThanhToan : string [nullable]
  soTien : decimal
  taiKhoanNhan : string [nullable]
  ngayThanhToan : Date
  trangThai : string
  noiDung : string [nullable]
  loaiThanhToan : string [nullable]
}

class HoanTien {
  maHoanTien : int [PK]
  maDonHang : int [FK -> donhang]
  maThanhToan : int [FK -> thanhtoan] [nullable]
  soTienHoan : decimal
  lyDoHoan : string [nullable]
  nguoiYeuCau : string
  trangThaiHoanTien : RefundStatus
  phuongThucHoan : string
  nganHangNhan : string [nullable]
  soTaiKhoanNhan : string [nullable]
  tenChuTaiKhoanNhan : string [nullable]
  maGiaoDichPayOS : string [nullable]
  thoiGianYeuCau : Date
  thoiGianHoan : Date [nullable]
  ghiChu : string [nullable]
  anhBienLai : string [nullable]
  maGiaoDichNganHang : string [nullable]
  lyDoKhieuNai : string [nullable]
  thoiGianKhieuNai : Date [nullable]
  thoiGianKhachXacNhan : Date [nullable]
}

Enums:
<<enumeration>> OrderStatus {
  CHO_THANH_TOAN
  CHO_XAC_NHAN
  DA_XAC_NHAN
  DANG_CHUAN_BI
  SAN_SANG
  HOAN_TAT
  DA_HUY
}

<<enumeration>> RefundStatus {
  CHO_XU_LY
  DANG_XU_LY
  HOAN_TIEN_THANH_CONG
  THAT_BAI
  CAN_DUYET_THU_CONG
  CHO_KHACH_XAC_NHAN
  TRANH_CHAP
}

Relationships:
KhachHang "0..1" --- "0..*" DonHang : dat don (association)
CuaHang "0..1" --- "0..*" DonHang : nhan don (association)
Voucher "0..1" --- "0..*" DonHang : ap dung cho (association)
DonHang "1" *-- "1..*" ChiTietDonHang : bao gom (composition)
MonAn "0..1" --- "0..*" ChiTietDonHang : duoc dat trong (association)
DonHang "1" --- "0..*" ThanhToan : thanh toan qua (association)
DonHang "1" --- "0..*" HoanTien : yeu cau hoan tien (association)
ThanhToan "0..1" --- "0..*" HoanTien : phat sinh hoan tien (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-06: Voucher & Đánh giá

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-06] Voucher va Danh gia".

Classes:
class KhachHang {
  maKhachHang : int [PK] (tham chieu tu DM-01)
}

class CuaHang {
  maQuan : int [PK] (tham chieu tu DM-02)
}

class MonAn {
  maMonAn : int [PK] (tham chieu tu DM-03)
}

class DonHang {
  maDonHang : int [PK] (tham chieu tu DM-05)
}

class Voucher {
  maVoucher : int [PK]
  maCode : string [unique]
  tenVoucher : string
  moTa : string [nullable]
  giamGia : decimal
  loaiGiam : LoaiGiamVoucher
  giaTriGiamToiDa : decimal [nullable]
  dieuKienDonToiThieu : decimal
  ngayTao : Date
  ngayBatDau : Date [nullable]
  ngayHetHan : Date [nullable]
  soLuongToiDa : int
  soLuongDaLuu : int
  soLuongDaSuDung : int
  trangThai : TrangThaiVoucher
  maQuan : int [FK -> cuahang] [nullable]
}

class KhachHangVoucher {
  maKhachHang : int [PK, FK -> khachhang]
  maVoucher : int [PK, FK -> voucher]
  ngayLuu : Date
  daSuDung : boolean
}

class DanhGia {
  maDanhGia : int [PK]
  maDonHang : int [FK -> donhang] [unique] [nullable]
  maQuan : int [FK -> cuahang] [nullable]
  maChiTietDon : int [FK -> chitietdonhang] [nullable]
  maKhachHang : int [FK -> khachhang] [nullable]
  soLuongSao : int
  nhanXet : string [nullable]
  ngayNhanXet : Date
  hinhAnh : string [nullable]
  phanHoi : string [nullable]
  ngayPhanHoi : Date [nullable]
  isEdited : boolean
  updatedAt : Date
  isHidden : boolean
  lyDoAn : string [nullable]
}

class DanhGiaMon {
  maDanhGiaMon : int [PK]
  maDanhGia : int [FK -> danhgia]
  maMon : int [FK -> monan]
  soLuongSao : int
  nhanXet : string [nullable]
}

Enums:
<<enumeration>> LoaiGiamVoucher {
  VND
  PERCENT
}

<<enumeration>> TrangThaiVoucher {
  HOAT_DONG
  TAM_TAT
}

Relationships:
CuaHang "0..1" --- "0..*" Voucher : phat hanh (association)
KhachHang "1" *-- "0..*" KhachHangVoucher : luu vao vi (composition)
Voucher "1" --- "0..*" KhachHangVoucher : duoc luu boi (association)
DonHang "0..1" --- "0..1" DanhGia : duoc danh gia (association)
CuaHang "0..1" --- "0..*" DanhGia : nhan danh gia (association)
KhachHang "0..1" --- "0..*" DanhGia : viet danh gia (association)
DanhGia "1" *-- "0..*" DanhGiaMon : danh gia chi tiet (composition)
MonAn "1" --- "0..*" DanhGiaMon : duoc danh gia (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-07: Thông báo & Cấu hình hệ thống

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-07] Thong bao va Cau hinh he thong".

Classes:
class TaiKhoan {
  maTaiKhoan : int [PK] (tham chieu tu DM-01)
}

class Notification {
  id : int [PK]
  recipientId : int
  recipientRole : string
  type : NotificationType
  title : string
  body : string
  titleEn : string [nullable]
  bodyEn : string [nullable]
  data : jsonb [nullable]
  target : NotificationTarget
  targetValue : string [nullable]
  status : NotificationStatus
  scheduledAt : Date [nullable]
  sentAt : Date [nullable]
  createdBy : int [FK -> taikhoan] [nullable]
  sentCount : int
  readCount : int
  failedCount : int
  isRead : boolean
  readAt : Date [nullable]
  createdAt : Date
}

class UserNotification {
  id : int [PK]
  userId : int [FK -> taikhoan]
  notificationId : int [FK -> notifications]
  isRead : boolean
  readAt : Date [nullable]
  createdAt : Date
}

class Banner {
  maBanner : int [PK]
  tieuDe : string
  phuDe : string [nullable]
  hinhAnh : string
  lienKet : string [nullable]
  mauSac : string
  thuTu : int
  trangThai : string
  loaiBanner : string
  ngayTao : Date
}

class AppVersion {
  id : int [PK]
  platform : string [unique]
  latestVersion : string
  minRequiredVersion : string
  storeUrl : string
  changelogVi : string [nullable]
  changelogEn : string [nullable]
  updatedAt : Date
}

class ThongTinHeThong {
  id : int [PK]
  tenungdung : string
  slogan : string
  badge : string
  sub_badge : string
  hinhanh : string [nullable]
  sumenh_tieude : string
  sumenh_phude : string
  sumenh_noidung : string
  giatricotloi : jsonb [nullable]
  hotline : string
  email : string
  website : string
  diachi : string
  phienban : string
  banquyen : string
  updated_at : Date
}

Enums:
<<enumeration>> NotificationType {
  order_ready
  order_cancelled
  refund
  system
  update
}

<<enumeration>> NotificationStatus {
  draft
  scheduled
  sent
  failed
}

<<enumeration>> NotificationTarget {
  ALL
  ROLE
  USER
  VERSION_LT
}

Relationships:
TaiKhoan "0..1" --- "0..*" Notification : tao thong bao (association)
Notification "1" *-- "0..*" UserNotification : phan phoi (composition)
TaiKhoan "1" --- "0..*" UserNotification : nhan thong bao (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### DM-08: Hỗ trợ khách hàng (FAQ, Góp ý & Ticket)

```
Draw a UML Class Diagram (Domain Model) named "cd [DM-08] Ho tro khach hang".

Classes:
class TaiKhoan {
  maTaiKhoan : int [PK] (tham chieu tu DM-01)
}

class DonHang {
  maDonHang : int [PK] (tham chieu tu DM-05)
}

class SupportConfig {
  id : int [PK]
  hotline : string
  gioLamViec : string
  emailHoTro : string
  updatedAt : Date
}

class SupportFaqGroup {
  maNhom : int [PK]
  tenNhom : string
  thuTu : int
  kichHoat : boolean
  ngayTao : Date
}

class SupportFaq {
  maFaq : int [PK]
  maNhom : int [FK -> ho_tro_faq_nhom]
  cauHoi : string
  cauTraLoi : string
  thuTu : int
  kichHoat : boolean
  ngayTao : Date
  ngayCapNhat : Date
}

class SupportFeedback {
  maGopY : int [PK]
  maTaiKhoan : int [FK -> taikhoan] [nullable]
  hoTen : string [nullable]
  sdt : string [nullable]
  loaiGopY : string
  noiDung : string
  danhGiaSao : int [nullable]
  danhSachAnh : jsonb [nullable]
  trangThai : string
  ghiChuAdmin : string [nullable]
  ngayTao : Date
}

class SupportTicket {
  maPhieu : int [PK]
  maTaiKhoan : int [FK -> taikhoan]
  tieuDe : string [nullable]
  loaiSuCo : string
  moTa : string
  maDonHang : int [FK -> donhang] [nullable]
  danhSachAnh : jsonb [nullable]
  trangThai : TicketStatus
  soTinChuaDocAdmin : int
  soTinChuaDocUser : int
  tinNhanCuoi : string [nullable]
  thoiGianTinCuoi : Date [nullable]
  ngayTao : Date
  ngayCapNhat : Date
}

class SupportTicketMessage {
  maTinNhan : int [PK]
  maPhieu : int [FK -> ho_tro_phieu]
  maTaiKhoanGui : int [FK -> taikhoan]
  vaiTroGui : MessageSenderRole
  noiDung : string
  danhSachAnh : jsonb [nullable]
  daXem : boolean
  thoiGianXem : Date [nullable]
  ngayTao : Date
}

Enums:
<<enumeration>> TicketStatus {
  MOI
  DANG_XU_LY
  DA_GIAI_QUYET
  DA_DONG
}

<<enumeration>> MessageSenderRole {
  USER
  ADMIN
  STORE
}

<<enumeration>> FeedbackStatus {
  CHUA_XEM
  DA_XEM
  DA_XU_LY
}

Relationships:
SupportFaqGroup "1" *-- "0..*" SupportFaq : chua cau hoi (composition)
TaiKhoan "0..1" --- "0..*" SupportFeedback : gui gop y (association)
TaiKhoan "1" --- "0..*" SupportTicket : tao phieu ho tro (association)
DonHang "0..1" --- "0..*" SupportTicket : lien quan don hang (association)
SupportTicket "1" *-- "0..*" SupportTicketMessage : chua tin nhan (composition)
TaiKhoan "1" --- "0..*" SupportTicketMessage : gui tin nhan (association)

Draw all classes with full attributes compartments visible and show multiplicity on both association ends. CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

## GIAI ĐOẠN 4: BÁO CÁO RÀ SOÁT CUỐI

### 1. Kiểm tra độ phủ Entity (37/37 entity — khớp 100%)
- **DM-01 (5):** `TaiKhoan`, `KhachHang`, `Otp`, `DeviceToken`, `NhatKyHoatDong`
- **DM-02 (5):** `CuaHang`, `NhanVien`, `LoaiHinhQuan`, `DonDangKyCuaHang`, `DieuKhoanChinhSach`
- **DM-03 (5):** `DanhMuc`, `MonAn`, `MonAnDanhMuc`, `GioHang`, `ChiTietGioHang`
- **DM-04 (3):** `Ban`, `DatBan`, `ThongKe`
- **DM-05 (4):** `DonHang`, `ChiTietDonHang`, `ThanhToan`, `HoanTien`
- **DM-06 (4):** `Voucher`, `KhachHangVoucher`, `DanhGia`, `DanhGiaMon`
- **DM-07 (5):** `Notification`, `UserNotification`, `Banner`, `AppVersion`, `ThongTinHeThong`
- **DM-08 (6):** `SupportConfig`, `SupportFaqGroup`, `SupportFaq`, `SupportFeedback`, `SupportTicket`, `SupportTicketMessage`
- **Tổng:** 5 + 5 + 5 + 3 + 4 + 4 + 5 + 6 = **37 entity**.

### 2. Kiểm tra FK & Enum
- Tất cả các FK vật lý (`@ManyToOne`/`@OneToOne`) và FK logic (cột `ma*`/`user_id`/`created_by` không gắn decorator TypeORM) đều đã có quan hệ tương ứng trong các sơ đồ DM-01 đến DM-08.
- Tất cả Enum và hằng số trạng thái (`LoaiTaiKhoan`, `TrangThaiTaiKhoan`, `TrangThaiDonDangKy`, `LoaiTaiLieuPhapLy`, `TrangThaiPhienBan`, `TrangThaiMonAn`, `TrangThaiBan`, `TrangThaiDatBan`, `OrderStatus`, `RefundStatus`, `LoaiGiamVoucher`, `TrangThaiVoucher`, `NotificationType`, `NotificationStatus`, `NotificationTarget`, `TicketStatus`, `MessageSenderRole`, `FeedbackStatus`) đều được liệt kê đầy đủ theo giá trị trong code.

### 3. Những điểm không chắc chắn / mâu thuẫn giữa Entity, Migration và Model Flutter
1. **Giỏ hàng (`giohang`, `chitietgiohang`) vs Mobile (`CartProvider`, `CartItemModel`):** Database có 2 bảng `giohang` và `chitietgiohang` kèm TypeORM Entity, nhưng app Flutter hiện quản lý giỏ hàng hoàn toàn ở client (`CartProvider` trong RAM) và gửi thẳng danh sách món lên `POST /api/v1/orders` khi đặt hàng.
2. **Đặt bàn (`datban`) chưa có trong `schema_full.sql`:** `schema_full.sql` có 16 bảng (gồm `ban`), nhưng `datban`, `dondangkycuahang`, `dieu_khoan_chinh_sach`, `loai_hinh_quan`, `hoantien`, `danhgia_mon`, hệ thống hỗ trợ (`ho_tro_*`), thông báo (`notifications`, `user_notifications`, `device_tokens`, `app_versions`, `thong_tin_he_thong`) được tạo qua migration hoặc script riêng.
3. **Nhiều cột FK chưa khai báo decorator `@ManyToOne` / `@OneToOne` trong TypeORM:** Các entity như `CuaHangModel.maTaiKhoan`, `DonHangModel.maKhachHang/maQuan/maVoucher`, `ChiTietDonHangModel.maDonHang/maMonAn`, `ThanhToanModel.maDonHang`, `DanhGiaModel.maDonHang/maQuan/maKhachHang`, `VoucherModel.maQuan`, `BanModel.maQuan`, `ThongKeModel.maQuan` được định nghĩa dưới dạng cột scalar `number` và join thủ công qua QueryBuilder hoặc bảng SQL.
4. **Ràng buộc `UNIQUE` trên `danhgia.madonhang`:** Entity `DanhGiaModel` không ghi `unique: true` trên decorator `@Column`, nhưng Migration `001_add_unique_madonhang_to_danhgia.sql` đã thêm constraint `uq_danhgia_madonhang` (1 đơn hàng tối đa 1 đánh giá).
5. **Khóa ngoại `hoantien.mathanhtoan`:** Migration `005_add_optional_foreign_keys_and_indexes.sql` có chú thích *"KHÔNG TỰ ĐỘNG CHẠY NẾU CHƯA ĐƯỢC DUYỆT"* — nên constraint `fk_hoantien_thanhtoan` có thể chưa được apply lên DB thực tế nếu chưa chạy tay.
6. **Model Flutter không có bảng DB:** `PlaceModel`, `RouteModel`, `PaymentMethodModel` là model phục vụ bản đồ/tuyến đường và UI thanh toán phía client.



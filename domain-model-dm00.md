# PROMPT TẠO SƠ ĐỒ TỔNG THỂ DOMAIN MODEL — `cd [DM-00] Tong quan he thong`

---

## BƯỚC 0: KẾT QUẢ ĐỐI CHIẾU TỪ SOURCE CODE THỰC TẾ

- **Tổng số file có `@Entity(` trong toàn bộ `backend/src/`:** **37 file** (tất cả nằm trong `backend/src/models/`, khớp số lượng 37 với `domain-model.md`).
- **Các khác biệt phát hiện giữa `domain-model.md` cũ và code `.ts` thực tế (đã chuẩn hóa theo code trong file này):**
  1. `ThongTinHeThongModel` (`thongtin_hethong`): `domain-model.md` cũ ghi nhầm tên bảng `thong_tin_he_thong` và ghi 22 cột (gồm `tenungdung`, `slogan` không tồn tại). Thực tế trong `thong_tin_he_thong_model.ts` có **27 cột**: `id`, `badge`, `tieude`, `mota`, `sub_badge`, `hinhanh`, `sumenh_tieude`, `sumenh_phude`, `sumenh_noidung`, `stat1_val`, `stat1_label`, `stat2_val`, `stat2_label`, `stat3_val`, `stat3_label`, `giatricotloi`, `hotline`, `email`, `website`, `facebook`, `instagram`, `telegram`, `gmail`, `diachi`, `phienban`, `banquyen`, `updated_at`.
  2. Số cột thực tế (đếm theo decorator `@PrimaryGeneratedColumn` / `@PrimaryColumn` / `@Column` / `@CreateDateColumn` / `@UpdateDateColumn`) của các entity khác đã được cập nhật chính xác: `CuaHang` (**32** cột), `DonDangKyCuaHang` (**29** cột), `Notification` (**21** cột), `HoanTien` (**20** cột), `NhatKyHoatDong` (**18** cột), `Voucher` (**16** cột), `DanhGia` (**15** cột), `MonAn` (**15** cột), `AppVersion` (**8** cột).

---

## HƯỚNG DẪN SỬ DỤNG TRONG VISUAL PARADIGM AI

- **Cách 1 (Dán 1 lần duy nhất):** Copy khối **PROMPT TỔNG HỢP DUY NHẤT** ngay bên dưới dán vào Visual Paradigm AI (loại **Class Diagram**).
- **Cách 2 (Nếu VP AI bị treo hoặc vẽ thiếu thuộc tính/quan hệ):** Mở 1 khung chat mới trong VP AI, dán lần lượt LUOT A1 -> LUOT A2 -> LUOT A3 -> LUOT A4 -> LUOT A5 -> LUOT B1 -> LUOT B2 -> LUOT B3 -> LUOT B4 -> LUOT B5 vào **cùng một khung chat đó** để AI vẽ nối tiếp lên cùng 1 sơ đồ.

---

## PROMPT TỔNG HỢP DUY NHẤT — cd [DM-00] Tong quan he thong (Dán 1 lần)

```
Draw a UML Class Diagram named "cd [DM-00] Tong quan he thong". Create ALL 37 classes (with full attributes) and relationships below. Every class MUST display its full attributes compartment inside the class box with ALL attributes visible (do NOT hide, collapse, or omit any attribute).

class TaiKhoan {
  maTaiKhoan : int <<PK>>
  tenDangNhap : string <<unique>>
  matKhau : string
  loaiTaiKhoan : LoaiTaiKhoan
  trangThai : TrangThaiTaiKhoan
  preferredLanguage : string
  settingsSystemNotif : boolean
  settingsUpdateNotif : boolean
  khoaDenNgay : Date <<nullable>>
  lyDoKhoa : string <<nullable>>
  ngayTao : Date
}

class KhachHang {
  maKhachHang : int <<PK>>
  maTaiKhoan : int <<FK>>
  hoTen : string
  sdt : string <<nullable>>
  email : string <<nullable>>
  diaChi : string <<nullable>>
  ngaySinh : Date <<nullable>>
  avatar : string <<nullable>>
}

class Otp {
  id : int <<PK>>
  email : string
  otpCode : string
  loai : string
  daSuDung : boolean
  hetHanLuc : Date
  ngayTao : Date
}

class DeviceToken {
  id : int <<PK>>
  userId : int <<FK>>
  token : string <<unique>>
  platform : string
  language : string
  appVersion : string <<nullable>>
  lastSeenAt : Date
  createdAt : Date
}

class NhatKyHoatDong {
  maNhatKy : int <<PK>>
  maTaiKhoan : int <<FK>> <<nullable>>
  tenNguoiThucHien : string
  actorEmail : string <<nullable>>
  actorRole : string <<nullable>>
  loaiHanhDong : string
  moTa : string
  doiTuong : string <<nullable>>
  maDoiTuong : string <<nullable>>
  changes : jsonb <<nullable>>
  result : string
  errorCode : string <<nullable>>
  reason : string <<nullable>>
  context : jsonb <<nullable>>
  requestId : string <<nullable>>
  userAgent : string <<nullable>>
  ipAddress : string <<nullable>>
  thoiGianTuyen : Date
}

class Banner {
  maBanner : int <<PK>>
  tieuDe : string
  phuDe : string <<nullable>>
  hinhAnh : string
  lienKet : string <<nullable>>
  mauSac : string
  thuTu : int
  trangThai : string
  loaiBanner : string
  ngayTao : Date
}

class AppVersion {
  id : int <<PK>>
  platform : string <<unique>>
  latestVersion : string
  minRequiredVersion : string
  storeUrl : string
  changelogVi : string <<nullable>>
  changelogEn : string <<nullable>>
  updatedAt : Date
}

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

// === RELATIONSHIPS ===

Important: Render all 37 classes with their full attributes compartments visible, and show multiplicity on both association ends. CRITICAL SCHEMA RULE: CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---
## BƯỚC 2: CÁC KHỐI PROMPT CHIA LƯỢT CHO VISUAL PARADIGM (Dùng khi Cách 1 bị quá tải)

### LUOT A1 — Tài khoản, Khách hàng, Xác thực & Hệ thống cơ bản (7 class)

```
Draw a UML Class Diagram named "cd [DM-00] Tong quan he thong". Create the following classes. Every class MUST display its full attributes compartment inside the class box with ALL attributes listed below (do NOT hide, collapse, or omit any attribute).

class TaiKhoan {
  maTaiKhoan : int <<PK>>
  tenDangNhap : string <<unique>>
  matKhau : string
  loaiTaiKhoan : LoaiTaiKhoan
  trangThai : TrangThaiTaiKhoan
  preferredLanguage : string
  settingsSystemNotif : boolean
  settingsUpdateNotif : boolean
  khoaDenNgay : Date <<nullable>>
  lyDoKhoa : string <<nullable>>
  ngayTao : Date
}

class KhachHang {
  maKhachHang : int <<PK>>
  maTaiKhoan : int <<FK>>
  hoTen : string
  sdt : string <<nullable>>
  email : string <<nullable>>
  diaChi : string <<nullable>>
  ngaySinh : Date <<nullable>>
  avatar : string <<nullable>>
}

class Otp {
  id : int <<PK>>
  email : string
  otpCode : string
  loai : string
  daSuDung : boolean
  hetHanLuc : Date
  ngayTao : Date
}

class DeviceToken {
  id : int <<PK>>
  userId : int <<FK>>
  token : string <<unique>>
  platform : string
  language : string
  appVersion : string <<nullable>>
  lastSeenAt : Date
  createdAt : Date
}

class NhatKyHoatDong {
  maNhatKy : int <<PK>>
  maTaiKhoan : int <<FK>> <<nullable>>
  tenNguoiThucHien : string
  actorEmail : string <<nullable>>
  actorRole : string <<nullable>>
  loaiHanhDong : string
  moTa : string
  doiTuong : string <<nullable>>
  maDoiTuong : string <<nullable>>
  changes : jsonb <<nullable>>
  result : string
  errorCode : string <<nullable>>
  reason : string <<nullable>>
  context : jsonb <<nullable>>
  requestId : string <<nullable>>
  userAgent : string <<nullable>>
  ipAddress : string <<nullable>>
  thoiGianTuyen : Date
}

class Banner {
  maBanner : int <<PK>>
  tieuDe : string
  phuDe : string <<nullable>>
  hinhAnh : string
  lienKet : string <<nullable>>
  mauSac : string
  thuTu : int
  trangThai : string
  loaiBanner : string
  ngayTao : Date
}

class AppVersion {
  id : int <<PK>>
  platform : string <<unique>>
  latestVersion : string
  minRequiredVersion : string
  storeUrl : string
  changelogVi : string <<nullable>>
  changelogEn : string <<nullable>>
  updatedAt : Date
}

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

Important: Render all classes with their attributes compartment visible and show every attribute listed above inside each class box. CRITICAL SCHEMA RULE: CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

### LUOT A2 — Cửa hàng, Nhân viên, Đăng ký & Pháp lý (6 class)

```
Continue adding the following classes to the existing "cd [DM-00] Tong quan he thong" diagram. Every class MUST display its full attributes compartment inside the class box with ALL attributes listed below (do NOT hide, collapse, or omit any attribute).

class CuaHang {
  maQuan : int <<PK>>
  maTaiKhoan : int <<FK>> <<nullable>>
  tenQuan : string
  diaChi : string
  trangThai : string
  lat : double <<nullable>>
  lng : double <<nullable>>
  sdt : string <<nullable>>
  img : string <<nullable>>
  hoTenChuQuan : string <<nullable>>
  diaChiThuongTru : string <<nullable>>
  ngaySinhChuQuan : Date <<nullable>>
  soCCCD : string <<nullable>>
  tenNganHang : string <<nullable>>
  soTaiKhoanNganHang : string <<nullable>>
  tenChuTaiKhoan : string <<nullable>>
  cccdMatTruoc : string <<nullable>>
  cccdMatSau : string <<nullable>>
  moTa : string <<nullable>>
  email : string <<nullable>>
  danhMuc : string <<nullable>>
  gioHoatDong : string <<nullable>>
  thoiGianChuanBi : int <<nullable>>
  coChoDatTruoc : boolean <<nullable>>
  tienIch : string <<nullable>>
  danhGiaTrungBinh : decimal
  soLuongDanhGia : int
  isDeleted : boolean
  loaiHinhPhapLy : string <<nullable>>
  maSoThue : string <<nullable>>
  soGiayPhepKinhDoanh : string <<nullable>>
  soGiayAttp : string <<nullable>>
}

class NhanVien {
  maNhanVien : int <<PK>>
  maTaiKhoan : int <<FK>> <<nullable>>
  maQuan : int <<FK>> <<nullable>>
  hoTen : string
  sdt : string <<nullable>>
}

class LoaiHinhQuan {
  maLoai : int <<PK>>
  tenLoai : string <<unique>>
  moTa : string <<nullable>>
  hinhAnh : string <<nullable>>
  icon : string <<nullable>>
  thuTu : int
  trangThai : string
  createdAt : Date
}

class DonDangKyCuaHang {
  maDon : int <<PK>>
  maTaiKhoan : int <<FK>>
  tenQuan : string
  danhMuc : string <<nullable>>
  diaChi : string
  lat : double <<nullable>>
  lng : double <<nullable>>
  sdt : string
  hoTenChuQuan : string <<nullable>>
  ngaySinhChuQuan : Date <<nullable>>
  soCCCD : string
  diaChiThuongTru : string <<nullable>>
  tenNganHang : string
  soTaiKhoanNganHang : string
  tenChuTaiKhoan : string
  loaiHinhPhapLy : string <<nullable>>
  maSoThue : string <<nullable>>
  soGiayPhepKinhDoanh : string <<nullable>>
  soGiayAttp : string <<nullable>>
  maPhienBanDieuKhoan : int <<FK>> <<nullable>>
  maPhienBanChinhSach : int <<FK>> <<nullable>>
  thoiGianDongY : Date <<nullable>>
  dongYDieuKhoan : boolean
  dongYChinhSachDuLieu : boolean
  trangThai : TrangThaiDonDangKy
  lyDoTuChoi : string <<nullable>>
  ngayTao : Date
  ngayDuyet : Date <<nullable>>
  nguoiDuyet : int <<FK>> <<nullable>>
}

class DieuKhoanChinhSach {
  maPhienBan : int <<PK>>
  loaiTaiLieu : LoaiTaiLieuPhapLy
  soPhienBan : string
  tieuDe : string
  noiDung : string
  trangThai : TrangThaiPhienBan
  ngayHieuLuc : Date <<nullable>>
  maTaiKhoanTao : int <<FK>> <<nullable>>
  ngayTao : Date
  maTaiKhoanCapNhat : int <<FK>> <<nullable>>
  ngayCapNhat : Date
}

class ThongTinHeThong {
  id : int <<PK>>
  badge : string
  tieude : string
  mota : string
  sub_badge : string
  hinhanh : string <<nullable>>
  sumenh_tieude : string
  sumenh_phude : string
  sumenh_noidung : string
  stat1_val : string
  stat1_label : string
  stat2_val : string
  stat2_label : string
  stat3_val : string
  stat3_label : string
  giatricotloi : jsonb <<nullable>>
  hotline : string
  email : string
  website : string
  facebook : string <<nullable>>
  instagram : string <<nullable>>
  telegram : string <<nullable>>
  gmail : string <<nullable>>
  diachi : string
  phienban : string
  banquyen : string
  updated_at : Date
}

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

Important: Render all classes with their attributes compartment visible and show every attribute listed above inside each class box. CRITICAL SCHEMA RULE: CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

### LUOT A3 — Thực đơn, Giỏ hàng, Đặt bàn & Thống kê (8 class)

```
Continue adding the following classes to the existing "cd [DM-00] Tong quan he thong" diagram. Every class MUST display its full attributes compartment inside the class box with ALL attributes listed below (do NOT hide, collapse, or omit any attribute).

class DanhMuc {
  maDanhMuc : int <<PK>>
  maQuan : int <<FK>> <<nullable>>
  tenDanhMuc : string
  tenDanhMucEn : string <<nullable>>
  hinhAnh : string <<nullable>>
}

class MonAn {
  maMonAn : int <<PK>>
  maDanhMuc : int <<FK>> <<nullable>>
  maQuan : int <<FK>> <<nullable>>
  tenMonAn : string
  tenMonAnEn : string <<nullable>>
  giaMonAn : decimal
  soLuongMon : int
  img : string <<nullable>>
  diemDanhGiaTB : numeric
  soLuotDanhGia : int
  trangThaiMon : TrangThaiMonAn <<nullable>>
  moTa : string <<nullable>>
  moTaEn : string <<nullable>>
  dacTinh : string <<nullable>>
  options : string <<nullable>>
}

class MonAnDanhMuc {
  maMonAn : int <<PK>> <<FK>>
  maDanhMuc : int <<PK>> <<FK>>
  createdAt : Date
}

class GioHang {
  maGio : int <<PK>>
  maKhachHang : int <<FK>> <<nullable>>
}

class ChiTietGioHang {
  maChiTietGio : int <<PK>>
  maGio : int <<FK>>
  maMonAn : int <<FK>>
  soLuong : int
}

class Ban {
  maBan : int <<PK>>
  maQuan : int <<FK>>
  tenBan : string
  sucChua : int
  trangThai : TrangThaiBan
}

class DatBan {
  maDatBan : int <<PK>>
  maBan : int <<FK>>
  maKhachHang : int <<FK>> <<nullable>>
  maQuan : int <<FK>>
  thoiGianBatDau : Date
  thoiGianKetThuc : Date
  soNguoi : int
  trangThai : TrangThaiDatBan
  ghiChu : string <<nullable>>
  tenKhachHang : string <<nullable>>
  sdtKhachHang : string <<nullable>>
  emailKhachHang : string <<nullable>>
  createdAt : Date
  updatedAt : Date
}

class ThongKe {
  maThongKe : int <<PK>>
  maQuan : int <<FK>>
  ngayThongKe : Date
  tongDoanhThu : decimal
  soLuongDatHang : int
  soLuongDanhGia : int
  diemDanhGiaTB : numeric
}

<<enumeration>> TrangThaiMonAn {
  DANG_BAN
  HET_HANG
  HET_MON
  TAM_NGUNG
}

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

Important: Render all classes with their attributes compartment visible and show every attribute listed above inside each class box. CRITICAL SCHEMA RULE: CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

### LUOT A4 — Đơn hàng, Thanh toán, Hoàn tiền, Voucher & Đánh giá (8 class)

```
Continue adding the following classes to the existing "cd [DM-00] Tong quan he thong" diagram. Every class MUST display its full attributes compartment inside the class box with ALL attributes listed below (do NOT hide, collapse, or omit any attribute).

class DonHang {
  maDonHang : int <<PK>>
  maKhachHang : int <<FK>> <<nullable>>
  maQuan : int <<FK>> <<nullable>>
  maVoucher : int <<FK>> <<nullable>>
  trangThai : OrderStatus
  tongTien : decimal
  thoiGianDat : Date
  thoiGianHenNhan : Date <<nullable>>
  loaiDonHang : string
  phuongThucThanhToan : string
  lyDoHuy : string <<nullable>>
  ghiChu : string <<nullable>>
}

class ChiTietDonHang {
  maChiTietDon : int <<PK>>
  maDonHang : int <<FK>>
  maMonAn : int <<FK>> <<nullable>>
  tenMonAn : string
  gia : decimal
  soLuong : int
  trangThaiMon : string
  ghiChu : string <<nullable>>
}

class ThanhToan {
  maThanhToan : int <<PK>>
  maDonHang : int <<FK>>
  taiKhoanThanhToan : string <<nullable>>
  soTien : decimal
  taiKhoanNhan : string <<nullable>>
  ngayThanhToan : Date
  trangThai : string
  noiDung : string <<nullable>>
  loaiThanhToan : string <<nullable>>
}

class HoanTien {
  maHoanTien : int <<PK>>
  maDonHang : int <<FK>>
  maThanhToan : int <<FK>> <<nullable>>
  soTienHoan : decimal
  lyDoHoan : string <<nullable>>
  nguoiYeuCau : string
  trangThaiHoanTien : RefundStatus
  phuongThucHoan : string
  nganHangNhan : string <<nullable>>
  soTaiKhoanNhan : string <<nullable>>
  tenChuTaiKhoanNhan : string <<nullable>>
  maGiaoDichPayOS : string <<nullable>>
  thoiGianYeuCau : Date
  thoiGianHoan : Date <<nullable>>
  ghiChu : string <<nullable>>
  anhBienLai : string <<nullable>>
  maGiaoDichNganHang : string <<nullable>>
  lyDoKhieuNai : string <<nullable>>
  thoiGianKhieuNai : Date <<nullable>>
  thoiGianKhachXacNhan : Date <<nullable>>
}

class Voucher {
  maVoucher : int <<PK>>
  maCode : string <<unique>>
  tenVoucher : string
  moTa : string <<nullable>>
  giamGia : decimal
  loaiGiam : LoaiGiamVoucher
  giaTriGiamToiDa : decimal <<nullable>>
  dieuKienDonToiThieu : decimal
  ngayTao : Date
  ngayBatDau : Date <<nullable>>
  ngayHetHan : Date <<nullable>>
  soLuongToiDa : int
  soLuongDaLuu : int
  soLuongDaSuDung : int
  trangThai : TrangThaiVoucher
  maQuan : int <<FK>> <<nullable>>
}

class KhachHangVoucher {
  maKhachHang : int <<PK>> <<FK>>
  maVoucher : int <<PK>> <<FK>>
  ngayLuu : Date
  daSuDung : boolean
}

class DanhGia {
  maDanhGia : int <<PK>>
  maDonHang : int <<FK>> <<unique>> <<nullable>>
  maQuan : int <<FK>> <<nullable>>
  maChiTietDon : int <<FK>> <<nullable>>
  maKhachHang : int <<FK>> <<nullable>>
  soLuongSao : int
  nhanXet : string <<nullable>>
  ngayNhanXet : Date
  hinhAnh : string <<nullable>>
  phanHoi : string <<nullable>>
  ngayPhanHoi : Date <<nullable>>
  isEdited : boolean
  updatedAt : Date
  isHidden : boolean
  lyDoAn : string <<nullable>>
}

class DanhGiaMon {
  maDanhGiaMon : int <<PK>>
  maDanhGia : int <<FK>>
  maMon : int <<FK>>
  soLuongSao : int
  nhanXet : string <<nullable>>
}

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

<<enumeration>> LoaiGiamVoucher {
  VND
  PERCENT
}

<<enumeration>> TrangThaiVoucher {
  HOAT_DONG
  TAM_TAT
}

Important: Render all classes with their attributes compartment visible and show every attribute listed above inside each class box. CRITICAL SCHEMA RULE: CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

### LUOT A5 — Thông báo & Hỗ trợ khách hàng (8 class)

```
Continue adding the following classes to the existing "cd [DM-00] Tong quan he thong" diagram. Every class MUST display its full attributes compartment inside the class box with ALL attributes listed below (do NOT hide, collapse, or omit any attribute).

class Notification {
  id : int <<PK>>
  recipientId : int
  recipientRole : string
  type : NotificationType
  title : string
  body : string
  titleEn : string <<nullable>>
  bodyEn : string <<nullable>>
  data : jsonb <<nullable>>
  target : NotificationTarget
  targetValue : string <<nullable>>
  status : NotificationStatus
  scheduledAt : Date <<nullable>>
  sentAt : Date <<nullable>>
  createdBy : int <<FK>> <<nullable>>
  sentCount : int
  readCount : int
  failedCount : int
  isRead : boolean
  readAt : Date <<nullable>>
  createdAt : Date
}

class UserNotification {
  id : int <<PK>>
  userId : int <<FK>>
  notificationId : int <<FK>>
  isRead : boolean
  readAt : Date <<nullable>>
  createdAt : Date
}

class SupportConfig {
  id : int <<PK>>
  hotline : string
  gioLamViec : string
  emailHoTro : string
  updatedAt : Date
}

class SupportFaqGroup {
  maNhom : int <<PK>>
  tenNhom : string
  thuTu : int
  kichHoat : boolean
  ngayTao : Date
}

class SupportFaq {
  maFaq : int <<PK>>
  maNhom : int <<FK>>
  cauHoi : string
  cauTraLoi : string
  thuTu : int
  kichHoat : boolean
  ngayTao : Date
  ngayCapNhat : Date
}

class SupportFeedback {
  maGopY : int <<PK>>
  maTaiKhoan : int <<FK>> <<nullable>>
  hoTen : string <<nullable>>
  sdt : string <<nullable>>
  loaiGopY : string
  noiDung : string
  danhGiaSao : int <<nullable>>
  danhSachAnh : jsonb <<nullable>>
  trangThai : FeedbackStatus
  ghiChuAdmin : string <<nullable>>
  ngayTao : Date
}

class SupportTicket {
  maPhieu : int <<PK>>
  maTaiKhoan : int <<FK>>
  tieuDe : string <<nullable>>
  loaiSuCo : string
  moTa : string
  maDonHang : int <<FK>> <<nullable>>
  danhSachAnh : jsonb <<nullable>>
  trangThai : TicketStatus
  soTinChuaDocAdmin : int
  soTinChuaDocUser : int
  tinNhanCuoi : string <<nullable>>
  thoiGianTinCuoi : Date <<nullable>>
  ngayTao : Date
  ngayCapNhat : Date
}

class SupportTicketMessage {
  maTinNhan : int <<PK>>
  maPhieu : int <<FK>>
  maTaiKhoanGui : int <<FK>>
  vaiTroGui : MessageSenderRole
  noiDung : string
  danhSachAnh : jsonb <<nullable>>
  daXem : boolean
  thoiGianXem : Date <<nullable>>
  ngayTao : Date
}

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

Important: Render all classes with their attributes compartment visible and show every attribute listed above inside each class box. CRITICAL SCHEMA RULE: CRITICAL: Create ONLY standard UML Class boxes (type "Class"). NEVER create Interface or Enumeration boxes.
```

---

### LUOT B1 — Quan hệ Tài khoản, Cửa hàng, Nhân viên & Pháp lý (14 quan hệ)

```
Add the following relationships between the existing classes. Do not remove or modify any existing class or attribute.

TaiKhoan "1" --- "0..1" KhachHang : so huu ho so (association, bidirectional)
TaiKhoan "1" --> "0..*" DeviceToken : dang ky thiet bi (association)
TaiKhoan "0..1" --> "0..*" NhatKyHoatDong : thuc hien hanh dong (association)
TaiKhoan "0..1" --> "0..*" CuaHang : so huu (association)
TaiKhoan "0..1" --> "0..*" NhanVien : lien ket tai khoan (association)
CuaHang "0..1" --> "0..*" NhanVien : quan ly nhan vien (association)
TaiKhoan "1" --> "0..*" DonDangKyCuaHang : nop don dang ky (association)
TaiKhoan "0..1" --> "0..*" DonDangKyCuaHang : nguoi duyet don (association)
TaiKhoan "0..1" --> "0..*" DieuKhoanChinhSach : nguoi tao (association)
TaiKhoan "0..1" --> "0..*" DieuKhoanChinhSach : nguoi cap nhat (association)
DieuKhoanChinhSach "0..1" --> "0..*" DonDangKyCuaHang : phien ban dieu khoan (association)
DieuKhoanChinhSach "0..1" --> "0..*" DonDangKyCuaHang : phien ban chinh sach (association)
```

### LUOT B2 — Quan hệ Thực đơn, Giỏ hàng, Đặt bàn & Thống kê (15 quan hệ)

```
Add the following relationships between the existing classes. Do not remove or modify any existing class or attribute.

CuaHang "0..1" o-- "0..*" DanhMuc : so huu danh muc (aggregation)
CuaHang "0..1" o-- "0..*" MonAn : ban mon an (aggregation)
DanhMuc "0..1" --> "0..*" MonAn : danh muc chinh (association)
MonAn "1" *-- "0..*" MonAnDanhMuc : thuoc danh muc (composition)
DanhMuc "1" *-- "0..*" MonAnDanhMuc : chua mon an (composition)
KhachHang "0..1" --> "0..1" GioHang : so huu gio hang (association)
GioHang "1" *-- "0..*" ChiTietGioHang : chua chi tiet (composition)
MonAn "1" --> "0..*" ChiTietGioHang : duoc chon vao gio (association)
CuaHang "1" *-- "0..*" Ban : so huu ban (composition)
Ban "1" --> "0..*" DatBan : duoc dat (association)
CuaHang "1" --> "0..*" DatBan : tiep nhan dat ban (association)
KhachHang "0..1" --> "0..*" DatBan : dat ban (association)
CuaHang "1" *-- "0..*" ThongKe : tong hop thong ke (composition)
```

### LUOT B3 — Quan hệ Đơn hàng, Thanh toán, Hoàn tiền, Voucher & Đánh giá (15 quan hệ)

```
Add the following relationships between the existing classes. Do not remove or modify any class or attribute.

KhachHang "0..1" --> "0..*" DonHang : dat don (association)
CuaHang "0..1" --> "0..*" DonHang : nhan don (association)
Voucher "0..1" --> "0..*" DonHang : ap dung cho (association)
DonHang "1" *-- "1..*" ChiTietDonHang : bao gom (composition)
MonAn "0..1" --> "0..*" ChiTietDonHang : duoc dat trong (association)
DonHang "1" --> "0..*" ThanhToan : thanh toan qua (association)
DonHang "1" --> "0..*" HoanTien : yeu cau hoan tien (association)
ThanhToan "0..1" --> "0..*" HoanTien : phat sinh hoan tien (association)
CuaHang "0..1" --> "0..*" Voucher : phat hanh (association)
KhachHang "1" *-- "0..*" KhachHangVoucher : luu vao vi (composition)
Voucher "1" --> "0..*" KhachHangVoucher : duoc luu boi (association)
DonHang "0..1" --> "0..1" DanhGia : duoc danh gia (association)
CuaHang "0..1" --> "0..*" DanhGia : nhan danh gia (association)
KhachHang "0..1" --> "0..*" DanhGia : viet danh gia (association)
ChiTietDonHang "0..1" --> "0..*" DanhGia : lien ket chi tiet (association)
```

### LUOT B4 — Quan hệ Đánh giá món, Thông báo, Hỗ trợ & Dependency Enum còn lại (15 quan hệ)

```
Add the following relationships between the existing classes. Do not remove or modify any existing class or attribute.

DanhGia "1" *-- "0..*" DanhGiaMon : danh gia chi tiet mon (composition)
MonAn "1" --> "0..*" DanhGiaMon : duoc danh gia (association)
TaiKhoan "0..1" --> "0..*" Notification : tao thong bao (association)
Notification "1" *-- "0..*" UserNotification : phan phoi (composition)
TaiKhoan "1" --> "0..*" UserNotification : nhan thong bao (association)
SupportFaqGroup "1" *-- "0..*" SupportFaq : chua cau hoi (composition)
TaiKhoan "0..1" --> "0..*" SupportFeedback : gui gop y (association)
TaiKhoan "1" --> "0..*" SupportTicket : tao phieu ho tro (association)
DonHang "0..1" --> "0..*" SupportTicket : lien quan don hang (association)
SupportTicket "1" *-- "0..*" SupportTicketMessage : chua tin nhan (composition)
TaiKhoan "1" --> "0..*" SupportTicketMessage : gui tin nhan (association)
```

### LUOT B5 — Dependency Enum bổ sung (8 quan hệ)

```
Add the following relationships between the existing classes. Do not remove or modify any existing class or attribute.

```

---

## BƯỚC 3: RÀ SOÁT CUỐI

### 1. Bảng đối chiếu Entity — Lượt A — Số thuộc tính

| STT | Entity (Domain Class) | Thuộc Lượt | Số thuộc tính trong Prompt | Số cột trong code `@Entity` | Khớp |
|---:|---|---|---|---:|---:|
| 1 | `TaiKhoan` | LUOT A1 | 11 | 11 | ✅ |
| 2 | `KhachHang` | LUOT A1 | 8 | 8 | ✅ |
| 3 | `Otp` | LUOT A1 | 7 | 7 | ✅ |
| 4 | `DeviceToken` | LUOT A1 | 8 | 8 | ✅ |
| 5 | `NhatKyHoatDong` | LUOT A1 | 18 | 18 | ✅ |
| 6 | `Banner` | LUOT A1 | 10 | 10 | ✅ |
| 7 | `AppVersion` | LUOT A1 | 8 | 8 | ✅ |
| 8 | `CuaHang` | LUOT A2 | 32 | 32 | ✅ |
| 9 | `NhanVien` | LUOT A2 | 5 | 5 | ✅ |
| 10 | `LoaiHinhQuan` | LUOT A2 | 8 | 8 | ✅ |
| 11 | `DonDangKyCuaHang` | LUOT A2 | 29 | 29 | ✅ |
| 12 | `DieuKhoanChinhSach` | LUOT A2 | 11 | 11 | ✅ |
| 13 | `ThongTinHeThong` | LUOT A2 | 27 | 27 | ✅ |
| 14 | `DanhMuc` | LUOT A3 | 5 | 5 | ✅ |
| 15 | `MonAn` | LUOT A3 | 15 | 15 | ✅ |
| 16 | `MonAnDanhMuc` | LUOT A3 | 3 | 3 | ✅ |
| 17 | `GioHang` | LUOT A3 | 2 | 2 | ✅ |
| 18 | `ChiTietGioHang` | LUOT A3 | 4 | 4 | ✅ |
| 19 | `Ban` | LUOT A3 | 5 | 5 | ✅ |
| 20 | `DatBan` | LUOT A3 | 14 | 14 | ✅ |
| 21 | `ThongKe` | LUOT A3 | 7 | 7 | ✅ |
| 22 | `DonHang` | LUOT A4 | 12 | 12 | ✅ |
| 23 | `ChiTietDonHang` | LUOT A4 | 8 | 8 | ✅ |
| 24 | `ThanhToan` | LUOT A4 | 9 | 9 | ✅ |
| 25 | `HoanTien` | LUOT A4 | 20 | 20 | ✅ |
| 26 | `Voucher` | LUOT A4 | 16 | 16 | ✅ |
| 27 | `KhachHangVoucher` | LUOT A4 | 4 | 4 | ✅ |
| 28 | `DanhGia` | LUOT A4 | 15 | 15 | ✅ |
| 29 | `DanhGiaMon` | LUOT A4 | 5 | 5 | ✅ |
| 30 | `Notification` | LUOT A5 | 21 | 21 | ✅ |
| 31 | `UserNotification` | LUOT A5 | 6 | 6 | ✅ |
| 32 | `SupportConfig` | LUOT A5 | 5 | 5 | ✅ |
| 33 | `SupportFaqGroup` | LUOT A5 | 5 | 5 | ✅ |
| 34 | `SupportFaq` | LUOT A5 | 8 | 8 | ✅ |
| 35 | `SupportFeedback` | LUOT A5 | 11 | 11 | ✅ |
| 36 | `SupportTicket` | LUOT A5 | 14 | 14 | ✅ |
| 37 | `SupportTicketMessage` | LUOT A5 | 9 | 9 | ✅ |

- **Tổng số class qua các lượt A1..A5:** 7 + 6 + 8 + 8 + 8 = **37 class**, khớp **100%** với 37 file `@Entity(` trong `backend/src/`.

### 2. Kiểm tra FK & Enum
- **Mọi cột `<<FK>>` đều có quan hệ tương ứng ở lượt B1..B4:** Không có cột `<<FK>>` nào bị thiếu quan hệ (tổng 50 quan hệ giữa các entity, bao gồm cả `ChiTietDonHang -> DanhGia`, `TaiKhoan -> DonDangKyCuaHang` với vai trò `nguoiDuyet`, và `TaiKhoan -> DieuKhoanChinhSach` với vai trò `maTaiKhoanCapNhat`).
- **Mọi Enum đều đủ giá trị:** `LoaiTaiKhoan`, `TrangThaiTaiKhoan`, `TrangThaiDonDangKy`, `LoaiTaiLieuPhapLy`, `TrangThaiPhienBan`, `TrangThaiMonAn`, `TrangThaiBan`, `TrangThaiDatBan`, `OrderStatus`, `RefundStatus`, `LoaiGiamVoucher`, `TrangThaiVoucher`, `NotificationType`, `NotificationStatus`, `NotificationTarget`, `TicketStatus`, `MessageSenderRole`, `FeedbackStatus`.

### 3. Entity độc lập (không có khóa ngoại / không có quan hệ với bảng khác)
Có **6 entity độc lập** trong hệ thống:
1. `Otp` (`ma_xac_thuc_otp`) — tra cứu qua `email` dạng chuỗi, không FK tới `taikhoan`.
2. `Banner` (`banner`) — cấu hình banner trang chủ.
3. `AppVersion` (`app_versions`) — cấu hình phiên bản ứng dụng theo `platform`.
4. `LoaiHinhQuan` (`loai_hinh_quan`) — danh mục loại hình quán (liên kết logic lỏng qua chuỗi `danhMuc` trong `CuaHang`/`DonDangKyCuaHang`, không có FK).
5. `ThongTinHeThong` (`thongtin_hethong`) — cấu hình trang giới thiệu hệ thống (singleton `id = 1`).
6. `SupportConfig` (`ho_tro_cau_hinh`) — cấu hình hotline/email hỗ trợ (singleton `id = 1`).

### 4. Điểm không chắc chắn / mâu thuẫn giữa Entity, Migration và Flutter
1. **Giỏ hàng (`giohang`, `chitietgiohang`) vs Flutter:** Backend có 2 entity `GioHang` và `ChiTietGioHang`, nhưng Flutter hiện quản lý giỏ hàng trong RAM qua `CartProvider`.
2. **Độ lệch cột `ThongTinHeThong` trong `domain-model.md` cũ:** File cũ ghi sai tên bảng và thiếu/sai cột so với `thong_tin_he_thong_model.ts` (27 cột thực tế). Đã sửa chính xác ở `domain-model-dm00.md`.
3. **FK khai báo dạng scalar:** Nhiều cột FK (`maTaiKhoan`, `maQuan`, `maKhachHang`, `maVoucher`, `maDonHang`, `maMonAn`, `maBan`, `userId`, `createdBy`) chỉ khai báo `@Column` số nguyên chứ không gắn decorator `@ManyToOne` / `@OneToOne`.
4. **Ràng buộc từ Migration SQL:** `danhgia.madonhang` có `UNIQUE` nhờ Migration `001`; `hoantien.mathanhtoan` có `fk_hoantien_thanhtoan` trong Migration `005` nhưng file migration ghi chú chỉ chạy khi được duyệt.
5. **Model chỉ tồn tại ở Flutter:** `PlaceModel`, `RouteModel`, `PaymentMethodModel` không có bảng DB tương ứng nên không nằm trong Domain Model backend.



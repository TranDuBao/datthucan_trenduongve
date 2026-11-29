class ChatStoreSummary {
  final int maQuan;
  final String tenQuan;
  final String img;
  final String trangThai;

  ChatStoreSummary({
    required this.maQuan,
    required this.tenQuan,
    required this.img,
    required this.trangThai,
  });

  factory ChatStoreSummary.fromJson(Map<String, dynamic> json) {
    return ChatStoreSummary(
      maQuan: int.tryParse(json['maQuan']?.toString() ?? '0') ?? 0,
      tenQuan: json['tenQuan']?.toString() ?? '',
      img: json['img']?.toString() ?? '',
      trangThai: json['trangThai']?.toString() ?? '',
    );
  }
}

class ChatCustomerSummary {
  final int maKhachHang;
  final String hoTen;
  final String avatar;
  final String sdt;

  ChatCustomerSummary({
    required this.maKhachHang,
    required this.hoTen,
    required this.avatar,
    required this.sdt,
  });

  factory ChatCustomerSummary.fromJson(Map<String, dynamic> json) {
    return ChatCustomerSummary(
      maKhachHang: int.tryParse(json['maKhachHang']?.toString() ?? '0') ?? 0,
      hoTen: json['hoTen']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '',
      sdt: json['sdt']?.toString() ?? '',
    );
  }
}

class ConversationModel {
  final int maCuocTroChuyen;
  final int maKhachHang;
  final int maQuan;
  final String tinNhanCuoi;
  final DateTime? thoiGianTinCuoi;
  final int soTinChuaDoc;
  final int soTinChuaDocKhach;
  final int soTinChuaDocQuan;
  final bool isReadOnly;
  final ChatStoreSummary? cuaHang;
  final ChatCustomerSummary? khachHang;
  final DateTime? ngayCapNhat;

  ConversationModel({
    required this.maCuocTroChuyen,
    required this.maKhachHang,
    required this.maQuan,
    required this.tinNhanCuoi,
    this.thoiGianTinCuoi,
    required this.soTinChuaDoc,
    this.soTinChuaDocKhach = 0,
    this.soTinChuaDocQuan = 0,
    required this.isReadOnly,
    this.cuaHang,
    this.khachHang,
    this.ngayCapNhat,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      maCuocTroChuyen:
          int.tryParse(json['maCuocTroChuyen']?.toString() ?? '0') ?? 0,
      maKhachHang: int.tryParse(json['maKhachHang']?.toString() ?? '0') ?? 0,
      maQuan: int.tryParse(json['maQuan']?.toString() ?? '0') ?? 0,
      tinNhanCuoi: json['tinNhanCuoi']?.toString() ?? '',
      thoiGianTinCuoi: json['thoiGianTinCuoi'] != null
          ? DateTime.tryParse(json['thoiGianTinCuoi'].toString())
          : null,
      soTinChuaDoc:
          int.tryParse(json['soTinChuaDoc']?.toString() ?? '0') ?? 0,
      soTinChuaDocKhach:
          int.tryParse(json['soTinChuaDocKhach']?.toString() ?? '0') ?? 0,
      soTinChuaDocQuan:
          int.tryParse(json['soTinChuaDocQuan']?.toString() ?? '0') ?? 0,
      isReadOnly: json['isReadOnly'] == true,
      cuaHang: json['cuaHang'] is Map<String, dynamic>
          ? ChatStoreSummary.fromJson(json['cuaHang'])
          : null,
      khachHang: json['khachHang'] is Map<String, dynamic>
          ? ChatCustomerSummary.fromJson(json['khachHang'])
          : null,
      ngayCapNhat: json['ngayCapNhat'] != null
          ? DateTime.tryParse(json['ngayCapNhat'].toString())
          : null,
    );
  }

  ConversationModel copyWith({
    String? tinNhanCuoi,
    DateTime? thoiGianTinCuoi,
    int? soTinChuaDoc,
    int? soTinChuaDocKhach,
    int? soTinChuaDocQuan,
    bool? isReadOnly,
    DateTime? ngayCapNhat,
  }) {
    return ConversationModel(
      maCuocTroChuyen: maCuocTroChuyen,
      maKhachHang: maKhachHang,
      maQuan: maQuan,
      tinNhanCuoi: tinNhanCuoi ?? this.tinNhanCuoi,
      thoiGianTinCuoi: thoiGianTinCuoi ?? this.thoiGianTinCuoi,
      soTinChuaDoc: soTinChuaDoc ?? this.soTinChuaDoc,
      soTinChuaDocKhach: soTinChuaDocKhach ?? this.soTinChuaDocKhach,
      soTinChuaDocQuan: soTinChuaDocQuan ?? this.soTinChuaDocQuan,
      isReadOnly: isReadOnly ?? this.isReadOnly,
      cuaHang: cuaHang,
      khachHang: khachHang,
      ngayCapNhat: ngayCapNhat ?? this.ngayCapNhat,
    );
  }
}

class ChatOrderContext {
  final int maDonHang;
  final String trangThai;
  final double tongTien;
  final DateTime? thoiGianHenNhan;

  ChatOrderContext({
    required this.maDonHang,
    required this.trangThai,
    required this.tongTien,
    this.thoiGianHenNhan,
  });

  factory ChatOrderContext.fromJson(Map<String, dynamic> json) {
    return ChatOrderContext(
      maDonHang: int.tryParse(json['maDonHang']?.toString() ?? '0') ?? 0,
      trangThai: json['trangThai']?.toString() ?? '',
      tongTien: double.tryParse(json['tongTien']?.toString() ?? '0') ?? 0,
      thoiGianHenNhan: json['thoiGianHenNhan'] != null
          ? DateTime.tryParse(json['thoiGianHenNhan'].toString())
          : null,
    );
  }
}

class ChatReservationContext {
  final int maDatBan;
  final String trangThai;
  final int soNguoi;
  final DateTime? thoiGianBatDau;

  ChatReservationContext({
    required this.maDatBan,
    required this.trangThai,
    required this.soNguoi,
    this.thoiGianBatDau,
  });

  factory ChatReservationContext.fromJson(Map<String, dynamic> json) {
    return ChatReservationContext(
      maDatBan: int.tryParse(json['maDatBan']?.toString() ?? '0') ?? 0,
      trangThai: json['trangThai']?.toString() ?? '',
      soNguoi: int.tryParse(json['soNguoi']?.toString() ?? '0') ?? 0,
      thoiGianBatDau: json['thoiGianBatDau'] != null
          ? DateTime.tryParse(json['thoiGianBatDau'].toString())
          : null,
    );
  }
}

class ChatMessageModel {
  final int maTinNhan;
  final int maCuocTroChuyen;
  final int maTaiKhoanGui;
  final String vaiTroGui; // CUSTOMER | RESTAURANT
  final String noiDung;
  final List<String> danhSachAnh;
  final int? maDonHang;
  final int? maDatBan;
  final ChatOrderContext? donHang;
  final ChatReservationContext? datBan;
  final bool daXem;
  final DateTime? thoiGianXem;
  final DateTime ngayTao;

  ChatMessageModel({
    required this.maTinNhan,
    required this.maCuocTroChuyen,
    required this.maTaiKhoanGui,
    required this.vaiTroGui,
    required this.noiDung,
    required this.danhSachAnh,
    this.maDonHang,
    this.maDatBan,
    this.donHang,
    this.datBan,
    required this.daXem,
    this.thoiGianXem,
    required this.ngayTao,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['danhSachAnh'];
    final images = rawImages is List
        ? rawImages.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    return ChatMessageModel(
      maTinNhan: int.tryParse(json['maTinNhan']?.toString() ?? '0') ?? 0,
      maCuocTroChuyen:
          int.tryParse(json['maCuocTroChuyen']?.toString() ?? '0') ?? 0,
      maTaiKhoanGui:
          int.tryParse(json['maTaiKhoanGui']?.toString() ?? '0') ?? 0,
      vaiTroGui: json['vaiTroGui']?.toString() ?? 'CUSTOMER',
      noiDung: json['noiDung']?.toString() ?? '',
      danhSachAnh: images,
      maDonHang: json['maDonHang'] != null
          ? int.tryParse(json['maDonHang'].toString())
          : null,
      maDatBan: json['maDatBan'] != null
          ? int.tryParse(json['maDatBan'].toString())
          : null,
      donHang: json['donHang'] is Map<String, dynamic>
          ? ChatOrderContext.fromJson(json['donHang'])
          : null,
      datBan: json['datBan'] is Map<String, dynamic>
          ? ChatReservationContext.fromJson(json['datBan'])
          : null,
      daXem: json['daXem'] == true,
      thoiGianXem: json['thoiGianXem'] != null
          ? DateTime.tryParse(json['thoiGianXem'].toString())
          : null,
      ngayTao: json['ngayTao'] != null
          ? (DateTime.tryParse(json['ngayTao'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  ChatMessageModel copyWith({
    bool? daXem,
    DateTime? thoiGianXem,
  }) {
    return ChatMessageModel(
      maTinNhan: maTinNhan,
      maCuocTroChuyen: maCuocTroChuyen,
      maTaiKhoanGui: maTaiKhoanGui,
      vaiTroGui: vaiTroGui,
      noiDung: noiDung,
      danhSachAnh: danhSachAnh,
      maDonHang: maDonHang,
      maDatBan: maDatBan,
      donHang: donHang,
      datBan: datBan,
      daXem: daXem ?? this.daXem,
      thoiGianXem: thoiGianXem ?? this.thoiGianXem,
      ngayTao: ngayTao,
    );
  }
}


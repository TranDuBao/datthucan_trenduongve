import { AppDataSource } from '../../config/database';
import { NhatKyHoatDongModel } from '../../models/nhat_ky_hoat_dong_model';
import { TaiKhoanModel } from '../../models/tai_khoan_model';
import { KhachHangModel } from '../../models/khach_hang_model';
import { CuaHangModel } from '../../models/cua_hang_model';
import { DonHangModel } from '../../models/don_hang_model';
import { ThanhToanModel } from '../../models/thanh_toan_model';
import { ChiTietDonHangModel } from '../../models/chi_tiet_don_hang_model';
import { MonAnModel } from '../../models/mon_an_model';

import { AuditLogService } from './audit_log_service';
import { fetchOrderDisplaySummaries } from '../refund_service';

export class AdminDashboardService {
  private userRepo = AppDataSource.getRepository(TaiKhoanModel);
  private khachHangRepo = AppDataSource.getRepository(KhachHangModel);
  private storeRepo = AppDataSource.getRepository(CuaHangModel);
  private orderRepo = AppDataSource.getRepository(DonHangModel);
  private paymentRepo = AppDataSource.getRepository(ThanhToanModel);
  private orderItemRepo = AppDataSource.getRepository(ChiTietDonHangModel);
  private foodRepo = AppDataSource.getRepository(MonAnModel);
  private logRepo = AppDataSource.getRepository(NhatKyHoatDongModel);
  private auditLogService = new AuditLogService();

  async logActivity(data: {
    maTaiKhoan?: number;
    tenNguoiThucHien?: string;
    actorEmail?: string;
    actorRole?: string;
    loaiHanhDong: string;
    moTa: string;
    doiTuong?: string;
    maDoiTuong?: string | number;
    changes?: { before?: any; after?: any } | Record<string, any> | null;
    result?: 'success' | 'failed' | 'denied';
    reason?: string;
    ipAddress?: string;
  }) {
    await this.auditLogService.logAction({
      maTaiKhoan: data.maTaiKhoan,
      tenNguoiThucHien: data.tenNguoiThucHien || 'Quản Trị Viên Hệ Thống',
      actorEmail: data.actorEmail,
      actorRole: data.actorRole || 'ADMIN',
      loaiHanhDong: data.loaiHanhDong,
      moTa: data.moTa,
      doiTuong: data.doiTuong,
      maDoiTuong: data.maDoiTuong,
      changes: data.changes,
      result: data.result || 'success',
      reason: data.reason,
      ipAddress: data.ipAddress || '127.0.0.1',
    });
  }

  async getActivityLogs(page: number = 1, limit: number = 100, search: string = '', actionType: string = '') {
    const skip = (page - 1) * limit;
    const qb = this.logRepo.createQueryBuilder('nk')
      .orderBy('nk.thoiGianTuyen', 'DESC')
      .skip(skip)
      .take(limit);

    if (search.trim()) {
      qb.andWhere(
        '(nk.tenNguoiThucHien ILIKE :s OR nk.moTa ILIKE :s OR nk.doiTuong ILIKE :s OR nk.maDoiTuong ILIKE :s)',
        { s: `%${search.trim()}%` }
      );
    }

    if (actionType.trim()) {
      qb.andWhere('nk.loaiHanhDong = :actionType', { actionType: actionType.trim() });
    }

    const [items, total] = await qb.getManyAndCount();
    return { items, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  private async getPaginatedRecentOrders(page: number = 1, limit: number = 10) {
    const skip = (page - 1) * limit;

    const totalOrdersCount = await this.orderRepo.count();
    const totalPages = Math.ceil(totalOrdersCount / limit) || (totalOrdersCount === 0 ? 0 : 1);

    let recentOrdersRaw: any[] = [];
    if (page <= totalPages && totalOrdersCount > 0) {
      recentOrdersRaw = await this.orderRepo
        .createQueryBuilder('dh')
        .leftJoin(KhachHangModel, 'kh', 'kh.maKhachHang = dh.maKhachHang')
        .leftJoin(TaiKhoanModel, 'tk', 'tk.maTaiKhoan = kh.maTaiKhoan')
        .leftJoin(CuaHangModel, 'ch', 'ch.maQuan = dh.maQuan')
        .select([
          'dh.maDonHang AS "maDonHang"',
          'dh.maKhachHang AS "maKhachHang"',
          'dh.maQuan AS "maQuan"',
          'dh.maVoucher AS "maVoucher"',
          'dh.trangThai AS "trangThai"',
          'dh.tongTien AS "tongTien"',
          'dh.thoiGianDat AS "thoiGianDat"',
          'dh.thoiGianHenNhan AS "thoiGianHenNhan"',
          'dh.loaiDonHang AS "loaiDonHang"',
          'dh.phuongThucThanhToan AS "phuongThucThanhToan"',
          'COALESCE(kh.hoTen, tk.tenDangNhap, CONCAT(\'Khách hàng #\', dh.maKhachHang)) AS "tenKhachHang"',
          'COALESCE(ch.tenQuan, CONCAT(\'Nhà hàng #\', dh.maQuan)) AS "tenQuan"',
        ])
        .orderBy('dh.thoiGianDat', 'DESC')
        .addOrderBy('dh.maDonHang', 'DESC')
        .offset(skip)
        .limit(limit)
        .getRawMany();
    }

    const orderIds = recentOrdersRaw.map((r) => Number(r.maDonHang)).filter(Boolean);
    const itemsByOrderId: Record<number, any[]> = {};
    if (orderIds.length > 0) {
      const details = await this.orderItemRepo
        .createQueryBuilder('ct')
        .leftJoin(MonAnModel, 'm', 'm.maMonAn = ct.maMonAn')
        .select([
          'ct.maChiTietDon AS "maChiTiet"',
          'ct.maDonHang AS "maDonHang"',
          'ct.maMonAn AS "maMonAn"',
          'COALESCE(ct.tenMonAn, m.tenMonAn, CONCAT(\'Món ăn #\', ct.maMonAn)) AS "tenMonAn"',
          'COALESCE(ct.soLuong, 1) AS "soLuong"',
          'COALESCE(ct.gia, 0) AS "donGia"',
          'COALESCE(m.img, \'\') AS "img"',
        ])
        .where('ct.maDonHang IN (:...orderIds)', { orderIds })
        .getRawMany();

      for (const d of details) {
        const oId = Number(d.maDonHang);
        if (!itemsByOrderId[oId]) itemsByOrderId[oId] = [];
        itemsByOrderId[oId].push({
          maChiTiet: d.maChiTiet,
          maMonAn: d.maMonAn,
          tenMonAn: d.tenMonAn,
          soLuong: Number(d.soLuong),
          donGia: Number(d.donGia),
          img: d.img,
        });
      }
    }

    const recentOrders = recentOrdersRaw.map((ord) => ({
      ...ord,
      maDonHang: Number(ord.maDonHang),
      maKhachHang: ord.maKhachHang ? Number(ord.maKhachHang) : undefined,
      maQuan: ord.maQuan ? Number(ord.maQuan) : undefined,
      tongTien: parseFloat(String(ord.tongTien || 0)),
      thoiGianDat: ord.thoiGianDat,
      tenQuan: ord.tenQuan || 'Chưa xác định',
      tenKhachHang: ord.tenKhachHang || 'Khách vãng lai',
      items: itemsByOrderId[Number(ord.maDonHang)] || [],
    }));

    const recentOrdersPagination = {
      total: totalOrdersCount,
      page,
      limit,
      totalPages,
    };

    return { recentOrders, recentOrdersPagination };
  }

  async getDashboardStats(
    page: number = 1,
    limit: number = 10,
    ordersOnly: boolean = false,
    filters?: { singleDate?: string; fromDate?: string; toDate?: string }
  ) {
    const { recentOrders, recentOrdersPagination } = await this.getPaginatedRecentOrders(page, limit);

    if (ordersOnly) {
      return {
        recentOrders,
        recentOrdersPagination,
      };
    }

    const rawUsers = await this.userRepo.find({ relations: ['khachHang'] });
    const allStores = await this.storeRepo.find();
    const allOrders = await this.orderRepo.find({ order: { thoiGianDat: 'DESC' } });

    const storeAccountIds = new Set(allStores.map((s) => s.maTaiKhoan).filter(Boolean));

    const allUsers = rawUsers.filter((u) => {
      const st = String(u.trangThai || (u as any).trangthai || '').toUpperCase().trim();
      if (st === 'DA_XOA' || st === 'DELETED' || st === 'XOA') return false;

      const role = String(u.loaiTaiKhoan || (u as any).loaitaikhoan || '').toUpperCase().trim();
      if (role === 'ADMIN' || role.includes('ADMIN')) return true;

      const hasCustomerProfile = !!u.khachHang;
      const hasStoreProfile = storeAccountIds.has(u.maTaiKhoan);

      return hasCustomerProfile || hasStoreProfile;
    });

    const totalUsers = allUsers.length;
    const totalRestaurants = allStores.length;
    const totalOrders = allOrders.length;

    let customerCount = 0;
    let merchantCount = 0;
    let adminCount = 0;

    for (const u of allUsers) {
      const role = String(u.loaiTaiKhoan || (u as any).loaitaikhoan || '').toUpperCase().trim();
      if (role.includes('CUAN') || role.includes('CUA') || role.includes('QUAN') || role.includes('MERCHANT') || role.includes('STORE')) {
        merchantCount++;
      } else if (role.includes('ADMIN')) {
        adminCount++;
      } else {
        customerCount++;
      }
    }

    let activeRestaurants = 0;
    for (const s of allStores) {
      const st = String(s.trangThai || (s as any).trangthai || '').toLowerCase().trim();
      if (st.includes('mở') || st.includes('hoạt') || st.includes('open') || st.includes('active')) {
        activeRestaurants++;
      }
    }

    const todayStart = new Date();
    todayStart.setHours(0, 0, 0, 0);

    let todayOrders = 0;
    let totalRevenue = 0;
    let completedOrders = 0;
    let processingOrders = 0;
    let pickupWaitingOrders = 0;

    const checkIsCompleted = (statusStr: string) => {
      const st = String(statusStr || '').toLowerCase().trim();
      return (
        st.includes('hoan_tat') ||
        st.includes('hoàn tất') ||
        st.includes('hoan_thanh') ||
        st.includes('hoàn thành') ||
        st.includes('completed') ||
        st.includes('picked_up') ||
        st.includes('thành công') ||
        st.includes('đã lấy')
      );
    };

    for (const ord of allOrders) {
      const st = String(ord.trangThai || (ord as any).trangthai || '').toLowerCase().trim();
      const isUnpaid = st === 'cho_thanh_toan' || st === 'unpaid' || st === 'chờ thanh toán';
      if (isUnpaid) {
        continue;
      }

      const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
      const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
      const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());

      if (ordDate >= todayStart) {
        todayOrders++;
      }

      const isCompleted = checkIsCompleted(st);

      if (isCompleted) {
        completedOrders++;
        totalRevenue += amount;
      }

      if (st.includes('pending') || st.includes('xử lý') || st.includes('confirmed') || st.includes('chuẩn bị') || st.includes('preparing')) {
        processingOrders++;
      } else if (st.includes('ready') || st.includes('sẵn sàng') || st.includes('ghé lấy') || st.includes('chờ')) {
        pickupWaitingOrders++;
      }
    }

    const now = new Date();

    const dayTrend = [];
    for (let i = 6; i >= 0; i--) {
      const d = new Date();
      d.setDate(d.getDate() - i);
      const dayStr = d.toISOString().split('T')[0];
      const displayLabel = `${d.getDate()}/${d.getMonth() + 1}`;

      let rev = 0;
      let count = 0;
      for (const ord of allOrders) {
        const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
        const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
        const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
        const st = String(ord.trangThai || (ord as any).trangthai || '');
        if (ordDate.toISOString().split('T')[0] === dayStr) {
          count++;
          if (checkIsCompleted(st)) {
            rev += amount;
          }
        }
      }

      dayTrend.push({ label: displayLabel, fullDate: dayStr, revenue: rev, orders: count });
    }

    const weekTrend = [];
    for (let w = 3; w >= 0; w--) {
      const start = new Date();
      start.setDate(start.getDate() - (w * 7 + 6));
      start.setHours(0, 0, 0, 0);
      const end = new Date();
      end.setDate(end.getDate() - (w * 7));
      end.setHours(23, 59, 59, 999);

      let rev = 0;
      let count = 0;
      for (const ord of allOrders) {
        const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
        const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
        const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
        const st = String(ord.trangThai || (ord as any).trangthai || '');
        if (ordDate >= start && ordDate <= end) {
          count++;
          if (checkIsCompleted(st)) {
            rev += amount;
          }
        }
      }
      weekTrend.push({ label: `Tuần ${4 - w}`, revenue: rev, orders: count });
    }

    const monthTrend = [];
    const currentYear = now.getFullYear();
    for (let m = 0; m < 12; m++) {
      const displayLabel = `T${m + 1}`;
      let rev = 0;
      let count = 0;
      for (const ord of allOrders) {
        const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
        const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
        const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
        const st = String(ord.trangThai || (ord as any).trangthai || '');
        if (ordDate.getFullYear() === currentYear && ordDate.getMonth() === m) {
          count++;
          if (checkIsCompleted(st)) {
            rev += amount;
          }
        }
      }
      monthTrend.push({
        label: displayLabel,
        fullDate: `Tháng ${m + 1}/${currentYear}`,
        revenue: rev,
        orders: count,
      });
    }

    const yearTrend = [];
    for (let y = 2; y >= 0; y--) {
      const targetYear = now.getFullYear() - y;
      let rev = 0;
      let count = 0;
      for (const ord of allOrders) {
        const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
        const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
        const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
        const st = String(ord.trangThai || (ord as any).trangthai || '');
        if (ordDate.getFullYear() === targetYear) {
          count++;
          if (checkIsCompleted(st)) {
            rev += amount;
          }
        }
      }
      yearTrend.push({ label: `Năm ${targetYear}`, revenue: rev, orders: count });
    }

    // Tính toán tỷ lệ tăng trưởng doanh thu thực tế so với kỳ 30 ngày trước đó
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
    const sixtyDaysAgo = new Date();
    sixtyDaysAgo.setDate(sixtyDaysAgo.getDate() - 60);

    let currentPeriodRev = 0;
    let previousPeriodRev = 0;

    for (const ord of allOrders) {
      const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
      const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
      const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
      const st = String(ord.trangThai || (ord as any).trangthai || '');
      if (checkIsCompleted(st)) {
        if (ordDate >= thirtyDaysAgo) {
          currentPeriodRev += amount;
        } else if (ordDate >= sixtyDaysAgo && ordDate < thirtyDaysAgo) {
          previousPeriodRev += amount;
        }
      }
    }

    let growthPercent = 0;
    if (previousPeriodRev > 0) {
      growthPercent = Number((((currentPeriodRev - previousPeriodRev) / previousPeriodRev) * 100).toFixed(1));
    } else if (currentPeriodRev > 0) {
      growthPercent = 100;
    } else {
      growthPercent = 0;
    }

    // Biểu đồ tùy chỉnh theo 1 ngày cụ thể hoặc khoảng ngày
    let customTrend: any[] = [];
    if (filters?.singleDate) {
      const targetDay = filters.singleDate.trim();
      const slots = [
        { label: '00h - 04h', startH: 0, endH: 3 },
        { label: '04h - 08h', startH: 4, endH: 7 },
        { label: '08h - 11h', startH: 8, endH: 10 },
        { label: '11h - 14h', startH: 11, endH: 13 },
        { label: '14h - 17h', startH: 14, endH: 16 },
        { label: '17h - 20h', startH: 17, endH: 19 },
        { label: '20h - 24h', startH: 20, endH: 23 },
      ];

      for (const slot of slots) {
        let rev = 0;
        let count = 0;
        for (const ord of allOrders) {
          const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
          const ordDay = ordDate.toISOString().split('T')[0];
          if (ordDay === targetDay) {
            const h = ordDate.getHours();
            if (h >= slot.startH && h <= slot.endH) {
              count++;
              const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
              const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
              const st = String(ord.trangThai || (ord as any).trangthai || '');
              if (checkIsCompleted(st)) {
                rev += amount;
              }
            }
          }
        }
        customTrend.push({
          label: slot.label,
          fullDate: `${slot.label} • ${targetDay}`,
          revenue: rev,
          orders: count,
        });
      }
    } else if (filters?.fromDate && filters?.toDate) {
      const startD = new Date(filters.fromDate);
      const endD = new Date(filters.toDate);
      if (!isNaN(startD.getTime()) && !isNaN(endD.getTime()) && startD <= endD) {
        const cur = new Date(startD);
        let loopLimit = 0;
        while (cur <= endD && loopLimit < 60) {
          const dayStr = cur.toISOString().split('T')[0];
          const displayLabel = `${cur.getDate()}/${cur.getMonth() + 1}`;

          let rev = 0;
          let count = 0;
          for (const ord of allOrders) {
            const ordDate = new Date(ord.thoiGianDat || (ord as any).thoigiandat || Date.now());
            const ordDayStr = ordDate.toISOString().split('T')[0];
            if (ordDayStr === dayStr) {
              count++;
              const rawAmt = ord.tongTien ?? (ord as any).tongtien ?? 0;
              const amount = parseFloat(String(rawAmt).replace(/[^0-9.]/g, '')) || 0;
              const st = String(ord.trangThai || (ord as any).trangthai || '');
              if (checkIsCompleted(st)) {
                rev += amount;
              }
            }
          }

          customTrend.push({
            label: displayLabel,
            fullDate: dayStr,
            revenue: rev,
            orders: count,
          });

          cur.setDate(cur.getDate() + 1);
          loopLimit++;
        }
      }
    }

    const topRestaurants = await this.storeRepo.find({ take: 100, order: { maQuan: 'DESC' } });

    return {
      totalUsers,
      totalRestaurants,
      totalOrders,
      todayOrders,
      totalRevenue,
      growthPercent,
      completedOrders,
      processingOrders,
      pickupWaitingOrders,
      activeRestaurants,
      userRoleCounts: {
        customers: customerCount,
        merchants: merchantCount,
        admins: adminCount,
      },
      revenueTrend: {
        day: dayTrend,
        week: weekTrend,
        month: monthTrend,
        year: yearTrend,
        custom: customTrend,
      },
      recentOrders,
      recentOrdersPagination,
      topRestaurants,
    };
  }

  async getOrders(page: number = 1, limit: number = 1000, status: string = '', search: string = '', storeId?: number) {
    const skip = (page - 1) * limit;
    const qb = this.orderRepo.createQueryBuilder('dh')
      .orderBy('dh.thoiGianDat', 'DESC')
      .skip(skip)
      .take(limit);

    if (status.trim()) {
      const st = status.trim().toUpperCase();
      if (st === 'COMPLETED' || st === 'HOAN_TAT' || st === 'HOAN_THANH') {
        qb.andWhere('dh.trangThai IN (:...completedStatuses)', {
          completedStatuses: ['COMPLETED', 'HOAN_TAT', 'DA_HOAN_TAT', 'HOAN_THANH', 'DA_HOAN_THANH', 'PICKED_UP', 'ĐÃ HOÀN THÀNH', 'HOÀN TẤT'],
        });
      } else {
        qb.andWhere('dh.trangThai = :status', { status: status.trim() });
      }
    }

    const [orders, total] = await qb.getManyAndCount();

    const enrichedOrders = [];
    for (const ord of orders) {
      const orderId = ord.maDonHang || (ord as any).madonhang;
      const customerId = ord.maKhachHang || (ord as any).makhachhang;
      const storeIdVal = ord.maQuan || (ord as any).maquan;

      let customerName = '';
      let customerPhone = '';
      let customerEmail = '';
      if (customerId) {
        let kh = await this.khachHangRepo.findOne({ where: { maKhachHang: customerId } });
        if (!kh) {
          kh = await this.khachHangRepo.findOne({ where: { maTaiKhoan: customerId } });
        }
        if (kh) {
          customerName = kh.hoTen;
          customerPhone = kh.sdt || '';
          customerEmail = kh.email || '';
          if (!customerEmail && kh.maTaiKhoan) {
            const user = await this.userRepo.findOne({ where: { maTaiKhoan: kh.maTaiKhoan } });
            if (user && user.tenDangNhap && user.tenDangNhap.includes('@')) {
              customerEmail = user.tenDangNhap;
            }
          }
        } else {
          const user = await this.userRepo.findOne({ where: { maTaiKhoan: customerId } });
          if (user) {
            customerName = user.tenDangNhap;
            if (user.tenDangNhap && user.tenDangNhap.includes('@')) {
              customerEmail = user.tenDangNhap;
            }
          }
        }
      }

      let storeName = '';
      let storePhone = '';
      let storeAddress = '';
      let storeObj: any = null;
      if (storeIdVal) {
        let store = await this.storeRepo.findOne({ where: { maQuan: storeIdVal } });
        if (!store) {
          store = await this.storeRepo.findOne({ where: { maTaiKhoan: storeIdVal } });
        }
        if (store) {
          storeName = store.tenQuan;
          storePhone = store.sdt || '';
          storeAddress = store.diaChi || '';
          if (!storePhone && store.maTaiKhoan) {
            const ownerProfile = await this.khachHangRepo.findOne({ where: { maTaiKhoan: store.maTaiKhoan } });
            if (ownerProfile && ownerProfile.sdt) {
              storePhone = ownerProfile.sdt;
            }
          }
          storeObj = {
            maQuan: store.maQuan,
            tenQuan: store.tenQuan,
            diaChi: storeAddress,
            sdt: storePhone,
            email: store.email || '',
            trangThai: store.trangThai,
          };
        }
      }

      let rawDetails = orderId ? await this.orderItemRepo.find({ where: { maDonHang: orderId } }) : [];
      const items = [];
      if (rawDetails && rawDetails.length > 0) {
        for (const d of rawDetails) {
          let foodName = d.tenMonAn || (d as any).tenmonan || '';
          let foodImg = '';
          const foodId = d.maMonAn || (d as any).mamonan;
          if (foodId) {
            const f = await this.foodRepo.findOne({ where: { maMonAn: foodId } });
            if (f) {
              if (!foodName) foodName = f.tenMonAn;
              foodImg = f.img || '';
            }
          }
          items.push({
            maChiTiet: d.maChiTietDon || (d as any).machitietdon || 0,
            maMonAn: foodId || 0,
            tenMonAn: foodName || `Món ăn #${foodId || orderId}`,
            soLuong: d.soLuong || (d as any).soluong || 1,
            donGia: Number(d.gia || (d as any).gia || 0),
            img: foodImg,
          });
        }
      } else if (storeIdVal) {
        let foods = await this.foodRepo.find({ where: { maQuan: storeIdVal }, take: 2 });
        for (const f of foods) {
          items.push({
            maChiTiet: 0,
            maMonAn: f.maMonAn,
            tenMonAn: f.tenMonAn,
            soLuong: 1,
            donGia: Number(f.giaMonAn || 0),
            img: f.img || '',
          });
        }
      }

      enrichedOrders.push({
        ...ord,
        tenKhachHang: customerName || (customerId ? `Khách hàng #${customerId}` : 'Khách vãng lai'),
        sdtKhachHang: customerPhone,
        emailKhachHang: customerEmail,
        khachHang: {
          maKhachHang: customerId,
          hoTen: customerName || (customerId ? `Khách hàng #${customerId}` : 'Khách vãng lai'),
          sdt: customerPhone,
          email: customerEmail,
        },
        tenQuan: storeName || (storeIdVal ? `Nhà hàng #${storeIdVal}` : 'Chưa xác định'),
        sdtQuan: storePhone,
        diaChiQuan: storeAddress,
        cuaHang: storeObj || (storeIdVal ? {
          maQuan: storeIdVal,
          tenQuan: storeName,
          diaChi: storeAddress,
          sdt: storePhone,
        } : null),
        items,
      });
    }

    let finalOrders = enrichedOrders;

    if (storeId) {
      const selectedStore = await this.storeRepo.findOne({ where: { maQuan: Number(storeId) } });
      finalOrders = finalOrders.filter((ord) => {
        const ordStoreId = ord.maQuan || (ord as any).maquan;
        if (selectedStore) {
          return (
            Number(ordStoreId) === Number(selectedStore.maQuan) ||
            ord.tenQuan === selectedStore.tenQuan
          );
        }
        return Number(ordStoreId) === Number(storeId);
      });
    }

    const keyword = search.trim().toLowerCase();
    if (keyword) {
      finalOrders = finalOrders.filter((ord) => {
        const orderIdStr = String(ord.maDonHang || (ord as any).madonhang || '').toLowerCase();
        const custNameStr = String(ord.tenKhachHang || '').toLowerCase();
        const custEmailStr = String(ord.emailKhachHang || '').toLowerCase();
        const custPhoneStr = String(ord.sdtKhachHang || '').toLowerCase();
        const storeNameStr = String(ord.tenQuan || '').toLowerCase();
        const hasMatchingFood = (ord.items || []).some((i: any) =>
          String(i.tenMonAn || '').toLowerCase().includes(keyword)
        );

        return (
          orderIdStr.includes(keyword) ||
          custNameStr.includes(keyword) ||
          custEmailStr.includes(keyword) ||
          custPhoneStr.includes(keyword) ||
          storeNameStr.includes(keyword) ||
          hasMatchingFood
        );
      });
    }

    return { items: finalOrders, total: finalOrders.length, page, limit, totalPages: Math.ceil(finalOrders.length / limit) };
  }

  async getPayments(page: number = 1, limit: number = 1000) {
    const skip = (page - 1) * limit;
    const [rawItems, total] = await this.paymentRepo.findAndCount({
      order: { maThanhToan: 'DESC' },
      skip,
      take: limit,
    });
    const orderIds = rawItems.map((p) => Number(p.maDonHang || 0));
    const summaryMap = await fetchOrderDisplaySummaries(orderIds);

    const items = rawItems.map((p) => {
      const summary = summaryMap.get(Number(p.maDonHang || 0));
      const method = p.loaiThanhToan || summary?.phuongThucThanhToan || 'PAYOS';
      return {
        ...p,
        phuongThuc: method,
        loaiThanhToan: method,
        tenKhachHang: summary?.tenKhachHang || 'Khách hàng',
        sdtKhachHang: summary?.sdtKhachHang || '',
        tenQuan: summary?.tenQuan || 'Cửa hàng',
        diaChiQuan: summary?.diaChiQuan || '',
        anhMonDaiDien: summary?.anhMonDaiDien || null,
        tenMonDaiDien: summary?.tenMonDaiDien || 'Đơn hàng FoodRoute',
        tongSoMon: summary?.tongSoMon || 0,
        chiTietMon: summary?.chiTietMon || [],
        trangThaiDonHang: summary?.trangThaiDonHang || '',
        thoiGianDat: summary?.thoiGianDat || null,
        thoiGianHenNhan: summary?.thoiGianHenNhan || null,
        ghiChu: summary?.ghiChu || null,
      };
    });

    return { items, total, page, limit, totalPages: Math.ceil(total / limit) };
  }
}

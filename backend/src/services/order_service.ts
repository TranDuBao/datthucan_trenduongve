import { In, LessThan, MoreThan } from 'typeorm';
import { AppDataSource } from '../config/database';
import { DonHangModel } from '../models/don_hang_model';
import { ChiTietDonHangModel } from '../models/chi_tiet_don_hang_model';
import { ThanhToanModel } from '../models/thanh_toan_model';
import { KhachHangModel } from '../models/khach_hang_model';
import { CuaHangModel } from '../models/cua_hang_model';
import { MonAnModel } from '../models/mon_an_model';
import { VoucherModel } from '../models/voucher_model';
import { KhachHangVoucherModel } from '../models/khach_hang_voucher_model';
import { VoucherService } from './voucher_service';
import { RealtimeService } from './realtime_service';
import { NotificationService } from './notification_service';
import { PayOSService } from './payos_service';
import { HoanTienModel } from '../models/hoan_tien_model';
import { MemberPointsService } from './member_points_service';

export enum OrderStatus {
  UNPAID = 'CHO_THANH_TOAN',
  PENDING = 'CHO_XAC_NHAN',
  CONFIRMED = 'DA_XAC_NHAN',
  PREPARING = 'DANG_CHUAN_BI',
  READY = 'SAN_SANG',
  COMPLETED = 'HOAN_TAT',
  CANCELLED = 'DA_HUY',
}

export function normalizeOrderStatus(statusStr: string | null | undefined): string {
  if (!statusStr) return OrderStatus.PENDING;
  const s = statusStr.trim().toUpperCase();
  if (s === 'CHO_THANH_TOAN' || s === 'UNPAID' || s === 'CHỜ THANH TOÁN') return OrderStatus.UNPAID;
  if (s === 'CHO_XAC_NHAN' || s === 'PENDING' || s === 'CHỜ XỬ LÝ' || s === 'CHỜ XÁC NHẬN') return OrderStatus.PENDING;
  if (s === 'DA_XAC_NHAN' || s === 'CONFIRMED' || s === 'ĐÃ XÁC NHẬN') return OrderStatus.CONFIRMED;
  if (s === 'DANG_CHUAN_BI' || s === 'PREPARING' || s === 'ĐANG CHUẨN BỊ' || s === 'CHƯA LÀM') return OrderStatus.PREPARING;
  if (s === 'SAN_SANG' || s === 'READY' || s === 'READY_FOR_PICKUP' || s === 'SẴN SÀNG GHÉ LẤY' || s === 'SẴN SÀNG') return OrderStatus.READY;
  if (s === 'HOAN_TAT' || s === 'HOAN_THANH' || s === 'COMPLETED' || s === 'PICKED_UP' || s === 'ĐÃ HOÀN THÀNH' || s === 'ĐÃ HOÀN TẤT' || s === 'THÀNH CÔNG') return OrderStatus.COMPLETED;
  if (s === 'DA_HUY' || s === 'CANCELLED' || s === 'ĐÃ HỦY') return OrderStatus.CANCELLED;
  return OrderStatus.PENDING;
}

export interface CreatePreOrderDto {
  items: { maMonAn: number; soLuong: number; tenMonAn?: string; ghiChu?: string; size?: string }[];
  maQuan: number;
  thoiGianHenNhan: string;
  phuongThucThanhToan?: string;
  maVoucher?: number;
  maCodeVoucher?: string;
  maKhachHang?: number;
  ghiChu?: string;
  suDungDiem?: boolean;
}

export class OrderService {
  private donHangRepo = AppDataSource.getRepository(DonHangModel);
  private chiTietDonRepo = AppDataSource.getRepository(ChiTietDonHangModel);
  private thanhToanRepo = AppDataSource.getRepository(ThanhToanModel);
  private khachHangRepo = AppDataSource.getRepository(KhachHangModel);
  private storeRepo = AppDataSource.getRepository(CuaHangModel);
  private foodRepo = AppDataSource.getRepository(MonAnModel);
  private voucherService = new VoucherService();

  async createPreOrder(dto: CreatePreOrderDto, userSub?: number) {
    if (!dto.items || dto.items.length === 0) {
      throw new Error('Đơn hàng phải chứa ít nhất 1 món ăn');
    }

    if (!userSub || isNaN(userSub)) {
      throw new Error('Thông tin người dùng không hợp lệ');
    }

    const khachHang = await this.khachHangRepo.findOne({ where: { maTaiKhoan: userSub } });
    if (!khachHang) {
      throw new Error('Tài khoản hiện tại chưa khởi tạo thông tin khách hàng');
    }
    const validKhachHangId = khachHang.maKhachHang;

    const store = await this.storeRepo.findOne({ where: { maQuan: dto.maQuan } });
    if (!store) {
      throw new Error('Nhà hàng không tồn tại');
    }

    const st = String(store.trangThai || '').toLowerCase().trim();
    if (st === 'ngưng kinh doanh' || st === 'đóng cửa') {
      throw new Error(`Cửa hàng "${store.tenQuan}" hiện đang đóng cửa hoặc tạm ngưng nhận đơn!`);
    }

    // BIZ-03 Hardening: Prevent online bank transfer if store has not configured receiving bank account
    const requestedPaymentMethod = (dto.phuongThucThanhToan || 'PAYOS').toUpperCase().trim();
    const isOnlinePayment = requestedPaymentMethod === 'PAYOS' || requestedPaymentMethod === 'VIETQR';
    if (isOnlinePayment) {
      const bankId = (store.tenNganHang || '').trim();
      const accountNo = (store.soTaiKhoanNganHang || '').trim();
      if (!bankId || !accountNo) {
        throw new Error(
          `Nhà hàng "${store.tenQuan}" chưa thiết lập tài khoản ngân hàng nhận tiền. Vui lòng liên hệ nhà hàng để cập nhật thông tin nhận tiền.`
        );
      }
    }

    const pickupDate = new Date(dto.thoiGianHenNhan);
    if (isNaN(pickupDate.getTime())) {
      throw new Error('Thời gian hẹn lấy không hợp lệ');
    }

    const now = new Date();
    if (pickupDate.getTime() < now.getTime() - 60000) {
      throw new Error('Thời gian hẹn nhận phải là thời gian trong tương lai');
    }

    const foodIds = dto.items.map((i) => i.maMonAn);
    const dbFoods = await this.foodRepo.find({ where: { maMonAn: In(foodIds) } });
    const foodMap = new Map<number, MonAnModel>();
    for (const f of dbFoods) foodMap.set(f.maMonAn, f);

    // Chống tạo trùng đơn CHO_THANH_TOAN khi người dùng bấm lại hoặc timeout ở lần 1 (trong vòng 90 giây)
    if (isOnlinePayment) {
      const recentWindow = new Date(Date.now() - 90 * 1000);
      const recentUnpaidOrders = await this.donHangRepo.find({
        where: {
          maKhachHang: validKhachHangId,
          maQuan: dto.maQuan,
          trangThai: 'CHO_THANH_TOAN',
          thoiGianDat: MoreThan(recentWindow),
        },
        order: { thoiGianDat: 'DESC' },
      });

      const requestedSig = [...dto.items]
        .map((i) => `${Number(i.maMonAn)}:${Number(i.soLuong || 1)}`)
        .sort()
        .join('|');

      for (const recentOrder of recentUnpaidOrders) {
        const existingItems = await this.chiTietDonRepo.find({
          where: { maDonHang: recentOrder.maDonHang },
        });
        const existingSig = [...existingItems]
          .map((i) => `${Number(i.maMonAn)}:${Number(i.soLuong)}`)
          .sort()
          .join('|');

        if (existingSig === requestedSig) {
          const existingPayment = await this.thanhToanRepo.findOne({
            where: { maDonHang: recentOrder.maDonHang },
          });
          if (existingPayment) {
            const reusedPaymentData = await this.buildOnlinePaymentData(
              recentOrder,
              existingPayment,
              store,
              Number(recentOrder.tongTien),
            );
            return this.formatCreatedOrderResponse(
              recentOrder,
              store,
              existingItems,
              foodMap,
              reusedPaymentData,
            );
          }
        }
      }
    }

    let itemsSubTotal = 0;
    const validatedItems: { maMonAn: number; tenMonAn: string; gia: number; soLuong: number; ghiChu?: string }[] = [];

    for (const item of dto.items) {
      const dbFood = foodMap.get(item.maMonAn);
      if (!dbFood) {
        throw new Error(`Món ăn #${item.maMonAn} không tồn tại`);
      }
      if (dbFood.maQuan !== dto.maQuan) {
        throw new Error(`Món ăn "${dbFood.tenMonAn}" không thuộc nhà hàng đã chọn`);
      }
      if (dbFood.trangThaiMon === 'HET_HANG' || dbFood.trangThaiMon === 'TAM_NGUNG') {
        throw new Error(`Món ăn "${dbFood.tenMonAn}" hiện đang tạm hết hàng`);
      }

      const realPrice = Number(dbFood.giaMonAn);
      const clientPrice = Number((item as any).gia);
      const effectivePrice = !isNaN(clientPrice) && clientPrice >= realPrice ? clientPrice : realPrice;
      const qty = Math.max(1, Number(item.soLuong) || 1);

      const currentStock = dbFood.soLuongMon !== null && dbFood.soLuongMon !== undefined ? Number(dbFood.soLuongMon) : 100;
      if (currentStock < qty) {
        throw new Error(`Món ăn "${dbFood.tenMonAn}" chỉ còn ${currentStock} phần, không đủ số lượng đặt (${qty})`);
      }

      itemsSubTotal += effectivePrice * qty;

      validatedItems.push({
        maMonAn: dbFood.maMonAn,
        tenMonAn: item.tenMonAn || dbFood.tenMonAn,
        gia: effectivePrice,
        soLuong: qty,
        ghiChu: item.ghiChu ? String(item.ghiChu).trim() : undefined,
      });
    }

    const { savedOrder, itemEntities, thanhToan, finalTotal } = await AppDataSource.transaction(async (manager) => {
      let finalTotal = itemsSubTotal;
      let appliedVoucherId = dto.maVoucher;

      if (dto.maCodeVoucher && dto.maCodeVoucher.trim()) {
        try {
          const voucherRes = await this.voucherService.applyAndIncrementVoucherUsageInTransaction(
            manager,
            dto.maCodeVoucher,
            dto.maQuan,
            itemsSubTotal,
            validKhachHangId
          );
          appliedVoucherId = voucherRes.maVoucher;
          finalTotal = Math.max(itemsSubTotal - voucherRes.discountAmount, 0);
        } catch (err: any) {
          throw new Error(`Lỗi áp dụng Voucher: ${err.message}`);
        }
      }

      let diemSuDung = 0;
      let tienGiamTuDiem = 0;
      if (dto.suDungDiem && finalTotal > 0) {
        const ptsRes = await MemberPointsService.getInstance().reservePointsForOrder(
          manager,
          validKhachHangId,
          finalTotal
        );
        diemSuDung = ptsRes.diemSuDung;
        tienGiamTuDiem = ptsRes.tienGiamTuDiem;
        finalTotal = Math.max(finalTotal - tienGiamTuDiem, 0);
      }

      const method = (dto.phuongThucThanhToan || 'PAYOS').toUpperCase();
      const isOnlineMethod = method === 'PAYOS' || method === 'VIETQR' || method === 'MOMO' || method === 'VNPAY';
      const initialStatus = isOnlineMethod ? OrderStatus.UNPAID : OrderStatus.PENDING;

      const donHang = manager.create(DonHangModel, {
        maKhachHang: validKhachHangId,
        maQuan: dto.maQuan,
        maVoucher: appliedVoucherId,
        trangThai: initialStatus,
        tongTien: finalTotal,
        diemSuDung,
        tienGiamTuDiem,
        thoiGianHenNhan: pickupDate,
        loaiDonHang: 'PRE_ORDER',
        phuongThucThanhToan: dto.phuongThucThanhToan || 'PAYOS',
        ghiChu: dto.ghiChu ? String(dto.ghiChu).trim() : undefined,
      });

      let savedOrder: DonHangModel;
      try {
        savedOrder = await manager.save(donHang);
      } catch (saveErr: any) {
        // Phòng hộ: Nếu database bị mất sequence DEFAULT trên cột madonhang
        const maxRes = await manager.query(`SELECT COALESCE(MAX(madonhang), 0) + 1 as next_id FROM donhang`);
        const manualId = Number(maxRes[0]?.next_id || 1);
        donHang.maDonHang = manualId;
        await manager.createQueryBuilder()
          .insert()
          .into(DonHangModel)
          .values(donHang)
          .execute();
        savedOrder = donHang;
      }

      let nextChiTietId = 0;
      try {
        const ctRes = await manager.query(`SELECT COALESCE(MAX(machitietdon), 0) as max_id FROM chitietdonhang`);
        nextChiTietId = Number(ctRes[0]?.max_id || 0);
      } catch (_) {}

      const itemEntities = validatedItems.map((item, idx) =>
        manager.create(ChiTietDonHangModel, {
          ...(nextChiTietId > 0 ? { maChiTietDon: nextChiTietId + idx + 1 } : {}),
          maDonHang: savedOrder.maDonHang,
          maMonAn: item.maMonAn,
          tenMonAn: item.tenMonAn,
          gia: item.gia,
          soLuong: item.soLuong,
          trangThaiMon: 'chưa làm',
          ghiChu: item.ghiChu || undefined,
        })
      );

      await manager.save(itemEntities);

      let nextThanhToanId;
      try {
        const ttRes = await manager.query(`SELECT COALESCE(MAX(mathanhtoan), 0) + 1 as next_id FROM thanhtoan`);
        if (ttRes && ttRes[0]?.next_id) nextThanhToanId = Number(ttRes[0].next_id);
      } catch (_) {}

      const thanhToan = manager.create(ThanhToanModel, {
        ...(nextThanhToanId ? { maThanhToan: nextThanhToanId } : {}),
        maDonHang: savedOrder.maDonHang,
        soTien: finalTotal,
        trangThai: 'CHO_THANH_TOAN',
        loaiThanhToan: dto.phuongThucThanhToan || 'PAYOS',
        noiDung: `Khởi tạo thanh toán cho đơn pre-order #${savedOrder.maDonHang}`,
      });

      await manager.save(thanhToan);

      // Gom số lượng cần trừ theo maMonAn và sắp xếp tăng dần theo ID để loại trừ hoàn toàn nguy cơ Deadlock giữa các transaction
      const itemQtyMap = new Map<number, { maMonAn: number; tenMonAn: string; totalQty: number }>();
      for (const item of validatedItems) {
        const existing = itemQtyMap.get(item.maMonAn);
        if (existing) {
          existing.totalQty += item.soLuong;
        } else {
          itemQtyMap.set(item.maMonAn, {
            maMonAn: item.maMonAn,
            tenMonAn: item.tenMonAn,
            totalQty: item.soLuong,
          });
        }
      }

      // Sắp xếp ID món tăng dần trước khi lock (pessimistic_write) trong cùng một transaction
      const sortedItemsForLock = Array.from(itemQtyMap.values()).sort((a, b) => a.maMonAn - b.maMonAn);

      // Trừ số lượng món ăn (soLuongMon) có khóa ghi pessimistic_write theo thứ tự ID đã sắp xếp
      for (const item of sortedItemsForLock) {
        const dbFood = await manager.findOne(MonAnModel, {
          where: { maMonAn: item.maMonAn },
          lock: { mode: 'pessimistic_write' },
        });

        if (dbFood) {
          const currentStock = dbFood.soLuongMon !== null && dbFood.soLuongMon !== undefined ? Number(dbFood.soLuongMon) : 100;
          if (currentStock < item.totalQty) {
            throw new Error(`Món ăn "${dbFood.tenMonAn}" chỉ còn ${currentStock} phần, không đủ số lượng đặt (${item.totalQty})`);
          }
          const newStock = Math.max(0, currentStock - item.totalQty);
          dbFood.soLuongMon = newStock;
          if (newStock === 0) {
            dbFood.trangThaiMon = 'HET_HANG';
          }
          await manager.save(dbFood);
        }
      }

      return { savedOrder, itemEntities, thanhToan, finalTotal };
    });

    const isOnline =
      (savedOrder.phuongThucThanhToan || '').toUpperCase() === 'PAYOS' ||
      (savedOrder.phuongThucThanhToan || '').toUpperCase() === 'VIETQR' ||
      (savedOrder.phuongThucThanhToan || '').toUpperCase() === 'MOMO' ||
      (savedOrder.phuongThucThanhToan || '').toUpperCase() === 'VNPAY';

    // Only emit order:created to restaurant immediately for non-online methods (e.g. COD)
    // For online payments, order:created will be emitted after payment verification succeeds
    if (!isOnline) {
      RealtimeService.getInstance().emitOrderCreated(savedOrder.maQuan, savedOrder.maDonHang, {
        maDonHang: savedOrder.maDonHang,
        maKhachHang: savedOrder.maKhachHang,
        tongTien: savedOrder.tongTien,
        thoiGianHenNhan: savedOrder.thoiGianHenNhan,
        itemsCount: validatedItems.length,
        status: savedOrder.trangThai,
        ghiChu: savedOrder.ghiChu,
      });

      // Persist & Emit Notifications in background so PayOS QR creation is not blocked by FCM calls
      const notifPromises: Promise<unknown>[] = [];
      if (savedOrder.maQuan) {
        notifPromises.push(
          NotificationService.getInstance().sendNotification({
            recipientId: savedOrder.maQuan,
            recipientRole: 'restaurant',
            type: 'order:created',
            title: 'Đơn hàng mới',
            body: `Đơn hàng mới #DH-${savedOrder.maDonHang} (${validatedItems.length} món). Tổng tiền: ${Number(savedOrder.tongTien).toLocaleString('vi-VN')}đ.`,
            data: { orderId: savedOrder.maDonHang, maQuan: savedOrder.maQuan, status: savedOrder.trangThai },
          }),
        );
      }

      if (userSub) {
        notifPromises.push(
          NotificationService.getInstance().sendNotification({
            recipientId: userSub,
            recipientRole: 'user',
            type: 'order_created',
            title: 'Đặt món thành công',
            body: `Đơn hàng #DH-${savedOrder.maDonHang} tại ${store.tenQuan} đã được đặt thành công. Quán sẽ sớm xác nhận đơn của bạn.`,
            titleEn: 'Order placed successfully',
            bodyEn: `Your order #DH-${savedOrder.maDonHang} at ${store.tenQuan} has been placed successfully. The store will confirm soon.`,
            data: { orderId: String(savedOrder.maDonHang), maQuan: String(savedOrder.maQuan), status: savedOrder.trangThai },
            idempotencyKey: `order_created:${savedOrder.maDonHang}:user`,
          }),
        );
      }

      notifPromises.push(
        NotificationService.getInstance().sendNotification({
          recipientId: 0,
          recipientRole: 'admin',
          type: 'order:created',
          title: 'Đơn hàng mới trên hệ thống',
          body: `Đơn hàng mới #DH-${savedOrder.maDonHang} vừa được tạo tại quán ID ${savedOrder.maQuan}.`,
          data: { orderId: savedOrder.maDonHang, maQuan: savedOrder.maQuan },
        }),
      );

      void Promise.allSettled(notifPromises).catch((notifErr) => {
        console.error('[OrderService] Failed to send order:created notification:', notifErr);
      });
    }

    if (savedOrder.maVoucher && savedOrder.maQuan) {
      RealtimeService.getInstance().emitVoucherUpdated(savedOrder.maQuan, {
        maVoucher: savedOrder.maVoucher,
        orderId: savedOrder.maDonHang,
        action: 'USED',
      });
    }

    const paymentData =
      isOnline && thanhToan
        ? await this.buildOnlinePaymentData(savedOrder, thanhToan, store, finalTotal)
        : null;

    return this.formatCreatedOrderResponse(
      savedOrder,
      store,
      itemEntities,
      foodMap,
      paymentData,
    );
  }

  private async buildOnlinePaymentData(
    savedOrder: DonHangModel,
    thanhToan: ThanhToanModel,
    store: CuaHangModel,
    finalTotal: number,
  ) {
    const payosResult = await PayOSService.createPaymentLink({
      orderCode: savedOrder.maDonHang,
      amount: finalTotal,
      description: `DH${savedOrder.maDonHang}`,
    });

    if (payosResult) {
      if (payosResult.orderCode && thanhToan) {
        thanhToan.taiKhoanThanhToan = String(payosResult.orderCode);
        await this.thanhToanRepo.save(thanhToan).catch(() => {});
      }
      const transferContent = payosResult.description;
      const qrUrl = `https://img.vietqr.io/image/${payosResult.bin}-${payosResult.accountNumber}-compact2.png?amount=${Math.round(finalTotal)}&addInfo=${encodeURIComponent(transferContent)}&accountName=${encodeURIComponent(payosResult.accountName)}`;

      return {
        maThanhToan: thanhToan.maThanhToan,
        loaiThanhToan: savedOrder.phuongThucThanhToan,
        soTien: finalTotal,
        trangThai: thanhToan.trangThai,
        bankName: payosResult.bin,
        accountNumber: payosResult.accountNumber,
        accountName: payosResult.accountName,
        transferContent,
        qrUrl,
      };
    }

    // Fallback tài khoản ngân hàng của quán nếu PayOS gặp lỗi
    const rawBank = (store.tenNganHang || '').trim();
    const match = rawBank.match(/\(([^)]+)\)/);
    const bankId = match ? match[1].trim() : rawBank;
    const accountNo = (store.soTaiKhoanNganHang || '').trim();
    const accountName = (store.tenChuTaiKhoan || store.tenQuan || '').trim();

    if (bankId && accountNo) {
      const transferContent = `DH${savedOrder.maDonHang}`;
      const qrUrl = `https://img.vietqr.io/image/${bankId}-${accountNo}-compact2.png?amount=${Math.round(finalTotal)}&addInfo=${encodeURIComponent(transferContent)}&accountName=${encodeURIComponent(accountName)}`;

      return {
        maThanhToan: thanhToan.maThanhToan,
        loaiThanhToan: savedOrder.phuongThucThanhToan,
        soTien: finalTotal,
        trangThai: thanhToan.trangThai,
        bankName: bankId,
        accountNumber: accountNo,
        accountName: accountName,
        transferContent,
        qrUrl,
      };
    }
    return null;
  }

  private formatCreatedOrderResponse(
    savedOrder: DonHangModel,
    store: CuaHangModel,
    itemEntities: ChiTietDonHangModel[],
    foodMap: Map<number, MonAnModel>,
    paymentData: any,
  ) {
    return {
      orderId: savedOrder.maDonHang,
      maDonHang: savedOrder.maDonHang,
      restaurantId: store.maQuan,
      restaurantName: store.tenQuan,
      tenQuan: store.tenQuan,
      restaurantAddress: store.diaChi,
      diaChi: store.diaChi,
      lat: store.lat ? Number(store.lat) : undefined,
      lng: store.lng ? Number(store.lng) : undefined,
      restaurantPhone: store.sdt || '',
      sdt: store.sdt || '',
      status: savedOrder.trangThai,
      trangThai: savedOrder.trangThai,
      tongTien: savedOrder.tongTien,
      phuongThucThanhToan: savedOrder.phuongThucThanhToan,
      thoiGianHenNhan: savedOrder.thoiGianHenNhan,
      items: itemEntities.map((item) => ({
        maMonAn: item.maMonAn,
        tenMonAn: item.tenMonAn,
        soLuong: item.soLuong,
        gia: Number(item.gia),
        img: item.maMonAn ? (foodMap.get(item.maMonAn)?.img || '') : '',
        image: item.maMonAn ? (foodMap.get(item.maMonAn)?.img || '') : '',
      })),
      payment: paymentData,
    };
  }

  async getMyOrders(maKhachHang: number) {
    if (!maKhachHang || isNaN(maKhachHang)) return [];

    // Tự động hủy đơn hàng chờ thanh toán quá hạn 15 phút (tránh treo đơn rác)
    try {
      const fifteenMinutesAgo = new Date(Date.now() - 15 * 60 * 1000);
      const expiredUnpaidOrders = await this.donHangRepo.find({
        where: {
          maKhachHang,
          trangThai: In(['CHO_THANH_TOAN', 'UNPAID', 'chờ thanh toán']),
          thoiGianDat: LessThan(fifteenMinutesAgo),
        },
      });

      for (const expOrder of expiredUnpaidOrders) {
        expOrder.trangThai = 'DA_HUY';
        expOrder.lyDoHuy = 'Hết thời gian chờ thanh toán (Quá 15 phút)';
        await this.donHangRepo.save(expOrder);
        await this.rollbackInventoryAndVoucher(expOrder.maDonHang);
      }
    } catch (e) {
      console.warn('[OrderService] Auto-cancel expired orders warning:', e);
    }


    const orders = await this.donHangRepo.find({
      where: { maKhachHang },
      order: { thoiGianDat: 'DESC' },
    });

    if (orders.length === 0) return [];

    // Batch load items
    const orderIds = orders.map((o) => o.maDonHang);
    const allItems = await this.chiTietDonRepo.find({
      where: { maDonHang: In(orderIds) },
    });

    const itemsByOrder = new Map<number, ChiTietDonHangModel[]>();
    for (const item of allItems) {
      if (!itemsByOrder.has(item.maDonHang)) {
        itemsByOrder.set(item.maDonHang, []);
      }
      itemsByOrder.get(item.maDonHang)!.push(item);
    }

    // Batch load restaurant info
    const restaurantIds = [...new Set(orders.map((o) => o.maQuan).filter(Boolean) as number[])];
    const restaurants = restaurantIds.length > 0
      ? await this.storeRepo.find({ where: { maQuan: In(restaurantIds) } })
      : [];
    const restaurantMap = new Map<number, CuaHangModel>();
    for (const r of restaurants) restaurantMap.set(r.maQuan, r);

    // Batch load refunds
    const hoanTienRepo = AppDataSource.getRepository(HoanTienModel);
    const refunds = await hoanTienRepo.find({ where: { maDonHang: In(orderIds) } });
    const refundMap = new Map<number, HoanTienModel>();
    for (const rf of refunds) refundMap.set(rf.maDonHang, rf);

    // Batch load food items (and fallback by store + name when historical maMonAn is stale)
    const { foodMap, restaurantFoodByName } = await this.buildOrderFoodLookup(orders, itemsByOrder);

    return orders.map((order) => {
      const cuaHang = order.maQuan ? restaurantMap.get(order.maQuan) : undefined;
      const ref = refundMap.get(order.maDonHang);

      return {
        maDonHang: order.maDonHang,
        maQuan: order.maQuan,
        trangThai: order.trangThai,
        tongTien: order.tongTien,
        thoiGianHenNhan: order.thoiGianHenNhan,
        thoiGianDat: order.thoiGianDat,
        loaiDonHang: order.loaiDonHang,
        phuongThucThanhToan: order.phuongThucThanhToan,
        lyDoHuy: order.lyDoHuy,
        tenQuan: cuaHang?.tenQuan ?? 'Nhà hàng lộ trình',
        diaChi: cuaHang?.diaChi ?? 'Địa chỉ tự đến lấy',
        lat: cuaHang?.lat ? Number(cuaHang.lat) : undefined,
        lng: cuaHang?.lng ? Number(cuaHang.lng) : undefined,
        sdt: cuaHang?.sdt || undefined,
        refund: ref || null,
        refundStatus: ref?.trangThaiHoanTien || null,
        refundAmount: ref?.soTienHoan ? Number(ref.soTienHoan) : null,
        items: (itemsByOrder.get(order.maDonHang) || []).map((item) => {
          const food = this.resolveOrderItemFood(item, order.maQuan, foodMap, restaurantFoodByName);
          return {
            maMonAn: item.maMonAn,
            tenMonAn: item.tenMonAn,
            soLuong: item.soLuong,
            gia: Number(item.gia),
            img: food?.img || '',
            image: food?.img || '',
            hinhAnh: food?.img || '',
          };
        }),
      };
    });
  }

  async getOrderById(maDonHang: number) {
    if (!maDonHang || isNaN(maDonHang)) return null;

    const order = await this.donHangRepo.findOne({ where: { maDonHang } });
    if (!order) return null;

    const items = await this.chiTietDonRepo.find({ where: { maDonHang } });

    const cuaHang = order.maQuan
      ? await this.storeRepo.findOne({ where: { maQuan: order.maQuan } })
      : null;

    const itemsByOrder = new Map<number, ChiTietDonHangModel[]>([[maDonHang, items]]);
    const { foodMap, restaurantFoodByName } = await this.buildOrderFoodLookup([order], itemsByOrder);

    const hoanTienRepo = AppDataSource.getRepository(HoanTienModel);
    const ref = await hoanTienRepo.findOne({ where: { maDonHang } });

    return {
      ...order,
      tenQuan: cuaHang?.tenQuan ?? 'Nhà hàng lộ trình',
      diaChi: cuaHang?.diaChi ?? 'Địa chỉ tự đến lấy',
      lat: cuaHang?.lat ? Number(cuaHang.lat) : undefined,
      lng: cuaHang?.lng ? Number(cuaHang.lng) : undefined,
      sdt: cuaHang?.sdt || undefined,
      refund: ref || null,
      refundStatus: ref?.trangThaiHoanTien || null,
      refundAmount: ref?.soTienHoan ? Number(ref.soTienHoan) : null,
      items: items.map((item) => {
        const food = this.resolveOrderItemFood(item, order.maQuan, foodMap, restaurantFoodByName);
        return {
          maMonAn: item.maMonAn,
          tenMonAn: item.tenMonAn,
          soLuong: item.soLuong,
          gia: Number(item.gia),
          img: food?.img || '',
          image: food?.img || '',
          hinhAnh: food?.img || '',
          ghiChu: item.ghiChu || '',
        };
      }),
    };
  }

  private async buildOrderFoodLookup(
    orders: { maDonHang: number; maQuan?: number }[],
    itemsByOrder: Map<number, ChiTietDonHangModel[]>,
  ) {
    const allItems = Array.from(itemsByOrder.values()).flat();
    const allFoodIds = [...new Set(allItems.map((i) => i.maMonAn).filter(Boolean) as number[])];
    const foods = allFoodIds.length > 0
      ? await this.foodRepo.find({ where: { maMonAn: In(allFoodIds) } })
      : [];
    const foodMap = new Map<number, MonAnModel>();
    for (const f of foods) foodMap.set(f.maMonAn, f);

    const fallbackRestaurantIds = new Set<number>();
    for (const order of orders) {
      if (!order.maQuan) continue;
      for (const item of itemsByOrder.get(order.maDonHang) || []) {
        const food = item.maMonAn ? foodMap.get(item.maMonAn) : undefined;
        const itemName = (item.tenMonAn || '').trim().toLowerCase();
        const foodName = (food?.tenMonAn || '').trim().toLowerCase();
        if (!food || food.maQuan !== order.maQuan || (itemName && foodName !== itemName)) {
          fallbackRestaurantIds.add(order.maQuan);
        }
      }
    }

    const restaurantFoodByName = new Map<string, MonAnModel>();
    if (fallbackRestaurantIds.size > 0) {
      const storeFoods = await this.foodRepo.find({
        where: { maQuan: In([...fallbackRestaurantIds]) },
      });
      for (const sf of storeFoods) {
        if (!sf.maQuan) continue;
        const key = `${sf.maQuan}:${(sf.tenMonAn || '').trim().toLowerCase()}`;
        if (!restaurantFoodByName.has(key)) restaurantFoodByName.set(key, sf);
        if (sf.tenMonAnEn) {
          const enKey = `${sf.maQuan}:${sf.tenMonAnEn.trim().toLowerCase()}`;
          if (!restaurantFoodByName.has(enKey)) restaurantFoodByName.set(enKey, sf);
        }
      }
    }

    return { foodMap, restaurantFoodByName };
  }

  private resolveOrderItemFood(
    item: ChiTietDonHangModel,
    orderMaQuan: number | undefined,
    foodMap: Map<number, MonAnModel>,
    restaurantFoodByName: Map<string, MonAnModel>,
  ): MonAnModel | undefined {
    const byId = item.maMonAn ? foodMap.get(item.maMonAn) : undefined;
    const itemName = (item.tenMonAn || '').trim().toLowerCase();
    const byIdName = (byId?.tenMonAn || '').trim().toLowerCase();
    const byIdValid = Boolean(
      byId &&
        (!orderMaQuan || byId.maQuan === orderMaQuan) &&
        (!itemName || byIdName === itemName),
    );
    if (byIdValid) return byId;

    if (orderMaQuan && itemName) {
      const byName = restaurantFoodByName.get(`${orderMaQuan}:${itemName}`);
      if (byName) return byName;
    }
    return byId;
  }

  async updateOrderStatus(maDonHang: number, status: string, lyDo?: string, updatedBy?: string) {
    const order = await this.donHangRepo.findOne({
      where: { maDonHang },
    });
    if (!order) throw new Error('Đơn hàng không tồn tại');

    const prevStatus = order.trangThai;
    const normalized = normalizeOrderStatus(status);

    // Prevent duplicate notification emission if status didn't change
    if (prevStatus === normalized) {
      return order;
    }

    order.trangThai = normalized;
    if (lyDo) {
      order.lyDoHuy = lyDo;
    } else if (normalized === 'DA_HUY' && !order.lyDoHuy) {
      order.lyDoHuy = updatedBy === 'user' ? 'Khách hàng hủy đơn' : 'Quán hủy đơn';
    }
    const saved = await this.donHangRepo.save(order);

    // Rollback food stock and voucher when order is cancelled
    if (normalized === 'DA_HUY' && prevStatus !== 'DA_HUY') {
      await this.rollbackInventoryAndVoucher(maDonHang);
    }

    RealtimeService.getInstance().emitOrderStatusChanged(
      saved.maQuan,
      saved.maDonHang,
      saved.trangThai,
      saved.maKhachHang,
    );

    // Persist & Emit Notifications based on status
    try {
      const store = saved.maQuan ? await this.storeRepo.findOne({ where: { maQuan: saved.maQuan } }) : null;
      const tenQuan = store?.tenQuan || 'Nhà hàng';

      if ((normalized === 'DA_XAC_NHAN' || normalized === 'DANG_CHUAN_BI') && saved.maKhachHang) {
        const kh = await this.khachHangRepo.findOne({ where: { maKhachHang: saved.maKhachHang } });
        const targetUserId = kh?.maTaiKhoan || saved.maKhachHang;

        await NotificationService.getInstance().sendNotification({
          recipientId: targetUserId,
          recipientRole: 'user',
          type: 'order_confirmed',
          title: 'Quán đã xác nhận đơn hàng',
          body: `${tenQuan} đã nhận đơn #${saved.maDonHang} và đang chuẩn bị món ăn cho bạn.`,
          titleEn: 'Order confirmed',
          bodyEn: `${tenQuan} has confirmed your order #${saved.maDonHang} and is preparing it.`,
          data: { orderId: String(saved.maDonHang), maQuan: String(saved.maQuan), status: normalized },
          idempotencyKey: `order_confirmed:${saved.maDonHang}`,
        });
      } else if (normalized === 'SAN_SANG' && saved.maKhachHang) {
        const kh = await this.khachHangRepo.findOne({ where: { maKhachHang: saved.maKhachHang } });
        const targetUserId = kh?.maTaiKhoan || saved.maKhachHang;
        const isDineIn = saved.loaiDonHang === 'DINE_IN' || saved.loaiDonHang === 'AN_TAI_QUAN';

        await NotificationService.getInstance().sendNotification({
          recipientId: targetUserId,
          recipientRole: 'user',
          type: 'order_ready',
          title: 'Món ăn đã sẵn sàng',
          body: isDineIn
            ? `Món ăn của bạn đã sẵn sàng tại bàn! Mời bạn thưởng thức tại ${tenQuan} (mã đơn #${saved.maDonHang}).`
            : `Món của bạn đã xong, mời bạn đến ${tenQuan} lấy món (mã đơn #${saved.maDonHang}).`,
          titleEn: 'Your order is ready',
          bodyEn: isDineIn
            ? `Your meal is ready at the table! Enjoy your food at ${tenQuan} (order #${saved.maDonHang}).`
            : `Your food is ready! Please pick it up at ${tenQuan} (order #${saved.maDonHang}).`,
          data: { orderId: String(saved.maDonHang), maQuan: String(saved.maQuan), status: normalized, loaiDonHang: saved.loaiDonHang },
          idempotencyKey: `order_ready:${saved.maDonHang}`,
        });
      } else if (normalized === 'HOAN_TAT' && saved.maKhachHang) {
        const kh = await this.khachHangRepo.findOne({ where: { maKhachHang: saved.maKhachHang } });
        const targetUserId = kh?.maTaiKhoan || saved.maKhachHang;

        await NotificationService.getInstance().sendNotification({
          recipientId: targetUserId,
          recipientRole: 'user',
          type: 'order_completed',
          title: 'Đơn hàng hoàn tất',
          body: `Đơn hàng #${saved.maDonHang} đã hoàn tất. Cảm ơn bạn đã ghé ${tenQuan}!`,
          titleEn: 'Order completed',
          bodyEn: `Order #${saved.maDonHang} is complete. Thank you for visiting ${tenQuan}!`,
          data: { orderId: String(saved.maDonHang), maQuan: String(saved.maQuan), status: normalized },
          idempotencyKey: `order_completed:${saved.maDonHang}`,
        });

        // Cộng điểm thành viên + gửi mail cảm ơn (fire-and-forget)
        MemberPointsService.getInstance().processOrderCompletion({
          maDonHang: saved.maDonHang,
          maKhachHang: saved.maKhachHang!,
          tongTien: Number(saved.tongTien ?? 0),
          maQuan: saved.maQuan,
        }).catch((e: any) => console.error('[OrderService] memberPoints error:', e?.message));
      } else if (normalized === 'DA_HUY') {
        if (Number(saved.diemSuDung ?? 0) > 0 && saved.maKhachHang) {
          MemberPointsService.getInstance()
            .refundPointsForOrder(saved.maKhachHang, Number(saved.diemSuDung), saved.maDonHang)
            .catch((e: any) => console.error('[OrderService] refundPoints error:', e?.message));
        }

        const payment = await this.thanhToanRepo.findOne({
          where: { maDonHang: saved.maDonHang, trangThai: In(['DA_THANH_TOAN', 'THANH_TOAN_THANH_CONG', 'PAID']) },
        });
        const isPaid = !!payment;

        if (updatedBy === 'user') {
          // 1. Khách hủy đơn -> Báo nhà hàng
          if (saved.maQuan) {
            await NotificationService.getInstance().sendNotification({
              recipientId: saved.maQuan,
              recipientRole: 'restaurant',
              type: 'order_cancelled',
              title: 'Khách hàng hủy đơn',
              body: `Khách hàng đã hủy đơn hàng #${saved.maDonHang}.${lyDo ? ` Lý do: ${lyDo}` : ''}`,
              titleEn: 'Customer cancelled order',
              bodyEn: `Customer has cancelled order #${saved.maDonHang}.${lyDo ? ` Reason: ${lyDo}` : ''}`,
              data: { orderId: String(saved.maDonHang), maQuan: String(saved.maQuan), status: normalized },
              idempotencyKey: `order_cancelled:${saved.maDonHang}:restaurant`,
            });
          }

          // 2. Khách hủy đơn -> Lưu thông báo xác nhận hủy thành công cho khách hàng
          if (saved.maKhachHang) {
            const kh = await this.khachHangRepo.findOne({ where: { maKhachHang: saved.maKhachHang } });
            const targetUserId = kh?.maTaiKhoan || saved.maKhachHang;
            const refundNoticeVi = isPaid ? ' Tiền đã thanh toán sẽ được hệ thống xử lý hoàn lại cho bạn.' : '';
            const refundNoticeEn = isPaid ? ' Paid amount will be refunded to your account automatically.' : '';

            await NotificationService.getInstance().sendNotification({
              recipientId: targetUserId,
              recipientRole: 'user',
              type: 'order_cancelled',
              title: 'Đã hủy đơn hàng',
              body: `Bạn đã hủy thành công đơn hàng #${saved.maDonHang} tại ${tenQuan}.${lyDo ? ` Lý do: ${lyDo}.` : ''}${refundNoticeVi}`,
              titleEn: 'Order cancelled',
              bodyEn: `You have cancelled order #${saved.maDonHang} at ${tenQuan}.${lyDo ? ` Reason: ${lyDo}.` : ''}${refundNoticeEn}`,
              data: { orderId: String(saved.maDonHang), maQuan: String(saved.maQuan), status: normalized, isPaid: String(isPaid), lyDo },
              idempotencyKey: `order_cancelled:${saved.maDonHang}:user`,
            });
          }
        } else if (saved.maKhachHang) {
          // Nhà hàng hoặc hệ thống từ chối/hủy -> Báo khách hàng
          const kh = await this.khachHangRepo.findOne({ where: { maKhachHang: saved.maKhachHang } });
          const targetUserId = kh?.maTaiKhoan || saved.maKhachHang;

          const refundNoticeVi = isPaid ? ' Tiền đã thanh toán sẽ được hệ thống xử lý hoàn lại cho bạn.' : '';
          const refundNoticeEn = isPaid ? ' Paid amount will be refunded to your account automatically.' : '';

          await NotificationService.getInstance().sendNotification({
            recipientId: targetUserId,
            recipientRole: 'user',
            type: 'order_cancelled',
            title: 'Đơn hàng đã bị hủy',
            body: `${tenQuan} đã hủy đơn hàng #${saved.maDonHang}.${lyDo ? ` Lý do: ${lyDo}.` : ''}${refundNoticeVi}`,
            titleEn: 'Order has been cancelled',
            bodyEn: `${tenQuan} has cancelled order #${saved.maDonHang}.${lyDo ? ` Reason: ${lyDo}.` : ''}${refundNoticeEn}`,
            data: { orderId: String(saved.maDonHang), maQuan: String(saved.maQuan), status: normalized, isPaid: String(isPaid), lyDo },
            idempotencyKey: `order_cancelled:${saved.maDonHang}:user`,
          });
        }
      }
    } catch (notifErr) {
      console.error('[OrderService] Failed to send status notification:', notifErr);
    }

    return saved;
  }

  async rollbackInventoryAndVoucher(maDonHang: number) {
    const order = await this.donHangRepo.findOne({ where: { maDonHang } });
    if (!order) return;

    try {
      const orderItems = await this.chiTietDonRepo.find({ where: { maDonHang } });
      for (const item of orderItems) {
        if (item.maMonAn) {
          const dbFood = await this.foodRepo.findOne({ where: { maMonAn: item.maMonAn } });
          if (dbFood) {
            const currentStock =
              dbFood.soLuongMon !== null && dbFood.soLuongMon !== undefined
                ? Number(dbFood.soLuongMon)
                : 0;
            dbFood.soLuongMon = currentStock + Number(item.soLuong || 1);
            if (dbFood.trangThaiMon === 'HET_HANG') {
              dbFood.trangThaiMon = 'DANG_BAN';
            }
            await this.foodRepo.save(dbFood);
          }
        }
      }

      if (order.maVoucher) {
        const voucherRepo = AppDataSource.getRepository(VoucherModel);
        const v = await voucherRepo.findOne({ where: { maVoucher: order.maVoucher } });
        if (order.maKhachHang) {
          const khVoucherRepo = AppDataSource.getRepository(KhachHangVoucherModel);
          const khVoucher = await khVoucherRepo.findOne({
            where: { maKhachHang: order.maKhachHang, maVoucher: order.maVoucher },
          });
          // Idempotency check: only refund if customer voucher is currently marked as used
          if (khVoucher && khVoucher.daSuDung) {
            khVoucher.daSuDung = false;
            await khVoucherRepo.save(khVoucher);

            if (v && Number(v.soLuongDaSuDung || 0) > 0) {
              v.soLuongDaSuDung = Number(v.soLuongDaSuDung) - 1;
              await voucherRepo.save(v);
            }
          }
        } else if (v && Number(v.soLuongDaSuDung || 0) > 0) {
          v.soLuongDaSuDung = Number(v.soLuongDaSuDung) - 1;
          await voucherRepo.save(v);
        }
      }

      if (Number(order.diemSuDung ?? 0) > 0 && order.maKhachHang) {
        await MemberPointsService.getInstance().refundPointsForOrder(
          order.maKhachHang,
          Number(order.diemSuDung),
          order.maDonHang
        );
      }
    } catch (rollbackErr) {
      console.error('[OrderService] Error during inventory/voucher rollback:', rollbackErr);
    }
  }
}

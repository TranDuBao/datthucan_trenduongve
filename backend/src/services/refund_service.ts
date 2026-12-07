import { In, Not } from 'typeorm';
import { AppDataSource } from '../config/database';
import { DonHangModel } from '../models/don_hang_model';
import { ChiTietDonHangModel } from '../models/chi_tiet_don_hang_model';
import { MonAnModel } from '../models/mon_an_model';
import { ThanhToanModel } from '../models/thanh_toan_model';
import { HoanTienModel, RefundStatus } from '../models/hoan_tien_model';
import { KhachHangModel } from '../models/khach_hang_model';
import { CuaHangModel } from '../models/cua_hang_model';
import { RealtimeService } from './realtime_service';
import { NotificationService } from './notification_service';
import { OrderService, normalizeOrderStatus } from './order_service';
import { PayOSService } from './payos_service';
import { MemberPointsService } from './member_points_service';

export interface CancelAndRefundParams {
  maDonHang: number;
  requesterRole: 'user' | 'restaurant' | 'admin';
  requesterSub?: number;
  maQuan?: number;
  reason?: string;
  bankInfo?: {
    bankName?: string;
    accountNumber?: string;
    accountName?: string;
  };
}

export interface OrderDisplaySummary {
  maDonHang: number;
  tenKhachHang: string;
  sdtKhachHang: string;
  tenQuan: string;
  diaChiQuan: string;
  phuongThucThanhToan: string;
  trangThaiDonHang: string;
  tongTienDon: number;
  thoiGianDat: Date | string | null;
  thoiGianHenNhan: Date | string | null;
  ghiChu: string | null;
  anhMonDaiDien: string | null;
  tenMonDaiDien: string;
  tongSoMon: number;
  chiTietMon: { tenMonAn: string; soLuong: number; gia: number; img: string | null }[];
}

/**
 * Batch-load store, customer, and dish summaries for a list of order IDs.
 */
export async function fetchOrderDisplaySummaries(orderIds: number[]): Promise<Map<number, OrderDisplaySummary>> {
  const result = new Map<number, OrderDisplaySummary>();
  const uniqueIds = Array.from(new Set(orderIds.filter((id) => Number(id) > 0)));
  if (uniqueIds.length === 0) return result;

  const donHangRepo = AppDataSource.getRepository(DonHangModel);
  const chiTietRepo = AppDataSource.getRepository(ChiTietDonHangModel);
  const monAnRepo = AppDataSource.getRepository(MonAnModel);
  const khachHangRepo = AppDataSource.getRepository(KhachHangModel);
  const storeRepo = AppDataSource.getRepository(CuaHangModel);

  const orders = await donHangRepo.find({ where: { maDonHang: In(uniqueIds) } });
  if (orders.length === 0) return result;

  const khIds = Array.from(new Set(orders.map((o) => o.maKhachHang).filter((id): id is number => Boolean(id))));
  const storeIds = Array.from(new Set(orders.map((o) => o.maQuan).filter((id): id is number => Boolean(id))));

  const [customers, stores, orderItems] = await Promise.all([
    khIds.length > 0 ? khachHangRepo.find({ where: { maKhachHang: In(khIds) } }) : Promise.resolve([]),
    storeIds.length > 0 ? storeRepo.find({ where: { maQuan: In(storeIds) } }) : Promise.resolve([]),
    chiTietRepo.find({ where: { maDonHang: In(uniqueIds) } }),
  ]);

  const foodIds = Array.from(new Set(orderItems.map((i) => i.maMonAn).filter((id): id is number => Boolean(id))));
  const foods = foodIds.length > 0 ? await monAnRepo.find({ where: { maMonAn: In(foodIds) } }) : [];

  const khMap = new Map(customers.map((k) => [k.maKhachHang, k]));
  const storeMap = new Map(stores.map((s) => [s.maQuan, s]));
  const foodMap = new Map(foods.map((f) => [f.maMonAn, f]));
  const itemsByOrder = new Map<number, ChiTietDonHangModel[]>();
  for (const item of orderItems) {
    const arr = itemsByOrder.get(item.maDonHang) || [];
    arr.push(item);
    itemsByOrder.set(item.maDonHang, arr);
  }

  for (const ord of orders) {
    const kh = ord.maKhachHang ? khMap.get(ord.maKhachHang) : undefined;
    const store = ord.maQuan ? storeMap.get(ord.maQuan) : undefined;
    const items = itemsByOrder.get(ord.maDonHang) || [];
    const chiTietMon = items.map((it) => {
      const food = it.maMonAn ? foodMap.get(it.maMonAn) : undefined;
      return {
        tenMonAn: it.tenMonAn || food?.tenMonAn || 'Món ăn',
        soLuong: Number(it.soLuong || 1),
        gia: Number(it.gia || 0),
        img: food?.img || null,
      };
    });
    const firstItem = chiTietMon[0];
    const totalQty = chiTietMon.reduce((sum, it) => sum + it.soLuong, 0);

    result.set(ord.maDonHang, {
      maDonHang: ord.maDonHang,
      tenKhachHang: kh?.hoTen || 'Khách hàng',
      sdtKhachHang: kh?.sdt || '',
      tenQuan: store?.tenQuan || 'Cửa hàng',
      diaChiQuan: store?.diaChi || '',
      phuongThucThanhToan: ord.phuongThucThanhToan || 'PAYOS',
      trangThaiDonHang: ord.trangThai || '',
      tongTienDon: Number(ord.tongTien || 0),
      thoiGianDat: ord.thoiGianDat || null,
      thoiGianHenNhan: ord.thoiGianHenNhan || null,
      ghiChu: ord.ghiChu || null,
      anhMonDaiDien: chiTietMon.find((m) => m.img)?.img || null,
      tenMonDaiDien: firstItem ? firstItem.tenMonAn : 'Đơn hàng FoodRoute',
      tongSoMon: totalQty || chiTietMon.length,
      chiTietMon,
    });
  }

  return result;
}

export class RefundService {
  private static instance: RefundService;

  static getInstance(): RefundService {
    if (!RefundService.instance) {
      RefundService.instance = new RefundService();
    }
    return RefundService.instance;
  }

  /**
   * Hủy đơn và xử lý hoàn tiền thống nhất cho cả Khách hàng và Cửa hàng
   */
  async cancelAndProcessRefund(params: CancelAndRefundParams) {
    const { maDonHang, requesterRole, requesterSub, maQuan, reason, bankInfo } = params;

    const donHangRepo = AppDataSource.getRepository(DonHangModel);
    const khachHangRepo = AppDataSource.getRepository(KhachHangModel);
    const storeRepo = AppDataSource.getRepository(CuaHangModel);

    // 1. Kiểm tra đơn hàng tồn tại
    const order = await donHangRepo.findOne({ where: { maDonHang } });
    if (!order) {
      throw new Error('Không tìm thấy đơn hàng');
    }

    // 2. Xác thực quyền sở hữu (BOLA Prevention)
    if (requesterRole === 'admin') {
      // Admin has full access
    } else if (requesterRole === 'restaurant') {
      if (maQuan) {
        if (order.maQuan !== maQuan) {
          throw new Error('Bạn không có quyền thao tác trên đơn hàng của quán khác');
        }
      } else if (requesterSub) {
        const store = await storeRepo.findOne({ where: { maTaiKhoan: requesterSub } });
        if (!store || store.maQuan !== order.maQuan) {
          throw new Error('Bạn không có quyền thao tác trên đơn hàng của quán khác');
        }
      } else {
        throw new Error('Không xác định được danh tính nhà hàng');
      }
    } else {
      // Customer role
      if (!requesterSub) throw new Error('Không xác định được danh tính khách hàng');
      const khachHang = await khachHangRepo.findOne({ where: { maTaiKhoan: requesterSub } });
      if (!khachHang || order.maKhachHang !== khachHang.maKhachHang) {
        throw new Error('Bạn không có quyền hủy đơn hàng của người khác');
      }
    }

    const currentStatus = normalizeOrderStatus(order.trangThai);
    if (currentStatus === 'DA_HUY') {
      throw new Error('Đơn hàng này đã bị hủy trước đó');
    }

    // 3. Kiểm tra điều kiện hủy theo vai trò
    if (requesterRole === 'user') {
      // Khách hàng chỉ được hủy khi đơn chưa làm món: CHO_THANH_TOAN, CHO_XAC_NHAN hoặc DA_XAC_NHAN (chưa sang DANG_CHUAN_BI)
      if (currentStatus !== 'CHO_THANH_TOAN' && currentStatus !== 'CHO_XAC_NHAN' && currentStatus !== 'DA_XAC_NHAN') {
        throw new Error('Đơn hàng đang được chế biến hoặc đã hoàn thành, khách hàng không thể hủy');
      }
    } else if (requesterRole === 'restaurant') {
      // Quán không thể hủy đơn đã hoàn tất
      if (currentStatus === 'HOAN_TAT') {
        throw new Error('Đơn hàng đã hoàn tất, không thể hủy');
      }
    }

    const cancellationReason = reason?.trim() || (requesterRole === 'user' ? 'Khách hàng yêu cầu hủy đơn' : 'Cửa hàng hủy đơn');

    // 4. Thực thi Transaction đảm bảo tính toàn vẹn (ACID) và chống hoàn tiền trùng
    const result = await AppDataSource.transaction(async (manager) => {
      // Khóa bản ghi đơn hàng để tránh race condition
      const lockedOrder = await manager.findOne(DonHangModel, {
        where: { maDonHang },
        lock: { mode: 'pessimistic_write' },
      });

      if (!lockedOrder) throw new Error('Không tìm thấy đơn hàng khi khóa giao dịch');
      const latestStatus = normalizeOrderStatus(lockedOrder.trangThai);
      if (latestStatus === 'DA_HUY') {
        throw new Error('Đơn hàng đã bị hủy bởi một thao tác khác');
      }

      // Kiểm tra thanh toán thực tế trong CSDL
      let payment = await manager.findOne(ThanhToanModel, { where: { maDonHang } });
      let isPaid = payment && payment.trangThai === 'THANH_TOAN_THANH_CONG';

      // Nếu trong DB chưa đánh dấu thanh toán thành công, kiểm tra trực tiếp PayOS trước khi hủy!
      if (!isPaid && ['PAYOS', 'VIETQR', 'CHUYEN_KHOAN'].includes(String(lockedOrder.phuongThucThanhToan || '').toUpperCase())) {
        try {
          const payosInfo = await PayOSService.getPaymentLinkInformation(maDonHang);
          if (payosInfo && (payosInfo.status === 'PAID' || (payosInfo.amountPaid > 0 && payosInfo.amountPaid >= Number(lockedOrder.tongTien)))) {
            const finalAmount = Number(payosInfo.amountPaid || lockedOrder.tongTien);
            if (!payment) {
              payment = manager.create(ThanhToanModel, {
                maDonHang,
                soTien: finalAmount,
                trangThai: 'THANH_TOAN_THANH_CONG',
                loaiThanhToan: lockedOrder.phuongThucThanhToan || 'PAYOS',
                ngayThanhToan: new Date(),
                noiDung: `PayOS xác nhận thanh toán thành công cho đơn #${maDonHang}`,
              });
            } else {
              payment.trangThai = 'THANH_TOAN_THANH_CONG';
              payment.soTien = finalAmount;
              payment.ngayThanhToan = new Date();
              payment.noiDung = `PayOS xác nhận thanh toán thành công cho đơn #${maDonHang}`;
            }
            await manager.save(payment);
            isPaid = true;

            // Nếu lý do bấm hủy là vì đang ở modal VietQR chờ lâu:
            // Bảo vệ quyền lợi: KHÔNG hủy đơn, tự động chuyển đơn sang CHO_XAC_NHAN để quán chế biến!
            if (requesterRole === 'user' && cancellationReason.includes('Khách hủy thanh toán VietQR')) {
              lockedOrder.trangThai = 'CHO_XAC_NHAN';
              lockedOrder.lyDoHuy = null as any;
              await manager.save(lockedOrder);

              RealtimeService.getInstance().emitPaymentConfirmed(lockedOrder.maQuan, maDonHang, payment.soTien, lockedOrder.maKhachHang);
              RealtimeService.getInstance().emitOrderStatusChanged(lockedOrder.maQuan, maDonHang, 'CHO_XAC_NHAN', lockedOrder.maKhachHang);

              throw new Error(`Đơn hàng #${maDonHang} đã được chuyển khoản thành công (${finalAmount.toLocaleString('vi-VN')}đ)! Hệ thống đã xác nhận thanh toán và gửi đơn cho nhà hàng tiếp nhận.`);
            }
          }
        } catch (payosCheckErr: any) {
          if (payosCheckErr.message && payosCheckErr.message.includes('đã được chuyển khoản thành công')) {
            throw payosCheckErr;
          }
        }
      }

      let refundRecord: HoanTienModel | null = null;

      // 5. Nếu đơn ĐÃ THANH TOÁN -> Khởi tạo yêu cầu hoàn tiền
      if (isPaid) {
        // Kiểm tra chống hoàn trùng: Đã có yêu cầu hoàn tiền chưa?
        const existingRefund = await manager.findOne(HoanTienModel, {
          where: { maDonHang, trangThaiHoanTien: Not(RefundStatus.FAILED) },
        });

        if (existingRefund) {
          throw new Error(`Đơn hàng #${maDonHang} đã có yêu cầu hoàn tiền đang được xử lý (Mã: #${existingRefund.maHoanTien})`);
        }

        // Lấy số tiền hoàn CHÍNH XÁC từ Database, không lấy từ client!
        const refundAmount = Number(payment!.soTien);
        if (isNaN(refundAmount) || refundAmount <= 0) {
          throw new Error('Số tiền thanh toán không hợp lệ để hoàn tiền');
        }

        // Tạo bản ghi Hoàn tiền với trạng thái CHỜ XỬ LÝ / CẦN ĐỐI SOÁT
        refundRecord = manager.create(HoanTienModel, {
          maDonHang,
          maThanhToan: payment!.maThanhToan,
          soTienHoan: refundAmount,
          lyDoHoan: cancellationReason,
          nguoiYeuCau: requesterRole === 'user' ? 'KHACH_HANG' : (requesterRole === 'restaurant' ? 'CUA_HANG' : 'ADMIN'),
          trangThaiHoanTien: RefundStatus.REVIEW_REQUIRED, // Chờ đối soát và chi trả qua ngân hàng
          phuongThucHoan: 'PAYOS_PAYOUT',
          nganHangNhan: bankInfo?.bankName || null,
          soTaiKhoanNhan: bankInfo?.accountNumber || null,
          tenChuTaiKhoanNhan: bankInfo?.accountName || null,
          ghiChu: `Tạo yêu cầu hoàn tiền tự động khi đơn #${maDonHang} bị hủy`,
        });

        await manager.save(refundRecord);

        // Đổi trạng thái thanh toán thành CHO_HOAN_TIEN
        payment!.trangThai = 'CHO_HOAN_TIEN';
        await manager.save(payment!);
      }

      // 6. Cập nhật trạng thái đơn hàng thành DA_HUY
      lockedOrder.trangThai = 'DA_HUY';
      lockedOrder.lyDoHuy = cancellationReason;
      await manager.save(lockedOrder);

      return { order: lockedOrder, payment, refund: refundRecord, isPaid };
    });

    // 7. Hoàn trả số lượng tồn kho món ăn và mã giảm giá đã dùng
    try {
      await new OrderService().rollbackInventoryAndVoucher(maDonHang);
    } catch (rbErr) {
      console.error('[RefundService] Error rolling back inventory/voucher:', rbErr);
    }

    // 8. Phát thông báo Realtime & Push Notification
    try {
      // Bắn socket cho các bên liên quan
      RealtimeService.getInstance().emitOrderStatusChanged(
        result.order.maQuan,
        maDonHang,
        'DA_HUY',
        result.order.maKhachHang
      );

      const store = await storeRepo.findOne({ where: { maQuan: result.order.maQuan } });
      const tenQuan = store?.tenQuan || 'Cửa hàng';
      const amountStr = `${Number(result.order.tongTien).toLocaleString('vi-VN')}đ`;

      if (requesterRole === 'user') {
        // Khách hủy -> Thông báo quán
        await NotificationService.getInstance().sendNotification({
          recipientId: result.order.maQuan,
          recipientRole: 'restaurant',
          type: 'order:cancelled',
          title: 'Khách hàng hủy đơn',
          body: `Khách hàng đã hủy đơn #${maDonHang}. Yêu cầu hoàn tiền ${amountStr} đã được tiếp nhận. Lý do: ${cancellationReason}`,
          data: { orderId: maDonHang, maQuan: result.order.maQuan, status: 'DA_HUY' },
        });
      } else if (result.order.maKhachHang) {
        // Quán hủy -> Thông báo khách (tra maTaiKhoan thay vì maKhachHang)
        const kh = await AppDataSource.getRepository(KhachHangModel).findOne({
          where: { maKhachHang: result.order.maKhachHang },
        });
        if (kh?.maTaiKhoan) {
          await NotificationService.getInstance().sendNotification({
            recipientId: kh.maTaiKhoan,
            recipientRole: 'user',
            type: 'order:cancelled',
            title: 'Đơn hàng đã bị hủy',
            body: `${tenQuan} đã hủy đơn #${maDonHang}.${result.isPaid ? ` Hệ thống đang xử lý hoàn trả ${amountStr} về tài khoản của bạn.` : ''} Lý do: ${cancellationReason}`,
            data: { orderId: maDonHang, maQuan: result.order.maQuan, status: 'DA_HUY' },
          });
        }
      }

      // Thông báo Admin để đối soát hoàn tiền
      if (result.refund) {
        await NotificationService.getInstance().sendNotification({
          recipientId: 0,
          recipientRole: 'admin',
          type: 'refund:created',
          title: 'Yêu cầu hoàn tiền mới',
          body: `Đơn #${maDonHang} vừa bị hủy. Yêu cầu hoàn tiền ${amountStr} cần đối soát xử lý.`,
          data: { orderId: maDonHang, maHoanTien: result.refund.maHoanTien },
        });
      }
    } catch (notifErr) {
      console.error('[RefundService] Error sending notifications:', notifErr);
    }

    return {
      order: result.order,
      refund: result.refund,
      message: result.isPaid
        ? `Hủy đơn thành công. Đã tạo yêu cầu hoàn trả ${Number(result.refund?.soTienHoan).toLocaleString('vi-VN')}đ cho khách hàng.`
        : 'Hủy đơn hàng thành công (Đơn chưa thanh toán nên không phát sinh hoàn tiền).',
    };
  }

  /**
   * Admin hoặc Quán cập nhật trạng thái hoàn tiền (Xác nhận đã chuyển khoản thành công)
   */
  async updateRefundStatus(params: {
    maHoanTien: number;
    newStatus: string;
    maGiaoDich?: string;
    maGiaoDichNganHang?: string;
    anhBienLai?: string;
    ghiChu?: string;
    adminSub?: number;
  }) {
    const { maHoanTien, newStatus, maGiaoDich, maGiaoDichNganHang, anhBienLai, ghiChu } = params;
    const hoanTienRepo = AppDataSource.getRepository(HoanTienModel);
    const thanhToanRepo = AppDataSource.getRepository(ThanhToanModel);
    const donHangRepo = AppDataSource.getRepository(DonHangModel);
    const khachHangRepo = AppDataSource.getRepository(KhachHangModel);

    const refund = await hoanTienRepo.findOne({ where: { maHoanTien } });
    if (!refund) {
      throw new Error('Không tìm thấy yêu cầu hoàn tiền');
    }

    refund.trangThaiHoanTien = newStatus;
    if (maGiaoDich) refund.maGiaoDichPayOS = maGiaoDich;
    if (maGiaoDichNganHang) refund.maGiaoDichNganHang = maGiaoDichNganHang;
    if (anhBienLai) refund.anhBienLai = anhBienLai;
    if (ghiChu) refund.ghiChu = ghiChu;

    if (newStatus === RefundStatus.REFUNDED) {
      refund.thoiGianHoan = new Date();
      // Đồng bộ sang bảng thanh toán
      if (refund.maDonHang) {
        const payment = await thanhToanRepo.findOne({ where: { maDonHang: refund.maDonHang } });
        if (payment) {
          payment.trangThai = 'DA_HOAN_TIEN';
          await thanhToanRepo.save(payment);
        }
      }
    }

    await hoanTienRepo.save(refund);

    // Lấy thông tin đơn hàng để realtime & thông báo
    const order = await donHangRepo.findOne({ where: { maDonHang: refund.maDonHang } });
    const maQuan = order?.maQuan || 0;
    const maKhachHang = order?.maKhachHang;

    // Bắn sự kiện realtime
    RealtimeService.getInstance().emitRefundStatusChanged(maQuan, refund, maKhachHang);

    // Notify customer when store uploaded receipt and waiting for customer confirmation
    if (newStatus === RefundStatus.WAITING_CUSTOMER && order && maKhachHang) {
      try {
        const kh = await khachHangRepo.findOne({ where: { maKhachHang } });
        const targetUserId = kh?.maTaiKhoan || maKhachHang;
        const amountStr = `${Number(refund.soTienHoan).toLocaleString('vi-VN')}đ`;

        await NotificationService.getInstance().sendNotification({
          recipientId: targetUserId,
          recipientRole: 'user',
          type: 'refund',
          title: 'Quán đã gửi biên lai hoàn tiền',
          body: `Quán đã chuyển khoản hoàn ${amountStr} cho đơn hàng #${refund.maDonHang}. Vui lòng kiểm tra tài khoản và xác nhận.`,
          titleEn: 'Refund receipt sent',
          bodyEn: `Store has refunded ${amountStr} for order #${refund.maDonHang}. Please check your account and confirm.`,
          data: {
            orderId: String(refund.maDonHang),
            maHoanTien: String(refund.maHoanTien),
            soTienHoan: String(refund.soTienHoan),
            anhBienLai: refund.anhBienLai || '',
            action: 'CONFIRM_REFUND',
          },
          idempotencyKey: `refund_receipt:${refund.maHoanTien}_${Date.now()}`,
        });
      } catch (err) {
        console.error('[RefundService] Failed to send receipt notification:', err);
      }
    }

    // Notify customer about successful refund
    if (newStatus === RefundStatus.REFUNDED && order && maKhachHang) {
      try {
        const kh = await khachHangRepo.findOne({ where: { maKhachHang } });
        const targetUserId = kh?.maTaiKhoan || maKhachHang;
        const amountStr = `${Number(refund.soTienHoan).toLocaleString('vi-VN')}đ`;
        const methodStr = refund.phuongThucHoan || 'Tài khoản gốc';

        await NotificationService.getInstance().sendNotification({
          recipientId: targetUserId,
          recipientRole: 'user',
          type: 'refund',
          title: 'Hoàn tiền thành công',
          body: `Số tiền ${amountStr} cho đơn hàng #${refund.maDonHang} đã được hoàn tất qua ${methodStr}.`,
          titleEn: 'Refund successful',
          bodyEn: `A refund of ${amountStr} for order #${refund.maDonHang} has been successfully processed via ${methodStr}.`,
          data: {
            orderId: String(refund.maDonHang),
            maHoanTien: String(refund.maHoanTien),
            soTienHoan: String(refund.soTienHoan),
            phuongThucHoan: methodStr,
          },
          idempotencyKey: `refund_success:${refund.maHoanTien}`,
        });
      } catch (refundNotifErr) {
        console.error('[RefundService] Failed to send refund notification:', refundNotifErr);
      }
    }

    // Tự động gửi email xác nhận hoàn tiền khi quán gửi biên lai (WAITING_CUSTOMER) hoặc hoàn tất (REFUNDED)
    if (
      (newStatus === RefundStatus.WAITING_CUSTOMER || newStatus === RefundStatus.REFUNDED) &&
      order &&
      maKhachHang
    ) {
      MemberPointsService.getInstance()
        .sendRefundCompletedEmail({
          maDonHang: refund.maDonHang,
          maKhachHang,
          maQuan,
          soTienHoan: Number(refund.soTienHoan || 0),
          phuongThucHoan: refund.phuongThucHoan || 'Chuyển khoản ngân hàng',
          diemDaHoan: Number(order.diemSuDung || 0),
        })
        .catch((e: any) => console.error('[RefundService] sendRefundCompletedEmail error:', e?.message));
    }

    return refund;
  }

  /**
   * Khách hàng xác nhận đã nhận tiền hoặc gửi khiếu nại tranh chấp
   */
  async customerConfirmRefund(params: {
    maHoanTien: number;
    userSub: number;
    confirmed: boolean;
    lyDoKhieuNai?: string;
  }) {
    const { maHoanTien, userSub, confirmed, lyDoKhieuNai } = params;
    const hoanTienRepo = AppDataSource.getRepository(HoanTienModel);
    const donHangRepo = AppDataSource.getRepository(DonHangModel);
    const khachHangRepo = AppDataSource.getRepository(KhachHangModel);
    const thanhToanRepo = AppDataSource.getRepository(ThanhToanModel);
    const cuaHangRepo = AppDataSource.getRepository(CuaHangModel);

    const refund = await hoanTienRepo.findOne({ where: { maHoanTien } });
    if (!refund) {
      const err: any = new Error('Không tìm thấy yêu cầu hoàn tiền');
      err.status = 404;
      throw err;
    }

    const order = await donHangRepo.findOne({ where: { maDonHang: refund.maDonHang } });
    if (!order) {
      const err: any = new Error('Không tìm thấy đơn hàng tương ứng');
      err.status = 404;
      throw err;
    }

    // Kiểm tra quyền sở hữu BOLA/IDOR
    const khachHang = await khachHangRepo.findOne({ where: { maTaiKhoan: userSub } });
    if (!khachHang || order.maKhachHang !== khachHang.maKhachHang) {
      const err: any = new Error('Không tìm thấy yêu cầu hoàn tiền');
      err.status = 404;
      throw err;
    }

    if (refund.trangThaiHoanTien === RefundStatus.REFUNDED) {
      throw new Error('Yêu cầu hoàn tiền này đã hoàn tất trước đó.');
    }

    if (confirmed) {
      refund.trangThaiHoanTien = RefundStatus.REFUNDED;
      refund.thoiGianKhachXacNhan = new Date();
      refund.thoiGianHoan = new Date();

      // Đồng bộ sang bảng thanh toán
      const payment = await thanhToanRepo.findOne({ where: { maDonHang: refund.maDonHang } });
      if (payment) {
        payment.trangThai = 'DA_HOAN_TIEN';
        await thanhToanRepo.save(payment);
      }
    } else {
      refund.trangThaiHoanTien = RefundStatus.DISPUTED;
      refund.lyDoKhieuNai = lyDoKhieuNai || 'Khách hàng báo chưa nhận được tiền';
      refund.thoiGianKhieuNai = new Date();
    }

    await hoanTienRepo.save(refund);

    // Bắn realtime cho Cửa hàng, Admin và Khách hàng
    RealtimeService.getInstance().emitRefundStatusChanged(order.maQuan, refund, order.maKhachHang);

    // Gửi thông báo cho Quán
    try {
      const store = await cuaHangRepo.findOne({ where: { maQuan: order.maQuan } });
      if (store && store.maTaiKhoan) {
        const amountStr = `${Number(refund.soTienHoan).toLocaleString('vi-VN')}đ`;
        if (confirmed) {
          await NotificationService.getInstance().sendNotification({
            recipientId: store.maTaiKhoan,
            recipientRole: 'restaurant',
            type: 'refund',
            title: 'Khách hàng đã nhận được tiền hoàn',
            body: `Khách hàng đơn #${order.maDonHang} đã xác nhận nhận đủ ${amountStr}. Giao dịch hoàn tất!`,
            data: {
              orderId: String(order.maDonHang),
              maHoanTien: String(refund.maHoanTien),
              status: RefundStatus.REFUNDED,
            },
          });
        } else {
          await NotificationService.getInstance().sendNotification({
            recipientId: store.maTaiKhoan,
            recipientRole: 'restaurant',
            type: 'refund_dispute',
            title: 'Khiếu nại: Khách chưa nhận được tiền',
            body: `Khách hàng đơn #${order.maDonHang} báo chưa nhận được tiền (${amountStr}). Lý do: ${refund.lyDoKhieuNai}`,
            data: {
              orderId: String(order.maDonHang),
              maHoanTien: String(refund.maHoanTien),
              status: RefundStatus.DISPUTED,
              lyDoKhieuNai: refund.lyDoKhieuNai,
            },
          });
        }
      }
    } catch (notifErr) {
      console.error('[RefundService] Failed to notify store about customer refund confirmation:', notifErr);
    }

    return refund;
  }

  /**
   * Lấy danh sách hoàn tiền (dành cho Admin và Cửa hàng)
   */
  async getRefundsList(filter?: { maQuan?: number; trangThai?: string }) {
    const hoanTienRepo = AppDataSource.getRepository(HoanTienModel);
    const query = hoanTienRepo.createQueryBuilder('h')
      .leftJoinAndSelect('donhang', 'd', 'h.madonhang = d.madonhang')
      .orderBy('h.thoigianyeucau', 'DESC');

    if (filter?.maQuan) {
      query.andWhere('d.maquan = :maQuan', { maQuan: filter.maQuan });
    }
    if (filter?.trangThai) {
      query.andWhere('h.trangthaihoantien = :trangThai', { trangThai: filter.trangThai });
    }

    const rows = await query.getRawMany();
    const orderIds = rows.map((r: any) => Number(r.h_madonhang || r.maDonHang || 0));
    const summaryMap = await fetchOrderDisplaySummaries(orderIds);

    return rows.map((r: any) => {
      const oId = Number(r.h_madonhang || r.maDonHang || 0);
      const summary = summaryMap.get(oId);
      return {
        ...r,
        tenKhachHang: summary?.tenKhachHang || 'Khách hàng',
        sdtKhachHang: summary?.sdtKhachHang || '',
        tenQuan: summary?.tenQuan || 'Cửa hàng',
        diaChiQuan: summary?.diaChiQuan || '',
        anhMonDaiDien: summary?.anhMonDaiDien || null,
        tenMonDaiDien: summary?.tenMonDaiDien || 'Đơn hàng FoodRoute',
        tongSoMon: summary?.tongSoMon || 0,
        chiTietMon: summary?.chiTietMon || [],
        phuongThucThanhToan: summary?.phuongThucThanhToan || 'PAYOS',
      };
    });
  }

  /**
   * Lấy thông tin hoàn tiền theo mã đơn hàng
   */
  async getRefundByOrderId(maDonHang: number) {
    const hoanTienRepo = AppDataSource.getRepository(HoanTienModel);
    return await hoanTienRepo.findOne({ where: { maDonHang } });
  }
}

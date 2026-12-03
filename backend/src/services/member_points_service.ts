import { EntityManager, In } from 'typeorm';
import { AppDataSource } from '../config/database';
import { KhachHangDiemModel, MemberTier } from '../models/khach_hang_diem_model';
import { EmailLogModel } from '../models/email_log_model';
import { EmailTemplateModel } from '../models/email_template_model';
import { DonHangModel } from '../models/don_hang_model';
import { ChiTietDonHangModel } from '../models/chi_tiet_don_hang_model';
import { KhachHangModel } from '../models/khach_hang_model';
import { CuaHangModel } from '../models/cua_hang_model';
import { MonAnModel } from '../models/mon_an_model';
import { EmailService } from './email_service';
import { NotificationService } from './notification_service';
import { FormatUtils } from '../utils/format_utils';

export const POINTS_TO_VND_RATE = 10; // 1 điểm = 10đ (100 điểm = 1.000đ)
export const MAX_POINTS_DISCOUNT_RATIO = 0.5; // Giảm tối đa 50% giá trị đơn hàng

// ── Tier thresholds (tổng điểm tích lũy) ──────────────────────────────────
export const TIER_THRESHOLDS: Record<MemberTier, number> = {
  DONG: 0,
  BAC: 500,
  VANG: 2000,
  KIM_CUONG: 5000,
};

export const TIER_LABELS: Record<MemberTier, { vi: string; en: string; emoji: string }> = {
  DONG: { vi: 'Đồng', en: 'Bronze', emoji: '🥉' },
  BAC: { vi: 'Bạc', en: 'Silver', emoji: '🥈' },
  VANG: { vi: 'Vàng', en: 'Gold', emoji: '🥇' },
  KIM_CUONG: { vi: 'Kim Cương', en: 'Diamond', emoji: '💎' },
};

/** Convert order total (VND) to points: 1,000đ = 1 point, rounded down */
export function tongTienToPoints(tongTien: number): number {
  return Math.floor((tongTien || 0) / 1000);
}

/** Compute tier from accumulated points */
export function computeTier(tongDiem: number): MemberTier {
  if (tongDiem >= TIER_THRESHOLDS.KIM_CUONG) return 'KIM_CUONG';
  if (tongDiem >= TIER_THRESHOLDS.VANG) return 'VANG';
  if (tongDiem >= TIER_THRESHOLDS.BAC) return 'BAC';
  return 'DONG';
}

/** Points needed to reach the next tier */
export function pointsToNextTier(tongDiem: number): { nextTier: MemberTier | null; needed: number } {
  if (tongDiem >= TIER_THRESHOLDS.KIM_CUONG) return { nextTier: null, needed: 0 };
  if (tongDiem >= TIER_THRESHOLDS.VANG) return { nextTier: 'KIM_CUONG', needed: TIER_THRESHOLDS.KIM_CUONG - tongDiem };
  if (tongDiem >= TIER_THRESHOLDS.BAC) return { nextTier: 'VANG', needed: TIER_THRESHOLDS.VANG - tongDiem };
  return { nextTier: 'BAC', needed: TIER_THRESHOLDS.BAC - tongDiem };
}

const DEFAULT_TEMPLATE: Omit<EmailTemplateModel, 'id' | 'ngayCapNhat'> = {
  loai: 'THANK_YOU_ORDER',
  tieuDe: '[FoodRoute] Cảm ơn bạn đã đặt {{tenSanPham}}! 🎉',
  batSend: true,
  noiDung: `<div style="font-family:'Segoe UI',Tahoma,sans-serif;max-width:580px;margin:0 auto;background:#fff;border-radius:16px;overflow:hidden;border:1px solid #e2e8f0;">
  <div style="background:linear-gradient(135deg,#FF4200 0%,#FF5714 50%,#FF6D22 100%);padding:26px 24px;color:#fff;">
    <table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-collapse:collapse;">
      <tr>
        <td align="left" valign="middle">
          <div style="font-size:28px;font-weight:900;letter-spacing:-0.5px;line-height:1.1;margin:0;color:#fff;">FoodRoute<span style="color:#FFD54F;">.</span></div>
          <div class="fr-slogan" style="margin-top:6px;font-size:13px;font-weight:500;opacity:0.95;line-height:1.4;color:#fff;">Món ngon dọc đường đi, Đặt món trước, ghé là có.</div>
        </td>
        <td align="right" valign="middle" width="120" style="width:120px;">
          <div style="display:inline-block;background:rgba(255,255,255,0.18);border-radius:50%;padding:6px;">
            <img src="https://res.cloudinary.com/qla1kfvo/image/upload/w_220,f_png,q_auto/v1794970961/foodroute/branding/commuter_scooter_email.png" alt="FoodRoute" width="96" height="100" style="display:block;width:96px;max-width:96px;height:auto;border:0;outline:none;text-decoration:none;" />
          </div>
        </td>
      </tr>
    </table>
  </div>
  <div style="padding:28px 24px;">
    <h2 style="margin:0 0 10px;font-size:20px;color:#0f172a;">Cảm ơn bạn đã ghé {{tenQuan}}! 🙏</h2>
    <p style="font-size:14px;color:#475569;margin:0 0 16px;">Xin chào <strong>{{tenKhachHang}}</strong>, đơn <strong>{{tenSanPham}}</strong> của bạn đã được giao thành công.</p>
    <div style="background:#fff7ed;border:1px solid #fed7aa;border-radius:12px;padding:16px;margin-bottom:20px;">
      <div style="font-size:13px;color:#9a3412;font-weight:700;margin-bottom:8px;">💳 Điểm thành viên</div>
      <div style="font-size:14px;color:#475569;">Đơn hàng này bạn được cộng thêm <strong style="color:#ea580c;">+{{diemCong}} điểm</strong></div>
      <div style="font-size:14px;color:#475569;margin-top:4px;">Tổng điểm tích lũy: <strong style="color:#ea580c;">{{tongDiem}} điểm</strong> — Hạng <strong>{{hangThanhVien}}</strong></div>
    </div>
    <div style="background:#f8fafc;border-radius:10px;padding:14px;margin-bottom:20px;">
      <div style="font-size:13px;color:#334155;font-weight:700;margin-bottom:6px;">🧾 Tổng thanh toán</div>
      <div style="font-size:22px;font-weight:900;color:#FC6011;">{{tongTien}}</div>
    </div>
    <p style="font-size:13px;color:#64748b;">Hẹn gặp lại bạn trên hành trình tiếp theo! 🛵</p>
  </div>
  <div style="background:#f1f5f9;padding:14px 24px;text-align:center;font-size:12px;color:#94a3b8;">
    Đây là email tự động từ FoodRoute. Vui lòng không trả lời thư này.<br>
    Cần trợ giúp? Liên hệ hotline: <strong>1900 6868</strong>
  </div>
</div>`,
};

export class MemberPointsService {
  private static instance: MemberPointsService;

  private diemRepo = AppDataSource.getRepository(KhachHangDiemModel);
  private emailLogRepo = AppDataSource.getRepository(EmailLogModel);
  private emailTemplateRepo = AppDataSource.getRepository(EmailTemplateModel);
  private donHangRepo = AppDataSource.getRepository(DonHangModel);
  private chiTietRepo = AppDataSource.getRepository(ChiTietDonHangModel);
  private khachHangRepo = AppDataSource.getRepository(KhachHangModel);
  private storeRepo = AppDataSource.getRepository(CuaHangModel);
  private monAnRepo = AppDataSource.getRepository(MonAnModel);

  static getInstance(): MemberPointsService {
    if (!MemberPointsService.instance) {
      MemberPointsService.instance = new MemberPointsService();
    }
    return MemberPointsService.instance;
  }

  // ── Template helpers ──────────────────────────────────────────────────────

  async getOrCreateTemplate(): Promise<EmailTemplateModel> {
    let tmpl = await this.emailTemplateRepo.findOne({ where: { loai: 'THANK_YOU_ORDER' } });
    if (!tmpl) {
      tmpl = this.emailTemplateRepo.create(DEFAULT_TEMPLATE);
      await this.emailTemplateRepo.save(tmpl);
    }
    return tmpl;
  }

  async updateTemplate(data: { tieuDe?: string; noiDung?: string; batSend?: boolean }): Promise<EmailTemplateModel> {
    const tmpl = await this.getOrCreateTemplate();
    if (data.tieuDe !== undefined) tmpl.tieuDe = data.tieuDe;
    if (data.noiDung !== undefined) tmpl.noiDung = data.noiDung;
    if (data.batSend !== undefined) tmpl.batSend = data.batSend;
    return this.emailTemplateRepo.save(tmpl);
  }

  async resetTemplate(): Promise<EmailTemplateModel> {
    const tmpl = await this.getOrCreateTemplate();
    tmpl.tieuDe = DEFAULT_TEMPLATE.tieuDe;
    tmpl.noiDung = DEFAULT_TEMPLATE.noiDung;
    tmpl.batSend = true;
    return this.emailTemplateRepo.save(tmpl);
  }

  renderTemplate(template: EmailTemplateModel, vars: Record<string, string>): { subject: string; html: string } {
    let subject = template.tieuDe;
    let html = template.noiDung;
    for (const [key, val] of Object.entries(vars)) {
      const re = new RegExp(`\\{\\{${key}\\}\\}`, 'g');
      subject = subject.replace(re, val);
      html = html.replace(re, val);
    }
    return { subject, html };
  }

  // ── Points helpers ────────────────────────────────────────────────────────

  async getOrCreateDiem(maKhachHang: number): Promise<KhachHangDiemModel> {
    let diem = await this.diemRepo.findOne({ where: { maKhachHang } });
    if (!diem) {
      diem = this.diemRepo.create({ maKhachHang, tongDiem: 0, diemKhaDung: 0, hangThanhVien: 'DONG' });
      await this.diemRepo.save(diem);
    }
    return diem;
  }

  async getDiemForUser(maKhachHang: number): Promise<{
    tongDiem: number;
    diemKhaDung: number;
    quyDoiVnd: number;
    hangThanhVien: MemberTier;
    hangLabel: { vi: string; en: string; emoji: string };
    nextTier: MemberTier | null;
    pointsNeeded: number;
    progressPct: number;
  }> {
    const diem = await this.getOrCreateDiem(maKhachHang);
    const { nextTier, needed } = pointsToNextTier(diem.tongDiem);
    const currentTierMin = TIER_THRESHOLDS[diem.hangThanhVien];
    const nextMin = nextTier ? TIER_THRESHOLDS[nextTier] : diem.tongDiem;
    const range = nextMin - currentTierMin;
    const progressPct = range > 0 ? Math.min(100, Math.round(((diem.tongDiem - currentTierMin) / range) * 100)) : 100;
    const diemKhaDung = Number(diem.diemKhaDung ?? 0);

    return {
      tongDiem: diem.tongDiem,
      diemKhaDung,
      quyDoiVnd: diemKhaDung * POINTS_TO_VND_RATE,
      hangThanhVien: diem.hangThanhVien,
      hangLabel: TIER_LABELS[diem.hangThanhVien],
      nextTier,
      pointsNeeded: needed,
      progressPct,
    };
  }

  /**
   * Trừ điểm khả dụng trong transaction khi khách chọn dùng điểm giảm giá đơn hàng.
   * Server tự kiểm tra số dư và giới hạn tối đa 50% giá trị đơn sau voucher.
   */
  async reservePointsForOrder(
    manager: EntityManager,
    maKhachHang: number,
    amountAfterVoucher: number
  ): Promise<{ diemSuDung: number; tienGiamTuDiem: number }> {
    if (amountAfterVoucher <= 0) return { diemSuDung: 0, tienGiamTuDiem: 0 };

    const rows = await manager.query<{ diemkhadung: number }[]>(
      `SELECT diemkhadung FROM khachhang_diem WHERE makhachhang = $1 FOR UPDATE`,
      [maKhachHang]
    );
    const available = Number(rows[0]?.diemkhadung ?? 0);
    if (available <= 0) return { diemSuDung: 0, tienGiamTuDiem: 0 };

    const maxDiscountVnd = Math.floor(amountAfterVoucher * MAX_POINTS_DISCOUNT_RATIO);
    const maxPointsAllowed = Math.floor(maxDiscountVnd / POINTS_TO_VND_RATE);
    const diemSuDung = Math.min(available, maxPointsAllowed);
    if (diemSuDung <= 0) return { diemSuDung: 0, tienGiamTuDiem: 0 };

    const updated = await manager.query(
      `UPDATE khachhang_diem
       SET diemkhadung = diemkhadung - $1, ngaycapnhat = NOW()
       WHERE makhachhang = $2 AND diemkhadung >= $1
       RETURNING diemkhadung`,
      [diemSuDung, maKhachHang]
    );
    if (!updated || updated.length === 0) {
      return { diemSuDung: 0, tienGiamTuDiem: 0 };
    }

    return {
      diemSuDung,
      tienGiamTuDiem: diemSuDung * POINTS_TO_VND_RATE,
    };
  }

  /** Hoàn lại điểm khả dụng khi đơn hàng có sử dụng điểm bị hủy (idempotent theo maDonHang) */
  async refundPointsForOrder(maKhachHang: number, diemSuDung: number, maDonHang?: number): Promise<void> {
    if (!maKhachHang || diemSuDung <= 0) return;

    if (maDonHang) {
      const alreadyRefunded = await this.emailLogRepo.findOne({
        where: { maDonHang, loaiMail: 'POINTS_REFUNDED' },
      });
      if (alreadyRefunded) return;
    }

    await AppDataSource.query(
      `UPDATE khachhang_diem
       SET diemkhadung = diemkhadung + $1, ngaycapnhat = NOW()
       WHERE makhachhang = $2`,
      [diemSuDung, maKhachHang]
    );

    if (maDonHang) {
      await this.emailLogRepo.save(
        this.emailLogRepo.create({
          maDonHang,
          maKhachHang,
          email: 'POINTS',
          loaiMail: 'POINTS_REFUNDED',
          trangThai: 'SUCCESS',
        })
      );
    }
  }

  // ── Core: Award points & send thank-you email on order completion ─────────

  /**
   * Called when an order transitions to HOAN_TAT.
   * - Awards points (idempotent: skip if already processed for this order).
   * - Sends thank-you email (idempotent: skip if already sent for this order).
   * Both run fire-and-forget; errors are logged but do NOT affect the order flow.
   */
  async processOrderCompletion(params: {
    maDonHang: number;
    maKhachHang: number;
    tongTien?: number;
    maQuan?: number;
  }): Promise<void> {
    try {
      const { maDonHang, maKhachHang, maQuan } = params;

      // Resolve order total if not passed
      let tongTien = params.tongTien ?? 0;
      if (!tongTien) {
        const dh = await this.donHangRepo.findOne({ where: { maDonHang } });
        tongTien = Number(dh?.tongTien ?? 0);
      }

      // Guard: check if points already awarded for this order
      const alreadyProcessed = await this.emailLogRepo.findOne({
        where: { maDonHang, loaiMail: 'POINTS_AWARDED' },
      });

      let diemCong = 0;
      let tongDiemMoi = 0;
      let hangMoi: MemberTier = 'DONG';
      let upgradedFrom: MemberTier | null = null;

      if (!alreadyProcessed) {
        diemCong = tongTienToPoints(tongTien);
        const diem = await this.getOrCreateDiem(maKhachHang);
        const hangCu = diem.hangThanhVien;
        diem.tongDiem += diemCong;
        diem.diemKhaDung = Number(diem.diemKhaDung ?? 0) + diemCong;
        diem.hangThanhVien = computeTier(diem.tongDiem);
        await this.diemRepo.save(diem);
        tongDiemMoi = diem.tongDiem;
        hangMoi = diem.hangThanhVien;
        if (hangMoi !== hangCu) {
          upgradedFrom = hangCu;
        }

        // Log the points award
        await this.emailLogRepo.save(
          this.emailLogRepo.create({
            maDonHang,
            maKhachHang,
            email: 'POINTS',
            loaiMail: 'POINTS_AWARDED',
            trangThai: 'SUCCESS',
          })
        );
      } else {
        const diem = await this.getOrCreateDiem(maKhachHang);
        tongDiemMoi = diem.tongDiem;
        hangMoi = diem.hangThanhVien;
      }

      // Gửi thông báo chúc mừng thăng hạng nếu vừa lên hạng mới
      if (upgradedFrom) {
        try {
          const khForNotif = await this.khachHangRepo.findOne({ where: { maKhachHang } });
          const recipientId = khForNotif?.maTaiKhoan || maKhachHang;
          const label = TIER_LABELS[hangMoi];
          await NotificationService.getInstance().sendNotification({
            recipientId,
            recipientRole: 'user',
            type: 'tier_upgraded',
            title: `${label.emoji} Chúc mừng thăng hạng ${label.vi}!`,
            body: `Bạn đã đạt ${tongDiemMoi.toLocaleString('vi-VN')} điểm tích lũy và chính thức lên hạng ${label.vi}.`,
            titleEn: `${label.emoji} Upgraded to ${label.en} Tier!`,
            bodyEn: `You have reached ${tongDiemMoi.toLocaleString('en-US')} total points and unlocked ${label.en} membership.`,
            data: { tier: hangMoi, tongDiem: String(tongDiemMoi) },
            idempotencyKey: `tier_up:${maKhachHang}:${hangMoi}`,
          });
        } catch (notifErr: any) {
          console.error('[MemberPoints] tier upgrade notification error:', notifErr?.message);
        }
      }

      // Guard: check if thank-you email already sent for this order
      const alreadyEmailed = await this.emailLogRepo.findOne({
        where: { maDonHang, loaiMail: 'THANK_YOU' },
      });
      if (alreadyEmailed) return;

      // Fetch template
      const tmpl = await this.getOrCreateTemplate();
      if (!tmpl.batSend) return;

      // Fetch customer email
      const kh = await this.khachHangRepo.findOne({ where: { maKhachHang } });
      const toEmail = kh?.email?.trim() ?? '';
      if (!toEmail) return;

      // Fetch store name
      const store = maQuan ? await this.storeRepo.findOne({ where: { maQuan } }) : null;
      const tenQuan = store?.tenQuan ?? 'FoodRoute';

      // Fetch ordered item names
      const itemRows = await AppDataSource.query<{ tenmonan: string; soluong: number }[]>(
        `SELECT tenmonan, soluong FROM chitietdonhang WHERE madonhang = $1 ORDER BY machitietdon ASC`,
        [maDonHang]
      ).catch(() => []);
      let tenSanPham = `#${maDonHang}`;
      if (itemRows.length > 0) {
        const formatted = itemRows.map((r) => `${r.tenmonan} (x${r.soluong ?? 1})`);
        tenSanPham =
          formatted.length <= 3
            ? formatted.join(', ')
            : `${formatted.slice(0, 2).join(', ')} và ${formatted.length - 2} món khác`;
      }

      const hangLabel = TIER_LABELS[hangMoi];
      const { subject, html } = this.renderTemplate(tmpl, {
        tenKhachHang: kh?.hoTen ?? 'bạn',
        maDonHang: String(maDonHang),
        tenSanPham,
        tenQuan,
        tongTien: FormatUtils.formatVND(tongTien),
        diemCong: String(diemCong),
        tongDiem: String(tongDiemMoi),
        hangThanhVien: `${hangLabel.emoji} ${hangLabel.vi}`,
      });

      const result = await EmailService.getInstance().sendGenericEmail({ toEmail, subject, htmlContent: html });

      await this.emailLogRepo.save(
        this.emailLogRepo.create({
          maDonHang,
          maKhachHang,
          email: toEmail,
          loaiMail: 'THANK_YOU',
          trangThai: result.success ? 'SUCCESS' : 'FAILED',
          errorMessage: result.success ? undefined : result.message,
        })
      );
    } catch (err: any) {
      console.error('[MemberPoints] processOrderCompletion error:', err?.message ?? err);
    }
  }

  private async getOrderItemsSummary(maDonHang: number): Promise<string> {
    const itemRows = await AppDataSource.query<{ tenmonan: string; soluong: number }[]>(
      `SELECT tenmonan, soluong FROM chitietdonhang WHERE madonhang = $1 ORDER BY machitietdon ASC`,
      [maDonHang]
    ).catch(() => []);
    if (itemRows.length === 0) return `#${maDonHang}`;
    const formatted = itemRows.map((r) => `${r.tenmonan} (x${r.soluong ?? 1})`);
    return formatted.length <= 3
      ? formatted.join(', ')
      : `${formatted.slice(0, 2).join(', ')} và ${formatted.length - 2} món khác`;
  }

  /**
   * Tự động gửi email xác nhận hoàn tiền khi quán/admin chuyển khoản hoàn tiền cho khách.
   * Idempotent theo maDonHang (loaiMail = 'REFUND_COMPLETED').
   */
  async sendRefundCompletedEmail(params: {
    maDonHang: number;
    maKhachHang: number;
    maQuan?: number;
    soTienHoan: number;
    phuongThucHoan?: string;
    diemDaHoan?: number;
  }): Promise<void> {
    try {
      const { maDonHang, maKhachHang, maQuan, soTienHoan, phuongThucHoan, diemDaHoan } = params;
      if (!maDonHang || !maKhachHang) return;

      const alreadySent = await this.emailLogRepo.findOne({
        where: { maDonHang, loaiMail: 'REFUND_COMPLETED' },
      });
      if (alreadySent) return;

      const kh = await this.khachHangRepo.findOne({ where: { maKhachHang } });
      const toEmail = kh?.email?.trim() ?? '';
      if (!toEmail) return;

      const store = maQuan ? await this.storeRepo.findOne({ where: { maQuan } }) : null;
      const tenQuan = store?.tenQuan ?? 'FoodRoute';
      const tenSanPham = await this.getOrderItemsSummary(maDonHang);
      const amountText = FormatUtils.formatVND(soTienHoan);
      const methodText = phuongThucHoan || 'Tài khoản ngân hàng';

      const subject = `[FoodRoute] Xác nhận hoàn tiền đơn ${tenSanPham} (${amountText})`;
      const pointsHtml =
        diemDaHoan && diemDaHoan > 0
          ? `<div style="margin-top:8px;font-size:13px;color:#059669;font-weight:600;">✓ Đã hoàn trả lại <strong>${diemDaHoan} điểm</strong> thành viên vào ví của bạn.</div>`
          : '';

      const html = `<div style="font-family:'Segoe UI',Tahoma,sans-serif;max-width:580px;margin:0 auto;background:#fff;border-radius:16px;overflow:hidden;border:1px solid #e2e8f0;">
  <div style="background:linear-gradient(135deg,#FF4200 0%,#FF5714 50%,#FF6D22 100%);padding:26px 24px;color:#fff;">
    <table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-collapse:collapse;">
      <tr>
        <td align="left" valign="middle">
          <div style="font-size:28px;font-weight:900;letter-spacing:-0.5px;line-height:1.1;margin:0;color:#fff;">FoodRoute<span style="color:#FFD54F;">.</span></div>
          <div style="margin-top:6px;font-size:13px;font-weight:500;opacity:0.95;line-height:1.4;color:#fff;">Món ngon dọc đường đi, Đặt món trước, ghé là có.</div>
        </td>
        <td align="right" valign="middle" width="120" style="width:120px;">
          <div style="display:inline-block;background:rgba(255,255,255,0.18);border-radius:50%;padding:6px;">
            <img src="https://res.cloudinary.com/qla1kfvo/image/upload/w_220,f_png,q_auto/v1794970961/foodroute/branding/commuter_scooter_email.png" alt="FoodRoute" width="96" height="100" style="display:block;width:96px;max-width:96px;height:auto;border:0;outline:none;text-decoration:none;" />
          </div>
        </td>
      </tr>
    </table>
  </div>
  <div style="padding:28px 24px;">
    <h2 style="margin:0 0 10px;font-size:20px;color:#0f172a;">Thông báo hoàn tiền từ ${tenQuan} 💸</h2>
    <p style="font-size:14px;color:#475569;margin:0 0 16px;">Xin chào <strong>${kh?.hoTen ?? 'bạn'}</strong>, yêu cầu hoàn tiền cho đơn <strong>${tenSanPham}</strong> (#${maDonHang}) đã được cửa hàng xử lý chuyển khoản.</p>
    <div style="background:#ecfdf5;border:1px solid #a7f3d0;border-radius:12px;padding:16px;margin-bottom:20px;">
      <div style="font-size:13px;color:#065f46;font-weight:700;margin-bottom:6px;">💳 Số tiền đã hoàn</div>
      <div style="font-size:24px;font-weight:900;color:#059669;">${amountText}</div>
      <div style="font-size:13px;color:#475569;margin-top:6px;">Phương thức: <strong>${methodText}</strong></div>
      ${pointsHtml}
    </div>
    <p style="font-size:13px;color:#64748b;">Vui lòng kiểm tra tài khoản của bạn. Hẹn gặp lại bạn trên hành trình tiếp theo! 🛵</p>
  </div>
  <div style="background:#f1f5f9;padding:14px 24px;text-align:center;font-size:12px;color:#94a3b8;">
    Đây là email tự động từ FoodRoute. Vui lòng không trả lời thư này.<br>
    Cần trợ giúp? Liên hệ hotline: <strong>1900 6868</strong>
  </div>
</div>`;

      const result = await EmailService.getInstance().sendGenericEmail({ toEmail, subject, htmlContent: html });
      await this.emailLogRepo.save(
        this.emailLogRepo.create({
          maDonHang,
          maKhachHang,
          email: toEmail,
          loaiMail: 'REFUND_COMPLETED',
          trangThai: result.success ? 'SUCCESS' : 'FAILED',
          errorMessage: result.success ? undefined : result.message,
        })
      );
    } catch (err: any) {
      console.error('[MemberPoints] sendRefundCompletedEmail error:', err?.message ?? err);
    }
  }

  // ── Admin: Stats ──────────────────────────────────────────────────────────

  async getEmailStats(): Promise<{
    total: number;
    success: number;
    failed: number;
    todayTotal: number;
  }> {
    const emailTypes = ['THANK_YOU', 'REFUND_COMPLETED'];
    const [total, success, failed, todayTotal] = await Promise.all([
      this.emailLogRepo.count({ where: { loaiMail: In(emailTypes) } }),
      this.emailLogRepo.count({ where: { loaiMail: In(emailTypes), trangThai: 'SUCCESS' } }),
      this.emailLogRepo.count({ where: { loaiMail: In(emailTypes), trangThai: 'FAILED' } }),
      AppDataSource.query<{ cnt: string }[]>(`
        SELECT COUNT(*) as cnt FROM email_log
        WHERE loaimail IN ('THANK_YOU', 'REFUND_COMPLETED')
          AND "sentAt" >= CURRENT_DATE
      `).then((r) => Number(r[0]?.cnt ?? 0)),
    ]);
    return { total, success, failed, todayTotal };
  }

  async getEmailLogs(params: { page?: number; limit?: number; trangThai?: 'SUCCESS' | 'FAILED' }): Promise<{
    logs: EmailLogModel[];
    total: number;
    page: number;
    limit: number;
  }> {
    const page = params.page ?? 1;
    const limit = params.limit ?? 20;
    const offset = (page - 1) * limit;

    const where: Record<string, any> = { loaiMail: In(['THANK_YOU', 'REFUND_COMPLETED']) };
    if (params.trangThai) where.trangThai = params.trangThai;

    const [logs, total] = await this.emailLogRepo.findAndCount({
      where,
      order: { sentAt: 'DESC' },
      take: limit,
      skip: offset,
    });
    return { logs, total, page, limit };
  }

  async getCustomersByTier(params: { hang?: MemberTier; page?: number; limit?: number }): Promise<{
    items: Array<{ maKhachHang: number; hoTen: string; email: string; avatar: string; tongDiem: number; diemKhaDung: number; hangThanhVien: MemberTier }>;
    total: number;
  }> {
    const page = params.page ?? 1;
    const limit = params.limit ?? 20;
    const offset = (page - 1) * limit;

    const qb = AppDataSource.query<any[]>(`
      SELECT kd.makhachhang, kh.hoten, kh.email, kh.avatar, kd.tongdiem, kd.diemkhadung, kd.hangthanhvien
      FROM khachhang_diem kd
      JOIN khachhang kh ON kh.makhachhang = kd.makhachhang
      ${params.hang ? `WHERE kd.hangthanhvien = '${params.hang}'` : ''}
      ORDER BY kd.tongdiem DESC
      LIMIT ${limit} OFFSET ${offset}
    `);

    const qbCount = AppDataSource.query<{ cnt: string }[]>(`
      SELECT COUNT(*) as cnt FROM khachhang_diem kd
      ${params.hang ? `WHERE kd.hangthanhvien = '${params.hang}'` : ''}
    `);

    const [rows, [countRow]] = await Promise.all([qb, qbCount]);
    return {
      items: rows.map((r) => ({
        maKhachHang: Number(r.makhachhang),
        hoTen: r.hoten,
        email: r.email ?? '',
        avatar: r.avatar ?? '',
        tongDiem: Number(r.tongdiem),
        diemKhaDung: Number(r.diemkhadung ?? 0),
        hangThanhVien: r.hangthanhvien as MemberTier,
      })),
      total: Number(countRow?.cnt ?? 0),
    };
  }

  // ── Backfill: award points for all existing HOAN_TAT orders ─────────────

  async backfillPointsForExistingOrders(): Promise<{ processed: number; skipped: number; errors: number }> {
    const completedOrders = await AppDataSource.query<
      { madonhang: number; makhachhang: number; tongtien: string; maquan: number }[]
    >(`
      SELECT d.madonhang, d.makhachhang, d.tongtien, d.maquan
      FROM donhang d
      WHERE (d.trangthai = 'HOAN_TAT' OR d.trangthai = 'HOAN_THANH' OR d.trangthai = 'COMPLETED' OR d.trangthai = 'PICKED_UP')
        AND d.makhachhang IS NOT NULL
      ORDER BY d.madonhang ASC
    `);

    let processed = 0;
    let skipped = 0;
    let errors = 0;

    for (const order of completedOrders) {
      try {
        const alreadyDone = await this.emailLogRepo.findOne({
          where: { maDonHang: Number(order.madonhang), loaiMail: 'POINTS_AWARDED' },
        });
        if (alreadyDone) { skipped++; continue; }

        const tongTien = Number(order.tongtien || 0);
        const diemCong = tongTienToPoints(tongTien);

        const diem = await this.getOrCreateDiem(Number(order.makhachhang));
        diem.tongDiem += diemCong;
        diem.diemKhaDung = Number(diem.diemKhaDung ?? 0) + diemCong;
        diem.hangThanhVien = computeTier(diem.tongDiem);
        await this.diemRepo.save(diem);

        await this.emailLogRepo.save(
          this.emailLogRepo.create({
            maDonHang: Number(order.madonhang),
            maKhachHang: Number(order.makhachhang),
            email: 'POINTS',
            loaiMail: 'POINTS_AWARDED',
            trangThai: 'SUCCESS',
          })
        );
        processed++;
      } catch (e: any) {
        console.error('[MemberPoints] backfill error for order', order.madonhang, e?.message);
        errors++;
      }
    }

    return { processed, skipped, errors };
  }
}


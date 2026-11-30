import { Response, NextFunction } from 'express';
import { MemberPointsService } from '../services/member_points_service';
import { MemberTier } from '../models/khach_hang_diem_model';
import { AuthenticatedRequest } from '../middlewares/auth_middleware';

const VALID_TIERS: MemberTier[] = ['DONG', 'BAC', 'VANG', 'KIM_CUONG'];

// ===== Helper: kiểm tra quyền admin =====
function requireAdmin(req: AuthenticatedRequest, res: Response): boolean {
  if (!req.user || String(req.user.role || '').toUpperCase() !== 'ADMIN') {
    res.status(403).json({ statusCode: 403, message: 'Chỉ admin mới có quyền truy cập' });
    return false;
  }
  return true;
}

// ===== Helper: kiểm tra đã đăng nhập =====
function requireAuth(req: AuthenticatedRequest, res: Response): boolean {
  if (!req.user) {
    res.status(401).json({ statusCode: 401, message: 'Bạn cần đăng nhập' });
    return false;
  }
  return true;
}

export class MemberPointsController {
  private svc = MemberPointsService.getInstance();

  // GET /api/v1/member/stats — Admin only
  getStats = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const data = await this.svc.getEmailStats();
      return res.status(200).json({ statusCode: 200, data });
    } catch (err) {
      next(err);
    }
  };

  // GET /api/v1/member/email-logs?page=1&limit=20&trangThai=SUCCESS — Admin only
  getEmailLogs = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const page = Math.max(1, Number(req.query.page) || 1);
      const limit = Math.min(100, Math.max(1, Number(req.query.limit) || 20));
      const trangThai = req.query.trangThai as 'SUCCESS' | 'FAILED' | undefined;
      const data = await this.svc.getEmailLogs({ page, limit, trangThai });
      return res.status(200).json({ statusCode: 200, ...data });
    } catch (err) {
      next(err);
    }
  };

  // GET /api/v1/member/template — Admin only
  getTemplate = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const data = await this.svc.getOrCreateTemplate();
      return res.status(200).json({ statusCode: 200, data });
    } catch (err) {
      next(err);
    }
  };

  // PUT /api/v1/member/template — Admin only
  updateTemplate = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const { tieuDe, noiDung, batSend } = req.body;
      if (!tieuDe || !noiDung) {
        return res.status(400).json({ statusCode: 400, message: 'Thiếu tieuDe hoặc noiDung' });
      }
      const data = await this.svc.updateTemplate({ tieuDe, noiDung, batSend });
      return res.status(200).json({ statusCode: 200, data });
    } catch (err) {
      next(err);
    }
  };

  // POST /api/v1/member/template/reset — Admin only
  resetTemplate = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const data = await this.svc.resetTemplate();
      return res.status(200).json({ statusCode: 200, data });
    } catch (err) {
      next(err);
    }
  };

  // GET /api/v1/member/template/preview — Admin only
  previewTemplate = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const tpl = await this.svc.getOrCreateTemplate();
      const { subject, html } = this.svc.renderTemplate(tpl, {
        tenKhachHang: 'Nguyễn Văn A',
        maDonHang: 'DH-999',
        tenSanPham: 'Trà Đào Cam Sả (x1), Bánh Mì (x2)',
        tenQuan: 'Quán Ăn Demo',
        tongTien: '150,000đ',
        diemCong: '150',
        tongDiem: '1,250',
        hangThanhVien: '🥈 Bạc',
      });
      return res.status(200).json({ statusCode: 200, data: { html, tieuDe: subject } });
    } catch (err) {
      next(err);
    }
  };

  // GET /api/v1/member/customers?hang=&page=1&limit=20 — Admin only
  getCustomers = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      const page = Math.max(1, Number(req.query.page) || 1);
      const limit = Math.min(100, Math.max(1, Number(req.query.limit) || 20));
      const rawHang = typeof req.query.hang === 'string' ? req.query.hang.toUpperCase() : undefined;
      const hang = rawHang && VALID_TIERS.includes(rawHang as MemberTier) ? (rawHang as MemberTier) : undefined;
      const data = await this.svc.getCustomersByTier({ hang, page, limit });
      return res.status(200).json({ statusCode: 200, ...data });
    } catch (err) {
      next(err);
    }
  };

  // GET /api/v1/member/my-points — Authenticated user
  getMyPoints = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAuth(req, res)) return;
    try {
      // Lấy maKhachHang từ token
      // Token sub là maTaiKhoan; cần lấy maKhachHang từ DB khách hàng
      const { AppDataSource } = await import('../config/database');
      const { KhachHangModel } = await import('../models/khach_hang_model');
      const kh = await AppDataSource.getRepository(KhachHangModel).findOne({
        where: { maTaiKhoan: req.user!.sub } as any,
      });
      if (!kh) {
        return res.status(404).json({ statusCode: 404, message: 'Không tìm thấy thông tin khách hàng' });
      }
      const data = await this.svc.getDiemForUser(kh.maKhachHang);
      return res.status(200).json({ statusCode: 200, data });
    } catch (err) {
      next(err);
    }
  };

  // POST /api/v1/member/backfill — Admin only (run once)
  backfill = async (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!requireAdmin(req, res)) return;
    try {
      res.status(202).json({ statusCode: 202, message: 'Backfill đang chạy nền, kiểm tra log server' });
      // Fire-and-forget sau khi đã trả response
      this.svc.backfillPointsForExistingOrders()
        .then((count) => console.log(`[Backfill] Hoàn tất: ${count} đơn`))
        .catch((e) => console.error('[Backfill] Lỗi:', e?.message));
    } catch (err) {
      next(err);
    }
  };
}


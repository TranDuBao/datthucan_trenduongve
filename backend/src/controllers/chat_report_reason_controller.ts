import { Request, Response } from 'express';
import { ChatReportReasonService } from '../services/chat_report_reason_service';

export class ChatReportReasonController {
  private service = new ChatReportReasonService();

  getActiveReasons = async (req: Request, res: Response) => {
    try {
      const type = req.query.type ? String(req.query.type) : undefined;
      const data = await this.service.getActiveReasons(type);
      return res.status(200).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi tải lý do báo cáo' });
    }
  };

  getAllForAdmin = async (req: Request, res: Response) => {
    try {
      const type = req.query.type ? String(req.query.type) : undefined;
      const data = await this.service.getAllReasonsForAdmin(type);
      return res.status(200).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi tải danh sách lý do' });
    }
  };

  create = async (req: Request, res: Response) => {
    try {
      const data = await this.service.createReason(req.body || {});
      return res.status(201).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(400).json({ status: 'error', message: error.message || 'Không thể tạo lý do' });
    }
  };

  update = async (req: Request, res: Response) => {
    try {
      const id = Number(req.params.id);
      if (!id || isNaN(id)) {
        return res.status(400).json({ status: 'error', message: 'Mã lý do không hợp lệ' });
      }
      const data = await this.service.updateReason(id, req.body || {});
      if (!data) {
        return res.status(404).json({ status: 'error', message: 'Không tìm thấy lý do' });
      }
      return res.status(200).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(400).json({ status: 'error', message: error.message || 'Không thể cập nhật lý do' });
    }
  };

  toggle = async (req: Request, res: Response) => {
    try {
      const id = Number(req.params.id);
      if (!id || isNaN(id)) {
        return res.status(400).json({ status: 'error', message: 'Mã lý do không hợp lệ' });
      }
      const data = await this.service.toggleVisibility(id);
      if (!data) {
        return res.status(404).json({ status: 'error', message: 'Không tìm thấy lý do' });
      }
      return res.status(200).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi đổi trạng thái hiển thị' });
    }
  };

  remove = async (req: Request, res: Response) => {
    try {
      const id = Number(req.params.id);
      if (!id || isNaN(id)) {
        return res.status(400).json({ status: 'error', message: 'Mã lý do không hợp lệ' });
      }
      const ok = await this.service.deleteReason(id);
      if (!ok) {
        return res.status(404).json({ status: 'error', message: 'Không tìm thấy lý do' });
      }
      return res.status(200).json({ status: 'success', message: 'Đã xóa lý do' });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Không thể xóa lý do' });
    }
  };
}


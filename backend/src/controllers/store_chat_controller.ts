import { Response } from 'express';
import { AuthenticatedRequest } from '../middlewares/auth_middleware';
import { StoreChatService } from '../services/store_chat_service';

export class StoreChatController {
  private chatService = new StoreChatService();

  getMyConversations = async (req: AuthenticatedRequest, res: Response) => {
    try {
      const userSub = Number(req.user?.sub);
      const role = String(req.user?.role || '');
      if (!userSub) {
        return res.status(401).json({ status: 'error', message: 'Bạn cần đăng nhập để xem tin nhắn' });
      }
      const data = await this.chatService.getMyConversations(userSub, role);
      return res.status(200).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi tải danh sách trò chuyện' });
    }
  };

  getUnreadCount = async (req: AuthenticatedRequest, res: Response) => {
    try {
      const userSub = Number(req.user?.sub);
      const role = String(req.user?.role || '');
      if (!userSub) {
        return res.status(401).json({ status: 'error', message: 'Bạn cần đăng nhập' });
      }
      const unreadCount = await this.chatService.getUnreadTotal(userSub, role);
      return res.status(200).json({ status: 'success', data: { unreadCount } });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi đếm tin chưa đọc' });
    }
  };

  openConversation = async (req: AuthenticatedRequest, res: Response) => {
    try {
      const userSub = Number(req.user?.sub);
      const role = String(req.user?.role || '').toUpperCase();
      if (!userSub) {
        return res.status(401).json({ status: 'error', message: 'Bạn cần đăng nhập để nhắn tin với cửa hàng' });
      }
      if (role === 'CUAN_HANG' || role === 'CUA_HANG' || role === 'ADMIN') {
        return res.status(403).json({ status: 'error', message: 'Chỉ tài khoản khách hàng mới có thể mở hội thoại mới với cửa hàng' });
      }
      const maQuan = Number(req.body?.maQuan || req.params?.maQuan);
      if (!maQuan || isNaN(maQuan)) {
        return res.status(400).json({ status: 'error', message: 'Mã cửa hàng không hợp lệ' });
      }

      const data = await this.chatService.getOrCreateConversation(userSub, maQuan);
      return res.status(200).json({ status: 'success', data });
    } catch (error: any) {
      return res.status(400).json({ status: 'error', message: error.message || 'Không thể mở cuộc trò chuyện' });
    }
  };

  getMessages = async (req: AuthenticatedRequest, res: Response) => {
    try {
      const userSub = Number(req.user?.sub);
      const role = String(req.user?.role || '');
      const conversationId = Number(req.params.id);
      if (!userSub) {
        return res.status(401).json({ status: 'error', message: 'Bạn cần đăng nhập' });
      }
      if (!conversationId || isNaN(conversationId)) {
        return res.status(400).json({ status: 'error', message: 'Mã cuộc trò chuyện không hợp lệ' });
      }

      const page = Number(req.query.page) || 1;
      const limit = Number(req.query.limit) || 40;
      const result = await this.chatService.getMessages(userSub, role, conversationId, page, limit);
      if (!result) {
        return res.status(404).json({ status: 'error', message: 'Không tìm thấy cuộc trò chuyện' });
      }

      return res.status(200).json({ status: 'success', data: result });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi tải tin nhắn' });
    }
  };

  sendMessage = async (req: AuthenticatedRequest, res: Response) => {
    try {
      const userSub = Number(req.user?.sub);
      const role = String(req.user?.role || '');
      const conversationId = Number(req.params.id);
      if (!userSub) {
        return res.status(401).json({ status: 'error', message: 'Bạn cần đăng nhập' });
      }
      if (!conversationId || isNaN(conversationId)) {
        return res.status(400).json({ status: 'error', message: 'Mã cuộc trò chuyện không hợp lệ' });
      }

      const result = await this.chatService.sendMessage(userSub, role, conversationId, {
        noiDung: req.body?.noiDung ?? req.body?.content,
        danhSachAnh: req.body?.danhSachAnh ?? req.body?.images,
        maDonHang: req.body?.maDonHang ? Number(req.body.maDonHang) : null,
        maDatBan: req.body?.maDatBan ? Number(req.body.maDatBan) : null,
      });

      if (result.errorCode) {
        return res.status(result.errorCode).json({ status: 'error', message: result.message });
      }

      return res.status(201).json({ status: 'success', data: result.data });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi gửi tin nhắn' });
    }
  };

  markAsRead = async (req: AuthenticatedRequest, res: Response) => {
    try {
      const userSub = Number(req.user?.sub);
      const role = String(req.user?.role || '');
      const conversationId = Number(req.params.id);
      if (!userSub) {
        return res.status(401).json({ status: 'error', message: 'Bạn cần đăng nhập' });
      }
      if (!conversationId || isNaN(conversationId)) {
        return res.status(400).json({ status: 'error', message: 'Mã cuộc trò chuyện không hợp lệ' });
      }

      const result = await this.chatService.markAsRead(userSub, role, conversationId);
      if (!result) {
        return res.status(404).json({ status: 'error', message: 'Không tìm thấy cuộc trò chuyện' });
      }

      return res.status(200).json({ status: 'success', data: result });
    } catch (error: any) {
      return res.status(500).json({ status: 'error', message: error.message || 'Lỗi đánh dấu đã xem' });
    }
  };
}


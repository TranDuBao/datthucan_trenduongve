import { AppDataSource } from '../config/database';
import { CuocTroChuyenModel } from '../models/cuoc_tro_chuyen_model';
import { TinNhanCuaHangModel, ChatSenderRole } from '../models/tin_nhan_cua_hang_model';
import { KhachHangModel } from '../models/khach_hang_model';
import { CuaHangModel } from '../models/cua_hang_model';
import { DonHangModel } from '../models/don_hang_model';
import { DatBanModel } from '../models/dat_ban_model';
import { DeviceTokenModel } from '../models/device_token_model';
import { RealtimeService } from './realtime_service';
import { FcmService } from './fcm_service';

export interface ConversationAccessResult {
  conversation: CuocTroChuyenModel;
  actorRole: 'CUSTOMER' | 'RESTAURANT' | 'ADMIN';
  isReadOnly: boolean;
  store?: CuaHangModel | null;
}

export class StoreChatService {
  private convRepo = AppDataSource.getRepository(CuocTroChuyenModel);
  private msgRepo = AppDataSource.getRepository(TinNhanCuaHangModel);
  private khRepo = AppDataSource.getRepository(KhachHangModel);
  private storeRepo = AppDataSource.getRepository(CuaHangModel);
  private orderRepo = AppDataSource.getRepository(DonHangModel);
  private reservationRepo = AppDataSource.getRepository(DatBanModel);
  private deviceTokenRepo = AppDataSource.getRepository(DeviceTokenModel);

  private isStoreClosedForChat(store?: CuaHangModel | null): boolean {
    if (!store) return true;
    if (store.isDeleted) return true;
    const st = String(store.trangThai || '').toLowerCase().trim();
    return st === 'ngưng kinh doanh' || st === 'đã xóa' || st === 'da_xoa' || st === 'deleted';
  }

  /**
   * Shared ownership check reused by REST endpoints and Socket.io room:join.
   * Returns null if conversation does not exist or user has no permission (caller returns 404).
   */
  async canAccessConversation(
    userSub: number,
    rawRole: string,
    conversationId: number
  ): Promise<ConversationAccessResult | null> {
    if (!userSub || isNaN(conversationId) || conversationId <= 0) return null;

    const conversation = await this.convRepo.findOne({
      where: { maCuocTroChuyen: conversationId },
      relations: ['cuaHang', 'khachHang'],
    });
    if (!conversation) return null;

    const role = String(rawRole || '').toUpperCase();
    const store = conversation.cuaHang || (await this.storeRepo.findOne({ where: { maQuan: conversation.maQuan } }));
    const storeClosed = this.isStoreClosedForChat(store);

    if (role === 'ADMIN') {
      return { conversation, actorRole: 'ADMIN', isReadOnly: true, store };
    }

    if (role === 'CUAN_HANG' || role === 'CUA_HANG' || role === 'RESTAURANT' || role === 'STORE') {
      const myStore = await this.storeRepo.findOne({ where: { maTaiKhoan: userSub } });
      if (!myStore || myStore.maQuan !== conversation.maQuan) {
        return null;
      }
      return { conversation, actorRole: 'RESTAURANT', isReadOnly: storeClosed, store };
    }

    const kh = await this.khRepo.findOne({ where: { maTaiKhoan: userSub } });
    if (!kh || kh.maKhachHang !== conversation.maKhachHang) {
      return null;
    }
    return { conversation, actorRole: 'CUSTOMER', isReadOnly: storeClosed, store };
  }

  async getOrCreateConversation(userSub: number, maQuan: number) {
    const kh = await this.khRepo.findOne({ where: { maTaiKhoan: userSub } });
    if (!kh) {
      throw new Error('Không tìm thấy thông tin khách hàng');
    }

    const store = await this.storeRepo.findOne({ where: { maQuan } });
    if (!store || store.isDeleted) {
      throw new Error('Cửa hàng không tồn tại');
    }

    let conv = await this.convRepo.findOne({
      where: { maKhachHang: kh.maKhachHang, maQuan },
      relations: ['cuaHang', 'khachHang'],
    });

    if (!conv) {
      const isClosed = this.isStoreClosedForChat(store);
      if (isClosed) {
        throw new Error('Cửa hàng hiện đang ngưng kinh doanh, không thể bắt đầu hội thoại mới');
      }
      conv = this.convRepo.create({
        maKhachHang: kh.maKhachHang,
        maQuan,
        soTinChuaDocKhach: 0,
        soTinChuaDocQuan: 0,
      });
      conv = await this.convRepo.save(conv);
      conv.cuaHang = store;
      conv.khachHang = kh;
    }

    return {
      ...this.formatConversation(conv, 'CUSTOMER'),
      isReadOnly: this.isStoreClosedForChat(store),
    };
  }

  async getMyConversations(userSub: number, rawRole: string) {
    const role = String(rawRole || '').toUpperCase();

    if (role === 'ADMIN') {
      const list = await this.convRepo.find({
        relations: ['cuaHang', 'khachHang'],
        order: { ngayCapNhat: 'DESC' },
        take: 100,
      });
      return list.map((c) => this.formatConversation(c, 'ADMIN'));
    }

    if (role === 'CUAN_HANG' || role === 'CUA_HANG' || role === 'RESTAURANT' || role === 'STORE') {
      const store = await this.storeRepo.findOne({ where: { maTaiKhoan: userSub } });
      if (!store) return [];
      const list = await this.convRepo.find({
        where: { maQuan: store.maQuan },
        relations: ['cuaHang', 'khachHang'],
        order: { ngayCapNhat: 'DESC' },
      });
      return list.map((c) => this.formatConversation(c, 'RESTAURANT'));
    }

    const kh = await this.khRepo.findOne({ where: { maTaiKhoan: userSub } });
    if (!kh) return [];
    const list = await this.convRepo.find({
      where: { maKhachHang: kh.maKhachHang },
      relations: ['cuaHang', 'khachHang'],
      order: { ngayCapNhat: 'DESC' },
    });
    return list.map((c) => this.formatConversation(c, 'CUSTOMER'));
  }

  async getUnreadTotal(userSub: number, rawRole: string): Promise<number> {
    const role = String(rawRole || '').toUpperCase();
    if (role === 'ADMIN') return 0;

    if (role === 'CUAN_HANG' || role === 'CUA_HANG' || role === 'RESTAURANT' || role === 'STORE') {
      const store = await this.storeRepo.findOne({ where: { maTaiKhoan: userSub } });
      if (!store) return 0;
      const res = await this.convRepo
        .createQueryBuilder('c')
        .select('COALESCE(SUM(c.soTinChuaDocQuan), 0)', 'total')
        .where('c.maQuan = :maQuan', { maQuan: store.maQuan })
        .getRawOne();
      return Number(res?.total || 0);
    }

    const kh = await this.khRepo.findOne({ where: { maTaiKhoan: userSub } });
    if (!kh) return 0;
    const res = await this.convRepo
      .createQueryBuilder('c')
      .select('COALESCE(SUM(c.soTinChuaDocKhach), 0)', 'total')
      .where('c.maKhachHang = :maKhachHang', { maKhachHang: kh.maKhachHang })
      .getRawOne();
    return Number(res?.total || 0);
  }

  async getMessages(userSub: number, rawRole: string, conversationId: number, page = 1, limit = 40) {
    const access = await this.canAccessConversation(userSub, rawRole, conversationId);
    if (!access) return null;

    const take = Math.min(Math.max(limit, 1), 100);
    const skip = (Math.max(page, 1) - 1) * take;

    const [messages, total] = await this.msgRepo.findAndCount({
      where: { maCuocTroChuyen: conversationId },
      relations: ['donHang', 'datBan'],
      order: { ngayTao: 'DESC', maTinNhan: 'DESC' },
      skip,
      take,
    });

    return {
      conversation: {
        ...this.formatConversation(access.conversation, access.actorRole),
        isReadOnly: access.isReadOnly,
      },
      messages: messages.reverse().map((m) => this.formatMessage(m)),
      total,
      page,
      limit: take,
    };
  }

  async sendMessage(
    userSub: number,
    rawRole: string,
    conversationId: number,
    body: {
      noiDung?: string;
      danhSachAnh?: string[];
      maDonHang?: number | null;
      maDatBan?: number | null;
    }
  ) {
    const access = await this.canAccessConversation(userSub, rawRole, conversationId);
    if (!access) return { errorCode: 404 as const, message: 'Không tìm thấy cuộc trò chuyện' };

    if (access.actorRole === 'ADMIN') {
      return { errorCode: 403 as const, message: 'Quản trị viên chỉ có quyền xem lịch sử trò chuyện' };
    }

    if (access.isReadOnly) {
      return { errorCode: 400 as const, message: 'Cửa hàng đã ngưng kinh doanh, chỉ có thể xem lịch sử tin nhắn' };
    }

    const cleanText = String(body.noiDung || '').trim().slice(0, 2000);
    const images = Array.isArray(body.danhSachAnh)
      ? body.danhSachAnh.filter((u) => typeof u === 'string' && u.trim().length > 0).slice(0, 5)
      : [];

    if (!cleanText && images.length === 0 && !body.maDonHang && !body.maDatBan) {
      return { errorCode: 400 as const, message: 'Nội dung tin nhắn không được để trống' };
    }

    let validOrderId: number | null = null;
    if (body.maDonHang) {
      const order = await this.orderRepo.findOne({
        where: {
          maDonHang: Number(body.maDonHang),
          maKhachHang: access.conversation.maKhachHang,
          maQuan: access.conversation.maQuan,
        },
      });
      if (order) validOrderId = order.maDonHang;
    }

    let validReservationId: number | null = null;
    if (body.maDatBan) {
      const resv = await this.reservationRepo.findOne({
        where: {
          maDatBan: Number(body.maDatBan),
          maKhachHang: access.conversation.maKhachHang,
          maQuan: access.conversation.maQuan,
        },
      });
      if (resv) validReservationId = resv.maDatBan;
    }

    const senderRole: ChatSenderRole = access.actorRole === 'RESTAURANT' ? 'RESTAURANT' : 'CUSTOMER';
    const previewText = cleanText
      ? cleanText
      : images.length > 0
      ? '[Hình ảnh]'
      : validOrderId
      ? `[Đơn hàng #DH-${validOrderId}]`
      : `[Đặt bàn #DB-${validReservationId}]`;

    const savedMessage = await AppDataSource.transaction(async (manager) => {
      const msg = manager.create(TinNhanCuaHangModel, {
        maCuocTroChuyen: conversationId,
        maTaiKhoanGui: userSub,
        vaiTroGui: senderRole,
        noiDung: cleanText,
        danhSachAnh: images,
        maDonHang: validOrderId,
        maDatBan: validReservationId,
        daXem: false,
      });
      const inserted = await manager.save(TinNhanCuaHangModel, msg);

      const updateFields: any = {
        tinNhanCuoi: previewText.slice(0, 255),
        thoiGianTinCuoi: inserted.ngayTao || new Date(),
      };
      if (senderRole === 'CUSTOMER') {
        updateFields.soTinChuaDocQuan = () => 'sotinchuadoc_quan + 1';
      } else {
        updateFields.soTinChuaDocKhach = () => 'sotinchuadoc_khach + 1';
      }

      await manager
        .createQueryBuilder()
        .update(CuocTroChuyenModel)
        .set(updateFields)
        .where('macuoctrochuyen = :id', { id: conversationId })
        .execute();

      return await manager.findOne(TinNhanCuaHangModel, {
        where: { maTinNhan: inserted.maTinNhan },
        relations: ['donHang', 'datBan'],
      });
    });

    if (!savedMessage) {
      return { errorCode: 500 as const, message: 'Không thể lưu tin nhắn' };
    }

    const formattedMsg = this.formatMessage(savedMessage);
    const updatedConv = await this.convRepo.findOne({
      where: { maCuocTroChuyen: conversationId },
      relations: ['cuaHang', 'khachHang'],
    });

    // Emit realtime AFTER DB write succeeds
    RealtimeService.getInstance().emitChatMessageNew(
      conversationId,
      access.conversation.maKhachHang,
      access.conversation.maQuan,
      {
        id: formattedMsg.maTinNhan,
        conversationId,
        message: formattedMsg,
        soTinChuaDocKhach: updatedConv?.soTinChuaDocKhach ?? 0,
        soTinChuaDocQuan: updatedConv?.soTinChuaDocQuan ?? 0,
        tinNhanCuoi: previewText,
        thoiGianTinCuoi: formattedMsg.ngayTao,
        updatedAt: new Date().toISOString(),
      }
    );

    // Send FCM Push Notification without cluttering notifications table
    this.sendChatPushNotification(access, senderRole, previewText).catch((err) => {
      console.warn('[StoreChatService] FCM push error:', err?.message || err);
    });

    return { errorCode: null, data: formattedMsg };
  }

  async markAsRead(userSub: number, rawRole: string, conversationId: number) {
    const access = await this.canAccessConversation(userSub, rawRole, conversationId);
    if (!access) return null;
    if (access.actorRole === 'ADMIN') return { updated: 0 };

    const oppositeRole: ChatSenderRole = access.actorRole === 'RESTAURANT' ? 'CUSTOMER' : 'RESTAURANT';
    const now = new Date();

    const updateRes = await this.msgRepo
      .createQueryBuilder()
      .update(TinNhanCuaHangModel)
      .set({ daXem: true, thoiGianXem: now })
      .where('macuoctrochuyen = :id AND vaitrogui = :oppositeRole AND daxem = false', {
        id: conversationId,
        oppositeRole,
      })
      .execute();

    await this.convRepo
      .createQueryBuilder()
      .update(CuocTroChuyenModel)
      .set(
        access.actorRole === 'RESTAURANT'
          ? { soTinChuaDocQuan: 0 }
          : { soTinChuaDocKhach: 0 }
      )
      .where('macuoctrochuyen = :id', { id: conversationId })
      .execute();

    RealtimeService.getInstance().emitChatRead(
      conversationId,
      access.conversation.maKhachHang,
      access.conversation.maQuan,
      {
        id: conversationId,
        conversationId,
        readerRole: access.actorRole,
        readAt: now.toISOString(),
        updatedAt: now.toISOString(),
      }
    );

    return { updated: updateRes.affected || 0, readAt: now.toISOString() };
  }

  private async sendChatPushNotification(
    access: ConversationAccessResult,
    senderRole: ChatSenderRole,
    previewText: string
  ) {
    const fcm = FcmService.getInstance();
    if (!fcm.isAvailable()) return;

    let recipientAccountId: number | undefined;
    let senderTitle = 'Tin nhắn mới';

    if (senderRole === 'CUSTOMER') {
      recipientAccountId = access.store?.maTaiKhoan ?? undefined;
      senderTitle = access.conversation.khachHang?.hoTen || 'Khách hàng';
    } else {
      recipientAccountId = access.conversation.khachHang?.maTaiKhoan ?? undefined;
      senderTitle = access.store?.tenQuan || 'Cửa hàng';
    }

    if (!recipientAccountId) return;

    const tokens = await this.deviceTokenRepo.find({ where: { userId: recipientAccountId } });
    const tokenList = tokens.map((t) => t.token).filter(Boolean);
    if (tokenList.length === 0) return;

    await fcm.sendMulticastPush({
      tokens: tokenList,
      title: senderTitle,
      body: previewText,
      channelId: 'foodroute_chat',
      data: {
        type: 'chat:message_new',
        conversationId: String(access.conversation.maCuocTroChuyen),
        maQuan: String(access.conversation.maQuan),
      },
    });
  }

  private formatConversation(c: CuocTroChuyenModel, viewerRole: 'CUSTOMER' | 'RESTAURANT' | 'ADMIN') {
    const unreadCount =
      viewerRole === 'RESTAURANT'
        ? Number(c.soTinChuaDocQuan || 0)
        : viewerRole === 'CUSTOMER'
        ? Number(c.soTinChuaDocKhach || 0)
        : 0;

    return {
      maCuocTroChuyen: c.maCuocTroChuyen,
      maKhachHang: c.maKhachHang,
      maQuan: c.maQuan,
      tinNhanCuoi: c.tinNhanCuoi || '',
      thoiGianTinCuoi: c.thoiGianTinCuoi || c.ngayCapNhat,
      soTinChuaDoc: unreadCount,
      soTinChuaDocKhach: Number(c.soTinChuaDocKhach || 0),
      soTinChuaDocQuan: Number(c.soTinChuaDocQuan || 0),
      isReadOnly: viewerRole === 'ADMIN' || this.isStoreClosedForChat(c.cuaHang),
      cuaHang: c.cuaHang
        ? {
            maQuan: c.cuaHang.maQuan,
            tenQuan: c.cuaHang.tenQuan,
            img: c.cuaHang.img || '',
            trangThai: c.cuaHang.trangThai,
          }
        : null,
      khachHang: c.khachHang
        ? {
            maKhachHang: c.khachHang.maKhachHang,
            hoTen: c.khachHang.hoTen,
            avatar: c.khachHang.avatar || '',
            sdt: c.khachHang.sdt || '',
          }
        : null,
      ngayCapNhat: c.ngayCapNhat,
    };
  }

  private formatMessage(m: TinNhanCuaHangModel) {
    return {
      maTinNhan: m.maTinNhan,
      maCuocTroChuyen: m.maCuocTroChuyen,
      maTaiKhoanGui: m.maTaiKhoanGui,
      vaiTroGui: m.vaiTroGui,
      noiDung: m.noiDung,
      danhSachAnh: Array.isArray(m.danhSachAnh) ? m.danhSachAnh : [],
      maDonHang: m.maDonHang || null,
      maDatBan: m.maDatBan || null,
      donHang: m.donHang
        ? {
            maDonHang: m.donHang.maDonHang,
            trangThai: m.donHang.trangThai,
            tongTien: Number(m.donHang.tongTien || 0),
            thoiGianHenNhan: m.donHang.thoiGianHenNhan,
          }
        : null,
      datBan: m.datBan
        ? {
            maDatBan: m.datBan.maDatBan,
            trangThai: m.datBan.trangThai,
            soNguoi: m.datBan.soNguoi,
            thoiGianBatDau: m.datBan.thoiGianBatDau,
          }
        : null,
      daXem: Boolean(m.daXem),
      thoiGianXem: m.thoiGianXem || null,
      ngayTao: m.ngayTao,
    };
  }
}


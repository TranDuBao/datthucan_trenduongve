import { AppDataSource } from '../config/database';
import {
  ChatReportReasonModel,
  ChatReportReasonType,
} from '../models/chat_report_reason_model';

export class ChatReportReasonService {
  private repo = AppDataSource.getRepository(ChatReportReasonModel);

  private normalizeType(raw?: string): ChatReportReasonType {
    const up = String(raw || '').toUpperCase().trim();
    return up === 'COMPLAINT' ? 'COMPLAINT' : 'REPORT';
  }

  async getActiveReasons(type?: string) {
    const where: any = { isActive: true };
    if (type) {
      where.loai = this.normalizeType(type);
    }
    return this.repo.find({
      where,
      order: { thuTu: 'ASC', maLyDo: 'ASC' },
    });
  }

  async getAllReasonsForAdmin(type?: string) {
    const where: any = {};
    if (type) {
      where.loai = this.normalizeType(type);
    }
    return this.repo.find({
      where,
      order: { loai: 'ASC', thuTu: 'ASC', maLyDo: 'ASC' },
    });
  }

  async createReason(data: { loai?: string; noiDung?: string; thuTu?: number; isActive?: boolean }) {
    const noiDung = String(data.noiDung || '').trim();
    if (!noiDung) {
      throw new Error('Nội dung lý do không được để trống');
    }
    const entity = this.repo.create({
      loai: this.normalizeType(data.loai),
      noiDung: noiDung.slice(0, 255),
      thuTu: Number.isFinite(Number(data.thuTu)) ? Number(data.thuTu) : 0,
      isActive: data.isActive !== undefined ? Boolean(data.isActive) : true,
    });
    return this.repo.save(entity);
  }

  async updateReason(
    id: number,
    data: { loai?: string; noiDung?: string; thuTu?: number; isActive?: boolean }
  ) {
    const existing = await this.repo.findOne({ where: { maLyDo: id } });
    if (!existing) return null;

    if (data.loai !== undefined) existing.loai = this.normalizeType(data.loai);
    if (data.noiDung !== undefined) {
      const text = String(data.noiDung).trim();
      if (!text) throw new Error('Nội dung lý do không được để trống');
      existing.noiDung = text.slice(0, 255);
    }
    if (data.thuTu !== undefined && Number.isFinite(Number(data.thuTu))) {
      existing.thuTu = Number(data.thuTu);
    }
    if (data.isActive !== undefined) {
      existing.isActive = Boolean(data.isActive);
    }

    return this.repo.save(existing);
  }

  async toggleVisibility(id: number) {
    const existing = await this.repo.findOne({ where: { maLyDo: id } });
    if (!existing) return null;
    existing.isActive = !existing.isActive;
    return this.repo.save(existing);
  }

  async deleteReason(id: number) {
    const existing = await this.repo.findOne({ where: { maLyDo: id } });
    if (!existing) return null;
    await this.repo.remove(existing);
    return true;
  }
}


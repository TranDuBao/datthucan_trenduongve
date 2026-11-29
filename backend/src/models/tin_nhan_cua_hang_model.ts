import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { CuocTroChuyenModel } from './cuoc_tro_chuyen_model';
import { TaiKhoanModel } from './tai_khoan_model';
import { DonHangModel } from './don_hang_model';
import { DatBanModel } from './dat_ban_model';

export type ChatSenderRole = 'CUSTOMER' | 'RESTAURANT';

@Entity({ name: 'tin_nhan_cua_hang' })
export class TinNhanCuaHangModel {
  @PrimaryGeneratedColumn({ name: 'matinnhan' })
  maTinNhan!: number;

  @Column({ name: 'macuoctrochuyen' })
  maCuocTroChuyen!: number;

  @ManyToOne(() => CuocTroChuyenModel, (conv) => conv.tinNhan, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'macuoctrochuyen' })
  cuocTroChuyen?: CuocTroChuyenModel;

  @Column({ name: 'mataikhoangui' })
  maTaiKhoanGui!: number;

  @ManyToOne(() => TaiKhoanModel, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'mataikhoangui' })
  taiKhoanGui?: TaiKhoanModel;

  @Column({ name: 'vaitrogui', type: 'varchar', length: 20, default: 'CUSTOMER' })
  vaiTroGui!: ChatSenderRole;

  @Column({ name: 'noidung', type: 'text', default: '' })
  noiDung!: string;

  @Column({ name: 'danhsachanh', type: 'jsonb', nullable: true, default: () => "'[]'" })
  danhSachAnh?: string[];

  @Column({ name: 'madonhang', nullable: true })
  maDonHang?: number | null;

  @ManyToOne(() => DonHangModel, { nullable: true, onDelete: 'SET NULL' })
  @JoinColumn({ name: 'madonhang' })
  donHang?: DonHangModel | null;

  @Column({ name: 'madatban', nullable: true })
  maDatBan?: number | null;

  @ManyToOne(() => DatBanModel, { nullable: true, onDelete: 'SET NULL' })
  @JoinColumn({ name: 'madatban' })
  datBan?: DatBanModel | null;

  @Column({ name: 'daxem', type: 'boolean', default: false })
  daXem!: boolean;

  @Column({ name: 'thoigianxem', type: 'timestamp', nullable: true })
  thoiGianXem?: Date | null;

  @CreateDateColumn({ name: 'ngaytao' })
  ngayTao!: Date;
}


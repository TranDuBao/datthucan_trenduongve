import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

export type MemberTier = 'DONG' | 'BAC' | 'VANG' | 'KIM_CUONG';

@Entity({ name: 'khachhang_diem' })
export class KhachHangDiemModel {
  @PrimaryGeneratedColumn({ name: 'id' })
  id: number;

  @Column({ name: 'makhachhang', unique: true })
  maKhachHang: number;

  @Column({ name: 'tongdiem', type: 'integer', default: 0 })
  tongDiem: number;

  @Column({ name: 'diemkhadung', type: 'integer', default: 0 })
  diemKhaDung: number;

  @Column({ name: 'hangthanhvien', length: 20, default: 'DONG' })
  hangThanhVien: MemberTier;

  @CreateDateColumn({ name: 'ngaytao' })
  ngayTao: Date;

  @UpdateDateColumn({ name: 'ngaycapnhat' })
  ngayCapNhat: Date;
}


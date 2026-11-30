import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
} from 'typeorm';

@Entity({ name: 'email_log' })
export class EmailLogModel {
  @PrimaryGeneratedColumn({ name: 'id' })
  id: number;

  @Column({ name: 'madonhang', nullable: true })
  maDonHang?: number;

  @Column({ name: 'makhachhang', nullable: true })
  maKhachHang?: number;

  @Column({ name: 'email', length: 150 })
  email: string;

  @Column({ name: 'loaimail', length: 50, default: 'THANK_YOU' })
  loaiMail: string;

  @Column({ name: 'trangthai', length: 20, default: 'SUCCESS' })
  trangThai: 'SUCCESS' | 'FAILED';

  @Column({ name: 'errormessage', type: 'text', nullable: true })
  errorMessage?: string;

  @CreateDateColumn({ name: 'sentAt' })
  sentAt: Date;
}


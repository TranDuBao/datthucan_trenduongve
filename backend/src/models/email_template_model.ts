import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  UpdateDateColumn,
} from 'typeorm';

@Entity({ name: 'email_template' })
export class EmailTemplateModel {
  @PrimaryGeneratedColumn({ name: 'id' })
  id: number;

  // e.g. 'THANK_YOU_ORDER'
  @Column({ name: 'loai', length: 50, unique: true })
  loai: string;

  @Column({ name: 'tieude', length: 255 })
  tieuDe: string;

  @Column({ name: 'noidung', type: 'text' })
  noiDung: string;

  // Whether auto-send on order completion is enabled
  @Column({ name: 'batsend', type: 'boolean', default: true })
  batSend: boolean;

  @UpdateDateColumn({ name: 'ngaycapnhat' })
  ngayCapNhat: Date;
}


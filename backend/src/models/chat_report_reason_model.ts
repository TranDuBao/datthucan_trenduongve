import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
} from 'typeorm';

export type ChatReportReasonType = 'REPORT' | 'COMPLAINT';

@Entity({ name: 'ly_do_bao_cao_chat' })
export class ChatReportReasonModel {
  @PrimaryGeneratedColumn({ name: 'malydo' })
  maLyDo!: number;

  @Column({ name: 'loai', type: 'varchar', length: 20, default: 'REPORT' })
  loai!: ChatReportReasonType;

  @Column({ name: 'noidung', type: 'varchar', length: 255 })
  noiDung!: string;

  @Column({ name: 'thutu', type: 'int', default: 0 })
  thuTu!: number;

  @Column({ name: 'isactive', type: 'boolean', default: true })
  isActive!: boolean;

  @CreateDateColumn({ name: 'ngaytao' })
  ngayTao!: Date;

  @UpdateDateColumn({ name: 'ngaycapnhat' })
  ngayCapNhat!: Date;
}


import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  OneToMany,
  JoinColumn,
  Unique,
} from 'typeorm';
import { KhachHangModel } from './khach_hang_model';
import { CuaHangModel } from './cua_hang_model';
import { TinNhanCuaHangModel } from './tin_nhan_cua_hang_model';

@Entity({ name: 'cuoc_tro_chuyen' })
@Unique('uq_cuoc_tro_chuyen_khach_quan', ['maKhachHang', 'maQuan'])
export class CuocTroChuyenModel {
  @PrimaryGeneratedColumn({ name: 'macuoctrochuyen' })
  maCuocTroChuyen!: number;

  @Column({ name: 'makhachhang' })
  maKhachHang!: number;

  @ManyToOne(() => KhachHangModel, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'makhachhang' })
  khachHang?: KhachHangModel;

  @Column({ name: 'maquan' })
  maQuan!: number;

  @ManyToOne(() => CuaHangModel, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'maquan' })
  cuaHang?: CuaHangModel;

  @Column({ name: 'tinnhancuoi', type: 'text', nullable: true })
  tinNhanCuoi?: string | null;

  @Column({ name: 'thoigiantincuoi', type: 'timestamp', nullable: true })
  thoiGianTinCuoi?: Date | null;

  @Column({ name: 'sotinchuadoc_khach', type: 'int', default: 0 })
  soTinChuaDocKhach!: number;

  @Column({ name: 'sotinchuadoc_quan', type: 'int', default: 0 })
  soTinChuaDocQuan!: number;

  @OneToMany(() => TinNhanCuaHangModel, (msg) => msg.cuocTroChuyen)
  tinNhan?: TinNhanCuaHangModel[];

  @CreateDateColumn({ name: 'ngaytao' })
  ngayTao!: Date;

  @UpdateDateColumn({ name: 'ngaycapnhat' })
  ngayCapNhat!: Date;
}


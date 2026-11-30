import { MigrationInterface, QueryRunner } from 'typeorm';

export class AddDiemKhaDungAndOrderPointsDiscount1710000000006 implements MigrationInterface {
  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE public.khachhang_diem
      ADD COLUMN IF NOT EXISTS diemkhadung INTEGER NOT NULL DEFAULT 0;
    `);
    await queryRunner.query(`
      UPDATE public.khachhang_diem
      SET diemkhadung = tongdiem
      WHERE diemkhadung = 0 AND tongdiem > 0;
    `);
    await queryRunner.query(`
      ALTER TABLE public.donhang
      ADD COLUMN IF NOT EXISTS diemsudung INTEGER NOT NULL DEFAULT 0;
    `);
    await queryRunner.query(`
      ALTER TABLE public.donhang
      ADD COLUMN IF NOT EXISTS tiengiamtudiem DECIMAL(12, 2) NOT NULL DEFAULT 0;
    `);
  }

  public async down(_queryRunner: QueryRunner): Promise<void> {
    // An toàn: không tự động DROP cột
  }
}


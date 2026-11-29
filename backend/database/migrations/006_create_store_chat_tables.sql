-- Migration 006: Create customer-store realtime chat tables
-- Additive and backward-compatible

CREATE TABLE IF NOT EXISTS cuoc_tro_chuyen (
  macuoctrochuyen SERIAL PRIMARY KEY,
  makhachhang INT NOT NULL REFERENCES khachhang(makhachhang) ON DELETE CASCADE,
  maquan INT NOT NULL REFERENCES cuahang(maquan) ON DELETE CASCADE,
  tinnhancuoi TEXT NULL,
  thoigiantincuoi TIMESTAMP NULL,
  sotinchuadoc_khach INT NOT NULL DEFAULT 0,
  sotinchuadoc_quan INT NOT NULL DEFAULT 0,
  ngaytao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  ngaycapnhat TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_cuoc_tro_chuyen_khach_quan UNIQUE (makhachhang, maquan)
);

CREATE INDEX IF NOT EXISTS idx_cuoc_tro_chuyen_khachhang
  ON cuoc_tro_chuyen(makhachhang, ngaycapnhat DESC);

CREATE INDEX IF NOT EXISTS idx_cuoc_tro_chuyen_quan
  ON cuoc_tro_chuyen(maquan, ngaycapnhat DESC);

CREATE TABLE IF NOT EXISTS tin_nhan_cua_hang (
  matinnhan SERIAL PRIMARY KEY,
  macuoctrochuyen INT NOT NULL REFERENCES cuoc_tro_chuyen(macuoctrochuyen) ON DELETE CASCADE,
  mataikhoangui INT NOT NULL REFERENCES taikhoan(mataikhoan) ON DELETE CASCADE,
  vaitrogui VARCHAR(20) NOT NULL DEFAULT 'CUSTOMER',
  noidung TEXT NOT NULL DEFAULT '',
  danhsachanh JSONB NULL DEFAULT '[]'::jsonb,
  madonhang INT NULL REFERENCES donhang(madonhang) ON DELETE SET NULL,
  madatban INT NULL REFERENCES datban(madatban) ON DELETE SET NULL,
  daxem BOOLEAN NOT NULL DEFAULT FALSE,
  thoigianxem TIMESTAMP NULL,
  ngaytao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_tin_nhan_cua_hang_conv_created
  ON tin_nhan_cua_hang(macuoctrochuyen, ngaytao ASC);


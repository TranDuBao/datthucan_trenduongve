-- Chạy SQL này trong Supabase SQL Editor (an toàn, dùng IF NOT EXISTS)
CREATE TABLE IF NOT EXISTS public.khachhang_diem (
  id SERIAL PRIMARY KEY,
  makhachhang INTEGER NOT NULL UNIQUE,
  tongdiem INTEGER NOT NULL DEFAULT 0,
  hangthanhvien VARCHAR(20) NOT NULL DEFAULT 'DONG',
  ngaytao TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ngaycapnhat TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.email_log (
  id SERIAL PRIMARY KEY,
  madonhang INTEGER,
  makhachhang INTEGER,
  email VARCHAR(150) NOT NULL,
  loaimail VARCHAR(50) NOT NULL DEFAULT 'THANK_YOU',
  trangthai VARCHAR(20) NOT NULL DEFAULT 'SUCCESS',
  errormessage TEXT,
  "sentAt" TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_email_log_madonhang_loaimail
  ON public.email_log (madonhang, loaimail);

CREATE TABLE IF NOT EXISTS public.email_template (
  id SERIAL PRIMARY KEY,
  loai VARCHAR(50) NOT NULL UNIQUE,
  tieude VARCHAR(255) NOT NULL,
  noidung TEXT NOT NULL,
  batsend BOOLEAN NOT NULL DEFAULT TRUE,
  ngaycapnhat TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- Chạy SQL này trên Supabase SQL Editor (an toàn, chỉ bổ sung cột mới)
ALTER TABLE public.khachhang_diem
  ADD COLUMN IF NOT EXISTS diemkhadung INTEGER NOT NULL DEFAULT 0;

-- Đồng bộ điểm khả dụng cho khách hàng đã được tích điểm trước đó
UPDATE public.khachhang_diem
SET diemkhadung = tongdiem
WHERE diemkhadung = 0 AND tongdiem > 0;

ALTER TABLE public.donhang
  ADD COLUMN IF NOT EXISTS diemsudung INTEGER NOT NULL DEFAULT 0;

ALTER TABLE public.donhang
  ADD COLUMN IF NOT EXISTS tiengiamtudiem DECIMAL(12, 2) NOT NULL DEFAULT 0;


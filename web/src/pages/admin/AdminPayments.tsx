import React, { useEffect, useState } from 'react';
import { apiFetch } from '../../api/apiClient';
import {
  CreditCard,
  ChevronLeft,
  ChevronRight,
  RotateCcw,
  CheckCircle,
  Store,
  User,
  Clock,
  X,
  UtensilsCrossed,
  Receipt,
  Eye,
} from 'lucide-react';

interface FoodItemSummary {
  tenMonAn: string;
  soLuong: number;
  gia: number;
  img: string | null;
}

const getStatusConfig = (rawStatus?: string): { label: string; bg: string; color: string; border: string } => {
  const s = String(rawStatus || '').trim().toUpperCase();
  if (s === 'THANH_TOAN_THANH_CONG' || s === 'PAID' || s === 'SUCCESS') {
    return { label: 'Đã thanh toán', bg: '#dcfce7', color: '#15803d', border: '#bbf7d0' };
  }
  if (s === 'CHO_THANH_TOAN' || s === 'PENDING') {
    return { label: 'Chờ thanh toán', bg: '#fef3c7', color: '#b45309', border: '#fde68a' };
  }
  if (s === 'CHO_HOAN_TIEN' || s === 'CHO_XU_LY' || s === 'DANG_XU_LY') {
    return { label: 'Chờ hoàn tiền', bg: '#ffedd5', color: '#c2410c', border: '#fed7aa' };
  }
  if (s === 'CHO_KHACH_XAC_NHAN' || s === 'WAITING_CUSTOMER') {
    return { label: 'Chờ khách xác nhận', bg: '#e0f2fe', color: '#0369a1', border: '#bae6fd' };
  }
  if (s === 'DA_HOAN_TIEN' || s === 'HOAN_TIEN_THANH_CONG' || s === 'REFUNDED') {
    return { label: 'Đã hoàn tiền', bg: '#d1fae5', color: '#047857', border: '#a7f3d0' };
  }
  if (s === 'TRANH_CHAP' || s === 'CAN_DUYET_THU_CONG') {
    return { label: 'Khiếu nại / Cần duyệt', bg: '#fee2e2', color: '#b91c1c', border: '#fecaca' };
  }
  if (s === 'DA_HUY' || s === 'CANCELLED' || s === 'THAT_BAI' || s === 'FAILED') {
    return { label: 'Đã hủy / Thất bại', bg: '#f1f5f9', color: '#475569', border: '#cbd5e1' };
  }
  return { label: rawStatus || 'Đang xử lý', bg: '#f1f5f9', color: '#475569', border: '#cbd5e1' };
};

const getMethodBadge = (rawMethod?: string) => {
  const m = String(rawMethod || 'PAYOS').trim().toUpperCase();
  if (m === 'VIETQR') {
    return { label: 'VietQR', bg: '#eff6ff', color: '#1d4ed8', border: '#bfdbfe' };
  }
  if (m === 'COD' || m === 'TIEN_MAT') {
    return { label: 'Tiền mặt', bg: '#f8fafc', color: '#475569', border: '#cbd5e1' };
  }
  return { label: 'PayOS', bg: '#eef2ff', color: '#4338ca', border: '#c7d2fe' };
};

const StatusPill: React.FC<{ status?: string }> = ({ status }) => {
  const cfg = getStatusConfig(status);
  return (
    <span
      style={{
        display: 'inline-flex',
        alignItems: 'center',
        padding: '4px 10px',
        borderRadius: '999px',
        fontSize: '12px',
        fontWeight: 700,
        background: cfg.bg,
        color: cfg.color,
        border: `1px solid ${cfg.border}`,
        whiteSpace: 'nowrap',
      }}
    >
      {cfg.label}
    </span>
  );
};

const DishCell: React.FC<{ img?: string | null; title: string; count: number }> = ({ img, title, count }) => (
  <div style={{ display: 'flex', alignItems: 'center', gap: '12px', minWidth: '200px' }}>
    {img ? (
      <img
        src={img}
        alt={title}
        style={{
          width: '44px',
          height: '44px',
          borderRadius: '10px',
          objectFit: 'cover',
          flexShrink: 0,
          border: '1px solid #e2e8f0',
        }}
      />
    ) : (
      <div
        style={{
          width: '44px',
          height: '44px',
          borderRadius: '10px',
          background: '#fff7ed',
          border: '1px solid #fed7aa',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          color: '#ea580c',
          flexShrink: 0,
        }}
      >
        <UtensilsCrossed size={18} />
      </div>
    )}
    <div style={{ minWidth: 0 }}>
      <div
        style={{
          fontWeight: 700,
          fontSize: '13.5px',
          color: '#0f172a',
          overflow: 'hidden',
          textOverflow: 'ellipsis',
          whiteSpace: 'nowrap',
          maxWidth: '220px',
        }}
      >
        {title}
      </div>
      <div style={{ fontSize: '12px', color: '#64748b', marginTop: '2px' }}>
        {count > 1 ? `Tổng ${count} phần` : `${count || 1} phần`} • Nhấn xem chi tiết
      </div>
    </div>
  </div>
);

export const AdminPayments: React.FC = () => {
  const [activeTab, setActiveTab] = useState<'payments' | 'refunds'>('payments');
  const [data, setData] = useState<any>({ items: [], total: 0, totalPages: 1 });
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState<number>(1);
  const [limit, setLimit] = useState<number>(15);

  const [refunds, setRefunds] = useState<any[]>([]);
  const [refundsLoading, setRefundsLoading] = useState(false);

  const [detailItem, setDetailItem] = useState<any | null>(null);
  const [selectedRefund, setSelectedRefund] = useState<any | null>(null);
  const [refTxId, setRefTxId] = useState('');
  const [refNote, setRefNote] = useState('');
  const [updatingRefund, setUpdatingRefund] = useState(false);

  const fetchPayments = () => {
    setLoading(true);
    apiFetch<any>(`/admin/payments?page=${page}&limit=${limit}`)
      .then((res) => setData(res.data || { items: [], total: 0, totalPages: 1 }))
      .catch((err) => console.error(err))
      .finally(() => setLoading(false));
  };

  const fetchRefunds = () => {
    setRefundsLoading(true);
    apiFetch<any>('/refunds')
      .then((res) => setRefunds(res.data || []))
      .catch((err) => console.error(err))
      .finally(() => setRefundsLoading(false));
  };

  useEffect(() => {
    fetchRefunds();
  }, []);

  useEffect(() => {
    if (activeTab === 'payments') {
      fetchPayments();
    } else {
      fetchRefunds();
    }
  }, [activeTab, page, limit]);

  const formatVND = (amount: number) =>
    new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(amount || 0);

  const handleConfirmRefund = async (refundId: number, status: string) => {
    setUpdatingRefund(true);
    try {
      await apiFetch(`/refunds/${refundId}/status`, {
        method: 'PATCH',
        body: JSON.stringify({
          trangThai: status,
          maGiaoDich: refTxId.trim(),
          ghiChu: refNote.trim(),
        }),
      });
      setSelectedRefund(null);
      setDetailItem(null);
      setRefTxId('');
      setRefNote('');
      fetchRefunds();
      fetchPayments();
    } catch (err: any) {
      alert(err.message || 'Lỗi khi cập nhật trạng thái hoàn tiền');
    } finally {
      setUpdatingRefund(false);
    }
  };

  const normalizeRefund = (r: any) => ({
    kind: 'refund' as const,
    id: r.h_mahoantien || r.maHoanTien,
    amount: Number(r.h_sotienhoan || r.soTienHoan || 0),
    reason: r.h_lydohoan || r.lyDoHoan || 'Không có ghi chú',
    reqBy: r.h_nguoiyeucau || r.nguoiYeuCau,
    status: r.h_trangthaihoantien || r.trangThaiHoanTien,
    bank: r.h_nganhangnhan || r.nganHangNhan,
    acc: r.h_sotaikhoannhan || r.soTaiKhoanNhan,
    accName: r.h_tenchutaikhoannhan || r.tenChuTaiKhoanNhan,
    receiptImg: r.h_anhbienlai || r.anhBienLai,
    bankTxId: r.h_magiaodichnganhang || r.maGiaoDichNganHang,
    time: r.h_thoigianyeucau || r.thoiGianYeuCau,
    tenKhachHang: r.tenKhachHang || 'Khách hàng',
    sdtKhachHang: r.sdtKhachHang || '',
    tenQuan: r.tenQuan || 'Cửa hàng',
    diaChiQuan: r.diaChiQuan || '',
    anhMonDaiDien: r.anhMonDaiDien || null,
    tenMonDaiDien: r.tenMonDaiDien || 'Đơn hàng FoodRoute',
    tongSoMon: r.tongSoMon || 1,
    chiTietMon: (r.chiTietMon || []) as FoodItemSummary[],
    phuongThuc: r.phuongThucThanhToan || 'PAYOS',
  });

  const totalPages = data.totalPages || Math.ceil((data.total || 0) / limit) || 1;
  const startItem = (page - 1) * limit + 1;
  const endItem = Math.min(page * limit, data.total || 0);

  return (
    <div>
      <div className="page-header" style={{ marginBottom: '20px' }}>
        <div>
          <h1 className="page-title">Quản Lý Thanh Toán &amp; Hoàn Tiền</h1>
          <p className="page-subtitle">Theo dõi giao dịch món ăn theo cửa hàng, khách hàng và đối soát hoàn tiền</p>
        </div>
      </div>

      {/* Tabs */}
      <div style={{ display: 'flex', gap: '12px', marginBottom: '20px', borderBottom: '1px solid #e2e8f0', paddingBottom: '10px', flexWrap: 'wrap' }}>
        <button
          onClick={() => { setActiveTab('payments'); setPage(1); }}
          style={{
            padding: '10px 18px',
            borderRadius: '10px',
            border: activeTab === 'payments' ? 'none' : '1px solid #e2e8f0',
            background: activeTab === 'payments' ? '#fc6011' : '#ffffff',
            color: activeTab === 'payments' ? '#ffffff' : '#475569',
            fontWeight: 700,
            fontSize: '14px',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            boxShadow: activeTab === 'payments' ? '0 4px 12px rgba(252, 96, 17, 0.25)' : 'none',
          }}
        >
          <CreditCard size={17} /> Lịch Sử Giao Dịch ({data.total || 0})
        </button>
        <button
          onClick={() => setActiveTab('refunds')}
          style={{
            padding: '10px 18px',
            borderRadius: '10px',
            border: activeTab === 'refunds' ? 'none' : '1px solid #e2e8f0',
            background: activeTab === 'refunds' ? '#fc6011' : '#ffffff',
            color: activeTab === 'refunds' ? '#ffffff' : '#475569',
            fontWeight: 700,
            fontSize: '14px',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            boxShadow: activeTab === 'refunds' ? '0 4px 12px rgba(252, 96, 17, 0.25)' : 'none',
          }}
        >
          <RotateCcw size={17} /> Yêu Cầu Hoàn Tiền ({refunds.length})
        </button>
      </div>

      {activeTab === 'payments' ? (
        <div className="card-table">
          {loading ? (
            <div style={{ textAlign: 'center', padding: '40px' }}><div className="loading-spinner" /></div>
          ) : data.items.length === 0 ? (
            <div className="empty-state">Chưa có lịch sử giao dịch thanh toán nào</div>
          ) : (
            <>
              <table className="data-table">
                <thead>
                  <tr>
                    <th style={{ width: '56px', textAlign: 'center' }}>STT</th>
                    <th>Món Ăn</th>
                    <th>Khách Hàng</th>
                    <th>Cửa Hàng</th>
                    <th>Phương Thức</th>
                    <th>Số Tiền</th>
                    <th>Trạng Thái</th>
                    <th>Thời Gian</th>
                  </tr>
                </thead>
                <tbody>
                  {data.items.map((p: any, idx: number) => {
                    const method = getMethodBadge(p.phuongThuc || p.loaiThanhToan);
                    return (
                      <tr
                        key={p.maThanhToan}
                        onClick={() => setDetailItem({ kind: 'payment', ...p })}
                        style={{ cursor: 'pointer', transition: 'background 0.15s' }}
                        onMouseEnter={(e) => { e.currentTarget.style.background = '#fff7ed'; }}
                        onMouseLeave={(e) => { e.currentTarget.style.background = 'transparent'; }}
                      >
                        <td style={{ textAlign: 'center', fontWeight: 600, color: '#64748b' }}>
                          {(page - 1) * limit + idx + 1}
                        </td>
                        <td>
                          <DishCell
                            img={p.anhMonDaiDien}
                            title={p.tenMonDaiDien || 'Đơn hàng FoodRoute'}
                            count={p.tongSoMon || 1}
                          />
                        </td>
                        <td>
                          <div style={{ fontWeight: 600, color: '#0f172a', fontSize: '13.5px' }}>{p.tenKhachHang || 'Khách hàng'}</div>
                          {p.sdtKhachHang && <div style={{ fontSize: '12px', color: '#64748b' }}>{p.sdtKhachHang}</div>}
                        </td>
                        <td>
                          <div style={{ fontWeight: 600, color: '#334155', fontSize: '13.5px', maxWidth: '210px' }}>
                            {p.tenQuan || 'Cửa hàng'}
                          </div>
                        </td>
                        <td>
                          <span
                            style={{
                              display: 'inline-block',
                              padding: '4px 10px',
                              borderRadius: '8px',
                              fontSize: '12px',
                              fontWeight: 700,
                              background: method.bg,
                              color: method.color,
                              border: `1px solid ${method.border}`,
                            }}
                          >
                            {method.label}
                          </span>
                        </td>
                        <td style={{ fontWeight: 800, color: '#fc6011', whiteSpace: 'nowrap' }}>{formatVND(p.soTien)}</td>
                        <td><StatusPill status={p.trangThai} /></td>
                        <td style={{ fontSize: '12.5px', color: '#64748b', whiteSpace: 'nowrap' }}>
                          {p.ngayThanhToan ? new Date(p.ngayThanhToan).toLocaleString('vi-VN') : 'Mới cập nhật'}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>

              {/* Pagination footer */}
              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '16px 20px',
                  borderTop: '1px solid #e2e8f0',
                  background: '#f8fafc',
                  flexWrap: 'wrap',
                  gap: '12px',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '13px', color: '#64748b' }}>
                  <span>
                    Hiển thị <strong>{data.total > 0 ? startItem : 0}</strong> - <strong>{endItem}</strong> trong <strong>{data.total || 0}</strong> giao dịch
                  </span>
                  <span style={{ margin: '0 4px' }}>•</span>
                  <span>Số dòng:</span>
                  <select
                    value={limit}
                    onChange={(e) => { setLimit(Number(e.target.value)); setPage(1); }}
                    style={{ padding: '4px 8px', borderRadius: '6px', border: '1px solid #cbd5e1', fontSize: '12px', background: '#fff' }}
                  >
                    <option value={10}>10</option>
                    <option value={15}>15</option>
                    <option value={25}>25</option>
                    <option value={50}>50</option>
                  </select>
                </div>

                <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
                  <button
                    className="btn btn-secondary"
                    onClick={() => setPage((p) => Math.max(p - 1, 1))}
                    disabled={page <= 1}
                    style={{ padding: '6px 10px', fontSize: '12px', opacity: page <= 1 ? 0.5 : 1, borderRadius: '7px' }}
                  >
                    <ChevronLeft size={15} />
                  </button>
                  {Array.from({ length: totalPages }, (_, i) => i + 1)
                    .filter((p) => p === 1 || p === totalPages || Math.abs(p - page) <= 2)
                    .map((p, idx, arr) => {
                      const prev = arr[idx - 1];
                      return (
                        <React.Fragment key={p}>
                          {prev && p - prev > 1 && <span style={{ padding: '0 4px', color: '#94a3b8', fontSize: '12px' }}>...</span>}
                          <button
                            onClick={() => setPage(p)}
                            style={{
                              minWidth: '32px',
                              height: '32px',
                              borderRadius: '8px',
                              border: page === p ? 'none' : '1px solid #cbd5e1',
                              background: page === p ? '#fc6011' : '#ffffff',
                              color: page === p ? '#ffffff' : '#334155',
                              fontWeight: page === p ? 700 : 600,
                              fontSize: '13px',
                              cursor: 'pointer',
                            }}
                          >
                            {p}
                          </button>
                        </React.Fragment>
                      );
                    })}
                  <button
                    className="btn btn-secondary"
                    onClick={() => setPage((p) => Math.min(p + 1, totalPages))}
                    disabled={page >= totalPages}
                    style={{ padding: '6px 10px', fontSize: '12px', opacity: page >= totalPages ? 0.5 : 1, borderRadius: '7px' }}
                  >
                    <ChevronRight size={15} />
                  </button>
                </div>
              </div>
            </>
          )}
        </div>
      ) : (
        <div className="card-table">
          {refundsLoading ? (
            <div style={{ textAlign: 'center', padding: '40px' }}><div className="loading-spinner" /></div>
          ) : refunds.length === 0 ? (
            <div className="empty-state">Chưa có yêu cầu hoàn tiền nào</div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th style={{ width: '56px', textAlign: 'center' }}>STT</th>
                  <th>Món Ăn</th>
                  <th>Người Hoàn Tiền</th>
                  <th>Cửa Hàng</th>
                  <th>Số Tiền Hoàn</th>
                  <th>Trạng Thái</th>
                  <th>Thời Gian Yêu Cầu</th>
                  <th style={{ textAlign: 'center' }}>Thao Tác</th>
                </tr>
              </thead>
              <tbody>
                {refunds.map((raw: any, idx: number) => {
                  const r = normalizeRefund(raw);
                  const isDone = r.status === 'HOAN_TIEN_THANH_CONG' || r.status === 'DA_HOAN_TIEN';
                  return (
                    <tr
                      key={r.id}
                      onClick={() => setDetailItem(r)}
                      style={{ cursor: 'pointer', transition: 'background 0.15s' }}
                      onMouseEnter={(e) => { e.currentTarget.style.background = '#fff7ed'; }}
                      onMouseLeave={(e) => { e.currentTarget.style.background = 'transparent'; }}
                    >
                      <td style={{ textAlign: 'center', fontWeight: 600, color: '#64748b' }}>{idx + 1}</td>
                      <td>
                        <DishCell img={r.anhMonDaiDien} title={r.tenMonDaiDien} count={r.tongSoMon} />
                      </td>
                      <td>
                        <div style={{ fontWeight: 600, color: '#0f172a', fontSize: '13.5px' }}>{r.tenKhachHang}</div>
                        <div style={{ fontSize: '11.5px', color: '#64748b', marginTop: '2px' }}>
                          {r.reqBy === 'KHACH_HANG' ? 'Khách hàng yêu cầu' : 'Cửa hàng hoàn trả'}
                        </div>
                      </td>
                      <td>
                        <div style={{ fontWeight: 600, color: '#334155', fontSize: '13.5px', maxWidth: '200px' }}>{r.tenQuan}</div>
                      </td>
                      <td style={{ fontWeight: 800, color: '#dc2626', whiteSpace: 'nowrap' }}>{formatVND(r.amount)}</td>
                      <td><StatusPill status={r.status} /></td>
                      <td style={{ fontSize: '12.5px', color: '#64748b', whiteSpace: 'nowrap' }}>
                        {r.time ? new Date(r.time).toLocaleString('vi-VN') : '—'}
                      </td>
                      <td style={{ textAlign: 'center' }} onClick={(e) => e.stopPropagation()}>
                        {!isDone ? (
                          <button
                            onClick={() => setSelectedRefund(r)}
                            style={{
                              background: '#10b981',
                              color: '#fff',
                              border: 'none',
                              borderRadius: '8px',
                              padding: '6px 12px',
                              fontSize: '12px',
                              fontWeight: 700,
                              cursor: 'pointer',
                              whiteSpace: 'nowrap',
                            }}
                          >
                            Xác Nhận Đã Hoàn
                          </button>
                        ) : (
                          <span style={{ color: '#059669', fontSize: '12px', fontWeight: 700, display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
                            <CheckCircle size={14} /> Hoàn tất
                          </span>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          )}
        </div>
      )}

      {/* Modal Xem Chi Tiết Giao Dịch / Hoàn Tiền */}
      {detailItem && (
        <div
          onClick={() => setDetailItem(null)}
          style={{
            position: 'fixed',
            inset: 0,
            background: 'rgba(15, 23, 42, 0.55)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 9998,
            padding: '16px',
          }}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            style={{
              background: '#fff',
              borderRadius: '18px',
              maxWidth: '600px',
              width: '100%',
              maxHeight: '88vh',
              overflowY: 'auto',
              boxShadow: '0 25px 50px -12px rgba(0,0,0,0.25)',
            }}
          >
            {/* Header */}
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '18px 22px', borderBottom: '1px solid #e2e8f0' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                <div style={{ width: '36px', height: '36px', borderRadius: '10px', background: '#fff7ed', color: '#fc6011', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  {detailItem.kind === 'refund' ? <RotateCcw size={18} /> : <Receipt size={18} />}
                </div>
                <div>
                  <h3 style={{ margin: 0, fontSize: '17px', fontWeight: 800, color: '#0f172a' }}>
                    {detailItem.kind === 'refund' ? 'Chi Tiết Yêu Cầu Hoàn Tiền' : 'Chi Tiết Giao Dịch Thanh Toán'}
                  </h3>
                  <div style={{ fontSize: '12px', color: '#64748b', marginTop: '2px', display: 'flex', alignItems: 'center', gap: '6px' }}>
                    <Clock size={12} />
                    {detailItem.kind === 'refund'
                      ? (detailItem.time ? new Date(detailItem.time).toLocaleString('vi-VN') : '—')
                      : (detailItem.ngayThanhToan ? new Date(detailItem.ngayThanhToan).toLocaleString('vi-VN') : 'Mới cập nhật')}
                  </div>
                </div>
              </div>
              <button onClick={() => setDetailItem(null)} style={{ background: '#f1f5f9', border: 'none', borderRadius: '8px', padding: '6px', cursor: 'pointer', color: '#475569' }}>
                <X size={18} />
              </button>
            </div>

            {/* Body */}
            <div style={{ padding: '20px 22px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {/* Info grid */}
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px' }}>
                <div style={{ padding: '12px 14px', borderRadius: '12px', background: '#f8fafc', border: '1px solid #e2e8f0' }}>
                  <div style={{ fontSize: '11.5px', color: '#64748b', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '6px', marginBottom: '4px' }}>
                    <User size={13} /> {detailItem.kind === 'refund' ? 'Người Nhận Hoàn Tiền' : 'Khách Hàng'}
                  </div>
                  <div style={{ fontWeight: 700, fontSize: '14px', color: '#0f172a' }}>{detailItem.tenKhachHang}</div>
                  {detailItem.sdtKhachHang && <div style={{ fontSize: '12px', color: '#64748b', marginTop: '2px' }}>{detailItem.sdtKhachHang}</div>}
                </div>
                <div style={{ padding: '12px 14px', borderRadius: '12px', background: '#f8fafc', border: '1px solid #e2e8f0' }}>
                  <div style={{ fontSize: '11.5px', color: '#64748b', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '6px', marginBottom: '4px' }}>
                    <Store size={13} /> Cửa Hàng
                  </div>
                  <div style={{ fontWeight: 700, fontSize: '14px', color: '#0f172a' }}>{detailItem.tenQuan}</div>
                  {detailItem.diaChiQuan && <div style={{ fontSize: '12px', color: '#64748b', marginTop: '2px' }}>{detailItem.diaChiQuan}</div>}
                </div>
              </div>

              {/* Dishes List */}
              <div style={{ border: '1px solid #e2e8f0', borderRadius: '12px', overflow: 'hidden' }}>
                <div style={{ padding: '10px 14px', background: '#f8fafc', borderBottom: '1px solid #e2e8f0', fontSize: '12.5px', fontWeight: 700, color: '#334155' }}>
                  Danh sách món ăn ({detailItem.tongSoMon || detailItem.chiTietMon?.length || 0} phần)
                </div>
                <div style={{ padding: '10px 14px', display: 'flex', flexDirection: 'column', gap: '10px' }}>
                  {(detailItem.chiTietMon || []).length === 0 ? (
                    <div style={{ fontSize: '13px', color: '#64748b' }}>{detailItem.tenMonDaiDien}</div>
                  ) : (
                    detailItem.chiTietMon.map((m: FoodItemSummary, i: number) => (
                      <div key={i} style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: '12px' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          {m.img ? (
                            <img src={m.img} alt={m.tenMonAn} style={{ width: '40px', height: '40px', borderRadius: '8px', objectFit: 'cover', border: '1px solid #e2e8f0' }} />
                          ) : (
                            <div style={{ width: '40px', height: '40px', borderRadius: '8px', background: '#fff7ed', color: '#ea580c', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                              <UtensilsCrossed size={16} />
                            </div>
                          )}
                          <div>
                            <div style={{ fontWeight: 600, fontSize: '13.5px', color: '#0f172a' }}>{m.tenMonAn}</div>
                            <div style={{ fontSize: '12px', color: '#64748b' }}>Số lượng: x{m.soLuong}</div>
                          </div>
                        </div>
                        <div style={{ fontWeight: 700, fontSize: '13.5px', color: '#334155' }}>{formatVND(m.gia * m.soLuong)}</div>
                      </div>
                    ))
                  )}
                </div>
              </div>

              {/* Payment & Status Summary */}
              <div style={{ padding: '14px', borderRadius: '12px', background: '#fff7ed', border: '1px solid #fed7aa', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
                <div>
                  <div style={{ fontSize: '12px', color: '#9a3412', fontWeight: 600 }}>
                    {detailItem.kind === 'refund' ? 'Số tiền hoàn trả' : 'Tổng tiền giao dịch'} ({getMethodBadge(detailItem.phuongThuc).label})
                  </div>
                  <div style={{ fontSize: '20px', fontWeight: 800, color: detailItem.kind === 'refund' ? '#dc2626' : '#fc6011' }}>
                    {formatVND(detailItem.kind === 'refund' ? detailItem.amount : detailItem.soTien)}
                  </div>
                </div>
                <StatusPill status={detailItem.kind === 'refund' ? detailItem.status : detailItem.trangThai} />
              </div>

              {/* Extra Refund Info */}
              {detailItem.kind === 'refund' && (
                <div style={{ padding: '14px', borderRadius: '12px', background: '#f8fafc', border: '1px solid #e2e8f0', fontSize: '13px', display: 'flex', flexDirection: 'column', gap: '8px' }}>
                  <div><strong>Lý do hủy / hoàn:</strong> {detailItem.reason}</div>
                  <div>
                    <strong>Tài khoản nhận hoàn:</strong>{' '}
                    {detailItem.acc ? `${detailItem.bank || ''} - ${detailItem.acc}${detailItem.accName ? ` (${detailItem.accName})` : ''}` : 'Chờ khách cập nhật'}
                  </div>
                  {detailItem.bankTxId && <div><strong>Mã giao dịch ngân hàng:</strong> {detailItem.bankTxId}</div>}
                  {detailItem.receiptImg && (
                    <div>
                      <strong>Ảnh biên lai hoàn tiền:</strong>
                      <div style={{ marginTop: '8px' }}>
                        <a href={detailItem.receiptImg} target="_blank" rel="noreferrer" style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', color: '#2563eb', fontWeight: 600, marginBottom: '6px' }}>
                          <Eye size={14} /> Mở ảnh kích thước đầy đủ
                        </a>
                        <img src={detailItem.receiptImg} alt="Biên lai hoàn tiền" style={{ width: '100%', maxHeight: '220px', objectFit: 'contain', borderRadius: '10px', border: '1px solid #cbd5e1', background: '#fff' }} />
                      </div>
                    </div>
                  )}
                </div>
              )}

              {/* Footer Actions */}
              <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', paddingTop: '6px' }}>
                {detailItem.kind === 'refund' && detailItem.status !== 'HOAN_TIEN_THANH_CONG' && detailItem.status !== 'DA_HOAN_TIEN' && (
                  <button
                    onClick={() => setSelectedRefund(detailItem)}
                    style={{ padding: '9px 18px', borderRadius: '10px', background: '#10b981', color: '#fff', fontWeight: 700, border: 'none', cursor: 'pointer' }}
                  >
                    Xác Nhận Đã Hoàn Tiền
                  </button>
                )}
                <button
                  onClick={() => setDetailItem(null)}
                  style={{ padding: '9px 18px', borderRadius: '10px', background: '#e2e8f0', color: '#334155', fontWeight: 700, border: 'none', cursor: 'pointer' }}
                >
                  Đóng
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Modal Xác Nhận Đã Hoàn Tiền */}
      {selectedRefund && (
        <div
          style={{
            position: 'fixed',
            inset: 0,
            background: 'rgba(0,0,0,0.5)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 9999,
          }}
        >
          <div
            style={{
              background: '#fff',
              borderRadius: '16px',
              padding: '24px',
              maxWidth: '460px',
              width: '90%',
              boxShadow: '0 20px 25px -5px rgba(0,0,0,0.1)',
            }}
          >
            <h3 style={{ fontSize: '18px', fontWeight: 700, marginBottom: '12px', color: '#0f172a' }}>
              Xác Nhận Đã Chuyển Tiền Hoàn
            </h3>
            <p style={{ fontSize: '13px', color: '#64748b', marginBottom: '16px' }}>
              Xác nhận đã chuyển khoản hoàn lại số tiền <strong>{formatVND(selectedRefund.amount)}</strong> cho khách hàng <strong>{selectedRefund.tenKhachHang}</strong> ({selectedRefund.tenQuan}).
            </p>

            <div style={{ marginBottom: '14px' }}>
              <label style={{ display: 'block', fontSize: '12px', fontWeight: 700, color: '#334155', marginBottom: '6px' }}>
                Mã tham chiếu ngân hàng / FT (Nếu có):
              </label>
              <input
                type="text"
                className="form-control"
                value={refTxId}
                onChange={(e) => setRefTxId(e.target.value)}
                placeholder="Ví dụ: FT260192847291..."
                style={{ width: '100%', padding: '8px 12px', borderRadius: '8px', border: '1px solid #cbd5e1' }}
              />
            </div>

            <div style={{ marginBottom: '20px' }}>
              <label style={{ display: 'block', fontSize: '12px', fontWeight: 700, color: '#334155', marginBottom: '6px' }}>
                Ghi chú đối soát:
              </label>
              <textarea
                className="form-control"
                rows={2}
                value={refNote}
                onChange={(e) => setRefNote(e.target.value)}
                placeholder="Ví dụ: Đã chuyển khoản qua app ngân hàng lúc 13:00..."
                style={{ width: '100%', padding: '8px 12px', borderRadius: '8px', border: '1px solid #cbd5e1', fontSize: '13px' }}
              />
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px' }}>
              <button
                type="button"
                className="btn btn-secondary"
                onClick={() => setSelectedRefund(null)}
                disabled={updatingRefund}
                style={{ padding: '8px 16px', borderRadius: '8px' }}
              >
                Hủy bỏ
              </button>
              <button
                type="button"
                className="btn btn-primary"
                onClick={() => handleConfirmRefund(selectedRefund.id, 'HOAN_TIEN_THANH_CONG')}
                disabled={updatingRefund}
                style={{ padding: '8px 16px', borderRadius: '8px', background: '#10b981', color: '#fff', fontWeight: 700, border: 'none' }}
              >
                {updatingRefund ? 'Đang cập nhật...' : 'Xác Nhận Đã Hoàn Tiền'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

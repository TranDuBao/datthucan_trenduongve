import React, { useEffect, useState } from 'react';
import { Flag, Plus, Edit2, Eye, EyeOff, Trash2, X } from 'lucide-react';
import { apiFetch } from '../../../api/apiClient';

interface ChatReportReason {
  maLyDo: number;
  loai: 'REPORT' | 'COMPLAINT';
  noiDung: string;
  thuTu: number;
  isActive: boolean;
}

export const SupportChatReasonsTab: React.FC = () => {
  const [items, setItems] = useState<ChatReportReason[]>([]);
  const [filterType, setFilterType] = useState<'ALL' | 'REPORT' | 'COMPLAINT'>('ALL');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<ChatReportReason | null>(null);
  const [formType, setFormType] = useState<'REPORT' | 'COMPLAINT'>('REPORT');
  const [formText, setFormText] = useState('');
  const [formOrder, setFormOrder] = useState(0);
  const [formActive, setFormActive] = useState(true);
  const [saving, setSaving] = useState(false);

  const loadReasons = async () => {
    setLoading(true);
    setError(null);
    try {
      const res = await apiFetch<ChatReportReason[]>('/admin/chat-report-reasons');
      setItems(Array.isArray(res.data) ? res.data : []);
    } catch (err: any) {
      setError(err.message || 'Không thể tải danh sách lý do');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadReasons();
  }, []);

  const openCreate = () => {
    setEditing(null);
    setFormType(filterType === 'COMPLAINT' ? 'COMPLAINT' : 'REPORT');
    setFormText('');
    setFormOrder(items.length + 1);
    setFormActive(true);
    setModalOpen(true);
  };

  const openEdit = (item: ChatReportReason) => {
    setEditing(item);
    setFormType(item.loai);
    setFormText(item.noiDung);
    setFormOrder(item.thuTu);
    setFormActive(item.isActive);
    setModalOpen(true);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!formText.trim() || saving) return;
    setSaving(true);
    setError(null);
    try {
      if (editing) {
        await apiFetch(`/admin/chat-report-reasons/${editing.maLyDo}`, {
          method: 'PUT',
          body: JSON.stringify({
            loai: formType,
            noiDung: formText.trim(),
            thuTu: Number(formOrder) || 0,
            isActive: formActive,
          }),
        });
      } else {
        await apiFetch('/admin/chat-report-reasons', {
          method: 'POST',
          body: JSON.stringify({
            loai: formType,
            noiDung: formText.trim(),
            thuTu: Number(formOrder) || 0,
            isActive: formActive,
          }),
        });
      }
      setModalOpen(false);
      loadReasons();
    } catch (err: any) {
      setError(err.message || 'Không thể lưu lý do');
    } finally {
      setSaving(false);
    }
  };

  const handleToggle = async (item: ChatReportReason) => {
    try {
      await apiFetch(`/admin/chat-report-reasons/${item.maLyDo}/toggle`, { method: 'PATCH' });
      setItems((prev) =>
        prev.map((x) => (x.maLyDo === item.maLyDo ? { ...x, isActive: !x.isActive } : x))
      );
    } catch (err: any) {
      setError(err.message || 'Lỗi đổi trạng thái');
    }
  };

  const handleDelete = async (item: ChatReportReason) => {
    if (!window.confirm(`Xóa lý do "${item.noiDung}"?`)) return;
    try {
      await apiFetch(`/admin/chat-report-reasons/${item.maLyDo}`, { method: 'DELETE' });
      setItems((prev) => prev.filter((x) => x.maLyDo !== item.maLyDo));
    } catch (err: any) {
      setError(err.message || 'Không thể xóa lý do');
    }
  };

  const filtered =
    filterType === 'ALL' ? items : items.filter((item) => item.loai === filterType);

  return (
    <div
      style={{
        backgroundColor: '#fff',
        borderRadius: '14px',
        padding: '20px',
        border: '1px solid #e2e8f0',
      }}
    >
      <div
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          flexWrap: 'wrap',
          gap: '12px',
          marginBottom: '16px',
        }}
      >
        <div>
          <h2 style={{ margin: 0, fontSize: '18px', fontWeight: 700, color: '#0f172a' }}>
            Lý Do Báo Cáo & Khiếu Nại Chat
          </h2>
          <p style={{ margin: '4px 0 0', fontSize: '13px', color: '#64748b' }}>
            Thêm, chỉnh sửa hoặc ẩn/hiện các tùy chọn lý do hiển thị trên ứng dụng Mobile.
          </p>
        </div>

        <div style={{ display: 'flex', gap: '8px', alignItems: 'center', flexWrap: 'wrap' }}>
          {(['ALL', 'REPORT', 'COMPLAINT'] as const).map((key) => {
            const active = filterType === key;
            const label =
              key === 'ALL' ? 'Tất cả' : key === 'REPORT' ? 'Báo cáo / Tố cáo' : 'Khiếu nại';
            return (
              <button
                key={key}
                onClick={() => setFilterType(key)}
                style={{
                  padding: '7px 12px',
                  borderRadius: '8px',
                  border: active ? '1px solid #fc6011' : '1px solid #e2e8f0',
                  background: active ? '#fff7ed' : '#fff',
                  color: active ? '#fc6011' : '#475569',
                  fontSize: '13px',
                  fontWeight: 600,
                  cursor: 'pointer',
                }}
              >
                {label}
              </button>
            );
          })}
          <button
            onClick={openCreate}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              padding: '8px 14px',
              borderRadius: '8px',
              border: 'none',
              background: '#fc6011',
              color: '#fff',
              fontSize: '13px',
              fontWeight: 600,
              cursor: 'pointer',
            }}
          >
            <Plus size={16} />
            <span>Thêm lý do</span>
          </button>
        </div>
      </div>

      {error && (
        <div
          style={{
            marginBottom: '12px',
            padding: '10px 14px',
            borderRadius: '8px',
            background: '#fef2f2',
            color: '#b91c1c',
            fontSize: '13px',
          }}
        >
          {error}
        </div>
      )}

      {loading ? (
        <div style={{ padding: '24px', textAlign: 'center', color: '#64748b' }}>Đang tải...</div>
      ) : filtered.length === 0 ? (
        <div style={{ padding: '36px', textAlign: 'center', color: '#64748b', fontSize: '14px' }}>
          <Flag size={32} style={{ margin: '0 auto 8px', opacity: 0.4 }} />
          <div>Chưa có lý do nào trong mục này. Nhấn "Thêm lý do" để tạo mới.</div>
        </div>
      ) : (
        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '13.5px' }}>
            <thead>
              <tr style={{ borderBottom: '1px solid #e2e8f0', textAlign: 'left', color: '#64748b' }}>
                <th style={{ padding: '10px 12px' }}>Thứ tự</th>
                <th style={{ padding: '10px 12px' }}>Loại</th>
                <th style={{ padding: '10px 12px' }}>Nội dung lý do</th>
                <th style={{ padding: '10px 12px' }}>Trạng thái</th>
                <th style={{ padding: '10px 12px', textAlign: 'right' }}>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((item) => (
                <tr key={item.maLyDo} style={{ borderBottom: '1px solid #f1f5f9' }}>
                  <td style={{ padding: '12px', fontWeight: 600 }}>{item.thuTu}</td>
                  <td style={{ padding: '12px' }}>
                    <span
                      style={{
                        padding: '3px 9px',
                        borderRadius: '999px',
                        fontSize: '11.5px',
                        fontWeight: 600,
                        background: item.loai === 'REPORT' ? '#fef2f2' : '#fff7ed',
                        color: item.loai === 'REPORT' ? '#dc2626' : '#ea580c',
                      }}
                    >
                      {item.loai === 'REPORT' ? 'Báo cáo / Tố cáo' : 'Khiếu nại'}
                    </span>
                  </td>
                  <td style={{ padding: '12px', color: item.isActive ? '#0f172a' : '#94a3b8' }}>
                    {item.noiDung}
                  </td>
                  <td style={{ padding: '12px' }}>
                    <span
                      style={{
                        padding: '3px 9px',
                        borderRadius: '999px',
                        fontSize: '11.5px',
                        fontWeight: 600,
                        background: item.isActive ? '#ecfdf5' : '#f1f5f9',
                        color: item.isActive ? '#059669' : '#64748b',
                      }}
                    >
                      {item.isActive ? 'Đang hiển thị' : 'Đang ẩn'}
                    </span>
                  </td>
                  <td style={{ padding: '12px', textAlign: 'right' }}>
                    <div style={{ display: 'inline-flex', gap: '6px' }}>
                      <button
                        onClick={() => handleToggle(item)}
                        title={item.isActive ? 'Ẩn lý do này' : 'Hiển thị lý do này'}
                        style={{
                          padding: '6px 8px',
                          borderRadius: '8px',
                          border: '1px solid #e2e8f0',
                          background: '#fff',
                          cursor: 'pointer',
                          color: item.isActive ? '#64748b' : '#059669',
                        }}
                      >
                        {item.isActive ? <EyeOff size={15} /> : <Eye size={15} />}
                      </button>
                      <button
                        onClick={() => openEdit(item)}
                        title="Chỉnh sửa"
                        style={{
                          padding: '6px 8px',
                          borderRadius: '8px',
                          border: '1px solid #e2e8f0',
                          background: '#fff',
                          cursor: 'pointer',
                          color: '#0284c7',
                        }}
                      >
                        <Edit2 size={15} />
                      </button>
                      <button
                        onClick={() => handleDelete(item)}
                        title="Xóa"
                        style={{
                          padding: '6px 8px',
                          borderRadius: '8px',
                          border: '1px solid #e2e8f0',
                          background: '#fff',
                          cursor: 'pointer',
                          color: '#dc2626',
                        }}
                      >
                        <Trash2 size={15} />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {modalOpen && (
        <div
          style={{
            position: 'fixed',
            inset: 0,
            background: 'rgba(15, 23, 42, 0.45)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 1000,
            padding: '16px',
          }}
        >
          <form
            onSubmit={handleSave}
            style={{
              width: '100%',
              maxWidth: '460px',
              background: '#fff',
              borderRadius: '14px',
              padding: '20px',
              boxShadow: '0 20px 40px rgba(0,0,0,0.15)',
            }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '14px' }}>
              <h3 style={{ margin: 0, fontSize: '16px', fontWeight: 700 }}>
                {editing ? 'Chỉnh sửa lý do' : 'Thêm lý do mới'}
              </h3>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                style={{ background: 'none', border: 'none', cursor: 'pointer', color: '#64748b' }}
              >
                <X size={18} />
              </button>
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
              <div>
                <label style={{ display: 'block', fontSize: '13px', fontWeight: 600, marginBottom: '4px' }}>
                  Loại
                </label>
                <select
                  value={formType}
                  onChange={(e) => setFormType(e.target.value as 'REPORT' | 'COMPLAINT')}
                  style={{ width: '100%', padding: '9px 12px', borderRadius: '8px', border: '1px solid #cbd5e1' }}
                >
                  <option value="REPORT">Báo cáo / Tố cáo vi phạm</option>
                  <option value="COMPLAINT">Khiếu nại đơn hàng / Cửa hàng</option>
                </select>
              </div>

              <div>
                <label style={{ display: 'block', fontSize: '13px', fontWeight: 600, marginBottom: '4px' }}>
                  Nội dung lý do
                </label>
                <input
                  type="text"
                  required
                  value={formText}
                  onChange={(e) => setFormText(e.target.value)}
                  placeholder="Nhập nội dung lý do..."
                  style={{ width: '100%', padding: '9px 12px', borderRadius: '8px', border: '1px solid #cbd5e1', boxSizing: 'border-box' }}
                />
              </div>

              <div style={{ display: 'flex', gap: '12px', alignItems: 'center' }}>
                <div style={{ flex: 1 }}>
                  <label style={{ display: 'block', fontSize: '13px', fontWeight: 600, marginBottom: '4px' }}>
                    Thứ tự hiển thị
                  </label>
                  <input
                    type="number"
                    value={formOrder}
                    onChange={(e) => setFormOrder(Number(e.target.value))}
                    style={{ width: '100%', padding: '9px 12px', borderRadius: '8px', border: '1px solid #cbd5e1', boxSizing: 'border-box' }}
                  />
                </div>
                <label style={{ display: 'flex', alignItems: 'center', gap: '8px', marginTop: '18px', fontSize: '13px', fontWeight: 600 }}>
                  <input
                    type="checkbox"
                    checked={formActive}
                    onChange={(e) => setFormActive(e.target.checked)}
                  />
                  <span>Hiển thị</span>
                </label>
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '8px', marginTop: '18px' }}>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                style={{
                  padding: '8px 14px',
                  borderRadius: '8px',
                  border: '1px solid #cbd5e1',
                  background: '#fff',
                  cursor: 'pointer',
                  fontWeight: 600,
                }}
              >
                Hủy
              </button>
              <button
                type="submit"
                disabled={saving}
                style={{
                  padding: '8px 16px',
                  borderRadius: '8px',
                  border: 'none',
                  background: '#fc6011',
                  color: '#fff',
                  cursor: 'pointer',
                  fontWeight: 600,
                }}
              >
                {saving ? 'Đang lưu...' : 'Lưu'}
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};


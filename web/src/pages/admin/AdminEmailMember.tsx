import React, { useEffect, useMemo, useState } from 'react';
import { apiFetch } from '../../api/apiClient';
import { getImageUrl, handleImageError, isValidImageUrl } from '../../utils/imageUtils';
import { MetricCard } from '../../components/MetricCard';
import { UnderlineTabs } from '../../components/UnderlineTabs';
import { Modal } from '../../components/Modal';
import { NotificationModal } from '../../components/NotificationModal';
import {
  DEFAULT_TEMPLATE_FIELDS,
  EmailTemplateFields,
  buildHtmlFromFields,
  parseHtmlToFields,
} from '../../utils/emailTemplateBuilder';
import {
  Mail,
  CheckCircle2,
  XCircle,
  Calendar,
  Award,
  FileText,
  History,
  Eye,
  Save,
  RotateCcw,
  RefreshCw,
  Plus,
  Sparkles,
} from 'lucide-react';

type TabKey = 'overview' | 'template' | 'customers' | 'logs';
type MemberTier = 'DONG' | 'BAC' | 'VANG' | 'KIM_CUONG';

const TIER_META: Record<
  MemberTier,
  { label: string; emoji: string; color: string; bg: string; border: string; threshold: string }
> = {
  DONG: {
    label: 'Đồng',
    emoji: '🥉',
    color: '#9a3412',
    bg: '#fff7ed',
    border: '#fed7aa',
    threshold: '0+ điểm',
  },
  BAC: {
    label: 'Bạc',
    emoji: '🥈',
    color: '#334155',
    bg: '#f8fafc',
    border: '#cbd5e1',
    threshold: '500+ điểm',
  },
  VANG: {
    label: 'Vàng',
    emoji: '🥇',
    color: '#a16207',
    bg: '#fefce8',
    border: '#fde047',
    threshold: '2.000+ điểm',
  },
  KIM_CUONG: {
    label: 'Kim Cương',
    emoji: '💎',
    color: '#0369a1',
    bg: '#f0f9ff',
    border: '#7dd3fc',
    threshold: '5.000+ điểm',
  },
};

const TEMPLATE_VARIABLES = [
  { token: '{{tenKhachHang}}', desc: 'Tên khách' },
  { token: '{{tenSanPham}}', desc: 'Tên sản phẩm' },
  { token: '{{maDonHang}}', desc: 'Mã đơn' },
  { token: '{{tenQuan}}', desc: 'Tên quán' },
  { token: '{{tongTien}}', desc: 'Tổng tiền' },
  { token: '{{diemCong}}', desc: 'Điểm cộng' },
  { token: '{{tongDiem}}', desc: 'Tổng điểm' },
  { token: '{{hangThanhVien}}', desc: 'Hạng TV' },
];

const inputStyle: React.CSSProperties = {
  width: '100%',
  padding: '10px 14px',
  borderRadius: '10px',
  border: '1px solid #cbd5e1',
  backgroundColor: '#f8fafc',
  fontSize: '14px',
  color: '#0f172a',
  outline: 'none',
  transition: 'border-color 0.15s ease, box-shadow 0.15s ease',
};

const pillBtnStyle = (active: boolean): React.CSSProperties => ({
  display: 'inline-flex',
  alignItems: 'center',
  gap: '6px',
  padding: '7px 14px',
  borderRadius: '999px',
  fontSize: '13px',
  fontWeight: active ? 700 : 600,
  border: active ? '1px solid #fc6011' : '1px solid #e2e8f0',
  backgroundColor: active ? '#fff4ee' : '#ffffff',
  color: active ? '#fc6011' : '#475569',
  cursor: 'pointer',
  transition: 'all 0.15s ease',
});

export const AdminEmailMember: React.FC = () => {
  const [activeTab, setActiveTab] = useState<TabKey>('overview');

  // Stats
  const [stats, setStats] = useState({ total: 0, success: 0, failed: 0, todayTotal: 0 });
  const [loadingStats, setLoadingStats] = useState(true);
  const [backfilling, setBackfilling] = useState(false);

  // Template
  const [tieuDe, setTieuDe] = useState('');
  const [tplFields, setTplFields] = useState<EmailTemplateFields>({ ...DEFAULT_TEMPLATE_FIELDS });
  const [activeField, setActiveField] = useState<'tieuDe' | keyof EmailTemplateFields>('introText');
  const [batSend, setBatSend] = useState(true);
  const [savingTemplate, setSavingTemplate] = useState(false);
  const [previewOpen, setPreviewOpen] = useState(false);
  const [previewHtml, setPreviewHtml] = useState('');
  const [previewSubject, setPreviewSubject] = useState('');

  // Customers
  const [tierFilter, setTierFilter] = useState<string>('');
  const [custPage, setCustPage] = useState(1);
  const [customers, setCustomers] = useState<any[]>([]);
  const [custTotal, setCustTotal] = useState(0);
  const [loadingCust, setLoadingCust] = useState(false);

  // Logs
  const [logFilter, setLogFilter] = useState<string>('');
  const [logPage, setLogPage] = useState(1);
  const [logs, setLogs] = useState<any[]>([]);
  const [logTotal, setLogTotal] = useState(0);
  const [loadingLogs, setLoadingLogs] = useState(false);

  const [notify, setNotify] = useState<{
    isOpen: boolean;
    type: 'success' | 'error' | 'warning' | 'info';
    title: string;
    message: string;
  }>({ isOpen: false, type: 'info', title: '', message: '' });

  const showNotify = (type: 'success' | 'error' | 'warning' | 'info', title: string, message: string) => {
    setNotify({ isOpen: true, type, title, message });
  };

  const fetchStats = () => {
    setLoadingStats(true);
    apiFetch<any>('/member/stats')
      .then((res) => {
        if (res.data) setStats(res.data);
      })
      .catch((err) => console.error('Lỗi tải thống kê email:', err))
      .finally(() => setLoadingStats(false));
  };

  const fetchTemplate = () => {
    apiFetch<any>('/member/template')
      .then((res) => {
        const d = res.data;
        if (d) {
          setTieuDe(d.tieuDe || '');
          setTplFields(parseHtmlToFields(d.noiDung || ''));
          setBatSend(Boolean(d.batSend));
        }
      })
      .catch((err) => showNotify('error', 'Lỗi', err.message || 'Không tải được mẫu email'));
  };

  const fetchCustomers = () => {
    setLoadingCust(true);
    const params = new URLSearchParams({ page: String(custPage), limit: '20' });
    if (tierFilter) params.set('hang', tierFilter);
    apiFetch<any>(`/member/customers?${params.toString()}`)
      .then((res) => {
        setCustomers(res.items || []);
        setCustTotal(res.total || 0);
      })
      .catch((err) => console.error('Lỗi tải danh sách thành viên:', err))
      .finally(() => setLoadingCust(false));
  };

  const fetchLogs = () => {
    setLoadingLogs(true);
    const params = new URLSearchParams({ page: String(logPage), limit: '20' });
    if (logFilter) params.set('trangThai', logFilter);
    apiFetch<any>(`/member/email-logs?${params.toString()}`)
      .then((res) => {
        setLogs(res.logs || []);
        setLogTotal(res.total || 0);
      })
      .catch((err) => console.error('Lỗi tải log gửi mail:', err))
      .finally(() => setLoadingLogs(false));
  };

  useEffect(() => {
    fetchStats();
    fetchTemplate();
  }, []);

  useEffect(() => {
    if (activeTab === 'customers') fetchCustomers();
  }, [activeTab, tierFilter, custPage]);

  useEffect(() => {
    if (activeTab === 'logs') fetchLogs();
  }, [activeTab, logFilter, logPage]);

  const compiledHtml = useMemo(() => buildHtmlFromFields(tplFields), [tplFields]);

  // Live local preview rendered instantly when editing
  const livePreview = useMemo(() => {
    const sampleVars: Record<string, string> = {
      tenKhachHang: 'Nguyễn Văn A',
      tenSanPham: 'Trà Đào Cam Sả (x1), Bánh Mì (x2)',
      maDonHang: 'DH-999',
      tenQuan: 'Quán Ăn Demo',
      tongTien: '150,000đ',
      diemCong: '150',
      tongDiem: '1,250',
      hangThanhVien: '🥈 Bạc',
    };
    let subject = tieuDe;
    let html = compiledHtml;
    for (const [k, v] of Object.entries(sampleVars)) {
      const re = new RegExp(`\\{\\{${k}\\}\\}`, 'g');
      subject = subject.replace(re, v);
      html = html.replace(re, v);
    }
    return { subject, html };
  }, [tieuDe, compiledHtml]);

  const insertVariable = (token: string) => {
    if (activeField === 'tieuDe') {
      setTieuDe((prev) => `${prev}${prev.endsWith(' ') || !prev ? '' : ' '}${token}`);
    } else {
      setTplFields((prev) => {
        const cur = prev[activeField] || '';
        return { ...prev, [activeField]: `${cur}${cur.endsWith(' ') || !cur ? '' : ' '}${token}` };
      });
    }
  };

  const handleSaveTemplate = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!tieuDe.trim() || !tplFields.heading.trim() || !tplFields.introText.trim()) {
      showNotify('warning', 'Thiếu thông tin', 'Vui lòng nhập tiêu đề email, lời chào và nội dung lời cảm ơn.');
      return;
    }
    setSavingTemplate(true);
    try {
      await apiFetch('/member/template', {
        method: 'PUT',
        body: JSON.stringify({ tieuDe, noiDung: compiledHtml, batSend }),
      });
      showNotify('success', 'Đã lưu', 'Mẫu email cảm ơn đã được cập nhật.');
    } catch (err: any) {
      showNotify('error', 'Lỗi', err.message || 'Không thể lưu mẫu email');
    } finally {
      setSavingTemplate(false);
    }
  };

  const handleResetTemplate = async () => {
    setSavingTemplate(true);
    try {
      const res = await apiFetch<any>('/member/template/reset', { method: 'POST' });
      const d = res.data;
      if (d) {
        setTieuDe(d.tieuDe || '');
        setTplFields(parseHtmlToFields(d.noiDung || ''));
        setBatSend(Boolean(d.batSend));
      }
      showNotify('success', 'Đã khôi phục', 'Mẫu email đã trở về mặc định ban đầu.');
    } catch (err: any) {
      showNotify('error', 'Lỗi', err.message || 'Không thể khôi phục mẫu email');
    } finally {
      setSavingTemplate(false);
    }
  };

  const handlePreviewTemplate = async () => {
    try {
      const res = await apiFetch<any>('/member/template/preview');
      setPreviewHtml(res.data?.html || livePreview.html);
      setPreviewSubject(res.data?.tieuDe || livePreview.subject);
      setPreviewOpen(true);
    } catch {
      setPreviewHtml(livePreview.html);
      setPreviewSubject(livePreview.subject);
      setPreviewOpen(true);
    }
  };

  const handleBackfill = async () => {
    setBackfilling(true);
    try {
      const res = await apiFetch<any>('/member/backfill', { method: 'POST' });
      showNotify('info', 'Đang đồng bộ', res.message || 'Hệ thống đang cộng điểm cho các đơn hoàn tất cũ.');
    } catch (err: any) {
      showNotify('error', 'Lỗi', err.message || 'Không thể chạy đồng bộ');
    } finally {
      setBackfilling(false);
    }
  };

  const renderTierBadge = (tier: string) => {
    const meta = TIER_META[(tier as MemberTier) || 'DONG'] || TIER_META.DONG;
    return (
      <span
        style={{
          display: 'inline-flex',
          alignItems: 'center',
          gap: '5px',
          padding: '4px 11px',
          borderRadius: '999px',
          fontSize: '12px',
          fontWeight: 700,
          backgroundColor: meta.bg,
          color: meta.color,
          border: `1px solid ${meta.border}`,
        }}
      >
        <span>{meta.emoji}</span>
        <span>{meta.label}</span>
      </span>
    );
  };

  const custTotalPages = Math.max(1, Math.ceil(custTotal / 20));
  const logTotalPages = Math.max(1, Math.ceil(logTotal / 20));

  return (
    <div>
      <div
        className="page-header"
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          flexWrap: 'wrap',
          gap: '12px',
          marginBottom: '20px',
        }}
      >
        <div>
          <h1 className="page-title">Email Cảm Ơn & Thành Viên</h1>
          <p style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>
            Quản lý email tự động khi đơn hàng hoàn tất và tích điểm hạng thành viên (1.000đ = 1 điểm)
          </p>
        </div>
        <button
          className="btn btn-outline"
          onClick={handleBackfill}
          disabled={backfilling}
          style={{
            display: 'inline-flex',
            alignItems: 'center',
            gap: '8px',
            borderRadius: '10px',
          }}
        >
          <RefreshCw size={16} className={backfilling ? 'animate-spin' : ''} />
          <span>{backfilling ? 'Đang xử lý...' : 'Đồng bộ điểm đơn cũ'}</span>
        </button>
      </div>

      <UnderlineTabs<TabKey>
        activeTab={activeTab}
        onChange={setActiveTab}
        tabs={[
          { key: 'overview', label: 'Tổng quan', icon: <Mail size={16} /> },
          { key: 'template', label: 'Mẫu Email', icon: <FileText size={16} /> },
          { key: 'customers', label: 'Khách hàng', icon: <Award size={16} />, count: custTotal || undefined },
          { key: 'logs', label: 'Log gửi mail', icon: <History size={16} /> },
        ]}
      />

      {activeTab === 'overview' && (
        <div>
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))',
              gap: '16px',
              marginBottom: '24px',
            }}
          >
            <MetricCard
              label="Tổng email đã gửi"
              value={loadingStats ? '—' : stats.total}
              icon={Mail}
              color="#fc6011"
              bgColor="#fff4ee"
            />
            <MetricCard
              label="Gửi thành công"
              value={loadingStats ? '—' : stats.success}
              icon={CheckCircle2}
              color="#16a34a"
              bgColor="#dcfce7"
            />
            <MetricCard
              label="Gửi thất bại"
              value={loadingStats ? '—' : stats.failed}
              icon={XCircle}
              color="#dc2626"
              bgColor="#fee2e2"
            />
            <MetricCard
              label="Gửi hôm nay"
              value={loadingStats ? '—' : stats.todayTotal}
              icon={Calendar}
              color="#2563eb"
              bgColor="#dbeafe"
            />
          </div>

          <div className="card" style={{ padding: '24px', borderRadius: '14px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px', flexWrap: 'wrap', gap: '8px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Sparkles size={18} color="#fc6011" />
                <h3 style={{ fontSize: '16px', fontWeight: 700, color: '#0f172a', margin: 0 }}>
                  Quy tắc tích điểm & Hạng thành viên
                </h3>
              </div>
              <span
                style={{
                  fontSize: '12px',
                  fontWeight: 600,
                  color: '#fc6011',
                  backgroundColor: '#fff4ee',
                  padding: '4px 10px',
                  borderRadius: '999px',
                }}
              >
                Tích: 1.000đ = 1 điểm • Đổi: 100 điểm = 1.000đ (tối đa 50% đơn)
              </span>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(190px, 1fr))', gap: '14px' }}>
              {(['DONG', 'BAC', 'VANG', 'KIM_CUONG'] as MemberTier[]).map((t) => {
                const m = TIER_META[t];
                return (
                  <div
                    key={t}
                    style={{
                      padding: '16px',
                      borderRadius: '12px',
                      backgroundColor: m.bg,
                      border: `1px solid ${m.border}`,
                      display: 'flex',
                      flexDirection: 'column',
                      gap: '6px',
                    }}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '16px' }}>
                      <span>{m.emoji}</span>
                      <strong style={{ color: m.color }}>{m.label}</strong>
                    </div>
                    <div style={{ fontSize: '13px', color: '#475569', fontWeight: 600 }}>{m.threshold}</div>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      )}

      {activeTab === 'template' && (
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(380px, 1fr))',
            gap: '20px',
            alignItems: 'start',
          }}
        >
          {/* Left: Editor */}
          <div className="card" style={{ padding: '24px', borderRadius: '14px' }}>
            <form onSubmit={handleSaveTemplate}>
              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '12px 14px',
                  borderRadius: '10px',
                  backgroundColor: '#f8fafc',
                  border: '1px solid #e2e8f0',
                  marginBottom: '18px',
                  gap: '12px',
                }}
              >
                <div>
                  <div style={{ fontWeight: 700, fontSize: '14px', color: '#0f172a' }}>
                    Tự động gửi email cảm ơn
                  </div>
                  <div style={{ fontSize: '12px', color: '#64748b' }}>
                    Kích hoạt gửi ngay khi đơn hàng chuyển sang Hoàn tất
                  </div>
                </div>
                <button
                  type="button"
                  role="switch"
                  aria-checked={batSend}
                  onClick={() => setBatSend((prev) => !prev)}
                  style={{
                    width: '46px',
                    height: '26px',
                    borderRadius: '999px',
                    border: 'none',
                    padding: '3px',
                    cursor: 'pointer',
                    backgroundColor: batSend ? '#fc6011' : '#cbd5e1',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: batSend ? 'flex-end' : 'flex-start',
                    transition: 'background-color 0.2s ease',
                    flexShrink: 0,
                  }}
                >
                  <span
                    style={{
                      width: '20px',
                      height: '20px',
                      borderRadius: '50%',
                      backgroundColor: '#ffffff',
                      boxShadow: '0 1px 3px rgba(0,0,0,0.2)',
                    }}
                  />
                </button>
              </div>

              <div style={{ marginBottom: '14px' }}>
                <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                  1. Tiêu đề email
                </label>
                <input
                  type="text"
                  value={tieuDe}
                  onFocus={() => setActiveField('tieuDe')}
                  onChange={(e) => setTieuDe(e.target.value)}
                  placeholder="Ví dụ: [FoodRoute] Cảm ơn bạn đã đặt hàng! (Đơn #{{maDonHang}})"
                  style={inputStyle}
                />
              </div>

              <div style={{ marginBottom: '14px' }}>
                <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                  2. Khẩu hiệu đầu thư
                </label>
                <input
                  type="text"
                  value={tplFields.slogan}
                  onFocus={() => setActiveField('slogan')}
                  onChange={(e) => setTplFields((p) => ({ ...p, slogan: e.target.value }))}
                  placeholder="Món ngon dọc đường đi, Đặt món trước, ghé là có."
                  style={inputStyle}
                />
              </div>

              <div style={{ marginBottom: '14px' }}>
                <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                  3. Lời chào chính
                </label>
                <input
                  type="text"
                  value={tplFields.heading}
                  onFocus={() => setActiveField('heading')}
                  onChange={(e) => setTplFields((p) => ({ ...p, heading: e.target.value }))}
                  placeholder="Cảm ơn bạn đã ghé {{tenQuan}}! 🙏"
                  style={inputStyle}
                />
              </div>

              <div style={{ marginBottom: '14px' }}>
                <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                  4. Nội dung lời cảm ơn
                </label>
                <textarea
                  rows={3}
                  value={tplFields.introText}
                  onFocus={() => setActiveField('introText')}
                  onChange={(e) => setTplFields((p) => ({ ...p, introText: e.target.value }))}
                  placeholder="Xin chào {{tenKhachHang}}, đơn hàng #{{maDonHang}} của bạn đã được giao thành công."
                  style={{ ...inputStyle, resize: 'vertical', lineHeight: 1.5 }}
                />
              </div>

              <div style={{ marginBottom: '14px' }}>
                <div style={{ fontSize: '12px', color: '#64748b', marginBottom: '8px', fontWeight: 600 }}>
                  Chèn nhanh thông tin tự động (vào ô đang chọn):
                </div>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                  {TEMPLATE_VARIABLES.map((v) => (
                    <button
                      key={v.token}
                      type="button"
                      title={`Chèn ${v.desc} (${v.token})`}
                      onClick={() => insertVariable(v.token)}
                      style={{
                        display: 'inline-flex',
                        alignItems: 'center',
                        gap: '4px',
                        padding: '5px 10px',
                        fontSize: '12px',
                        fontWeight: 600,
                        background: '#f1f5f9',
                        border: '1px solid #cbd5e1',
                        borderRadius: '8px',
                        cursor: 'pointer',
                        color: '#0f172a',
                      }}
                    >
                      <Plus size={12} color="#fc6011" />
                      <span>{v.desc}</span>
                    </button>
                  ))}
                </div>
              </div>

              <div style={{ marginBottom: '14px' }}>
                <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                  5. Lời nhắn kết thư
                </label>
                <input
                  type="text"
                  value={tplFields.closingText}
                  onFocus={() => setActiveField('closingText')}
                  onChange={(e) => setTplFields((p) => ({ ...p, closingText: e.target.value }))}
                  placeholder="Hẹn gặp lại bạn trên hành trình tiếp theo! 🛵"
                  style={inputStyle}
                />
              </div>

              <div style={{ display: 'grid', gridTemplateColumns: '1fr 150px', gap: '12px', marginBottom: '18px' }}>
                <div>
                  <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                    6. Ghi chú chân trang
                  </label>
                  <input
                    type="text"
                    value={tplFields.footerNote}
                    onFocus={() => setActiveField('footerNote')}
                    onChange={(e) => setTplFields((p) => ({ ...p, footerNote: e.target.value }))}
                    placeholder="Đây là email tự động từ FoodRoute..."
                    style={inputStyle}
                  />
                </div>
                <div>
                  <label style={{ display: 'block', fontWeight: 700, marginBottom: '6px', fontSize: '13px', color: '#334155' }}>
                    Hotline
                  </label>
                  <input
                    type="text"
                    value={tplFields.hotline}
                    onFocus={() => setActiveField('hotline')}
                    onChange={(e) => setTplFields((p) => ({ ...p, hotline: e.target.value }))}
                    placeholder="1900 6868"
                    style={inputStyle}
                  />
                </div>
              </div>

              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', justifyContent: 'flex-end' }}>
                <button
                  type="button"
                  className="btn btn-outline"
                  onClick={handlePreviewTemplate}
                  style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', borderRadius: '10px' }}
                >
                  <Eye size={16} />
                  <span>Phóng to</span>
                </button>
                <button
                  type="button"
                  className="btn btn-outline"
                  onClick={handleResetTemplate}
                  disabled={savingTemplate}
                  style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', borderRadius: '10px' }}
                >
                  <RotateCcw size={16} />
                  <span>Khôi phục</span>
                </button>
                <button
                  type="submit"
                  className="btn btn-primary"
                  disabled={savingTemplate}
                  style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', borderRadius: '10px' }}
                >
                  <Save size={16} />
                  <span>{savingTemplate ? 'Đang lưu...' : 'Lưu mẫu'}</span>
                </button>
              </div>
            </form>
          </div>

          {/* Right: Live Preview */}
          <div className="card" style={{ padding: '20px', borderRadius: '14px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
              <span style={{ fontSize: '13px', fontWeight: 700, color: '#475569', textTransform: 'uppercase', letterSpacing: '0.04em' }}>
                Xem trước trực tiếp
              </span>
              <span style={{ fontSize: '12px', color: '#94a3b8' }}>Dữ liệu minh họa</span>
            </div>
            <div
              style={{
                padding: '10px 12px',
                borderRadius: '8px',
                backgroundColor: '#f8fafc',
                border: '1px solid #e2e8f0',
                fontSize: '13px',
                fontWeight: 600,
                color: '#0f172a',
                marginBottom: '12px',
              }}
            >
              {livePreview.subject || 'Chưa có tiêu đề'}
            </div>
            <div
              style={{
                border: '1px solid #e2e8f0',
                borderRadius: '10px',
                padding: '12px',
                backgroundColor: '#ffffff',
                maxHeight: '520px',
                overflowY: 'auto',
              }}
              dangerouslySetInnerHTML={{ __html: livePreview.html }}
            />
          </div>
        </div>
      )}

      {activeTab === 'customers' && (
        <div className="card" style={{ borderRadius: '14px', overflow: 'hidden' }}>
          <div
            style={{
              padding: '16px 20px',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              borderBottom: '1px solid #e2e8f0',
              flexWrap: 'wrap',
              gap: '12px',
              backgroundColor: '#ffffff',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
              {[
                { key: '', label: 'Tất cả' },
                { key: 'KIM_CUONG', label: '💎 Kim Cương' },
                { key: 'VANG', label: '🥇 Vàng' },
                { key: 'BAC', label: '🥈 Bạc' },
                { key: 'DONG', label: '🥉 Đồng' },
              ].map((item) => (
                <button
                  key={item.key}
                  type="button"
                  style={pillBtnStyle(tierFilter === item.key)}
                  onClick={() => {
                    setTierFilter(item.key);
                    setCustPage(1);
                  }}
                >
                  {item.label}
                </button>
              ))}
            </div>
            <div style={{ fontSize: '13px', color: '#64748b' }}>
              Tổng cộng: <strong style={{ color: '#0f172a' }}>{custTotal}</strong> khách hàng
            </div>
          </div>

          {loadingCust ? (
            <div style={{ padding: '48px', textAlign: 'center', color: '#64748b' }}>Đang tải danh sách thành viên...</div>
          ) : customers.length === 0 ? (
            <div className="empty-state" style={{ padding: '56px 20px' }}>
              <Award size={40} color="#cbd5e1" style={{ margin: '0 auto 12px' }} />
              <div style={{ fontWeight: 700, color: '#334155', marginBottom: '4px' }}>Chưa có khách hàng tích điểm</div>
              <div style={{ fontSize: '13px', color: '#94a3b8' }}>
                Điểm sẽ tự động cộng khi có đơn hàng hoàn tất hoặc sau khi bấm Đồng bộ điểm đơn cũ.
              </div>
            </div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th style={{ width: '70px', textAlign: 'center' }}>STT</th>
                  <th>Khách Hàng</th>
                  <th>Email</th>
                  <th style={{ textAlign: 'right' }}>Điểm Xét Hạng</th>
                  <th style={{ textAlign: 'right' }}>Điểm Khả Dụng</th>
                  <th style={{ textAlign: 'center' }}>Hạng Thành Viên</th>
                </tr>
              </thead>
              <tbody>
                {customers.map((c, idx) => {
                  const stt = (custPage - 1) * 20 + idx + 1;
                  const meta = TIER_META[(c.hangThanhVien as MemberTier) || 'DONG'] || TIER_META.DONG;
                  const initial = (c.hoTen || 'K').trim().charAt(0).toUpperCase();
                  return (
                    <tr key={c.maKhachHang}>
                      <td style={{ textAlign: 'center', fontWeight: 700, color: '#64748b' }}>{stt}</td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <div
                            style={{
                              width: '34px',
                              height: '34px',
                              borderRadius: '50%',
                              backgroundColor: meta.bg,
                              border: `1px solid ${meta.border}`,
                              color: meta.color,
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                              fontWeight: 800,
                              fontSize: '13px',
                              overflow: 'hidden',
                              flexShrink: 0,
                            }}
                          >
                            {isValidImageUrl(c.avatar) ? (
                              <img
                                src={getImageUrl(c.avatar)}
                                alt={c.hoTen || 'Avatar'}
                                onError={(e) => handleImageError(e)}
                                style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                              />
                            ) : (
                              initial
                            )}
                          </div>
                          <span style={{ fontWeight: 600, color: '#0f172a' }}>{c.hoTen || '—'}</span>
                        </div>
                      </td>
                      <td style={{ color: '#475569' }}>
                        {c.email || <span style={{ color: '#94a3b8' }}>Chưa có email</span>}
                      </td>
                      <td style={{ textAlign: 'right', fontWeight: 800, color: '#fc6011' }}>
                        {Number(c.tongDiem || 0).toLocaleString('vi-VN')} điểm
                      </td>
                      <td style={{ textAlign: 'right', fontWeight: 700, color: '#16a34a' }}>
                        {Number(c.diemKhaDung ?? 0).toLocaleString('vi-VN')} điểm
                      </td>
                      <td style={{ textAlign: 'center' }}>{renderTierBadge(c.hangThanhVien)}</td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          )}

          {custTotalPages > 1 && (
            <div style={{ padding: '16px 20px', display: 'flex', justifyContent: 'flex-end', gap: '8px', alignItems: 'center', borderTop: '1px solid #f1f5f9' }}>
              <button className="btn btn-outline btn-sm" disabled={custPage <= 1} onClick={() => setCustPage((p) => p - 1)}>
                Trước
              </button>
              <span style={{ fontSize: '13px', color: '#475569' }}>
                Trang {custPage} / {custTotalPages}
              </span>
              <button className="btn btn-outline btn-sm" disabled={custPage >= custTotalPages} onClick={() => setCustPage((p) => p + 1)}>
                Sau
              </button>
            </div>
          )}
        </div>
      )}

      {activeTab === 'logs' && (
        <div className="card" style={{ borderRadius: '14px', overflow: 'hidden' }}>
          <div
            style={{
              padding: '16px 20px',
              display: 'flex',
              justifyContent: 'space-between',
              alignItems: 'center',
              borderBottom: '1px solid #e2e8f0',
              flexWrap: 'wrap',
              gap: '12px',
              backgroundColor: '#ffffff',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
              {[
                { key: '', label: 'Tất cả' },
                { key: 'SUCCESS', label: 'Thành công' },
                { key: 'FAILED', label: 'Thất bại' },
              ].map((item) => (
                <button
                  key={item.key}
                  type="button"
                  style={pillBtnStyle(logFilter === item.key)}
                  onClick={() => {
                    setLogFilter(item.key);
                    setLogPage(1);
                  }}
                >
                  {item.label}
                </button>
              ))}
            </div>
            <div style={{ fontSize: '13px', color: '#64748b' }}>
              Tổng cộng: <strong style={{ color: '#0f172a' }}>{logTotal}</strong> lượt gửi
            </div>
          </div>

          {loadingLogs ? (
            <div style={{ padding: '48px', textAlign: 'center', color: '#64748b' }}>Đang tải log gửi email...</div>
          ) : logs.length === 0 ? (
            <div className="empty-state" style={{ padding: '56px 20px' }}>
              <div
                style={{
                  width: '56px',
                  height: '56px',
                  borderRadius: '50%',
                  backgroundColor: '#f1f5f9',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  margin: '0 auto 14px',
                }}
              >
                <Mail size={26} color="#94a3b8" />
              </div>
              <div style={{ fontWeight: 700, fontSize: '15px', color: '#334155', marginBottom: '4px' }}>
                Chưa có log gửi email
              </div>
              <div style={{ fontSize: '13px', color: '#94a3b8' }}>
                Lịch sử gửi email cảm ơn sẽ xuất hiện tại đây khi có đơn hàng mới hoàn tất.
              </div>
            </div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th style={{ width: '70px', textAlign: 'center' }}>STT</th>
                  <th>Mã Đơn</th>
                  <th>Loại Email</th>
                  <th>Email Nhận</th>
                  <th>Trạng Thái</th>
                  <th>Chi Tiết Lỗi</th>
                  <th>Thời Gian</th>
                </tr>
              </thead>
              <tbody>
                {logs.map((l, idx) => (
                  <tr key={l.id}>
                    <td style={{ textAlign: 'center', color: '#64748b', fontWeight: 600 }}>
                      {(logPage - 1) * 20 + idx + 1}
                    </td>
                    <td style={{ fontWeight: 600 }}>{l.maDonHang ? `#DH-${l.maDonHang}` : '—'}</td>
                    <td>
                      <span style={{ padding: '3px 9px', borderRadius: '999px', fontSize: '11.5px', fontWeight: 700, backgroundColor: l.loaiMail === 'REFUND_COMPLETED' ? '#e0f2fe' : '#fff7ed', color: l.loaiMail === 'REFUND_COMPLETED' ? '#0369a1' : '#c2410c', whiteSpace: 'nowrap' }}>
                        {l.loaiMail === 'REFUND_COMPLETED' ? 'Xác nhận hoàn tiền' : 'Cảm ơn nhận hàng'}
                      </span>
                    </td>
                    <td>{l.email}</td>
                    <td>
                      <span
                        style={{
                          padding: '3px 10px',
                          borderRadius: '999px',
                          fontSize: '12px',
                          fontWeight: 700,
                          backgroundColor: l.trangThai === 'SUCCESS' ? '#dcfce7' : '#fee2e2',
                          color: l.trangThai === 'SUCCESS' ? '#16a34a' : '#dc2626',
                        }}
                      >
                        {l.trangThai === 'SUCCESS' ? 'Thành công' : 'Thất bại'}
                      </span>
                    </td>
                    <td style={{ fontSize: '12px', color: '#dc2626', maxWidth: '260px' }}>
                      {l.errorMessage || '—'}
                    </td>
                    <td style={{ fontSize: '13px', color: '#64748b' }}>
                      {l.sentAt ? new Date(l.sentAt).toLocaleString('vi-VN') : '—'}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}

          {logTotalPages > 1 && (
            <div style={{ padding: '16px 20px', display: 'flex', justifyContent: 'flex-end', gap: '8px', alignItems: 'center', borderTop: '1px solid #f1f5f9' }}>
              <button className="btn btn-outline btn-sm" disabled={logPage <= 1} onClick={() => setLogPage((p) => p - 1)}>
                Trước
              </button>
              <span style={{ fontSize: '13px', color: '#475569' }}>
                Trang {logPage} / {logTotalPages}
              </span>
              <button className="btn btn-outline btn-sm" disabled={logPage >= logTotalPages} onClick={() => setLogPage((p) => p + 1)}>
                Sau
              </button>
            </div>
          )}
        </div>
      )}

      <Modal isOpen={previewOpen} onClose={() => setPreviewOpen(false)} title={`Xem trước: ${previewSubject}`}>
        <div
          style={{
            border: '1px solid #e2e8f0',
            borderRadius: '10px',
            padding: '16px',
            backgroundColor: '#ffffff',
            maxHeight: '70vh',
            overflowY: 'auto',
          }}
          dangerouslySetInnerHTML={{ __html: previewHtml }}
        />
      </Modal>

      <NotificationModal
        isOpen={notify.isOpen}
        onClose={() => setNotify((prev) => ({ ...prev, isOpen: false }))}
        type={notify.type}
        title={notify.title}
        message={notify.message}
      />
    </div>
  );
};

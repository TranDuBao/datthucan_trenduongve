import React, { useEffect, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { apiFetch } from '../../api/apiClient';
import { Search, Plus, Store, Building, RotateCcw, Trash2, Edit3, Filter, UtensilsCrossed, Info, Layers, Tag, TrendingUp } from 'lucide-react';
import { StatusBadge } from '../../components/StatusBadge';
import { UserActivityBadge } from '../../components/UserActivityBadge';
import { Modal } from '../../components/Modal';
import { NotificationModal } from '../../components/NotificationModal';
import { ImageCropUpload } from '../../components/ImageCropUpload';
import { LocationSelector } from '../../components/LocationSelector';
import { parseCCCDImage, formatDateVN, toISODate } from '../../utils/ocrService';
import { getImageUrl, handleImageError, DEFAULT_IMAGE_PLACEHOLDER } from '../../utils/imageUtils';
import { VIETNAM_BANKS } from './users/UserFormModal';
import { RestaurantDetailView } from './restaurants/RestaurantDetailView';
import { RestaurantComparisonView } from './restaurants/RestaurantComparisonView';
import { AdminCategories } from './AdminCategories';
import { AdminStoreCategories } from './AdminStoreCategories';
import { UnderlineTabs, TabItem } from '../../components/UnderlineTabs';
import { getSocket, joinAdminRoom } from '../../api/socketClient';

export const AdminRestaurants: React.FC = () => {
  const [data, setData] = useState<any>({ items: [], total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<'ALL' | 'ACTIVE' | 'DELETED'>('ALL');

  const [modalOpen, setModalOpen] = useState(false);
  const [editingStore, setEditingStore] = useState<any>(null);

  // State for Content Area Restaurant Detail view
  const [selectedRestaurantId, setSelectedRestaurantId] = useState<number | null>(null);
  const [merchantUsers, setMerchantUsers] = useState<any[]>([]);

  // Sub-tabs navigation: Danh Sách Nhà Hàng, So Sánh, Loại Hình Quán & Quản Lý Danh Mục Món
  type TabKey = 'stores' | 'comparison' | 'store-types' | 'categories';
  const [searchParams, setSearchParams] = useSearchParams();
  const currentTab = (searchParams.get('tab') as TabKey) || 'stores';

  const [categoryFilter, setCategoryFilter] = useState<string>('ALL');
  const [storeCategories, setStoreCategories] = useState<any[]>([]);

  const handleTabChange = (key: TabKey) => {
    setSearchParams((prev) => {
      const next = new URLSearchParams(prev);
      if (key === 'stores') {
        next.delete('tab');
      } else {
        next.set('tab', key);
      }
      return next;
    });
  };

  const isDeletedStore = (s: any) =>
    Boolean(s.isDeleted) || ['ĐÃ XÓA', 'DA_XOA', 'DELETED'].includes((s.trangThai || '').toUpperCase());

  const byCategoryStores = (data.items || []).filter((s: any) => {
    if (categoryFilter === 'ALL') return true;
    if (!s.danhMuc) return false;
    const dm = s.danhMuc.trim().toLowerCase();
    const cf = categoryFilter.trim().toLowerCase();
    return dm === cf || dm.includes(cf) || cf.includes(dm);
  });

  const activeStores = byCategoryStores.filter((s: any) => !isDeletedStore(s));
  const deletedStores = byCategoryStores.filter((s: any) => isDeletedStore(s));

  const filteredStores =
    statusFilter === 'ACTIVE'
      ? activeStores
      : statusFilter === 'DELETED'
      ? deletedStores
      : [...activeStores, ...deletedStores];


  // Notification Modal State
  const [notifyModal, setNotifyModal] = useState<{
    isOpen: boolean;
    type: 'success' | 'error' | 'warning' | 'info';
    title: string;
    message: string | string[];
  }>({
    isOpen: false,
    type: 'info',
    title: '',
    message: '',
  });

  const showNotify = (type: 'success' | 'error' | 'warning' | 'info', title: string, message: string | string[]) => {
    setNotifyModal({ isOpen: true, type, title, message });
  };

  const [confirmDeleteStore, setConfirmDeleteStore] = useState<any>(null);

  const handleDeleteStore = async (s: any) => {
    try {
      await apiFetch(`/admin/restaurants/${s.maQuan}`, { method: 'DELETE' });
      showNotify('success', 'Xóa Mềm Thành Công', `Đã xóa mềm nhà hàng "${s.tenQuan}". Nhà hàng sẽ không hiển thị trên App Khách Hàng.`);
      setConfirmDeleteStore(null);
      fetchStores();
    } catch (err: any) {
      showNotify('error', 'Lỗi Xóa Nhà Hàng', err.message || 'Không thể xóa nhà hàng');
    }
  };

  const handleRestoreStore = async (s: any) => {
    try {
      await apiFetch(`/admin/restaurants/${s.maQuan}/restore`, { method: 'POST' });
      showNotify('success', 'Khôi Phục Thành Công', `Đã khôi phục nhà hàng "${s.tenQuan}". Nhà hàng đã có thể hoạt động trở lại.`);
      fetchStores();
    } catch (err: any) {
      showNotify('error', 'Lỗi Khôi Phục', err.message || 'Không thể khôi phục nhà hàng');
    }
  };

  const [form, setForm] = useState({
    tenQuan: '',
    diaChi: '',
    danhMuc: '',
    sdt: '',
    img: '',
    trangThai: 'mở cửa',
    maTaiKhoan: '',
    hoTenChuQuan: '',
    diaChiThuongTru: '',
    ngaySinhChuQuan: '',
    soCCCD: '',
    tenNganHang: 'Vietcombank (VCB)',
    soTaiKhoanNganHang: '',
    tenChuTaiKhoan: '',
    cccdMatTruoc: '',
    cccdMatSau: '',
  });

  const fetchStores = () => {
    setLoading(true);
    apiFetch<any>(`/admin/restaurants?limit=1000&search=${encodeURIComponent(search)}`)
      .then((res) => setData(res.data))
      .catch((err) => console.error(err))
      .finally(() => setLoading(false));

    apiFetch<any>('/admin/users?roleFilter=CUAN_HANG&limit=1000')
      .then((res) => setMerchantUsers(res.data?.items || res.items || []))
      .catch(() => {});

    apiFetch<any>('/admin/store-categories')
      .then((res) => setStoreCategories(res.data || []))
      .catch(() => {});
  };

  useEffect(() => {
    fetchStores();

    const socket = getSocket();
    if (socket) {
      joinAdminRoom();
      const handleProfileUpdated = (payload: any) => {
        if (!payload?.data) return;
        const updated = payload.data;
        setData((prev: any) => {
          if (!prev?.items) return prev;
          return {
            ...prev,
            items: prev.items.map((item: any) =>
              Number(item.maQuan) === Number(updated.maQuan) ? { ...item, ...updated } : item
            ),
          };
        });
      };
      socket.on('restaurant:profile_updated', handleProfileUpdated);
      return () => {
        socket.off('restaurant:profile_updated', handleProfileUpdated);
      };
    }
  }, [search]);

  const handleOpenAdd = () => {
    setEditingStore(null);
    setForm({
      tenQuan: '',
      diaChi: '',
      danhMuc: storeCategories[0]?.tenLoai || '',
      sdt: '',
      img: '',
      trangThai: 'mở cửa',
      maTaiKhoan: '',
      hoTenChuQuan: '',
      diaChiThuongTru: '',
      ngaySinhChuQuan: '',
      soCCCD: '',
      tenNganHang: 'Vietcombank (VCB)',
      soTaiKhoanNganHang: '',
      tenChuTaiKhoan: '',
      cccdMatTruoc: '',
      cccdMatSau: '',
    });
    setModalOpen(true);
  };

  const handleOpenEdit = (s: any) => {
    setEditingStore(s);
    setForm({
      tenQuan: s.tenQuan || '',
      diaChi: s.diaChi || '',
      danhMuc: s.danhMuc || '',
      sdt: s.sdt || '',
      img: s.img || '',
      trangThai: s.trangThai || 'mở cửa',
      maTaiKhoan: s.maTaiKhoan ? String(s.maTaiKhoan) : '',
      hoTenChuQuan: s.hoTenChuQuan || '',
      diaChiThuongTru: s.diaChiThuongTru || '',
      ngaySinhChuQuan: s.ngaySinhChuQuan ? formatDateVN(String(s.ngaySinhChuQuan)) : '',
      soCCCD: s.soCCCD || '',
      tenNganHang: s.tenNganHang || 'Vietcombank (VCB)',
      soTaiKhoanNganHang: s.soTaiKhoanNganHang || '',
      tenChuTaiKhoan: s.tenChuTaiKhoan || '',
      cccdMatTruoc: s.cccdMatTruoc || '',
      cccdMatSau: s.cccdMatSau || '',
    });
    setModalOpen(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const payload = {
        ...form,
        maTaiKhoan: form.maTaiKhoan ? Number(form.maTaiKhoan) : null,
        ngaySinhChuQuan: toISODate(form.ngaySinhChuQuan),
      };

      if (editingStore) {
        await apiFetch(`/admin/restaurants/${editingStore.maQuan}`, {
          method: 'PUT',
          body: JSON.stringify(payload),
        });
      } else {
        await apiFetch('/admin/restaurants', {
          method: 'POST',
          body: JSON.stringify(payload),
        });
      }
      setModalOpen(false);
      fetchStores();
      showNotify('success', editingStore ? 'Cập Nhật Thành Công' : 'Thêm Thành Công', editingStore ? 'Đã lưu thông tin nhà hàng thành công!' : 'Đã tạo nhà hàng mới thành công!');
    } catch (err: any) {
      showNotify('error', 'Lỗi Lưu Nhà Hàng', err.message || 'Lỗi lưu nhà hàng');
    }
  };

  // If a restaurant is selected, display detail view directly inside the Content Area
  if (selectedRestaurantId !== null) {
    return (
      <RestaurantDetailView
        restaurantId={selectedRestaurantId}
        onBack={() => setSelectedRestaurantId(null)}
      />
    );
  }

  const tabs: TabItem<TabKey>[] = [
    { key: 'stores', label: 'Danh Sách Nhà Hàng', icon: <Store size={18} />, count: activeStores.length },
    { key: 'comparison', label: 'So Sánh Doanh Thu & Đơn Hàng', icon: <TrendingUp size={18} /> },
    { key: 'store-types', label: 'Loại Hình Quán Ăn', icon: <Layers size={18} />, count: storeCategories.length },
    { key: 'categories', label: 'Quản Lý Danh Mục Món', icon: <UtensilsCrossed size={18} /> },
  ];

  return (
    <div>
      <UnderlineTabs<TabKey>
        tabs={tabs}
        activeTab={currentTab}
        onChange={handleTabChange}
      />

      {currentTab === 'comparison' ? (
        <RestaurantComparisonView />
      ) : currentTab === 'categories' ? (
        <AdminCategories />
      ) : currentTab === 'store-types' ? (
        <AdminStoreCategories
          onSelectCategoryFilter={(catName) => {
            setCategoryFilter(catName);
            handleTabChange('stores');
          }}
        />
      ) : (
        <>
          <div className="page-header">
            <div>
              <h1 className="page-title">Quản Lý Nhà Hàng</h1>
              <p className="page-subtitle">Danh sách quán ăn & tài khoản quản lý nhà hàng</p>
            </div>
            <button className="btn btn-primary" onClick={handleOpenAdd}>
              <Plus size={16} /> Thêm Nhà Hàng Mới
            </button>
          </div>

      <div className="card-table">
        <div className="table-toolbar" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '16px', flexWrap: 'wrap' }}>
          <div className="search-input-group" style={{ flex: 1, minWidth: '240px' }}>
            <Search size={16} />
            <input
              type="text"
              placeholder="Tìm tên nhà hàng, địa chỉ, SĐT..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Filter size={15} color="#64748b" />
            <select
              className="form-control"
              style={{ minWidth: '190px', padding: '6px 12px', fontSize: '13px', borderRadius: '10px' }}
              value={categoryFilter}
              onChange={(e) => setCategoryFilter(e.target.value)}
            >
              <option value="ALL">-- Tất Cả Loại Hình Quán --</option>
              {storeCategories.map((c: any) => (
                <option key={c.maLoai} value={c.tenLoai}>
                  {c.tenLoai} ({c.soLuongQuan || 0})
                </option>
              ))}
            </select>
            {categoryFilter !== 'ALL' && (
              <button
                type="button"
                onClick={() => setCategoryFilter('ALL')}
                style={{
                  padding: '4px 8px',
                  borderRadius: '6px',
                  border: '1px solid #e2e8f0',
                  background: '#f8fafc',
                  fontSize: '11px',
                  color: '#64748b',
                  cursor: 'pointer',
                }}
              >
                Xóa lọc
              </button>
            )}
          </div>

          <div style={{ display: 'flex', gap: '6px', background: '#f1f5f9', padding: '4px', borderRadius: '10px' }}>
            <button
              type="button"
              onClick={() => setStatusFilter('ALL')}
              style={{
                padding: '6px 14px',
                borderRadius: '8px',
                border: 'none',
                fontSize: '13px',
                fontWeight: 600,
                cursor: 'pointer',
                background: statusFilter === 'ALL' ? '#ffffff' : 'transparent',
                color: statusFilter === 'ALL' ? '#0f172a' : '#64748b',
                boxShadow: statusFilter === 'ALL' ? '0 1px 3px rgba(0,0,0,0.1)' : 'none',
                transition: 'all 0.15s ease',
              }}
            >
              Tất Cả ({data.items?.length || 0})
            </button>

            <button
              type="button"
              onClick={() => setStatusFilter('ACTIVE')}
              style={{
                padding: '6px 14px',
                borderRadius: '8px',
                border: 'none',
                fontSize: '13px',
                fontWeight: 600,
                cursor: 'pointer',
                background: statusFilter === 'ACTIVE' ? '#ffffff' : 'transparent',
                color: statusFilter === 'ACTIVE' ? '#059669' : '#64748b',
                boxShadow: statusFilter === 'ACTIVE' ? '0 1px 3px rgba(0,0,0,0.1)' : 'none',
                transition: 'all 0.15s ease',
              }}
            >
              ● Hoạt Động ({activeStores.length})
            </button>

            <button
              type="button"
              onClick={() => setStatusFilter('DELETED')}
              style={{
                padding: '6px 14px',
                borderRadius: '8px',
                border: 'none',
                fontSize: '13px',
                fontWeight: 600,
                cursor: 'pointer',
                background: statusFilter === 'DELETED' ? '#ffffff' : 'transparent',
                color: statusFilter === 'DELETED' ? '#dc2626' : '#64748b',
                boxShadow: statusFilter === 'DELETED' ? '0 1px 3px rgba(0,0,0,0.1)' : 'none',
                transition: 'all 0.15s ease',
              }}
            >
              <Trash2 size={16} style={{ display: 'inline-block', verticalAlign: '-2px', marginRight: '6px' }} /> Đã Xóa Mềm ({deletedStores.length})
            </button>
          </div>
        </div>

        {loading ? (
          <div style={{ textAlign: 'center', padding: '40px' }}><div className="loading-spinner" /></div>
        ) : filteredStores.length === 0 ? (
          <div className="empty-state">Không có nhà hàng nào khớp với điều kiện lọc</div>
        ) : (
          <div className="table-responsive" style={{ overflowX: 'auto' }}>
            <table className="data-table">
            <thead>
              <tr>
                <th style={{ width: '52px', textAlign: 'center' }}>STT</th>
                <th>Nhà Hàng</th>
                <th style={{ whiteSpace: 'nowrap' }}>Loại Hình</th>
                <th style={{ whiteSpace: 'nowrap' }}>Hoạt Động</th>
                <th style={{ whiteSpace: 'nowrap' }}>Trạng Thái</th>
                <th style={{ textAlign: 'right', whiteSpace: 'nowrap' }}>Thao Tác</th>
              </tr>
            </thead>
            <tbody>
              {filteredStores.map((s: any, idx: number) => {
                const deleted = isDeletedStore(s);
                const subLine = [s.sdt, s.diaChi].filter(Boolean).join(' • ');
                return (
                  <tr
                    key={s.maQuan}
                    onClick={() => setSelectedRestaurantId(s.maQuan)}
                    style={{
                      cursor: 'pointer',
                      background: deleted ? '#f8fafc' : '#ffffff',
                      opacity: deleted ? 0.8 : 1,
                      transition: 'background 0.15s ease',
                      borderLeft: deleted ? '4px solid #cbd5e1' : '4px solid transparent',
                    }}
                    title={deleted ? 'Nhà hàng đã xóa mềm (Hoàn toàn ẩn trên App Khách Hàng)' : 'Click để xem chi tiết thực đơn & thống kê'}
                  >
                    <td style={{ textAlign: 'center', fontWeight: 600, color: deleted ? '#94a3b8' : '#64748b' }}>{idx + 1}</td>
                    <td style={{ minWidth: '250px', maxWidth: '360px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                        <img
                          src={getImageUrl(s.img, DEFAULT_IMAGE_PLACEHOLDER)}
                          alt={s.tenQuan || 'Restaurant'}
                          onError={handleImageError}
                          style={{
                            width: '42px',
                            height: '42px',
                            borderRadius: '10px',
                            objectFit: 'cover',
                            flexShrink: 0,
                            border: '1px solid #e2e8f0',
                            filter: deleted ? 'grayscale(80%)' : 'none',
                          }}
                        />
                        <div style={{ minWidth: 0 }}>
                          <div
                            style={{
                              fontWeight: 700,
                              fontSize: '13.5px',
                              color: deleted ? '#64748b' : '#0f172a',
                              textDecoration: deleted ? 'line-through' : 'none',
                              overflow: 'hidden',
                              textOverflow: 'ellipsis',
                              whiteSpace: 'nowrap',
                            }}
                            title={s.tenQuan}
                          >
                            {s.tenQuan}
                          </div>
                          <div
                            style={{
                              fontSize: '12px',
                              color: deleted ? '#94a3b8' : '#64748b',
                              overflow: 'hidden',
                              textOverflow: 'ellipsis',
                              whiteSpace: 'nowrap',
                              marginTop: '2px',
                            }}
                            title={subLine}
                          >
                            {subLine || 'Chưa cập nhật địa chỉ'}
                          </div>
                        </div>
                      </div>
                    </td>
                    <td style={{ whiteSpace: 'nowrap' }}>
                      <span
                        style={{
                          padding: '3px 10px',
                          borderRadius: '12px',
                          fontSize: '12px',
                          fontWeight: 600,
                          background: '#fff3e8',
                          color: '#c2410c',
                          border: '1px solid #fed7aa',
                          whiteSpace: 'nowrap',
                          display: 'inline-block',
                        }}
                      >
                        {s.danhMuc || 'Chưa phân loại'}
                      </span>
                    </td>
                    <td style={{ whiteSpace: 'nowrap' }}>
                      <UserActivityBadge
                        isOnline={s.isOnline ?? s.taiKhoanLienKet?.isOnline}
                        lastLoginAt={s.lanDangNhapCuoi ?? s.taiKhoanLienKet?.lanDangNhapCuoi}
                      />
                    </td>
                    <td style={{ whiteSpace: 'nowrap' }}><StatusBadge status={s.trangThai} /></td>
                    <td style={{ textAlign: 'right', whiteSpace: 'nowrap' }} onClick={(e) => e.stopPropagation()}>
                      <div style={{ display: 'inline-flex', gap: '6px', alignItems: 'center' }}>
                        <button
                          className="btn btn-outline btn-sm"
                          style={{ display: 'inline-flex', alignItems: 'center', gap: '4px', fontSize: '12px', padding: '5px 10px', whiteSpace: 'nowrap' }}
                          onClick={(e) => {
                            e.stopPropagation();
                            handleOpenEdit(s);
                          }}
                        >
                          <Edit3 size={13} /> Sửa
                        </button>

                        {deleted ? (
                          <button
                            className="btn btn-sm"
                            style={{
                              background: '#16a34a',
                              color: '#fff',
                              border: 'none',
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '4px',
                              fontSize: '12px',
                              padding: '5px 10px',
                              borderRadius: '6px',
                              whiteSpace: 'nowrap',
                            }}
                            onClick={(e) => {
                              e.stopPropagation();
                              handleRestoreStore(s);
                            }}
                          >
                            <RotateCcw size={13} /> Khôi Phục
                          </button>
                        ) : (
                          <button
                            className="btn btn-sm"
                            style={{
                              background: '#fff1f2',
                              color: '#e11d48',
                              border: '1px solid #fecdd3',
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '4px',
                              fontSize: '12px',
                              padding: '5px 10px',
                              borderRadius: '6px',
                              fontWeight: 600,
                              whiteSpace: 'nowrap',
                            }}
                            onClick={(e) => {
                              e.stopPropagation();
                              setConfirmDeleteStore(s);
                            }}
                          >
                            <Trash2 size={13} /> Xóa Mềm
                          </button>
                        )}
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
          </div>
        )}
      </div>

      <Modal isOpen={modalOpen} onClose={() => setModalOpen(false)} title={editingStore ? 'Chỉnh Sửa Nhà Hàng & Chủ Quán' : 'Thêm Nhà Hàng Mới'} maxWidth="680px">
        <form onSubmit={handleSubmit}>
          <div style={{ fontSize: '14px', fontWeight: 700, color: '#fc6011', marginBottom: '10px' }}>
            1. Thông Tin Nhà Hàng
          </div>

          <div className="form-group">
            <label className="form-label">Tên Nhà Hàng *</label>
            <input type="text" className="form-control" value={form.tenQuan} onChange={(e) => setForm({ ...form, tenQuan: e.target.value })} required />
          </div>
          <LocationSelector
            label="Địa Chỉ Nhà Hàng (Phân Cấp / Cascading Dropdown)"
            value={form.diaChi}
            onChange={(val) => setForm({ ...form, diaChi: val })}
            required
          />
          <div className="form-grid-2">
            <div className="form-group">
              <label className="form-label">Loại Hình / Danh Mục Quán</label>
              <select
                className="form-control"
                value={form.danhMuc}
                onChange={(e) => setForm({ ...form, danhMuc: e.target.value })}
              >
                <option value="">-- Chưa chọn loại hình --</option>
                {storeCategories.map((sc: any) => (
                  <option key={sc.maLoai} value={sc.tenLoai}>
                    {sc.tenLoai}
                  </option>
                ))}
                {form.danhMuc && !storeCategories.some((sc: any) => sc.tenLoai === form.danhMuc) && (
                  <option value={form.danhMuc}>{form.danhMuc}</option>
                )}
              </select>
            </div>
            <div className="form-group">
              <label className="form-label">Số Điện Thoại</label>
              <input type="text" className="form-control" value={form.sdt} onChange={(e) => setForm({ ...form, sdt: e.target.value })} />
            </div>
          </div>
          <div className="form-grid-2">
            <div className="form-group">
              <label className="form-label">Tài Khoản Quản Lý (Mã Tài Khoản Chủ Quán)</label>
              <select
                className="form-control"
                value={form.maTaiKhoan}
                onChange={(e) => setForm({ ...form, maTaiKhoan: e.target.value })}
              >
                <option value="">-- Chưa gán tài khoản chủ quán --</option>
                {merchantUsers.map((u: any) => (
                  <option key={u.maTaiKhoan} value={u.maTaiKhoan}>
                    #{u.maTaiKhoan} - {u.tenDangNhap} ({u.khachHang?.hoTen || u.cuaHang?.tenQuan || u.sdt || 'Chủ quán'})
                  </option>
                ))}
              </select>
            </div>
          </div>
          <ImageCropUpload
            label="Hình Ảnh Banner/Logo Nhà Hàng"
            value={form.img}
            onChange={(url) => setForm({ ...form, img: url })}
            aspectRatio={1.77}
          />

          {/* Owner details */}
          <div style={{ background: '#f8fafc', padding: '16px', borderRadius: '12px', border: '1px solid #e2e8f0', marginTop: '16px', marginBottom: '16px' }}>
            <div style={{ fontSize: '14px', fontWeight: 700, color: '#0369a1', marginBottom: '12px', display: 'flex', alignItems: 'center', gap: '6px' }}>
              <Building size={16} /> 2. Thông Tin Chủ Quán & Ngân Hàng
            </div>
            <div className="form-grid-2">
              <div className="form-group">
                <label className="form-label">Họ Tên Chủ Quán</label>
                <input type="text" className="form-control" value={form.hoTenChuQuan} onChange={(e) => setForm({ ...form, hoTenChuQuan: e.target.value })} />
              </div>
              <div className="form-group">
                <label className="form-label">Ngày Sinh Chủ Quán (dd/mm/yyyy)</label>
                <input type="text" className="form-control" placeholder="dd/mm/yyyy" value={form.ngaySinhChuQuan} onChange={(e) => setForm({ ...form, ngaySinhChuQuan: e.target.value })} />
              </div>
            </div>
            <div className="form-group">
              <label className="form-label">Số CCCD (12 Số)</label>
              <input type="text" className="form-control" value={form.soCCCD} onChange={(e) => setForm({ ...form, soCCCD: e.target.value })} />
            </div>
            <LocationSelector
              label="Địa Chỉ Thường Trú (Theo CCCD)"
              value={form.diaChiThuongTru}
              onChange={(val) => setForm({ ...form, diaChiThuongTru: val })}
            />
            <div className="form-grid-3">
              <div className="form-group">
                <label className="form-label">Tên Ngân Hàng</label>
                <select className="form-control" value={form.tenNganHang} onChange={(e) => setForm({ ...form, tenNganHang: e.target.value })}>
                  {VIETNAM_BANKS.map((b) => (<option key={b} value={b}>{b}</option>))}
                </select>
              </div>
              <div className="form-group">
                <label className="form-label">Số Tài Khoản</label>
                <input type="text" className="form-control" value={form.soTaiKhoanNganHang} onChange={(e) => setForm({ ...form, soTaiKhoanNganHang: e.target.value })} />
              </div>
              <div className="form-group">
                <label className="form-label">Chủ Tài Khoản</label>
                <input type="text" className="form-control" value={form.tenChuTaiKhoan} onChange={(e) => setForm({ ...form, tenChuTaiKhoan: e.target.value })} />
              </div>
            </div>
          </div>

          <div className="modal-footer" style={{ margin: '-24px', marginTop: '24px' }}>
            <button type="button" className="btn btn-outline" onClick={() => setModalOpen(false)}>Hủy</button>
            <button type="submit" className="btn btn-primary">Lưu Thông Tin Đồng Bộ</button>
          </div>
        </form>
      </Modal>

      {confirmDeleteStore && (
        <Modal
          isOpen={!!confirmDeleteStore}
          onClose={() => setConfirmDeleteStore(null)}
          title="Xác Nhận Xóa Mềm Nhà Hàng"
          maxWidth="460px"
        >
          <div style={{ padding: '8px 0' }}>
            <p style={{ fontSize: '14px', color: '#334155', marginBottom: '14px' }}>
              Bạn có chắc chắn muốn <strong>xóa mềm</strong> nhà hàng <strong>{confirmDeleteStore.tenQuan}</strong>?
            </p>
            <div style={{ fontSize: '13px', color: '#64748b', background: '#f8fafc', padding: '12px', borderRadius: '8px', borderLeft: '4px solid #f59e0b', marginBottom: '20px' }}>
              <Info size={16} style={{ display: 'inline-block', verticalAlign: '-2px', marginRight: '4px' }} /> Khi xóa mềm:
              <ul style={{ margin: '6px 0 0 16px', padding: 0 }}>
                <li>Nhà hàng sẽ **hoàn toàn ẩn** khỏi App Khách Hàng.</li>
                <li>Dữ liệu vẫn được giữ trên hệ thống Admin để có thể khôi phục lại bất cứ lúc nào.</li>
              </ul>
            </div>
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px' }}>
              <button className="btn btn-outline" onClick={() => setConfirmDeleteStore(null)}>
                Hủy
              </button>
              <button
                className="btn"
                style={{ background: '#ef4444', color: '#fff', border: 'none' }}
                onClick={() => handleDeleteStore(confirmDeleteStore)}
              >
                Xác Nhận Xóa Mềm
              </button>
            </div>
          </div>
        </Modal>
      )}

      <NotificationModal
        isOpen={notifyModal.isOpen}
        onClose={() => setNotifyModal((prev) => ({ ...prev, isOpen: false }))}
        type={notifyModal.type}
        title={notifyModal.title}
        message={notifyModal.message}
      />
        </>
      )}
    </div>
  );
};

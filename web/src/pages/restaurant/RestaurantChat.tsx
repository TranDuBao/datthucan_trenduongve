import React, { useEffect, useRef, useState } from 'react';
import { MessageCircle, Send, Image as ImageIcon, Check, CheckCheck, X } from 'lucide-react';
import { apiFetch, API_HOST } from '../../api/apiClient';
import { getSocket, joinChatRoom, leaveChatRoom } from '../../api/socketClient';

interface ConversationItem {
  maCuocTroChuyen: number;
  maKhachHang: number;
  maQuan: number;
  tinNhanCuoi: string;
  thoiGianTinCuoi?: string;
  soTinChuaDoc: number;
  isReadOnly: boolean;
  khachHang?: {
    maKhachHang: number;
    hoTen: string;
    avatar: string;
    sdt: string;
  } | null;
}

interface ChatMessage {
  maTinNhan: number;
  maCuocTroChuyen: number;
  vaiTroGui: 'CUSTOMER' | 'RESTAURANT';
  noiDung: string;
  danhSachAnh: string[];
  donHang?: { maDonHang: number; trangThai: string; tongTien: number } | null;
  datBan?: { maDatBan: number; trangThai: string; soNguoi: number } | null;
  daXem: boolean;
  ngayTao: string;
}

const resolveImage = (raw?: string) => {
  if (!raw) return '';
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
  return `${API_HOST}${raw.startsWith('/') ? '' : '/'}${raw}`;
};

const formatTime = (iso?: string) => {
  if (!iso) return '';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return '';
  return d.toLocaleTimeString('vi-VN', { hour: '2-digit', minute: '2-digit' });
};

export const RestaurantChat: React.FC = () => {
  const [conversations, setConversations] = useState<ConversationItem[]>([]);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [loadingList, setLoadingList] = useState(true);
  const [loadingMsgs, setLoadingMsgs] = useState(false);
  const [sending, setSending] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [text, setText] = useState('');
  const [pendingImages, setPendingImages] = useState<string[]>([]);
  const [error, setError] = useState<string | null>(null);

  const selectedIdRef = useRef<number | null>(null);
  const messagesEndRef = useRef<HTMLDivElement | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  selectedIdRef.current = selectedId;

  const selectedConversation = conversations.find((c) => c.maCuocTroChuyen === selectedId) || null;

  const loadConversations = async (silent = false) => {
    if (!silent) setLoadingList(true);
    try {
      const res = await apiFetch<ConversationItem[]>('/chat/conversations');
      const list = Array.isArray(res.data) ? res.data : [];
      setConversations(list);
      if (!selectedIdRef.current && list.length > 0) {
        setSelectedId(list[0].maCuocTroChuyen);
      }
    } catch (err: any) {
      setError(err.message || 'Không thể tải danh sách hội thoại');
    } finally {
      if (!silent) setLoadingList(false);
    }
  };

  const loadMessages = async (convId: number, silent = false) => {
    if (!silent) setLoadingMsgs(true);
    try {
      const res = await apiFetch<{ messages: ChatMessage[] }>(
        `/chat/conversations/${convId}/messages?page=1&limit=50`
      );
      setMessages(res.data?.messages || []);
      await apiFetch(`/chat/conversations/${convId}/read`, { method: 'PATCH' });
      setConversations((prev) =>
        prev.map((c) => (c.maCuocTroChuyen === convId ? { ...c, soTinChuaDoc: 0 } : c))
      );
    } catch (err: any) {
      setError(err.message || 'Không thể tải tin nhắn');
    } finally {
      if (!silent) setLoadingMsgs(false);
    }
  };

  useEffect(() => {
    loadConversations();
    const s = getSocket();
    if (!s) return;

    const handleNewMessage = (payload: any) => {
      const convId = Number(payload?.conversationId || 0);
      if (!convId) return;

      const msg: ChatMessage | undefined = payload?.message;
      if (msg && selectedIdRef.current === convId) {
        setMessages((prev) => (prev.some((m) => m.maTinNhan === msg.maTinNhan) ? prev : [...prev, msg]));
        if (msg.vaiTroGui === 'CUSTOMER') {
          apiFetch(`/chat/conversations/${convId}/read`, { method: 'PATCH' }).catch(() => {});
        }
      }

      setConversations((prev) => {
        const idx = prev.findIndex((c) => c.maCuocTroChuyen === convId);
        if (idx === -1) {
          loadConversations(true);
          return prev;
        }
        const item = prev[idx];
        const updated: ConversationItem = {
          ...item,
          tinNhanCuoi: payload.tinNhanCuoi || item.tinNhanCuoi,
          thoiGianTinCuoi: payload.thoiGianTinCuoi || item.thoiGianTinCuoi,
          soTinChuaDoc:
            selectedIdRef.current === convId
              ? 0
              : Number(payload.soTinChuaDocQuan ?? item.soTinChuaDoc),
        };
        return [updated, ...prev.filter((c) => c.maCuocTroChuyen !== convId)];
      });
    };

    const handleChatRead = (payload: any) => {
      const convId = Number(payload?.conversationId || 0);
      if (selectedIdRef.current === convId && payload?.readerRole === 'CUSTOMER') {
        setMessages((prev) =>
          prev.map((m) => (m.vaiTroGui === 'RESTAURANT' ? { ...m, daXem: true } : m))
        );
      }
    };

    const handleReconnect = () => {
      loadConversations(true);
      if (selectedIdRef.current) {
        joinChatRoom(selectedIdRef.current);
        loadMessages(selectedIdRef.current, true);
      }
    };

    s.on('chat:message_new', handleNewMessage);
    s.on('chat:read', handleChatRead);
    s.on('connect', handleReconnect);

    return () => {
      s.off('chat:message_new', handleNewMessage);
      s.off('chat:read', handleChatRead);
      s.off('connect', handleReconnect);
    };
  }, []);

  useEffect(() => {
    if (!selectedId) return;
    joinChatRoom(selectedId);
    loadMessages(selectedId);
    return () => {
      leaveChatRoom(selectedId);
    };
  }, [selectedId]);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages.length]);

  const handleUploadImage = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file || pendingImages.length >= 4) return;
    setUploading(true);
    try {
      const base64 = await new Promise<string>((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(String(reader.result || ''));
        reader.onerror = reject;
        reader.readAsDataURL(file);
      });
      const res = await apiFetch<{ url?: string }>('/upload/base64', {
        method: 'POST',
        body: JSON.stringify({ image: base64 }),
      });
      const url = res.url || res.data?.url || (typeof res.data === 'string' ? res.data : '');
      if (url) {
        setPendingImages((prev) => [...prev, url]);
      }
    } catch (err: any) {
      setError(err.message || 'Tải ảnh thất bại');
    } finally {
      setUploading(false);
      if (fileInputRef.current) fileInputRef.current.value = '';
    }
  };

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedId || sending) return;
    const trimmed = text.trim();
    if (!trimmed && pendingImages.length === 0) return;

    setSending(true);
    setError(null);
    try {
      const res = await apiFetch<ChatMessage>(`/chat/conversations/${selectedId}/messages`, {
        method: 'POST',
        body: JSON.stringify({
          noiDung: trimmed,
          danhSachAnh: pendingImages,
        }),
      });
      if (res.data) {
        const sentMsg = res.data;
        setMessages((prev) =>
          prev.some((m) => m.maTinNhan === sentMsg.maTinNhan) ? prev : [...prev, sentMsg]
        );
      }
      setText('');
      setPendingImages([]);
    } catch (err: any) {
      setError(err.message || 'Gửi tin nhắn thất bại');
    } finally {
      setSending(false);
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '16px', height: 'calc(100vh - 120px)' }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <div>
          <h1 style={{ fontSize: '22px', fontWeight: 700, margin: 0 }}>Tin Nhắn Khách Hàng</h1>
          <p style={{ margin: '4px 0 0', color: '#64748b', fontSize: '13px' }}>
            Trao đổi trực tiếp realtime với khách hàng về món ăn, đơn hàng và đặt bàn
          </p>
        </div>
      </div>

      {error && (
        <div
          style={{
            padding: '10px 14px',
            borderRadius: '10px',
            background: '#fef2f2',
            color: '#b91c1c',
            fontSize: '13px',
            display: 'flex',
            justifyContent: 'space-between',
          }}
        >
          <span>{error}</span>
          <button onClick={() => setError(null)} style={{ background: 'none', border: 'none', cursor: 'pointer' }}>
            <X size={16} />
          </button>
        </div>
      )}

      <div
        style={{
          flex: 1,
          minHeight: 0,
          display: 'grid',
          gridTemplateColumns: '320px 1fr',
          background: '#fff',
          borderRadius: '14px',
          border: '1px solid #e2e8f0',
          overflow: 'hidden',
        }}
      >
        {/* Left: Conversation List */}
        <div style={{ borderRight: '1px solid #e2e8f0', overflowY: 'auto', background: '#f8fafc' }}>
          {loadingList ? (
            <div style={{ padding: '20px', color: '#64748b', fontSize: '14px' }}>Đang tải hội thoại...</div>
          ) : conversations.length === 0 ? (
            <div style={{ padding: '32px 20px', textAlign: 'center', color: '#64748b', fontSize: '14px' }}>
              <MessageCircle size={36} style={{ margin: '0 auto 10px', opacity: 0.4 }} />
              <div>Chưa có khách hàng nào nhắn tin</div>
            </div>
          ) : (
            conversations.map((c) => {
              const active = c.maCuocTroChuyen === selectedId;
              const customerName = c.khachHang?.hoTen || `Khách hàng #${c.maKhachHang}`;
              return (
                <button
                  key={c.maCuocTroChuyen}
                  onClick={() => setSelectedId(c.maCuocTroChuyen)}
                  style={{
                    width: '100%',
                    textAlign: 'left',
                    padding: '14px 16px',
                    border: 'none',
                    borderBottom: '1px solid #e2e8f0',
                    background: active ? '#fff7ed' : 'transparent',
                    cursor: 'pointer',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '12px',
                  }}
                >
                  <div
                    style={{
                      width: '42px',
                      height: '42px',
                      borderRadius: '50%',
                      background: '#fc601122',
                      color: '#fc6011',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      fontWeight: 700,
                      flexShrink: 0,
                      overflow: 'hidden',
                    }}
                  >
                    {c.khachHang?.avatar ? (
                      <img
                        src={resolveImage(c.khachHang.avatar)}
                        alt={customerName}
                        style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                      />
                    ) : (
                      customerName.charAt(0).toUpperCase()
                    )}
                  </div>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                      <span style={{ fontWeight: 600, fontSize: '14px', color: '#0f172a' }}>
                        {customerName}
                      </span>
                      <span style={{ fontSize: '11px', color: '#64748b' }}>
                        {formatTime(c.thoiGianTinCuoi)}
                      </span>
                    </div>
                    <div
                      style={{
                        display: 'flex',
                        justifyContent: 'space-between',
                        alignItems: 'center',
                        marginTop: '4px',
                      }}
                    >
                      <span
                        style={{
                          fontSize: '12.5px',
                          color: c.soTinChuaDoc > 0 ? '#0f172a' : '#64748b',
                          fontWeight: c.soTinChuaDoc > 0 ? 600 : 400,
                          whiteSpace: 'nowrap',
                          overflow: 'hidden',
                          textOverflow: 'ellipsis',
                        }}
                      >
                        {c.tinNhanCuoi || 'Chưa có tin nhắn'}
                      </span>
                      {c.soTinChuaDoc > 0 && (
                        <span
                          style={{
                            background: '#fc6011',
                            color: '#fff',
                            fontSize: '11px',
                            fontWeight: 700,
                            borderRadius: '999px',
                            padding: '1px 7px',
                            marginLeft: '6px',
                          }}
                        >
                          {c.soTinChuaDoc}
                        </span>
                      )}
                    </div>
                  </div>
                </button>
              );
            })
          )}
        </div>

        {/* Right: Message Thread */}
        <div style={{ display: 'flex', flexDirection: 'column', minHeight: 0 }}>
          {!selectedConversation ? (
            <div
              style={{
                flex: 1,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                color: '#94a3b8',
                fontSize: '14px',
              }}
            >
              Chọn một cuộc trò chuyện để bắt đầu trả lời khách hàng
            </div>
          ) : (
            <>
              <div
                style={{
                  padding: '14px 18px',
                  borderBottom: '1px solid #e2e8f0',
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                }}
              >
                <div>
                  <div style={{ fontWeight: 700, fontSize: '15px', color: '#0f172a' }}>
                    {selectedConversation.khachHang?.hoTen ||
                      `Khách hàng #${selectedConversation.maKhachHang}`}
                  </div>
                  {selectedConversation.khachHang?.sdt && (
                    <div style={{ fontSize: '12px', color: '#64748b' }}>
                      {selectedConversation.khachHang.sdt}
                    </div>
                  )}
                </div>
                {selectedConversation.isReadOnly && (
                  <span style={{ fontSize: '12px', color: '#d97706', fontWeight: 600 }}>
                    Chỉ đọc (Quán đang đóng)
                  </span>
                )}
              </div>

              <div style={{ flex: 1, overflowY: 'auto', padding: '16px 18px', background: '#f8fafc' }}>
                {loadingMsgs ? (
                  <div style={{ color: '#64748b', fontSize: '13px' }}>Đang tải tin nhắn...</div>
                ) : (
                  messages.map((m) => {
                    const isMine = m.vaiTroGui === 'RESTAURANT';
                    return (
                      <div
                        key={m.maTinNhan}
                        style={{
                          display: 'flex',
                          justifyContent: isMine ? 'flex-end' : 'flex-start',
                          marginBottom: '10px',
                        }}
                      >
                        <div
                          style={{
                            maxWidth: '70%',
                            padding: '10px 14px',
                            borderRadius: '14px',
                            background: isMine ? '#fc6011' : '#fff',
                            color: isMine ? '#fff' : '#0f172a',
                            border: isMine ? 'none' : '1px solid #e2e8f0',
                          }}
                        >
                          {m.donHang && (
                            <div
                              style={{
                                fontSize: '12px',
                                fontWeight: 600,
                                marginBottom: '6px',
                                padding: '6px 8px',
                                borderRadius: '8px',
                                background: isMine ? 'rgba(255,255,255,0.18)' : '#fff7ed',
                              }}
                            >
                              Đơn #{m.donHang.maDonHang} • {m.donHang.trangThai}
                            </div>
                          )}
                          {m.datBan && (
                            <div
                              style={{
                                fontSize: '12px',
                                fontWeight: 600,
                                marginBottom: '6px',
                                padding: '6px 8px',
                                borderRadius: '8px',
                                background: isMine ? 'rgba(255,255,255,0.18)' : '#fff7ed',
                              }}
                            >
                              Đặt bàn #{m.datBan.maDatBan} • {m.datBan.soNguoi} người
                            </div>
                          )}
                          {m.danhSachAnh?.length > 0 && (
                            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px', marginBottom: m.noiDung ? '6px' : 0 }}>
                              {m.danhSachAnh.map((img, i) => (
                                <img
                                  key={i}
                                  src={resolveImage(img)}
                                  alt="attachment"
                                  style={{
                                    width: '140px',
                                    height: '140px',
                                    objectFit: 'cover',
                                    borderRadius: '8px',
                                  }}
                                />
                              ))}
                            </div>
                          )}
                          {m.noiDung && <div style={{ fontSize: '14px', whiteSpace: 'pre-wrap' }}>{m.noiDung}</div>}
                          <div
                            style={{
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'flex-end',
                              gap: '4px',
                              fontSize: '10.5px',
                              marginTop: '4px',
                              opacity: 0.8,
                            }}
                          >
                            <span>{formatTime(m.ngayTao)}</span>
                            {isMine && (
                              <span style={{ display: 'inline-flex', alignItems: 'center', gap: '3px' }}>
                                {m.daXem ? <CheckCheck size={13} /> : <Check size={13} />}
                                <span>{m.daXem ? 'Đã xem' : 'Đã gửi'}</span>
                              </span>
                            )}
                          </div>
                        </div>
                      </div>
                    );
                  })
                )}
                <div ref={messagesEndRef} />
              </div>

              {!selectedConversation.isReadOnly && (
                <form
                  onSubmit={handleSend}
                  style={{
                    padding: '12px 16px',
                    borderTop: '1px solid #e2e8f0',
                    background: '#fff',
                  }}
                >
                  {pendingImages.length > 0 && (
                    <div style={{ display: 'flex', gap: '8px', marginBottom: '8px' }}>
                      {pendingImages.map((img, idx) => (
                        <div key={idx} style={{ position: 'relative' }}>
                          <img
                            src={resolveImage(img)}
                            alt="preview"
                            style={{ width: '56px', height: '56px', objectFit: 'cover', borderRadius: '8px' }}
                          />
                          <button
                            type="button"
                            onClick={() => setPendingImages((prev) => prev.filter((_, i) => i !== idx))}
                            style={{
                              position: 'absolute',
                              top: -6,
                              right: -6,
                              width: '18px',
                              height: '18px',
                              borderRadius: '50%',
                              border: 'none',
                              background: '#0f172a',
                              color: '#fff',
                              cursor: 'pointer',
                              fontSize: '10px',
                            }}
                          >
                            ×
                          </button>
                        </div>
                      ))}
                    </div>
                  )}
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <input
                      ref={fileInputRef}
                      type="file"
                      accept="image/*"
                      onChange={handleUploadImage}
                      style={{ display: 'none' }}
                    />
                    <button
                      type="button"
                      disabled={uploading}
                      onClick={() => fileInputRef.current?.click()}
                      title="Gửi hình ảnh"
                      style={{
                        border: '1px solid #e2e8f0',
                        background: '#f8fafc',
                        borderRadius: '10px',
                        padding: '9px',
                        cursor: 'pointer',
                        color: '#475569',
                      }}
                    >
                      <ImageIcon size={18} />
                    </button>
                    <input
                      type="text"
                      value={text}
                      onChange={(e) => setText(e.target.value)}
                      placeholder="Nhập tin nhắn trả lời khách hàng..."
                      style={{
                        flex: 1,
                        padding: '10px 14px',
                        borderRadius: '10px',
                        border: '1px solid #e2e8f0',
                        fontSize: '14px',
                        outline: 'none',
                      }}
                    />
                    <button
                      type="submit"
                      disabled={sending || (!text.trim() && pendingImages.length === 0)}
                      style={{
                        background: '#fc6011',
                        color: '#fff',
                        border: 'none',
                        borderRadius: '10px',
                        padding: '10px 16px',
                        fontWeight: 600,
                        cursor: 'pointer',
                        display: 'flex',
                        alignItems: 'center',
                        gap: '6px',
                      }}
                    >
                      <Send size={16} />
                      <span>Gửi</span>
                    </button>
                  </div>
                </form>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};


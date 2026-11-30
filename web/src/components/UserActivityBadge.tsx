import React from 'react';

interface UserActivityBadgeProps {
  isOnline?: boolean;
  lastLoginAt?: string | Date | null;
}

const formatExactDateTime = (date: Date): string => {
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${pad(date.getDate())}/${pad(date.getMonth() + 1)}/${date.getFullYear()} ${pad(
    date.getHours()
  )}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
};

const formatRelativeOffline = (date: Date): string => {
  const diffMs = Math.max(0, Date.now() - date.getTime());
  const mins = Math.floor(diffMs / 60000);
  if (mins < 1) return 'Vừa đăng nhập';
  if (mins < 60) return `${mins} phút chưa đăng nhập`;
  const hours = Math.floor(mins / 60);
  if (hours < 24) return `${hours} giờ chưa đăng nhập`;
  const days = Math.floor(hours / 24);
  return `${days} ngày chưa đăng nhập`;
};

export const UserActivityBadge: React.FC<UserActivityBadgeProps> = ({
  isOnline = false,
  lastLoginAt,
}) => {
  const parsedDate = lastLoginAt ? new Date(lastLoginAt) : null;
  const isValidDate = Boolean(parsedDate && !Number.isNaN(parsedDate.getTime()));

  if (isOnline) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: '3px' }}>
        <span
          style={{
            display: 'inline-flex',
            alignItems: 'center',
            gap: '6px',
            padding: '3px 9px',
            borderRadius: '999px',
            background: '#ecfdf5',
            color: '#059669',
            fontSize: '11.5px',
            fontWeight: 700,
            width: 'fit-content',
          }}
        >
          <span
            style={{
              width: '7px',
              height: '7px',
              borderRadius: '50%',
              background: '#10b981',
            }}
          />
          Đang sử dụng
        </span>
        {isValidDate && parsedDate && (
          <span style={{ fontSize: '11px', color: '#64748b' }}>
            Đăng nhập: {formatExactDateTime(parsedDate)}
          </span>
        )}
      </div>
    );
  }

  if (!isValidDate || !parsedDate) {
    return (
      <span style={{ fontSize: '12px', color: '#94a3b8', fontWeight: 500 }}>
        Chưa từng đăng nhập
      </span>
    );
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '2px' }}>
      <span style={{ fontSize: '12px', fontWeight: 600, color: '#475569' }}>
        {formatRelativeOffline(parsedDate)}
      </span>
      <span style={{ fontSize: '11px', color: '#94a3b8' }}>
        Lần cuối: {formatExactDateTime(parsedDate)}
      </span>
    </div>
  );
};


import React from 'react';

interface UserActivityBadgeProps {
  isOnline?: boolean;
  lastLoginAt?: string | Date | null;
}

const formatCompactDateTime = (date: Date): string => {
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${pad(date.getHours())}:${pad(date.getMinutes())} ${pad(date.getDate())}/${pad(
    date.getMonth() + 1
  )}/${date.getFullYear()}`;
};

const formatRelativeOffline = (date: Date): string => {
  const diffMs = Math.max(0, Date.now() - date.getTime());
  const mins = Math.floor(diffMs / 60000);
  if (mins < 1) return 'Vừa xong';
  if (mins < 60) return `${mins} phút trước`;
  const hours = Math.floor(mins / 60);
  if (hours < 24) return `${hours} giờ trước`;
  const days = Math.floor(hours / 24);
  return `${days} ngày trước`;
};

export const UserActivityBadge: React.FC<UserActivityBadgeProps> = ({
  isOnline = false,
  lastLoginAt,
}) => {
  const parsedDate = lastLoginAt ? new Date(lastLoginAt) : null;
  const isValidDate = Boolean(parsedDate && !Number.isNaN(parsedDate.getTime()));

  if (isOnline) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: '3px', whiteSpace: 'nowrap' }}>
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
            whiteSpace: 'nowrap',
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
          Đang hoạt động
        </span>
        {isValidDate && parsedDate && (
          <span style={{ fontSize: '11px', color: '#64748b', whiteSpace: 'nowrap' }}>
            Lúc {formatCompactDateTime(parsedDate)}
          </span>
        )}
      </div>
    );
  }

  if (!isValidDate || !parsedDate) {
    return (
      <span style={{ fontSize: '12px', color: '#94a3b8', fontWeight: 500, whiteSpace: 'nowrap' }}>
        Chưa hoạt động
      </span>
    );
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '3px', whiteSpace: 'nowrap' }}>
      <span
        style={{
          display: 'inline-flex',
          alignItems: 'center',
          gap: '6px',
          padding: '2px 8px',
          borderRadius: '999px',
          background: '#f1f5f9',
          color: '#475569',
          fontSize: '11.5px',
          fontWeight: 600,
          width: 'fit-content',
          whiteSpace: 'nowrap',
        }}
      >
        <span
          style={{
            width: '7px',
            height: '7px',
            borderRadius: '50%',
            background: '#94a3b8',
          }}
        />
        Off • {formatRelativeOffline(parsedDate)}
      </span>
      <span style={{ fontSize: '11px', color: '#94a3b8', whiteSpace: 'nowrap' }}>
        {formatCompactDateTime(parsedDate)}
      </span>
    </div>
  );
};

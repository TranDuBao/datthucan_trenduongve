import React, { useEffect, useRef, useState } from 'react';
import QRCode from 'qrcode';
import { Copy, Check, Download, QrCode } from 'lucide-react';
import { Modal } from './Modal';

interface BrandedAppQrCodeProps {
  downloadUrl: string;
  version?: string;
  apkName?: string;
}

function drawRoundedRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number
) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}

function renderBrandedQrToCanvas(canvas: HTMLCanvasElement, url: string) {
  const qr = QRCode.create(url, { errorCorrectionLevel: 'H' });
  const modules = qr.modules;
  const count = modules.size;
  const size = 560;
  const padding = 36;
  const cellSize = (size - padding * 2) / count;

  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d');
  if (!ctx) return;

  // White card background
  ctx.fillStyle = '#FFFFFF';
  ctx.fillRect(0, 0, size, size);

  // Subtle orange outer frame
  ctx.strokeStyle = '#FED7AA';
  ctx.lineWidth = 6;
  drawRoundedRect(ctx, 10, 10, size - 20, size - 20, 28);
  ctx.stroke();

  // Center logo clear zone (kept within H-level 30% error tolerance)
  const centerBoxW = size * 0.28;
  const centerBoxH = size * 0.14;
  const centerX = (size - centerBoxW) / 2;
  const centerY = (size - centerBoxH) / 2;

  for (let row = 0; row < count; row++) {
    for (let col = 0; col < count; col++) {
      if (!modules.get(row, col)) continue;
      const x = padding + col * cellSize;
      const y = padding + row * cellSize;

      // Skip modules behind center logo box
      if (
        x + cellSize > centerX - 6 &&
        x < centerX + centerBoxW + 6 &&
        y + cellSize > centerY - 6 &&
        y < centerY + centerBoxH + 6
      ) {
        continue;
      }

      // Finder patterns (3 corners) in slightly deeper orange
      const isFinder =
        (row < 7 && col < 7) ||
        (row < 7 && col >= count - 7) ||
        (row >= count - 7 && col < 7);

      ctx.fillStyle = isFinder ? '#EA580C' : '#FC6011';
      drawRoundedRect(ctx, x + 0.4, y + 0.4, cellSize - 0.8, cellSize - 0.8, cellSize * 0.22);
      ctx.fill();
    }
  }

  // Center badge with FoodRoute brand name
  ctx.fillStyle = '#FFFFFF';
  drawRoundedRect(ctx, centerX, centerY, centerBoxW, centerBoxH, 16);
  ctx.fill();
  ctx.strokeStyle = '#FC6011';
  ctx.lineWidth = 3;
  ctx.stroke();

  ctx.textBaseline = 'middle';
  ctx.font = '900 26px "Segoe UI", system-ui, sans-serif';
  const textFood = 'Food';
  const textRoute = 'Route';
  const textDot = '.';
  const wFood = ctx.measureText(textFood).width;
  const wRoute = ctx.measureText(textRoute).width;
  const wDot = ctx.measureText(textDot).width;
  const totalW = wFood + wRoute + wDot;
  let cursorX = size / 2 - totalW / 2;
  const textY = size / 2 + 1;

  ctx.fillStyle = '#FC6011';
  ctx.fillText(textFood, cursorX, textY);
  cursorX += wFood;

  ctx.fillStyle = '#0F172A';
  ctx.fillText(textRoute, cursorX, textY);
  cursorX += wRoute;

  ctx.fillStyle = '#F59E0B';
  ctx.fillText(textDot, cursorX, textY);
}

export const BrandedAppQrCode: React.FC<BrandedAppQrCodeProps> = ({
  downloadUrl,
  version,
  apkName,
}) => {
  const thumbCanvasRef = useRef<HTMLCanvasElement | null>(null);
  const modalCanvasRef = useRef<HTMLCanvasElement | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [copiedImg, setCopiedImg] = useState(false);

  useEffect(() => {
    if (thumbCanvasRef.current && downloadUrl) {
      renderBrandedQrToCanvas(thumbCanvasRef.current, downloadUrl);
    }
  }, [downloadUrl]);

  useEffect(() => {
    if (modalOpen && modalCanvasRef.current && downloadUrl) {
      // Wait 1 frame for modal DOM mount
      requestAnimationFrame(() => {
        if (modalCanvasRef.current) {
          renderBrandedQrToCanvas(modalCanvasRef.current, downloadUrl);
        }
      });
    }
  }, [modalOpen, downloadUrl]);

  const handleCopyQrImage = async () => {
    const canvas = modalCanvasRef.current || thumbCanvasRef.current;
    if (!canvas) return;
    try {
      const blob = await new Promise<Blob | null>((resolve) =>
        canvas.toBlob((b) => resolve(b), 'image/png')
      );
      if (!blob) throw new Error('Không tạo được ảnh PNG');
      if (navigator.clipboard && 'ClipboardItem' in window) {
        await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]);
        setCopiedImg(true);
        setTimeout(() => setCopiedImg(false), 2500);
      } else {
        handleDownloadQrImage();
      }
    } catch {
      handleDownloadQrImage();
    }
  };

  const handleDownloadQrImage = () => {
    const canvas = modalCanvasRef.current || thumbCanvasRef.current;
    if (!canvas) return;
    const dataUrl = canvas.toDataURL('image/png');
    const link = document.createElement('a');
    link.href = dataUrl;
    link.download = `FoodRoute_QR_${version || 'latest'}.png`;
    link.click();
  };

  return (
    <>
      <button
        type="button"
        onClick={() => setModalOpen(true)}
        title="Bấm để xem & copy mã QR tải ứng dụng"
        style={{
          display: 'inline-flex',
          alignItems: 'center',
          gap: '8px',
          padding: '4px 10px 4px 5px',
          borderRadius: '10px',
          background: 'rgba(255,255,255,0.1)',
          border: '1px solid rgba(255,255,255,0.18)',
          cursor: 'pointer',
          color: '#ffffff',
          transition: 'all 0.2s',
        }}
      >
        <div
          style={{
            width: '40px',
            height: '40px',
            borderRadius: '7px',
            overflow: 'hidden',
            background: '#ffffff',
            flexShrink: 0,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <canvas
            ref={thumbCanvasRef}
            style={{ width: '40px', height: '40px', display: 'block' }}
          />
        </div>
        <div style={{ textAlign: 'left', lineHeight: 1.2 }}>
          <div style={{ fontSize: '11.5px', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '4px' }}>
            <QrCode size={12} color="#fb923c" />
            <span>Mã QR Tải App</span>
          </div>
          <div style={{ fontSize: '10.5px', color: '#94a3b8' }}>Bấm để copy</div>
        </div>
      </button>

      <Modal
        isOpen={modalOpen}
        onClose={() => setModalOpen(false)}
        title="Mã QR Tải Ứng Dụng FoodRoute"
        maxWidth="420px"
      >
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: '16px', padding: '6px 0' }}>
          <div
            style={{
              padding: '10px',
              borderRadius: '18px',
              background: '#fff7ed',
              border: '1px solid #fed7aa',
              boxShadow: '0 8px 24px rgba(252,96,17,0.12)',
            }}
          >
            <canvas
              ref={modalCanvasRef}
              style={{ width: '250px', height: '250px', display: 'block', borderRadius: '12px' }}
            />
          </div>

          <div style={{ textAlign: 'center' }}>
            <div style={{ fontSize: '14px', fontWeight: 700, color: '#0f172a' }}>
              Quét bằng Camera hoặc Zalo để tải APK ({version || 'Mới nhất'})
            </div>
            <div style={{ fontSize: '12px', color: '#64748b', marginTop: '4px' }}>
              Tệp hiện tại: <strong>{apkName || 'FoodRoute.apk'}</strong> • Tự động cập nhật khi có bản mới
            </div>
          </div>

          <div style={{ display: 'flex', gap: '10px', width: '100%' }}>
            <button
              type="button"
              onClick={handleCopyQrImage}
              className="btn btn-primary"
              style={{
                flex: 1,
                display: 'inline-flex',
                alignItems: 'center',
                justifyContent: 'center',
                gap: '6px',
                borderRadius: '10px',
                background: copiedImg ? '#10b981' : '#fc6011',
                borderColor: copiedImg ? '#10b981' : '#fc6011',
              }}
            >
              {copiedImg ? <Check size={16} /> : <Copy size={16} />}
              <span>{copiedImg ? 'Đã copy ảnh QR!' : 'Copy Ảnh QR'}</span>
            </button>

            <button
              type="button"
              onClick={handleDownloadQrImage}
              className="btn btn-outline"
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                justifyContent: 'center',
                gap: '6px',
                borderRadius: '10px',
              }}
            >
              <Download size={16} />
              <span>Tải PNG</span>
            </button>
          </div>
        </div>
      </Modal>
    </>
  );
};


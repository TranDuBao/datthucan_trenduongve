export interface EmailTemplateFields {
  slogan: string;
  heading: string;
  introText: string;
  closingText: string;
  footerNote: string;
  hotline: string;
}

export const DEFAULT_TEMPLATE_FIELDS: EmailTemplateFields = {
  slogan: 'Món ngon dọc đường đi, Đặt món trước, ghé là có.',
  heading: 'Cảm ơn bạn đã ghé {{tenQuan}}! 🙏',
  introText: 'Xin chào {{tenKhachHang}}, đơn {{tenSanPham}} của bạn đã được giao thành công.',
  closingText: 'Hẹn gặp lại bạn trên hành trình tiếp theo! 🛵',
  footerNote: 'Đây là email tự động từ FoodRoute. Vui lòng không trả lời thư này.',
  hotline: '1900 6868',
};

function escapeHtml(raw: string): string {
  return raw
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

/**
 * Parse stored HTML template back into friendly plain-text form fields.
 * Falls back to defaults for any missing section.
 */
export function parseHtmlToFields(html: string): EmailTemplateFields {
  if (!html || typeof window === 'undefined') return { ...DEFAULT_TEMPLATE_FIELDS };
  try {
    const doc = new DOMParser().parseFromString(html, 'text/html');
    const h2 = doc.querySelector('h2')?.textContent?.trim();
    const paragraphs = Array.from(doc.querySelectorAll('p')).map((p) => p.textContent?.trim() || '');

    // Slogan can be in .fr-slogan or the second div inside the gradient header
    const header = doc.querySelector('div[style*="linear-gradient"]');
    const sloganEl =
      header?.querySelector('.fr-slogan')?.textContent?.trim() ||
      header?.children?.[1]?.textContent?.trim();

    // Footer is the last div with background:#f1f5f9
    const footer = doc.querySelector('div[style*="#f1f5f9"]');
    const footerRaw = footer?.textContent?.replace(/\s+/g, ' ').trim() || '';
    const hotlineMatch = footerRaw.match(/hotline:\s*([0-9\s.+()-]+)/i);
    const footerNoteMatch = footerRaw.split(/Cần trợ giúp\?/i)[0]?.trim();

    return {
      slogan: sloganEl || DEFAULT_TEMPLATE_FIELDS.slogan,
      heading: h2 || DEFAULT_TEMPLATE_FIELDS.heading,
      introText: paragraphs[0] || DEFAULT_TEMPLATE_FIELDS.introText,
      closingText: paragraphs[1] || DEFAULT_TEMPLATE_FIELDS.closingText,
      footerNote: footerNoteMatch || DEFAULT_TEMPLATE_FIELDS.footerNote,
      hotline: hotlineMatch?.[1]?.trim() || DEFAULT_TEMPLATE_FIELDS.hotline,
    };
  } catch {
    return { ...DEFAULT_TEMPLATE_FIELDS };
  }
}

/**
 * Build clean, responsive HTML email from plain-text form fields.
 */
export function buildHtmlFromFields(fields: EmailTemplateFields): string {
  const slogan = escapeHtml(fields.slogan.trim() || DEFAULT_TEMPLATE_FIELDS.slogan);
  const heading = escapeHtml(fields.heading.trim() || DEFAULT_TEMPLATE_FIELDS.heading);
  const intro = escapeHtml(fields.introText.trim() || DEFAULT_TEMPLATE_FIELDS.introText)
    .replace(/\{\{tenKhachHang\}\}/g, '<strong>{{tenKhachHang}}</strong>')
    .replace(/\{\{tenSanPham\}\}/g, '<strong>{{tenSanPham}}</strong>')
    .replace(/#?\{\{maDonHang\}\}/g, '<strong>#{{maDonHang}}</strong>');
  const closing = escapeHtml(fields.closingText.trim() || DEFAULT_TEMPLATE_FIELDS.closingText);
  const footerNote = escapeHtml(fields.footerNote.trim() || DEFAULT_TEMPLATE_FIELDS.footerNote);
  const hotline = escapeHtml(fields.hotline.trim() || DEFAULT_TEMPLATE_FIELDS.hotline);

  return `<div style="font-family:'Segoe UI',Tahoma,sans-serif;max-width:580px;margin:0 auto;background:#fff;border-radius:16px;overflow:hidden;border:1px solid #e2e8f0;">
  <div style="background:linear-gradient(135deg,#FF4200 0%,#FF5714 50%,#FF6D22 100%);padding:26px 24px;color:#fff;">
    <table width="100%" border="0" cellpadding="0" cellspacing="0" style="border-collapse:collapse;">
      <tr>
        <td align="left" valign="middle">
          <div style="font-size:28px;font-weight:900;letter-spacing:-0.5px;line-height:1.1;margin:0;color:#fff;">FoodRoute<span style="color:#FFD54F;">.</span></div>
          <div class="fr-slogan" style="margin-top:6px;font-size:13px;font-weight:500;opacity:0.95;line-height:1.4;color:#fff;">${slogan}</div>
        </td>
        <td align="right" valign="middle" width="120" style="width:120px;">
          <div style="display:inline-block;background:rgba(255,255,255,0.18);border-radius:50%;padding:6px;">
            <img src="https://res.cloudinary.com/qla1kfvo/image/upload/w_220,f_png,q_auto/v1794970961/foodroute/branding/commuter_scooter_email.png" alt="FoodRoute" width="96" height="100" style="display:block;width:96px;max-width:96px;height:auto;border:0;outline:none;text-decoration:none;" />
          </div>
        </td>
      </tr>
    </table>
  </div>
  <div style="padding:28px 24px;">
    <h2 style="margin:0 0 10px;font-size:20px;color:#0f172a;">${heading}</h2>
    <p style="font-size:14px;color:#475569;margin:0 0 16px;">${intro}</p>
    <div style="background:#fff7ed;border:1px solid #fed7aa;border-radius:12px;padding:16px;margin-bottom:20px;">
      <div style="font-size:13px;color:#9a3412;font-weight:700;margin-bottom:8px;">💳 Điểm thành viên</div>
      <div style="font-size:14px;color:#475569;">Đơn hàng này bạn được cộng thêm <strong style="color:#ea580c;">+{{diemCong}} điểm</strong></div>
      <div style="font-size:14px;color:#475569;margin-top:4px;">Tổng điểm tích lũy: <strong style="color:#ea580c;">{{tongDiem}} điểm</strong> — Hạng <strong>{{hangThanhVien}}</strong></div>
    </div>
    <div style="background:#f8fafc;border-radius:10px;padding:14px;margin-bottom:20px;">
      <div style="font-size:13px;color:#334155;font-weight:700;margin-bottom:6px;">🧾 Tổng thanh toán</div>
      <div style="font-size:22px;font-weight:900;color:#FC6011;">{{tongTien}}</div>
    </div>
    <p style="font-size:13px;color:#64748b;">${closing}</p>
  </div>
  <div style="background:#f1f5f9;padding:14px 24px;text-align:center;font-size:12px;color:#94a3b8;">
    ${footerNote}<br>
    Cần trợ giúp? Liên hệ hotline: <strong>${hotline}</strong>
  </div>
</div>`;
}


/** Format VND currency for email/display */
export class FormatUtils {
  static formatVND(amount: number): string {
    if (!amount || isNaN(amount)) return '0đ';
    return new Intl.NumberFormat('vi-VN').format(Math.round(amount)) + 'đ';
  }
}


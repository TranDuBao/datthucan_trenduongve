import assert from 'assert';
import { AppDataSource } from '../config/database';
import { VoucherService } from '../services/voucher_service';
import { VoucherModel } from '../models/voucher_model';
import { KhachHangModel } from '../models/khach_hang_model';
import { KhachHangVoucherModel } from '../models/khach_hang_voucher_model';

async function runTests() {
  const service = new VoucherService();

  // Test 1: computeVoucherStatus detects HET_HAN and HET_LUOT
  const expiredVoucher = {
    trangThai: 'HOAT_DONG',
    ngayBatDau: new Date(Date.now() - 86400000 * 5),
    ngayHetHan: new Date(Date.now() - 1000),
    soLuongToiDa: 10,
    soLuongDaSuDung: 0,
  } as VoucherModel;
  assert.strictEqual(service.computeVoucherStatus(expiredVoucher), 'HET_HAN');

  const exhaustedVoucher = {
    trangThai: 'HOAT_DONG',
    ngayBatDau: new Date(Date.now() - 86400000),
    ngayHetHan: new Date(Date.now() + 86400000),
    soLuongToiDa: 2,
    soLuongDaSuDung: 2,
  } as VoucherModel;
  assert.strictEqual(service.computeVoucherStatus(exhaustedVoucher), 'HET_LUOT');

  // Test 2: collectVoucher reserves 1 slot (increments soLuongDaLuu & soLuongDaSuDung)
  const voucherInStore: any = {
    maVoucher: 10,
    maCode: 'TEST10',
    tenVoucher: 'Giam 10k',
    maQuan: 1,
    trangThai: 'HOAT_DONG',
    loaiGiam: 'VND',
    giamGia: 10000,
    dieuKienDonToiThieu: 0,
    ngayBatDau: new Date(Date.now() - 60000),
    ngayHetHan: new Date(Date.now() + 86400000),
    soLuongToiDa: 1,
    soLuongDaLuu: 0,
    soLuongDaSuDung: 0,
  };
  const walletRows: any[] = [];
  const khRow = { maKhachHang: 101, maTaiKhoan: 501, hoTen: 'Khach A' };

  const fakeManager: any = {
    findOne: async (model: any, opts: any) => {
      if (model === VoucherModel) {
        if (opts?.where?.maVoucher === voucherInStore.maVoucher || opts?.where?.maCode === voucherInStore.maCode) {
          return voucherInStore;
        }
        return null;
      }
      if (model === KhachHangModel) return khRow;
      if (model === KhachHangVoucherModel) {
        return (
          walletRows.find(
            (r) => r.maKhachHang === opts.where.maKhachHang && r.maVoucher === opts.where.maVoucher
          ) || null
        );
      }
      return null;
    },
    create: (_model: any, data: any) => ({ ...data }),
    save: async (entityOrModel: any, maybeEntity?: any) => {
      const entity = maybeEntity ?? entityOrModel;
      if (entity.maVoucher && entity.maKhachHang !== undefined) {
        const idx = walletRows.findIndex(
          (r) => r.maKhachHang === entity.maKhachHang && r.maVoucher === entity.maVoucher
        );
        if (idx === -1) walletRows.push(entity);
        else walletRows[idx] = entity;
      }
      return entity;
    },
  };

  (AppDataSource as any).transaction = async (cb: any) => cb(fakeManager);

  const collectRes = await service.collectVoucher(501, 10);
  assert.strictEqual(collectRes.collected, true);
  assert.strictEqual(voucherInStore.soLuongDaLuu, 1, 'soLuongDaLuu must increment on collect');
  assert.strictEqual(voucherInStore.soLuongDaSuDung, 1, 'soLuongDaSuDung must increment on collect');

  // Test 3: Using the already-collected last-slot voucher at checkout succeeds without double-decrementing
  const applySaved = await service.applyAndIncrementVoucherUsageInTransaction(
    fakeManager,
    'TEST10',
    1,
    50000,
    101
  );
  assert.strictEqual(applySaved.discountAmount, 10000);
  assert.strictEqual(voucherInStore.soLuongDaSuDung, 1, 'must NOT double-increment when already reserved on save');
  assert.strictEqual(walletRows[0].daSuDung, true, 'wallet entry must be marked daSuDung=true');

  // Test 4: Re-using the same voucher by same customer is rejected
  let reuseRejected = false;
  try {
    await service.applyAndIncrementVoucherUsageInTransaction(fakeManager, 'TEST10', 1, 50000, 101);
  } catch (e: any) {
    reuseRejected = e.message.includes('đã sử dụng');
  }
  assert.strictEqual(reuseRejected, true, 're-using already-used voucher must throw');

  // Test 5: Another customer (unsaved) trying to use exhausted voucher is rejected
  let exhaustedRejected = false;
  try {
    await service.applyAndIncrementVoucherUsageInTransaction(fakeManager, 'TEST10', 1, 50000, 999);
  } catch (e: any) {
    exhaustedRejected = e.message.includes('hết lượt');
  }
  assert.strictEqual(exhaustedRejected, true, 'exhausted voucher must be rejected for unsaved customer');

  // Test 6: Direct use (without saving) increments soLuongDaSuDung by 1
  voucherInStore.soLuongToiDa = 5;
  const applyDirect = await service.applyAndIncrementVoucherUsageInTransaction(
    fakeManager,
    'TEST10',
    1,
    50000,
    202
  );
  assert.strictEqual(applyDirect.discountAmount, 10000);
  assert.strictEqual(voucherInStore.soLuongDaSuDung, 2, 'direct use must increment soLuongDaSuDung');

  console.log('ALL VOUCHER LIFECYCLE TESTS PASSED (6/6)');
}

runTests().catch((err) => {
  console.error('TEST FAILED:', err);
  process.exit(1);
});


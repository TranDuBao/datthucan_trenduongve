/**
 * Unit test kiểm thử ranh giới khoảng cách (500m, 799m, 800m, 801m, 1499m, 1500m, 1501m, rỗng)
 * cho hàm RestaurantService.getRestaurantsAlongRoute.
 * Chạy: npm run build && node tests/route-boundary.test.js
 */
const { RestaurantService } = require('../dist/services/restaurant_service');

(async () => {
  const svc = new RestaurantService();
  const baseLat = 10.77;
  const route = [
    { lat: baseLat, lng: 106.69 },
    { lat: baseLat, lng: 106.71 },
  ];

  const makeStore = (id, meters) => ({
    maQuan: id,
    tenQuan: `Store_${meters}m`,
    lat: baseLat + meters / 110540,
    lng: 106.70,
    isDeleted: false,
    trangThai: 'mở cửa',
  });

  const testDistances = [500, 799, 800, 801, 1499, 1500, 1501];
  const stores = testDistances.map((m, i) => makeStore(i + 1, m));

  svc.cuaHangRepo = {
    createQueryBuilder: () => ({
      where() { return this; },
      andWhere() { return this; },
      getMany: async () => stores,
    }),
    manager: {
      createQueryBuilder: () => ({
        select() { return this; },
        from() { return this; },
        where() { return this; },
        getRawMany: async () => [],
      }),
    },
  };

  svc.monAnRepo = {
    createQueryBuilder: () => ({
      where() { return this; },
      andWhere() { return this; },
      getMany: async () => [],
    }),
  };

  const res800 = await svc.getRestaurantsAlongRoute(route, 800, '');
  const res1500 = await svc.getRestaurantsAlongRoute(route, 1500, '');

  svc.cuaHangRepo.createQueryBuilder = () => ({
    where() { return this; },
    andWhere() { return this; },
    getMany: async () => [],
  });
  const resEmpty = await svc.getRestaurantsAlongRoute(route, 800, '');

  const raw800 = ((baseLat + 800 / 110540) - baseLat) * 110540;

  const checks = [
    ['[1] 500m  (nguong 800m)  :', res800.some((s) => s.tenQuan === 'Store_500m'), 'Thuoc tap ung vien', ''],
    ['[2] 799m  (nguong 800m)  :', res800.some((s) => s.tenQuan === 'Store_799m'), 'Thuoc tap ung vien', ''],
    ['[3] 800m  (nguong 800m)  :', res800.some((s) => s.tenQuan === 'Store_800m'), 'Thuoc tap ung vien (dung sai float64)', `Bi loai do sai so float64: ${raw800} m > 800`],
    ['[4] 801m  (nguong 800m)  :', !res800.some((s) => s.tenQuan === 'Store_801m'), 'Ngoai tap ung vien', ''],
    ['[5] 1499m (nguong 1500m) :', res1500.some((s) => s.tenQuan === 'Store_1499m'), 'Thuoc tap ung vien', ''],
    ['[6] 1500m (nguong 1500m) :', res1500.some((s) => s.tenQuan === 'Store_1500m'), 'Thuoc tap ung vien', ''],
    ['[7] 1501m (nguong 1500m) :', !res1500.some((s) => s.tenQuan === 'Store_1501m'), 'Ngoai tap ung vien', ''],
    ['[8] Khong co cua hang    :', resEmpty.length === 0, 'Danh sach rong []', ''],
  ];

  console.log('=== KIEM THU RANH GIOI KHOANG CACH (8 KICH BAN) ===');
  for (const [label, ok, passDetail, failDetail] of checks) {
    const suffix = ok ? passDetail : failDetail;
    console.log(label, ok ? (suffix ? `PASS (${suffix})` : 'PASS') : (suffix ? `FAIL (${suffix})` : 'FAIL'));
  }
  const passCount = checks.filter(([, ok]) => ok).length;
  const total = checks.length;
  const failCount = total - passCount;
  console.log('--------------------------------------------------');
  console.log(`Tong ket: ${passCount}/${total} PASS (${((passCount / total) * 100).toFixed(1)}%) | ${failCount}/${total} FAIL (${((failCount / total) * 100).toFixed(1)}%)`);
  if (failCount > 0) process.exitCode = 1;
})();


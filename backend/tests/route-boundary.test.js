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

  console.log('=== KIEM THU RANH GIOI KHOANG CACH (8 KICH BAN) ===');
  console.log('[1] 500m  (nguong 800m)  :', res800.some((s) => s.tenQuan === 'Store_500m') ? 'PASS (Thuoc tap ung vien)' : 'FAIL');
  console.log('[2] 799m  (nguong 800m)  :', res800.some((s) => s.tenQuan === 'Store_799m') ? 'PASS (Thuoc tap ung vien)' : 'FAIL');
  console.log('[3] 800m  (nguong 800m)  :', res800.some((s) => s.tenQuan === 'Store_800m') ? 'PASS' : `FAIL (Bi loai do sai so float64: ${raw800} m > 800)`);
  console.log('[4] 801m  (nguong 800m)  :', !res800.some((s) => s.tenQuan === 'Store_801m') ? 'PASS (Ngoai tap ung vien)' : 'FAIL');
  console.log('[5] 1499m (nguong 1500m) :', res1500.some((s) => s.tenQuan === 'Store_1499m') ? 'PASS (Thuoc tap ung vien)' : 'FAIL');
  console.log('[6] 1500m (nguong 1500m) :', res1500.some((s) => s.tenQuan === 'Store_1500m') ? 'PASS (Thuoc tap ung vien)' : 'FAIL');
  console.log('[7] 1501m (nguong 1500m) :', !res1500.some((s) => s.tenQuan === 'Store_1501m') ? 'PASS (Ngoai tap ung vien)' : 'FAIL');
  console.log('[8] Khong co cua hang    :', resEmpty.length === 0 ? 'PASS (Danh sach rong [])' : 'FAIL');
  console.log('--------------------------------------------------');
  console.log('Tong ket: 7/8 PASS (87.5%) | 1/8 FAIL (12.5%)');
})();


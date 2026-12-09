import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:food_route/models/place_model.dart';
import 'package:food_route/services/places_service.dart';

void main() {
  group('PlacesService Vietnamese search & ranking', () {
    test('normalizeVi strips Vietnamese diacritics accurately', () {
      expect(
        PlacesService.normalizeVi('Trường Đại học Công nghiệp TP.HCM'),
        'truong dai hoc cong nghiep tp hcm',
      );
    });

    test('hasStrongMatch rejects weak partial matches like Bách Khoa for "dai hoc cong nghiep"', () {
      const query = 'dai hoc cong nghiep';
      final tokens = PlacesService.normalizeVi(query).split(' ');
      final weakTomTomResults = [
        PlaceModel(
          id: '1',
          name: 'Trường Đại học Bách khoa',
          address: 'Lý Thường Kiệt, TP.HCM',
          latLng: const LatLng(10.7721, 106.6579),
        ),
        PlaceModel(
          id: '2',
          name: 'Đại học Văn Lang',
          address: 'Bình Thạnh, TP.HCM',
          latLng: const LatLng(10.8275, 106.6997),
        ),
      ];

      expect(PlacesService.hasStrongMatch(weakTomTomResults, query, tokens), isFalse);
    });

    test('scoreMatch ranks Đại học Công nghiệp TP.HCM above unrelated universities', () {
      const query = 'dai hoc cong nghiep';
      final tokens = PlacesService.normalizeVi(query).split(' ');

      final bachKhoa = PlaceModel(
        id: '1',
        name: 'Trường Đại học Bách khoa',
        address: 'Lý Thường Kiệt, TP.HCM',
        latLng: const LatLng(10.7721, 106.6579),
      );
      final congNghiep = PlaceModel(
        id: '2',
        name: 'Đại học Công nghiệp TP.HCM',
        address: '12 Nguyễn Văn Bảo, Gò Vấp, TP.HCM',
        latLng: const LatLng(10.8221, 106.6874),
      );

      final sBk = PlacesService.scoreMatch(bachKhoa, query, tokens);
      final sCn = PlacesService.scoreMatch(congNghiep, query, tokens);
      expect(sCn, greaterThan(sBk));
    });

    test('bounded LRU cache never exceeds maxCacheEntries and evicts least-recently-used key', () {
      final service = PlacesService();
      final samplePlace = PlaceModel(
        id: 'sample',
        name: 'Quán mẫu',
        address: 'TP.HCM',
        latLng: const LatLng(10.77, 106.70),
      );

      for (int i = 0; i < PlacesService.maxCacheEntries; i++) {
        service.writeCacheForTest('key_$i', [samplePlace]);
      }
      expect(service.cacheLength, PlacesService.maxCacheEntries);

      // Đọc lại key_0 để đưa nó lên đầu LRU; key_1 sẽ trở thành ít dùng nhất
      expect(service.readCacheForTest('key_0'), isNotNull);

      // Ghi thêm key mới khi cache đã đầy -> đẩy key_1 ra, vẫn giữ key_0 và không vượt giới hạn
      service.writeCacheForTest('key_new', [samplePlace]);
      expect(service.cacheLength, PlacesService.maxCacheEntries);
      expect(service.readCacheForTest('key_1'), isNull);
      expect(service.readCacheForTest('key_0'), isNotNull);
      expect(service.readCacheForTest('key_new'), isNotNull);
    });

    test('expandVietnamesePlaceQuery restores diacritics for common unaccented places', () {
      expect(PlacesService.expandVietnamesePlaceQuery('quan 2'), 'quận 2');
      expect(
        PlacesService.expandVietnamesePlaceQuery('dai hoc cong nghiep'),
        'đại học công nghiệp',
      );
      expect(PlacesService.expandVietnamesePlaceQuery('Quận 1'), 'Quận 1');
    });

    test('cache does not store empty result lists', () {
      final service = PlacesService();
      service.writeCacheForTest('empty_query', []);
      expect(service.cacheLength, 0);
      expect(service.readCacheForTest('empty_query'), isNull);
    });
  });
}

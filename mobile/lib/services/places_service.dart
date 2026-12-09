import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/place_model.dart';
import '../config/api_config.dart';

class _CachedSearchEntry {
  final List<PlaceModel> results;
  final DateTime expiresAt;
  const _CachedSearchEntry(this.results, this.expiresAt);
}

class PlacesService {
  static const Duration _searchTimeout = Duration(seconds: 6);
  static const Duration _photonTimeout = Duration(seconds: 4);
  static const Duration _reverseTimeout = Duration(seconds: 6);
  static const int maxCacheEntries = 30;
  static const Duration _cacheTtl = Duration(minutes: 10);

  // Bounded LRU cache trong RAM: giới hạn tối đa maxCacheEntries mục để không bao giờ tràn bộ nhớ
  final Map<String, _CachedSearchEntry> _searchCache = {};

  @visibleForTesting
  int get cacheLength => _searchCache.length;

  @visibleForTesting
  List<PlaceModel>? readCacheForTest(String key) {
    final entry = _searchCache[key];
    if (entry == null) return null;
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _searchCache.remove(key);
      return null;
    }
    // Làm mới vị trí LRU
    _searchCache.remove(key);
    _searchCache[key] = entry;
    return entry.results;
  }

  @visibleForTesting
  void writeCacheForTest(String key, List<PlaceModel> results) {
    if (results.isEmpty) return;
    _searchCache.remove(key);
    while (_searchCache.length >= maxCacheEntries) {
      _searchCache.remove(_searchCache.keys.first);
    }
    _searchCache[key] = _CachedSearchEntry(
      List.unmodifiable(results),
      DateTime.now().add(_cacheTtl),
    );
  }

  /// Bổ sung dấu tiếng Việt cho các từ khóa địa danh phổ biến khi người dùng gõ không dấu
  /// giúp TomTom Search (`vi-VN`) khớp chính xác và nhanh hơn (VD: "quan 2" -> "quận 2").
  @visibleForTesting
  static String expandVietnamesePlaceQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    // Nếu người dùng đã tự gõ có dấu thì giữ nguyên
    if (trimmed != normalizeVi(trimmed)) return trimmed;

    var expanded = ' ${trimmed.toLowerCase()} ';
    const replacements = <String, String>{
      ' dai hoc ': ' đại học ',
      ' cong nghiep ': ' công nghiệp ',
      ' bach khoa ': ' bách khoa ',
      ' kinh te ': ' kinh tế ',
      ' su pham ': ' sư phạm ',
      ' y duoc ': ' y dược ',
      ' van lang ': ' văn lang ',
      ' quan ': ' quận ',
      ' phuong ': ' phường ',
      ' duong ': ' đường ',
      ' cho ': ' chợ ',
      ' benh vien ': ' bệnh viện ',
      ' cong vien ': ' công viên ',
      ' nga tu ': ' ngã tư ',
      ' binh thanh ': ' bình thạnh ',
      ' go vap ': ' gò vấp ',
      ' tan binh ': ' tân bình ',
      ' tan phu ': ' tân phú ',
      ' thu duc ': ' thủ đức ',
      ' phu nhuan ': ' phú nhuận ',
      ' binh tan ': ' bình tân ',
      ' ben thanh ': ' bến thành ',
      ' sai gon ': ' sài gòn ',
      ' ho chi minh ': ' hồ chí minh ',
    };
    replacements.forEach((k, v) {
      expanded = expanded.replaceAll(k, v);
    });
    return expanded.trim();
  }

  /// Bỏ dấu tiếng Việt để so khớp từ khóa không dấu chính xác
  @visibleForTesting
  static String normalizeVi(String input) {
    var s = input.toLowerCase().trim();
    const withDiacritics =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutDiacritics =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final ch = s[i];
      final idx = withDiacritics.indexOf(ch);
      buf.write(idx >= 0 ? withoutDiacritics[idx] : ch);
    }
    return buf
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Chấm điểm mức độ khớp giữa kết quả và truy vấn (ưu tiên khớp đủ từ khóa và khớp ở tên)
  @visibleForTesting
  static int scoreMatch(PlaceModel place, String normQuery, List<String> tokens) {
    if (tokens.isEmpty) return 0;
    final normName = normalizeVi(place.name);
    final normAll = '$normName ${normalizeVi(place.address)}';

    int score = 0;
    int matchedTokens = 0;
    for (final t in tokens) {
      if (normName.contains(t)) {
        matchedTokens++;
        score += 3;
      } else if (normAll.contains(t)) {
        matchedTokens++;
        score += 1;
      }
    }
    if (normName.contains(normQuery)) {
      score += 10;
    } else if (normAll.contains(normQuery)) {
      score += 5;
    }
    if (matchedTokens == tokens.length) {
      score += 8;
    }
    return score;
  }

  @visibleForTesting
  static bool hasStrongMatch(
    List<PlaceModel> list,
    String normQuery,
    List<String> tokens,
  ) {
    if (list.isEmpty || tokens.isEmpty) return false;
    final requiredMatches = tokens.length;
    for (final p in list) {
      final normAll = normalizeVi('${p.name} ${p.address}');
      if (normAll.contains(normQuery)) return true;
      int hits = 0;
      for (final t in tokens) {
        if (normAll.contains(t)) hits++;
      }
      if (hits >= requiredMatches) return true;
    }
    return false;
  }

  /// Tìm kiếm địa điểm với 3 tầng: TomTom Search → song song Photon OSM & Nominatim OSM (có timeout 4s & xếp hạng khớp từ khóa)
  Future<List<PlaceModel>> getAutocompleteSuggestions(
    String input, {
    LatLng? biasLocation,
  }) async {
    final queryText = input.trim();
    if (queryText.isEmpty) return [];

    final normQuery = normalizeVi(queryText);
    final tokens = normQuery.split(' ').where((t) => t.isNotEmpty).toList();
    final apiQuery = expandVietnamesePlaceQuery(queryText);
    final biasKey = biasLocation != null
        ? '${biasLocation.latitude.toStringAsFixed(2)},${biasLocation.longitude.toStringAsFixed(2)}'
        : 'none';
    final cacheKey = '$normQuery|$biasKey';

    final cached = readCacheForTest(cacheKey);
    if (cached != null) {
      debugPrint('[PlacesService] [Cache Hit] "$queryText" (${cached.length} kết quả)');
      return cached;
    }

    List<PlaceModel> tomTomList = [];

    // 1. Thử tìm bằng TomTom API (timeout 6s)
    final apiKey = ApiConfig.tomTomApiKey;
    if (apiKey.isNotEmpty && apiKey != 'YOUR_TOMTOM_API_KEY_HERE') {
      final queryParams = <String, String>{
        'key': apiKey,
        'limit': '10',
        'language': 'vi-VN',
        'countrySet': 'VN',
        'typeahead': 'true',
        'radius': '50000',
      };

      if (biasLocation != null &&
          biasLocation.latitude >= 8.0 &&
          biasLocation.latitude <= 24.0 &&
          biasLocation.longitude >= 102.0 &&
          biasLocation.longitude <= 110.0) {
        queryParams['lat'] = biasLocation.latitude.toString();
        queryParams['lon'] = biasLocation.longitude.toString();
      }

      final encodedPath = Uri.encodeComponent(apiQuery);
      final uri = Uri.parse(
        'https://api.tomtom.com/search/2/search/$encodedPath.json',
      ).replace(queryParameters: queryParams);

      try {
        debugPrint('[PlacesService] [Info] TomTom Search: "$apiQuery"');
        final response = await http.get(uri).timeout(_searchTimeout);

        if (response.statusCode == 200) {
          final Map<String, dynamic> data =
              json.decode(utf8.decode(response.bodyBytes));
          final List<dynamic> tomTomResults = data['results'] as List? ?? [];
          tomTomList = tomTomResults
              .map((item) =>
                  PlaceModel.fromTomTomJson(item as Map<String, dynamic>))
              .toList();
          debugPrint('   → TomTom trả về ${tomTomList.length} kết quả');
        } else {
          debugPrint('[PlacesService] [Error] TomTom Search status: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('[PlacesService] [Error] PlacesService TomTom search error: $e');
      }
    }

    // 2. Nếu TomTom rỗng hoặc không có kết quả khớp đủ từ khóa (VD: gõ không dấu "dai hoc cong nghiep"),
    //    gọi song song Photon + Nominatim để lấy kết quả nhanh và chính xác hơn
    List<PlaceModel> combined = List.of(tomTomList);
    if (!hasStrongMatch(tomTomList, normQuery, tokens)) {
      final fallbackLists = await Future.wait([
        _searchPhoton(apiQuery, biasLocation: biasLocation),
        _searchNominatim(apiQuery),
      ]);
      for (final list in fallbackLists) {
        combined.addAll(list);
      }
    }

    if (combined.isEmpty) return [];

    // Gộp trùng lặp theo tên chuẩn hóa + tọa độ gần nhau, rồi sắp xếp theo độ khớp từ khóa
    final seen = <String>{};
    final deduped = <PlaceModel>[];
    for (final p in combined) {
      final key =
          '${normalizeVi(p.name)}_${p.latLng.latitude.toStringAsFixed(3)}_${p.latLng.longitude.toStringAsFixed(3)}';
      if (seen.add(key)) {
        deduped.add(p);
      }
    }

    deduped.sort((a, b) {
      final sb = scoreMatch(b, normQuery, tokens);
      final sa = scoreMatch(a, normQuery, tokens);
      return sb.compareTo(sa);
    });

    final finalResults = deduped.take(10).toList();
    writeCacheForTest(cacheKey, finalResults);
    return finalResults;
  }

  /// Photon (OpenStreetMap) Search Fallback — kèm User-Agent header (tránh lỗi HTTP 403)
  Future<List<PlaceModel>> _searchPhoton(String input, {LatLng? biasLocation}) async {
    final lat = biasLocation?.latitude ?? 10.7769;
    final lon = biasLocation?.longitude ?? 106.7009;
    final uri = Uri.parse(
      'https://photon.komoot.io/api/?q=${Uri.encodeComponent(input.trim())}&lat=$lat&lon=$lon&limit=10',
    );

    try {
      debugPrint('[PlacesService] [Info] Photon OSM Fallback Search: "$input"');
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Mobile; FlutterApp/1.0; FoodDelivery)',
          'Accept': 'application/json',
        },
      ).timeout(_photonTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> features = data['features'] as List? ?? [];
        debugPrint('   → Photon OSM trả về ${features.length} kết quả');
        return features
            .map((item) =>
                PlaceModel.fromPhotonJson(item as Map<String, dynamic>))
            .where((p) =>
                p.latLng.latitude >= 8.0 &&
                p.latLng.latitude <= 24.0 &&
                p.latLng.longitude >= 102.0 &&
                p.latLng.longitude <= 110.0)
            .toList();
      } else {
        debugPrint('[PlacesService] [Error] Photon Search status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[PlacesService] [Error] Photon Search error: $e');
    }
    return [];
  }

  /// Nominatim (OpenStreetMap) Search Fallback cho tìm kiếm không dấu tại Việt Nam
  Future<List<PlaceModel>> _searchNominatim(String input) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(input.trim())}&format=json&addressdetails=1&countrycodes=vn&limit=10',
    );

    try {
      debugPrint('[PlacesService] [Info] Nominatim OSM Fallback Search: "$input"');
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'FoodDeliveryApp/1.0 (contact@fooddelivery.app)',
          'Accept-Language': 'vi-VN,vi;q=0.9',
        },
      ).timeout(_searchTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> list = json.decode(utf8.decode(response.bodyBytes));
        debugPrint('   → Nominatim OSM trả về ${list.length} kết quả');
        return list.map((item) {
          final map = item as Map<String, dynamic>;
          final lat = double.tryParse(map['lat']?.toString() ?? '0') ?? 0;
          final lon = double.tryParse(map['lon']?.toString() ?? '0') ?? 0;
          final displayName = map['display_name']?.toString() ?? '';
          final name = map['name']?.toString() ?? displayName.split(',').first;
          return PlaceModel(
            id: map['place_id']?.toString() ?? '$lat,$lon',
            name: name.isNotEmpty ? name : 'Địa điểm không tên',
            address: displayName,
            latLng: LatLng(lat, lon),
            type: map['type']?.toString(),
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('[PlacesService] [Error] Nominatim Search error: $e');
    }
    return [];
  }

  /// Reverse geocoding: tọa độ → địa chỉ (TomTom + Nominatim OpenStreetMap Fallback)
  Future<PlaceModel?> reverseGeocode(LatLng latLng) async {
    final apiKey = ApiConfig.tomTomApiKey;
    if (apiKey.isNotEmpty && apiKey != 'YOUR_TOMTOM_API_KEY_HERE') {
      final uri = Uri.https(
        'api.tomtom.com',
        '/search/2/reverseGeocode/${latLng.latitude},${latLng.longitude}.json',
        {
          'key': apiKey,
          'language': 'vi-VN',
        },
      );

      try {
        debugPrint('[PlacesService] [Info] TomTom Reverse: ${latLng.latitude}, ${latLng.longitude}');
        final response = await http.get(uri).timeout(_reverseTimeout);

        if (response.statusCode == 200) {
          final Map<String, dynamic> data =
              json.decode(utf8.decode(response.bodyBytes));
          final List<dynamic> addresses = data['addresses'] as List? ?? [];
          if (addresses.isNotEmpty) {
            return PlaceModel.fromTomTomReverseJson(
                addresses[0] as Map<String, dynamic>);
          }
        } else {
          debugPrint('[PlacesService] [Error] TomTom Reverse status: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('[PlacesService] [Error] PlacesService TomTom reverse error: $e');
      }
    }

    return await _reverseGeocodeNominatim(latLng);
  }

  Future<PlaceModel?> _reverseGeocodeNominatim(LatLng latLng) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?lat=${latLng.latitude}&lon=${latLng.longitude}&format=json&addressdetails=1',
    );

    try {
      debugPrint('[PlacesService] [Info] Nominatim Reverse Geocoding: ${latLng.latitude}, ${latLng.longitude}');
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'FoodDeliveryApp/1.0 (contact@fooddelivery.app)',
          'Accept-Language': 'vi-VN,vi;q=0.9',
        },
      ).timeout(_reverseTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> map = json.decode(utf8.decode(response.bodyBytes));
        final displayName = map['display_name']?.toString() ?? '';
        final addressObj = map['address'] as Map<String, dynamic>? ?? {};

        final road = addressObj['road'] ?? addressObj['pedestrian'] ?? addressObj['suburb'] ?? '';
        final suburb = addressObj['suburb'] ?? addressObj['quarter'] ?? addressObj['district'] ?? '';
        final city = addressObj['city'] ?? addressObj['town'] ?? addressObj['state'] ?? '';

        final List<String> parts = [
          if (road.toString().isNotEmpty) road.toString(),
          if (suburb.toString().isNotEmpty) suburb.toString(),
          if (city.toString().isNotEmpty) city.toString(),
        ];

        String shortName = parts.join(', ');
        if (shortName.isEmpty) shortName = displayName.split(',').take(3).join(', ');

        return PlaceModel(
          id: map['place_id']?.toString() ?? '${latLng.latitude},${latLng.longitude}',
          name: shortName.isNotEmpty ? shortName : 'Vị trí hiện tại',
          address: displayName.isNotEmpty ? displayName : shortName,
          latLng: latLng,
        );
      }
    } catch (e) {
      debugPrint('[PlacesService] [Error] Nominatim reverse error: $e');
    }
    return null;
  }
}

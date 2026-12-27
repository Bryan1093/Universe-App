import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/engine/html_cleaner.dart';
import '../../domain/models/api_result.dart';
import '../../domain/models/daily_cosmos.dart';
import '../../domain/models/nasa_live_data.dart';

abstract class NasaApiService {
  String get apiKey;
  set apiKey(String value);

  Future<DailyApod?> fetchDailyApod({String? dateIso});
  Future<ApiResult<List<NasaMediaItem>>> searchNasaLibrary(
    String query, {
    int limit = 12,
    int? yearStart,
    String? center,
    int page = 1,
  });
  Future<ApiResult<NasaMediaItem?>> fetchNasaItemById(String nasaId);
  Future<ApiResult<List<NearEarthAsteroid>>> fetchTodayAsteroids();
  Future<ApiResult<List<SolarFlareEvent>>> fetchRecentSolarFlares();
  Future<EpicEarthImage?> fetchLatestEpicEarth();
  Future<ApiResult<List<EarthNaturalEvent>>> fetchEarthNaturalEvents();
  Future<ApiResult<List<LiveExoplanet>>> fetchLatestExoplanets();
}

class HttpNasaApiService implements NasaApiService {
  HttpNasaApiService({
    http.Client? client,
    String? initialApiKey,
  })  : _client = client ?? http.Client(),
        _apiKey = (initialApiKey != null && initialApiKey.trim().isNotEmpty)
            ? initialApiKey.trim()
            : const String.fromEnvironment(
                'NASA_API_KEY',
                defaultValue: 'DEMO_KEY',
              );

  final http.Client _client;
  String _apiKey;

  @override
  String get apiKey => _apiKey;

  @override
  set apiKey(String value) {
    final trimmed = value.trim();
    _apiKey = trimmed.isNotEmpty ? trimmed : 'DEMO_KEY';
  }

  String _ymd(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  String _toYyMmDd(DateTime d) {
    final yy = (d.year % 100).toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$yy$mm$dd';
  }

  ApiResult<T> _classifyError<T>(Object error) {
    if (error is SocketException ||
        error is TimeoutException ||
        error is http.ClientException) {
      return const ApiResult.fail(
        ApiFailureKind.offline,
        'Sin conexión a internet o tiempo de espera agotado.',
      );
    }
    return const ApiResult.fail(
      ApiFailureKind.serverError,
      'No se pudo procesar la respuesta del servidor NASA.',
    );
  }

  Future<ApiResult<T>> _getAndParse<T>(
    Uri uri,
    T Function(String body) parser, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final resp = await _client.get(uri).timeout(timeout);
      if (resp.statusCode == 429) {
        return const ApiResult.fail(
          ApiFailureKind.rateLimited,
          'Se alcanzó el límite temporal de peticiones (HTTP 429). Probá nuevamente en unos minutos o cargá tu API Key propia.',
        );
      }
      if (resp.statusCode != 200) {
        return ApiResult.fail(
          ApiFailureKind.serverError,
          'El servidor de la NASA respondió con error (${resp.statusCode}).',
        );
      }
      return ApiResult.ok(parser(utf8.decode(resp.bodyBytes)));
    } catch (e) {
      return _classifyError<T>(e);
    }
  }

  DailyApod? _parseWpApodItem(Map<String, dynamic> raw) {
    if (raw['media_type'] != 'image') return null;
    // IMPORTANT: `url` on science.nasa.gov apod-basic is an HTML article page;
    // only `hdurl` points to the actual image file.
    final imageUrl = raw['hdurl'] as String?;
    if (imageUrl == null || imageUrl.trim().isEmpty) return null;

    final copyright = raw['copyright'] as String?;
    final credit = raw['credit'] as String?;
    final isPublic = copyright == null ||
        copyright.trim().isEmpty ||
        copyright.toLowerCase().contains('public domain');
    final cleanExpl = HtmlCleaner.clean(raw['explanation'] as String? ?? '');
    final cleanTitle = HtmlCleaner.clean(
      raw['title'] as String? ?? 'Imagen Astronómica del Día',
    );
    final cleanCredit = credit != null ? HtmlCleaner.clean(credit) : null;

    return DailyApod(
      title: cleanTitle.isNotEmpty ? cleanTitle : 'Imagen Astronómica del Día',
      date: raw['date'] as String? ?? '',
      explanation: cleanExpl,
      imageUrl: imageUrl.trim(),
      credit: (cleanCredit != null && cleanCredit.isNotEmpty)
          ? 'Crédito: $cleanCredit (NASA APOD)'
          : (isPublic
              ? 'Crédito: NASA / Dominio Público (APOD)'
              : 'Crédito: $copyright (vía NASA APOD)'),
      isPublicDomain: isPublic,
    );
  }

  @override
  Future<DailyApod?> fetchDailyApod({String? dateIso}) async {
    try {
      if (dateIso != null && dateIso.isNotEmpty) {
        final parsed = DateTime.tryParse(dateIso);
        if (parsed != null) {
          final yymmdd = _toYyMmDd(parsed);
          final exactUri = Uri.parse(
            'https://science.nasa.gov/wp-json/wp/v2/apod-basic/$yymmdd',
          );
          final resp =
              await _client.get(exactUri).timeout(const Duration(seconds: 8));
          if (resp.statusCode == 200) {
            final decoded = jsonDecode(resp.body);
            if (decoded is Map<String, dynamic>) {
              final item = _parseWpApodItem(decoded);
              if (item != null) return item;
            }
          }

          // Fallback to +/-2 days range on the same official WP endpoint
          final from = _toYyMmDd(parsed.subtract(const Duration(days: 2)));
          final to = _toYyMmDd(parsed.add(const Duration(days: 2)));
          final rangeUri = Uri.parse(
            'https://science.nasa.gov/wp-json/wp/v2/apod-basic?date_from=$from&date_to=$to&per_page=5',
          );
          final rangeResp =
              await _client.get(rangeUri).timeout(const Duration(seconds: 8));
          if (rangeResp.statusCode == 200) {
            final decoded = jsonDecode(rangeResp.body);
            final list = decoded is List ? decoded : [decoded];
            for (final raw in list) {
              if (raw is Map<String, dynamic>) {
                final item = _parseWpApodItem(raw);
                if (item != null) return item;
              }
            }
          }
        }
        return null;
      }

      final wpUri = Uri.parse(
        'https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=5',
      );
      final resp =
          await _client.get(wpUri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;

      final decoded = jsonDecode(resp.body);
      final list = decoded is List ? decoded : [decoded];
      for (final raw in list) {
        if (raw is Map<String, dynamic>) {
          final item = _parseWpApodItem(raw);
          if (item != null) return item;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String? _pickBestImageHref(List<dynamic> links) {
    String? fallback;
    for (final rawLink in links) {
      final map = rawLink as Map<String, dynamic>;
      final href = map['href'] as String?;
      if (href == null || href.isEmpty) continue;
      fallback ??= href;
      if (href.contains('~large.')) return href;
      if (href.contains('~medium.')) fallback = href;
    }
    return fallback;
  }

  List<NasaMediaItem> _parseLibraryItems(String body, {int limit = 12}) {
    final root = jsonDecode(body) as Map<String, dynamic>;
    final collection = root['collection'] as Map<String, dynamic>?;
    final items = collection?['items'] as List<dynamic>? ?? [];

    final results = <NasaMediaItem>[];
    for (final raw in items.take(limit)) {
      final item = raw as Map<String, dynamic>;
      final dataList = item['data'] as List<dynamic>? ?? [];
      final links = item['links'] as List<dynamic>? ?? [];
      if (dataList.isEmpty || links.isEmpty) continue;

      final meta = dataList.first as Map<String, dynamic>;
      final href = _pickBestImageHref(links);
      if (href == null || href.isEmpty) continue;

      final cleanTitle =
          HtmlCleaner.clean(meta['title'] as String? ?? 'Archivo NASA');
      final cleanDesc =
          HtmlCleaner.clean(meta['description'] as String? ?? '');

      results.add(
        NasaMediaItem(
          nasaId: meta['nasa_id'] as String? ?? '',
          title: cleanTitle.isNotEmpty ? cleanTitle : 'Archivo NASA',
          description: cleanDesc,
          imageUrl: href,
          center: meta['center'] as String? ?? 'NASA',
          dateCreated: meta['date_created'] as String? ?? '',
        ),
      );
    }
    return results;
  }

  @override
  Future<ApiResult<List<NasaMediaItem>>> searchNasaLibrary(
    String query, {
    int limit = 12,
    int? yearStart,
    String? center,
    int page = 1,
  }) {
    final params = <String, String>{
      'q': query,
      'media_type': 'image',
      'page': '$page',
      'page_size': '$limit',
    };
    if (yearStart != null) {
      params['year_start'] = '$yearStart';
    }
    if (center != null && center.trim().isNotEmpty) {
      params['center'] = center.trim();
    }
    final uri = Uri.https('images-api.nasa.gov', '/search', params);
    return _getAndParse(
      uri,
      (body) => _parseLibraryItems(body, limit: limit),
      timeout: const Duration(seconds: 8),
    );
  }

  @override
  Future<ApiResult<NasaMediaItem?>> fetchNasaItemById(String nasaId) {
    final uri = Uri.https('images-api.nasa.gov', '/search', {
      'nasa_id': nasaId,
      'media_type': 'image',
    });
    return _getAndParse(
      uri,
      (body) {
        final items = _parseLibraryItems(body, limit: 1);
        return items.isNotEmpty ? items.first : null;
      },
      timeout: const Duration(seconds: 8),
    );
  }

  @override
  Future<ApiResult<List<NearEarthAsteroid>>> fetchTodayAsteroids() {
    final today = _ymd(DateTime.now().toUtc());
    final uri = Uri.parse(
      'https://api.nasa.gov/neo/rest/v1/feed?start_date=$today&end_date=$today&api_key=$_apiKey',
    );
    return _getAndParse(uri, (body) {
      final root = jsonDecode(body) as Map<String, dynamic>;
      final nearObjects =
          root['near_earth_objects'] as Map<String, dynamic>? ?? {};
      final list = nearObjects[today] as List<dynamic>? ?? [];

      final results = <NearEarthAsteroid>[];
      for (final raw in list) {
        final item = raw as Map<String, dynamic>;
        final est =
            item['estimated_diameter']?['meters'] as Map<String, dynamic>?;
        final approaches = item['close_approach_data'] as List<dynamic>? ?? [];
        final approach = approaches.isNotEmpty
            ? approaches.first as Map<String, dynamic>
            : <String, dynamic>{};

        final velStr = approach['relative_velocity']?['kilometers_per_hour']
            as String?;
        final distStr = approach['miss_distance']?['kilometers'] as String?;

        results.add(
          NearEarthAsteroid(
            id: item['id'] as String? ?? '',
            name: (item['name'] as String? ?? 'Asteroide')
                .replaceAll('(', '')
                .replaceAll(')', ''),
            diameterMinMeters:
                (est?['estimated_diameter_min'] as num?)?.toDouble(),
            diameterMaxMeters:
                (est?['estimated_diameter_max'] as num?)?.toDouble(),
            velocityKmPerHour: double.tryParse(velStr ?? ''),
            missDistanceKm: double.tryParse(distStr ?? ''),
            isPotentiallyHazardous:
                item['is_potentially_hazardous_asteroid'] as bool? ?? false,
          ),
        );
      }
      results.sort((a, b) {
        final da = a.missDistanceKm ?? double.infinity;
        final db = b.missDistanceKm ?? double.infinity;
        return da.compareTo(db);
      });
      return results;
    });
  }

  @override
  Future<ApiResult<List<SolarFlareEvent>>> fetchRecentSolarFlares() {
    final now = DateTime.now().toUtc();
    final start = now.subtract(const Duration(days: 30));
    final uri = Uri.parse(
      'https://ccmc.gsfc.nasa.gov/DONKI-API/get/FLR?startDate=${_ymd(start)}&endDate=${_ymd(now)}',
    );
    return _getAndParse(uri, (body) {
      final list = jsonDecode(body) as List<dynamic>;
      final results = list.map((raw) {
        final item = raw as Map<String, dynamic>;
        return SolarFlareEvent(
          flrId: item['flrID'] as String? ?? '',
          classType: item['classType'] as String? ?? 'Sin dato',
          beginTime: item['beginTime'] as String? ?? '',
          peakTime: item['peakTime'] as String? ?? '',
          sourceLocation: item['sourceLocation'] as String? ?? '',
        );
      }).toList();

      results.sort((a, b) => b.beginTime.compareTo(a.beginTime));
      return results.take(15).toList();
    });
  }

  @override
  Future<EpicEarthImage?> fetchLatestEpicEarth() async {
    try {
      final uri = Uri.parse('https://epic.gsfc.nasa.gov/api/natural');
      final resp = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return null;

      final list = jsonDecode(resp.body) as List<dynamic>;
      if (list.isEmpty) return null;

      final item = list.first as Map<String, dynamic>;
      final image = item['image'] as String?;
      final dateStr = item['date'] as String?;
      if (image == null || dateStr == null || dateStr.length < 10) return null;

      final datePart = dateStr.substring(0, 10).split('-');
      if (datePart.length != 3) return null;
      final url =
          'https://epic.gsfc.nasa.gov/archive/natural/${datePart[0]}/${datePart[1]}/${datePart[2]}/jpg/$image.jpg';

      return EpicEarthImage(
        identifier: item['identifier'] as String? ?? '',
        caption: item['caption'] as String? ?? 'Tierra captada por NASA EPIC',
        date: dateStr.substring(0, 10),
        imageUrl: url,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ApiResult<List<EarthNaturalEvent>>> fetchEarthNaturalEvents() {
    final uri = Uri.parse(
      'https://eonet.gsfc.nasa.gov/api/v3/events?status=open&limit=15',
    );
    return _getAndParse(uri, (body) {
      final root = jsonDecode(body) as Map<String, dynamic>;
      final events = root['events'] as List<dynamic>? ?? [];
      return events.map((raw) {
        final item = raw as Map<String, dynamic>;
        final cats = item['categories'] as List<dynamic>? ?? [];
        final geos = item['geometry'] as List<dynamic>? ?? [];
        final catTitle = cats.isNotEmpty
            ? (cats.first as Map<String, dynamic>)['title'] as String? ??
                'Evento'
            : 'Evento';
        final dateIso = geos.isNotEmpty
            ? (geos.last as Map<String, dynamic>)['date'] as String? ?? ''
            : '';
        return EarthNaturalEvent(
          id: item['id'] as String? ?? '',
          title: item['title'] as String? ?? 'Evento Natural',
          category: catTitle,
          dateIso: dateIso,
        );
      }).toList();
    });
  }

  @override
  Future<ApiResult<List<LiveExoplanet>>> fetchLatestExoplanets() {
    final uri = Uri.parse(
      'https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query=select+top+15+pl_name,hostname,disc_year,discoverymethod,pl_rade,sy_dist+from+pscomppars+where+disc_year+is+not+null+order+by+disc_year+desc&format=json',
    );
    return _getAndParse(
      uri,
      (body) {
        final list = jsonDecode(body) as List<dynamic>;
        return list.map((raw) {
          final item = raw as Map<String, dynamic>;
          final distParsecs = (item['sy_dist'] as num?)?.toDouble();
          return LiveExoplanet(
            name: item['pl_name'] as String? ?? 'Exoplaneta',
            hostStar: item['hostname'] as String? ?? 'Sin dato',
            discoveryYear: (item['disc_year'] as num?)?.toInt(),
            discoveryMethod: item['discoverymethod'] as String? ?? 'Sin dato',
            radiusEarths: (item['pl_rade'] as num?)?.toDouble(),
            distanceLightYears:
                distParsecs != null ? distParsecs * 3.26156 : null,
          );
        }).toList();
      },
      timeout: const Duration(seconds: 12),
    );
  }
}

class OfflineNasaApiService implements NasaApiService {
  OfflineNasaApiService();

  @override
  String apiKey = 'DEMO_KEY';

  @override
  Future<DailyApod?> fetchDailyApod({String? dateIso}) async => null;

  @override
  Future<ApiResult<List<NasaMediaItem>>> searchNasaLibrary(
    String query, {
    int limit = 12,
    int? yearStart,
    String? center,
    int page = 1,
  }) async =>
      const ApiResult.ok([]);

  @override
  Future<ApiResult<NasaMediaItem?>> fetchNasaItemById(String nasaId) async =>
      const ApiResult.ok(null);

  @override
  Future<ApiResult<List<NearEarthAsteroid>>> fetchTodayAsteroids() async =>
      const ApiResult.ok([]);

  @override
  Future<ApiResult<List<SolarFlareEvent>>> fetchRecentSolarFlares() async =>
      const ApiResult.ok([]);

  @override
  Future<EpicEarthImage?> fetchLatestEpicEarth() async => null;

  @override
  Future<ApiResult<List<EarthNaturalEvent>>> fetchEarthNaturalEvents() async =>
      const ApiResult.ok([]);

  @override
  Future<ApiResult<List<LiveExoplanet>>> fetchLatestExoplanets() async =>
      const ApiResult.ok([]);
}

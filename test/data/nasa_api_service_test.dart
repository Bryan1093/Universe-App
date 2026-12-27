import 'dart:convert';
import 'dart:io';

import 'package:astralis_cosmos/data/services/nasa_api_service.dart';
import 'package:astralis_cosmos/domain/models/api_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _utf8Response(String body, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

String _readFixture(String name) {
  return File('test/fixtures/$name').readAsStringSync();
}

void main() {
  group('HttpNasaApiService with live fixtures', () {
    test('fetchRecentSolarFlares hits ccmc.gsfc.nasa.gov and parses fixture',
        () async {
      final fixture = _readFixture('donki_flr.json');
      late Uri capturedUri;

      final service = HttpNasaApiService(
        client: MockClient((request) async {
          capturedUri = request.url;
          return _utf8Response(fixture);
        }),
      );

      final result = await service.fetchRecentSolarFlares();
      expect(capturedUri.host, 'ccmc.gsfc.nasa.gov');
      expect(capturedUri.path, '/DONKI-API/get/FLR');
      expect(capturedUri.queryParameters.containsKey('api_key'), isFalse);
      expect(result.isSuccess, isTrue);
      expect(result.data, isNotEmpty);
      expect(result.data!.first.flrId, isNotEmpty);
    });

    test('fetchDailyApod uses hdurl and rejects items with only html url',
        () async {
      final fixture = _readFixture('apod_wp.json');
      final service = HttpNasaApiService(
        client: MockClient((_) async => _utf8Response(fixture)),
      );

      final apod = await service.fetchDailyApod();
      expect(apod, isNotNull);
      expect(apod!.imageUrl, startsWith('https://assets.science.nasa.gov/'));

      final htmlOnlyJson = jsonEncode([
        {
          'title': 'Only HTML URL',
          'date': '2026-12-27',
          'media_type': 'image',
          'url': 'https://science.nasa.gov/image-article/example/',
          'hdurl': '',
        },
      ]);
      final serviceMissingHd = HttpNasaApiService(
        client: MockClient((_) async => _utf8Response(htmlOnlyJson)),
      );
      expect(await serviceMissingHd.fetchDailyApod(), isNull);
    });

    test('fetchLatestEpicEarth hits epic.gsfc.nasa.gov without api_key',
        () async {
      final fixture = _readFixture('epic_natural.json');
      late Uri capturedUri;

      final service = HttpNasaApiService(
        client: MockClient((request) async {
          capturedUri = request.url;
          return _utf8Response(fixture);
        }),
      );

      final epic = await service.fetchLatestEpicEarth();
      expect(capturedUri.host, 'epic.gsfc.nasa.gov');
      expect(capturedUri.queryParameters.containsKey('api_key'), isFalse);
      expect(epic, isNotNull);
      expect(
        epic!.imageUrl,
        startsWith('https://epic.gsfc.nasa.gov/archive/natural/'),
      );
    });

    test('fetchLatestExoplanets preserves null values without inventing defaults',
        () async {
      final fixture = _readFixture('exoplanets_tap.json');
      final service = HttpNasaApiService(
        client: MockClient((_) async => _utf8Response(fixture)),
      );

      final res = await service.fetchLatestExoplanets();
      expect(res.isSuccess, isTrue);
      expect(res.data, isNotEmpty);

      final missingFieldsJson = jsonEncode([
        {
          'pl_name': 'Test-Planet b',
          'hostname': 'Test-Star',
          'disc_year': null,
          'discoverymethod': 'Transit',
          'pl_rade': null,
          'sy_dist': null,
        },
      ]);
      final serviceWithNulls = HttpNasaApiService(
        client: MockClient((_) async => _utf8Response(missingFieldsJson)),
      );
      final nullRes = await serviceWithNulls.fetchLatestExoplanets();
      expect(nullRes.isSuccess, isTrue);
      final planet = nullRes.data!.single;
      expect(planet.discoveryYear, isNull);
      expect(planet.radiusEarths, isNull);
      expect(planet.distanceLightYears, isNull);
    });

    test('fetchNasaItemById parses Pillars of Creation fixture', () async {
      final fixture = _readFixture('nasa_library_pillars.json');
      final service = HttpNasaApiService(
        client: MockClient((_) async => _utf8Response(fixture)),
      );

      final res =
          await service.fetchNasaItemById('GSFC_20171208_Archive_e000842');
      expect(res.isSuccess, isTrue);
      expect(res.data, isNotNull);
      expect(res.data!.nasaId, 'GSFC_20171208_Archive_e000842');
    });

    test('classifies 429, 500, and offline failures cleanly', () async {
      final rateLimited = HttpNasaApiService(
        client: MockClient((_) async => http.Response('Too Many Requests', 429)),
      );
      final res429 = await rateLimited.fetchTodayAsteroids();
      expect(res429.isSuccess, isFalse);
      expect(res429.error, ApiFailureKind.rateLimited);

      final serverErr = HttpNasaApiService(
        client: MockClient((_) async => http.Response('Internal Error', 500)),
      );
      final res500 = await serverErr.fetchRecentSolarFlares();
      expect(res500.isSuccess, isFalse);
      expect(res500.error, ApiFailureKind.serverError);

      final offline = HttpNasaApiService(
        client: MockClient((_) async => throw const SocketException('No route')),
      );
      final resOffline = await offline.fetchEarthNaturalEvents();
      expect(resOffline.isSuccess, isFalse);
      expect(resOffline.error, ApiFailureKind.offline);
    });
  });
}

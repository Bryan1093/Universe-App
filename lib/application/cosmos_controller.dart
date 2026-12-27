import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/repositories/cosmos_catalog_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/services/nasa_api_service.dart';
import '../domain/engine/space_query_translator.dart';
import '../domain/models/cosmic_object.dart';
import '../domain/models/daily_cosmos.dart';
import '../domain/models/explorer_progress.dart';
import '../domain/models/nasa_live_data.dart';
import '../domain/models/star_data.dart';

class TelescopeTopic {
  const TelescopeTopic({
    required this.label,
    required this.query,
  });

  final String label;
  final String query;
}

class TelescopeCollection {
  const TelescopeCollection({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.baseQuery,
    this.yearStart,
    this.center,
    this.topics = const [],
  });

  final String id;
  final String name;
  final String subtitle;
  final String baseQuery;
  final int? yearStart;
  final String? center;
  final List<TelescopeTopic> topics;
}

class CosmosController extends ChangeNotifier {
  CosmosController({
    required CosmosCatalogRepository catalogRepository,
    required ProgressRepository progressRepository,
    required NasaApiService nasaApiService,
  })  : _catalogRepository = catalogRepository,
        _progressRepository = progressRepository,
        _nasaApiService = nasaApiService;

  static const List<TelescopeCollection> telescopes = [
    TelescopeCollection(
      id: 'jwst',
      name: 'James Webb',
      subtitle: 'Infrarrojo profundo captado por JWST desde 2022',
      baseQuery: 'James Webb Space Telescope',
      yearStart: 2022,
      topics: [
        TelescopeTopic(label: 'Todo', query: 'James Webb Space Telescope'),
        TelescopeTopic(label: 'Nebulosas', query: 'James Webb nebula'),
        TelescopeTopic(label: 'Galaxias', query: 'James Webb galaxy'),
        TelescopeTopic(label: 'Exoplanetas', query: 'James Webb exoplanet'),
        TelescopeTopic(label: 'Sistema Solar', query: 'James Webb planet'),
      ],
    ),
    TelescopeCollection(
      id: 'hubble',
      name: 'Hubble',
      subtitle: 'Nebulosas, cúmulos y galaxias en luz visible',
      baseQuery: 'Hubble Space Telescope',
      topics: [
        TelescopeTopic(label: 'Todo', query: 'Hubble Space Telescope'),
        TelescopeTopic(label: 'Nebulosas', query: 'Hubble nebula'),
        TelescopeTopic(label: 'Galaxias', query: 'Hubble galaxy'),
        TelescopeTopic(label: 'Cúmulos', query: 'Hubble star cluster'),
        TelescopeTopic(label: 'Supernovas', query: 'Hubble supernova'),
      ],
    ),
    TelescopeCollection(
      id: 'sdo',
      name: 'SDO Solar',
      subtitle: 'El Sol en vivo: llamaradas, corona y manchas solares',
      baseQuery: 'Solar Dynamics Observatory Sun',
      topics: [
        TelescopeTopic(label: 'Todo', query: 'Solar Dynamics Observatory Sun'),
        TelescopeTopic(label: 'Llamaradas', query: 'SDO solar flare'),
        TelescopeTopic(label: 'Manchas', query: 'SDO sunspot'),
        TelescopeTopic(label: 'Corona solar', query: 'SDO solar corona'),
      ],
    ),
    TelescopeCollection(
      id: 'chandra',
      name: 'Chandra (Rayos X)',
      subtitle: 'Agujeros negros, púlsares y restos de supernovas',
      baseQuery: 'Chandra X-ray',
      topics: [
        TelescopeTopic(label: 'Todo', query: 'Chandra X-ray'),
        TelescopeTopic(label: 'Agujeros negros', query: 'Chandra black hole'),
        TelescopeTopic(label: 'Púlsares', query: 'Chandra pulsar'),
        TelescopeTopic(label: 'Supernovas', query: 'Chandra supernova'),
      ],
    ),
    TelescopeCollection(
      id: 'perseverance',
      name: 'Perseverance',
      subtitle: 'Superficie de Marte e Ingenuity en directo (JPL)',
      baseQuery: 'Perseverance Mars rover',
      center: 'JPL',
      yearStart: 2021,
      topics: [
        TelescopeTopic(label: 'Todo', query: 'Perseverance Mars rover'),
        TelescopeTopic(label: 'Cráter Jezero', query: 'Jezero Crater Perseverance'),
        TelescopeTopic(label: 'Rocas', query: 'Perseverance Mars rock'),
        TelescopeTopic(label: 'Ingenuity', query: 'Ingenuity Mars helicopter'),
      ],
    ),
    TelescopeCollection(
      id: 'cassini',
      name: 'Cassini',
      subtitle: 'Saturno, sus anillos y lunas heladas (JPL)',
      baseQuery: 'Cassini Saturn',
      center: 'JPL',
      topics: [
        TelescopeTopic(label: 'Todo', query: 'Cassini Saturn'),
        TelescopeTopic(label: 'Anillos', query: 'Cassini Saturn rings'),
        TelescopeTopic(label: 'Titán', query: 'Cassini Titan'),
        TelescopeTopic(label: 'Encélado', query: 'Cassini Enceladus'),
      ],
    ),
    TelescopeCollection(
      id: 'iss',
      name: 'ISS',
      subtitle: 'Estación Espacial Internacional, Tierra y auroras (JSC)',
      baseQuery: 'International Space Station Earth',
      center: 'JSC',
      yearStart: 2018,
      topics: [
        TelescopeTopic(label: 'Todo', query: 'International Space Station Earth'),
        TelescopeTopic(label: 'Auroras', query: 'International Space Station aurora'),
        TelescopeTopic(label: 'Caminatas', query: 'spacewalk ISS'),
      ],
    ),
  ];

  static const Map<String, String> _simulatorQueries = {
    'sim_earth': 'Earth Blue Marble',
    'sim_jupiter': 'Jupiter Hubble',
    'sim_sun': 'Sun Solar Dynamics Observatory',
    'sim_betelgeuse': 'Betelgeuse star',
    'sim_ton618': 'M87 black hole',
  };

  final CosmosCatalogRepository _catalogRepository;
  final ProgressRepository _progressRepository;
  final NasaApiService _nasaApiService;

  List<CosmicObject> _objects = const [];
  StarCatalogData? _starCatalog;
  ExplorerProgress _progress = ExplorerProgress.initial();

  DailyApod? _dailyApod;
  EpicEarthImage? _latestEpicEarth;
  DailyApod? _birthdayApod;
  bool _loadingBirthdayApod = false;
  String? _birthdayApodError;

  final Map<String, String> _objectImageUrls = {};
  final Map<String, List<NasaMediaItem>> _telescopeGalleries = {};
  final Map<String, String?> _telescopeGalleryErrors = {};
  final Set<String> _loadingGalleryKeys = {};
  final Map<String, int> _telescopePages = {};
  final Map<String, bool> _telescopeHasMore = {};
  String _selectedTelescopeId = 'jwst';
  int _selectedTopicIndex = 0;
  bool _loadingMoreTelescopePhotos = false;

  // Live Radar state (lazy-loaded on tab open)
  List<NearEarthAsteroid> _todayAsteroids = const [];
  List<SolarFlareEvent> _solarFlares = const [];
  List<EarthNaturalEvent> _naturalEvents = const [];
  List<LiveExoplanet> _liveExoplanets = const [];
  String? _asteroidsError;
  String? _solarFlaresError;
  String? _naturalEventsError;
  String? _exoplanetsError;
  bool _loadingRadar = false;
  bool _radarLoaded = false;

  List<NasaMediaItem> _searchResults = const [];
  String? _searchError;
  String? _lastTranslatedQuery;
  bool _isSearchingNasa = false;
  bool _loadingLiveFeed = false;
  bool _initialized = false;
  bool _disposed = false;

  bool get isInitialized => _initialized;
  List<CosmicObject> get objects => _objects;
  StarCatalogData get starCatalog => _starCatalog!;
  ExplorerProgress get progress => _progress;
  String get activeApiKey => _nasaApiService.apiKey;
  bool get isUsingDemoKey => _nasaApiService.apiKey == 'DEMO_KEY';

  DailyApod? get dailyApod => _dailyApod;
  EpicEarthImage? get latestEpicEarth => _latestEpicEarth;
  DailyApod? get birthdayApod => _birthdayApod;
  bool get loadingBirthdayApod => _loadingBirthdayApod;
  String? get birthdayApodError => _birthdayApodError;

  String get selectedTelescopeId => _selectedTelescopeId;
  int get selectedTopicIndex => _selectedTopicIndex;
  bool get loadingTelescopeGallery =>
      _loadingGalleryKeys.contains(_activeGalleryKey);
  bool get loadingMoreTelescopePhotos => _loadingMoreTelescopePhotos;
  String get _activeGalleryKey => '${_selectedTelescopeId}_$_selectedTopicIndex';
  List<NasaMediaItem> get activeTelescopePhotos =>
      _telescopeGalleries[_activeGalleryKey] ?? const [];
  String? get activeTelescopeError => _telescopeGalleryErrors[_activeGalleryKey];
  bool get canLoadMoreTelescopePhotos =>
      _telescopeHasMore[_activeGalleryKey] ?? false;

  TelescopeCollection get activeTelescope => telescopes.firstWhere(
        (t) => t.id == _selectedTelescopeId,
        orElse: () => telescopes.first,
      );

  List<NearEarthAsteroid> get todayAsteroids => _todayAsteroids;
  List<SolarFlareEvent> get solarFlares => _solarFlares;
  List<EarthNaturalEvent> get naturalEvents => _naturalEvents;
  List<LiveExoplanet> get liveExoplanets => _liveExoplanets;
  String? get asteroidsError => _asteroidsError;
  String? get solarFlaresError => _solarFlaresError;
  String? get naturalEventsError => _naturalEventsError;
  String? get exoplanetsError => _exoplanetsError;
  bool get loadingRadar => _loadingRadar;

  List<NasaMediaItem> get searchResults => _searchResults;
  String? get searchError => _searchError;
  String? get lastTranslatedQuery => _lastTranslatedQuery;
  bool get isSearchingNasa => _isSearchingNasa;
  bool get loadingLiveFeed => _loadingLiveFeed;

  String? imageUrlForObject(String id) => _objectImageUrls[id];

  CosmicObject get dailyFeaturedObject {
    if (_objects.isEmpty) {
      throw StateError('Catalog not loaded');
    }
    final dayIdx = DateTime.now().day % _objects.length;
    return _objects[dayIdx];
  }

  Future<void> init() async {
    if (_initialized) return;

    final results = await Future.wait([
      _catalogRepository.loadObjects(),
      _catalogRepository.loadStarCatalog(),
      _progressRepository.load(),
    ]);

    _objects = results[0] as List<CosmicObject>;
    _starCatalog = results[1] as StarCatalogData;
    final loadedProgress = results[2] as ExplorerProgress;

    final customKey = loadedProgress.customNasaApiKey;
    if (customKey != null && customKey.trim().isNotEmpty) {
      _nasaApiService.apiKey = customKey;
    }

    _progress = loadedProgress.registerDailyVisit(DateTime.now().toUtc());
    unawaited(_progressRepository.save(_progress));

    _initialized = true;
    if (!_disposed) {
      notifyListeners();
    }

    unawaited(_loadLiveNasaContent());
  }

  Future<void> _loadLiveNasaContent() async {
    _loadingLiveFeed = true;
    if (!_disposed) notifyListeners();

    final apodFuture = _nasaApiService.fetchDailyApod();
    final epicFuture = _nasaApiService.fetchLatestEpicEarth();
    final telescopeFuture = selectTelescope(_selectedTelescopeId);
    final preloadFuture = _preloadObjectAndSimulatorPhotos();

    final apod = await apodFuture;
    final epic = await epicFuture;
    await Future.wait([telescopeFuture, preloadFuture]);

    if (_disposed) return;
    _dailyApod = apod;
    _latestEpicEarth = epic;
    _loadingLiveFeed = false;
    notifyListeners();
  }

  Future<void> _preloadObjectAndSimulatorPhotos() async {
    final tasks = <Future<void>>[];

    for (final obj in _objects) {
      if (_objectImageUrls.containsKey(obj.id)) continue;
      tasks.add(() async {
        if (obj.nasaId.isNotEmpty) {
          final byId = await _nasaApiService.fetchNasaItemById(obj.nasaId);
          if (!_disposed && byId.isSuccess && byId.data != null) {
            _objectImageUrls[obj.id] = byId.data!.imageUrl;
            return;
          }
        }
        final res =
            await _nasaApiService.searchNasaLibrary(obj.nasaQuery, limit: 1);
        final items = res.data ?? const [];
        if (!_disposed && items.isNotEmpty) {
          _objectImageUrls[obj.id] = items.first.imageUrl;
        }
      }());
    }

    for (final entry in _simulatorQueries.entries) {
      if (_objectImageUrls.containsKey(entry.key)) continue;
      tasks.add(() async {
        final res =
            await _nasaApiService.searchNasaLibrary(entry.value, limit: 1);
        final items = res.data ?? const [];
        if (!_disposed && items.isNotEmpty) {
          _objectImageUrls[entry.key] = items.first.imageUrl;
        }
      }());
    }

    await Future.wait(tasks);
    if (!_disposed) notifyListeners();
  }

  Future<void> selectTelescope(String telescopeId) async {
    _selectedTelescopeId = telescopeId;
    _selectedTopicIndex = 0;
    await _loadActiveTelescopeGallery();
  }

  Future<void> selectTelescopeTopic(int index) async {
    _selectedTopicIndex = index;
    await _loadActiveTelescopeGallery();
  }

  Future<void> retryActiveTelescopeGallery() async {
    final key = _activeGalleryKey;
    _telescopeGalleries.remove(key);
    _telescopeGalleryErrors.remove(key);
    await _loadActiveTelescopeGallery();
  }

  Future<void> _loadActiveTelescopeGallery() async {
    final key = _activeGalleryKey;
    if (_telescopeGalleries.containsKey(key) ||
        _loadingGalleryKeys.contains(key)) {
      if (!_disposed) notifyListeners();
      return;
    }

    final config = activeTelescope;
    final query = (_selectedTopicIndex >= 0 &&
            _selectedTopicIndex < config.topics.length)
        ? config.topics[_selectedTopicIndex].query
        : config.baseQuery;

    _loadingGalleryKeys.add(key);
    _telescopeGalleryErrors.remove(key);
    if (!_disposed) notifyListeners();

    final result = await _nasaApiService.searchNasaLibrary(
      query,
      limit: 12,
      yearStart: config.yearStart,
      center: config.center,
      page: 1,
    );
    if (_disposed) return;

    _loadingGalleryKeys.remove(key);
    if (!result.isSuccess) {
      // Do not cache failed galleries so the user can retry cleanly.
      _telescopeGalleryErrors[key] =
          result.message ?? 'Error al cargar la galería.';
      notifyListeners();
      return;
    }

    final items = result.data ?? const [];
    final sorted = List<NasaMediaItem>.from(items)
      ..sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
    _telescopeGalleries[key] = sorted;
    _telescopePages[key] = 1;
    _telescopeHasMore[key] = items.length >= 12;
    notifyListeners();
  }

  Future<void> loadMoreTelescopePhotos() async {
    if (_loadingMoreTelescopePhotos || loadingTelescopeGallery) return;
    final key = _activeGalleryKey;
    if (!(_telescopeHasMore[key] ?? false)) return;

    final config = activeTelescope;
    final query = (_selectedTopicIndex >= 0 &&
            _selectedTopicIndex < config.topics.length)
        ? config.topics[_selectedTopicIndex].query
        : config.baseQuery;
    final nextPage = (_telescopePages[key] ?? 1) + 1;

    _loadingMoreTelescopePhotos = true;
    if (!_disposed) notifyListeners();

    final result = await _nasaApiService.searchNasaLibrary(
      query,
      limit: 12,
      yearStart: config.yearStart,
      center: config.center,
      page: nextPage,
    );
    if (_disposed) return;

    if (!result.isSuccess) {
      _loadingMoreTelescopePhotos = false;
      notifyListeners();
      return;
    }

    final items = result.data ?? const [];
    final existing = List<NasaMediaItem>.from(_telescopeGalleries[key] ?? []);
    final seenIds = existing.map((e) => e.nasaId).toSet();
    final added = items.where((e) => !seenIds.contains(e.nasaId)).toList();
    existing.addAll(added);

    _telescopeGalleries[key] = existing;
    _telescopePages[key] = nextPage;
    _telescopeHasMore[key] = items.length >= 12;
    _loadingMoreTelescopePhotos = false;
    notifyListeners();
  }

  Future<void> fetchBirthdayApod(DateTime date) async {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final dateIso = '${date.year}-$m-$d';

    _loadingBirthdayApod = true;
    _birthdayApodError = null;
    notifyListeners();

    final result = await _nasaApiService.fetchDailyApod(dateIso: dateIso);
    if (_disposed) return;
    _birthdayApod = result;
    if (result == null) {
      _birthdayApodError =
          'No pudimos cargar la foto de esa fecha. Verificá tu conexión o probá otro día.';
    }
    _loadingBirthdayApod = false;
    notifyListeners();
  }

  Future<void> loadRadarData({bool force = false}) async {
    if (_loadingRadar || (_radarLoaded && !force)) return;
    _loadingRadar = true;
    _asteroidsError = null;
    _solarFlaresError = null;
    _naturalEventsError = null;
    _exoplanetsError = null;
    if (!_disposed) notifyListeners();

    final asteroidsF = _nasaApiService.fetchTodayAsteroids();
    final flaresF = _nasaApiService.fetchRecentSolarFlares();
    final eonetF = _nasaApiService.fetchEarthNaturalEvents();
    final exoF = _nasaApiService.fetchLatestExoplanets();

    final asteroids = await asteroidsF;
    final flares = await flaresF;
    final natural = await eonetF;
    final exoplanets = await exoF;

    if (_disposed) return;
    _todayAsteroids = asteroids.data ?? const [];
    _asteroidsError = asteroids.error != null ? asteroids.message : null;
    _solarFlares = flares.data ?? const [];
    _solarFlaresError = flares.error != null ? flares.message : null;
    _naturalEvents = natural.data ?? const [];
    _naturalEventsError = natural.error != null ? natural.message : null;
    _liveExoplanets = exoplanets.data ?? const [];
    _exoplanetsError = exoplanets.error != null ? exoplanets.message : null;
    _radarLoaded = asteroids.isSuccess ||
        flares.isSuccess ||
        natural.isSuccess ||
        exoplanets.isSuccess;
    _loadingRadar = false;
    notifyListeners();
  }

  Future<void> setCustomNasaApiKey(String key) async {
    final trimmed = key.trim();
    _nasaApiService.apiKey = trimmed;
    _progress = trimmed.isEmpty
        ? _progress.copyWith(clearCustomApiKey: true)
        : _progress.copyWith(customNasaApiKey: trimmed);
    await _progressRepository.save(_progress);
    _radarLoaded = false;
    notifyListeners();
    unawaited(refreshLiveFeed());
  }

  Future<void> refreshLiveFeed() async {
    _telescopeGalleries.remove(_activeGalleryKey);
    await _loadLiveNasaContent();
  }

  Future<List<NasaMediaItem>> loadPhotosForObject(CosmicObject obj) async {
    final res = await _nasaApiService.searchNasaLibrary(obj.nasaQuery, limit: 6);
    return res.data ?? const [];
  }

  Future<List<NasaMediaItem>> loadPhotosForStar(StarEntry star) async {
    final query = star.nasaQuery.isNotEmpty ? star.nasaQuery : star.name;
    final primary = await _nasaApiService.searchNasaLibrary(query, limit: 6);
    if ((primary.data ?? const []).isNotEmpty) return primary.data!;
    final fallback = await _nasaApiService.searchNasaLibrary(
      'nebula star cluster',
      limit: 6,
    );
    return fallback.data ?? const [];
  }

  Future<void> searchNasaArchive(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _searchResults = const [];
      _searchError = null;
      _lastTranslatedQuery = null;
      notifyListeners();
      return;
    }
    _isSearchingNasa = true;
    _searchError = null;
    final translated = SpaceQueryTranslator.toEnglishNasaQuery(trimmed);
    _lastTranslatedQuery = translated;
    notifyListeners();

    final res = await _nasaApiService.searchNasaLibrary(translated, limit: 15);
    if (_disposed) return;
    if (!res.isSuccess) {
      _searchResults = const [];
      _searchError = res.message ?? 'Error al buscar en el archivo NASA.';
    } else {
      _searchResults = res.data ?? const [];
    }
    _isSearchingNasa = false;
    notifyListeners();
  }

  void markDiscovered(String objectId) {
    if (_progress.discoveredIds.contains(objectId)) return;
    _progress = _progress.copyWith(
      xp: _progress.xp + 20,
      discoveredIds: {..._progress.discoveredIds, objectId},
    );
    unawaited(_progressRepository.save(_progress));
    notifyListeners();
  }

  bool submitQuizAnswer(CosmicObject obj, int selectedIndex) {
    final correct = selectedIndex == obj.quiz.correctIndex;
    if (correct && !_progress.completedQuizIds.contains(obj.id)) {
      _progress = _progress.copyWith(
        xp: _progress.xp + 50,
        completedQuizIds: {..._progress.completedQuizIds, obj.id},
      );
      HapticFeedback.mediumImpact();
      unawaited(_progressRepository.save(_progress));
      notifyListeners();
    } else {
      HapticFeedback.lightImpact();
    }
    return correct;
  }

  void toggleFavorite(String objectId) {
    final next = Set<String>.from(_progress.favoriteIds);
    if (next.contains(objectId)) {
      next.remove(objectId);
    } else {
      next.add(objectId);
    }
    _progress = _progress.copyWith(favoriteIds: next);
    HapticFeedback.lightImpact();
    unawaited(_progressRepository.save(_progress));
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

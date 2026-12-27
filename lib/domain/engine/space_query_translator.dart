/// Translates Spanish astronomical queries into English terms expected by
/// NASA's Image & Video Library (`images-api.nasa.gov`).
class SpaceQueryTranslator {
  SpaceQueryTranslator._();

  static const Map<String, String> _multiWordMap = {
    'agujeros negros': 'black hole',
    'agujero negro': 'black hole',
    'via lactea': 'Milky Way',
    'sistema solar': 'solar system',
    'estrella de neutrones': 'neutron star',
    'estrellas de neutrones': 'neutron star',
    'enana blanca': 'white dwarf',
    'gigante roja': 'red giant',
    'materia oscura': 'dark matter',
    'energia oscura': 'dark energy',
    'estacion espacial': 'space station',
    'telescopio james webb': 'James Webb Space Telescope',
    'james webb': 'James Webb',
    'pilares de la creacion': 'Pillars of Creation',
    'cinturon de asteroides': 'asteroid belt',
    'nube de oort': 'Oort cloud',
    'aurora boreal': 'aurora',
    'rayos x': 'X-ray',
    'luz infrarroja': 'infrared',
    'ondas gravitacionales': 'gravitational waves',
  };

  static const Map<String, String> _singleWordMap = {
    'sol': 'Sun solar',
    'marte': 'Mars',
    'luna': 'Moon lunar',
    'tierra': 'Earth',
    'jupiter': 'Jupiter',
    'saturno': 'Saturn',
    'urano': 'Uranus',
    'neptuno': 'Neptune',
    'pluton': 'Pluto',
    'mercurio': 'Mercury',
    'venus': 'Venus',
    'estrella': 'star',
    'estrellas': 'stars',
    'galaxia': 'galaxy',
    'galaxias': 'galaxies',
    'nebulosa': 'nebula',
    'nebulosas': 'nebula',
    'planeta': 'planet',
    'planetas': 'planets',
    'exoplaneta': 'exoplanet',
    'exoplanetas': 'exoplanets',
    'cometa': 'comet',
    'cometas': 'comet',
    'asteroide': 'asteroid',
    'asteroides': 'asteroid',
    'pulsar': 'pulsar',
    'pulsares': 'pulsar',
    'supernova': 'supernova',
    'eclipse': 'eclipse',
    'crater': 'crater',
    'crateres': 'crater',
    'anillo': 'ring',
    'anillos': 'rings',
    'cohete': 'rocket',
    'cohetes': 'rocket',
    'astronauta': 'astronaut',
    'astronautas': 'astronaut',
    'satelite': 'satellite',
    'satelites': 'satellite',
    'orion': 'Orion',
    'andromeda': 'Andromeda',
    'cangrejo': 'Crab Nebula',
    'universo': 'universe',
    'espacio': 'space',
    'cosmos': 'cosmos',
    'orbita': 'orbit',
    'telescopio': 'telescope',
    'rover': 'rover',
    'volcan': 'volcano',
    'tormenta': 'storm',
    'mancha': 'spot',
    'solar': 'solar',
  };

  static const Set<String> _spanishStopWords = {
    'en',
    'de',
    'del',
    'la',
    'el',
    'los',
    'las',
    'un',
    'una',
    'unos',
    'unas',
    'y',
    'o',
    'con',
    'sobre',
    'para',
    'por',
  };

  /// Converts a Spanish or mixed query into a clean English NASA search query.
  static String toEnglishNasaQuery(String rawSpanishQuery) {
    final trimmed = rawSpanishQuery.trim();
    if (trimmed.isEmpty) return '';

    var working = _removeDiacritics(trimmed.toLowerCase());
    var translatedAny = false;

    // 1. Replace multi-word phrases first (longest keys first by definition order).
    for (final entry in _multiWordMap.entries) {
      final pattern = RegExp(r'\b' + RegExp.escape(entry.key) + r'\b');
      if (pattern.hasMatch(working)) {
        working = working.replaceAll(pattern, ' ${entry.value} ');
        translatedAny = true;
      }
    }

    // 2. Tokenize and translate individual Spanish terms while preserving
    //    catalog identifiers (e.g. NGC 1300, M31, TRAPPIST-1).
    final rawTokens = working
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

    final outputTokens = <String>[];
    for (final token in rawTokens) {
      final normalized = _removeDiacritics(token.toLowerCase());
      final replacement = _singleWordMap[normalized];
      if (replacement != null) {
        outputTokens.add(replacement);
        translatedAny = true;
      } else {
        outputTokens.add(token);
      }
    }

    // 3. Remove Spanish connectors only if we actually translated Spanish terms.
    final filtered = translatedAny
        ? outputTokens
            .where((t) => !_spanishStopWords.contains(t.toLowerCase()))
            .toList()
        : outputTokens;

    final result = filtered.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    return result.isEmpty ? trimmed : result;
  }

  static String _removeDiacritics(String input) {
    return input
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }
}

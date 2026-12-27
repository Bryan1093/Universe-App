class StarEntry {
  const StarEntry({
    required this.id,
    required this.name,
    required this.constellation,
    required this.raHours,
    required this.decDeg,
    required this.magnitude,
    required this.spectralType,
    required this.colorHex,
    required this.distanceLy,
    required this.fact,
    this.starTypeEs = 'Estrella',
    this.tempCelsius = 5500,
    this.solarRadii = 1.0,
    this.nasaQuery = '',
  });

  final String id;
  final String name;
  final String constellation;
  final double raHours;
  final double decDeg;
  final double magnitude;
  final String spectralType;
  final String colorHex;
  final double distanceLy;
  final String fact;
  final String starTypeEs;
  final double tempCelsius;
  final double solarRadii;
  final String nasaQuery;

  factory StarEntry.fromJson(Map<String, dynamic> json) {
    return StarEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      constellation: json['constellation'] as String,
      raHours: (json['raHours'] as num).toDouble(),
      decDeg: (json['decDeg'] as num).toDouble(),
      magnitude: (json['magnitude'] as num).toDouble(),
      spectralType: json['spectralType'] as String,
      colorHex: json['colorHex'] as String,
      distanceLy: (json['distanceLy'] as num).toDouble(),
      fact: json['fact'] as String,
      starTypeEs: json['starTypeEs'] as String? ?? 'Estrella',
      tempCelsius: (json['tempCelsius'] as num?)?.toDouble() ?? 5500.0,
      solarRadii: (json['solarRadii'] as num?)?.toDouble() ?? 1.0,
      nasaQuery: json['nasaQuery'] as String? ?? (json['name'] as String),
    );
  }
}

class ConstellationLine {
  const ConstellationLine({
    required this.constellation,
    required this.fromId,
    required this.toId,
  });

  final String constellation;
  final String fromId;
  final String toId;

  factory ConstellationLine.fromJson(Map<String, dynamic> json) {
    return ConstellationLine(
      constellation: json['constellation'] as String,
      fromId: json['from'] as String,
      toId: json['to'] as String,
    );
  }
}

class StarCatalogData {
  StarCatalogData({
    required this.stars,
    required this.lines,
  }) : starById = {for (final s in stars) s.id: s};

  final List<StarEntry> stars;
  final List<ConstellationLine> lines;
  final Map<String, StarEntry> starById;

  factory StarCatalogData.fromJson(Map<String, dynamic> json) {
    final stars = (json['stars'] as List<dynamic>)
        .map((e) => StarEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    final lines = (json['constellationLines'] as List<dynamic>)
        .map((e) => ConstellationLine.fromJson(e as Map<String, dynamic>))
        .toList();
    return StarCatalogData(stars: stars, lines: lines);
  }
}

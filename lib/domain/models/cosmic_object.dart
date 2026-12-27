enum CosmicCategory {
  blackHole,
  pulsar,
  exoplanet,
  nebula,
  mission;

  String get label {
    switch (this) {
      case CosmicCategory.blackHole:
        return 'Agujeros Negros';
      case CosmicCategory.pulsar:
        return 'Púlsares';
      case CosmicCategory.exoplanet:
        return 'Exoplanetas';
      case CosmicCategory.nebula:
        return 'Nebulosas';
      case CosmicCategory.mission:
        return 'Misiones';
    }
  }

  static CosmicCategory fromName(String value) {
    for (final c in CosmicCategory.values) {
      if (c.name == value) return c;
    }
    return CosmicCategory.exoplanet;
  }
}

class CosmicQuiz {
  const CosmicQuiz({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory CosmicQuiz.fromJson(Map<String, dynamic> json) {
    return CosmicQuiz(
      question: json['question'] as String,
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndex: (json['correctIndex'] as num).toInt(),
      explanation: json['explanation'] as String,
    );
  }
}

class CosmicObject {
  const CosmicObject({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.summary,
    required this.whatIfStory,
    required this.distanceLightYears,
    required this.radiusInEarths,
    required this.gravityInGs,
    required this.temperatureCelsius,
    required this.nasaQuery,
    this.nasaId = '',
    this.mediaType = 'Archivo NASA',
    this.sourceUrl = '',
    required this.accentHex,
    required this.credit,
    this.imageBadge = 'Archivo NASA',
    required this.funFacts,
    required this.quiz,
  });

  final String id;
  final String name;
  final CosmicCategory category;
  final String tagline;
  final String summary;
  final String whatIfStory;
  final double distanceLightYears;
  final double radiusInEarths;
  final double gravityInGs;
  final double? temperatureCelsius;
  final String nasaQuery;
  final String nasaId;
  final String mediaType;
  final String sourceUrl;
  final String accentHex;
  final String credit;
  final String imageBadge;
  final List<String> funFacts;
  final CosmicQuiz quiz;

  factory CosmicObject.fromJson(Map<String, dynamic> json) {
    return CosmicObject(
      id: json['id'] as String,
      name: json['name'] as String,
      category: CosmicCategory.fromName(json['category'] as String),
      tagline: json['tagline'] as String,
      summary: json['summary'] as String,
      whatIfStory: json['whatIfStory'] as String,
      distanceLightYears: (json['distanceLightYears'] as num).toDouble(),
      radiusInEarths: (json['radiusInEarths'] as num).toDouble(),
      gravityInGs: (json['gravityInGs'] as num).toDouble(),
      temperatureCelsius: (json['temperatureCelsius'] as num?)?.toDouble(),
      nasaQuery: json['nasaQuery'] as String,
      nasaId: json['nasaId'] as String? ?? '',
      mediaType: json['mediaType'] as String? ?? 'Archivo NASA',
      sourceUrl: json['sourceUrl'] as String? ?? '',
      accentHex: json['accentHex'] as String,
      credit: json['credit'] as String,
      imageBadge: json['imageBadge'] as String? ?? 'Archivo NASA',
      funFacts: (json['funFacts'] as List<dynamic>).cast<String>(),
      quiz: CosmicQuiz.fromJson(json['quiz'] as Map<String, dynamic>),
    );
  }
}

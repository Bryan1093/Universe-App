class ExplorerProgress {
  const ExplorerProgress({
    required this.xp,
    required this.streakDays,
    required this.lastVisitDateIso,
    required this.discoveredIds,
    required this.completedQuizIds,
    required this.favoriteIds,
    this.customNasaApiKey,
  });

  final int xp;
  final int streakDays;
  final String lastVisitDateIso;
  final Set<String> discoveredIds;
  final Set<String> completedQuizIds;
  final Set<String> favoriteIds;
  final String? customNasaApiKey;

  factory ExplorerProgress.initial({DateTime? nowUtc}) {
    final d = (nowUtc ?? DateTime.now().toUtc()).toIso8601String().substring(0, 10);
    return ExplorerProgress(
      xp: 0,
      streakDays: 1,
      lastVisitDateIso: d,
      discoveredIds: const <String>{},
      completedQuizIds: const <String>{},
      favoriteIds: const <String>{},
    );
  }

  String get rankTitle {
    if (xp >= 500) return 'Maestro del Universo';
    if (xp >= 300) return 'Cartógrafo Cósmico';
    if (xp >= 160) return 'Astrofísico';
    if (xp >= 60) return 'Navegante Estelar';
    return 'Observador';
  }

  int get nextRankXp {
    if (xp >= 500) return 500;
    if (xp >= 300) return 500;
    if (xp >= 160) return 300;
    if (xp >= 60) return 160;
    return 60;
  }

  ExplorerProgress registerDailyVisit(DateTime nowUtc) {
    final today = nowUtc.toUtc().toIso8601String().substring(0, 10);
    if (today == lastVisitDateIso) return this;

    final prev = DateTime.tryParse(lastVisitDateIso);
    if (prev == null) {
      return copyWith(streakDays: 1, lastVisitDateIso: today);
    }
    final prevUtc = DateTime.utc(prev.year, prev.month, prev.day);
    final nowDayUtc = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    final diffDays = nowDayUtc.difference(prevUtc).inDays;
    final nextStreak = diffDays == 1 ? streakDays + 1 : 1;
    return copyWith(streakDays: nextStreak, lastVisitDateIso: today);
  }

  ExplorerProgress copyWith({
    int? xp,
    int? streakDays,
    String? lastVisitDateIso,
    Set<String>? discoveredIds,
    Set<String>? completedQuizIds,
    Set<String>? favoriteIds,
    String? customNasaApiKey,
    bool clearCustomApiKey = false,
  }) {
    return ExplorerProgress(
      xp: xp ?? this.xp,
      streakDays: streakDays ?? this.streakDays,
      lastVisitDateIso: lastVisitDateIso ?? this.lastVisitDateIso,
      discoveredIds: discoveredIds ?? this.discoveredIds,
      completedQuizIds: completedQuizIds ?? this.completedQuizIds,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      customNasaApiKey: clearCustomApiKey
          ? null
          : (customNasaApiKey ?? this.customNasaApiKey),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'xp': xp,
      'streakDays': streakDays,
      'lastVisitDateIso': lastVisitDateIso,
      'discoveredIds': discoveredIds.toList(),
      'completedQuizIds': completedQuizIds.toList(),
      'favoriteIds': favoriteIds.toList(),
      'customNasaApiKey': customNasaApiKey,
    };
  }

  factory ExplorerProgress.fromJson(Map<String, dynamic> json) {
    return ExplorerProgress(
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 1,
      lastVisitDateIso: json['lastVisitDateIso'] as String? ??
          DateTime.now().toUtc().toIso8601String().substring(0, 10),
      discoveredIds:
          (json['discoveredIds'] as List<dynamic>? ?? []).cast<String>().toSet(),
      completedQuizIds:
          (json['completedQuizIds'] as List<dynamic>? ?? []).cast<String>().toSet(),
      favoriteIds:
          (json['favoriteIds'] as List<dynamic>? ?? []).cast<String>().toSet(),
      customNasaApiKey: json['customNasaApiKey'] as String?,
    );
  }
}

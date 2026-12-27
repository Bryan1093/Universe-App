class NearEarthAsteroid {
  const NearEarthAsteroid({
    required this.id,
    required this.name,
    required this.diameterMinMeters,
    required this.diameterMaxMeters,
    required this.velocityKmPerHour,
    required this.missDistanceKm,
    required this.isPotentiallyHazardous,
  });

  final String id;
  final String name;
  final double diameterMinMeters;
  final double diameterMaxMeters;
  final double velocityKmPerHour;
  final double missDistanceKm;
  final bool isPotentiallyHazardous;
}

class SolarFlareEvent {
  const SolarFlareEvent({
    required this.flrId,
    required this.classType,
    required this.beginTime,
    required this.peakTime,
    required this.sourceLocation,
  });

  final String flrId;
  final String classType;
  final String beginTime;
  final String peakTime;
  final String sourceLocation;
}

class EpicEarthImage {
  const EpicEarthImage({
    required this.identifier,
    required this.caption,
    required this.date,
    required this.imageUrl,
  });

  final String identifier;
  final String caption;
  final String date;
  final String imageUrl;
}

class EarthNaturalEvent {
  const EarthNaturalEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.dateIso,
  });

  final String id;
  final String title;
  final String category;
  final String dateIso;
}

class LiveExoplanet {
  const LiveExoplanet({
    required this.name,
    required this.hostStar,
    required this.discoveryYear,
    required this.discoveryMethod,
    required this.radiusEarths,
    required this.distanceLightYears,
  });

  final String name;
  final String hostStar;
  final int discoveryYear;
  final String discoveryMethod;
  final double radiusEarths;
  final double distanceLightYears;
}

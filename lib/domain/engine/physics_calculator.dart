import 'dart:math';

class PhysicsCalculator {
  const PhysicsCalculator._();

  static const double kmPerLightYear = 9.4607304725808e12;
  static const double hoursPerJulianYear = 8766.0;

  static double weightOnObject(double earthWeightKg, double gravityInGs) {
    if (earthWeightKg <= 0 || gravityInGs < 0) return 0.0;
    return earthWeightKg * gravityInGs;
  }

  static double travelTimeYears(
    double distanceLightYears,
    double speedKmPerHour,
  ) {
    if (distanceLightYears <= 0 || speedKmPerHour <= 0) return 0.0;
    final totalKm = distanceLightYears * kmPerLightYear;
    final totalHours = totalKm / speedKmPerHour;
    return totalHours / hoursPerJulianYear;
  }

  static double scaleComparisonRatio(double radiusA, double radiusB) {
    if (radiusA <= 0 || radiusB <= 0) return 0.0;
    return radiusA / radiusB;
  }

  static String formatLargeNumber(double value) {
    if (value.isNaN || value.isInfinite) return '0';
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 1e12) return '$sign${_trimZero(abs / 1e12)} billones';
    if (abs >= 1e9) return '$sign${_trimZero(abs / 1e9)} mil M';
    if (abs >= 1e6) return '$sign${_trimZero(abs / 1e6)} M';
    if (abs >= 1e3) return '$sign${_trimZero(abs / 1e3)} mil';
    if (abs >= 10) return '$sign${abs.toStringAsFixed(1)}';
    if (abs >= 0.01) return '$sign${abs.toStringAsFixed(2)}';
    if (abs == 0) return '0';
    return value.toStringAsExponential(2);
  }

  static String _trimZero(double val) {
    final s = val >= 100 ? val.toStringAsFixed(0) : val.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  static String formatTemperature(double? celsius) {
    if (celsius == null) return 'Sin dato';
    return '${formatLargeNumber(celsius)} °C';
  }

  static String formatGravity(double gs) {
    if (gs <= 0) return 'Ingravidez (0 G)';
    if (gs >= 1e9) {
      return '${_trimZero(gs / 1e9)} mil millones × Tierra';
    }
    if (gs >= 1e6) {
      return '${_trimZero(gs / 1e6)} M × Tierra';
    }
    if (gs >= 1e3) {
      return '${_trimZero(gs / 1e3)} mil × Tierra';
    }
    if (gs < 0.01) {
      return '${gs.toStringAsFixed(4)} × Tierra';
    }
    return '${gs.toStringAsFixed(2)} × Tierra';
  }

  static String formatRadius(double earths) {
    if (earths <= 0) return 'Desconocido';
    if (earths < 0.01) {
      final km = earths * 6371.0;
      if (km < 1) {
        return '~${(km * 1000).toStringAsFixed(0)} m';
      }
      return '~${km.toStringAsFixed(1)} km';
    }
    return '${formatLargeNumber(earths)} × Tierra';
  }

  static String formatDistance(double? lightYears) {
    if (lightYears == null) return 'Sin dato';
    if (lightYears < 0.0001) {
      final km = lightYears * kmPerLightYear;
      return '${formatLargeNumber(km)} km';
    }
    return '${formatLargeNumber(lightYears)} años luz';
  }

  static String formatDurationYears(double years) {
    if (years <= 0) return '0 s';
    final seconds = years * hoursPerJulianYear * 3600;
    if (seconds < 60) return '${seconds.toStringAsFixed(1)} seg';
    final minutes = seconds / 60;
    if (minutes < 60) return '${minutes.toStringAsFixed(1)} min';
    final hours = minutes / 60;
    if (hours < 24) return '${hours.toStringAsFixed(1)} h';
    final days = hours / 24;
    if (days < 365.25) return '${days.toStringAsFixed(1)} días';
    if (years >= 1e9) return '${_trimZero(years / 1e9)} mil M años';
    if (years >= 1e6) return '${_trimZero(years / 1e6)} M años';
    if (years >= 1e3) return '${_trimZero(years / 1e3)} mil años';
    return '${max(1.0, years).toStringAsFixed(1)} años';
  }

  static String formatIsoDateEs(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return isoDate;
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  static String lightEmittedYear(
    double distanceLightYears, {
    int currentYear = 2026,
  }) {
    if (distanceLightYears < 1) return 'Este año';
    if (distanceLightYears > currentYear) {
      return 'Hace ${formatLargeNumber(distanceLightYears)} años';
    }
    final year = currentYear - distanceLightYears.round();
    if (year <= 0) {
      return '${(1 - year)} a.C.';
    }
    return 'Año $year';
  }
}

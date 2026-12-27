class DailyApod {
  const DailyApod({
    required this.title,
    required this.date,
    required this.explanation,
    required this.imageUrl,
    required this.credit,
    required this.isPublicDomain,
  });

  final String title;
  final String date;
  final String explanation;
  final String imageUrl;
  final String credit;
  final bool isPublicDomain;
}

class NasaMediaItem {
  const NasaMediaItem({
    required this.nasaId,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.center,
    required this.dateCreated,
  });

  final String nasaId;
  final String title;
  final String description;
  final String imageUrl;
  final String center;
  final String dateCreated;
}

class Film {
  const Film({
    required this.id,
    required this.title,
    required this.genre,
    this.posterUrl,
    this.premiered,
    this.ended,
    this.countryCode,
    this.countryName,
    this.rating,
  });
  final int id;
  final String title, genre;
  final String? posterUrl, premiered, ended, countryCode, countryName;
  final double? rating;

  String get flag {
    final code = countryCode?.toUpperCase();
    if (code == null || code.length != 2) return '🌐';
    return String.fromCharCodes(code.codeUnits.map((c) => 0x1F1E6 + c - 65));
  }

  factory Film.fromJson(Map<String, dynamic> json) {
    final genres = (json['genres'] as List? ?? []).whereType<String>();
    final country =
        json['network']?['country'] ?? json['webChannel']?['country'];
    return Film(
      id: json['id'] as int,
      title: json['name'] as String? ?? 'Tanpa judul',
      genre: genres.isEmpty ? 'Tidak tersedia' : genres.join(', '),
      posterUrl: json['image']?['medium'] as String?,
      premiered: json['premiered'] as String?,
      ended: json['ended'] as String?,
      countryCode: country?['code'] as String?,
      countryName: country?['name'] as String?,
      rating: (json['rating']?['average'] as num?)?.toDouble(),
    );
  }
}

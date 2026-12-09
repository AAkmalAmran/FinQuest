class ClaimedArticle {
  const ClaimedArticle({
    required this.url,
    required this.claimedDate,
  });

  factory ClaimedArticle.fromMap(Map<String, dynamic> map) {
    return ClaimedArticle(
      url: map['url'] as String,
      claimedDate: map['claimed_date'] as String,
    );
  }

  final String url;
  final String claimedDate;

  Map<String, dynamic> toDbMap() {
    return {
      'url': url,
      'claimed_date': claimedDate,
    };
  }
}

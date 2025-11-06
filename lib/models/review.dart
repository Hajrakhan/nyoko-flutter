class Review {
  final String id;
  final String authorName;
  final String? authorAvatar;
  final double rating;
  final String text;
  final DateTime date;
  final ReviewType type;
  final String? authorUrl;
  final String? reviewUrl;
  final String? locationId;
  final String? userId;
  final String? reviewText; // For local API compatibility

  Review({
    required this.id,
    required this.authorName,
    this.authorAvatar,
    required this.rating,
    required this.text,
    required this.date,
    required this.type,
    this.authorUrl,
    this.reviewUrl,
    this.locationId,
    this.userId,
    this.reviewText,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id']?.toString() ?? '',
      authorName: json['author_name'] ?? json['user']?['username'] ?? '',
      authorAvatar: json['author_avatar'] ?? json['user']?['profile_photo'],
      rating: (json['rating'] ?? 0).toDouble(),
      text: json['text'] ?? json['review_text'] ?? '',
      date: DateTime.tryParse(json['date'] ?? json['date_created'] ?? '') ??
          DateTime.now(),
      type: ReviewType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ReviewType.app,
      ),
      authorUrl: json['author_url'],
      reviewUrl: json['review_url'],
      locationId: json['location']?.toString(),
      userId: json['user']?['id']?.toString(),
      reviewText: json['review_text'],
    );
  }

  // Factory for Google Maps API response
  factory Review.fromGoogleMapsJson(Map<String, dynamic> json) {
    return Review(
      id: json['author_name'] +
          '_' +
          DateTime.now().millisecondsSinceEpoch.toString(),
      authorName: json['author_name'] ?? '',
      authorAvatar: json['profile_photo_url'],
      rating: (json['rating'] ?? 0).toDouble(),
      text: json['text'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch((json['time'] ?? 0) * 1000),
      type: ReviewType.google,
      authorUrl: json['author_url'],
      reviewUrl: json['relative_time_description'],
    );
  }

  // Factory for local API response
  factory Review.fromLocalApiJson(Map<String, dynamic> json) {
    return Review(
      id: json['id']?.toString() ?? '',
      authorName: json['user']?['username'] ?? '',
      authorAvatar: json['user']?['profile_photo'],
      rating: (json['rating'] ?? 0).toDouble(),
      text: json['review_text'] ?? '',
      date: DateTime.tryParse(json['date_created'] ?? '') ?? DateTime.now(),
      type: ReviewType.app,
      locationId: json['location']?.toString(),
      userId: json['user']?['id']?.toString(),
      reviewText: json['review_text'],
    );
  }
}

enum ReviewType {
  google,
  tripadvisor,
  app,
}

class ReviewSummary {
  final double averageRating;
  final int totalReviews;
  final Map<ReviewType, int> reviewsByType;
  final Map<int, int> ratingDistribution;

  ReviewSummary({
    required this.averageRating,
    required this.totalReviews,
    required this.reviewsByType,
    required this.ratingDistribution,
  });

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    return ReviewSummary(
      averageRating: (json['average_rating'] ?? 0).toDouble(),
      totalReviews: json['total_reviews'] ?? 0,
      reviewsByType: Map<ReviewType, int>.from(
        (json['reviews_by_type'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(
            ReviewType.values.firstWhere((e) => e.name == key),
            value as int,
          ),
        ),
      ),
      ratingDistribution: Map<int, int>.from(
        (json['rating_distribution'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(int.parse(key), value as int),
        ),
      ),
    );
  }
}

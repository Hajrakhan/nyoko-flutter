import 'dart:convert';

class PublicPortfolioPaginatedResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<PublicPortfolioItem> results;

  PublicPortfolioPaginatedResponse({
    required this.count,
    required this.next,
    required this.previous,
    required this.results,
  });

  factory PublicPortfolioPaginatedResponse.fromJson(Map<String, dynamic> json) {
    return PublicPortfolioPaginatedResponse(
      count: json['count'] ?? 0,
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => PublicPortfolioItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PublicPortfolioItem {
  final int id;
  final int user;
  final String type;
  final String file;
  final String thumbnail;
  final String details;
  final bool featured;
  final dynamic tags;
  final DateTime dateCreated;
  final PublicPortfolioCategory category;
  bool isBookmarked;

  PublicPortfolioItem({
    required this.id,
    required this.user,
    required this.type,
    required this.file,
    required this.thumbnail,
    required this.details,
    required this.featured,
    required this.tags,
    required this.dateCreated,
    required this.category,
    required this.isBookmarked,
  });

  factory PublicPortfolioItem.fromJson(Map<String, dynamic> json) {
    return PublicPortfolioItem(
      id: json['id'],
      user: json['user'],
      type: json['type'],
      file: json['file'],
      thumbnail: json['thumbnail'],
      details: json['details'],
      featured: json['featured'],
      tags: json['tags'],
      dateCreated: DateTime.parse(json['date_created']),
      category: PublicPortfolioCategory.fromJson(json['category']),
      isBookmarked: json['is_bookmarked'] ?? false,
    );
  }
}

class PublicPortfolioCategory {
  final int id;
  final String name;
  final String description;

  PublicPortfolioCategory({
    required this.id,
    required this.name,
    required this.description,
  });

  factory PublicPortfolioCategory.fromJson(Map<String, dynamic> json) {
    return PublicPortfolioCategory(
      id: json['id'],
      name: json['name'],
      description: json['description'],
    );
  }
}

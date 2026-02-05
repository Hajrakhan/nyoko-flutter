class Blog {
  final int id;
  final String title;
  final String description;
  final BlogImage? featuredImage;
  final List<BlogSection> sections;
  final DateTime createdAt;
  final DateTime updatedAt;

  Blog({
    required this.id,
    required this.title,
    required this.description,
    this.featuredImage,
    required this.sections,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      featuredImage: json['featured_image'] != null
          ? BlogImage.fromJson(json['featured_image'] as Map<String, dynamic>)
          : null,
      sections: (json['sections'] as List<dynamic>?)
              ?.map((section) =>
                  BlogSection.fromJson(section as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'featured_image': featuredImage?.toJson(),
      'sections': sections.map((s) => s.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class BlogImage {
  final int id;
  final String file;
  final String? thumbnail;

  BlogImage({
    required this.id,
    required this.file,
    this.thumbnail,
  });

  factory BlogImage.fromJson(Map<String, dynamic> json) {
    return BlogImage(
      id: json['id'] as int,
      file: json['file'] as String,
      thumbnail: json['thumbnail'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file': file,
      'thumbnail': thumbnail,
    };
  }
}

class BlogSection {
  final int id;
  final String title;
  final String description;
  final BlogImage? image;
  final int order;
  final DateTime createdAt;

  BlogSection({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    required this.order,
    required this.createdAt,
  });

  factory BlogSection.fromJson(Map<String, dynamic> json) {
    return BlogSection(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      image: json['image'] != null
          ? BlogImage.fromJson(json['image'] as Map<String, dynamic>)
          : null,
      order: json['order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image?.toJson(),
      'order': order,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class BlogsResponse {
  final List<Blog> blogs;
  final int count;
  final String? next;
  final String? previous;

  BlogsResponse({
    required this.blogs,
    required this.count,
    this.next,
    this.previous,
  });

  factory BlogsResponse.fromJson(Map<String, dynamic> json) {
    return BlogsResponse(
      blogs: (json['results'] as List<dynamic>?)
              ?.map((blog) => Blog.fromJson(blog as Map<String, dynamic>))
              .toList() ??
          [],
      count: json['count'] as int? ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
    );
  }
}

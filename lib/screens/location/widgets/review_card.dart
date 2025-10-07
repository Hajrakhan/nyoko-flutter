import 'package:flutter/material.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/models/review.dart';
import 'package:url_launcher/url_launcher.dart';

class ReviewCard extends StatelessWidget {
  final Review review;
  final bool isTablet;

  const ReviewCard({
    Key? key,
    required this.review,
    required this.isTablet,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isTablet ? 20 : 16),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorConsts.kBodyTextColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with author info and rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: isTablet ? 24 : 20,
                backgroundColor: _getReviewTypeColor(review.type),
                child: review.authorAvatar != null
                    ? ClipOval(
                        child: Image.network(
                          review.authorAvatar!,
                          width: isTablet ? 48 : 40,
                          height: isTablet ? 48 : 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildDefaultAvatar(),
                        ),
                      )
                    : _buildDefaultAvatar(),
              ),
              const SizedBox(width: 12),

              // Author info and rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.authorName,
                            style: TextStyle(
                              fontSize: isTablet ? 18 : 16,
                              fontWeight: FontWeight.bold,
                              color: ColorConsts.kTextColor,
                            ),
                          ),
                        ),
                        _buildReviewTypeBadge(review.type, isTablet),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildStarRating(review.rating, isTablet),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(review.date),
                          style: TextStyle(
                            fontSize: isTablet ? 14 : 12,
                            color: ColorConsts.kBodyTextColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Review text
          Text(
            review.text,
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              color: ColorConsts.kTextColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Icon(
      Icons.person,
      color: Colors.white,
      size: isTablet ? 24 : 20,
    );
  }

  Widget _buildStarRating(double rating, bool isTablet) {
    return Row(
      children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isFilled = starIndex <= rating;
        final isHalfFilled = starIndex - 0.5 <= rating && starIndex > rating;

        return Icon(
          isFilled
              ? Icons.star
              : isHalfFilled
                  ? Icons.star_half
                  : Icons.star_border,
          color: Colors.amber,
          size: isTablet ? 18 : 14,
        );
      }),
    );
  }

  Widget _buildReviewTypeBadge(ReviewType type, bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 12 : 8,
        vertical: isTablet ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: _getReviewTypeColor(type).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getReviewTypeColor(type).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getReviewTypeIcon(type),
            size: isTablet ? 14 : 12,
            color: _getReviewTypeColor(type),
          ),
          const SizedBox(width: 4),
          Text(
            _getReviewTypeName(type),
            style: TextStyle(
              fontSize: isTablet ? 12 : 10,
              color: _getReviewTypeColor(type),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getReviewTypeColor(ReviewType type) {
    switch (type) {
      case ReviewType.google:
        return Colors.green;
      case ReviewType.tripadvisor:
        return Colors.teal;
      case ReviewType.app:
        return ColorConsts.blueColor;
    }
  }

  IconData _getReviewTypeIcon(ReviewType type) {
    switch (type) {
      case ReviewType.google:
        return Icons.map;
      case ReviewType.tripadvisor:
        return Icons.travel_explore;
      case ReviewType.app:
        return Icons.phone_android;
    }
  }

  String _getReviewTypeName(ReviewType type) {
    switch (type) {
      case ReviewType.google:
        return 'Google';
      case ReviewType.tripadvisor:
        return 'TripAdvisor';
      case ReviewType.app:
        return 'App';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    }
  }

  Future<void> _launchExternalReview(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Handle error silently or show a snackbar
    }
  }
}

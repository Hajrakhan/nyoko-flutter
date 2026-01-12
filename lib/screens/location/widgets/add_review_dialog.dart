import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qap/Utils/consts/color_consts.dart';
import 'package:qap/screens/location/controller/review_controller.dart';
import 'package:qap/not-used-screen/bookings/dispute/dispute-screen.dart';
import 'package:qap/backend/analytics.dart';

class AddReviewDialog extends StatefulWidget {
  final String locationId;
  final String? googlePlacesId;

  const AddReviewDialog({
    Key? key,
    required this.locationId,
    this.googlePlacesId,
  }) : super(key: key);

  @override
  State<AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<AddReviewDialog> {
  final TextEditingController _reviewController = TextEditingController();
  final ReviewController _reviewController_instance =
      Get.find<ReviewController>();
  int _selectedRating = 0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    Analytics.trackCustomEvent('review_dialog_open', 'review', metadata: {
      'location_id': widget.locationId,
      'google_places_id': widget.googlePlacesId,
    });
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview(context) async {
    if (_selectedRating == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && context.mounted) {
          try {
            showSnackBar(
              'Please select a rating',
              false,
              context,
            );
          } catch (e) {
            print('Error showing snackbar: $e');
          }
        }
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await _reviewController_instance.submitReview(
        locationId: widget.locationId,
        rating: _selectedRating,
        reviewText: _reviewController.text.trim().isNotEmpty
            ? _reviewController.text.trim()
            : null,
      );

      if (success) {
        Analytics.trackCustomEvent('review_submit_success', 'review', metadata: {
          'location_id': widget.locationId,
          'rating': _selectedRating,
          'has_text': _reviewController.text.trim().isNotEmpty,
          'text_length': _reviewController.text.trim().length,
        });
        // Show snackbar first, then close dialog
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.mounted) {
            try {
              showSnackBar(
                'Review submitted successfully!',
                true,
                context,
              );
            } catch (e) {
              print('Error showing snackbar: $e');
            }
          }
        });

        // Close dialog after a small delay to allow snackbar to show
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
            Navigator.of(context, rootNavigator: true).pop();
          }
        });
      } else {
        Analytics.trackCustomEvent('review_submit_failure', 'review', metadata: {
          'location_id': widget.locationId,
          'rating': _selectedRating,
          'error': _reviewController_instance.error.value.isNotEmpty
              ? _reviewController_instance.error.value
              : 'Unknown error',
        });
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && context.mounted) {
              try {
                showSnackBar(
                  _reviewController_instance.error.value.isNotEmpty
                      ? _reviewController_instance.error.value
                      : 'Failed to submit review. Please try again.',
                  false,
                  context,
                );
              } catch (e) {
                print('Error showing snackbar: $e');
              }
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.mounted) {
            try {
              showSnackBar(
                'An error occurred. Please try again.',
                false,
                context,
              );
            } catch (e2) {
              print('Error showing snackbar: $e2');
            }
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    return Dialog(
      backgroundColor: ColorConsts.popupColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
          maxWidth: isTablet ? 500 : double.infinity,
        ),
        padding: EdgeInsets.all(isTablet ? 24 : 20),
        child: SingleChildScrollView(
            child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Review',
                  style: TextStyle(
                    fontSize: isTablet ? 24 : 20,
                    fontWeight: FontWeight.bold,
                    color: ColorConsts.kTextColor,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Analytics.trackCustomEvent('review_dialog_close', 'review', metadata: {
                      'location_id': widget.locationId,
                      'action': 'close_button',
                      'had_rating': _selectedRating > 0,
                      'had_text': _reviewController.text.trim().isNotEmpty,
                    });
                    Navigator.of(context).pop();
                  },
                  icon: Icon(
                    Icons.close,
                    color: ColorConsts.kBodyTextColor,
                    size: isTablet ? 24 : 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // Rating Section
            Text(
              'Rating',
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                fontWeight: FontWeight.w600,
                color: ColorConsts.kTextColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedRating = index + 1;
                    });
                    Analytics.trackCustomEvent('review_rating_select', 'review', metadata: {
                      'location_id': widget.locationId,
                      'rating': index + 1,
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: Icon(
                      index < _selectedRating ? Icons.star : Icons.star_border,
                      color: index < _selectedRating
                          ? Colors.amber
                          : ColorConsts.kBodyTextColor.withValues(alpha: 0.3),
                      size: isTablet ? 32 : 28,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 15),

            // Review Text Section
            Text(
              'Review (Optional)',
              style: TextStyle(
                fontSize: isTablet ? 18 : 16,
                fontWeight: FontWeight.w600,
                color: ColorConsts.kTextColor,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: ColorConsts.kInputFieldColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ColorConsts.kTextColor.withValues(alpha: 0.1),
                ),
              ),
              child: TextField(
                controller: _reviewController,
                maxLines: 4,
                maxLength: 500,
                style: TextStyle(
                  fontSize: isTablet ? 16 : 14,
                  color: ColorConsts.kTextColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Share your experience...',
                  hintStyle: TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: isTablet ? 16 : 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(isTablet ? 16 : 12),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () {
                            Analytics.trackCustomEvent('review_dialog_close', 'review', metadata: {
                              'location_id': widget.locationId,
                              'action': 'cancel_button',
                              'had_rating': _selectedRating > 0,
                              'had_text': _reviewController.text.trim().isNotEmpty,
                            });
                            Navigator.of(context).pop();
                          },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color:
                            ColorConsts.kBodyTextColor.withValues(alpha: 0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 16 : 12,
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: ColorConsts.kBodyTextColor,
                        fontSize: isTablet ? 16 : 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isSubmitting ? null : () => _submitReview(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConsts.blueColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 16 : 12,
                      ),
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            height: isTablet ? 20 : 16,
                            width: isTablet ? 20 : 16,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Submit Review',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 16 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        )),
      ),
    );
  }
}

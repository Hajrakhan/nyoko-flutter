import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/icons.dart';
import 'package:nyoko/Utils/text_consts/app_strings.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/Utils/widgets/show-images.dart';
import 'package:nyoko/auth/widgets/reused_widgets.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/bookings/dispute/dispute-screen.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/settings/profile/controller/porfolio_controller.dart';
import 'package:nyoko/Utils/reused-widgets/infowidget.dart';
import 'package:nyoko/settings/profile/widgets/portfolio_upload_btton.dart';
import 'package:cached_network_image/cached_network_image.dart';

class LikedPhotos extends StatefulWidget {
  LikedPhotos({super.key, this.isWeb});
  bool? isWeb;

  @override
  State<LikedPhotos> createState() => _LikedPhotosState();
}

class _LikedPhotosState extends State<LikedPhotos> {
  Future<dynamic>? _bookmarkImagesFuture;

  @override
  void initState() {
    super.initState();

    _refreshBookmarks();
  }

  Future<void> _refreshBookmarks() async {
    setState(() {
      _bookmarkImagesFuture = UserData().getBookmarkImages();
    });
  }

  Future<void> _removeBookmark(int pictureId) async {
    await PhotovaultBackend().bookmarkPicture(pictureId);
    setState(() {
      _refreshBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      body: Container(
        padding: const EdgeInsets.only(
          top: AlignmentConstants.topPadding,
          left: AlignmentConstants.horizontalPadding,
          right: AlignmentConstants.horizontalPadding,
        ),
        child: RefreshIndicator(
          onRefresh: _refreshBookmarks,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReusedWidgets.topBar(title: "Saved Photos"),
                const SizedBox(height: 10),
                FutureBuilder(
                  future: _bookmarkImagesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(
                            color: ColorConsts.kHighlightColor,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 48, color: Colors.red),
                              const SizedBox(height: 16),
                              Text(
                                'Failed to load saved photos',
                                style: AppStyles.body(
                                    color: ColorConsts.kBodyTextColor),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: _refreshBookmarks,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorConsts.kHighlightColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text('Try Again'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.results!.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Icon(Icons.favorite_border,
                                  size: 64, color: ColorConsts.kHighlightColor),
                              const SizedBox(height: 16),
                              Text(
                                'No saved photos yet',
                                style: AppStyles.body(
                                    color: ColorConsts.kBodyTextColor),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Photos you save will appear here',
                                style: AppStyles.smallBody(
                                    ColorConsts.kBodyTextColor),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return MasonryGridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                      ),
                      itemCount: snapshot.data!.results!.length,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      itemBuilder: (context, index) {
                        final photo = snapshot.data!.results![index];
                        return Hero(
                          tag: 'saved_photo_${photo.picture!.id}',
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AlignmentConstants.borderRadius,
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: photo.picture!.file!,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    height: 200,
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: ColorConsts.kHighlightColor,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    height: 200,
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.error_outline),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () =>
                                        _removeBookmark(photo.picture!.id!),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.9),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.1),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.favorite,
                                        color: ColorConsts.kHighlightColor,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    "What you might like",
                    style: AppStyles.bodyBold(
                        color: ColorConsts.kHeadingsAndLogosColor),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

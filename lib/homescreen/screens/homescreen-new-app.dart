// ignore: file_names
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:get/get.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/homescreen/controller/home_controller.dart';
import 'package:nyoko/homescreen/photogrpaher.dart/profile/screens/photographer-portfolio.dart';
import 'package:nyoko/quote/quote.dart';
import 'package:shimmer/shimmer.dart';
import 'package:nyoko/backend/photovault.dart';
import 'package:nyoko/splash/auth_controller.dart';
import 'package:nyoko/Utils/widgets/fullscreen-image-viewer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nyoko/models/portfolio-images.dart';

class HomeScreenAppNew extends StatefulWidget {
  const HomeScreenAppNew({super.key});

  @override
  State<HomeScreenAppNew> createState() => _HomeScreenAppNewState();
}

class _HomeScreenAppNewState extends State<HomeScreenAppNew> {
  final HomeController controller = Get.put(HomeController());
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _exploreKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConsts.kBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Tag
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: ColorConsts.kTextColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome,
                            color: ColorConsts.kExtraColor, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Professional Photography in Qatar',
                          style: TextStyle(
                            color: ColorConsts.kTextColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                // Main Heading
                const Text(
                  'Bring Your Vision to Life',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorConsts.kHeadingsAndLogosColor,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                // Subheading
                const Text(
                  "Capture your vision, story, and memories with Nyoko's handpicked creatives.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons (full width, stacked)
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          if (_exploreKey.currentContext != null) {
                            Scrollable.ensureVisible(
                              _exploreKey.currentContext!,
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        icon: const Icon(Icons.camera_alt_outlined,
                            color: ColorConsts.kTextColor),
                        label: const Text('EXPLORE CATEGORIES'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              ColorConsts.kTextColor.withOpacity(0.08),
                          foregroundColor: ColorConsts.kTextColor,
                          minimumSize: const Size.fromHeight(48),
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () {
                          GoRouter.of(context).go(
                              "/${AppRoutes.homeScreen}/${AppRoutes.quoteScreen}");
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConsts.kHighlightColor,
                          foregroundColor: ColorConsts.kTextColor,
                          minimumSize: const Size.fromHeight(48),
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text('GET A QUOTE'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Features (vertical cards)
                const Column(
                  children: [
                    _FeatureCard(
                      icon: Icons.groups,
                      title: 'Curated Photographer Network',
                      subtitle: 'Handpicked creatives. Quality-first approach.',
                      iconColor: ColorConsts.kHighlightColor,
                    ),
                    SizedBox(height: 16),
                    _FeatureCard(
                      icon: Icons.access_time,
                      title: 'On-Demand Booking',
                      subtitle:
                          'Get matched for a shoot in as little as an hour.',
                      iconColor: ColorConsts.kPendingButtonColor,
                    ),
                    SizedBox(height: 16),
                    _FeatureCard(
                      icon: Icons.favorite_border,
                      title: 'Personalised Support',
                      subtitle: 'Human help. No chatbots.',
                      iconColor: ColorConsts.kCancelButtonColor,
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                // Beta Launch Guarantee Section
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        ColorConsts.kCommonContainerColor,
                        ColorConsts.kCardsColor
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: ColorConsts.kPendingButtonColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock,
                            color: ColorConsts.kExtraColor, size: 24),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Beta Launch Guarantee',
                              style: TextStyle(
                                color: ColorConsts.kExtraColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              "As an early client, you'll get priority support, flexible rescheduling, and access to our top creative talent before anyone else.",
                              style: TextStyle(
                                color: ColorConsts.kTextColor,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  key: _exploreKey,
                  child: const Text(
                    "Explore how others are capturing their moments — then make your own.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ColorConsts.kTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 3,
                  width: 60,
                  margin: const EdgeInsets.only(top: 4, bottom: 16),
                  decoration: BoxDecoration(
                    color: ColorConsts.kHighlightColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Category Selector
                Obx(
                  () => controller.categories.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 4),
                                child: ChoiceChip(
                                  label: const Text(
                                    'All',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  selected:
                                      controller.selectedCategory.value == null,
                                  onSelected: (selected) {
                                    controller.selectedCategory.value = null;
                                  },
                                  backgroundColor: ColorConsts.kCardsColor,
                                  selectedColor: ColorConsts.kHighlightColor,
                                  labelPadding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 6),
                                  elevation: 0,
                                  pressElevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                              ),
                              ...List.generate(controller.categories.length,
                                  (index) {
                                final cat = controller.categories[index];
                                final isSelected =
                                    controller.selectedCategory.value?.id ==
                                        cat.id;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 4),
                                  child: ChoiceChip(
                                    label: Text(
                                      cat.name,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : ColorConsts.kTextColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      controller.selectedCategory.value = cat;
                                    },
                                    backgroundColor: ColorConsts.kCardsColor,
                                    selectedColor: ColorConsts.kHighlightColor,
                                    labelPadding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 6),
                                    elevation: 0,
                                    pressElevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 28),
                // Public Portfolio Images Grid
                Obx(() {
                  if (controller.publicImages.isEmpty &&
                      controller.publicImagesLoading.value) {
                    // Shimmer loading for grid
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        return Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  if (controller.publicImages.isEmpty) {
                    return const Center(child: Text('No images found.'));
                  }
                  return Column(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: controller.publicImages.length,
                        itemBuilder: (context, index) {
                          final img = controller.publicImages[index];
                          final images = controller.publicImages
                              .map((image) => PortfolioImage(
                                    id: image.id,
                                    file: image.thumbnail.isNotEmpty
                                        ? image.thumbnail
                                        : image.file,
                                    thumbnail: image.thumbnail,
                                  ))
                              .toList();
                          return GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      PhotographerPortfolioImageView(
                                        currentIndex: index,
                                        images: images,
                                      )));
                              // showFullscreenImageViewer(
                              //   context: context,
                              //   initialIndex: index,
                              //   images: images,
                              // );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: img.file,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.broken_image,
                                          size: 40, color: Colors.grey),
                                    ),
                                  ),
                                  // Category label
                                  Positioned(
                                    left: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        img.category.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Bookmark button
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: GestureDetector(
                                      onTap: () async {
                                        final isLoggedIn =
                                            Get.find<AuthController>()
                                                .isLoggedIn
                                                .value;
                                        if (!isLoggedIn) {
                                          GoRouter.of(context)
                                              .go('/${AppRoutes.loginScreen}');
                                          return;
                                        }
                                        int status = await PhotovaultBackend()
                                            .bookmarkPicture(img.id);
                                        if (status == 201 || status == 200) {
                                          img.isBookmarked = !img.isBookmarked;
                                          controller.publicImages.refresh();
                                        } else {
                                          EasyLoading.showError(
                                              'Failed to update favorite. Please try again.');
                                        }
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.8),
                                          shape: BoxShape.circle,
                                        ),
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          img.isBookmarked
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: ColorConsts.kHighlightColor,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      if (controller.publicImagesHasMore.value)
                        controller.publicImagesLoading.value
                            ? const Center(child: CircularProgressIndicator())
                            : SizedBox(
                                width: 160,
                                child: ElevatedButton(
                                  onPressed: () {
                                    controller.fetchPublicImages();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        ColorConsts.kHighlightColor,
                                    foregroundColor: ColorConsts.kTextColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    textStyle: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15),
                                  ),
                                  child: const Text('Load More'),
                                ),
                              ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ColorConsts.kTextColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

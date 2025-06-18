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
import 'package:nyoko/homescreen/widgets/image_grid_view.dart';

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
          child: Stack(children: [
        SingleChildScrollView(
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
                const SizedBox(height: 20),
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
                const SizedBox(height: 6),
                // Subheading
                const Text(
                  "Capture your vision, story, and memories with Nyoko's handpicked creatives.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 20),

                const Column(
                  children: [
                    _FeatureCard(
                      icon: Icons.groups,
                      title: 'Curated Photographer Network',
                      subtitle: 'Handpicked creatives. Quality-first approach.',
                      iconColor: ColorConsts.kHighlightColor,
                    ),
                    SizedBox(height: 10),
                    _FeatureCard(
                      icon: Icons.access_time,
                      title: 'On-Demand Booking',
                      subtitle:
                          'Get matched for a shoot in as little as an hour.',
                      iconColor: ColorConsts.kPendingButtonColor,
                    ),
                    SizedBox(height: 10),
                    _FeatureCard(
                      icon: Icons.favorite_border,
                      title: 'Personalised Support',
                      subtitle: 'Human help. No chatbots.',
                      iconColor: ColorConsts.kCancelButtonColor,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Beta Launch Guarantee Section
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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
                      const SizedBox(width: 10),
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
                Obx(() => ImageGridView(
                      images: controller.publicImages,
                      isLoading: controller.publicImagesLoading.value,
                      hasMore: controller.publicImagesHasMore.value,
                      onLoadMore: () => controller.fetchPublicImages(),
                      showBookmarkButton: true,
                      showCategoryLabel: true,
                      emptyMessage: 'No images found.',
                    )),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 20,
          right: 20,
          child: Container(
              color: ColorConsts.kBackgroundColor,
              padding: EdgeInsets.only(top: 5),
              child: ElevatedButton(
                onPressed: () {
                  GoRouter.of(context)
                      .go("/${AppRoutes.homeScreen}/${AppRoutes.quoteScreen}");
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
              )),
        ),
      ])),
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
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: ColorConsts.kCardsColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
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
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: ColorConsts.kBodyTextColor,
                    fontSize: 12,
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

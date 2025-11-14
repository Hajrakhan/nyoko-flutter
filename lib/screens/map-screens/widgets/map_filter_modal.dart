// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qpc/Utils/consts/app_styles.dart';
import 'package:qpc/Utils/consts/color_consts.dart';
import 'package:qpc/screens/map-screens/controller/map_controller.dart';

class MapFilterModal extends StatelessWidget {
  final MapController controller;
  final VoidCallback onClose;
  final Function(int)? onShowResults;

  const MapFilterModal({
    super.key,
    required this.controller,
    required this.onClose,
    this.onShowResults,
  });

  // Filter options
  static const List<String> moodOptions = [
    'Relaxation',
    'Adventure',
    'Family',
    'Sightseeing',
    'Exploring',
    'Date'
  ];

  static const List<String> demographicOptions = [
    'Little Children',
    'Older Kids',
    'Teens',
    'Adults',
  ];

  static const List<String> typeOptions = [
    'Arcade',
    'Beach',
    'Restaurant',
    'Mall',
  ];

  static const List<String> budgetOptions = [
    'Low',
    'Medium',
    'High',
  ];

  static const List<String> timeOptions = [
    'Quick',
    'Half Day',
    'Full Day',
  ];

  static const List<String> timeOftheDayOptions = [
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: ColorConsts.kBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status bar spacing
            Container(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 15,
                  right: 15,
                  bottom: 10),
              decoration: BoxDecoration(
                color: ColorConsts.kBackgroundColor,
                border: Border(
                  bottom: BorderSide(
                    color: ColorConsts.kTextColor.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Close button (X)
                  GestureDetector(
                    onTap: onClose,
                    child: Container(
                      child: const Icon(
                        Icons.close,
                        size: 24,
                        color: ColorConsts.kTextColor,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      controller.selectedCategoryId.value = "";
                      controller.selectedMood.value = "";
                      controller.selectedDemographic.value = "";
                      controller.selectedType.value = "";
                      controller.selectedBudget.value = "";
                      controller.selectedTime.value = "";
                      controller.selectedTimeOfTheDay.value = "";
                      controller.fetchMapLocations("",
                          categoryId: "",
                          mood: "",
                          demographic: "",
                          type: "",
                          budget: "",
                          time: "",
                          timeOfTheDay: "");
                    },
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        color: ColorConsts.blueColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Filter Your Experience",
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFamily: kFontFamily),
                  ),
                  Text(
                    "Choose what suits your mood, budget, and time.",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        fontFamily: kFontFamily),
                  ),
                ],
              ),
            ),

            // Filter Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Categories'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All option
                        Obx(() => _buildModalCategoryChip(
                              label: 'All',
                              icon: Icons.apps,
                              isSelected:
                                  controller.selectedCategoryId.value == "",
                              onTap: () {
                                controller.selectedCategoryId.value = "";
                                controller.fetchMapLocations("",
                                    categoryId: "",
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value);
                              },
                            )),
                        // Category options
                        ...controller.mapLocationCategories.map((category) {
                          return Obx(() => _buildModalCategoryChip(
                                label: category.name ?? 'Category',
                                icon: null,
                                categoryIcon: category.icon,
                                isSelected:
                                    controller.selectedCategoryId.value ==
                                        category.id,
                                onTap: () async {
                                  controller.selectedMood.value = "";
                                  controller.selectedCategoryId.value =
                                      controller.selectedCategoryId.value ==
                                              category.id!
                                          ? ""
                                          : category.id!;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                    latitude: controller.currentLatitude.value,
                                    longitude:
                                        controller.currentLongitude.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),

                    _buildDivider(),
                    // Mood Section
                    _buildSectionHeader('Mood'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // All mood option
                        Obx(() => _buildModalCategoryChip(
                              label: 'All',
                              icon: Icons.mood,
                              isSelected: controller.selectedMood.value == "",
                              onTap: () {
                                controller.selectedMood.value = "";
                                controller.fetchMapLocations("",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: "",
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value);
                              },
                            )),
                        // Mood options
                        ...moodOptions.map((mood) {
                          return Obx(() => _buildModalCategoryChip(
                                label: mood,
                                icon: _getMoodIcon(mood),
                                isSelected:
                                    controller.selectedMood.value == mood,
                                onTap: () async {
                                  controller.selectedMood.value =
                                      controller.selectedMood.value == mood
                                          ? ""
                                          : mood;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                    _buildDivider(),
                    // Demographic Section
                    _buildSectionHeader('Demographic'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...demographicOptions.map((demographic) {
                          return Obx(() => _buildModalCategoryChip(
                                label: demographic,
                                icon: null,
                                isSelected:
                                    controller.selectedDemographic.value ==
                                        demographic,
                                onTap: () async {
                                  controller.selectedDemographic.value =
                                      controller.selectedDemographic.value ==
                                              demographic
                                          ? ""
                                          : demographic;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic: demographic,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                    _buildDivider(),
                    // Type Section
                    _buildSectionHeader('Type'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...typeOptions.map((type) {
                          return Obx(() => _buildModalCategoryChip(
                                label: type,
                                icon: null,
                                isSelected:
                                    controller.selectedType.value == type,
                                onTap: () async {
                                  controller.selectedType.value =
                                      controller.selectedType.value == type
                                          ? ""
                                          : type;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                    _buildDivider(),

                    // Budget Section
                    _buildSectionHeader('Budget'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...budgetOptions.map((budget) {
                          return Obx(() => _buildModalCategoryChip(
                                label: budget,
                                icon: null,
                                isSelected:
                                    controller.selectedBudget.value == budget,
                                onTap: () async {
                                  controller.selectedBudget.value =
                                      controller.selectedBudget.value == budget
                                          ? ""
                                          : budget;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: budget,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                    _buildDivider(),

                    // Time Section
                    _buildSectionHeader('Time Commitment'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...timeOptions.map((time) {
                          return Obx(() => _buildModalCategoryChip(
                                label: time,
                                icon: null,
                                isSelected:
                                    controller.selectedTime.value == time,
                                onTap: () async {
                                  controller.selectedTime.value =
                                      controller.selectedTime.value == time
                                          ? ""
                                          : time;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                    _buildDivider(),

                    _buildSectionHeader('Time Of The Day'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...timeOftheDayOptions.map((timeOfDay) {
                          return Obx(() => _buildModalCategoryChip(
                                label: timeOfDay,
                                icon: null,
                                isSelected:
                                    controller.selectedTimeOfTheDay.value ==
                                        timeOfDay,
                                onTap: () async {
                                  controller.selectedTimeOfTheDay.value =
                                      controller.selectedTimeOfTheDay.value ==
                                              timeOfDay
                                          ? ""
                                          : timeOfDay;
                                  await controller.fetchMapLocations(
                                    "",
                                    categoryId:
                                        controller.selectedCategoryId.value,
                                    mood: controller.selectedMood.value,
                                    demographic:
                                        controller.selectedDemographic.value,
                                    type: controller.selectedType.value,
                                    budget: controller.selectedBudget.value,
                                    time: controller.selectedTime.value,
                                    timeOfTheDay:
                                        controller.selectedTimeOfTheDay.value,
                                  );
                                },
                              ));
                        }).toList(),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer with results count and show results button
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: ColorConsts.kInputFieldColor,
                border: Border(
                  top: BorderSide(
                    color: ColorConsts.kTextColor.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Results count
                  Obx(
                    () => Text(
                      '${controller.mapLocations.length} matching results',
                      style: const TextStyle(
                        color: ColorConsts.kTextColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Show results button
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () {
                        if (controller.mapLocations.isNotEmpty &&
                            onShowResults != null) {
                          onShowResults!(
                              int.parse(controller.mapLocations.first.id));
                        } else {
                          controller.selectedLocation = null;
                        }
                        onClose();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: ColorConsts.blueColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'Show results',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ColorConsts.kTextColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        Container(
          padding: const EdgeInsets.only(top: 6),
          width: title == 'Categories' ? 50 : 40,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: ColorConsts.kTextColor,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConsts.kTextColor.withValues(alpha: 0.1),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // Helper method to build modal category chips
  Widget _buildModalCategoryChip({
    required String label,
    IconData? icon,
    String? categoryIcon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected ? ColorConsts.blueColor : ColorConsts.kInputFieldColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? ColorConsts.blueColor
                : ColorConsts.kTextColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (categoryIcon != null && categoryIcon.isNotEmpty)
              Image.asset(
                'assets/category-icons/$categoryIcon',
                width: 12,
                height: 12,
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
              )
            else if (icon != null)
              Icon(
                icon,
                size: 12,
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
              ),
            if ((categoryIcon != null && categoryIcon.isNotEmpty) ||
                icon != null)
              const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : ColorConsts.kTextColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getMoodIcon(String mood) {
    switch (mood) {
      case 'Relaxation':
        return Icons.spa;
      case 'Adventure':
        return Icons.hiking;
      case 'Family':
        return Icons.family_restroom;
      case 'Sightseeing':
        return Icons.camera_alt;
      case 'Exploring':
        return Icons.explore;
      case 'Date':
        return Icons.favorite;
      default:
        return Icons.help;
    }
  }
}

// Filter Tags Widget
class FilterTags extends StatelessWidget {
  final MapController controller;

  const FilterTags({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => controller.showMap.value &&
            (controller.selectedCategoryId.value.isNotEmpty ||
                controller.selectedMood.value.isNotEmpty ||
                controller.selectedDemographic.value.isNotEmpty ||
                controller.selectedType.value.isNotEmpty ||
                controller.selectedBudget.value.isNotEmpty ||
                controller.selectedTime.value.isNotEmpty ||
                controller.selectedTimeOfTheDay.value.isNotEmpty)
        ? Container(
            height: 30,
            margin: const EdgeInsets.only(top: 16, bottom: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 0),
              children: [
                if (controller.selectedCategoryId.value.isNotEmpty)
                  _buildFilterTag(
                    label: _getCategoryName(
                        controller, controller.selectedCategoryId.value),
                    onRemove: () {
                      controller.selectedCategoryId.value = "";
                      controller.fetchMapLocations("",
                          categoryId: "",
                          mood: controller.selectedMood.value,
                          demographic: controller.selectedDemographic.value,
                          type: controller.selectedType.value,
                          budget: controller.selectedBudget.value,
                          time: controller.selectedTime.value,
                          timeOfTheDay: controller.selectedTimeOfTheDay.value);
                    },
                  ),
                if (controller.selectedMood.value.isNotEmpty)
                  _buildFilterTag(
                    label: controller.selectedMood.value,
                    onRemove: () {
                      controller.selectedMood.value = "";
                      controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: "",
                          demographic: controller.selectedDemographic.value,
                          type: controller.selectedType.value,
                          budget: controller.selectedBudget.value,
                          time: controller.selectedTime.value,
                          timeOfTheDay: controller.selectedTimeOfTheDay.value);
                    },
                  ),
                if (controller.selectedDemographic.value.isNotEmpty)
                  _buildFilterTag(
                    label: controller.selectedDemographic.value,
                    onRemove: () {
                      controller.selectedDemographic.value = "";
                      controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: controller.selectedMood.value,
                          demographic: "",
                          type: controller.selectedType.value,
                          budget: controller.selectedBudget.value,
                          time: controller.selectedTime.value,
                          timeOfTheDay: controller.selectedTimeOfTheDay.value);
                    },
                  ),
                if (controller.selectedType.value.isNotEmpty)
                  _buildFilterTag(
                    label: controller.selectedType.value,
                    onRemove: () {
                      controller.selectedType.value = "";
                      controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: controller.selectedMood.value,
                          demographic: controller.selectedDemographic.value,
                          type: "",
                          budget: controller.selectedBudget.value,
                          time: controller.selectedTime.value,
                          timeOfTheDay: controller.selectedTimeOfTheDay.value);
                    },
                  ),
                if (controller.selectedBudget.value.isNotEmpty)
                  _buildFilterTag(
                    label: controller.selectedBudget.value,
                    onRemove: () {
                      controller.selectedBudget.value = "";
                      controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: controller.selectedMood.value,
                          demographic: controller.selectedDemographic.value,
                          type: controller.selectedType.value,
                          budget: "",
                          time: controller.selectedTime.value,
                          timeOfTheDay: controller.selectedTimeOfTheDay.value);
                    },
                  ),
                if (controller.selectedTime.value.isNotEmpty)
                  _buildFilterTag(
                    label: controller.selectedTime.value,
                    onRemove: () {
                      controller.selectedTime.value = "";
                      controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: controller.selectedMood.value,
                          demographic: controller.selectedDemographic.value,
                          type: controller.selectedType.value,
                          budget: controller.selectedBudget.value,
                          time: "",
                          timeOfTheDay: controller.selectedTimeOfTheDay.value);
                    },
                  ),
                if (controller.selectedTimeOfTheDay.value.isNotEmpty)
                  _buildFilterTag(
                    label: controller.selectedTimeOfTheDay.value,
                    onRemove: () {
                      controller.selectedTimeOfTheDay.value = "";
                      controller.fetchMapLocations("",
                          categoryId: controller.selectedCategoryId.value,
                          mood: controller.selectedMood.value,
                          demographic: controller.selectedDemographic.value,
                          type: controller.selectedType.value,
                          budget: controller.selectedBudget.value,
                          time: controller.selectedTime.value,
                          timeOfTheDay: "");
                    },
                  ),
              ],
            ),
          )
        : const SizedBox());
  }

  Widget _buildFilterTag({
    required String label,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ColorConsts.blueColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ColorConsts.blueColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to get category name by ID
  String _getCategoryName(MapController controller, String categoryId) {
    if (categoryId.isEmpty) return 'All';
    try {
      final category = controller.mapLocationCategories.firstWhere(
        (cat) => cat.id == categoryId,
      );
      return category.name ?? 'Category';
    } catch (e) {
      return 'Category';
    }
  }
}

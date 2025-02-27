import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/admin/api-calls.dart';
import 'package:nyoko/admin/models/user.dart';
import 'package:nyoko/admin/widgets/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/widgets/photographer-card.dart';
import 'package:nyoko/admin/widgets/reused-widgets.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/models/user.dart';
import '../../../auth/widgets/web-resued-widget.dart';

class UsersListScreenWeb extends StatefulWidget {
  UsersListScreenWeb({super.key, required this.screenName});
  String screenName;

  @override
  State<UsersListScreenWeb> createState() =>
      _AdminApprovalRequestScreenWebState();
}

class _AdminApprovalRequestScreenWebState extends State<UsersListScreenWeb> {
  Rx<PagingController<int, UserModel>> pagingController1 =
      Rx(PagingController(firstPageKey: 0));
  AdminControlller adminController = Get.put(AdminControlller());
  final yourScrollController = ScrollController();
  int pageSize = 10;
  Future<void> getPaginatedPhotographers(int pageKey) async {
    try {
      AdminUsers adminUsers = await AdminApis().getUsers(
          offset: pageKey,
          limit: pageSize,
          isPhotographer: widget.screenName == userScreen ? false : true);

      List<UserModel> filteredNewItems = adminUsers.results!;

      final isLastPage = adminUsers.next == null;
      if (isLastPage) {
        pagingController1.value.appendLastPage(filteredNewItems);
      } else {
        final nextPageKey = pageKey + filteredNewItems.length;
        pagingController1.value.appendPage(filteredNewItems, nextPageKey);
      }
    } catch (error) {
      pagingController1.value.error = error;
    }
  }

  @override
  void initState() {
    super.initState();
    pagingController1.value.addPageRequestListener((pageKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          getPaginatedPhotographers(pageKey);
        }
      });
    });
  }

  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AdminMyAppBar(
          isWeb: true,
        ),
        body: Padding(
          padding: const EdgeInsets.only(
            top: 20,
          ),
          child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              AlignmentConstants.getHorizontalPaddingWeb(
                                  context),
                        ),
                        child: WebReusedWidgets.headingWidget(
                            ApprovalRequestReusedWidget()
                                .getHeadingString(widget.screenName))),
                    const SizedBox(
                      height: 20,
                    ),
                    Expanded(
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        child: RawScrollbar(
                          thumbColor: ColorConsts.kCardsColor,
                          radius: const Radius.circular(20),
                          thumbVisibility: true,
                          controller: yourScrollController,
                          thickness: 10,
                          trackVisibility: true,
                          child: PagedGridView<int, UserModel>(
                              pagingController: pagingController1.value,
                              scrollController: yourScrollController,
                              padding: const EdgeInsets.symmetric(
                                vertical: 10.0,
                                horizontal: 60,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: MediaQuery.of(context)
                                            .size
                                            .width >
                                        900
                                    ? 3
                                    : 2, // Adjust the number of items per row
                                mainAxisSpacing: 30.0,
                                crossAxisSpacing: 30.0,
                                childAspectRatio: 447 /
                                    337, // Adjust to control the card size
                              ),
                              builderDelegate:
                                  PagedChildBuilderDelegate<UserModel>(
                                      noItemsFoundIndicatorBuilder: (context) {
                                return SizedBox(
                                  width: MediaQuery.of(context).size.width,
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: Text(
                                      widget.screenName == photographerScreen
                                          ? "No Photographers Found!"
                                          : "No Users Found!",
                                      style: AppStyles.bodySemiBold(
                                        color:
                                            ColorConsts.kHeadingsAndLogosColor,
                                      ),
                                    ),
                                  ),
                                );
                              }, firstPageProgressIndicatorBuilder: (context) {
                                return UserCardLazyLoading.web(context);
                              }, firstPageErrorIndicatorBuilder: (context) {
                                return UserCardLazyLoading.web(context);
                              }, itemBuilder: (context, searched, index) {
                                return GestureDetector(
                                    onTap: () => ApprovalRequestReusedWidget()
                                        .onUserProfileTap(
                                            context, '${searched.id!}'),
                                    child:
                                        PhotographerCard(userModel: searched));
                              })),
                        ),
                      ),
                    )
                  ])),
        ));
  }
}

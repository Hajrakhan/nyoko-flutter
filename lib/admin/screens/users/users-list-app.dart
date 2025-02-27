import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:nyoko/Utils/consts/app_styles.dart';
import 'package:nyoko/Utils/consts/routes.dart';
import 'package:nyoko/Utils/functions/encryption.dart';
import 'package:nyoko/admin/api-calls.dart';
import 'package:nyoko/admin/models/user.dart';
import 'package:nyoko/admin/widgets/admin-app-bar.dart';
import 'package:nyoko/Utils/consts/alignment_consts.dart';
import 'package:nyoko/Utils/consts/color_consts.dart';
import 'package:nyoko/admin/admin-controlller.dart';
import 'package:nyoko/admin/widgets/photographer-card-app.dart';
import 'package:nyoko/admin/widgets/photographer-card.dart';
import 'package:nyoko/admin/widgets/reused-widgets.dart';
import 'package:nyoko/homescreen/widgets/photographer_card_app.dart';
import 'package:nyoko/homescreen/widgets/user-lazy-loading.dart';
import 'package:nyoko/models/user.dart';
import '../../../auth/widgets/web-resued-widget.dart';

class UsersListScreenApp extends StatefulWidget {
  UsersListScreenApp({super.key, required this.screenName});
  String screenName;

  @override
  State<UsersListScreenApp> createState() =>
      _AdminApprovalRequestScreenWebState();
}

class _AdminApprovalRequestScreenWebState extends State<UsersListScreenApp> {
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
          isWeb: false,
          title:
              ApprovalRequestReusedWidget().getHeadingString(widget.screenName),
        ),
        body: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20),
          child: Obx(() => Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        child: PagedListView<int, UserModel>(
                            pagingController: pagingController1.value,
                            scrollController: yourScrollController,
                            padding: const EdgeInsets.symmetric(
                              vertical: 10.0,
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
                                      color: ColorConsts.kHeadingsAndLogosColor,
                                    ),
                                  ),
                                ),
                              );
                            }, firstPageProgressIndicatorBuilder: (context) {
                              return ApprovalRequestReusedWidget()
                                  .photographerCardLoadinApp();
                            }, firstPageErrorIndicatorBuilder: (context) {
                              return ApprovalRequestReusedWidget()
                                  .photographerCardLoadinApp();
                            }, itemBuilder: (context, searched, index) {
                              return GestureDetector(
                                  onTap: () => ApprovalRequestReusedWidget()
                                      .onUserProfileTap(
                                          context, '${searched.id!}'),
                                  child:
                                      PhotographerCardAdminApp(user: searched));
                            })),
                      ),
                    )
                  ])),
        ));
  }
}

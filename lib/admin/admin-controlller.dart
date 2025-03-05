import 'package:get/get.dart';
import 'package:nyoko/admin/api-calls.dart';
import 'package:nyoko/admin/models/model.dart';
import 'package:nyoko/admin/models/user.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio-images.dart';
import 'package:nyoko/models/user.dart';

String approvalRequestScreen = 'Approval';
String userScreen = 'user';
String photographerScreen = 'photographer';

class AdminControlller {
  Rx<AprovalRequests> aprovalRequests = AprovalRequests().obs;
  Rx<AdminUsers> adminUserList = AdminUsers().obs;

  Rx<bool> isLoading = false.obs;
  Rx<PhotographerFullProfile> photographerProfile =
      PhotographerFullProfile().obs;
  getApprovalRequest() {
    isLoading.value = true;
    AdminApis().getAProvalRequests().then(
        (value) => {isLoading.value = false, aprovalRequests.value = value});
  }

  getPhotographerProfileById(
    id,
  ) {
    isLoading.value = true;
    AdminApis().getPhotographerProfileById(id).then((value) => {
          photographerProfile.value = value,
          isLoading.value = false,
        });
  }

  getUsers(String screenName) {
    isLoading.value = true;
    print(screenName);
    AdminApis()
        .getUsers(
            isPhotographer: screenName == photographerScreen ? true : false)
        .then((value) => {
              adminUserList.value = value,
              isLoading.value = false,
            });
  }

  List<PortfolioImage> get getPortfolioImages {
    PortfolioImage portfolioImage =
        PortfolioImage(id: 1, file: photographerProfile.value.coverPhoto);

    List<PortfolioImage> portfolioImages = [
      portfolioImage,
      ...photographerProfile.value.portfolioImages!
    ];
    return portfolioImages;
  }

  String? get idCard => photographerProfile.value.userSettings!.idCard ?? null;
  String? get pdfPortfolio =>
      photographerProfile.value.userSettings!.portfolioPDF ?? null;
  int? get id => photographerProfile.value.id ?? null;
  String? get profilePhoto => photographerProfile.value.profilePhoto ?? null;
  String get fullName =>
      "${photographerProfile.value.firstName} ${photographerProfile.value.lastName}"
          .capitalize!;
  String? get coverPhoto => photographerProfile.value.coverPhoto ?? null;
  String? get homeLocation => photographerProfile.value.homeLocation ?? null;
  String? get about => photographerProfile.value.about ?? null;

  List<UserModel> getListOfUser(String screenName) {
    if (screenName == approvalRequestScreen) {
      // aprovalRequests.value.results!.where((e) => e.approved != true).toList();
      return aprovalRequests.value.results!.map((e) => e.user!).toList();
    } else {
      return adminUserList.value.results!;
    }
  }
}

import 'package:get/get.dart';
import 'package:nyoko/admin/api-calls.dart';
import 'package:nyoko/admin/model.dart';
import 'package:nyoko/models/photogapherProfile.dart';
import 'package:nyoko/models/portfolio-images.dart';

class AdminControlller {
  Rx<AprovalRequests> aprovalRequests = AprovalRequests().obs;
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
}

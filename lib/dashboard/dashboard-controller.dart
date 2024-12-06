import 'package:get/get.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/backend/user.dart';
import 'package:nyoko/models/checklist.dart';
import 'package:nyoko/models/dashboard-data.dart';
import 'package:nyoko/models/topten.dart';

class DashboardController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool toptenLoading = false.obs;
  ChecklistModel? checklist;

  Rx<DashbaordData?> dashbaordData = DashbaordData().obs;
  Rx<TopTenModel> topTenModel = TopTenModel().obs;

  getDashboardData() async {
    print("get dashbaord data");
    isLoading.value = true;
    DashbaordData? dashbaordData1 = await Profile.getDashboardData();
    dashbaordData = dashbaordData1.obs;
    isLoading.value = false;
  }

  Future<void> getTop10() async {
    toptenLoading.value = true;
    topTenModel.value = await TransactionsBe.getTopTen();
    toptenLoading.value = false;
    topTenModel.refresh();
  }

  Future<void> getChecklist() async {
    isLoading.value = true;
    print(isLoading.value);
    var response = await UserData().getProfileChecklist();
    checklist = ChecklistModel.fromMap(response);
    isLoading.value = false;
  }

  void oninit() {
    // getTop10();

    getDashboardData();
    super.onInit();
  }
}

import 'package:get/get.dart';
import 'package:nyoko/backend/profile.dart';
import 'package:nyoko/backend/transactions.dart';
import 'package:nyoko/bookings/view-bookings/controller/booking_controller.dart';
import 'package:nyoko/models/dashboard-data.dart';
import 'package:nyoko/models/topten.dart';

class DashboardController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool toptenLoading = false.obs;

  Rx<DashbaordData?> dashbaordData = DashbaordData().obs;
  Rx<TopTenModel> topTenModel = TopTenModel().obs;

  getDashboardData() async {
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

  void oninit() {
    getTop10();

    getDashboardData();
    super.onInit();
  }
}

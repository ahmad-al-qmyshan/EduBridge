import 'package:get/get.dart';

class CompanyMainController extends GetxController {
  // Observable for the current active tab index
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
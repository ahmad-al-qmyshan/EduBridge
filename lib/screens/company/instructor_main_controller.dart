import 'package:get/get.dart';

class InstructorMainController extends GetxController {
  // Observable for the current active tab index
  final currentIndex = 0.obs;

  void changePage(int index) {
    currentIndex.value = index;
  }
}
import 'package:get/get.dart';

class DashboardController extends GetxController {
  int count = 0;

  void increment() {
    count++;
    update();
  }
}

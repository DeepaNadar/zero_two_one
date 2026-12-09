import 'package:get/get.dart';

enum DashboardDestination { watchlist, market, portfolio, orders }

class DashboardController extends GetxController {
  DashboardDestination selected = DashboardDestination.watchlist;

  void select(DashboardDestination destination) {
    if (selected != destination) {
      selected = destination;
      update();
    }
  }
}

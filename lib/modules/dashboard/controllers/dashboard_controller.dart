import 'package:get/get.dart';

enum DashboardDestination { watchlist, market, portfolio, orders }

class DashboardController extends GetxController {
  DashboardDestination selected = DashboardDestination.watchlist;
  int holdingsRequests = 0;

  void select(DashboardDestination destination) {
    if (selected != destination) {
      selected = destination;
      update();
    }
  }

  void showHoldings() {
    holdingsRequests++;
    selected = DashboardDestination.portfolio;
    update();
  }
}

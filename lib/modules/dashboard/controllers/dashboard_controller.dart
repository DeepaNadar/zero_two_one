import 'package:get/get.dart';

enum DashboardDestination { watchlist, market, holdings, orders }

class DashboardController extends GetxController {
  DashboardDestination selected = DashboardDestination.watchlist;

  void select(DashboardDestination destination) {
    if (selected != destination) {
      selected = destination;
      update();
    }
  }

  void showHoldings() => select(DashboardDestination.holdings);
}

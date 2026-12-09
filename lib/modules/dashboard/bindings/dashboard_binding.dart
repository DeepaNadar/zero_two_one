import 'package:get/get.dart';

import '../../../data/repositories/watchlist_repository.dart';
import '../../market/controllers/market_controller.dart';
import '../../watchlist/controllers/watchlist_controller.dart';
import '../controllers/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(DashboardController.new);
    Get.lazyPut(() => WatchlistController(WatchlistRepository(Get.find())));
    Get.lazyPut(() => MarketController(Get.find()));
  }
}

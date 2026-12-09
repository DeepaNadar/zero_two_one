import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/auth/views/auth_view.dart';
import '../../modules/dashboard/bindings/dashboard_binding.dart';
import '../../modules/dashboard/views/dashboard_view.dart';
import '../../modules/order_ticket/controllers/order_ticket_controller.dart';
import '../../modules/order_ticket/views/order_confirmation_view.dart';
import '../../modules/order_ticket/views/order_details_view.dart';
import '../../modules/order_ticket/views/order_ticket_view.dart';
import '../../modules/settings/views/settings_view.dart';
import '../../modules/watchlist/controllers/stock_picker_controller.dart';
import '../../modules/watchlist/controllers/watchlist_draft_controller.dart';
import '../../modules/watchlist/views/edit_watchlist_view.dart';
import '../../modules/watchlist/views/manage_watchlists_view.dart';
import '../../modules/watchlist/views/stock_picker_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.auth, page: AuthView.new),
    GetPage(
      name: AppRoutes.dashboard,
      page: DashboardView.new,
      binding: DashboardBinding(),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.settings,
      page: SettingsView.new,
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.manageWatchlists,
      page: ManageWatchlistsView.new,
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => WatchlistDraftController(Get.find()),
          tag: AppRoutes.manageWatchlists,
        );
      }),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.editWatchlist,
      page: EditWatchlistView.new,
      binding: BindingsBuilder(() {
        final id = Get.arguments;
        Get.lazyPut(
          () => WatchlistDraftController(
            Get.find(),
            editId: id is String ? id : null,
          ),
          tag: AppRoutes.editWatchlist,
        );
      }),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.stockPicker,
      page: StockPickerView.new,
      binding: BindingsBuilder(() {
        final existing = Get.arguments;
        Get.lazyPut(
          () => StockPickerController(
            existing is Iterable<String> ? existing : const [],
          ),
        );
      }),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.orderTicket,
      page: OrderTicketView.new,
      binding: BindingsBuilder(() {
        final symbol = Get.arguments;
        Get.lazyPut(
          () => OrderTicketController(
            Get.find(),
            symbol is String ? symbol : null,
          ),
        );
      }),
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.orderConfirmation,
      page: OrderConfirmationView.new,
      middlewares: [_RequireSession()],
    ),
    GetPage(
      name: AppRoutes.orderDetails,
      page: OrderDetailsView.new,
      middlewares: [_RequireSession()],
    ),
  ];
}

class _RequireSession extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().stage == AuthStage.authenticated) {
      return null;
    }
    return const RouteSettings(name: AppRoutes.auth);
  }
}

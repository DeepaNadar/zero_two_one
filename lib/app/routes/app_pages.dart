import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/auth/views/auth_view.dart';
import '../../modules/dashboard/bindings/dashboard_binding.dart';
import '../../modules/dashboard/views/dashboard_view.dart';
import '../../modules/settings/views/settings_view.dart';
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

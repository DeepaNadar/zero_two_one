import 'package:get/get.dart';

import '../../modules/dashboard/bindings/dashboard_binding.dart';
import '../../modules/dashboard/views/dashboard_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.dashboard,
      page: DashboardView.new,
      binding: DashboardBinding(),
    ),
  ];
}

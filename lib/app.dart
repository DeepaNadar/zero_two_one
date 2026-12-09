import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/market_repository.dart';
import 'data/repositories/trading_repository.dart';
import 'data/services/market_feed/mock_market_feed.dart';
import 'data/services/mock_api_service.dart';
import 'stores/market/market_store.dart';
import 'stores/portfolio/portfolio_store.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final _market = MarketRepository(
    MockApiService(rootBundle.loadString),
    MockMarketFeed(),
    MarketStore(),
  );
  late final _binding = InitialBinding(_market);

  @override
  void dispose() {
    if (Get.isRegistered<MarketRepository>() &&
        identical(Get.find<MarketRepository>(), _market)) {
      Get.find<PortfolioStore>().dispose();
      Get.delete<PortfolioStore>(force: true);
      Get.delete<MarketRepository>(force: true);
      Get.delete<MarketStore>(force: true);
      Get.delete<TradingRepository>(force: true);
    }
    unawaited(_market.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.name,
      theme: AppTheme.light,
      initialBinding: _binding,
      initialRoute: AppRoutes.auth,
      debugShowCheckedModeBanner: false,
      getPages: AppPages.pages,
    );
  }
}

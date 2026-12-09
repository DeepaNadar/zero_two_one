import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/trading_repository.dart';
import '../../../data/services/trading_limits.dart';

typedef OrderReceipt = ({OrderModel order, int balancePaise});

class OrderTicketController extends GetxController {
  OrderTicketController(this.repository, this.symbol);

  final TradingRepository repository;
  final String? symbol;
  final quantityInput = TextEditingController(text: '1');
  OrderSide side = OrderSide.buy;
  bool loading = false;
  bool submitting = false;
  String? loadError;
  String? quantityError;
  String? orderError;

  int? get quantity {
    final text = quantityInput.text.trim();
    if (Validators.positiveQuantity(text) != null) return null;
    final value = int.parse(text, radix: 10);
    return value <= TradingLimits.maxOrderQuantity ? value : null;
  }

  @override
  void onInit() {
    super.onInit();
    if (repository.state == null) unawaited(load());
  }

  @override
  void onClose() {
    quantityInput.dispose();
    super.onClose();
  }

  Future<void> load() async {
    if (loading) return;
    loading = true;
    loadError = null;
    update();
    try {
      await repository.initialize();
    } on StorageException catch (error) {
      loadError = error.message;
    } finally {
      loading = false;
      if (!isClosed) update();
    }
  }

  void selectSide(OrderSide value) {
    side = value;
    orderError = null;
    update();
  }

  void quantityChanged() {
    quantityError = _validateQuantity();
    orderError = null;
    update();
  }

  void stepQuantity(int delta) {
    final stepped = ((quantity ?? 0) + delta).clamp(
      1,
      TradingLimits.maxOrderQuantity,
    );
    quantityInput.text = '$stepped';
    quantityInput.selection = TextSelection.collapsed(
      offset: quantityInput.text.length,
    );
    quantityChanged();
  }

  String? _validateQuantity() {
    final text = quantityInput.text.trim();
    if (text.isEmpty) return 'Enter a quantity.';
    if (quantity != null) return null;
    if (RegExp(r'^[0-9]+$').hasMatch(text) &&
        int.tryParse(text, radix: 10) != 0) {
      return 'Maximum order quantity is 10,00,000.';
    }
    return 'Enter a positive whole-number quantity.';
  }

  Future<OrderReceipt?> submit() async {
    if (submitting || loading || loadError != null || symbol == null) {
      return null;
    }
    quantityError = _validateQuantity();
    orderError = null;
    final requested = quantity;
    if (requested == null) {
      update();
      return null;
    }

    submitting = true;
    update();
    try {
      final order = await repository.placeMarketOrder(
        symbol: symbol!,
        side: side,
        quantity: requested,
      );
      return (
        order: order,
        balancePaise: repository.state!.wallet.balancePaise,
      );
    } on AppException catch (error) {
      orderError = error.message;
      return null;
    } finally {
      submitting = false;
      if (!isClosed) update();
    }
  }
}

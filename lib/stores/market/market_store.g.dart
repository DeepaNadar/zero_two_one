// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MarketStore on _MarketStore, Store {
  late final _$_quotesAtom = Atom(
    name: '_MarketStore._quotes',
    context: context,
  );

  @override
  Map<String, StockQuoteStore> get _quotes {
    _$_quotesAtom.reportRead();
    return super._quotes;
  }

  @override
  set _quotes(Map<String, StockQuoteStore> value) {
    _$_quotesAtom.reportWrite(value, super._quotes, () {
      super._quotes = value;
    });
  }

  late final _$_statusAtom = Atom(
    name: '_MarketStore._status',
    context: context,
  );

  @override
  MarketStatus get _status {
    _$_statusAtom.reportRead();
    return super._status;
  }

  @override
  set _status(MarketStatus value) {
    _$_statusAtom.reportWrite(value, super._status, () {
      super._status = value;
    });
  }

  late final _$_errorAtom = Atom(name: '_MarketStore._error', context: context);

  @override
  String? get _error {
    _$_errorAtom.reportRead();
    return super._error;
  }

  @override
  set _error(String? value) {
    _$_errorAtom.reportWrite(value, super._error, () {
      super._error = value;
    });
  }

  late final _$_rateAtom = Atom(name: '_MarketStore._rate', context: context);

  @override
  MarketTickRate get _rate {
    _$_rateAtom.reportRead();
    return super._rate;
  }

  @override
  set _rate(MarketTickRate value) {
    _$_rateAtom.reportWrite(value, super._rate, () {
      super._rate = value;
    });
  }

  late final _$_MarketStoreActionController = ActionController(
    name: '_MarketStore',
    context: context,
  );

  @override
  void registerStocks(List<Stock> stocks) {
    final _$actionInfo = _$_MarketStoreActionController.startAction(
      name: '_MarketStore.registerStocks',
    );
    try {
      return super.registerStocks(stocks);
    } finally {
      _$_MarketStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setStatus(MarketStatus status, {String? error}) {
    final _$actionInfo = _$_MarketStoreActionController.startAction(
      name: '_MarketStore.setStatus',
    );
    try {
      return super.setStatus(status, error: error);
    } finally {
      _$_MarketStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setRate(MarketTickRate rate) {
    final _$actionInfo = _$_MarketStoreActionController.startAction(
      name: '_MarketStore.setRate',
    );
    try {
      return super.setRate(rate);
    } finally {
      _$_MarketStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}

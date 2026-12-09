// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_quote_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$StockQuoteStore on _StockQuoteStore, Store {
  Computed<int>? _$changePaiseComputed;

  @override
  int get changePaise => (_$changePaiseComputed ??= Computed<int>(
    () => super.changePaise,
    name: '_StockQuoteStore.changePaise',
  )).value;
  Computed<double>? _$changePercentComputed;

  @override
  double get changePercent => (_$changePercentComputed ??= Computed<double>(
    () => super.changePercent,
    name: '_StockQuoteStore.changePercent',
  )).value;
  Computed<TickDirection>? _$tickDirectionComputed;

  @override
  TickDirection get tickDirection =>
      (_$tickDirectionComputed ??= Computed<TickDirection>(
        () => super.tickDirection,
        name: '_StockQuoteStore.tickDirection',
      )).value;

  late final _$_ltpPaiseAtom = Atom(
    name: '_StockQuoteStore._ltpPaise',
    context: context,
  );

  @override
  int get _ltpPaise {
    _$_ltpPaiseAtom.reportRead();
    return super._ltpPaise;
  }

  @override
  set _ltpPaise(int value) {
    _$_ltpPaiseAtom.reportWrite(value, super._ltpPaise, () {
      super._ltpPaise = value;
    });
  }

  late final _$_previousTickPaiseAtom = Atom(
    name: '_StockQuoteStore._previousTickPaise',
    context: context,
  );

  @override
  int get _previousTickPaise {
    _$_previousTickPaiseAtom.reportRead();
    return super._previousTickPaise;
  }

  @override
  set _previousTickPaise(int value) {
    _$_previousTickPaiseAtom.reportWrite(value, super._previousTickPaise, () {
      super._previousTickPaise = value;
    });
  }

  late final _$_sequenceAtom = Atom(
    name: '_StockQuoteStore._sequence',
    context: context,
  );

  @override
  int get _sequence {
    _$_sequenceAtom.reportRead();
    return super._sequence;
  }

  @override
  set _sequence(int value) {
    _$_sequenceAtom.reportWrite(value, super._sequence, () {
      super._sequence = value;
    });
  }

  late final _$_StockQuoteStoreActionController = ActionController(
    name: '_StockQuoteStore',
    context: context,
  );

  @override
  void applyTick(PriceTick tick) {
    final _$actionInfo = _$_StockQuoteStoreActionController.startAction(
      name: '_StockQuoteStore.applyTick',
    );
    try {
      return super.applyTick(tick);
    } finally {
      _$_StockQuoteStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
changePaise: ${changePaise},
changePercent: ${changePercent},
tickDirection: ${tickDirection}
    ''';
  }
}

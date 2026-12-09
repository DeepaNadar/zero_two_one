import 'package:flutter/widgets.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx/mobx.dart';

/// Keeps the subtree mounted while releasing quote dependencies offstage.
class QuoteObserver extends StatelessWidget {
  const QuoteObserver({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Observer(
    warnWhenNoObservables: false,
    builder: (context) => TickerMode.valuesOf(context).enabled
        ? builder(context)
        : untracked(() => builder(context)),
  );
}

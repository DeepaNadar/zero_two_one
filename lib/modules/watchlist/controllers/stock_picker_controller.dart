import 'package:get/get.dart';

class StockPickerController extends GetxController {
  StockPickerController(Iterable<String> existing)
    : existing = Set.unmodifiable(existing);

  final Set<String> existing;
  final _selected = <String>{};
  List<String> get selected => List.unmodifiable(_selected);
  String query = '';

  bool isSelected(String symbol) => _selected.contains(symbol);

  void setQuery(String value) {
    query = value;
    update();
  }

  void toggle(String symbol) {
    if (existing.contains(symbol)) return;
    if (!_selected.remove(symbol)) _selected.add(symbol);
    update();
  }
}

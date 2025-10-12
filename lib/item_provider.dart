import 'package:flutter_riverpod/flutter_riverpod.dart';

final itemListProvider = StateNotifierProvider<ItemListNotifier, List<Map<String, dynamic>>>(
  (ref) => ItemListNotifier(),
);

class ItemListNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  ItemListNotifier() : super([]);

  void addItem(String title) {
    state = [...state, {'title': title, 'done': false}];
  }

  void toggleCheck(int index) {
    final updated = [...state];
    updated[index]['done'] = !updated[index]['done'];
    state = updated;
  }

  void deleteItem(int index) {
    final updated = [...state]..removeAt(index);
    state = updated;
  }

  void editItem(int index, String newTitle) {
    final updated = [...state];
    updated[index]['title'] = newTitle;
    state = updated;
  }
}

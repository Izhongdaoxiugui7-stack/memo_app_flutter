import 'package:flutter/material.dart';
import 'item_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveItems(List<Map<String, dynamic>> items) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = jsonEncode(items);
  await prefs.setString('shopping_list', jsonString);
}
Future<List<Map<String, dynamic>>> loadItems() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString('shopping_list');
  if (jsonString != null) {
    final List decoded = jsonDecode(jsonString);
    return decoded.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
  } else {
    return [];
  }
}
class ItemListNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  ItemListNotifier() : super([]) {
    load(); // アプリ起動時にロード
  }

  Future<void> load() async {
    state = await loadItems();
  }

  void addItem(String title) {
    state = [...state, {'title': title, 'done': false}];
    saveItems(state);
  }

  void toggleCheck(int index) {
    final updated = [...state];
    updated[index]['done'] = !updated[index]['done'];
    state = updated;
    saveItems(state);
  }

  void deleteItem(int index) {
    final updated = [...state]..removeAt(index);
    state = updated;
    saveItems(state);
  }

  void editItem(int index, String newTitle) {
    final updated = [...state];
    updated[index]['title'] = newTitle;
    state = updated;
    saveItems(state);
  }
}


void main() {
  runApp(ProviderScope(child: ShoppingListApp()));
}

class ShoppingListApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '買い物リスト',
      theme: ThemeData(primarySwatch: Colors.green),
      home: ShoppingListPage(),
    );
  }
}


class ShoppingListPage extends ConsumerWidget {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(itemListProvider);
    final notifier = ref.read(itemListProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text("🛒 買い物リスト")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "商品を入力",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      notifier.addItem(_controller.text);
                      _controller.clear();
                    }
                  },
                  child: Text("追加"),
                ),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, index) {
                  final item = items[index];
                  return ListTile(
                    leading: Checkbox(
                      value: item['done'],
                      onChanged: (_) => notifier.toggleCheck(index),
                    ),
                    title: Text(
                      item['title'],
                      style: TextStyle(
                        decoration: item['done']
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: () {
                            final editController = TextEditingController(text: item['title']);
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text('編集'),
                                content: TextField(
                                  controller: editController,
                                  decoration: InputDecoration(
                                    labelText: '商品名を修正',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    child: Text('キャンセル'),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                  ElevatedButton(
                                    child: Text('保存'),
                                    onPressed: () {
                                      notifier.editItem(index, editController.text);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => notifier.deleteItem(index),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(ShoppingListApp());
}

class ShoppingListApp extends StatelessWidget {
  const ShoppingListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '買い物リスト',
      theme: ThemeData(primarySwatch: Colors.green),
      home: ShoppingListPage(),
    );
  }
}

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? itemsJson = prefs.getString('items');
    if (itemsJson != null) {
      setState(() {
        _items = List<Map<String, dynamic>>.from(
          (itemsJson as String).isNotEmpty ? List<Map<String, dynamic>>.from(
            List<dynamic>.from(itemsJson.split('|||').map((e) => {
              'title': e.split('|')[0],
              'done': e.split('|')[1] == 'true'
            }))
          ) : [],
        );
      });
    }
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = _items
        .map((item) => "${item['title']}|${item['done']}")
        .join('|||');
    await prefs.setString('items', data);
  }

  void _addItem(String text) {
    if (text.isEmpty) return;
    setState(() {
      _items.add({'title': text, 'done': false});
      _controller.clear();
    });
    _saveItems();
  }

  void _deleteItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
    _saveItems();
  }

  void _toggleItem(int index) {
    setState(() {
      _items[index]['done'] = !_items[index]['done'];
    });
    _saveItems();
  }

  void _editItem(int index) {
    TextEditingController editController =
        TextEditingController(text: _items[index]['title']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('編集'),
        content: TextField(
          controller: editController,
          decoration: InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('キャンセル')),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  _items[index]['title'] = editController.text;
                });
                _saveItems();
                Navigator.pop(context);
              },
              child: Text('保存')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 並び替え：未購入 → 購入済み
    _items.sort((a, b) {
      if (a['done'] == b['done']) return 0;
      return a['done'] ? 1 : -1;
    });

    return Scaffold(
      appBar: AppBar(title: Text('🛒 買い物リスト')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: '商品を入力',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton(onPressed: () => _addItem(_controller.text), child: Text('追加')),
          ]),
          SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Checkbox(
                    value: _items[index]['done'],
                    onChanged: (_) => _toggleItem(index),
                  ),
                  title: Text(
                    _items[index]['title'],
                    style: TextStyle(
                      decoration: _items[index]['done']
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: Icon(Icons.edit),
                          onPressed: () => _editItem(index)),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteItem(index),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

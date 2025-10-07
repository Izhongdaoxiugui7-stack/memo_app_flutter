import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'dart:convert';

void main() {
  runApp(TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToDo App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

   @override
  TodoPageState createState() => TodoPageState(); // 修正ここ
}

class TodoPageState extends State<TodoPage> { 
  List<Map<String, dynamic>> _tasks = [];
  final TextEditingController _controller = TextEditingController();

  void _editTask(int index) {
  TextEditingController editController =
      TextEditingController(text: _tasks[index]['title']);

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("タスクを編集"),
        content: TextField(
          controller: editController,
          decoration: InputDecoration(
            hintText: "新しい内容を入力",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("キャンセル"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _tasks[index]['title'] = editController.text;
              });
              _saveTasks();
              Navigator.pop(context);
            },
            child: Text("保存"),
          ),
        ],
      );
    },
  );
}


  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // ローカル保存の読み込み
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksJson = prefs.getString('tasks');
    if (tasksJson != null) {
      setState(() {
        _tasks = List<Map<String, dynamic>>.from(json.decode(tasksJson));
      });
    }
  }

  // ローカル保存
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', json.encode(_tasks));
  }

  void _addTask(String task) {
    if (task.isNotEmpty) {
      setState(() {
        _tasks.add({'title': task, 'done': false});
      });
      _controller.clear();
      _saveTasks();
    }
  }

  void _toggleTask(int index) {
    setState(() {
      _tasks[index]['done'] = !_tasks[index]['done'];
    });
    _saveTasks();
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("メモアプリ",
      ),
      backgroundColor: Colors.blue
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "新しいタスクを入力",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _addTask(_controller.text),
                  child: Text("追加"),
                ),
              ],
            ),
          ),
          
         Expanded(
  child: Builder(
    builder: (context) {
      // ✅ 並び替え処理（表示直前）
      _tasks.sort((a, b) {
        if (a['done'] == b['done']) return 0;
        if (a['done']) return 1;
        return -1;
      });

      return ListView.builder(
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Checkbox(
              value: _tasks[index]['done'],
              onChanged: (_) => _toggleTask(index),
            ),
            title: Text(
              _tasks[index]['title'],
              style: TextStyle(
                decoration: _tasks[index]['done']
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),         
              onTap: () => _editTask(index),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteTask(index),
                  ),
                );
              },
            );
          },
         ),
         ),
        ],
      ),
    );
  }
}


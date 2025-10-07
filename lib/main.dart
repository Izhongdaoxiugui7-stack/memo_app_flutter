import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


void main() => runApp(MemoApp());

class MemoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'メモ帳アプリ',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MemoHomePage(),
    );
  }
}

class MemoHomePage extends StatefulWidget {
  @override
  _MemoHomePageState createState() => _MemoHomePageState();
}

class _MemoHomePageState extends State<MemoHomePage> {
  final TextEditingController _controller = TextEditingController();
  List<String> _memos = [];

  void _addMemo() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        _memos.add(_controller.text);
        _controller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('📝 メモ帳')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'メモを入力',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addMemo,
              child: Text('保存'),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _memos.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(_memos[index]),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

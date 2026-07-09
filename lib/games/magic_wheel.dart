import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';

class MagicWheel extends StatefulWidget {
  @override
  _MagicWheelState createState() => _MagicWheelState();
}

class _MagicWheelState extends State<MagicWheel> {
  StreamController<int> selected = StreamController<int>();
  List<String> items = [
    'Ali',
    'Beatriz',
    'Charles',
  ];
  TextEditingController textController = TextEditingController();

  // Hàm thực hiện hành động quay
  void _spin() {
    selected.add(Random().nextInt(items.length));
  }

  // Hàm xáo trộn danh sách
  void _shuffle() {
    setState(() {
      items.shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Magic Wheel")),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Bọc FortuneWheel trong GestureDetector
                GestureDetector(
                  onTap: _spin, // Bấm vào vòng quay để quay
                  child: SizedBox(
                    height: 350,
                    child: FortuneWheel(
                      selected: selected.stream,
                      items: [
                        for (var it in items) FortuneItem(child: Text(it)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
          // Bên phải: Danh sách quản lý (giống sidebar trong ảnh)
          Expanded(
            flex: 1,
            child: Column(
              children: [
                // Nút Shuffle
                ElevatedButton.icon(
                  onPressed: _shuffle,
                  icon: Icon(Icons.shuffle),
                  label: Text("Shuffle (Xáo trộn)"),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: textController,
                    decoration: InputDecoration(labelText: "Thêm tên..."),
                    onSubmitted: (val) {
                      setState(() {
                        items.add(val);
                        textController.clear();
                      });
                    },
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) => ListTile(
                      title: Text(items[index]),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => setState(() => items.removeAt(index)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

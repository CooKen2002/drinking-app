import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'dart:async';

class MagicWheel extends StatefulWidget {
  @override
  _MagicWheelState createState() => _MagicWheelState();
}

class _MagicWheelState extends State<MagicWheel> {
  StreamController<int> selected = StreamController<int>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Magic Wheel")),
      body: FortuneWheel(
        selected: selected.stream,
        items: [
          FortuneItem(child: Text('Uống 1 ly')),
          FortuneItem(child: Text('Uống 2 ly')),
          FortuneItem(child: Text('Qua lượt')),
        ],
      ),
    );
  }
}
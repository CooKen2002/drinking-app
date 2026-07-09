import 'package:flutter/material.dart';
import 'dart:math';

class RussianRoulette extends StatefulWidget {
  @override
  _RussianRouletteState createState() => _RussianRouletteState();
}

class _RussianRouletteState extends State<RussianRoulette> {
  final int bulletPosition = Random().nextInt(6);
  int currentTurn = 0;

  void _fire() {
    if (currentTurn == bulletPosition) {
      print("Bùm! Bạn đã thua.");
    } else {
      print("An toàn!");
      setState(() => currentTurn++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Russian Roulette")),
      body: Center(child: ElevatedButton(onPressed: _fire, child: Text("Kéo cò"))),
    );
  }
}
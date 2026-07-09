import 'package:flutter/material.dart';
import 'dart:async';

class BombDrink extends StatefulWidget {
  @override
  _BombDrinkState createState() => _BombDrinkState();
}

class _BombDrinkState extends State<BombDrink> {
  int timer = 10;
  
  void _startTimer() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      if (this.timer > 0) setState(() => this.timer--);
      else timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Bomb Drink")),
      body: Center(
        child: Column(
          children: [
            Text("Thời gian: $timer"),
            ElevatedButton(onPressed: _startTimer, child: Text("Bắt đầu"))
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'dart:math';

class RandomOrg extends StatelessWidget {
  final List<String> options = ['Bia', 'Rượu', 'Cocktail', 'Nước suối'];
  
  void _pickRandom() {
    final random = Random();
    String result = options[random.nextInt(options.length)];
    print("Kết quả: $result");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Random Org")),
      body: Center(child: ElevatedButton(onPressed: _pickRandom, child: Text("Random"))),
    );
  }
}
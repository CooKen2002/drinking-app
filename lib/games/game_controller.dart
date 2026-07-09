import 'package:flutter/material.dart';

class GameController extends StatefulWidget {
  const GameController({super.key, required this.title});

  final String title;

  @override
  State<GameController> createState() => _GameControllerState();
}

class _GameControllerState extends State<GameController> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .spaceEvenly,
          children: <Widget>[
            Row(
              mainAxisAlignment: .center,
              children: [
                FloatingActionButton(
                  onPressed: (){},
                  child: Text('Roulete'),
                )
              ],
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                FloatingActionButton(
                  onPressed: (){},
                  child: Text('Chiếc nón kì diệu'),
                )
              ],
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                FloatingActionButton(
                  onPressed: (){},
                  child: Text('Random.org'),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

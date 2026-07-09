import 'package:drinking_application/suggestions/suggest_page.dart';
import 'package:flutter/material.dart';
import 'package:drinking_application/games/game_controller.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drinking Website',
      home: const MyHomePage(title: 'Main menu'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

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
                  onPressed: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context) => SuggestPage(title: 'Gợi ý nhậu')));
                  },
                  child: Text('Nhật đâu'),
                )
              ],
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                FloatingActionButton(
                  onPressed: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context) => GameController(title: 'Game Controller')));
                  },
                  child: Text('Nhậu vui'),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

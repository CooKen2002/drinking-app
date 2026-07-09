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
      debugShowCheckedModeBanner: false,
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
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SuggestPage(title: 'Gợi ý nhậu'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    // 1. Resize nút: Sử dụng fixedSize hoặc minimumSize
                    fixedSize: Size(200, 60), // Rộng 200, Cao 60
                    // 2. Đổi màu nền, màu chữ
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,

                    // 3. Đổi font chữ và style text
                    textStyle: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily:
                          'YourFontName', // Tên font bạn đã khai báo trong pubspec.yaml
                    ),

                    // 4. Align text (thông qua padding hoặc alignment của nút)
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: Text('Nhậu đâu'),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            GameController(title: 'Drinking Games'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    // 1. Resize nút: Sử dụng fixedSize hoặc minimumSize
                    fixedSize: Size(200, 60), // Rộng 200, Cao 60
                    // 2. Đổi màu nền, màu chữ
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,

                    // 3. Đổi font chữ và style text
                    textStyle: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily:
                          'YourFontName', // Tên font bạn đã khai báo trong pubspec.yaml
                    ),

                    // 4. Align text (thông qua padding hoặc alignment của nút)
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: Text('Nhậu vui'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

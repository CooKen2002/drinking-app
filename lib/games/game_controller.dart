import 'package:drinking_application/games/bomb_drink.dart';
import 'package:drinking_application/games/magic_wheel.dart';
import 'package:drinking_application/games/random_org.dart';
import 'package:drinking_application/games/russian_roulete.dart';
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
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MagicWheel()),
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
                  child: Text('Magic Wheel'),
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
                      MaterialPageRoute(builder: (context) => RandomOrg()),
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
                  child: Text('RandomORG'),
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
                        builder: (context) => RussianRoulette(),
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
                  child: Text('Russian roulete'),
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
                      MaterialPageRoute(builder: (context) => BombDrink()),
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
                  child: Text('Bomb Drink'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

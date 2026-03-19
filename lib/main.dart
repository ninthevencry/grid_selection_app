import 'package:flutter/material.dart';
import 'logic/game_state.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GameState _gameState = GameState();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grid Selection App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        useMaterial3: true,
      ),
      home: GameScreen(gameState: _gameState),
      debugShowCheckedModeBanner: false,
    );
  }
}

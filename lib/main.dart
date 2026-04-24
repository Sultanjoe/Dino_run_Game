import 'package:flutter/material.dart';
import 'screens/lobby_screen.dart';

void main() {
  runApp(const DinoApp());
}

class DinoApp extends StatelessWidget {
  const DinoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LobbyScreen(),
    );
  }
}
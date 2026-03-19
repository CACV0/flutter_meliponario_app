import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MeliponarioApp());
}

class MeliponarioApp extends StatelessWidget {
  const MeliponarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meliponario App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const HomeScreen(),
    );
  }
}

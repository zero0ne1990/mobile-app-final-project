import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const PlantShelfApp());
}

class PlantShelfApp extends StatelessWidget {
  const PlantShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plant Shelf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green)),
      home: const HomeScreen(),
    );
  }
}

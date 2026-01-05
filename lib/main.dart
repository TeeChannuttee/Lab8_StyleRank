import 'package:flutter/material.dart';
import 'screens/ranking_screen.dart';

void main() {
  runApp(const StyleRankApp());
}

class StyleRankApp extends StatelessWidget {
  const StyleRankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StyleRank',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      ),
      home: const RankingScreen(),
    );
  }
}

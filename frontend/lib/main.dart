import 'package:flutter/material.dart';
import 'package:frontend/Home/screen/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Chatbot Assistant',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

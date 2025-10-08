import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const GetLibApp());
}

class GetLibApp extends StatelessWidget {
  const GetLibApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GetLib 📚',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const LoginScreen(),
    );
  }
}

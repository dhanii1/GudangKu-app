import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // Import SplashScreen

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UAS GudangKu',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // Set SplashScreen sebagai layar awal
      home: const SplashScreen(),
    );
  }
}

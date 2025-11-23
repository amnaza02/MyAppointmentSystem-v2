import 'package:flutter/material.dart';
import 'home_page.dart';
import 'app_colors.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Appointment Booking',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ), // ThemeData
      home: const HomePage(),
    ); // MaterialApp
  }
}
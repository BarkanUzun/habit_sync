import 'package:flutter/material.dart';
import 'login_page.dart';

void main() {
  runApp(const HabitSyncApp());
}

class HabitSyncApp extends StatelessWidget {
  const HabitSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Habit Sync',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const LoginPage(),
    );
  }
}

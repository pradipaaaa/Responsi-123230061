import 'package:flutter/material.dart';

import '../auth/tampilan/splash_page.dart';
import '../tema/tema_app.dart';

class MealResponsiApp extends StatelessWidget {
  const MealResponsiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'List Makanan',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SplashPage(),
    );
  }
}

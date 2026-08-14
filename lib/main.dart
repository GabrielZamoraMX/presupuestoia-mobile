import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PresupuestoIA());
}

class PresupuestoIA extends StatelessWidget {
  const PresupuestoIA({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PresupuestoIA',

      theme: AppTheme.lightTheme,

      home: const HomeScreen(),
    );
  }
}

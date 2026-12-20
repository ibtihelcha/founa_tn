
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'views/auth/auth_gate.dart';

class FounaApp extends StatelessWidget {
  const FounaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Founa TN',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

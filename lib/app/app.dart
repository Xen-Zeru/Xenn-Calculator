import 'package:flutter/material.dart';
import 'package:xenn_calculator/app/router.dart';
import 'package:xenn_calculator/core/theme/app_theme.dart';

class XennCalculatorApp extends StatelessWidget {
  const XennCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Xenn Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}

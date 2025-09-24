import 'package:flutter/material.dart';
import 'views/method_selection_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const HashTableApp());
}

class HashTableApp extends StatelessWidget {
  const HashTableApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laboratorio de Tablas Hash',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const MethodSelectionPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

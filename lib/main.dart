// lib/main.dart
import 'package:flutter/material.dart';
import 'package:data_recovery_app/presentation/pages/home_page.dart';
import 'package:data_recovery_app/presentation/providers/theme_provider.dart';
import 'package:data_recovery_app/presentation/providers/recovery_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => RecoveryProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Data Recovery',
            theme: themeProvider.currentTheme, // Use theme from provider
            home: HomePage(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
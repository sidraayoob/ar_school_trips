import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'core/mock_data.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: const GeshtARApp(),
    ),
  );
}

class GeshtARApp extends StatelessWidget {
  const GeshtARApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeshtAR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/discover_screen.dart';
import 'theme.dart';

void main() {
  // No Firebase initialization needed for this UI-focused build.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Dating Caller App',
            theme: AppTheme.lightTheme, // Using the new AppTheme
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode, // Defaults to dark
            debugShowCheckedModeBanner: false,
            home: const DiscoverScreen(), // Launch the new Discover screen
          );
        },
      ),
    );
  }
}

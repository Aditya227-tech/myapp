import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF6A11CB);
  static const Color secondaryColor = Color(0xFF2575FC);
  static const Color darkBackgroundColor = Color(0xFF1A1A2E);
  static const Color cardBackgroundColor = Color(0xFF2D2D57);
  static const Color textColor = Colors.white;
  static const Color accentColor = Color(0xFFFACC15); // A bright yellow for highlights

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: darkBackgroundColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: secondaryColor,
      surface: cardBackgroundColor,
      onPrimary: textColor,
      onSecondary: textColor,
      onSurface: textColor,
      error: Colors.redAccent,
      brightness: Brightness.dark,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(
      TextTheme(
        displayLarge: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: textColor),
        displayMedium: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textColor),
        headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: textColor),
        titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: textColor),
        bodyLarge: const TextStyle(fontSize: 16, color: textColor),
        bodyMedium: TextStyle(fontSize: 14, color: textColor.withAlpha((255 * 0.8).round())),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: darkBackgroundColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
      iconTheme: const IconThemeData(color: textColor),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: darkBackgroundColor,
        backgroundColor: accentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
        textStyle: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: cardBackgroundColor,
      selectedItemColor: accentColor,
      unselectedItemColor: Colors.white54,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      type: BottomNavigationBarType.fixed,
    ),
  );
  // We can add a light theme later if needed, but for now, we focus on the dark theme.
  static final ThemeData lightTheme = darkTheme; 
}

// Keep the ThemeProvider for now as it's used in the temporary main.dart
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

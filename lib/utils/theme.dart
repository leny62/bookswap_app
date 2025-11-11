import 'package:flutter/material.dart';

class AppTheme {
  // Colors based on the UI design
  static const Color primaryDark = Color(0xFF1E1E2E); // Dark navy background
  static const Color secondaryDark = Color(0xFF2D2D44); // Slightly lighter navy
  static const Color accentYellow = Color(0xFFF5C948); // Yellow accent
  static const Color accentYellowDark = Color(0xFFE5B838); // Darker yellow for pressed state
  static const Color textWhite = Colors.white;
  static const Color textGray = Color(0xFFB0B0B0);
  static const Color cardDark = Color(0xFF2A2A3E);
  static const Color dividerColor = Color(0xFF3D3D5C);

  // Condition badge colors
  static const Color conditionNew = Color(0xFF4CAF50);
  static const Color conditionLikeNew = Color(0xFF8BC34A);
  static const Color conditionGood = Color(0xFFFFC107);
  static const Color conditionUsed = Color(0xFFFF9800);

  // Status colors
  static const Color statusAvailable = Color(0xFF4CAF50);
  static const Color statusPending = Color(0xFFFFC107);
  static const Color statusSwapped = Color(0xFF9E9E9E);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      
      colorScheme: const ColorScheme.dark(
        primary: accentYellow,
        secondary: accentYellow,
        surface: cardDark,
        background: primaryDark,
        error: Colors.red,
        onPrimary: primaryDark,
        onSecondary: primaryDark,
        onSurface: textWhite,
        onBackground: textWhite,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textWhite),
        titleTextStyle: TextStyle(
          color: textWhite,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: secondaryDark,
        selectedItemColor: accentYellow,
        unselectedItemColor: textGray,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: const TextStyle(fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
      ),

      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentYellow,
          foregroundColor: primaryDark,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentYellow,
          side: const BorderSide(color: accentYellow),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentYellow,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: secondaryDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentYellow, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        labelStyle: const TextStyle(color: textGray),
        hintStyle: const TextStyle(color: textGray),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textWhite,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textWhite,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textWhite,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textWhite,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textWhite,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textWhite,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: textWhite,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textWhite,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: textGray,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: dividerColor,
        thickness: 1,
      ),

      iconTheme: const IconThemeData(
        color: textWhite,
      ),
    );
  }

  // Helper method to get condition color
  static Color getConditionColor(String condition) {
    switch (condition) {
      case 'New':
        return conditionNew;
      case 'Like New':
        return conditionLikeNew;
      case 'Good':
        return conditionGood;
      case 'Used':
        return conditionUsed;
      default:
        return conditionUsed;
    }
  }

  // Helper method to get status color
  static Color getStatusColor(String status) {
    switch (status) {
      case 'Available':
        return statusAvailable;
      case 'Pending':
        return statusPending;
      case 'Swapped':
        return statusSwapped;
      default:
        return statusAvailable;
    }
  }
}

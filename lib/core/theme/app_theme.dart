import 'package:flutter/material.dart';

class AppColors {
  // Фіолетовий градієнт (AppBar)
  static const Color primaryPurpleLight = Color.fromARGB(255, 111, 102, 234);
  static const Color primaryPurpleDark = Color(0xFF764BA2);

  // Помаранчевий градієнт (Кнопки)
  static const Color accentRed = Color(0xFFFF6B6B);
  static const Color accentOrange = Color(0xFFFF8E53);

  // Жовтий градієнт (Картки)
  static const Color accentYellowLight = Color(0xFFFEF3C7);
  static const Color accentYellowDark = Color(0xFFFDE68A);

  // Кольори тексту
  static const Color primaryText = Color(0xFF111827);
  static const Color secondaryText = Color(0xFF757575);
  static const Color textOnCards = Color(0xFF92400E);

  // Інші кольори
  static const Color white = Color.fromARGB(255, 255, 255, 255);
  static const Color black = Colors.black;
  static const Color lightGray = Color.fromARGB(255, 238, 238, 238);
}

final ThemeData appTheme = ThemeData(
  fontFamily: 'Nunito',

  // 4. Встановлюємо кольори
  primaryColor: AppColors.primaryPurpleDark,
  scaffoldBackgroundColor: AppColors.white,
  colorScheme: const ColorScheme.light(
    primary: AppColors.primaryPurpleDark,
    secondary: AppColors.accentOrange,
    surface: AppColors.white,
    error: Colors.red, // Стандартний колір для помилок
  ),

  // 5. Налаштовуємо AppBar
  appBarTheme: const AppBarTheme(
    elevation: 0,
    centerTitle: true,
    // Ми встановимо градієнт вручну, але це базовий колір
    backgroundColor: AppColors.primaryPurpleDark,
    foregroundColor: AppColors.white, // Колір тексту та іконок (напр. "Назад")
    titleTextStyle: TextStyle(
      fontFamily: 'Nunito',
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),

  // 6. Налаштовуємо стилі тексту
  textTheme: const TextTheme(
    // Для заголовків (напр. "Створити акаунт")
    headlineLarge: TextStyle(
      color: AppColors.primaryText,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    ),
    // Для підзаголовків (напр. "Заповніть дані...")
    titleMedium: TextStyle(color: AppColors.secondaryText, fontSize: 16),
    // Основний текст (напр. в полях вводу)
    bodyLarge: TextStyle(color: AppColors.primaryText, fontSize: 16),
    // Для лейблів над полями (напр. "Email")
    labelLarge: TextStyle(
      color: AppColors.primaryText,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    // Для кнопок
    labelMedium: TextStyle(
      color: AppColors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor:
          AppColors.accentRed, // "Запасний" колір, якщо градієнт не прописаний
      foregroundColor: AppColors.white, // Колір тексту/іконок на кнопці
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28.0), // Заокруглення як у дизайні
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      textStyle: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
);

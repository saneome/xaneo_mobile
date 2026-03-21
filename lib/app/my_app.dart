import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/auth/black_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocaleProvider, ThemeProvider>(
      builder: (context, localeProvider, themeProvider, child) {
        // Обновляем системные цвета в зависимости от темы
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: themeProvider.isDarkMode ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: themeProvider.isDarkMode ? Colors.black : Colors.white,
          systemNavigationBarIconBrightness: themeProvider.isDarkMode ? Brightness.light : Brightness.dark,
        ));

        // Получаем размеры экрана
        final mediaQuery = MediaQuery.of(context);
        final screenSize = mediaQuery.size;

        // Вычисляем физический размер экрана в дюймах
        // Используем логические пиксели для более точного расчета
        final logicalWidth = screenSize.width;
        final logicalHeight = screenSize.height;
        final diagonalLogicalPixels = sqrt(logicalWidth * logicalWidth + logicalHeight * logicalHeight);

        // Преобразуем в дюймы через стандартную плотность Android (160 dpi для mdpi)
        final standardDpi = 160.0;
        final diagonalInches = diagonalLogicalPixels / standardDpi;

        // Устанавливаем ориентацию в зависимости от размера экрана
        // Если диагональ МЕНЬШЕ 7 дюймов, принудительно блокируем горизонтальную ориентацию
        if (diagonalInches < 7.0) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
          ]);
        } else {
          // Для планшетов (7+ дюймов) разрешаем все ориентации
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]);
        }


        return MaterialApp(
          title: 'XaneoMobile',
          locale: localeProvider.locale ?? const Locale('ru'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: LocaleProvider.supportedLocales,
          theme: themeProvider.themeData.copyWith(
            textTheme: themeProvider.themeData.textTheme.apply(
              fontFamily: 'Inter',
            ).copyWith(
              bodyMedium: themeProvider.themeData.textTheme.bodyMedium?.copyWith(
                fontFamilyFallback: const [
                  'CustomEmojis',
                  'Apple Color Emoji',
                  'Segoe UI Emoji',
                  'Noto Color Emoji',
                ],
              ),
            ),
            // Включаем высокую частоту обновления для плавных анимаций
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: const BlackScreen(),
          debugShowCheckedModeBanner: false,
          // Поддержка высокой частоты обновления
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                // Включаем поддержку высокой частоты обновления
                platformBrightness: Brightness.dark,
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}

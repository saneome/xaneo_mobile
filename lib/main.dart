import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/chat_settings_provider.dart';
import 'utils/emoji_utils.dart';
import 'services/emoji_loader_service.dart';
import 'app/my_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализируем и предзагружаем эмодзи для оптимизации производительности
  EmojiUtils.preloadEmojis();

  // Предзагружаем кастомный Emoji шрифт
  await EmojiLoaderService.preloadCustomEmojiFont();

  // Инициализируем настройки чата
  final chatSettingsProvider = ChatSettingsProvider();
  await chatSettingsProvider.loadSettings();

  // Включаем высокую частоту обновления для 120Hz экранов
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => chatSettingsProvider),
      ],
      child: const MyApp(),
    ),
  );
}
